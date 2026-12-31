#!/usr/bin/env bash
# Install the pinned dmgr release used to create macOS disk images on Linux.
# Usage: tools/install-macos-dmg-tools.sh [install-directory]
set -euo pipefail

version=v0.1.1
dest=${1:-"$HOME/.local/bin"}
case "$(uname -m)" in
  x86_64|amd64)
    target=x86_64-unknown-linux-musl
    digest=67b4f367b8579e080d718f63a8eb09c6d82431824c0f467bb9064ce9ede3307c
    ;;
  aarch64|arm64)
    target=aarch64-unknown-linux-musl
    digest=8c3eae6ef40c1cf57a5ef4ca33f48e1803a4f895fc951eaa5b8a54141bbaeaa3
    ;;
  *)
    echo "Unsupported Linux architecture: $(uname -m)" >&2
    exit 1
    ;;
esac

name="dmgr-cli-$version-$target"
work=$(mktemp -d)
trap 'rm -rf "$work"' EXIT
curl -fsSL --retry 3 -o "$work/$name.tar.gz" \
  "https://github.com/WorriedArrow/dmgr/releases/download/$version/$name.tar.gz"
echo "$digest  $work/$name.tar.gz" | sha256sum -c -
tar -xzf "$work/$name.tar.gz" -C "$work"
mkdir -p "$dest"
install -m 0755 "$work/$name/dmgr" "$dest/dmgr"
"$dest/dmgr" --version
