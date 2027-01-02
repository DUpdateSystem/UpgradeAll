# UpgradeAll Rewrite Documentation

> Status: Draft / living design record
> Date: 2026-06-21
> Project: UpgradeAll rewrite — Flutter APP + Rust getter core + Lua package repository model

This documentation set records the design decisions for the UpgradeAll rewrite. It exists so coding agents and human maintainers can trace every major implementation choice back to a written decision.

## Toolchain baseline

The rewrite should be validated on current stable toolchains, not old local SDKs:

- Flutter `3.50.4` (latest stable; D5 follows stable) is pinned in CI (`.github/workflows/release.yml` and `upgradeall-rewrite-validation.yml`). `app_flutter/pubspec.yaml` still allows Flutter `>=3.44.4` and Dart `>=3.12.2 <4.0.0`.
- Rust stable. The getter submodule tracks getter `master`.
- `app_flutter` Android: Gradle `9.9.4`, Android Gradle Plugin `9.5.3`, AGP built-in Kotlin (`android.builtInKotlin=true`). `getter_bridge` does not apply the Kotlin Gradle plugin.
- The legacy root Gradle catalog (still used by `:core-getter`) follows `master`: AGP `9.5.3`, Kotlin `2.5.0`.
- Android product APK `minSdkVersion` follows the active stable Flutter SDK's `flutter.minSdkVersion`.
- Linux x86_64 desktop AppImage (`.github/workflows/release.yml`, `tools/package-appimage.sh`): built on Debian 12 (Bookworm, glibc 2.36 / GLib 2.74) with `libgcc_s.so.1` linked first in `app_flutter/linux/CMakeLists.txt` to prevent GTK + LuaJIT exception-unwinding crashes. Runtime data lives under `$XDG_DATA_HOME/net.xzos.upgradeall/getter` and appearance preferences under `$XDG_CONFIG_HOME/net.xzos.upgradeall/appearance.json`.
- macOS arm64 and x86_64 disk images (`.github/workflows/release.yml`, `tools/package-macos.sh`): cross-built entirely on Linux as LZMA-compressed UDIF `ULMO` images (`UpgradeAll-macos-<arch>.dmg`). The HFS+ volume contains `UpgradeAll.app` and an `Applications` symlink to `/Applications`. `UpgradeAll.app` has no window of its own: it runs `getter-cli serve` on `127.0.0.1` and opens the Web UI in the default browser. Its main process (`Resources/launcher.js`, run by `osascript`) must live as long as the server, because launchd ends all of an app's processes when the main process exits. Opening the app again reopens the Web UI, and quitting it stops the server. Install the pinned image builder with `tools/install-macos-dmg-tools.sh`; `tools/verify_macos_dmg.py` checks and extracts the resulting image on Linux using libfshfs 20240501 or newer (CI installs the pinned `libfshfs-python` wheel).

Start here:

1. `architecture/upgradeall-getter-rewrite-wiki.md` — main living architecture wiki.
2. `architecture/adr/0001-app-centric-lua-package-repository-model.md` — package/repository/Lua model.
3. `architecture/adr/0002-getter-flutter-platform-boundary.md` — getter vs Flutter/platform adapter boundary.
4. `architecture/adr/0003-legacy-room-migration.md` — old Room DB migration strategy.
5. `architecture/adr/0004-sqlite-main-db-and-cache-db.md` — storage and cache split.
6. `architecture/adr/0005-lua-package-api.md` — Lua package API and Rust validation boundary.
7. `architecture/adr/0006-package-centric-cli-command-contract.md` — getter CLI automation contract.
8. `architecture/adr/0007-flutter-getter-bridge-contract.md` — Flutter/getter DTO and bridge contract.
9. `architecture/adr/0008-flutter-product-apk-entry.md` — Flutter app as the sole product APK entry.
10. `architecture/adr/0009-android-platform-adapter-and-package-visibility.md` — Rust-active Android platform adapter and package visibility policy.
11. `architecture/adr/0010-package-metadata-cache-and-version-baseline.md` — accepted package metadata cache, live-version, installed-version, and `pin_version` rules.
12. `architecture/adr/0011-lua-update-runtime-side-effects-and-events.md` — accepted Phase D Lua runtime, task/action lifecycle, mock side-effect executor, and RuntimeNotification bridge rules.
13. `architecture/adr/0012-getter-owned-provider-modules-and-autogen-refresh.md` — draft live provider design for getter-owned F-Droid autogen, standard GitHub/F-Droid Lua modules, provider cache refresh, and stale-cache semantics.
14. `architecture/adr/0013-artifact-staging-and-package-declared-installers.md` — accepted content-verified multi-artifact staging and structured package-version installer commands.
15. `architecture/adr/0014-prepare-only-android-apk-install-handoff.md` — accepted Getter-owned, prepare-only Android APK handoff transported through JNI/Kotlin/Dart.
16. `architecture/adr/0015-no-source-permission-exemption.md` — no source, including built-in GitHub and F-Droid, is exempt from requested permissions.
17. `lua-api/` — practical Lua package authoring docs, including offline `repo validate` diagnostics.
18. `migration/legacy-room-mapping.md` — old data mapping rules.
19. `app/flutter-ui-feature-parity-and-testing.md` — Flutter feature parity and BDD/TDD test boundary.
20. `app/translations.md` — Weblate setup for the Flutter UI translations and the supported languages.
21. `implementation/coding-agent-handoff.md` — coding-agent / pi-agent handoff instructions.

Canonical architecture ADRs live in `docs/architecture/adr/*`. Getter-owned ADRs (0001, 0004, 0005, 0006, 0010–0013, and the mapping half of 0003) moved to [`DUpdateSystem/getter` `docs/adr/`](https://github.com/DUpdateSystem/getter/blob/master/docs/adr/README.md); `docs/architecture/adr/` keeps stubs that link there. The older refactor-phase ADRs are archived under `docs/adr/archive/*` (see `docs/adr/README.md`).

Documentation policy:

- Every major decision must be captured in the wiki or an ADR.
- Every cross-boundary API must have schema documentation before implementation stabilizes.
- Every migration must have source/target mapping and failure behavior documented.
- Every coding agent must read `../AGENTS.md` and this docs index before implementation.
