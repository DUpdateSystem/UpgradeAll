#!/usr/bin/env bash
# Run after `flutter build linux --release` in app_flutter.
# Builds UpgradeAll-<arch>.AppImage for the host architecture (x86_64 or aarch64).
# Override the target with APPIMAGE_ARCH=x86_64|aarch64 (must match the bundle).
set -euo pipefail

root=$(cd "$(dirname "$0")/.." && pwd)
cache=${APPIMAGE_TOOLS_DIR:-${XDG_CACHE_HOME:-$HOME/.cache}/upgradeall/appimage}
id=net.xzos.upgradeall

machine=${APPIMAGE_ARCH:-$(uname -m)}
case "$machine" in
  x86_64|amd64)
    arch=x86_64
    flutter_arch=x64
    dugite_arch=x64
    tool_sha=ed4ce84f0d9caff66f50bcca6ff6f35aae54ce8135408b3fa33abfc3cb384eb0
    runtime_sha=2fca8b443c92510f1483a883f60061ad09b46b978b2631c807cd873a47ec260d
    git_sha=ec5d29407d0cf0a0cbd00bbd89b79a91a8213c03581893fcc5e3709387c9ca19
    ;;
  aarch64|arm64)
    arch=aarch64
    flutter_arch=arm64
    dugite_arch=arm64
    tool_sha=f0837e7448a0c1e4e650a93bb3e85802546e60654ef287576f46c71c126a9158
    runtime_sha=00cbdfcf917cc6c0ff6d3347d59e0ca1f7f45a6df1a428a0d6d8a78664d87444
    git_sha=6b6ee4dd181bc513d4a5b63be9ddfd11c629c870a6bcd4fa5485ab9348f6e8be
    ;;
  *)
    echo "Unsupported AppImage architecture: $machine (expected x86_64 or aarch64)" >&2
    exit 1
    ;;
esac

bundle=$root/app_flutter/build/linux/$flutter_arch/release/bundle
image=UpgradeAll-$arch.AppImage

if [[ ! -x $bundle/upgradeall || ! -x $bundle/getter-cli || ! -s $bundle/lib/libapi_proxy.so ||
      ! -s $bundle/lib/libflutter_linux_gtk.so || ! -s $bundle/lib/libapp.so ||
      ! -s $bundle/data/icudtl.dat || ! -d $bundle/data/flutter_assets ]]; then
  echo "Missing or incomplete Flutter Linux release bundle: $bundle" >&2
  exit 1
fi

mkdir -p "$cache" "$root/dist"
work=$(mktemp -d)
trap 'rm -rf "$work"' EXIT

fetch() {
  local file=$1 url=$2 sha=$3
  if [[ ! -f $file ]]; then
    curl -fLsS --retry 3 "$url" -o "$work/download"
    echo "$sha  $work/download" | sha256sum -c -
    mv "$work/download" "$file"
  else
    echo "$sha  $file" | sha256sum -c -
  fi
}

tool=$cache/appimagetool-1.9.1-$arch.AppImage
runtime=$cache/runtime-20251108-$arch
fetch "$tool" "https://github.com/AppImage/appimagetool/releases/download/1.9.1/appimagetool-$arch.AppImage" \
  "$tool_sha"
fetch "$runtime" "https://github.com/AppImage/type2-runtime/releases/download/20251108/runtime-$arch" \
  "$runtime_sha"
chmod +x "$tool"

appdir=$work/UpgradeAll.AppDir
cp -a "$bundle" "$appdir"
# getter calls Git for repository sync. Ship only the client and HTTP helpers.
git_archive=dugite-native-v2.56.1-43cd244-ubuntu-$dugite_arch.tar.gz
fetch "$cache/$git_archive" "https://github.com/desktop/dugite-native/releases/download/v2.56.1-1/$git_archive" \
  "$git_sha"
fetch "$cache/git-2.56.1-COPYING" https://raw.githubusercontent.com/git/git/v2.56.1/COPYING \
  5b2198d1645f767585e8a88ac0499b04472164c0d2da22e75ecf97ef443ab32e
mkdir "$appdir/git"
tar -xzf "$cache/$git_archive" -C "$appdir/git" --strip-components=3 \
  ./libexec/git-core/{git,git-upload-pack,git-remote-http,git-remote-https}
cp "$cache/git-2.56.1-COPYING" "$appdir/git/COPYING"
cat > "$appdir/AppRun" <<'EOF'
#!/bin/sh
set -eu
root=$(CDPATH='' cd -P "${0%/*}" && pwd)
export PATH="$root/git:$PATH" GIT_EXEC_PATH="$root/git"
exec "$root/upgradeall" "$@"
EOF
chmod +x "$appdir/AppRun"
cp "$root/tools/$id.desktop" "$appdir/"
cp "$root/app_flutter/android/app/src/main/res/mipmap-xxxhdpi/ic_launcher.png" "$appdir/$id.png"
# Embed update information so AppImageUpdate and Gear Lever can update the
# AppImage from the matching .zsync file published with each release.
# zsyncmake writes the .zsync file into the current directory.
(cd "$work" && ARCH=$arch "$tool" --appimage-extract-and-run --runtime-file "$runtime" \
  -u "gh-releases-zsync|DUpdateSystem|UpgradeAll|latest|$image.zsync" \
  "$appdir" "$image")
mv "$work/$image" "$work/$image.zsync" "$root/dist/"
cd "$root/dist"
sha256sum "$image" > "$image.sha256"
test -s "$image.zsync" || { echo "Missing $image.zsync" >&2; exit 1; }
