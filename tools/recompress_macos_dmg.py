#!/usr/bin/env python3
"""Recompress a dmgr-created ULMO image with liblzma's extreme preset."""

import argparse
import lzma
import os
import plistlib
import struct
import sys
import tempfile
import zlib
from concurrent.futures import ProcessPoolExecutor
from pathlib import Path

sys.dont_write_bytecode = True

from verify_macos_dmg import LZMA, SECTOR, decode, require, u32, u64

# macOS supports ULMO chunks up to 4 MiB.
CHUNK_BYTES = 4 * 1024 * 1024


def encode_chunk(data):
    packed = lzma.compress(
        data,
        format=lzma.FORMAT_XZ,
        check=lzma.CHECK_NONE,
        preset=9 | lzma.PRESET_EXTREME,
    )
    if len(packed) < len(data):
        return LZMA, packed
    return 1, data


def recompress(source, destination):
    data = source.read_bytes()
    with tempfile.TemporaryFile() as raw:
        decode(source, raw)
        trailer = bytearray(data[-512:])
        xml_off, xml_len = u64(trailer, 216), u64(trailer, 224)
        plist = plistlib.loads(data[xml_off:xml_off + xml_len])

        pieces = []
        jobs = []
        for entry in plist["resource-fork"]["blkx"]:
            m = bytearray(entry["Data"])
            first, count = u64(m, 8), u64(m, 16)
            runs = [
                struct.unpack_from(">IIQQQQ", m, 204 + i * 40)
                for i in range(u32(m, 200))
            ]
            segments = []

            def add_data(start, length):
                sector = start
                end = start + length
                while sector < end:
                    n = min(CHUNK_BYTES // SECTOR, end - sector)
                    raw.seek((first + sector) * SECTOR)
                    block = raw.read(n * SECTOR)
                    require(len(block) == n * SECTOR, "Truncated raw disk")
                    if block.count(0) == len(block):
                        segments.append((0, sector, n, None))
                    else:
                        segments.append((LZMA, sector, n, len(jobs)))
                        jobs.append(block)
                    sector += n

            pending_start = None
            pending_end = 0
            for kind, comment, start, length, _, _ in runs:
                if kind == 0xFFFFFFFF:
                    break
                if kind == 0x7FFFFFFE:
                    continue
                if kind in (0, 2):
                    if pending_start is not None:
                        add_data(pending_start, pending_end - pending_start)
                        pending_start = None
                    segments.append((kind, start, length, None))
                else:
                    if pending_start is None:
                        pending_start = start
                    pending_end = start + length
            if pending_start is not None:
                add_data(pending_start, pending_end - pending_start)
            pieces.append((entry, m, count, segments))

        # Extreme LZMA uses roughly 700 MiB per worker.
        workers = min(4, os.cpu_count() or 1, max(1, len(jobs)))
        out = bytearray()
        with ProcessPoolExecutor(max_workers=workers) as pool:
            encoded = iter(pool.map(encode_chunk, jobs))
            for entry, m, count, segments in pieces:
                struct.pack_into(">Q", m, 24, 0)
                if count:
                    struct.pack_into(">I", m, 32, max(u32(m, 32), (CHUNK_BYTES // SECTOR) * 2 + 1))
                new_runs = bytearray()
                for kind, start, length, job in segments:
                    if job is None:
                        # Zero/ignore entries carry no stored data.
                        offset, payload = len(out), b""
                    else:
                        kind, payload = next(encoded)
                        offset = len(out)
                        out.extend(payload)
                    new_runs.extend(struct.pack(
                        ">IIQQQQ", kind, 0, start, length, offset, len(payload)))
                new_runs.extend(struct.pack(">IIQQQQ", 0xFFFFFFFF, 0, count, 0, len(out), 0))
                struct.pack_into(">I", m, 200, len(segments) + 1)
                entry["Data"] = bytes(m[:204] + new_runs)

        xml = plistlib.dumps(plist, fmt=plistlib.FMT_XML, sort_keys=False)
        struct.pack_into(">Q", trailer, 32, len(out))
        struct.pack_into(">I", trailer, 88, zlib.crc32(out))
        struct.pack_into(">Q", trailer, 216, len(out))
        struct.pack_into(">Q", trailer, 224, len(xml))
        destination.write_bytes(bytes(out) + xml + bytes(trailer))
        # The partition contents and ignored regions are unchanged, so the
        # original partition and master checksums remain valid.


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("source", type=Path)
    parser.add_argument("destination", type=Path)
    args = parser.parse_args()
    require(args.source.resolve() != args.destination.resolve(),
            "Source and destination must be different files")
    recompress(args.source, args.destination)
    if args.source.stat().st_size < args.destination.stat().st_size:
        args.destination.write_bytes(args.source.read_bytes())
    print(f"LZMA DMG: {args.source.stat().st_size} -> {args.destination.stat().st_size} bytes")


if __name__ == "__main__":
    main()
