#!/usr/bin/env bash
# Builds and packages the native UpgradeAll Flutter macOS app into a disk image:
#
#   dist/UpgradeAll-macos-<arch>.dmg
#   dist/UpgradeAll-macos-<arch>.dmg.sha256
#
# Runs on macOS (Apple Silicon or Intel). CI runs it in a macOS guest on Linux
# through tools/package-macos-guest.sh. Bundles:
#   - UpgradeAll.app (Flutter macOS release app)
#   - Contents/Frameworks/libapi_proxy.dylib (Rust FFI bridge)
#   - Contents/MacOS/getter-cli (Rust per-device getter daemon/CLI)
#
# Usage:
#   MACOS_ARCH=arm64 tools/package-macos.sh
#   MACOS_ARCH=x86_64 tools/package-macos.sh
#
# Environment:
#   MACOS_ARCH               arm64 | x86_64 (defaults to host uname -m)
#   MACOS_SKIP_RUST_BUILD=1  reuse existing Rust release binaries
#   MACOS_SKIP_FLUTTER_BUILD=1 reuse existing Flutter macOS release bundle
#   MACOS_APP_DIR=<dir>      write the signed UpgradeAll.app to <dir> and skip
#                            the disk image (hdiutil is missing in the CI guest)
set -euo pipefail

if [[ "$(uname -s)" != "Darwin" ]]; then
  echo "tools/package-macos.sh must be run on macOS (got $(uname -s))" >&2
  exit 1
fi

root=$(cd "$(dirname "$0")/.." && pwd)
arch="${MACOS_ARCH:-$(uname -m)}"
case "$arch" in
  arm64|aarch64)
    arch=arm64
    rust_target=aarch64-apple-darwin
    ;;
  x86_64|amd64)
    arch=x86_64
    rust_target=x86_64-apple-darwin
    ;;
  *)
    echo "Unsupported MACOS_ARCH: $arch (expected arm64 or x86_64)" >&2
    exit 1
    ;;
esac

dist="$root/dist"
api_proxy_dir="$root/core-getter/src/main/rust/api_proxy"
getter_dir="$root/core-getter/src/main/rust/getter"
flutter_dir="$root/app_flutter"

if [[ "${MACOS_SKIP_RUST_BUILD:-0}" != 1 ]]; then
  rustup target add "$rust_target" >/dev/null 2>&1 || true
  export RUSTFLAGS="${RUSTFLAGS:--C debuginfo=0}"
  cargo build --locked --release --target "$rust_target" \
    --manifest-path "$api_proxy_dir/Cargo.toml"
  cargo build --locked --release --target "$rust_target" \
    --manifest-path "$getter_dir/Cargo.toml" \
    -p getter-cli --bin getter-cli
fi

dylib="$api_proxy_dir/target/$rust_target/release/libapi_proxy.dylib"
cli="$getter_dir/target/$rust_target/release/getter-cli"
test -s "$dylib" || { echo "Missing libapi_proxy.dylib at $dylib" >&2; exit 1; }
test -x "$cli" || { echo "Missing getter-cli at $cli" >&2; exit 1; }

if [[ "${MACOS_SKIP_FLUTTER_BUILD:-0}" != 1 ]]; then
  (
    cd "$flutter_dir"
    flutter pub get
    flutter gen-l10n
    flutter build macos --release
  )
fi

built_app="$flutter_dir/build/macos/Build/Products/Release/UpgradeAll.app"
test -d "$built_app" || { echo "Missing Flutter macOS app bundle at $built_app" >&2; exit 1; }

work=$(mktemp -d "${TMPDIR:-/tmp}/upgradeall-macos-$arch.XXXXXX")
trap 'rm -rf "$work"' EXIT

stage="$work/stage"
mkdir -p "$stage"
ditto "$built_app" "$stage/UpgradeAll.app"
app="$stage/UpgradeAll.app"

# Thin universal Mach-O binaries inside the app bundle to the target arch so
# each architecture DMG carries only its own slice.
thin_if_universal() {
  local bin=$1
  [[ -f "$bin" ]] || return 0
  if lipo -info "$bin" 2>/dev/null | grep -q "Architectures in the fat file"; then
    if lipo -info "$bin" 2>/dev/null | grep -qw "$arch"; then
      lipo -thin "$arch" "$bin" -output "$bin.thin"
      mv "$bin.thin" "$bin"
    fi
  fi
}

thin_if_universal "$app/Contents/MacOS/UpgradeAll"
thin_if_universal "$app/Contents/Frameworks/App.framework/Versions/A/App"
thin_if_universal "$app/Contents/Frameworks/FlutterMacOS.framework/Versions/A/FlutterMacOS"

# Bundle Rust native bridge and getter-cli inside the .app bundle.
mkdir -p "$app/Contents/Frameworks" "$app/Contents/MacOS"
cp "$dylib" "$app/Contents/Frameworks/libapi_proxy.dylib"
chmod 0755 "$app/Contents/Frameworks/libapi_proxy.dylib"
install_name_tool -id "@rpath/libapi_proxy.dylib" "$app/Contents/Frameworks/libapi_proxy.dylib"

cp "$cli" "$app/Contents/MacOS/getter-cli"
chmod 0755 "$app/Contents/MacOS/getter-cli"

# Ad-hoc sign bundled binaries and the app bundle with Release entitlements
# (App Sandbox disabled so UpgradeAll can run external package managers).
entitlements="$flutter_dir/macos/Runner/Release.entitlements"
codesign --force --sign - "$app/Contents/Frameworks/libapi_proxy.dylib"
codesign --force --sign - "$app/Contents/MacOS/getter-cli"
codesign --force --deep --sign - --entitlements "$entitlements" "$app"
codesign --verify --deep --strict "$app"

if [[ -n "${MACOS_APP_DIR:-}" ]]; then
  rm -rf "$MACOS_APP_DIR/UpgradeAll.app"
  mkdir -p "$MACOS_APP_DIR"
  ditto "$app" "$MACOS_APP_DIR/UpgradeAll.app"
  exit 0
fi

ln -s /Applications "$stage/Applications"

mkdir -p "$dist"
archive="UpgradeAll-macos-$arch.dmg"
rm -f "$dist/$archive" "$dist/$archive.sha256"

if ! hdiutil create -volname "UpgradeAll" -srcfolder "$stage" -ov -format ULMO "$dist/$archive"; then
  hdiutil create -volname "UpgradeAll" -srcfolder "$stage" -ov -format UDZO "$dist/$archive"
fi

(cd "$dist" && shasum -a 256 "$archive" > "$archive.sha256")
ls -lh "$dist/$archive" "$dist/$archive.sha256"
