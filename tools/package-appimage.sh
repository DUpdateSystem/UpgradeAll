#!/usr/bin/env bash
# Run after `flutter build linux --release` in app_flutter.
set -euo pipefail

root=$(cd "$(dirname "$0")/.." && pwd)
bundle=$root/app_flutter/build/linux/x64/release/bundle
cache=${APPIMAGE_TOOLS_DIR:-${XDG_CACHE_HOME:-$HOME/.cache}/upgradeall/appimage}
image=UpgradeAll-x86_64.AppImage
id=net.xzos.upgradeall

if [[ ! -x $bundle/upgradeall || ! -s $bundle/lib/libapi_proxy.so ||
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

tool=$cache/appimagetool-1.9.1.AppImage
runtime=$cache/runtime-20251108-x86_64
fetch "$tool" https://github.com/AppImage/appimagetool/releases/download/1.9.1/appimagetool-x86_64.AppImage \
  ed4ce84f0d9caff66f50bcca6ff6f35aae54ce8135408b3fa33abfc3cb384eb0
fetch "$runtime" https://github.com/AppImage/type2-runtime/releases/download/20251108/runtime-x86_64 \
  2fca8b443c92510f1483a883f60061ad09b46b978b2631c807cd873a47ec260d
chmod +x "$tool"

appdir=$work/UpgradeAll.AppDir
cp -a "$bundle" "$appdir"
# getter calls Git for repository sync. Ship only the client and HTTP helpers.
git_archive=dugite-native-v2.56.1-43cd244-ubuntu-x64.tar.gz
fetch "$cache/$git_archive" "https://github.com/desktop/dugite-native/releases/download/v2.56.1-1/$git_archive" \
  ec5d29407d0cf0a0cbd00bbd89b79a91a8213c03581893fcc5e3709387c9ca19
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
ARCH=x86_64 "$tool" --appimage-extract-and-run --runtime-file "$runtime" "$appdir" "$work/$image"
mv "$work/$image" "$root/dist/"
cd "$root/dist"
sha256sum "$image" > "$image.sha256"
