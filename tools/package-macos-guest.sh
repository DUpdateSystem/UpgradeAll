#!/bin/bash
# Builds the macOS packages inside a macOS guest (iDroid) on a Linux arm64
# runner. The macos job in .github/workflows/release.yml calls it and then
# creates the disk image with tools/package-macos-dmg.sh.
#
# Usage: tools/package-macos-guest.sh <arm64|x86_64>
#
# Expects flutter, node and rustup-init in /work/tools. Writes:
#   dist/macos-app/UpgradeAll.app
#   dist/UpgradeAll-webui-macos-<arch>.tar.xz (and .sha256)
set -euo pipefail

arch=${1:?usage: tools/package-macos-guest.sh <arm64|x86_64>}
root=$(cd "$(dirname "$0")/.." && pwd)
cd "$root"

step() { echo "[${SECONDS}s] $1"; }

export LANG=en_US.UTF-8 CI=true
export PATH="/work/tools/flutter/bin:/work/tools/node/bin:$HOME/.cargo/bin:$PATH"
# The files belong to the Linux runner user, and the guest runs as root.
git config --global --add safe.directory '*'

step "Install Rust"
/work/tools/rustup-init -y --no-modify-path --profile minimal --default-toolchain stable
xcodebuild -version
cargo --version
flutter config --no-analytics
flutter --version

step "Build UpgradeAll.app"
export FLUTTER_XCODE_ARCHS="$arch" FLUTTER_XCODE_ONLY_ACTIVE_ARCH=NO
MACOS_ARCH="$arch" MACOS_APP_DIR="$root/dist/macos-app" tools/package-macos.sh
contents="$root/dist/macos-app/UpgradeAll.app/Contents"
for bin in MacOS/UpgradeAll MacOS/getter-cli Frameworks/libapi_proxy.dylib \
  Frameworks/App.framework/App Frameworks/FlutterMacOS.framework/FlutterMacOS; do
  lipo "$contents/$bin" -verify_arch "$arch"
done

step "Build the Web UI"
node tools/package_web_ui.mjs

step "Package the Web UI"
tools/package-webui.sh macos "$arch"
step "Done"
