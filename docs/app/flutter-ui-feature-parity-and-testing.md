# Flutter UI Feature Parity and Testing Strategy

> Status: Draft / living design record
> Date: 2026-06-21
> Project: UpgradeAll rewrite — Flutter APP + Rust getter core + Lua package repository model

## Toolchain baseline

The rewrite's Flutter UI/test baseline is Flutter `3.50.4` (latest stable, pinned in CI) with Dart `>=3.12.2 <4.0.0`. `pubspec.yaml` still accepts Flutter `>=3.44.4`. The `app_flutter` Android build baseline is Gradle `9.5.1`, Android Gradle Plugin `9.3.3`, and AGP built-in Kotlin (`android.builtInKotlin=true`); `getter_bridge` does not apply the Kotlin Gradle plugin. Local validation should use the same Flutter version CI pins. The Flutter product APK's Android `minSdkVersion` follows the active Flutter SDK's `flutter.minSdkVersion`, rather than pinning an older product APK baseline below Flutter's supported default.

## UI feature parity

The Flutter UI should preserve these user-visible product capabilities unless explicitly deferred:

- Home module entry and update summary.
- Apps list and Magisk list.
- App detail with version/source/artifact selection.
- App settings/editing.
- Repository/source visibility.
- Installed-app autogen preview and confirmation, including the cache-backed installed F-Droid autogen path and the narrow GitHub Android APK autogen path.
- Download task view and controls.
- Settings.
- Logs.
- Migration/recovery status.
- Yellow warning tag for free-network Lua scripts.

Home, Apps, and App detail consume one getter-owned startup snapshot. Rust actively requests raw installed-app inventory from the platform adapter, initializes/migrates the getter data layout idempotently, resolves tracked packages through repository priority, and performs cache-only update evaluation. Flutter renders nullable installed/latest facts, exact update status, warnings, diagnostics, and Getter-owned package-setup readiness from that snapshot; it must not synthesize versions or update counts, select repositories, parse provider data, or trigger live refresh during startup.

A fresh installation whose inventory has actionable apps and no enabled tracked packages exposes a nonblocking Home setup action. Explicit setup preview scans inventory once, refreshes the signed official F-Droid catalog, prefers F-Droid matches, and offers remaining installed apps through the generated fallback repository. Flutter only renders the unified candidates and diagnostics, submits selected package ids with Getter's opaque preview id, and reloads startup after apply. If F-Droid refresh fails, a stale cache remains usable; without cache the fallback candidates remain available with a warning.

ADR-0014 adds only transport parity for a Getter-owned prepare-only Android APK install handoff. Getter refreshes/selects, performs Manifest-backed staging and integrity checks, validates the exact Android target and one `.apk`, and returns a versioned DTO. JNI, Kotlin, and Dart carry the typed `android_apk` handoff without reimplementing policy. This slice deliberately adds no Flutter install UI, `PackageInstaller` execution, persistence, split APK support, content URI handling, completion/results, `core-installer` reuse, or device tests.

## BDD vs TDD boundary

Use mixed BDD and TDD.

### TDD

Use TDD for function/domain behavior:

- Rust functions.
- repository resolution.
- Lua validation.
- migration mapping.
- cache invalidation.
- version comparison.
- download action generation.
- error classification.

TDD tests should be small, deterministic and focused.

### BDD

Use BDD for UI and integration behavior:

- Flutter flows.
- migration UX.
- installed autogen confirmation.
- yellow network warning tag.
- update/download task flow.

BDD scenarios act as self-explaining documentation tests. Do not over-test BDD: each scenario should document a meaningful user behavior or integration boundary.

## Suggested BDD style

```gherkin
Feature: Installed app autogen

  Scenario: Generate package scripts for installed apps
    Given the device has installed apps not covered by official repository
    When the user opens Installed Autogen
    And confirms the generated list
    Then getter writes package scripts to autogen
    And the apps appear in the app list as generated fallback packages
```

## Current Flutter shell slice

The first Flutter implementation slice is intentionally a shell, not product logic:

- Product APK entry lives under `app_flutter/`; the legacy Android `:app` UI is reference-only during migration.
- Android release identity remains `net.xzos.upgradeall` for future direct upgrade work.
- Android debug identity is `net.xzos.upgradeall.debug` so Flutter debug snapshots can install beside release builds.
- `UpgradeAllApp` exposes stable route/action/state keys such as `route.home`, `action.open_apps`, `state.apps_list`, and `state.migration_ready`.
- `FakeGetterAdapter` keeps UI routes deterministic for widget tests.
- `CliGetterAdapter` exercises a real getter data directory through the `getter-cli` JSON envelope for development/integration tests.
- ADR-0007 documents the bridge contract and explicitly treats the CLI adapter as a test/development bridge, not the final Android production path.
- Product decisions such as repository resolution, updates, migrations, storage, and downloads still belong in Rust getter.
- Installed-autogen product flows must call getter/native bridge operations that use the Rust-active Android platform adapter from ADR-0009; Flutter should not lead PackageManager inventory scanning through a Dart MethodChannel API. The installed F-Droid autogen product flow forwards only scan options and accepted package ids; F-Droid catalog cache refresh/bootstrap, cache lookup, package-path derivation, repository coverage, generated content, and cache-miss diagnostics stay in getter/native bridge code. The GitHub Android APK autogen product flow forwards only owner, repository, Android package name, optional display name, preview JSON, and accepted package ids; GitHub release refresh/cache/provenance, asset matching defaults, package-path derivation, repository coverage, generated content, and diagnostics stay in getter/native bridge code. The UI may trigger the narrow default F-Droid catalog cache refresh and render getter-owned refresh status/diagnostics, but it must not expose provider fixture XML/JSON, endpoint/API-base URLs, cache-mode controls, raw provider payloads, asset filters, prerelease toggles, or live transport settings. GitHub release refresh for package update checks is likewise a getter-owned provider/runtime concern; Flutter still submits only package/update fields and renders returned diagnostics/actions.
- CI/release APK artifacts must be built from `app_flutter`, not from the legacy `:app` module.
- The app detail update button may call getter's typed update-check operation, receive a getter-issued opaque `action_id`, submit that `action_id`, and open Downloads. Flutter must not assemble or echo action payloads.
- The downloads route may render getter task/event DTOs read-only, including getter-owned downloaded-file metadata when present, and refresh after `RuntimeNotification.task_changed`, but it must not implement a Dart download task state machine, retry policy, file writing, transport/cache controls, or installer semantics. Current-state runtime queries remain authoritative.

## Adaptive window behavior

`AdaptiveWindow` wraps the navigator in `MaterialApp.builder` so routes, dialogs and the shell share one usable rectangle. It intersects safe insets with the inscribed square on round displays, then selects the largest pane separated by an obstructing hinge or half-open fold. It does not scale the page or span a hinge. Flat, unobstructed windows use the full safe area.

On Android the widget requests `isScreenRound` from `net.xzos.upgradeall/window` on initial layout and size changes. The host returns a boolean. Missing plugins and platform errors fall back to rectangular layout. Web and non-Android platforms skip the request. Square dimensions alone never imply a round screen.

Widths are in logical pixels after insets:

- Below 600: bottom navigation. Below 320 wide or 360 high in this range, a scrollable menu includes the four destinations, Add app and Settings.
- From 600: a scrollable navigation rail hosts Add app and Settings. From 1200 a labelled sidebar replaces the rail, with Add app, the destinations, Settings and Sign out (web) as aligned rows.
- Page content sits in a centered column with a maximum width, and the page title starts on the same edge as that column.
- From 840: Library shows the list and selected detail together. Folding or rotating to a narrower viewport keeps the detail open. Back returns to the filtered list. Resizing also preserves manual update selection.

`app_flutter/test/adaptive_window_test.dart` exercises live resize, hinge and inset changes, Android shape responses, and scrolling and tapping with Chinese labels. It uses simulated window metrics and host responses, not a physical watch or foldable. Run `flutter test --no-pub -j 2 test/adaptive_window_test.dart` from `app_flutter`. `test/ui_layout_test.dart` covers sidebar alignment, the single app name and single permission prompt on package detail, and the request timeout control.

## Linux desktop behavior and regression commands

On Linux desktop (`app_flutter/lib/linux/`), `linuxApp()` wires `LinuxGetterAdapter` (FFI to `lib/libapi_proxy.so`, running blocking getter calls in `Isolate.run` and draining runtime notifications after synchronous mutations) and `LinuxAppSettings` (`$XDG_CONFIG_HOME/net.xzos.upgradeall/appearance.json`, tolerating corrupted JSON and read-only directories) with `hostBridge: null`.

- **Platform detection & support boundaries:** `LinuxGetterAdapter` reports `supportsLegacyRoomImport = false`, `supportsInstalledAutogen = false`, and `supportsPlatformInstallPreparation = false`. Android-only host-bridge calls return structured `unavailable` responses rather than throwing.
- **Build & packaging (Debian 12 / Bookworm glibc 2.36 baseline):**
  - `CARGO_BUILD_JOBS=1 flutter build linux --release --no-pub` (from `app_flutter`)
  - `./tools/package-appimage.sh` (from repo root)
- **Automated regression commands:**
  - Getter workspace & BDD: `cargo test --workspace` (plus `--no-default-features` and `--features google_play`)
  - Rust desktop/JNI bridge: `cargo test` in `core-getter/src/main/rust/api_proxy`
  - Flutter static & widget/unit suite: `flutter analyze` and `flutter test --no-pub` in `app_flutter`
  - Packaged FFI adapter test: `UPA_BRIDGE=<extracted>/lib/libapi_proxy.so flutter test --no-pub dev_test/linux_getter_adapter_test.dart`

## Test pyramid

- Many Rust unit tests.
- Moderate Rust integration tests for Lua/package/repository behavior.
- Focused Flutter widget tests for component states.
- Few BDD end-to-end scenarios for critical user flows.

## Anti-goals

- Do not use BDD for every function branch.
- Do not test Flutter UI by asserting brittle localized visible strings only.
- Do not duplicate Rust unit coverage in UI tests.
- Do not make migration tests depend on network.
