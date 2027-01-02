#!/usr/bin/env bash
# Creates the macOS disk image on Linux from a signed UpgradeAll.app:
#
#   dist/UpgradeAll-macos-<arch>.dmg
#   dist/UpgradeAll-macos-<arch>.dmg.sha256
#
# Usage: tools/package-macos-dmg.sh <arm64|x86_64> <directory with UpgradeAll.app>
#
# Requires dmgr (tools/install-macos-dmg-tools.sh) and pyfshfs on PYTHONPATH
# (tools/install-macos-dmg-verifier.py).
set -euo pipefail

arch=${1:?usage: tools/package-macos-dmg.sh <arch> <app-directory>}
source_dir=${2:?usage: tools/package-macos-dmg.sh <arch> <app-directory>}
root=$(cd "$(dirname "$0")/.." && pwd)
work=$(mktemp -d)
trap 'rm -rf "$work"' EXIT

stage="$work/stage"
mkdir "$stage"
cp -a "$source_dir/UpgradeAll.app" "$stage/UpgradeAll.app"
# Keep the copied application readable and executable for every macOS user.
chmod -R u+rwX,go+rX,go-w "$stage/UpgradeAll.app"
ln -s /Applications "$stage/Applications"

archive="UpgradeAll-macos-$arch.dmg"
SOURCE_DATE_EPOCH=$(git -C "$root" log -1 --format=%ct) \
  dmgr create -o "$work/initial.dmg" -V UpgradeAll \
  --srcfolder "$stage" --filesystem hfs+ --layout gpt \
  --format ULMO --level 9 --owner 99:99 --no-xattrs --reproducible
python3 "$root/tools/recompress_macos_dmg.py" "$work/initial.dmg" "$work/$archive"
python3 "$root/tools/verify_macos_dmg.py" "$work/$archive" "$work/verify" --source "$stage"

mkdir -p "$root/dist"
mv "$work/$archive" "$root/dist/$archive"
cd "$root/dist"
sha256sum "$archive" > "$archive.sha256"
ls -lh "$archive" "$archive.sha256"
