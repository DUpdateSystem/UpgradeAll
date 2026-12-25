# UpgradeAll v1 plan (refactor branch → one super-PR)

Status: living document on `rewrite/flutter-getter-spine`. Last updated 2026-12-10.

## 0. Branch and repository model (owner decisions)

| Repo | Where work happens | How it ships |
| --- | --- | --- |
| `DUpdateSystem/getter` | **directly on `master`**. The rewrite (#54, `rewrite/package-cli-spine`) is merged into master; getter is effectively a new library, with no "v1" branch. | Normal pushes/PRs to master. |
| `DUpdateSystem/UpgradeAll` | **`rewrite/flutter-getter-spine`** (the #514 line). "v1" = this branch. | Lands as **one big PR into `master`** once M5 is done. No legacy maintenance branch, no master-replacement scheme. |

- UpgradeAll consumes getter as the git submodule `core-getter/src/main/rust/getter`. It currently points at getter PR #64 head `089876e` (workspace CI on top of master `03ae333`). If #64 merges, move the pointer to getter `master`.
- Keeping the refactor branch current is part of the job, not an afterthought:
  - merge `origin/master` into `rewrite/flutter-getter-spine` at least weekly, and always after a user-visible master fix;
  - port master-only fixes to the new code paths in the same week. For getter, port legacy `src/` fixes into `crates/`. For UpgradeAll, port Kotlin app fixes to Flutter, the bridge or getter;
  - bump the submodule to the latest getter master in the same PR that consumes a getter change.
- UI follows `app_flutter/docs/UI_MD3_SPEC.md`: MD3 adaptive navigation (Updates · Library · Tasks · Sources), update-all and selection rules, and device-segmented lists.

## 1. Current state

### 1.1 Commits made in this pass (local until pushed)

getter `master` (on top of `a428c54`):

| Commit | Content |
| --- | --- |
| `f4bfe21` | Merge #54 `rewrite/package-cli-spine` (`e7cc5ce`). Legacy `src/` files modified on master but deleted by the rewrite are deleted here; `Cargo.toml`/`Cargo.lock` come from the rewrite. |
| `8560d67` | Port of the legacy master fixes into the crates. `http_agent.rs` is the shared TLS agent: platform verifier for downloads, GitHub releases **and the F-Droid onboarding import**, which previously used ureq's default agent. IzzyOnDroid is read through the SHA-256-signed v2 `entry.jar` (cert `3bf0d6ab…937a`); `entry.json` pins the size and SHA-256 of `index-v2.json`. Adds `KNOWN_FDROID_ENDPOINTS` (official + `izzyondroid`, with legacy hub UUIDs), `parse_fdroid_index_document` / `parse_fdroid_index_v2_json` / `parse_fdroid_entry_json`, and two `#[ignore]` live tests. |
| `c6a7438` | clippy `-D warnings`: explicit `truncate(false)` on the autogen lock, `StartupWarning` initializer, `too_many_arguments` allow; drop unused `toml` dependency. |
| `03ae333` | `rsa = { version = "0.10.0", features = ["pkcs1v15"] }` and `rsa::PublicKey` (0.10.0 final gates pkcs1v15 and deprecates `RsaPublicKey`). |

The legacy master fix *deterministic provider tests* (`62ff68c`) only touched the legacy F-Droid/LSPosed providers. Its intent, no live network in the default run, carries over: every live test is `#[ignore]`. An LSPosed provider does not exist yet in the crates (see the gap list).

UpgradeAll `rewrite/flutter-getter-spine` (on top of `8dff8719`, which already includes the MD3 UI):

| Commit | Content |
| --- | --- |
| `90c95ae8` | Merge `origin/master`. `libs.versions.toml` comes from master (AGP 9.2.1, Kotlin 2.4.21, KSP 2.3.14). `android.yml` keeps the Flutter job and takes master's `paths-ignore`, `permissions: contents: read`, setup-android@v4, heredoc env writes and non-fatal Telegram, and drops delete-workflow-runs. |
| `04c538a2` | Submodule → getter master `03ae333`. |
| `a7abf65b` | api_proxy tests: new `task_id` / `android_apk_install` fields; platform_adapter derives `Default`; api_proxy clippy. |
| `290ffa6d` | Commit `core-getter/src/main/rust/api_proxy/Cargo.lock`, seeded from getter's lock (un-ignored in `.gitignore`). |
| `540c320c` | `tools/legacy_rules/convert_legacy_rules.py`. |
| `9afe9216` | app_flutter AGP 9.2.1 / KGP 2.4.21 / Gradle 9.4.1 + regenerated Linux plugin registrant (`dynamic_color`). |
| `97ae8529` | `docs/V1_PLAN.md`. |
| (this commit) | Submodule → getter PR #64 `089876e` (CI scripts only; library tree is `03ae333`). Pin Flutter 3.50.2, `setup-android@v4`, rename `FLUTTER_BUILD_*` env vars, built-in Kotlin for `getter_bridge`. |

### 1.2 Build and test results (box: Rust 1.100.1, Flutter 3.50.2 / Dart 3.14.2, JDK 21, NDK 29.0.14206865, android-36)

| Check | Result |
| --- | --- |
| getter `cargo fmt --all --check` | ✅ |
| getter `cargo clippy --workspace --all-targets --all-features -D warnings` | ✅ 0 warnings |
| getter `cargo test --workspace --all-features` | ✅ 352 passed, 0 failed, 2 ignored (live) |
| getter `cargo test --workspace` (default features) | ✅ 329 passed, 0 failed, 2 ignored |
| getter live tests (`-- --ignored`, Izzy entry.jar + index-v2.json) | ✅ 2/2 |
| getter `tests/script/cargo_test.sh` (what CI runs) | At `03ae333` this ran **0** crate tests (`cargo test` only hits the root facade). PR #64 (`089876e`) passes `--workspace`. |
| api_proxy `cargo test` / clippy / fmt | ✅ 22 passed / clean |
| platform_adapter `cargo test` / clippy | ✅ 5 passed / clean |
| `flutter analyze` | ✅ No issues found |
| `flutter test` | ✅ 58 passed |
| `flutter build apk --debug` (Rust bridge for 3 ABIs) | ✅ `app-debug.apk` (~238 MiB) with `libapi_proxy.so` for arm64-v8a, armeabi-v7a, x86_64 |
| `app_flutter/android ./gradlew :app:testDebugUnitTest` | ✅ |
| `tools/verify_flutter_apk_bridge.py` | ✅ |

Fixes needed for the APK build:
1. Flutter 3.50 requires AGP ≥ 9.1.1 and KGP ≥ 2.4.10, so `app_flutter/android` moves to AGP 9.2.1, KGP 2.4.21 and Gradle 9.4.1.
2. The armv7 LuaJIT host build (`HOST_CC="cc -m32"`) needs `gcc-multilib g++-multilib` on the host. CI already installs them. Local and F-Droid builds must install them too.

CI on `97ae8529` (after this branch became mergeable again):

- `UpgradeAll Rewrite Validation` did not run on the earlier push of `8dff8719`. The workflow's `push` trigger is `master` only, and GitHub does not run `pull_request` workflows while the PR conflicts with its base (it cannot build the merge ref). #514 was conflicted at `8dff8719`, so neither trigger fired. The merge in `90c95ae8` made the PR mergeable, and the `97ae8529` push did start both workflows.
- That rewrite-validation run then failed in `android-actions/setup-android@v3`, which still installs the removed SDK package `tools`. Android CI uses `@v4` and got past SDK setup.
- Android CI failed later in `just verify` → `flutter test` with `FLUTTER_BUILD_NAME is used by the framework and cannot be set in the environment`. The version step exported that name before `flutter test`.

This commit pins Flutter `3.50.2`, switches the rewrite workflow to `setup-android@v4`, exports `UPGRADEALL_BUILD_NAME` / `UPGRADEALL_BUILD_NUMBER`, and turns on `android.builtInKotlin` so `getter_bridge` no longer applies the Kotlin Gradle plugin. Built-in Kotlin does not compile `.kt` files that are only on `java.srcDirs`, so `InstalledInventoryProvider.kt` is also on `kotlin.srcDirs`.

Re-checked on this tree (getter `089876e`, Rust 1.100.1, Flutter 3.50.2): `api_proxy` 22 tests, `platform_adapter` 5 tests, `flutter analyze` clean, `flutter test` 58 passed, debug APK contains `libapi_proxy.so` for arm64-v8a, armeabi-v7a, and x86_64 plus `NativeLib` and `InstalledInventoryProvider`. The getter library tree is unchanged from `03ae333`, so the workspace numbers above still describe that code.

Remaining warning:
- Gradle 9.4.1 and AGP 9.2.1 support will "soon be dropped". Flutter wants Gradle ≥ 9.5.0 and AGP ≥ 9.3.1. The versions in tree already meet the hard floor (AGP ≥ 9.1.1, Kotlin ≥ 2.4.10) and are what this APK build uses.

Not run here: the full `just verify` (it duplicates the checks above plus a second APK build; skipped because box disk was nearly full) and any on-device or emulator run.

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

`getter repo validate` reports `package.lua_runtime` for all 204, because offline validation does not install `getter.provider.*` hosts. This is a getter gap (M1), not a converter bug.

## 2. Gap list

Legend: ✅ done · 🟡 partial · ❌ missing. Sizes are rough (S < 300 LOC, M 300–1000, L > 1000).

| # | Area | Status | Where (today) | What is missing | Size |
| --- | --- | --- | --- | --- | --- |
| 1 | GitHub provider | 🟡 | getter `github_releases.rs`, `github_autogen.rs`, `luaclass/github_android_apk.lua` | Token/auth and rate-limit handling, GitHub mirror/proxy (legacy "GitHub加速"), asset filter UI | M |
| 2 | F-Droid provider | 🟡 | `fdroid_catalog.rs`, `fdroid_signed_index.rs`, `fdroid_autogen.rs`, `luaclass/fdroid_android.lua` | Lua host: live refresh on cache miss; autogen only accepts the official endpoint | M |
| 3 | IzzyOnDroid | 🟡 | `KNOWN_FDROID_ENDPOINTS`, v2 entry.jar verify, `parse_fdroid_index_v2_json` (this pass) | Wire known endpoints into the Lua host + autogen (`endpoint_id = "izzyondroid"`), Sources UI entry | S–M |
| 4 | GitLab provider | ❌ | legacy only (`src/websdk/.../gitlab.rs` deleted in merge) | `luaclass.gitlab_android_apk` + host + autogen | M |
| 5 | LSPosed repo provider | ❌ | legacy only | provider + luaclass + deterministic fixture tests | M |
| 6 | Old rules import | 🟡 | `tools/legacy_rules/convert_legacy_rules.py` | Official Lua package repo to publish them; offline validate with stub hosts; GitLab/Magisk after providers | S |
| 7 | Room migration | 🟡 | getter `legacy_room.rs` (ops + storage), app `migration_page.dart`, `LegacyRoomImportPreparer.kt` | On-device upgrade test from 0.20.x; mapping of hub-specific settings; ignore lists | M |
| 8 | Installed-app scan | ✅/🟡 | platform_adapter `InstalledInventoryScanOptions`, `installed_autogen_page.dart` | Magisk module inventory; package-visibility UX on Android 11+ | S |
| 9 | Download (background, resume) | 🟡 | getter `download.rs` (runtime task, foreground) | Range/resume, retries, Android foreground service/WorkManager, external downloader option | M–L |
| 10 | Installer: normal (PackageInstaller session) | ❌ | Kotlin only has `prepareInstall` (ADR 0014 prepare-only handoff) | Session install + result receiver → `install-result` back to getter | M |
| 11 | Installer: SAF / external file | ❌ | — | SAF export/open with installer intent | S |
| 12 | Installer: Shizuku | ❌ | legacy `core-installer/.../ApkShizukuInstaller.kt` | Port to bridge | M |
| 13 | Installer: root | ❌ | legacy `core-shell`, `ApkSystemInstaller.kt` | Port to bridge | S–M |
| 14 | Background checks | ❌ | Settings shows a disabled "preview" switch | WorkManager periodic job calling getter startup/check; battery/network constraints | M |
| 15 | Notifications | ❌ | Settings shows `apiMissingBody('scheduler / notifications')` | Update-available + download/install progress notifications; channels | S–M |
| 16 | UI parity (main screens) | 🟡 | MD3 UI (`app_flutter/lib/features/*`) per `UI_MD3_SPEC.md` | see §2.1 | M–L |
| 17 | Settings | 🟡 | `settings_page.dart` (appearance, language, devices, data) | see §2.2 | M |
| 18 | Logs | ❌ | `logs_page.dart` placeholder (`runtime.logs / diagnostics stream`) | getter log/diagnostic stream API + page | S–M |
| 19 | F-Droid buildability | 🟡 | api_proxy `Cargo.lock` committed (this pass) | fdroiddata recipe for Flutter + Rust + NDK + `gcc-multilib`; srclibs for Flutter; offline cargo vendor; reproducible version code | M |

### 2.1 Old screens → Flutter routes

| Legacy Activity | Flutter route (MD3 spec) | Status |
| --- | --- | --- |
| `MainActivity` (home) | `AppShell`: Updates · Library · Tasks · Sources | 🟡 (shell done, data partly demo) |
| `AppsActivity` (app list) | Library | 🟡 |
| `MagiskModuleActivity` | Library filter `magisk` | ❌ (no Magisk kind) |
| `AppDetailActivity` | `package_detail_page.dart` | 🟡 (insight/release notes API proposed) |
| `AppSettingActivity` (per-app) | detail → tracking options | ❌ (needs tracked-package policy writer) |
| `DiscoverActivity` (cloud rules) | Add package / Sources → official repo | ❌ (needs official Lua repo) |
| `HubManagerActivity` | Sources | 🟡 |
| `FileManagementActivity` (downloads) | Tasks | 🟡 |
| `LogActivity` | Settings → Logs | ❌ |
| `SettingsActivity` | Settings | 🟡 |
| `AboutActivity` | Settings → About | 🟡 |
| `RestoreActivity` (backup/restore, WebDAV) | Settings → Data | ❌ |

### 2.2 Old settings keys

| Legacy key(s) | v1 plan |
| --- | --- |
| `language_locale_code`, `locale_custom` | ✅ language setting |
| `background_sync_time`, `auto_start_update` | M3 (WorkManager) |
| `auto_install`, `install_apk_api` | M2 (installer choice: system / Shizuku / root) |
| `auto_delete_file`, `auto_dump_download_file` | M2 (staged artifact cleanup) |
| `download_max_task_num`, `download_thread_num`, `download_auto_retry_max_attempts` | M2 (getter runtime limits) |
| `enforce_use_external_downloader`, `external_downloader_package_name` | M4 (optional) |
| `applications_ignore_system_app` | ✅ scan option `include_system_apps` |
| `auto_update_app_config`, `auto_update_hub_config`, `custom_cloud_rules_hub_url`, `update_server_url` | replaced by repository list + refresh (M1/M4) |
| `data_expiration_time` | getter cache TTL (M1) |
| `webdav_*` | M4 backup/restore |
| `enable_simple_button_main` | dropped (MD3 layout) |

## 3. Documentation ownership

- **getter repo** owns everything about the library and Lua contract: `docs/lua-api/*`, the package/repository model, provider modules, runtime, and storage ADRs. In UpgradeAll's numbering these are ADR 0001, 0004, 0005, 0006, 0010, 0011, 0012 and 0013. Move them to getter in M0 and keep stubs here that link to them.
- **UpgradeAll** keeps the app/bridge ADRs: 0002 (getter↔Flutter platform boundary), 0007 (bridge contract), 0008 (Flutter product APK), 0009 (Android adapter / package visibility) and 0014 (prepare-only APK handoff). It also keeps `docs/app/*`, `app_flutter/docs/UI_MD3_SPEC.md` and this plan. ADR 0003 (legacy Room migration) is split: the mapping goes to getter, the device flow stays here.
- The older `docs/adr/0001–0007` set is superseded by `docs/architecture/adr`. Archive it in M0 so there is one numbering.

## 4. Milestones to a mergeable super-PR

| M | Scope | Exit criteria | Est. |
| --- | --- | --- | --- |
| **M0 Sync & hygiene** | Getter master already contains #54 (`03ae333`). Flutter `3.50.2` is pinned in CI and `getter_bridge` uses built-in Kotlin. Still open: getter CI should test the workspace (`cargo test --workspace --all-features`), move app_flutter to the AGP/Gradle versions Flutter no longer warns about (≥ 9.3.1 / ≥ 9.5.0), split the ADRs (§3), and keep the weekly master→refactor merge. | Both CIs green on pushed SHAs | ~1 wk |
| **M1 Providers** | Known F-Droid endpoints in the Lua host + autogen (Izzy). Live refresh on cache miss. GitHub token/mirror. GitLab and LSPosed providers. Offline `repo validate` with stub hosts. Publish the converted 204 packages as the official Lua repo. | `repo validate` passes on converted rules; Izzy app updates end to end | 2 wk |
| **M2 Download + install loop** | Resume/retry downloads. PackageInstaller session installer + result back to getter. SAF, Shizuku and root installers. Artifact cleanup. | Instrumented E2E: add → check → download → install → installed version updates | 2–3 wk |
| **M3 Background** | WorkManager periodic check, notifications, foreground download service. | Device test with a fake provider: notification appears; settings toggles are live | ~1 wk |
| **M4 Parity** | Logs page, per-package settings, Discover/official repo browser, backup/restore (WebDAV), devices (remote getter RPC per UI spec §5). On-device upgrade test 0.20.x → v1 with Room import. | §2.1/§2.2 rows ✅ or explicitly dropped | 2–3 wk |
| **M5 Super-PR** | Remove legacy Kotlin modules from the build (`app`, `core-*`, `app-backup`) or move them under `legacy/`. Same `applicationId` and signing for an in-place upgrade. fdroiddata recipe. Changelog. Open the PR `rewrite/flutter-getter-spine` → `master`. | PR green; owner review; alpha release | ~1 wk |

## 5. Owner decisions needed

- **D1 – getter dependency form.** Recommendation: keep the submodule tracking getter master.
  - It is reproducible.
  - F-Droid supports submodules.
  - A cargo git dependency would need vendoring for F-Droid.
  - Submodule bumps can be automated with Renovate.
- **D2 – decided (ADR-0015).** No source is exempt from requested permissions, including built-in GitHub and F-Droid. The exemption proposal is dropped. The user grants every permission a source requests in one confirmation (network included). Revocation stays per permission. Update all still skips packages with a pending grant. Getter (now at `61f77a2`) exposes `permissions.list`, `permissions.grant`, `permissions.revoke`, and `permissions.grantAllPending` backed by `etc/permissions`; `SourcePermissionGrantStore` routes reads and mutations through `NativeLib.jsonRpc` (`GetterRpcClient`) with no second local authority and no implicit grant for built-in modules.
- **D3 – official Lua package repository.** Recommendation: reuse `UpgradeAll-rules`, with a new `packages/` tree and the old `rules/` frozen. The alternative is a new repo.
- **D4 – alpha scope.** Ship without Google Play, CoolApk and Magisk? Migrated apps from those hubs would show as "no package script".
- **D5 – Flutter version policy.** Pin 3.50.x, or follow stable? Following stable keeps forcing AGP/KGP/material_ui bumps.
