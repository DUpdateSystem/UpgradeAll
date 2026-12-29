# UpgradeAll v1 owner verification checklist (device)

Run on a physical device (and a rooted device / emulator with Shizuku where noted). Record the
build commit, Android version and result for each item. CI cannot cover these.

Build under test: Android CI release artifact of the merge commit on
`rewrite/flutter-getter-spine` (package `net.xzos.upgradeall`, `versionCode` 108).

## 1. In-place upgrade from the legacy app

- [ ] Install legacy 0.20.1 (versionCode 107) from the official release, add a few apps from
      GitHub, F-Droid, Google Play, CoolApk and a Magisk module, change language and background
      settings.
- [ ] Before upgrading, export a legacy backup (legacy Restore screen) and keep the APK.
- [ ] Install the v1 release APK over it (`adb install -r`). It must succeed without
      `INSTALL_FAILED_VERSION_DOWNGRADE` (v1 is 108 > 107) and without a signature mismatch
      (same release keystore as legacy releases).
- [ ] Launch v1. It imports the legacy database and supported settings automatically before
      opening the shell. Check Library, favorites, ignored versions, language and check interval.
      Compare warnings and missing definitions with the [mapping](../migration/legacy-room-mapping.md).
- [ ] On a test device, interrupt preparation. Relaunch and check that stale copies are removed.
      For a recoverable failure, fix the cause and tap **Retry** on the recovery page.
- [ ] Check that the original database and preferences remain intact. After success or failure,
      no scratch database or sidecars should remain in `noBackupFilesDir/legacy-room/`.
- [ ] Change a setting and restart twice. Check for duplicate entries, repeated imports or lost
      edits. Review past reports in **Settings → Import from UpgradeAll 0.x**.
- [ ] Check rotation, folding, small screens and round watches on hardware. Verify that Retry
      and the summary close button stay reachable. Record simulated layouts separately.
- [ ] Settings → Data → Backup & restore: export a local backup, restore it, confirm config,
      world and hooks are intact.
- [ ] Fresh install on a clean device also starts and reaches Updates.

## 2. D4 bridge smoke tests

- [ ] Google Play: Sources → Google Play setup; anonymous quick-start succeeds; check and
      download an update for a Play-tracked app. Optional: WebView login, then re-check.
- [ ] CoolApk: set up the CoolApk provider, check and download a CoolApk-tracked app.
- [ ] Magisk: on a rooted device, Library → Magisk lists installed modules; check and install a
      module update for Magisk/KernelSU/APatch; module shows pending reboot.
- [ ] GitHub with and without a PAT; rate-limit message suggests adding a token.
- [ ] IzzyOnDroid and LSPosed Sources cards: status, capabilities, permission grant (ADR-0015).

## 3. Installers

- [ ] System PackageInstaller: install a single APK and a split APK; result returns to Tasks and
      the installed version updates. Unknown-sources permission prompt appears when needed.
- [ ] Shizuku: start Shizuku, grant permission (Settings badge), install single and split APKs.
- [ ] Root: on a rooted device select root installer, install single and split APKs; a failed
      install leaves no abandoned session.
- [ ] Auto-delete toggle removes only staged files after a successful install.
- [ ] Tasks → "Save to…" (SAF) and "Open with another app" work.

## 4. Background checks and notifications

- [ ] Settings → Background & notifications: enable periodic checks, change interval and
      constraints; WorkManager schedule updates (`adb shell dumpsys jobscheduler`).
- [ ] Android 13+: notification permission prompt; deny and re-enable paths behave.
- [ ] When updates are found, an `updates_available` notification appears; tapping opens Updates.
- [ ] Download shows the foreground-service `download_progress` notification; tapping opens Tasks.
- [ ] After reboot, the periodic check is still scheduled.

## 5. WebDAV backup and restore

- [ ] Enter a real WebDAV server, folder and credentials; Test connection succeeds; wrong
      password fails clearly.
- [ ] Upload creates missing folders and writes the backup file.
- [ ] List shows the uploaded backups; restore asks for confirmation and restores files.
- [ ] Password is not shown in plain text after restart and is not in the exported backup.

## 6. Remote getter device

- [ ] Start a getter JSON-RPC endpoint on another machine; Settings → Devices: add it by
      `host:port`, `tcp://` or `http(s)://`, test connection.
- [ ] Its tracked packages appear as a separate device segment on Updates/Library.
- [ ] Stop the remote: the segment degrades to empty without breaking the local device.
- [ ] Restart the app: the remote device list is restored; edit and remove work.

## 7. Discover and repositories

- [ ] Sources → Discover: add the official repository preset; sync checks out `lua-packages-v1`
      and lists the official packages; Track / Untrack updates Library.
- [ ] The official section in `etc/portage/repos.conf` contains `sync-git-branch =
      lua-packages-v1` and `packages-subdir = packages`; the Discover repository status shows
      `packages-subdir packages`, all official packages (344 on `lua-packages-v1`) are listed and
      no `unsupported package kind 'packages'` diagnostics appear.
- [ ] An official section added by an earlier build without `packages-subdir`: tapping the
      official preset sync adds `packages-subdir = packages` before syncing.
- [ ] Search and provider chips filter the list; invalid package diagnostics are readable.

## 8. Linux x86_64 AppImage

- [ ] ELF / ABI audit on a clean Debian 12 (Bookworm, glibc 2.36 / GLib 2.74) build:
      `readelf -d squashfs-root/upgradeall` lists `libgcc_s.so.1` as the first `NEEDED` entry;
      all bundled ELFs stay at `<= GLIBC_2.36`; `g_once_init_enter_pointer` count is 0;
      `ldd -r` reports zero missing libraries or undefined symbols inside Bookworm.
- [ ] GTK + LuaJIT exception-unwinding probe: normal Lua script, `error(...)` throw, and
      platform/bridge branches all survive without SIGSEGV (exit 139).
- [ ] Real GUI flow in an isolated Bookworm environment: sync local/remote repo, track package
      (including multi-repo same-ID binding and multi-platform tags), grant source permissions
      explicitly, check for updates, download artifact, and inspect Tasks.
- [ ] Missing-bridge isolation: Android-only `setup.*` / host-bridge actions fail gracefully
      without crashing the Linux desktop UI.
- [ ] Offline restart & cross-build AppImage swap persistence: tracked packages, source bindings,
      permission grants, and `appearance.json` survive restart offline and swapping between two
      distinct-SHA256 AppImage builds.

## Sign-off

- [ ] All blocking items above pass, or failures are filed with logs (Settings → Logs).
- [x] Super PR #514 merged into `master`.
- [ ] Linux x86_64 AppImage verification (§8) and Android device verification (§§1–7) signed off before release.
