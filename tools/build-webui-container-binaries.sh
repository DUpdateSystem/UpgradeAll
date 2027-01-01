#!/usr/bin/env bash
# Builds the upgradeall-webui launcher and getter-cli for one Linux container
# architecture and stages them for deploy/webui/Dockerfile:
#
#   <out>/<docker-arch>/upgradeall-webui
#   <out>/<docker-arch>/getter-cli
#
# Usage:
#   tools/build-webui-container-binaries.sh <amd64|arm64|riscv64> <out>
#
# All targets are cross-compiled with cargo-zigbuild against glibc 2.36 so the
# binaries run on the Debian base image on every architecture. Release profiles
# already use opt-level 3, LTO and a single codegen unit.
#
# Upstream LuaJIT does not support RISC-V yet, so riscv64 builds use the PLCT
# Lab LuaJIT RISC-V 64 port (LJRV), pinned by commit, through a temporary
# Cargo source patch. The lock files are restored afterwards.
set -euo pipefail

root=$(cd "$(dirname "$0")/.." && pwd)
arch=${1:?usage: tools/build-webui-container-binaries.sh <amd64|arm64|riscv64> <out>}
out=${2:?usage: tools/build-webui-container-binaries.sh <amd64|arm64|riscv64> <out>}

case "$arch" in
  amd64) rust_target=x86_64-unknown-linux-gnu ;;
  arm64) rust_target=aarch64-unknown-linux-gnu ;;
  riscv64) rust_target=riscv64gc-unknown-linux-gnu ;;
  *) echo "Unsupported arch: $arch" >&2; exit 1 ;;
esac
glibc=2.36

command -v cargo-zigbuild >/dev/null || { echo "cargo-zigbuild is required" >&2; exit 1; }
rustup target add "$rust_target" >/dev/null 2>&1 || true

getter_dir="$root/core-getter/src/main/rust/getter"
webui_dir="$root/core-getter/src/main/rust/upgradeall-webui"

export RUSTFLAGS="${RUSTFLAGS:--C debuginfo=0}"
# zig cc does not link libgcc's unwinder into the LuaJIT host tool, and the
# host strip cannot read foreign architectures.
export "CFLAGS_${rust_target//-/_}=-DLUAJIT_NO_UNWIND"
export TARGET_STRIP=true STRIP=true

locked=(--locked)
patch_args=()
if [[ "$arch" == riscv64 ]]; then
  ljrv_repo=https://github.com/plctlab/LuaJIT.git
  ljrv_commit=2c509ee67e20772bce3a11ce8f53b6b14b4980bb
  work=$(mktemp -d)
  cp "$getter_dir/Cargo.lock" "$work/getter.Cargo.lock"
  cp "$webui_dir/Cargo.lock" "$work/webui.Cargo.lock"
  cleanup() {
    cp "$work/getter.Cargo.lock" "$getter_dir/Cargo.lock"
    cp "$work/webui.Cargo.lock" "$webui_dir/Cargo.lock"
    rm -rf "$work"
  }
  trap cleanup EXIT
  git init -q "$work/ljrv"
  git -C "$work/ljrv" fetch -q --depth 1 "$ljrv_repo" "$ljrv_commit"
  git -C "$work/ljrv" checkout -q FETCH_HEAD
  test "$(git -C "$work/ljrv" rev-parse HEAD)" = "$ljrv_commit"

  lj_version=$(awk '/^name = "luajit-src"$/ { getline; sub(/^version = "/, ""); sub(/"$/, ""); print; exit }' "$getter_dir/Cargo.lock")
  test -n "$lj_version" || { echo "luajit-src not found in getter Cargo.lock" >&2; exit 1; }
  # cargo metadata unpacks downloaded crates, including on a fresh runner.
  crate_src=$(cd "$getter_dir" && cargo metadata --locked --format-version 1 --filter-platform "$rust_target" | python3 -c '
import json, os, sys
version = sys.argv[1]
for package in json.load(sys.stdin)["packages"]:
    if package["name"] == "luajit-src" and package["version"] == version:
        print(os.path.dirname(package["manifest_path"]))
        break
' "$lj_version")
  test -n "$crate_src" || { echo "luajit-src $lj_version sources not found" >&2; exit 1; }
  cp -r "$crate_src" "$work/luajit-src"
  chmod -R u+w "$work/luajit-src"
  rm -rf "$work/luajit-src/luajit2"
  cp -r "$work/ljrv" "$work/luajit-src/luajit2"
  rm -rf "$work/luajit-src/luajit2/.git"

  # The patched crate has no registry checksum, so the lock file changes.
  locked=()
  patch_args=(--config "patch.crates-io.luajit-src.path='$work/luajit-src'")
fi

verify_lock() {
  local dir=$1 original=$2
  python3 - "$original" "$dir/Cargo.lock" <<'PY'
import sys, tomllib

def packages(path):
    with open(path, "rb") as f:
        data = tomllib.load(f)
    result = []
    for package in data.get("package", []):
        if package.get("name") == "luajit-src":
            package.pop("source", None)
            package.pop("checksum", None)
        result.append(package)
    return sorted(result, key=repr)

if packages(sys.argv[1]) != packages(sys.argv[2]):
    sys.exit(f"Unexpected dependency changes in {sys.argv[2]}")
PY
}

(cd "$getter_dir" && cargo zigbuild "${locked[@]}" --release -p getter-cli --bin getter-cli --target "$rust_target.$glibc" "${patch_args[@]}")
(cd "$webui_dir" && cargo zigbuild "${locked[@]}" --release --target "$rust_target.$glibc" "${patch_args[@]}")
if [[ "$arch" == riscv64 ]]; then
  verify_lock "$getter_dir" "$work/getter.Cargo.lock"
  verify_lock "$webui_dir" "$work/webui.Cargo.lock"
fi

mkdir -p "$out/$arch"
install -m 0755 "$getter_dir/target/$rust_target/release/getter-cli" "$out/$arch/getter-cli"
install -m 0755 "$webui_dir/target/$rust_target/release/upgradeall-webui" "$out/$arch/upgradeall-webui"
file "$out/$arch/upgradeall-webui" "$out/$arch/getter-cli" || true
