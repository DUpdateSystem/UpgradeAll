#!/usr/bin/env python3
"""Verify and extract a Linux-built UpgradeAll ULMO disk image."""

import argparse
import collections
import lzma
import os
import plistlib
import stat
import struct
import tempfile
import uuid
import zlib
from pathlib import Path

import pyfshfs

SECTOR = 512
LZMA = 0x80000008


def require(condition, message):
    if not condition:
        raise ValueError(message)


def u32(data, offset):
    return struct.unpack_from(">I", data, offset)[0]


def u64(data, offset):
    return struct.unpack_from(">Q", data, offset)[0]


def checksum(data, offset, actual, label):
    require(u32(data, offset) == 2 and u32(data, offset + 4) == 32,
            f"{label}: missing CRC32 checksum")
    require(u32(data, offset + 8) == actual, f"{label}: CRC32 mismatch")


class Slice:
    def __init__(self, file, start, size):
        self.file = file
        self.start = start
        self.size = size
        self.pos = 0

    def read(self, size=-1):
        remaining = max(0, self.size - self.pos)
        if size is None or size < 0:
            size = remaining
        self.file.seek(self.start + self.pos)
        data = self.file.read(min(size, remaining))
        self.pos += len(data)
        return data

    def seek(self, offset, whence=0):
        if whence == 0:
            pos = offset
        elif whence == 1:
            pos = self.pos + offset
        elif whence == 2:
            pos = self.size + offset
        else:
            raise ValueError(f"Invalid seek mode: {whence}")
        require(pos >= 0, "Negative seek")
        self.pos = pos
        return pos

    def tell(self):
        return self.pos

    def get_size(self):
        return self.size


def decode(image_path, raw):
    size = image_path.stat().st_size
    require(size > 512, "DMG is too small")
    with image_path.open("rb") as image:
        image.seek(-512, os.SEEK_END)
        k = image.read(512)
        require(k[:4] == b"koly", "Missing UDIF koly trailer at end of DMG")
        require(u32(k, 4) == 4 and u32(k, 8) == 512, "Invalid UDIF trailer version or size")
        require(u32(k, 56) == 1 and u32(k, 60) == 1, "Expected a single-segment DMG")
        data_off, data_len = u64(k, 24), u64(k, 32)
        xml_off, xml_len = u64(k, 216), u64(k, 224)
        sectors = u64(k, 492)
        require(data_off == 0 and data_len > 0, "Invalid UDIF data fork")
        require(xml_len > 0 and data_off + data_len == xml_off
                and xml_off + xml_len == size - 512, "Invalid UDIF XML plist bounds")
        require(0 < sectors * SECTOR <= 4 * 1024**3, "Unexpected DMG disk size")

        data_crc = 0
        remaining = data_len
        image.seek(data_off)
        while remaining:
            block = image.read(min(remaining, 1024 * 1024))
            require(block, "Truncated UDIF data fork")
            data_crc = zlib.crc32(block, data_crc)
            remaining -= len(block)
        checksum(k, 80, data_crc, "Data fork")

        image.seek(xml_off)
        xml = image.read(xml_len)
        require(b"<plist" in xml[:256], "UDIF property list is not XML")
        plist = plistlib.loads(xml)
        tables = plist.get("resource-fork", {}).get("blkx", [])
        require(tables, "UDIF property list has no block maps")

        raw.truncate(sectors * SECTOR)
        next_sector = 0
        stored_ranges = []
        master_crc = 0
        counts = collections.Counter()

        for entry in tables:
            m = entry["Data"]
            require(isinstance(m, bytes) and len(m) >= 204 and m[:4] == b"mish",
                    "Invalid UDIF mish block map")
            require(u32(m, 4) == 1, "Invalid UDIF block map version")
            first, count = u64(m, 8), u64(m, 16)
            base = u64(m, 24)
            runs = u32(m, 200)
            require(len(m) == 204 + runs * 40 and runs > 0, "Invalid UDIF block map length")
            require(first == next_sector and first + count <= sectors,
                    "Non-contiguous or out-of-range UDIF block map")
            cursor = 0
            crc = 0
            terminated = False
            for i in range(runs):
                kind, _, start, length, offset, packed_len = struct.unpack_from(
                    ">IIQQQQ", m, 204 + i * 40)
                require(not terminated, "Block data after UDIF terminator")
                if kind == 0xFFFFFFFF:
                    require(start == count and length == 0 and packed_len == 0,
                            "Invalid UDIF block map terminator")
                    terminated = True
                    continue
                if kind == 0x7FFFFFFE:
                    continue
                require(start == cursor and length > 0 and start + length <= count,
                        "Invalid UDIF chunk sector range")
                expected = length * SECTOR
                require(expected <= 128 * 1024 * 1024, "UDIF chunk is too large")
                raw.seek((first + start) * SECTOR)
                if kind in (0, 2):
                    require(packed_len == 0, "Empty UDIF chunk contains data")
                    decoded = bytes(expected)
                else:
                    require(kind in (1, LZMA), f"Unexpected UDIF chunk type: {kind:#x}")
                    absolute = base + offset
                    require(absolute + packed_len <= data_len and packed_len > 0,
                            "UDIF chunk exceeds data fork")
                    stored_ranges.append((absolute, absolute + packed_len))
                    image.seek(data_off + absolute)
                    packed = image.read(packed_len)
                    if kind == LZMA:
                        decoder = lzma.LZMADecompressor(format=lzma.FORMAT_XZ)
                        decoded = decoder.decompress(packed, max_length=expected + 1)
                        require(decoder.eof and not decoder.unused_data,
                                "Invalid or oversized XZ stream")
                    else:
                        decoded = packed
                require(len(decoded) == expected, "UDIF chunk decompressed to wrong size")
                raw.write(decoded)
                if kind != 2:
                    crc = zlib.crc32(decoded, crc)
                counts[kind] += 1
                cursor += length
            require(terminated and cursor == count, "Incomplete UDIF block map")
            checksum(m, 64, crc, f"Partition {entry.get('Name', '')}")
            master_crc = zlib.crc32(m[72:76], master_crc)
            next_sector += count

        require(next_sector == sectors, "UDIF block maps do not cover the whole disk")
        checksum(k, 352, master_crc, "Master checksum")
        end = 0
        for start, stop in sorted(stored_ranges):
            require(start == end, "UDIF data fork has gaps or overlapping chunks")
            end = stop
        require(end == data_len, "UDIF data fork has unreferenced data")
        require(counts[LZMA] > 0, "DMG does not contain LZMA-compressed data")
        raw.flush()
        return sectors * SECTOR


def snapshot(root):
    result = {}

    def walk(directory, prefix):
        with os.scandir(directory) as entries:
            for entry in entries:
                name = f"{prefix}/{entry.name}" if prefix else entry.name
                st = entry.stat(follow_symlinks=False)
                path = Path(entry.path)
                if stat.S_ISLNK(st.st_mode):
                    result[name] = ("link", os.readlink(path))
                elif stat.S_ISDIR(st.st_mode):
                    result[name] = ("dir",)
                    walk(path, name)
                elif stat.S_ISREG(st.st_mode):
                    result[name] = ("file", st.st_mode & 0o777, path.read_bytes())
                else:
                    raise ValueError(f"Unsupported file type: {path}")

    walk(root, "")
    return result


def safe_name(name):
    require(name not in ("", ".", "..") and "/" not in name and "\0" not in name,
            f"Unsafe HFS+ entry name: {name!r}")
    return name


def extract(raw, disk_size, destination):
    header = Slice(raw, 0, disk_size)
    header.seek(SECTOR)
    gpt = bytearray(header.read(SECTOR))
    require(gpt[:8] == b"EFI PART", "Missing GPT header")
    header_size = struct.unpack_from("<I", gpt, 12)[0]
    require(92 <= header_size <= SECTOR, "Invalid GPT header size")
    expected_crc = struct.unpack_from("<I", gpt, 16)[0]
    gpt[16:20] = bytes(4)
    require(zlib.crc32(gpt[:header_size]) == expected_crc, "GPT header CRC32 mismatch")
    table_lba, count, entry_size = struct.unpack_from("<QII", gpt, 72)
    require(0 < count <= 4096 and 128 <= entry_size <= 4096, "Invalid GPT entries")
    header.seek(table_lba * SECTOR)
    table = header.read(count * entry_size)
    require(len(table) == count * entry_size and zlib.crc32(table) == struct.unpack_from("<I", gpt, 88)[0],
            "GPT partition table CRC32 mismatch")

    partitions = []
    hfs_guid = uuid.UUID("48465300-0000-11AA-AA11-00306543ECAC").bytes_le
    for i in range(count):
        entry = table[i * entry_size:(i + 1) * entry_size]
        if not any(entry[:16]):
            continue
        first, last = struct.unpack_from("<QQ", entry, 32)
        require(entry[:16] == hfs_guid, "GPT contains a non-HFS+ partition")
        require(2 <= first <= last < disk_size // SECTOR, "Invalid HFS+ partition bounds")
        partitions.append((first * SECTOR, (last - first + 1) * SECTOR))
    require(len(partitions) == 1, "Expected one HFS+ partition")

    volume_data = Slice(raw, *partitions[0])
    volume_data.seek(1024)
    require(volume_data.read(2) == b"H+", "Volume is not HFS+")
    volume = pyfshfs.volume()
    volume.open_file_object(volume_data)
    try:
        require(volume.get_name() == "UpgradeAll", "Unexpected HFS+ volume name")
        root = volume.get_root_directory()
        root_names = {root.get_sub_file_entry(i).get_name()
                      for i in range(root.get_number_of_sub_file_entries())}
        require(root_names == {"UpgradeAll.app", "Applications"},
                f"Unexpected DMG root contents: {sorted(root_names)}")

        if destination.exists():
            require(destination.is_dir() and not any(destination.iterdir()),
                    f"Extraction directory is not empty: {destination}")
        else:
            destination.mkdir(parents=True)

        seen = set()

        def copy(entry, target):
            mode = entry.get_file_mode()
            if stat.S_ISDIR(mode):
                identifier = entry.get_identifier()
                require(identifier not in seen, "Cyclic or duplicate HFS+ directory")
                seen.add(identifier)
                target.mkdir()
                for i in range(entry.get_number_of_sub_file_entries()):
                    child = entry.get_sub_file_entry(i)
                    copy(child, target / safe_name(child.get_name()))
                os.chmod(target, mode & 0o777)
            elif stat.S_ISLNK(mode):
                os.symlink(entry.get_symbolic_link_target(), target)
            elif stat.S_ISREG(mode):
                with target.open("xb") as out:
                    remaining = entry.get_size()
                    while remaining:
                        block = entry.read_buffer(min(remaining, 1024 * 1024))
                        require(block, f"Truncated HFS+ file: {target}")
                        out.write(block)
                        remaining -= len(block)
                os.chmod(target, mode & 0o777)
            else:
                raise ValueError(f"Unsupported HFS+ entry: {target}")

        for i in range(root.get_number_of_sub_file_entries()):
            child = root.get_sub_file_entry(i)
            copy(child, destination / safe_name(child.get_name()))
    finally:
        volume.close()

    link = destination / "Applications"
    require(link.is_symlink() and os.readlink(link) == "/Applications",
            "Applications must be a symlink to /Applications")
    app = destination / "UpgradeAll.app"
    for relative in ("Contents/Info.plist", "Contents/MacOS/UpgradeAll",
                     "Contents/MacOS/getter-cli", "Contents/Resources/AppIcon.icns",
                     "Contents/Frameworks/libapi_proxy.dylib"):
        path = app / relative
        require(not path.is_symlink() and path.is_file() and path.stat().st_size > 0,
                f"Missing or empty application file: {relative}")
    for executable in ("UpgradeAll", "getter-cli"):
        require(os.access(app / "Contents/MacOS" / executable, os.X_OK),
                f"Application file is not executable: {executable}")
    with (app / "Contents/Info.plist").open("rb") as f:
        info = plistlib.load(f)
    require(info.get("CFBundleExecutable") == "UpgradeAll"
            and info.get("CFBundlePackageType") == "APPL", "Invalid application Info.plist")


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("image", type=Path)
    parser.add_argument("destination", type=Path, help="empty directory for extracted contents")
    parser.add_argument("--source", type=Path, help="original staging directory to compare")
    args = parser.parse_args()
    with tempfile.TemporaryFile() as raw:
        disk_size = decode(args.image, raw)
        extract(raw, disk_size, args.destination)
    if args.source:
        actual, expected = snapshot(args.destination), snapshot(args.source)
        require(actual.keys() == expected.keys(),
                "Extracted DMG file list differs from the source: "
                + ", ".join(sorted(actual.keys() ^ expected.keys())[:20]))
        for name in expected:
            require(actual[name] == expected[name],
                    f"Extracted DMG content or permissions differ: {name}")
    print(f"Verified ULMO DMG: {args.image} ({args.image.stat().st_size} bytes)")


if __name__ == "__main__":
    main()
