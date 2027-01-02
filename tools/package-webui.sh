#!/usr/bin/env bash
# Packages the UpgradeAll Web UI for one desktop platform.
#
# The archive contains the upgradeall-webui launcher, the getter-cli binary it
# uses to start the per-device getter daemon, and the Flutter Web UI files:
#
#   UpgradeAll-webui-<os>-<arch>/
#     upgradeall-webui[.exe]
#     getter-cli[.exe]
#     web/index.html ...
#     README.txt
#
# Unix archives are tar.xz compressed with xz -9e; Windows archives are zip
# archives compressed at maximum level.
#
# Usage:
#   tools/package-webui.sh <os> <arch>
#     os:   linux | windows | macos | freebsd
#     arch: x86_64 | aarch64 (windows and macos also accept arm64)
#
# Environment:
#   WEBUI_SKIP_BUILD=1   reuse binaries and the web build that already exist
#   WEBUI_CROSS=1        cross-compile with cargo-zigbuild (required for macOS
#                        and FreeBSD when building on Linux)
set -euo pipefail

root=$(cd "$(dirname "$0")/.." && pwd)
os=${1:?usage: tools/package-webui.sh <os> <arch>}
arch=${2:?usage: tools/package-webui.sh <os> <arch>}

case "$arch" in
  x86_64|amd64) arch=x86_64 ;;
  aarch64|arm64) arch=aarch64 ;;
  *) echo "Unsupported arch: $arch" >&2; exit 1 ;;
esac

exe=""
case "$os" in
  linux) rust_target="$arch-unknown-linux-gnu" ;;
  freebsd) rust_target="$arch-unknown-freebsd" ;;
  macos)
    if [[ "$arch" == aarch64 ]]; then rust_target=aarch64-apple-darwin; else rust_target=x86_64-apple-darwin; fi
    ;;
  windows)
    exe=".exe"
    if [[ "$arch" == aarch64 ]]; then rust_target=aarch64-pc-windows-msvc; else rust_target=x86_64-pc-windows-msvc; fi
    ;;
  *) echo "Unsupported os: $os" >&2; exit 1 ;;
esac

out_arch=$arch
if [[ "$os" == windows || "$os" == macos ]] && [[ "$arch" == aarch64 ]]; then
  out_arch=arm64
fi
name="UpgradeAll-webui-$os-$out_arch"

getter_dir="$root/core-getter/src/main/rust/getter"
webui_dir="$root/core-getter/src/main/rust/upgradeall-webui"
web_dir="$root/app_flutter/build/web"
dist="$root/dist"

host_os=$(uname -s)
native=0
case "$host_os" in
  Linux) [[ "$os" == linux && "$arch" == "$(uname -m)" ]] && native=1 ;;
  Darwin) [[ "$os" == macos ]] && native=1 ;;
  FreeBSD) [[ "$os" == freebsd && "$arch" == "$(uname -m)" ]] && native=1 ;;
  MINGW*|MSYS*|CYGWIN*) [[ "$os" == windows ]] && native=1 ;;
esac
cross=${WEBUI_CROSS:-0}
if [[ "$native" == 0 ]]; then cross=1; fi

if [[ "${WEBUI_SKIP_BUILD:-0}" != 1 ]]; then
  if [[ ! -s "$web_dir/index.html" ]]; then
    (cd "$root" && node tools/package_web_ui.mjs)
  fi
  export RUSTFLAGS="${RUSTFLAGS:--C debuginfo=0}"
  target_flag=()
  if [[ "$cross" == 1 ]]; then
    command -v cargo-zigbuild >/dev/null || { echo "cargo-zigbuild is required for cross builds" >&2; exit 1; }
    build=(cargo zigbuild)
    rustup target add "$rust_target" >/dev/null 2>&1 || true
    target_flag=(--target "$rust_target")
    if [[ "$os" == macos ]]; then
      export TARGET_SYS=Darwin TARGET_STRIP=true STRIP=true
      export "CFLAGS_${rust_target//-/_}=-DLUAJIT_NO_UNWIND"
    fi
    if [[ "$os" == freebsd ]]; then
      # liblzma hides gettimeofday under _POSIX_C_SOURCE on FreeBSD, and the
      # host strip cannot read FreeBSD aarch64 objects.
      export TARGET_STRIP=true STRIP=true
      export "CFLAGS_${rust_target//-/_}=-DLUAJIT_NO_UNWIND -DHAVE_CLOCK_GETTIME=1"
    fi
  else
    build=(cargo build)
    if [[ "$os" == windows ]]; then
      if [[ "$arch" == aarch64 ]]; then
        export VSCMD_ARG_TGT_ARCH=arm64
      else
        export VSCMD_ARG_TGT_ARCH=x64
      fi
      target_flag=(--target "$rust_target")
    elif [[ "$os" == macos ]]; then
      rustup target add "$rust_target" >/dev/null 2>&1 || true
      target_flag=(--target "$rust_target")
    fi
  fi
  (cd "$getter_dir" && "${build[@]}" --locked --release -p getter-cli --bin getter-cli "${target_flag[@]}")
  (cd "$webui_dir" && "${build[@]}" --locked --release "${target_flag[@]}")
fi

find_bin() {
  local base=$1 bin=$2
  local candidate
  local candidates=()
  if [[ "$os" == macos || "$os" == freebsd || "$os" == windows || "$cross" == 1 ]]; then
    candidates=("$base/target/$rust_target/release/$bin")
  else
    candidates=("$base/target/release/$bin")
  fi
  for candidate in "${candidates[@]}"; do
    if [[ -f "$candidate" ]]; then echo "$candidate"; return 0; fi
  done
  return 1
}
cli=$(find_bin "$getter_dir" "getter-cli$exe") || { echo "getter-cli$exe not built" >&2; exit 1; }
webui=$(find_bin "$webui_dir" "upgradeall-webui$exe") || { echo "upgradeall-webui$exe not built" >&2; exit 1; }
test -s "$web_dir/index.html" || { echo "Missing Flutter Web UI build at $web_dir" >&2; exit 1; }

stage="$dist/webui-stage-$name"
rm -rf "$stage"
mkdir -p "$stage/$name"
cp "$webui" "$stage/$name/upgradeall-webui$exe"
cp "$cli" "$stage/$name/getter-cli$exe"
cp -a "$web_dir" "$stage/$name/web"
chmod 0755 "$stage/$name/upgradeall-webui$exe" "$stage/$name/getter-cli$exe" || true

cat > "$stage/$name/README.txt" <<EOF
UpgradeAll Web UI ($os $out_arch)

Run ./upgradeall-webui (upgradeall-webui.exe on Windows) from this folder.
It serves the Web UI from ./web on http://127.0.0.1:6262 with a one-time
token and opens it in your browser. It connects to the per-device getter
daemon, starting one with the bundled getter-cli when none is running and
getter's daemon.auto_start setting allows it.

Options:
  --port <port>       Listening port (overrides UPA_WEBUI_PORT and the saved webui_port)
  --web-dir <dir>     Directory containing the Web UI files
  --data-dir <dir>    getter data directory
  --no-open           Do not open the browser
  --bind <ip>         Bind address (default 127.0.0.1)
  --expose            Listen on all interfaces (0.0.0.0)

The getter daemon can also be run in the foreground, for example under a
service manager: ./getter-cli daemon
EOF

mkdir -p "$dist"
if [[ "$os" == windows ]]; then
  archive="$name.zip"
  rm -f "$dist/$archive"
  if command -v 7z >/dev/null; then
    (cd "$stage" && 7z a -tzip -mx=9 -mfb=258 -mpass=15 "$dist/$archive" "$name" >/dev/null)
  else
    (cd "$stage" && zip -q -9 -r "$dist/$archive" "$name")
  fi
else
  archive="$name.tar.xz"
  rm -f "$dist/$archive"
  if tar --version 2>/dev/null | grep -qi gnu; then
    tar -C "$stage" --sort=name --owner=0 --group=0 --numeric-owner -cf - "$name" | xz -9e -T1 > "$dist/$archive"
  else
    tar -C "$stage" -cf - "$name" | xz -9e -T1 > "$dist/$archive"
  fi
fi
rm -rf "$stage"
(cd "$dist" && if command -v sha256sum >/dev/null 2>&1; then sha256sum "$archive"; else shasum -a 256 "$archive"; fi > "$archive.sha256")
ls -lh "$dist/$archive"
