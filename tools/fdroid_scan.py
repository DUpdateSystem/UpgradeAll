#!/usr/bin/env python3
"""Apply the draft F-Droid recipe to a copy of the source tree and scan it.

Requires fdroidserver and PyYAML. Usage:
    python tools/fdroid_scan.py [path/to/foss.apk ...]
"""
import logging
import os
import shutil
import subprocess
import sys
import tempfile
from pathlib import Path

import yaml
from fdroidserver import common, metadata, scanner

ROOT = Path(__file__).resolve().parent.parent
RECIPE = ROOT / "docs/release/fdroiddata-net.xzos.upgradeall.yml"


def remove(root: Path, entry: str) -> None:
    path = Path(os.path.normpath(root / entry))
    if root != path and root not in path.parents:
        raise SystemExit(f"path escapes the source tree: {entry}")
    if path.is_symlink() or path.is_file():
        path.unlink()
    elif path.is_dir():
        shutil.rmtree(path)
    else:
        raise SystemExit(f"recipe path does not exist: {entry}")
    print(f"removed {entry}")


def main() -> int:
    logging.basicConfig(level=logging.INFO, format="%(levelname)s: %(message)s")
    recipe = yaml.safe_load(RECIPE.read_text())
    builds = recipe.get("Builds") or []
    if not builds:
        raise SystemExit("recipe has no Builds entry")

    files = subprocess.check_output(
        ["git", "ls-files", "--recurse-submodules", "-z"], cwd=ROOT
    ).split(b"\0")
    # Include files that are new but not yet added, for local runs.
    untracked = subprocess.check_output(
        ["git", "ls-files", "--others", "--exclude-standard", "-z"], cwd=ROOT
    ).split(b"\0")

    failures = 0
    with tempfile.TemporaryDirectory(prefix="fdroid-scan-") as tmp:
        tmpdir = Path(tmp)
        original = Path.cwd()
        try:
            os.chdir(tmpdir)
            common.get_config()
            for index, entry in enumerate(builds):
                tree = tmpdir / f"source-{index}"
                tree.mkdir()
                for raw in files + untracked:
                    if not raw:
                        continue
                    rel = os.fsdecode(raw)
                    src = ROOT / rel
                    dst = tree / rel
                    if not src.exists() and not src.is_symlink():
                        continue
                    dst.parent.mkdir(parents=True, exist_ok=True)
                    if src.is_symlink():
                        dst.symlink_to(os.readlink(src))
                    elif src.is_file():
                        shutil.copy2(src, dst)

                for path in entry.get("rm") or []:
                    remove(tree, path)

                build = metadata.Build()
                build.scanignore = list(entry.get("scanignore") or [])
                # The vendored Cargo directory only exists during the F-Droid
                # build itself, so skip scan-time deletions that are absent here.
                build.scandelete = []
                for path in entry.get("scandelete") or []:
                    if (tree / path).exists():
                        build.scandelete.append(path)
                    else:
                        print(f"scandelete path absent from source checkout: {path}")

                count = scanner.scan_source(str(tree), build)
                print(f"fdroid scanner source scan: {count} problems found")
                failures += count

            for apk in sys.argv[1:]:
                count = scanner.scan_binary(str(original / apk))
                print(f"fdroid scanner APK scan ({apk}): {count} problems found")
                failures += count
        finally:
            os.chdir(original)
    return 1 if failures else 0


if __name__ == "__main__":
    sys.exit(main())
