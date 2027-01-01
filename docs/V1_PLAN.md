# UpgradeAll v1 plan (refactor branch → one super-PR)

Status: living document on `rewrite/flutter-getter-spine`. Last updated 2026-12-26.

## 0. Branch and repository model (owner decisions)

| Repo | Where work happens | How it ships |
| --- | --- | --- |
| `DUpdateSystem/getter` | **directly on `master`**. The rewrite (#54, `rewrite/package-cli-spine`) is merged into master; getter is effectively a new library, with no "v1" branch. | Normal pushes/PRs to master. |
| `DUpdateSystem/UpgradeAll` | **`rewrite/flutter-getter-spine`** (the #514 line). "v1" = this branch. | Lands as **one big PR into `master`** once M5 is done. No legacy maintenance branch, no master-replacement scheme. |
| `DUpdateSystem/UpgradeAll-rules` | Official Lua packages live on the new branch `lua-packages-v1` (`packages/` tree); `master` keeps serving the legacy `rules/`. | `lua-packages-v1` merges into `master` only after the official v1 release (D3). |

- UpgradeAll consumes getter as the git submodule `core-getter/src/main/rust/getter`, tracking getter `master` (D1). It currently points at getter `master` `35f504d8`.
- Keeping the refactor branch current is part of the job, not an afterthought:
  - merge `origin/master` into `rewrite/flutter-getter-spine` at least weekly, and always after a user-visible master fix;
  - port master-only fixes to the new code paths in the same week. For getter, port legacy `src/` fixes into `crates/`. For UpgradeAll, port Kotlin app fixes to Flutter, the bridge or getter;
  - bump the submodule to the latest getter master in the same PR that consumes a getter change.
- UI follows `app_flutter/docs/UI_MD3_SPEC.md`: MD3 adaptive navigation (Updates · Library · Tasks · Sources), update-all and selection rules, and device-segmented lists.

## 1. Current state

`rewrite/flutter-getter-spine` is at `cd244d93` (#572) before the M5 release-preparation PR, up to date with `origin/master`. Super-PR #514 stays open and unmerged until M5 and owner review.

### 1.1 Merged slices

| PR | Merge | Content |
| --- | --- | --- |
| #555 | `c2460512` | Slice 1: submodule → getter `61f77a2`; `NativeLib.jsonRpc` passthrough; `SourcePermissionGrantStore` on `permissions.*` (ADR-0015); api_proxy tests migrated to Portage text state. |
| #556 | `73a0741e` | Slice 2a: typed `GetterConfigRpcClient`; config, entries, tags, notes, hooks and `repo.sync` UI. |
| #557 | `51d4a5b3` | Slice 2b: `re_editor` / `re_highlight` Lua code editor on `editor.*` RPCs, with U8 formatting feedback on save. |
| #558 | `ba1eb292` | Slice 3: Google Play-style M3E wavy progress and preparing animation; `unit: "bit"` ÷ 8 fix; wall-clock EMA download speed estimator. |
| #559 | `6f430e1e` | M0/D5: Flutter stable `3.50.4`, Gradle `9.5.1` / AGP `9.3.3`; this plan refreshed with D1–D5. |
| #560 | `b52f3b57` | Submodule → getter `0e396c7e`. |
| #561 | `7ad55b96` | `gplayapi` 4.0.1 compatibility probe with AGP 9.3.3. |
| #562 | `4b10eae1` | `gplayapi` 4.0.1 `PlayBridgeClient` (anonymous-first) and Keystore-backed `HostSecretStore`. |
| #563 | `a9db2818` | Submodule → getter `6840cdb1` (32-bit `mlua::Integer` fix); Play / Keystore / Magisk root-module host bridges (`RootModulesBridge`, `HostBridgeChannelHandler`). |
| #564 | `c699df5d` | Unified provider setup UI (declarative setup steps) and Play WebView login. |
| #565 | `ba68b538` | M2 first install loop: Android `PackageInstaller` session for single/split APKs with result callback, SAF export, external open, Magisk/KernelSU/APatch module install through `RootModulesBridge`, Tasks page install actions, api_proxy `task_prepare_install` / `task_install_result`. |
| #566 | `9fb14c69` | M2 root and Shizuku APK installers (`RootApkInstaller`, `ShizukuApkInstaller`) for single/split APKs, `shizuku.status` / `shizuku.requestPermission`, Settings → Installation installer choice (system / Shizuku / root) and auto-delete toggle, Tasks install routing by preference, and path-confined staged artifact cleanup after successful installs. |
| #567 | `692e56b8` | M3 background update checks, notifications and download foreground service: WorkManager `BackgroundUpdateCheckWorker`, `BackgroundCheckScheduler` periodic work with constraints, `updates_available` / `download_progress` notification channels, `DownloadForegroundService`, notification taps open Updates / Tasks, and a live Settings → Background & notifications section. |

| #568 | `2a5aaeb4` | M4 Logs page on getter `runtime.logs` / `runtime.logs.clear`; submodule → getter `98b8aeec`; ADR ownership split (§3). |
| #569 | `3066074b` | M4 Library Magisk filter with installed module inventory (`root.listModules`); per-package tracking options. |
| #570 | `b2ef4f15` | M4 Discover repository browser, official Lua repository preset, IzzyOnDroid/LSPosed Sources entries. |
| #571 | `e4e0dc7f` | M4 Settings → Data backup & restore (local SAF + WebDAV); remote getter devices. |
| #572 | `cd244d93` | M4 submodule → getter `35f504d8`; official preset writes `sync-git-branch = lua-packages-v1`; Discover uses `repo.packages` with the Android `repository_package_list` fallback for the `packages/` layout. |
| #573 | `b2dfe758` | M5 release preparation: legacy module audit and cutover list (`docs/M5_RELEASE_CHECKLIST.md`), fdroiddata recipe draft, v1 changelog, device verification checklist (`docs/release/`); `versionCode` 105 → 108 so v1 installs over legacy 0.20.1 (107). |
| this PR | — | M5 submodule → getter `b4b77df9` (getter #110, `packages-subdir`); official preset writes `packages-subdir = packages` and adds it to an official section configured earlier without one; Discover shows `packages-subdir` in the repository status. |

Earlier in this branch: `origin/master` merge (`90c95ae8`), legacy rule converter (`540c320c`), committed api_proxy `Cargo.lock` (`290ffa6d`), and this plan (`97ae8529`).

### 1.2 Toolchain (D5: follow Flutter stable)

| Component | Version |
| --- | --- |
| Flutter / Dart (CI pin in `release.yml` and `upgradeall-rewrite-validation.yml`) | `3.50.4` / `3.14.4` (latest stable as of 2026-12-26) |
| `app_flutter/android` Gradle wrapper | `9.5.1` |
| `app_flutter/android` AGP | `9.3.3` (built-in Kotlin; `getter_bridge` does not apply KGP) |
| Root legacy Gradle / AGP / Kotlin (unchanged, follows `master`) | `9.4.1` / `9.2.1` / `2.4.21` |
| compileSdk / targetSdk, NDK, JDK | 36 / 36, `29.0.14206865`, 21 |

Flutter 3.50 wants Gradle ≥ 9.5.0 and AGP ≥ 9.3.1 to avoid its "support will soon be dropped" warning. AGP 9.4 and 9.5 require Gradle ≥ 9.6.0, so AGP stays on the 9.3 line that Flutter 3.50 ships as its template default.

Local checks on this tree (Flutter 3.50.4): `flutter analyze` no issues, `flutter test` 207/207 after #572. Four provider-setup files merged in #564 are not `dart format` clean; CI does not run `dart format`. The box has no JDK or Android SDK, so the Gradle/AGP bump and the APK builds are verified by CI.

### 1.3 Legacy rule conversion

`python3 tools/legacy_rules/convert_legacy_rules.py <UpgradeAll-rules> <out>` converts **204 / 349** rules: 188 GitHub (incl. GitHub加速), 16 F-Droid.

Skipped:

| Reason | Count |
| --- | --- |
| Google Play | 79 |
| CoolApk | 41 |
| GitLab | 12 |
| Magisk module targets | 8 |
| 手机乐园 | 3 |
| Z直播 | 1 |
| duplicate package id | 1 |

Per D4, the Google Play, CoolApk and Magisk rules are **required** for alpha, so they need providers and converted packages before release. Since getter `0e396c7e` (getter #93), offline `getter repo validate` installs stub `getter.provider.*` hosts, and all **204/204** converted packages on `UpgradeAll-rules` `lua-packages-v1` passed validation. GitLab, CoolApk, Google Play and Magisk rules were migrated afterwards (`513ad26`), so `lua-packages-v1` now holds **344/344** packages.

## 2. Gap list

Legend: ✅ done · 🟡 partial · ❌ missing. Sizes are rough (S < 300 LOC, M 300–1000, L > 1000).

| # | Area | Status | Where (today) | What is missing | Size |
| --- | --- | --- | --- | --- | --- |
| 1 | GitHub provider | ✅ | getter `github_releases.rs`, `github_autogen.rs`, `luaclass/github_android_apk.lua`; GitHub/GitLab PAT secret lookup (#101); download mirrors and structured rate-limit handling (#106) | Getter side done (token/auth, 403/429 rate-limit diagnostics with `suggest_pat` and stale-cache fallback, `github` mirror prefixes). Asset filter UI remains a UI item | S |
| 2 | F-Droid provider | ✅ | `fdroid_catalog.rs`, `fdroid_signed_index.rs`, `fdroid_autogen.rs`, `luaclass/fdroid_android.lua`; live refresh on cache miss (getter #103) | Getter side done | S |
| 3 | IzzyOnDroid | ✅/🟡 | `KNOWN_FDROID_ENDPOINTS` wired into the Lua host + autogen (getter #103) | ✅ Sources UI: IzzyOnDroid setup card (`provider.setup.*`) with privacy/status/capabilities and ADR-0015 permission grant entry | S |
| 4 | GitLab provider | ✅ | getter `luaclass.gitlab_android_apk` + host + autogen (#94) | — | M |
| 5 | LSPosed repo provider | ✅ | getter LSPosed modules repository Lua host and luaclass (#104); Sources UI setup card with status, capabilities and ADR-0015 permission grant entry | — | M |
| 6 | Old rules import | 🟡 | `tools/legacy_rules/convert_legacy_rules.py` | Official Lua package repo to publish them; offline validate with stub hosts done (getter `0e396c7e`, 204/204); GitLab/Magisk after providers | S |
| 7 | Room migration | 🟡 | getter `legacy_room.rs` (ops + storage), app `migration_page.dart`, `LegacyRoomImportPreparer.kt` | On-device upgrade test from 0.20.x (`docs/release/V1_VERIFICATION_CHECKLIST.md` §1); mapping of hub-specific settings; ignore lists | M |
| 8 | Installed-app scan | ✅/🟡 | platform_adapter `InstalledInventoryScanOptions`, `installed_autogen_page.dart`; Library `magisk` filter lists installed modules via `root.listModules` | Package-visibility UX on Android 11+; device test of the Magisk inventory on a rooted device | S |
| 9 | Download (background, resume) | ✅/🟡 | getter HTTP Range resume and automatic retry (#105); Android `DownloadForegroundService` (#567) | External downloader option (optional, M4) | S |
| 10 | Installer: normal (PackageInstaller session) | 🟡 | `ApkSessionInstaller.kt`, `PackageInstallerStatusReceiver.kt`, `InstallLogic.kt`; api_proxy `task_prepare_install` / `task_install_result`; Tasks page Install action | Device/emulator install test; unknown-sources permission prompt UI | S–M |
| 11 | Installer: SAF / external file | ✅ | `ArtifactExport.kt` (`install.exportSaf` via `ACTION_CREATE_DOCUMENT`, `install.openExternal` via `FileProvider`); Tasks page “Save to…” / “Open with another app” | — | S |
| 12 | Installer: Shizuku | ✅ | `ShizukuApkInstaller.kt` (Shizuku 13.1.5 public AIDL `IShizukuService.newProcess`, `pm install-*` sessions), `shizuku.status` / `shizuku.requestPermission`, Settings Shizuku badge | Device test with Shizuku running | M |
| 13 | Installer: root | ✅ | `RootApkInstaller.kt` (`su -c` + `pm install-create` / `install-write` / `install-commit`, abandon on failure) for single and split APKs | Device test on a rooted device | S–M |
| 14 | Background checks | ✅/🟡 | WorkManager `BackgroundUpdateCheckWorker` + `BackgroundCheckScheduler`, Settings → Background & notifications (#567) | Device test | S |
| 15 | Notifications | ✅/🟡 | `updates_available` and `download_progress` channels, Android 13+ `POST_NOTIFICATIONS` handling (#567) | Device test | S |
| 16 | UI parity (main screens) | 🟡 | MD3 UI (`app_flutter/lib/features/*`) per `UI_MD3_SPEC.md` | see §2.1 | M–L |
| 17 | Settings | 🟡 | `settings_page.dart` (appearance, language, devices, data) | see §2.2 | M |
| 18 | Logs | ✅ | `logs_page.dart` on getter `runtime.logs` / `runtime.logs.clear` (#107): level chips, target/text search, reload, incremental `since_id` tail, copy, clear with confirmation, buffer stats | — | S–M |
| 19 | F-Droid buildability | 🟡 | api_proxy `Cargo.lock` committed; draft recipe `docs/release/fdroiddata-net.xzos.upgradeall.yml` (Flutter 3.50.4 and rustup srclibs, NDK `29.0.14206865`, `gcc-multilib`, `submodules: true`, `cargo vendor --locked` verified offline locally) | Build the draft on an F-Droid buildserver; pin the release commit | S |

### 2.1 Old screens → Flutter routes

| Legacy Activity | Flutter route (MD3 spec) | Status |
| --- | --- | --- |
| `MainActivity` (home) | `AppShell`: Updates · Library · Tasks · Sources | 🟡 (shell done, data partly demo) |
| `AppsActivity` (app list) | Library | 🟡 |
| `MagiskModuleActivity` | Library filter `magisk` | ✅ (Library `magisk` chip: tracked `magisk/…` packages plus installed modules from `root.listModules`, matched modules link to detail, unavailable state without root) |
| `AppDetailActivity` | `package_detail_page.dart` | 🟡 (insight/release notes API proposed) |
| `AppSettingActivity` (per-app) | detail → tracking options | ✅ (`TrackingOptionsSection`: `# pin-version:` baseline via `file.read`/`file.write`, `~beta`/`~prerelease` in `package.accept_keywords`, `package.mask` ignore via `atom.add`/`atom.remove`, tags/notes via `tags.set`/`notes.set`; advanced files offer the Lua editor) |
| `DiscoverActivity` (cloud rules) | Add package / Sources → official repo | ✅ (`DiscoverPage`: official `UpgradeAll-rules` preset written via `file.read`/`file.write` on `etc/portage/repos.conf` then `repo.sync`; repository package list, live search, provider chips, Track/Untrack via `world.list` + `atom.add`/`atom.remove`; reachable from Sources and Add package) |
| `HubManagerActivity` | Sources | 🟡 |
| `FileManagementActivity` (downloads) | Tasks | 🟡 |
| `LogActivity` | Settings → Logs | ✅ |
| `SettingsActivity` | Settings | 🟡 |
| `AboutActivity` | Settings → About | 🟡 |
| `RestoreActivity` (backup/restore, WebDAV) | Settings → Data | ✅ (Settings → Data → **Backup & restore**: local export/restore of getter config files via SAF `backup.exportDocument` / `backup.importDocument` with validation and confirmation; WebDAV settings, test, upload, list and restore through `WebDavLogic` on the host, password in Keystore `webdav.password`; secrets excluded) |

### 2.2 Old settings keys

| Legacy key(s) | v1 plan |
| --- | --- |
| `language_locale_code`, `locale_custom` | ✅ language setting |
| `background_sync_time`, `auto_start_update` | M3 (WorkManager) |
| `auto_install`, `install_apk_api` | 🟡 `install_apk_api`: Settings → Installation installer choice (system / Shizuku / root), persisted in host SharedPreferences and used by Tasks install routing; `auto_install` still M2 |
| `auto_delete_file`, `auto_dump_download_file` | 🟡 `auto_delete_file`: Settings toggle (default off); after a successful install the host deletes only staged files inside getter staging (`getter/var/cache/distfiles`, legacy `getter/downloads`); `auto_dump_download_file` still M2 |
| `download_max_task_num`, `download_thread_num`, `download_auto_retry_max_attempts` | M2 (getter runtime limits) |
| `enforce_use_external_downloader`, `external_downloader_package_name` | M4 (optional) |
| `applications_ignore_system_app` | ✅ scan option `include_system_apps` |
| `auto_update_app_config`, `auto_update_hub_config`, `custom_cloud_rules_hub_url`, `update_server_url` | replaced by repository list + refresh (M1/M4) |
| `data_expiration_time` | getter cache TTL (M1) |
| `webdav_*` | ✅ M4 backup/restore (host prefs `upgradeall_webdav`; password in Keystore; original `upgradeall_data_backup` stays local for rollback) |
| `enable_simple_button_main` | dropped (MD3 layout) |

## 3. Documentation ownership

- **getter repo** owns everything about the library and Lua contract: `docs/lua-api/*`, the package/repository model, provider modules, runtime, and storage ADRs. In UpgradeAll's numbering these are ADR 0001, 0004, 0005, 0006, 0010, 0011, 0012 and 0013. Move them to getter in M0 and keep stubs here that link to them.
- **UpgradeAll** keeps the app/bridge ADRs: 0002 (getter↔Flutter platform boundary), 0007 (bridge contract), 0008 (Flutter product APK), 0009 (Android adapter / package visibility) and 0014 (prepare-only APK handoff). It also keeps `docs/app/*`, `app_flutter/docs/UI_MD3_SPEC.md` and this plan. ADR 0003 (legacy Room migration) is split: the mapping goes to getter, the device flow stays here. ADR 0015 (no source permission exemption, D2) is not assigned yet; it spans getter `permissions.*` and the app grant UI.
- The older `docs/adr/0001–0007` set is superseded by `docs/architecture/adr`. Archive it in M0 so there is one numbering.
- Status: done. getter #108 imported the getter-owned ADRs into getter `docs/adr/`; UpgradeAll replaced 0001, 0004, 0005, 0006 and 0010–0013 with stubs linking to `https://github.com/DUpdateSystem/getter/blob/master/docs/adr/<file>`, kept the UpgradeAll/Android device-flow half of 0003 with a split note linking to the getter half, and archived the old `docs/adr/0001–0007` set under `docs/adr/archive/`.

## 4. Milestones to a mergeable super-PR

| M | Scope | Exit criteria | Est. |
| --- | --- | --- | --- |
| **M0 Sync & hygiene** | Done: submodule at getter `0e396c7e`; getter CI runs `cargo test --workspace` (`tests/script/cargo_test.sh`); CI follows Flutter stable (`3.50.4`); `app_flutter` on Gradle `9.5.1` / AGP `9.3.3`; `getter_bridge` uses built-in Kotlin; this plan refreshed with D1–D5. ADR split (§3) done; still open: keep the weekly master→refactor merge. | Both CIs green on pushed SHAs | ~1 wk |
| **M1 Providers** | Status: implemented (providers merged in getter through `35f504d8`; Play/CoolApk/Magisk host bridges #562–#564; `lua-packages-v1` 344/344 validated). Device end-to-end checks pending. | Known F-Droid endpoints in the Lua host + autogen (Izzy). Live refresh on cache miss. GitHub token/mirror. GitLab and LSPosed providers. **Google Play, CoolApk and Magisk providers and packages (required for alpha, D4).** Offline `repo validate` with stub hosts (done in getter `0e396c7e`, 204/204 pass). Publish the converted packages, including Play/CoolApk/Magisk, on `UpgradeAll-rules` branch `lua-packages-v1`. | `repo validate` passes on converted rules; Izzy app updates end to end; Google Play, CoolApk and Magisk apps check and update end to end through the bridge | 2–3 wk |
| **M2 Download + install loop** | Status: implemented (#565, #566: resume/retry, session/SAF/external, Shizuku, root, module install, cleanup). Device/emulator install E2E pending; `auto_install` not carried over. | Resume/retry downloads. PackageInstaller session installer + result back to getter (first slice: session installer for single/split APKs, SAF export, external open, Magisk/KernelSU/APatch module install through `RootModulesBridge`, results recorded via `task_install_result`). Shizuku and root APK installers. Artifact cleanup. | Instrumented E2E: add → check → download → install → installed version updates, including a Google Play, a CoolApk and a Magisk target | 2–3 wk |
| **M3 Background** | Status: implemented (#567). Device test pending. | WorkManager periodic check, notifications, foreground download service. | Device test with a fake provider: notification appears; settings toggles are live | ~1 wk |
| **M4 Parity** | Status: implemented (#568–#572: Logs, per-package settings, Magisk library, Discover, backup/restore + WebDAV, remote devices). Pending: on-device upgrade test 0.20.x → v1. getter `packages-subdir` wire-up for Discover done (getter `b4b77df9`). | Logs page, per-package settings, Discover/official repo browser, backup/restore (WebDAV), devices (remote getter RPC per UI spec §5). On-device upgrade test 0.20.x → v1 with Room import. | §2.1/§2.2 rows ✅ or explicitly dropped | 2–3 wk |
| **M5 Super-PR** | Status: release preparation done (legacy modules audited and intentionally retained until post-v1 cutover, see `docs/M5_RELEASE_CHECKLIST.md`; fdroiddata draft, changelog, verification checklist; `versionCode` 108). getter `packages-subdir` wire-up done (getter `b4b77df9` + `packages-subdir = packages`). Pending: owner device testing, owner review and merge of #514. | Remove legacy Kotlin modules from the build (`app`, `core-*`, `app-backup`) or move them under `legacy/`. Same `applicationId` and signing for an in-place upgrade. fdroiddata recipe. Changelog. Open the PR `rewrite/flutter-getter-spine` → `master`. | PR green; owner review; alpha release **with Google Play, CoolApk and Magisk support** (D4) | ~1 wk |

## 4.1 Post-#514 status & Linux x86_64 AppImage track

Super PR #514 is merged into `master`. Remaining verification tracks:

1. **Android device verification**: in-place upgrade from 0.20.x with Room import, D4 bridges (Google Play, CoolApk, Magisk), installers, background checks, WebDAV and remote devices (`docs/release/V1_VERIFICATION_CHECKLIST.md` §§1–7).
2. **Linux x86_64 desktop AppImage**:
   - Implemented: native FFI bridge (`libapi_proxy.so` via `upa_call` / `upa_free`), `LinuxGetterAdapter`, `LinuxAppSettings` (`appearance.json` with corrupted/read-only recovery), multi-repo same-ID source binding, multi-platform package tags, dynamic Lua bridge & explicit permission grants, bundled `git` client in `tools/package-appimage.sh`, and `libgcc_s.so.1` first-`NEEDED` link order for GTK + LuaJIT unwinding.
   - Build baseline: clean Debian 12 (Bookworm, glibc 2.36 / GLib 2.74) environment so binaries stay at `<= GLIBC_2.36` with zero `g_once_init_enter_pointer` (GLib 2.80+) references.
   - Support boundaries on Linux: Android host bridge (`hostBridge == null`), legacy Room migration, Android installed-app autogen, APK/Magisk host installers, WorkManager background checks, and SAF/Keystore backup are Android-only and gracefully disabled or report `unavailable`.
   - Runtime GUI end-to-end verification, offline restart, and cross-build AppImage swap persistence are tracked in `docs/release/V1_VERIFICATION_CHECKLIST.md` §8.

### Historical pre-merge note for #514

1. Owner device testing: in-place upgrade from 0.20.x with Room import, D4 bridges, installers,
   background checks, WebDAV and remote devices (`docs/release/V1_VERIFICATION_CHECKLIST.md`).
2. Final owner review and merge of Super PR #514 (`rewrite/flutter-getter-spine` → `master`).

Closed: getter `packages-subdir` support (getter #110, `b4b77df9`) is wired into Discover. The
official preset writes `packages-subdir = packages` next to `sync-git-branch = lua-packages-v1`,
so `repo.packages` lists the official `packages/<kind>/…` layout on every platform.

## 5. Owner decisions

- **D1 – decided (2026-12-26): keep the git submodule.** `core-getter/src/main/rust/getter` stays a git submodule tracking `DUpdateSystem/getter` `master`.
- **D2 – decided (ADR-0015).** No source is exempt from requested permissions, including built-in GitHub and F-Droid. The exemption proposal is dropped. The user grants every permission a source requests in one confirmation (network included). Revocation stays per permission. Update all still skips packages with a pending grant. Getter (now at `0e396c7e`) exposes `permissions.list`, `permissions.grant`, `permissions.revoke`, and `permissions.grantAllPending` backed by `etc/permissions`; `SourcePermissionGrantStore` routes reads and mutations through `NativeLib.jsonRpc` (`GetterRpcClient`) with no second local authority and no implicit grant for built-in modules.
- **D3 – decided (2026-12-26): reuse `UpgradeAll-rules` on a new branch.** The official Lua package repository reuses `DUpdateSystem/UpgradeAll-rules` with a new `packages/` tree on a new branch (`lua-packages-v1`). The branch is merged into `master` only after the official v1 release.
- **D4 – decided (2026-12-26): alpha must include Google Play, CoolApk and Magisk.** They stay in alpha scope as proof that the bridge works properly; migrated apps from those hubs must not ship as "no package script".
- **D5 – decided (2026-12-26): follow Flutter stable.** CI tracks the latest stable release, and other updatable dependencies (Gradle, AGP, pub packages) are kept current where compatible.
- **PR policy (2026-12-26):** getter PRs are merged when they can be. Pre-refactor UpgradeAll PRs (#549–#554, #529) stay untouched, and #514 stays open until M5.
