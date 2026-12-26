# Architecture Documentation

This directory records the architecture decisions and design notes for the UpgradeAll rewrite.

Start here:

- `upgradeall-getter-rewrite-wiki.md` — main living wiki for the Flutter + Rust getter + Lua package repository redesign.

Canonical ADRs:

- `adr/0001-app-centric-lua-package-repository-model.md` — stub; moved to [`DUpdateSystem/getter`](https://github.com/DUpdateSystem/getter/blob/master/docs/adr/0001-app-centric-lua-package-repository-model.md)
- `adr/0002-getter-flutter-platform-boundary.md`
- `adr/0003-legacy-room-migration.md` — UpgradeAll/Android device-flow half; getter-owned mapping half in [`DUpdateSystem/getter`](https://github.com/DUpdateSystem/getter/blob/master/docs/adr/0003-legacy-room-migration.md)
- `adr/0004-sqlite-main-db-and-cache-db.md` — stub; moved to [`DUpdateSystem/getter`](https://github.com/DUpdateSystem/getter/blob/master/docs/adr/0004-sqlite-main-db-and-cache-db.md)
- `adr/0005-lua-package-api.md` — stub; moved to [`DUpdateSystem/getter`](https://github.com/DUpdateSystem/getter/blob/master/docs/adr/0005-lua-package-api.md)
- `adr/0006-package-centric-cli-command-contract.md` — stub; moved to [`DUpdateSystem/getter`](https://github.com/DUpdateSystem/getter/blob/master/docs/adr/0006-package-centric-cli-command-contract.md)
- `adr/0007-flutter-getter-bridge-contract.md`
- `adr/0008-flutter-product-apk-entry.md`
- `adr/0009-android-platform-adapter-and-package-visibility.md`
- `adr/0010-package-metadata-cache-and-version-baseline.md` — stub; moved to [`DUpdateSystem/getter`](https://github.com/DUpdateSystem/getter/blob/master/docs/adr/0010-package-metadata-cache-and-version-baseline.md)
- `adr/0011-lua-update-runtime-side-effects-and-events.md` — stub; moved to [`DUpdateSystem/getter`](https://github.com/DUpdateSystem/getter/blob/master/docs/adr/0011-lua-update-runtime-side-effects-and-events.md)
- `adr/0012-getter-owned-provider-modules-and-autogen-refresh.md` — stub; moved to [`DUpdateSystem/getter`](https://github.com/DUpdateSystem/getter/blob/master/docs/adr/0012-getter-owned-provider-modules-and-autogen-refresh.md)
- `adr/0013-artifact-staging-and-package-declared-installers.md` — stub; moved to [`DUpdateSystem/getter`](https://github.com/DUpdateSystem/getter/blob/master/docs/adr/0013-artifact-staging-and-package-declared-installers.md)
- `adr/0014-prepare-only-android-apk-install-handoff.md`
- `adr/0015-no-source-permission-exemption.md`

Documentation policy:

- Every important architecture decision should be recorded in this wiki or an ADR.
- Every new module should have a documented responsibility boundary.
- Every cross-boundary API should have a schema document.
- Every migration step should have source/target mapping documentation.
- `docs/architecture/adr/*` is the canonical architecture ADR set.
- `docs/adr/archive/*` holds the superseded historical/refactor-phase ADRs; `docs/adr/README.md` explains the archive. Getter-owned ADRs (0001, 0004, 0005, 0006, 0010–0013, and the mapping half of 0003) live in [`DUpdateSystem/getter` `docs/adr/`](https://github.com/DUpdateSystem/getter/blob/master/docs/adr/README.md).
