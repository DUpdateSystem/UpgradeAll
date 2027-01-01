#!/usr/bin/env python3
"""Check that APK DEX files define the classes and methods Rust calls via JNI."""

import struct
import sys
import zipfile

REQUIRED = {
    "Lorg/rustls/platformverifier/CertificateVerifier;": {"verifyCertificateChain"},
    "Lnet/xzos/upgradeall/getter/NativeLib;": {"initializeBridge", "startup", "jsonRpc", "runtimeOperation"},
}


def uleb(data: bytes, offset: int) -> tuple[int, int]:
    value = 0
    shift = 0
    while True:
        byte = data[offset]
        offset += 1
        value |= (byte & 0x7F) << shift
        if not byte & 0x80:
            return value, offset
        shift += 7


def defined_methods(data: bytes) -> dict[str, set[str]]:
    if not data.startswith(b"dex\n"):
        raise ValueError("Invalid DEX file")

    def u32(offset: int) -> int:
        return struct.unpack_from("<I", data, offset)[0]

    def string(index: int) -> str:
        _, offset = uleb(data, u32(u32(60) + index * 4))
        end = data.index(b"\x00", offset)
        return data[offset:end].decode("utf-8", errors="replace")

    def type_name(index: int) -> str:
        return string(u32(u32(68) + index * 4))

    result: dict[str, set[str]] = {}
    classes = u32(96)
    class_offset = u32(100)
    for i in range(classes):
        base = class_offset + i * 32
        name = type_name(u32(base))
        if name not in REQUIRED:
            continue
        methods = result.setdefault(name, set())
        offset = u32(base + 24)
        if not offset:
            continue
        counts = []
        for _ in range(4):
            count, offset = uleb(data, offset)
            counts.append(count)
        for _ in range(counts[0] + counts[1]):
            _, offset = uleb(data, offset)
            _, offset = uleb(data, offset)
        for count in counts[2:]:
            method_index = 0
            for _ in range(count):
                delta, offset = uleb(data, offset)
                method_index += delta
                _, offset = uleb(data, offset)
                _, offset = uleb(data, offset)
                _, _, name_index = struct.unpack_from("<HHI", data, u32(92) + method_index * 8)
                methods.add(string(name_index))
    return result


def verify(path: str) -> list[str]:
    found: dict[str, set[str]] = {}
    with zipfile.ZipFile(path) as archive:
        for name in archive.namelist():
            if name.startswith("classes") and name.endswith(".dex") and "/" not in name:
                for cls, methods in defined_methods(archive.read(name)).items():
                    found.setdefault(cls, set()).update(methods)
    errors = []
    for cls, methods in REQUIRED.items():
        if cls not in found:
            errors.append(f"{path}: missing class {cls}")
        else:
            for method in sorted(methods - found[cls]):
                errors.append(f"{path}: missing method {cls}->{method}")
    return errors


def main() -> int:
    if len(sys.argv) < 2:
        print(f"usage: {sys.argv[0]} <apk> [apk ...]", file=sys.stderr)
        return 2
    errors = []
    for path in sys.argv[1:]:
        current = verify(path)
        errors.extend(current)
        if not current:
            print(f"{path}: native bridge and Android TLS verifier are present")
    for error in errors:
        print(error, file=sys.stderr)
    return 1 if errors else 0


if __name__ == "__main__":
    raise SystemExit(main())
