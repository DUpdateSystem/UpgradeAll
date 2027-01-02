#!/usr/bin/env bash
# Cross-packages UpgradeAll for macOS (arm64 or x86_64) entirely on Linux
# without requiring a GitHub macOS runner or Xcode.
#
# Prerequisites on the Linux host:
#   - rustc + rustup target add aarch64-apple-darwin x86_64-apple-darwin
#   - zig + cargo-zigbuild on PATH
#   - Flutter Web UI built in app_flutter/build/web (e.g. via tools/package_web_ui.mjs)
#   - dmgr (install with tools/install-macos-dmg-tools.sh)
#   - libfshfs Python bindings, version 20240501 or newer (libfshfs-python)
#
# Usage:
#   MACOS_ARCH=arm64 tools/package-macos.sh
#   MACOS_ARCH=x86_64 tools/package-macos.sh
set -euo pipefail

root=$(cd "$(dirname "$0")/.." && pwd)
arch=${MACOS_ARCH:-arm64}

case "$arch" in
  arm64|aarch64)
    arch=arm64
    rust_target=aarch64-apple-darwin
    cflags_env=CFLAGS_aarch64_apple_darwin
    linker_env=CARGO_TARGET_AARCH64_APPLE_DARWIN_LINKER
    file_arch=arm64
    ;;
  x86_64|amd64)
    arch=x86_64
    rust_target=x86_64-apple-darwin
    cflags_env=CFLAGS_x86_64_apple_darwin
    linker_env=CARGO_TARGET_X86_64_APPLE_DARWIN_LINKER
    file_arch=x86_64
    ;;
  *)
    echo "Unsupported MACOS_ARCH: $arch (expected arm64 or x86_64)" >&2
    exit 1
    ;;
esac

web_dir="$root/app_flutter/build/web"
if [[ ! -s "$web_dir/index.html" ]]; then
  echo "Missing Flutter Web UI build at $web_dir/index.html (run node tools/package_web_ui.mjs first)" >&2
  exit 1
fi

command -v dmgr >/dev/null || {
  echo "Missing dmgr (install with tools/install-macos-dmg-tools.sh)" >&2
  exit 1
}
python3 - <<'PY'
import lzma
import sys
import pyfshfs

if int(pyfshfs.get_version()) < 20240501:
    sys.exit(
        f"libfshfs {pyfshfs.get_version()} is too old and may crash; "
        "install libfshfs-python 20240501 or newer"
    )
PY
zig_bin=$(command -v zig)
zig_dir=$(cd "$(dirname "$zig_bin")" && pwd)
zig_lib_system=$(find "$zig_dir" -path '*/lib/libc/darwin/libSystem.tbd' -type f | head -n 1 || true)
if [[ -z "$zig_lib_system" ]]; then
  echo "Could not locate libSystem.tbd inside Zig installation ($zig_dir)" >&2
  exit 1
fi

rustc_sysroot=$(rustc --print sysroot)
host_triple=$(rustc -vV | awk '/^host:/ {print $2}')
rust_lld="$rustc_sysroot/lib/rustlib/$host_triple/bin/rust-lld"
if [[ ! -x "$rust_lld" ]]; then
  echo "Could not locate rust-lld at $rust_lld" >&2
  exit 1
fi

work=$(mktemp -d)
trap 'rm -rf "$work"' EXIT

# Build minimal Text-Based Stub (.tbd) SDK tree for macOS system libraries & frameworks.
sdk="$work/macos-sdk"
mkdir -p "$sdk/usr/lib" \
         "$sdk/System/Library/Frameworks/Security.framework" \
         "$sdk/System/Library/Frameworks/CoreFoundation.framework"

cp "$zig_lib_system" "$sdk/usr/lib/libSystem.tbd"
ln -sf libSystem.tbd "$sdk/usr/lib/libc.tbd"
ln -sf libSystem.tbd "$sdk/usr/lib/libm.tbd"

cat > "$sdk/usr/lib/libiconv.tbd" <<'EOF'
--- !tapi-tbd
tbd-version:     4
targets:         [ x86_64-macos, arm64-macos ]
install-name:    '/usr/lib/libiconv.2.dylib'
exports:
  - targets:         [ x86_64-macos, arm64-macos ]
    symbols:
      - _iconv
      - _iconv_close
      - _iconv_open
      - _iconvctl
      - _libiconv
      - _libiconv_close
      - _libiconv_open
...
EOF

cat > "$sdk/System/Library/Frameworks/Security.framework/Security.tbd" <<'EOF'
--- !tapi-tbd
tbd-version:     4
targets:         [ x86_64-macos, arm64-macos ]
install-name:    '/System/Library/Frameworks/Security.framework/Versions/A/Security'
exports:
  - targets:         [ x86_64-macos, arm64-macos ]
    symbols:
      - _SecCertificateCopyData
      - _SecCertificateCopySubjectSummary
      - _SecCertificateCreateWithData
      - _SecCopyErrorMessageString
      - _SecItemCopyMatching
      - _SecPolicyCreateSSL
      - _SecTrustCopyAnchorCertificates
      - _SecTrustCreateWithCertificates
      - _SecTrustEvaluateWithError
      - _SecTrustSetAnchorCertificates
      - _SecTrustSetAnchorCertificatesOnly
      - _SecTrustSetOCSPResponse
      - _SecTrustSetVerifyDate
      - _SecTrustSettingsCopyCertificates
      - _SecTrustSettingsCopyTrustSettings
...
EOF

cat > "$sdk/System/Library/Frameworks/CoreFoundation.framework/CoreFoundation.tbd" <<'EOF'
--- !tapi-tbd
tbd-version:     4
targets:         [ x86_64-macos, arm64-macos ]
install-name:    '/System/Library/Frameworks/CoreFoundation.framework/Versions/A/CoreFoundation'
exports:
  - targets:         [ x86_64-macos, arm64-macos ]
    symbols:
      - _CFArrayCreate
      - _CFArrayGetCount
      - _CFArrayGetTypeID
      - _CFArrayGetValueAtIndex
      - _CFDataCreate
      - _CFDataGetBytePtr
      - _CFDataGetLength
      - _CFDataGetTypeID
      - _CFDateCreate
      - _CFDictionaryGetTypeID
      - _CFDictionaryGetValue
      - _CFDictionaryGetValueIfPresent
      - _CFEqual
      - _CFErrorCopyDescription
      - _CFErrorGetCode
      - _CFGetTypeID
      - _CFHash
      - _CFNumberGetTypeID
      - _CFNumberGetValue
      - _CFRelease
      - _CFRetain
      - _CFStringCreateWithBytes
      - _CFStringCreateWithBytesNoCopy
      - _CFStringGetBytes
      - _CFStringGetCString
      - _CFStringGetCStringPtr
      - _CFStringGetLength
      - _CFStringGetTypeID
      - _kCFAbsoluteTimeIntervalSince1970
      - _kCFAllocatorDefault
      - _kCFAllocatorNull
      - _kCFTypeArrayCallBacks
      - _kCFTypeDictionaryKeyCallBacks
      - _kCFTypeDictionaryValueCallBacks
...
EOF

# Objective-C runtime and Foundation are used by newer getter providers.
mkdir -p "$sdk/System/Library/Frameworks/Foundation.framework"
cat > "$sdk/usr/lib/libobjc.tbd" <<'EOF'
--- !tapi-tbd
tbd-version:     4
targets:         [ x86_64-macos, arm64-macos ]
install-name:    '/usr/lib/libobjc.A.dylib'
exports:
  - targets:         [ x86_64-macos, arm64-macos ]
    symbols:
      - '__objc_msgForward'
      - '__objc_msgForward_stret'
      - '_class_addIvar'
      - '_class_addMethod'
      - '_class_addProperty'
      - '_class_addProtocol'
      - '_class_conformsToProtocol'
      - '_class_copyIvarList'
      - '_class_copyMethodList'
      - '_class_copyPropertyList'
      - '_class_copyProtocolList'
      - '_class_createInstance'
      - '_class_getClassMethod'
      - '_class_getClassVariable'
      - '_class_getImageName'
      - '_class_getInstanceMethod'
      - '_class_getInstanceSize'
      - '_class_getInstanceVariable'
      - '_class_getIvarLayout'
      - '_class_getMethodImplementation'
      - '_class_getMethodImplementation_stret'
      - '_class_getName'
      - '_class_getProperty'
      - '_class_getSuperclass'
      - '_class_getVersion'
      - '_class_getWeakIvarLayout'
      - '_class_isMetaClass'
      - '_class_replaceMethod'
      - '_class_replaceProperty'
      - '_class_respondsToSelector'
      - '_class_setIvarLayout'
      - '_class_setVersion'
      - '_class_setWeakIvarLayout'
      - '_imp_getBlock'
      - '_imp_implementationWithBlock'
      - '_imp_removeBlock'
      - '_ivar_getName'
      - '_ivar_getOffset'
      - '_ivar_getTypeEncoding'
      - '_method_copyArgumentType'
      - '_method_copyReturnType'
      - '_method_exchangeImplementations'
      - '_method_getArgumentType'
      - '_method_getDescription'
      - '_method_getImplementation'
      - '_method_getName'
      - '_method_getNumberOfArguments'
      - '_method_getReturnType'
      - '_method_getTypeEncoding'
      - '_method_invoke'
      - '_method_invoke_stret'
      - '_method_setImplementation'
      - '_objc_addExceptionHandler'
      - '_objc_alloc'
      - '_objc_allocWithZone'
      - '_objc_allocateClassPair'
      - '_objc_allocateProtocol'
      - '_objc_autorelease'
      - '_objc_autoreleasePoolPop'
      - '_objc_autoreleasePoolPush'
      - '_objc_autoreleaseReturnValue'
      - '_objc_begin_catch'
      - '_objc_constructInstance'
      - '_objc_copyClassList'
      - '_objc_copyClassNamesForImage'
      - '_objc_copyImageNames'
      - '_objc_copyProtocolList'
      - '_objc_copyWeak'
      - '_objc_destroyWeak'
      - '_objc_destructInstance'
      - '_objc_disposeClassPair'
      - '_objc_duplicateClass'
      - '_objc_end_catch'
      - '_objc_enumerationMutation'
      - '_objc_exception_rethrow'
      - '_objc_exception_throw'
      - '_objc_exception_try_enter'
      - '_objc_exception_try_exit'
      - '_objc_getAssociatedObject'
      - '_objc_getClass'
      - '_objc_getClassList'
      - '_objc_getFutureClass'
      - '_objc_getMetaClass'
      - '_objc_getProtocol'
      - '_objc_getRequiredClass'
      - '_objc_initWeak'
      - '_objc_loadWeak'
      - '_objc_loadWeakRetained'
      - '_objc_lookUpClass'
      - '_objc_moveWeak'
      - '_objc_msgSend'
      - '_objc_msgSendSuper'
      - '_objc_msgSendSuper_stret'
      - '_objc_msgSend_fp2ret'
      - '_objc_msgSend_fpret'
      - '_objc_msgSend_stret'
      - '_objc_msg_lookup'
      - '_objc_msg_lookup_stret'
      - '_objc_msg_lookup_super'
      - '_objc_msg_lookup_super_stret'
      - '_objc_registerClassPair'
      - '_objc_registerProtocol'
      - '_objc_release'
      - '_objc_removeAssociatedObjects'
      - '_objc_removeExceptionHandler'
      - '_objc_retain'
      - '_objc_retainAutorelease'
      - '_objc_retainAutoreleaseReturnValue'
      - '_objc_retainAutoreleasedReturnValue'
      - '_objc_retainBlock'
      - '_objc_setAssociatedObject'
      - '_objc_setEnumerationMutationHandler'
      - '_objc_setExceptionMatcher'
      - '_objc_setExceptionPreprocessor'
      - '_objc_setForwardHandler'
      - '_objc_setUncaughtExceptionHandler'
      - '_objc_storeStrong'
      - '_objc_storeWeak'
      - '_objc_sync_enter'
      - '_objc_sync_exit'
      - '_objc_terminate'
      - '_object_copy'
      - '_object_dispose'
      - '_object_getClass'
      - '_object_getClassName'
      - '_object_getIndexedIvars'
      - '_object_getInstanceVariable'
      - '_object_getIvar'
      - '_object_isClass'
      - '_object_setClass'
      - '_object_setInstanceVariable'
      - '_object_setIvar'
      - '_property_copyAttributeList'
      - '_property_copyAttributeValue'
      - '_property_getAttributes'
      - '_property_getName'
      - '_protocol_addMethodDescription'
      - '_protocol_addProperty'
      - '_protocol_addProtocol'
      - '_protocol_conformsToProtocol'
      - '_protocol_copyMethodDescriptionList'
      - '_protocol_copyPropertyList'
      - '_protocol_copyProtocolList'
      - '_protocol_getMethodDescription'
      - '_protocol_getName'
      - '_protocol_getProperty'
      - '_protocol_isEqual'
      - '_sel_getName'
      - '_sel_getUid'
      - '_sel_isEqual'
      - '_sel_isMapped'
      - '_sel_registerName'
...
EOF

cat > "$sdk/System/Library/Frameworks/Foundation.framework/Foundation.tbd" <<'EOF'
--- !tapi-tbd
tbd-version:     4
targets:         [ x86_64-macos, arm64-macos ]
install-name:    '/System/Library/Frameworks/Foundation.framework/Versions/C/Foundation'
exports:
  - targets:         [ x86_64-macos, arm64-macos ]
    symbols:         [ _NSTemporaryDirectory, _NSHomeDirectory, _NSSearchPathForDirectoriesInDomains, _NSLog ]
...
EOF

linker_wrapper="$work/rust-lld-darwin.sh"
cat > "$linker_wrapper" <<WRAP
#!/usr/bin/env bash
exec "$rust_lld" "\$@" -syslibroot "$sdk" -L"$sdk/usr/lib" -F"$sdk/System/Library/Frameworks" -framework CoreFoundation -lobjc -adhoc_codesign
WRAP
chmod +x "$linker_wrapper"

manifest="$root/core-getter/src/main/rust/getter/Cargo.toml"
target_dir=${CARGO_TARGET_DIR:-"$root/core-getter/src/main/rust/getter/target"}

env \
  TARGET_SYS=Darwin \
  TARGET_STRIP=true \
  STRIP=true \
  "$cflags_env=-DLUAJIT_NO_UNWIND" \
  "$linker_env=$linker_wrapper" \
  RUSTFLAGS="-C linker-flavor=ld64.lld" \
  CARGO_TARGET_DIR="$target_dir" \
  cargo zigbuild --release --locked --manifest-path "$manifest" -p getter-cli --bin getter-cli --target "$rust_target"

bin="$target_dir/$rust_target/release/getter-cli"

# Optional: also cross-build the UpgradeAll Web UI launcher for the same target.
webui_bin=""
if [[ "${MACOS_BUILD_WEBUI:-0}" == 1 ]]; then
  webui_manifest="$root/core-getter/src/main/rust/upgradeall-webui/Cargo.toml"
  TARGET_SYS=Darwin TARGET_STRIP=true STRIP=true RUSTFLAGS='-C linker-flavor=ld64.lld' \
    env "$cflags_env=-DLUAJIT_NO_UNWIND" "$linker_env=$linker_wrapper" \
    cargo zigbuild --release --locked --manifest-path "$webui_manifest" --target "$rust_target"
  webui_bin="$root/core-getter/src/main/rust/upgradeall-webui/target/$rust_target/release/upgradeall-webui"
  if [[ ! -s "$webui_bin" ]]; then
    echo "Expected upgradeall-webui Mach-O binary not found: $webui_bin" >&2
    exit 1
  fi
fi
if [[ ! -s "$bin" ]]; then
  echo "Expected Mach-O binary not found: $bin" >&2
  exit 1
fi

# Verify Mach-O architecture, system-only dynamic libraries, and ad-hoc code signature.
file_desc=$(file "$bin")
echo "Mach-O binary: $file_desc"
if [[ "$file_desc" != *"Mach-O 64-bit"* || "$file_desc" != *"$file_arch"* ]]; then
  echo "Unexpected Mach-O architecture: $file_desc" >&2
  exit 1
fi

if command -v llvm-objdump >/dev/null 2>&1; then
  dylibs=$(llvm-objdump --macho --dylibs-used "$bin")
  echo "$dylibs"
  if echo "$dylibs" | tail -n +2 | grep -vE '^[[:space:]]*(/usr/lib/|/System/Library/Frameworks/)'; then
    echo "Unexpected non-system dylib dependency in $bin" >&2
    exit 1
  fi
  if ! llvm-objdump --macho --private-headers "$bin" | grep -q "LC_CODE_SIGNATURE"; then
    echo "Missing LC_CODE_SIGNATURE in $bin (required for Apple Silicon)" >&2
    exit 1
  fi
fi

# Read app version from app_flutter/pubspec.yaml
pubspec_ver=$(awk '/^version:/ {print $2}' "$root/app_flutter/pubspec.yaml")
short_ver="${pubspec_ver%%+*}"
build_num="${pubspec_ver##*+}"

# Assemble UpgradeAll.app bundle
stage="$work/stage"
app="$stage/UpgradeAll.app"
mkdir -p "$app/Contents/MacOS" "$app/Contents/Resources"

cp "$bin" "$app/Contents/MacOS/getter-cli"
chmod 0755 "$app/Contents/MacOS/getter-cli"
cp -a "$web_dir" "$app/Contents/Resources/webui"

# Generate Apple .icns wrapping the 192x192 PNG (ic07 = 128/PNG, ic08 = 256/PNG)
python3 - "$root/app_flutter/android/app/src/main/res/mipmap-xxxhdpi/ic_launcher.png" "$app/Contents/Resources/AppIcon.icns" <<'PY'
import struct, sys, pathlib
png = pathlib.Path(sys.argv[1]).read_bytes()
chunk = b"ic08" + struct.pack(">I", len(png) + 8) + png
icns = b"icns" + struct.pack(">I", len(chunk) + 8) + chunk
pathlib.Path(sys.argv[2]).write_bytes(icns)
PY

cat > "$app/Contents/Info.plist" <<PLIST
<?xml version="1.0" encoding="UTF-8"?>
<!DOCTYPE plist PUBLIC "-//Apple//DTD PLIST 1.0//EN" "http://www.apple.com/DTDs/PropertyList-1.0.dtd">
<plist version="1.0">
<dict>
  <key>CFBundleDevelopmentRegion</key>
  <string>en</string>
  <key>CFBundleDisplayName</key>
  <string>UpgradeAll</string>
  <key>CFBundleExecutable</key>
  <string>UpgradeAll</string>
  <key>CFBundleIconFile</key>
  <string>AppIcon</string>
  <key>CFBundleIdentifier</key>
  <string>net.xzos.upgradeall</string>
  <key>CFBundleInfoDictionaryVersion</key>
  <string>6.0</string>
  <key>CFBundleName</key>
  <string>UpgradeAll</string>
  <key>CFBundlePackageType</key>
  <string>APPL</string>
  <key>CFBundleShortVersionString</key>
  <string>$short_ver</string>
  <key>CFBundleVersion</key>
  <string>$build_num</string>
  <key>LSMinimumSystemVersion</key>
  <string>11.0</string>
  <key>NSHighResolutionCapable</key>
  <true/>
</dict>
</plist>
PLIST

cat > "$app/Contents/MacOS/UpgradeAll" <<'LAUNCHER'
#!/bin/sh
set -eu

MACOS_DIR=$(CDPATH='' cd -P "$(dirname "$0")" && pwd)
RESOURCES_DIR=$(CDPATH='' cd -P "$MACOS_DIR/../Resources" && pwd)
GETTER_BIN="$MACOS_DIR/getter-cli"
WEB_DIR="$RESOURCES_DIR/webui"

APP_SUPPORT="$HOME/Library/Application Support/net.xzos.upgradeall"
DATA_DIR="$APP_SUPPORT/getter"
LOG_DIR="$HOME/Library/Logs/UpgradeAll"
TOKEN_FILE="$APP_SUPPORT/rpc-token"
PID_FILE="$APP_SUPPORT/server.pid"
PORT_FILE="$APP_SUPPORT/server.port"

mkdir -p "$DATA_DIR" "$LOG_DIR"
chmod 700 "$APP_SUPPORT"

if [ ! -s "$TOKEN_FILE" ]; then
  umask 077
  od -An -N32 -tx1 /dev/urandom | tr -d ' 
' > "$TOKEN_FILE"
  chmod 600 "$TOKEN_FILE"
fi
TOKEN=$(cat "$TOKEN_FILE")


# Maintenance watcher: handles "Uninstall" and "Clear cache" requests from the
# Web UI. The UI writes etc/portage/patches/.upgradeall-maintenance-request in
# the getter data directory through getter's file.write RPC; results go to
# .upgradeall-maintenance-status next to it.
MAINT_DIR="$DATA_DIR/etc/portage/patches"
MAINT_REQUEST="$MAINT_DIR/.upgradeall-maintenance-request"
MAINT_STATUS="$MAINT_DIR/.upgradeall-maintenance-status"
MAINT_PID_FILE="$APP_SUPPORT/maintenance.pid"
APP_BUNDLE=$(CDPATH='' cd -P "$MACOS_DIR/../.." && pwd)
CACHE_DIR="$HOME/Library/Caches/net.xzos.upgradeall"

maint_value() {
  sed -n "s/^$1=//p" "$2" 2>/dev/null | head -n 1 | tr -d '\r'
}

maint_size() {
  total=0
  for target in "$@"; do
    if [ -e "$target" ]; then
      kb=$(du -sk "$target" 2>/dev/null | awk '{print $1}')
      total=$((total + ${kb:-0} * 1024))
    fi
  done
  echo "$total"
}

maint_cache_size() {
  maint_size "$DATA_DIR/cache.db" "$DATA_DIR/cache.db-wal" \
    "$DATA_DIR/var/cache/distfiles" "$DATA_DIR/var/cache/getter" \
    "$DATA_DIR/downloads" "$CACHE_DIR"
}

maint_write_status() {
  mkdir -p "$MAINT_DIR"
  {
    echo "heartbeat=$(date +%s)"
    [ -n "${1:-}" ] && echo "nonce=$1"
    [ -n "${2:-}" ] && echo "result=$2"
    echo "cache_bytes=$(maint_cache_size)"
  } > "$MAINT_STATUS.tmp" && mv "$MAINT_STATUS.tmp" "$MAINT_STATUS"
}

maint_clear_cache() {
  protected=",$1,"
  if [ -f "$DATA_DIR/cache.db" ] && command -v sqlite3 >/dev/null 2>&1; then
    sqlite3 "$DATA_DIR/cache.db" "PRAGMA busy_timeout=5000; DELETE FROM provider_responses; DELETE FROM evaluated_packages; VACUUM;" >/dev/null 2>&1 || true
  fi
  now=$(date +%s)
  for dir in "$DATA_DIR/var/cache/distfiles" "$DATA_DIR/downloads"; do
    [ -d "$dir" ] || continue
    for entry in "$dir"/* "$dir"/.[!.]*; do
      [ -e "$entry" ] || continue
      name=${entry##*/}
      case "$protected" in *",$name,"*) continue ;; esac
      modified=$(stat -f %m "$entry" 2>/dev/null || true)
      case "$modified" in
        ''|*[!0-9]*) modified=$(stat -c %Y "$entry" 2>/dev/null || echo 0) ;;
      esac
      [ $((now - modified)) -lt 120 ] && continue
      rm -rf "$entry"
    done
  done
  rm -rf "$DATA_DIR/var/cache/getter"
  [ -d "$CACHE_DIR" ] && rm -rf "$CACHE_DIR"/* "$CACHE_DIR"/.[!.]* 2>/dev/null
  return 0
}

maint_trash() {
  if osascript -e "tell application \"Finder\" to delete POSIX file \"$APP_BUNDLE\"" >/dev/null 2>&1; then
    return 0
  fi
  mkdir -p "$HOME/.Trash"
  target="$HOME/.Trash/${APP_BUNDLE##*/}"
  [ -e "$target" ] && target="$HOME/.Trash/$(date +%s)-${APP_BUNDLE##*/}"
  mv "$APP_BUNDLE" "$target"
}

maint_uninstall() {
  delete_data=$1
  server_pid=$(cat "$PID_FILE" 2>/dev/null || true)
  [ -n "$server_pid" ] && kill "$server_pid" 2>/dev/null
  if [ "$delete_data" = "1" ]; then
    rm -rf "$APP_SUPPORT" "$CACHE_DIR"
    rm -f "$HOME/Library/Preferences/net.xzos.upgradeall.plist"
  fi
  maint_trash
}

maint_loop() {
  maint_write_status
  ticks=0
  while :; do
    if [ -f "$MAINT_REQUEST" ]; then
      action=$(maint_value action "$MAINT_REQUEST")
      nonce=$(maint_value nonce "$MAINT_REQUEST")
      delete_data=$(maint_value delete_user_data "$MAINT_REQUEST")
      protected=$(maint_value protected "$MAINT_REQUEST")
      rm -f "$MAINT_REQUEST"
      case "$action" in
        cache_size)
          maint_write_status "$nonce" ok
          ;;
        clear_cache)
          maint_clear_cache "$protected"
          maint_write_status "$nonce" ok
          ;;
        uninstall)
          maint_write_status "$nonce" ok
          maint_uninstall "$delete_data"
          exit 0
          ;;
        *)
          maint_write_status "$nonce" error
          ;;
      esac
    fi
    ticks=$((ticks + 1))
    if [ "$ticks" -ge 5 ]; then
      ticks=0
      # Keep the heartbeat fresh without losing the last result.
      if [ -f "$MAINT_STATUS" ]; then
        awk -v now="$(date +%s)" 'BEGIN{done=0} /^heartbeat=/{print "heartbeat=" now; done=1; next} {print} END{if(!done) print "heartbeat=" now}' "$MAINT_STATUS" > "$MAINT_STATUS.tmp" && mv "$MAINT_STATUS.tmp" "$MAINT_STATUS"
      else
        maint_write_status
      fi
      server_pid=$(cat "$PID_FILE" 2>/dev/null || true)
      if [ -z "$server_pid" ] || ! kill -0 "$server_pid" 2>/dev/null; then
        exit 0
      fi
    fi
    sleep 1
  done
}

start_maintenance_watcher() {
  old=$(cat "$MAINT_PID_FILE" 2>/dev/null || true)
  if [ -n "$old" ] && kill -0 "$old" 2>/dev/null; then
    return 0
  fi
  nohup /bin/sh "$MACOS_DIR/UpgradeAll" --maintenance-loop >/dev/null 2>&1 &
  echo "$!" > "$MAINT_PID_FILE"
}

open_ui() {
  open "http://127.0.0.1:$(cat "$PORT_FILE")/#token=$TOKEN"
}

case "${1:-}" in
  --maintenance-loop)
    maint_loop
    exit 0
    ;;
  --open-ui)
    open_ui
    exit 0
    ;;
  --serve)
    ;;
  *)
    # launchd ends every process of an app when its main process exits, so the
    # main process must live as long as the server. launcher.js runs `--serve`
    # and handles the reopen and quit events a shell script cannot receive.
    exec /usr/bin/osascript -l JavaScript "$RESOURCES_DIR/launcher.js" "$MACOS_DIR/UpgradeAll"
    ;;
esac

start_maintenance_watcher

# Reuse an already-running local UpgradeAll server if healthy.
if [ -f "$PID_FILE" ] && [ -f "$PORT_FILE" ]; then
  OLD_PID=$(cat "$PID_FILE" 2>/dev/null || true)
  OLD_PORT=$(cat "$PORT_FILE" 2>/dev/null || true)
  if [ -n "$OLD_PID" ] && [ -n "$OLD_PORT" ] && kill -0 "$OLD_PID" 2>/dev/null; then
    if curl -fsS --max-time 2 "http://127.0.0.1:$OLD_PORT/" >/dev/null 2>&1; then
      open_ui
      exit 0
    fi
  fi
fi

# Pick a free localhost port starting at 17420.
PORT=""
for p in $(seq 17420 17499); do
  if ! nc -z 127.0.0.1 "$p" >/dev/null 2>&1; then
    PORT="$p"
    break
  fi
done
if [ -z "$PORT" ]; then
  PORT=17420
fi

GETTER_RPC_TOKEN="$TOKEN" \
  nohup "$GETTER_BIN" --data-dir "$DATA_DIR" serve \
    --bind "127.0.0.1:$PORT" \
    --web-dir "$WEB_DIR" \
    >> "$LOG_DIR/server.log" 2>&1 &
SERVER_PID=$!
echo "$SERVER_PID" > "$PID_FILE"
echo "$PORT" > "$PORT_FILE"
trap 'kill "$SERVER_PID" 2>/dev/null || true; exit 0' HUP INT TERM

i=0
while [ "$i" -lt 50 ]; do
  if curl -fsS --max-time 1 "http://127.0.0.1:$PORT/" >/dev/null 2>&1; then
    open_ui
    wait "$SERVER_PID" || true
    # An uninstall stops the server first; let the watcher finish it.
    wait "$(cat "$MAINT_PID_FILE" 2>/dev/null)" 2>/dev/null || true
    exit 0
  fi
  if ! kill -0 "$SERVER_PID" 2>/dev/null; then
    break
  fi
  i=$((i + 1))
  sleep 0.2
done

open "$LOG_DIR/server.log" >/dev/null 2>&1 || true
exit 1
LAUNCHER
chmod 0755 "$app/Contents/MacOS/UpgradeAll"

cat > "$app/Contents/Resources/launcher.js" <<'HOST'
// Main process of UpgradeAll.app. Runs the launcher script's server mode and
// keeps the app alive with it: opening the app again shows the Web UI, quitting
// the app stops the server, and the app quits when the server stops.
ObjC.import('Cocoa');

function run(argv) {
  const launcher = argv[0];
  const start = (mode) => $.NSTask.launchedTaskWithLaunchPathArguments('/bin/sh', [launcher, mode]);
  const app = $.NSApplication.sharedApplication;
  let server;

  ObjC.registerSubclass({
    name: 'UpgradeAllLauncher',
    protocols: ['NSApplicationDelegate'],
    methods: {
      'applicationDidFinishLaunching:': {
        types: ['void', ['id']],
        implementation: () => {
          server = start('--serve');
          $.NSNotificationCenter.defaultCenter.addObserverSelectorNameObject(
            app.delegate, 'serverDidExit:', $.NSTaskDidTerminateNotification, server);
        },
      },
      'applicationShouldHandleReopen:hasVisibleWindows:': {
        types: ['bool', ['id', 'bool']],
        implementation: () => {
          start('--open-ui');
          return false;
        },
      },
      'applicationWillTerminate:': {
        types: ['void', ['id']],
        implementation: () => {
          if (server.isRunning) server.terminate;
        },
      },
      'serverDidExit:': {
        types: ['void', ['id']],
        implementation: () => app.terminate(null),
      },
    },
  });

  const appMenu = $.NSMenu.alloc.init;
  appMenu.addItemWithTitleActionKeyEquivalent('Quit UpgradeAll', 'terminate:', 'q');
  const appItem = $.NSMenuItem.alloc.init;
  appItem.submenu = appMenu;
  const mainMenu = $.NSMenu.alloc.init;
  mainMenu.addItem(appItem);
  app.mainMenu = mainMenu;

  app.setActivationPolicy($.NSApplicationActivationPolicyRegular);
  const delegate = $.UpgradeAllLauncher.alloc.init;
  app.delegate = delegate;
  app.run;
}
HOST

# Keep the copied application readable and executable for every macOS user.
chmod -R u+rwX,go+rX,go-w "$app"
ln -s /Applications "$stage/Applications"

archive="UpgradeAll-macos-$arch.dmg"
SOURCE_DATE_EPOCH=$(git -C "$root" log -1 --format=%ct 2>/dev/null || echo 0) \
  dmgr create -o "$work/initial.dmg" -V UpgradeAll \
  --srcfolder "$stage" --filesystem hfs+ --layout gpt \
  --format ULMO --level 9 --owner 99:99 --no-xattrs --reproducible
python3 "$root/tools/recompress_macos_dmg.py" "$work/initial.dmg" "$work/$archive"
python3 "$root/tools/verify_macos_dmg.py" "$work/$archive" "$work/verify" --source "$stage"

mkdir -p "$root/dist"
mv "$work/$archive" "$root/dist/$archive"
rm -f "$root/dist/UpgradeAll-macos-$arch.tar.xz" "$root/dist/UpgradeAll-macos-$arch.tar.xz.sha256"
cd "$root/dist"
sha256sum "$archive" > "$archive.sha256"
ls -lh "$archive" "$archive.sha256"
