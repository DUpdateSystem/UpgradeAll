#!/usr/bin/env python3
"""Install checksum-verified libfshfs bindings for independent DMG verification."""

import hashlib
import io
import platform
import sys
import time
import urllib.request
import zipfile
from pathlib import Path

# Ubuntu 24.04 ships libfshfs 20201104, which crashes when closing an HFS+ volume.
WHEELS = {
    "x86_64": (
        "https://files.pythonhosted.org/packages/d5/c8/9d5dcf042d62381e7622ef4c895134b9740d5979c6c0cf873b6fa8069b37/libfshfs_python-20260922-cp312-cp312-manylinux2014_x86_64.manylinux_2_17_x86_64.manylinux_2_28_x86_64.whl",
        "f67e345d4db3164afc6ab0d4bd31ba2149070852b909c54e5cf3cfd86ae299b3",
    ),
    "aarch64": (
        "https://files.pythonhosted.org/packages/81/17/410b0b338b7ad349420e0c58b7297a6674ecc7848e7636789e2810c24ace/libfshfs_python-20260922-cp312-cp312-manylinux2014_aarch64.manylinux_2_17_aarch64.manylinux_2_28_aarch64.whl",
        "f049fdc9e083b0dfe5bb95b095104f32f0b6da7447a1f2adaa363740102b90de",
    ),
}


def main():
    if len(sys.argv) != 2:
        raise SystemExit(f"Usage: {sys.argv[0]} <install-directory>")
    if sys.implementation.name != "cpython" or sys.version_info[:2] != (3, 12):
        raise SystemExit(f"Pinned libfshfs wheel requires CPython 3.12, found {sys.version}")
    arch = platform.machine()
    if arch not in WHEELS:
        raise SystemExit(f"Unsupported architecture for pinned libfshfs wheel: {arch}")
    url, expected = WHEELS[arch]
    for attempt in range(3):
        try:
            with urllib.request.urlopen(url, timeout=60) as response:
                data = response.read()
            break
        except OSError:
            if attempt == 2:
                raise
            time.sleep(2)
    if hashlib.sha256(data).hexdigest() != expected:
        raise SystemExit("libfshfs wheel checksum mismatch")
    dest = Path(sys.argv[1])
    dest.mkdir(parents=True, exist_ok=True)
    with zipfile.ZipFile(io.BytesIO(data)) as wheel:
        wheel.extractall(dest)
    print(f"Installed libfshfs 20260922 in {dest}")


if __name__ == "__main__":
    main()
