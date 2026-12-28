# ADR-0003: Legacy Room migration (UpgradeAll / Android device-flow half)

> Split: ADR-0003 is split between two repositories per [`docs/V1_PLAN.md` §3](../../V1_PLAN.md#3-documentation-ownership). The getter-owned half (legacy Room → getter mapping, package ID mapping, import semantics, migration records and importer failure behavior) lives in `DUpdateSystem/getter`: [`docs/adr/0003-legacy-room-migration.md`](https://github.com/DUpdateSystem/getter/blob/master/docs/adr/0003-legacy-room-migration.md). This file keeps the UpgradeAll/Android host-side half: the device flow that locates, copies and checkpoints the on-device Room database, and the Flutter migration/recovery UX.

> Status: Draft / living design record
> Date: 2026-06-21
> Project: UpgradeAll rewrite — Flutter APP + Rust getter core + Lua package repository model

## Decision

On first launch after an upgrade, import tracked apps and supported settings automatically. No backup export is required.

Keep the original database and preferences intact. Leave API keys, authentication tokens and unsupported Hub settings in the originals. Never include credentials in migration reports.

## Source data

Legacy Room database:

```text
app_metadata_database.db
version = 17
entities = app, hub, extra_app, extra_hub
```

## Mapping (getter-owned)

[Getter ADR-0003](https://github.com/DUpdateSystem/getter/blob/master/docs/adr/0003-legacy-room-migration.md) defines how Room rows map to package IDs (`android/<packageName>`, `magisk/<moduleId>`) and tracked state. The [mapping guide](../../migration/legacy-room-mapping.md) lists supported fields and data left in the originals.

## Device flow (UpgradeAll / Android host)

On Android, the production Flutter app runs `prepareLegacyRoomImport` before it builds the shell or requests the first getter snapshot. Tests and demos with a no-op adapter or external settings, and non-Android hosts, bypass this step. Android handles legacy preferences during preparation. Flutter does not inspect Room rows or store a migration flag.

- If Android reports no pending database (`found: false`), Flutter opens the shell without an import prompt. This includes fresh installs and imports with a getter completion stamp.
- Otherwise, `LegacyRoomImportPreparer` copies `app_metadata_database.db` and its SQLite sidecars into private storage and checkpoints the copy. Flutter passes the returned path to `importLegacyRoomDatabase` even if the initiating page closes. Android removes the copy in `consume`'s `finally` block and leaves the original database intact.
- After import, Flutter invalidates the shell snapshot. A new import shows a dismissible, scrollable summary with the imported count, getter warnings and packages marked `missing_package_definition`. An `already_imported` result does not repeat the notice. Use **Settings → Import from UpgradeAll 0.x** to review past reports (`legacyReportList`).

Rust getter owns the import and Room-row mapping. See the [getter-owned half](https://github.com/DUpdateSystem/getter/blob/master/docs/adr/0003-legacy-room-migration.md) for importer and report semantics.

## Failure behavior

Preparation errors, malformed responses and import failures keep the shell closed. The recovery page shows the error and offers Retry, which starts preparation again instead of reusing a consumed copy.

A single unmapped app must not block the whole app. A per-app mapping failure should be visible on that app or diagnostics page. The direct DB importer treats malformed optional rows and mixed valid/invalid app rows as warnings, but unreadable DBs, unsupported `user_version`, missing required `app` table, and databases with app rows but zero importable app rows are global failures.
