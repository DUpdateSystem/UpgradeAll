#!/usr/bin/env python3
"""Build the Flutter Linux release and create a .tar.xz distribution archive."""

import argparse
import lzma
import os
import platform
import shutil
import subprocess
import tarfile
import tempfile
from pathlib import Path

ROOT = Path(__file__).resolve().parent.parent


def source_timestamp() -> int:
    value = os.environ.get("SOURCE_DATE_EPOCH")
    if value is not None:
        return int(value)
    result = subprocess.run(
        ["git", "log", "-1", "--format=%ct"],
        cwd=ROOT,
        stdout=subprocess.PIPE,
        text=True,
        check=False,
    )
    return int(result.stdout.strip()) if result.returncode == 0 and result.stdout.strip() else 0


def write_archive(output: Path, name: str, files: dict) -> None:
    """Write a deterministic archive. Compression affects download size only."""
    output.parent.mkdir(parents=True, exist_ok=True)
    timestamp = source_timestamp()

    def add(tar: tarfile.TarFile, path: Path, arcname: str) -> None:
        info = tar.gettarinfo(str(path), arcname=arcname)
        info.uid = info.gid = 0
        info.uname = info.gname = ""
        info.mtime = timestamp
        info.pax_headers = {}
        if info.isdir():
            info.mode = 0o755
            tar.addfile(info)
            for child in sorted(path.iterdir(), key=lambda p: p.name):
                add(tar, child, f"{arcname}/{child.name}")
        elif info.issym():
            info.mode = 0o777
            tar.addfile(info)
        elif info.isfile():
            info.mode = 0o755 if info.mode & 0o111 else 0o644
            with path.open("rb") as source:
                tar.addfile(info, source)
        else:
            raise SystemExit(f"Unsupported file type: {path}")

    fd, temporary = tempfile.mkstemp(prefix=f".{name}-", suffix=".tmp", dir=output.parent)
    os.close(fd)
    try:
        with lzma.open(temporary, "wb", format=lzma.FORMAT_XZ, preset=9) as compressed:
            with tarfile.open(fileobj=compressed, mode="w", format=tarfile.PAX_FORMAT) as tar:
                directory = tarfile.TarInfo(name)
                directory.type = tarfile.DIRTYPE
                directory.mode = 0o755
                directory.mtime = timestamp
                tar.addfile(directory)
                for arcname, path in sorted(files.items()):
                    add(tar, Path(path), f"{name}/{arcname}")
        os.chmod(temporary, 0o644)
        os.replace(temporary, output)
    finally:
        if os.path.exists(temporary):
            os.unlink(temporary)


def strip_copy(bundle: Path) -> None:
    strip = shutil.which("llvm-strip") or shutil.which("strip")
    if strip is None:
        raise SystemExit("Packaging requires llvm-strip or GNU strip")
    for path in sorted(bundle.rglob("*")):
        if path.is_symlink() or not path.is_file():
            continue
        with path.open("rb") as source:
            is_elf = source.read(4) == b"\x7fELF"
        if is_elf:
            subprocess.run([strip, "--strip-unneeded", str(path)], check=True)


def main() -> None:
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("--output-dir", type=Path, default=ROOT / "dist")
    parser.add_argument(
        "--bundle",
        type=Path,
        help="Package an existing Linux release bundle instead of rebuilding it",
    )
    args = parser.parse_args()

    if platform.system() != "Linux":
        raise SystemExit("Linux packages must be built on Linux")
    machine = platform.machine().lower()
    flutter_arch = {"x86_64": "x64", "amd64": "x64", "aarch64": "arm64", "arm64": "arm64", "riscv64": "riscv64"}.get(machine)
    if flutter_arch is None:
        raise SystemExit(f"Unsupported Linux architecture: {machine}")

    app = ROOT / "app_flutter"
    if args.bundle is None:
        flutter = shutil.which("flutter")
        if flutter is None:
            raise SystemExit("flutter was not found in PATH")
        subprocess.run([flutter, "build", "linux", "--release"], cwd=app, check=True)
        bundle = app / "build" / "linux" / flutter_arch / "release" / "bundle"
    else:
        bundle = args.bundle.resolve()

    if not (bundle / "upgradeall").is_file() or not (bundle / "lib" / "libapp.so").is_file():
        raise SystemExit(f"Not a Flutter Linux release bundle: {bundle}")

    name = f"UpgradeAll-linux-{machine}"
    output = (args.output_dir / f"{name}.tar.xz").resolve()
    staging_parent = app / "build"
    staging_parent.mkdir(parents=True, exist_ok=True)
    with tempfile.TemporaryDirectory(prefix="package-linux-", dir=staging_parent) as staging:
        copied = Path(staging) / "bundle"
        shutil.copytree(bundle, copied, symlinks=True)
        strip_copy(copied)
        files = {child.name: child for child in copied.iterdir()}
        files["LICENSE"] = ROOT / "LICENSE"
        write_archive(output, name, files)
    print(output)


if __name__ == "__main__":
    main()
