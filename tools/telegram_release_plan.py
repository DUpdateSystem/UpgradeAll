#!/usr/bin/env python3
"""Plan the Telegram CI release messages for UpgradeAll.

Two release groups are published together:

* App group (everything except the Web UI), as a chain of replies:
  1. release APKs (arm64-v8a, armeabi-v7a, x86_64, universal)
  2. Linux AppImages, Windows installers and macOS disk images
  3. the debug APK, alone, because it is ~440 MB and uploading it takes
     20-35 minutes, so it goes after the installables
  4. auxiliary files: AppImage .zsync files and SHA256SUMS
  When there is no debug APK, messages 1 and 2 are merged if they fit in
  one album (10 files).
* Web UI group, as its own chain of replies:
  1. half of the Web UI packages
  2. the other half
  3. SHA256SUMS

The Web UI packages are split in two because uploading all eight takes
35-40 minutes, and Telegram drops uploaded parts that stay unsent for too
long (FilePartMissingError), which is how earlier releases lost their APK,
AppImage and Web UI albums.

Missing files (failed builds) are skipped and named in the captions.
Outputs are written as KEY=VALUE lines for GITHUB_ENV.
"""

from __future__ import annotations

import argparse
import glob
import hashlib
import os
import sys

ALBUM_LIMIT = 10
TELEGRAM_MAX_BYTES = 2000 * 1024 * 1024  # 2 GB per file for bots via MTProto

WEBUI_PACKAGES = [
    ("UpgradeAll-webui-linux-x86_64.tar.xz", "Web UI Linux x86_64"),
    ("UpgradeAll-webui-linux-aarch64.tar.xz", "Web UI Linux aarch64"),
    ("UpgradeAll-webui-windows-x86_64.zip", "Web UI Windows x86_64"),
    ("UpgradeAll-webui-windows-arm64.zip", "Web UI Windows arm64"),
    ("UpgradeAll-webui-macos-arm64.tar.xz", "Web UI macOS arm64"),
    ("UpgradeAll-webui-macos-x86_64.tar.xz", "Web UI macOS x86_64"),
    ("UpgradeAll-webui-freebsd-x86_64.tar.xz", "Web UI FreeBSD x86_64"),
    ("UpgradeAll-webui-freebsd-aarch64.tar.xz", "Web UI FreeBSD aarch64"),
]

DESKTOP_FILES = [
    ("UpgradeAll-x86_64.AppImage", "Linux AppImage x86_64"),
    ("UpgradeAll-aarch64.AppImage", "Linux AppImage aarch64"),
    ("UpgradeAll-windows-x86_64.exe", "Windows installer x86_64"),
    ("UpgradeAll-windows-arm64.exe", "Windows installer arm64"),
    ("UpgradeAll-macos-arm64.dmg", "macOS disk image arm64"),
    ("UpgradeAll-macos-x86_64.dmg", "macOS disk image x86_64"),
]

ZSYNC_FILES = [
    "UpgradeAll-x86_64.AppImage.zsync",
    "UpgradeAll-aarch64.AppImage.zsync",
]

APK_ABIS = [
    ("arm64-v8a", "Android APK arm64-v8a"),
    ("armeabi-v7a", "Android APK armeabi-v7a"),
    ("x86_64", "Android APK x86_64"),
    ("universal", "Android APK universal"),
]


def find_apk(dist: str, suffix: str) -> str | None:
    matches = sorted(
        os.path.basename(p)
        for p in glob.glob(os.path.join(dist, f"UpgradeAll_*-{suffix}.apk"))
        if not os.path.basename(p).endswith("-debug.apk")
    )
    return matches[0] if matches else None


def find_debug_apk(dist: str) -> str | None:
    matches = sorted(
        os.path.basename(p) for p in glob.glob(os.path.join(dist, "UpgradeAll_*-debug.apk"))
    )
    return matches[0] if matches else None


def usable(dist: str, name: str | None, oversized: list[str]) -> bool:
    if not name:
        return False
    path = os.path.join(dist, name)
    if not os.path.isfile(path) or os.path.getsize(path) == 0:
        return False
    if os.path.getsize(path) > TELEGRAM_MAX_BYTES:
        oversized.append(name)
        return False
    return True


def sha256_of(path: str) -> str:
    digest = hashlib.sha256()
    with open(path, "rb") as handle:
        for chunk in iter(lambda: handle.read(1024 * 1024), b""):
            digest.update(chunk)
    return digest.hexdigest()


def missing_note(missing: list[str]) -> str:
    if not missing:
        return ""
    return "\nMissing from this build: " + ", ".join(missing) + "."


def plan(dist: str, commit: str, commit_message: str, author: str, commit_url: str):
    oversized: list[str] = []
    missing_app: list[str] = []
    missing_webui: list[str] = []

    apks: list[str] = []
    for suffix, label in APK_ABIS:
        name = find_apk(dist, suffix)
        if usable(dist, name, oversized):
            apks.append(name)  # type: ignore[arg-type]
        else:
            missing_app.append(label)
    debug = find_debug_apk(dist)
    if not usable(dist, debug, oversized):
        debug = None
        missing_app.append("Android debug APK")

    desktop: list[str] = []
    for name, label in DESKTOP_FILES:
        if usable(dist, name, oversized):
            desktop.append(name)
        else:
            missing_app.append(label)

    zsync = [name for name in ZSYNC_FILES if usable(dist, name, oversized)]
    for name in ZSYNC_FILES:
        if name not in zsync:
            missing_app.append(name)

    webui: list[str] = []
    for name, label in WEBUI_PACKAGES:
        if usable(dist, name, oversized):
            webui.append(name)
        else:
            missing_webui.append(label)

    for name in oversized:
        label = f"{name} (larger than Telegram's 2 GB limit)"
        (missing_webui if "webui" in name else missing_app).append(label)

    published = apks + ([debug] if debug else []) + desktop + zsync + webui
    sums_path = os.path.join(dist, "SHA256SUMS")
    if published:
        with open(sums_path, "w", encoding="utf-8") as handle:
            for name in published:
                handle.write(f"{sha256_of(os.path.join(dist, name))}  {name}\n")
    has_sums = bool(published)

    header = (
        "New push to Github!\n"
        f"```{commit_message}```\n"
        f"by `{author}`\n"
        f"See commit detail [Here]({commit_url})"
    )

    messages: list[dict] = []

    def add(key: str, group: str, files: list[str], caption: str) -> None:
        if not files:
            return
        if len(files) > ALBUM_LIMIT:
            raise SystemExit(f"{key}: {len(files)} files exceeds the album limit")
        messages.append({"key": key, "group": group, "files": files, "caption": caption})

    app_missing = missing_note(missing_app)
    installables = apks + ([debug] if debug else []) + desktop
    if installables or zsync or (has_sums and not webui):
        if debug is None and apks and desktop and len(apks) + len(desktop) <= ALBUM_LIMIT:
            add(
                "app_main",
                "app",
                apks + desktop,
                header
                + "\nAndroid APKs, Linux AppImages, Windows installers and macOS disk images."
                + app_missing,
            )
        else:
            first_caption = header + "\nAndroid release APKs (arm64-v8a, armeabi-v7a, x86_64, universal)."
            if apks:
                add("app_apk", "app", apks, first_caption + app_missing)
            elif debug or desktop:
                # No release APKs: the first available installable message carries the header.
                pass
            if desktop:
                caption = (
                    "Linux AppImages (x86_64 and aarch64), Windows installers "
                    "(x86_64 and arm64 .exe) and macOS disk images (arm64 and x86_64 .dmg)."
                )
                if not apks:
                    caption = header + "\n" + caption + app_missing
                add("app_desktop", "app", desktop, caption)
            if debug:
                caption = "Android debug APK."
                if not apks and not desktop:
                    caption = header + "\n" + caption + app_missing
                add("app_debug", "app", [debug], caption)
        aux = zsync + (["SHA256SUMS"] if has_sums else [])
        if aux:
            caption = (
                f"Checksums (SHA256SUMS) for all files of commit {commit}"
                + (" and Linux AppImage .zsync files (x86_64 and aarch64)." if zsync else ".")
            )
            if not installables:
                caption = header + "\n" + caption + app_missing
            add("app_aux", "app", aux, caption)

    if webui:
        half = (len(webui) + 1) // 2
        webui_missing = missing_note(missing_webui)
        add(
            "webui_1",
            "webui",
            webui[:half],
            f"UpgradeAll Web UI packages for commit {commit}"
            + (" (part 1 of 2)." if len(webui) > half else ".")
            + webui_missing,
        )
        add(
            "webui_2",
            "webui",
            webui[half:],
            f"UpgradeAll Web UI packages for commit {commit} (part 2 of 2).",
        )
        if has_sums:
            add(
                "webui_sums",
                "webui",
                ["SHA256SUMS"],
                f"Checksums (SHA256SUMS) for all files of commit {commit}.",
            )

    return messages, missing_app, missing_webui


def main(argv: list[str] | None = None) -> int:
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("--dist", default="dist")
    parser.add_argument("--commit", required=True)
    parser.add_argument("--message", default="")
    parser.add_argument("--author", default="")
    parser.add_argument("--url", default="")
    parser.add_argument("--out-dir", required=True, help="directory for file lists and captions")
    args = parser.parse_args(argv)

    messages, missing_app, missing_webui = plan(
        args.dist, args.commit, args.message, args.author, args.url
    )
    os.makedirs(args.out_dir, exist_ok=True)
    lines = []
    previous_in_group: dict[str, str] = {}
    for index, message in enumerate(messages, start=1):
        key = message["key"]
        list_path = os.path.join(args.out_dir, f"{key}.files")
        with open(list_path, "w", encoding="utf-8") as handle:
            for name in message["files"]:
                handle.write(os.path.join("/github/workspace", args.dist, name) + "\n")
        caption_path = os.path.join(args.out_dir, f"{key}.caption")
        with open(caption_path, "w", encoding="utf-8") as handle:
            handle.write(message["caption"])
        reply_to = previous_in_group.get(message["group"], "")
        lines.append(f"TG_{key.upper()}_PRESENT=true")
        lines.append(f"TG_{key.upper()}_REPLY_TO={reply_to}")
        previous_in_group[message["group"]] = key
        print(f"Message {index} [{message['group']}] {key} reply_to={reply_to or '-'}:")
        for name in message["files"]:
            print(f"  {name}")
        print("  caption: " + message["caption"].replace("\n", " | "))
    lines.append("TG_PLAN_COUNT=" + str(len(messages)))
    lines.append("TG_MISSING_APP=" + ", ".join(missing_app))
    lines.append("TG_MISSING_WEBUI=" + ", ".join(missing_webui))
    lines.append("TG_PLAN_KEYS=" + ",".join(m["key"] for m in messages))
    with open(os.path.join(args.out_dir, "plan.env"), "w", encoding="utf-8") as handle:
        handle.write("\n".join(lines) + "\n")
    if missing_app or missing_webui:
        print("::warning::Missing release files: " + ", ".join(missing_app + missing_webui))
    if not messages:
        print("::error::No release files to publish")
        return 1
    return 0


if __name__ == "__main__":
    sys.exit(main())
