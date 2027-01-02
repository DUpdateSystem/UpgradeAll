# UpgradeAll v1 changelog (Flutter + getter rewrite)

Applies to `rewrite/flutter-getter-spine` (Super PR #514 → `master`). The last legacy release is
0.20.1 (`versionCode` 107). The v1 build currently reports `0.90.0-alpha.1` with `versionCode` 109.

## 0.90.0-alpha.1

- Renamed the rewrite release series from `0.20.0-alpha.4` to `0.90.0-alpha.1`, which sorts
  after the legacy 0.20.x releases.
- Incremented `versionCode` from 108 to 109 because Android builds with code 108 were already
  distributed through Telegram. This version installs over those builds and over legacy 0.20.1.

## Highlights

- **New architecture.** Flutter MD3 UI (`app_flutter/`) on top of the reusable Rust `getter`
  library. Each UpgradeAll commit pins the getter revision at `core-getter/src/main/rust/getter`.
  Flutter uses the `getter_bridge` Android module and JSON-RPC. Same `applicationId`
  `net.xzos.upgradeall` as the legacy app for in-place upgrades.
- **Portage-style configuration.** Packages, repositories, world set, masks, keywords, tags, notes
  and hooks are plain text/Lua files managed by getter (`etc/portage/**`, `var/lib/portage/world`).
  Simple/advanced config editing, a Lua code editor with diagnostics, completion and formatting on
  save, and user hooks toggles.
- **Providers.** GitHub (PAT, mirrors, rate-limit diagnostics), GitLab, F-Droid, IzzyOnDroid,
  LSPosed modules repository, plus the D4 alpha bridges: **Google Play** (anonymous-first
  `gplayapi` 4.0.1, optional WebView login), **CoolApk**, and **Magisk/KernelSU/APatch modules**.
  Official Lua packages: `UpgradeAll-rules` branch `lua-packages-v1`, 344/344 pass offline
  `getter repo validate`.
- **Unified Lua `setup.*` state machine.** Official and third-party providers describe setup as a
  finite sequence of step primitives (`auto_action`, `form`, `oauth_or_web`, `device_code_or_qr`,
  `host_capability`, `choice`, `done`, `error`); Flutter renders them with native MD3 widgets.
  Secrets stay in Android Keystore behind `secret_ref`.
- **Permissions (ADR-0015).** No source is exempt; requested permissions are granted together and
  stored by getter (`permissions.*`, `etc/permissions`).
- **Download and install (M2).** HTTP Range resume and retry, PackageInstaller session installs
  for single/split APKs, SAF export and "open with", root and Shizuku APK installers, root module
  installation, installer choice and auto-delete of staged files in Settings → Installation.
- **Background (M3).** WorkManager periodic update checks, `updates_available` and
  `download_progress` notification channels, download foreground service.
- **Parity (M4).** Logs page (`runtime.logs`), Library Magisk filter with installed module
  inventory, per-package tracking options (pin version, beta/prerelease, ignore, tags, notes),
  Discover repository browser with the official repository preset (`sync-git-branch =
  lua-packages-v1`, `packages-subdir = packages`, `repo.packages`), Settings → Data backup & restore (local SAF bundle and
  WebDAV), remote getter devices with per-device segments.
- **Migration.** On first launch after an upgrade, v1 automatically imports tracked apps and
  supported preferences. Unmapped data stays in the original database and preferences.
  If import fails, tap **Retry** on the recovery page. To review past reports, open
  **Settings → Import from UpgradeAll 0.x**.

### Linux x86_64 desktop AppImage

- **Native desktop build.** Ships a self-contained x86_64 AppImage (`tools/package-appimage.sh`)
  built on Debian 12 (Bookworm, glibc 2.36) with bundled `git` helpers and `libapi_proxy.so`
  loaded via Dart FFI (`LinuxGetterAdapter`).
- **GTK + LuaJIT unwinding fix.** Links `libgcc_s.so.1` ahead of GTK/GLib in
  `app_flutter/linux/CMakeLists.txt` so LuaJIT exceptions unwind cleanly inside the GTK shell.
- **Desktop preferences & XDG paths.** Getter state lives under
  `$XDG_DATA_HOME/net.xzos.upgradeall/getter`; appearance preferences live under
  `$XDG_CONFIG_HOME/net.xzos.upgradeall/appearance.json` with graceful recovery from corrupted
  or read-only files.
- **Multi-repo same-ID & platform tags.** Discover, Library, and Package Detail preserve explicit
  per-package repository bindings (same package ID across multiple repos) and multi-platform tags.
- **Support boundaries.** Android-specific capabilities (legacy Room import, installed-app scan,
  APK/Magisk host installers, WorkManager background checks, Keystore/SAF backup, and Android
  host-bridge `setup.*` actions) are disabled or report `unavailable` on Linux.

## Known limitations

- Use the [device checklist](V1_VERIFICATION_CHECKLIST.md) to record in-place upgrades,
  installers, background checks, notifications, Play/CoolApk/Magisk, WebDAV and remote devices.
  Widget tests simulate folding, rotation, small screens and round watches. They do not
  verify an upgrade or display behavior on physical devices.
- Discover: an official repository configured by an earlier build without `packages-subdir`
  gets `packages-subdir = packages` the next time the official preset is added or synced. Until
  then, Android still lists its packages through the bridge fallback `repository_package_list`;
  on remote getter devices, re-run the official preset sync.
- Backup restore writes files incrementally and does not delete files absent from the backup.
  Secrets (Keystore) are never part of a backup.
- Remote devices list tracked packages only.
- Some new screens are English-only.
- Installation requires user action. The old automatic export, download concurrency and
  external downloader settings remain in the [original preferences](../migration/legacy-room-mapping.md#android-preferences).
- minSdk is 24 (Flutter 3.50 default); the legacy app supported API 23.
- Legacy Kotlin modules remain in the root Gradle build until the post-v1 cutover (see
  `../M5_RELEASE_CHECKLIST.md`).
