# ADR-0003: Legacy Room migration (UpgradeAll / Android device-flow half)

> Split: ADR-0003 is split between two repositories per [`docs/V1_PLAN.md` §3](../../V1_PLAN.md#3-documentation-ownership). The getter-owned half (legacy Room → getter mapping, package ID mapping, import semantics, migration records and importer failure behavior) lives in `DUpdateSystem/getter`: [`docs/adr/0003-legacy-room-migration.md`](https://github.com/DUpdateSystem/getter/blob/master/docs/adr/0003-legacy-room-migration.md). This file keeps the UpgradeAll/Android host-side half: the device flow that locates, copies and checkpoints the on-device Room database, and the Flutter migration/recovery UX.

> Status: Draft / living design record
> Date: 2026-06-21
> Project: UpgradeAll rewrite — Flutter APP + Rust getter core + Lua package repository model

## Decision

Old UpgradeAll user data must migrate automatically and without normal-user manual export/import.

Migration is intentionally limited and simple. It preserves core user-visible app tracking state, but does not attempt to migrate every complex legacy behavior.

Complex legacy data such as API keys, auth tokens and unusual Hub configuration may be dropped.

## Source data

Legacy Room database:

```text
app_metadata_database.db
version = 17
entities = app, hub, extra_app, extra_hub
```

## Mapping (getter-owned)

The target data model, package ID mapping (`android/<packageName>`, `magisk/<moduleId>`), the mapping strategy and the list of legacy data that may be dropped are defined by the getter-owned half: [`DUpdateSystem/getter` ADR-0003](https://github.com/DUpdateSystem/getter/blob/master/docs/adr/0003-legacy-room-migration.md). See also `docs/migration/legacy-room-mapping.md`.

## Device flow (UpgradeAll / Android host)

The Android platform adapter (`LegacyRoomImportPreparer`) locates the on-device `app_metadata_database.db`, copies the SQLite triplet (`.db`, `-wal`, `-shm`) into an app-private getter-import path, checkpoints/canonicalizes the copy, and returns that copied DB path to Flutter. Flutter starts the flow from the migration page and calls the native getter bridge (`importLegacyRoomDatabase`, `legacyReportList`), then renders the getter-owned migration reports and the migration/recovery page. Rust getter owns the actual import operation and Room-row mapping once it receives the copied/checkpointed database; see the [getter-owned half](https://github.com/DUpdateSystem/getter/blob/master/docs/adr/0003-legacy-room-migration.md) for the direct DB importer, the JSON bridge bundle used by tests and non-Android fixtures, and report semantics.

## Failure behavior

A single unmapped app must not block the whole app. Global migration failure should lead to a migration/recovery page (rendered by the UpgradeAll host). A per-app mapping failure should be visible on that app or diagnostics page. The direct DB importer treats malformed optional rows and mixed valid/invalid app rows as warnings, but unreadable DBs, unsupported `user_version`, missing required `app` table, and databases with app rows but zero importable app rows are global failures.
