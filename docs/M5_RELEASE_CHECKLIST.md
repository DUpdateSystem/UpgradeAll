# M5 release checklist

Status on `master` (after Super PR #514 merged) plus the Linux x86_64 AppImage track. See
`docs/V1_PLAN.md` §4.

## Deliverables

| Item | Status | Where |
| --- | --- | --- |
| Legacy Kotlin module audit | Done; modules retained until post-v1 cutover (below) | this file |
| fdroiddata recipe draft | Draft written, not yet built on an F-Droid buildserver | `docs/release/fdroiddata-net.xzos.upgradeall.yml` |
| v1 changelog | Done | `docs/release/CHANGELOG_V1.md` |
| In-place upgrade and device verification checklist | Done; execution is owner work | `docs/release/V1_VERIFICATION_CHECKLIST.md` |
| Same `applicationId` for in-place upgrade | `net.xzos.upgradeall` (debug adds `.debug`), same as legacy | `app_flutter/android/app/build.gradle` |
| `versionCode` above legacy 0.20.1 (107) | Fixed: 105 → **108** (`0.20.0-alpha.4+108`) | `app_flutter/pubspec.yaml` |
| Release signing | CI signs non-PR builds from `SIGNING_KEY` secrets and checks the signer; F-Droid re-signs with its own key | `.github/workflows/release.yml` |
| Linux x86_64 AppImage packaging | Implemented (Bookworm glibc 2.36 baseline, bundled git, `libgcc_s.so.1` first-NEEDED unwind link order); runtime GUI E2E tracked in §8 of verification checklist | `tools/package-appimage.sh`, `.github/workflows/release.yml`, `app_flutter/linux/CMakeLists.txt` |

## Legacy Kotlin module audit

The Flutter product APK is built only from `app_flutter/android` (modules `:app` and
`:getter_bridge`). `:getter_bridge` reuses files from the root tree by path, not as Gradle
projects: `core-getter/src/main/java/net/xzos/upgradeall/getter/platform`,
`core-getter/consumer-rules.pro` and the Rust crate `core-getter/src/main/rust/api_proxy`.

The root Gradle build (`settings.gradle`) is still exercised by both CI workflows through
`just verify`:

- `verify-workspace-skeleton` runs `./gradlew --no-daemon projects`, which configures every
  included project.
- `test-android-platform-adapter` and the Android CI "Build Android Rust bridge libraries" step
  run `:core-getter:buildDebugApi_proxyRust[...]`, `:core-getter:testDebugUnitTest` and
  `:core-getter:assembleDebug`.

| Root module | Used by the Flutter APK / CI | Decision |
| --- | --- | --- |
| `:core-getter` | CI builds its Rust bridge, unit test and `assembleDebug`; sources reused by `:getter_bridge` | **Keep** |
| `:core-getter:rpc` | `api` dependency of `:core-getter` | **Keep** |
| `:core-utils` | `implementation` dependency of `:core-getter` (logging) | **Keep** |
| `:core-websdk:data` | `api` dependency of `:core-getter:rpc` | **Keep** |
| `:core-websdk` | Parent project of `:core-websdk:data`; Gradle configures it and it depends on `:core-getter` | **Keep** (cannot drop while `:core-websdk:data` exists) |
| `:core-getter:provider` | Nothing depends on it; only example tests | Cutover candidate |
| `:app` (legacy Kotlin app) | Not built by CI tasks, but reference for legacy behaviour and Room migration | Cutover candidate |
| `:core` | Legacy app only (Room) | Cutover candidate |
| `:core-shell` | Legacy app only | Cutover candidate |
| `:core-downloader` | Legacy app only | Cutover candidate |
| `:core-installer` | Legacy app only | Cutover candidate |
| `:core-android-utils` | Legacy app only | Cutover candidate |
| `:app-backup` | Legacy app only (legacy WebDAV backup) | Cutover candidate |

**Decision:** no module is removed in M5. The cutover candidates are not needed by the Flutter
APK, but they are still configured by `./gradlew projects` in CI, the box has no JDK/Android SDK
to prove a `settings.gradle` change locally, and the legacy app remains the reference until the
owner finishes device verification of the in-place upgrade and Room import. Removing them now
would only risk CI for no product benefit.

**Post-v1 cutover list** (after #514 lands and device verification passes):

1. Remove `include ':app'`, `':core'`, `':core-shell'`, `':core-downloader'`, `':core-installer'`,
   `':core-android-utils'`, `':app-backup'` and `':core-getter:provider'` from `settings.gradle`,
   or move those directories under `legacy/`.
2. Keep `:core-getter`, `:core-getter:rpc`, `:core-utils`, `:core-websdk` and `:core-websdk:data`
   while CI builds `:core-getter` from the root, unless those CI tasks move to
   `app_flutter/android` `:getter_bridge`.
3. Keep the `core-getter` source/Rust paths used by `:getter_bridge` unchanged, or update
   `app_flutter/android/getter_bridge/build.gradle` in the same change.
4. Run both CI workflows on the cutover PR before merging.

## Remaining pre-merge gate for Super PR #514

1. Owner device testing per `docs/release/V1_VERIFICATION_CHECKLIST.md`.
2. Final owner review and merge of Super PR #514 (`rewrite/flutter-getter-spine` → `master`).

Closed: getter `packages-subdir` (getter #110, `b4b77df9`) is wired into the official preset
(`packages-subdir = packages`), so `repo.packages` lists the official `packages/<kind>/…` layout
on every platform.
