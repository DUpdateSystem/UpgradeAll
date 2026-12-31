# Legacy Room migration mapping

This contract covers in-place Android upgrades from UpgradeAll 0.20.1
([`5589f2be`](https://github.com/DUpdateSystem/UpgradeAll/tree/5589f2be8bc4bd24910600f5fd65aa0b6e4b83a3)).
The inputs are `app_metadata_database.db` (Room `user_version = 17`) and the
legacy Android preferences. A backup ZIP is not required. Android prepares the
copy and migrates host preferences. Getter maps Room rows and owns tracking
state. Flutter displays progress, warnings and recovery actions. See
[ADR-0003](../architecture/adr/0003-legacy-room-migration.md).

## First launch and retry

1. On first launch after an upgrade, check automatically for a pending Room
   import. Continue normally if the database is absent or the import already
   completed. Do not record completion on failure.
2. `LegacyRoomImportPreparer` copies the database and any `-wal`, `-shm` and
   `-journal` files to `noBackupFilesDir/legacy-room/`. It never checkpoints
   or deletes the original. On the copy, `PRAGMA wal_checkpoint(FULL)` must
   return a zero busy flag and equal log and checkpointed frame counts.
   `journal_mode=DELETE` must return `delete` and `quick_check` must return `ok`.
3. Pass only the prepared path to getter. Remove the scratch database and
   sidecars on preparation failure and after import, whether it succeeds or
   fails. Remove stale copies before preparing a fresh copy on retry.
4. On failure, the recovery page stays open. Tap **Retry** there to prepare a
   new copy from the original. After startup, review past reports in
   **Settings → Import from UpgradeAll 0.x**. An unreadable database, a version
   other than 17 or a missing `app` table blocks import. Skip malformed or
   unsupported app identifiers with warnings if other rows can migrate.
   A nonempty `app` table with no importable rows is `migration.invalid_db`,
   not a successful empty import.

Getter writes Portage-style text state, including tracked package atoms and
annotations in `var/lib/portage/world`. It checks the resulting state and writes
a report before recording success in `var/lib/getter/migrations/legacy-room-v17`.
An older `main.db` migration record still counts as completion for compatibility.
`main.db` is not the destination for new tracking state. The repository, world
file, report and completion stamp do not share a SQL transaction. An interrupted
import can leave files behind. Retry must preserve existing definitions and
tracked state rather than duplicate entries or overwrite user edits.

## Tracking and ignored versions

Only `app` rows establish persistent tracking. Map the installed identifier in
`app.app_id` as follows:

| Legacy field | Getter state |
| --- | --- |
| `android_app_package` | `android/<packageName>` |
| `android_magisk_module` | `magisk/<moduleId>` |
| `app.star` | Favorite when true. `NULL` means not starred. |
| `app.ignore_version_number` | A valid, nonblank value becomes the `pin_version` baseline. This is not a package-wide mask. |

In `5589f2be`, `AppEntity.isInit()` means `id != 0`. `VersionEntityUtils`
reads only `app.ignore_version_number` for such an app, even when the value is
`NULL`. It uses `extra_app.mark_version_number` only for transient apps. Leave
those marks in the original database and warn about skipped marks. Never create
tracking from `extra_app`, revive a cleared ignore, or transfer a mark between
sources that share an installed identifier.

## Sources and package definitions

`AppEntity.getEnableSortHubList()` reads `app.enable_hub_list` as space-separated
Hub UUIDs. Move `app.cloud_config.base_hub_uuid` to the front when present,
without duplicating it. Only when both inputs are absent, use the order returned
by `HubDao.loadAll()` (`SELECT * FROM hub`). SQLite does not guarantee a fixed
order. Do not reorder by `sort_point` or `ignore_app_id_list`. Filter deleted
Hubs and `user_ignore_app_id_list` exclusions without falling back to all Hubs
if the selection becomes empty. Keep project coordinates with their
original provider: excluding GitHub must not turn a project into a GitLab source.

- Reuse a matching package definition in a configured repository. Keep existing
  tracking choices if the package is already tracked.
- Otherwise, generate a `local` Lua package offline from validated, compatible
  sources in priority order. Examples include F-Droid, IzzyOnDroid, Coolapk and
  GitHub projects with the required coordinates. A Hub mapping identifies a
  provider or endpoint. Neither the mapping nor a permission request in package
  metadata grants network access.
- If no compatible definition is available, retain the valid tracked ID and
  report the missing definition. The `::legacy-room-missing` qualifier (numbered
  on collision) marks an unresolved entry. Registering that repository name does
  not resolve the entry. To recover, replace the qualifier in `world` with a
  verified repository alias for that package.

Keep unsupported fields in the original database and report the gaps. These
include custom Hub behavior and credentials, `extra_hub` URL rewrites, version
filter regexes and cloud configuration that cannot be represented safely.
Reports should identify counts, row IDs and reasons, never raw records, tokens,
passwords or authentication data.

## Android preferences

Read explicit, correctly typed values from `<packageName>_preferences` before
scheduling background work. Fill only absent destination keys. Existing values,
including `false` and an explicit system locale, take precedence on every retry.
Preference migration is separate from the Room completion stamp.

| Legacy input | Upgrade rule |
| --- | --- |
| `auto_start_update` | The old `MainActivity` used this switch to check on opening Home. Do not copy it as the background enable flag. |
| `background_sync_time` | `PreferencesMap` passed hours independently to `UpdateServiceBroadcastReceiver.setAlarms`. Values ≤ 0 disable periodic checks. Values 1–168 enable them with the same interval and an initial delay of one interval. Missing or unsupported values leave the new settings unchanged. |
| `install_apk_api` | Map `System`, `Root` and `Shizuku` to `system`, `root` and `shizuku`. This selects a method, not a permission grant. |
| `auto_delete_file` | Apply only to staged files after a successful install. |
| `auto_install` | Do not migrate. Installation requires a user action. |
| `locale_custom`, `language_locale_code` | If custom language is enabled, map any supported legacy language code to its canonical code: `en`, `zh`/`zh-CN` → `zh`, `zh-TW`/`zh-HK`/`zh-MO` → `zh_Hant`, `cs`, `de`, `es`, `fr`, `in`/`id` → `id`, `it`, `pt`, `pt-BR` → `pt_BR`, `ru`, `ta`, `th`, `tr` and `uk`. Otherwise follow the system, including for unsupported languages. |
| `webdav_url`, `webdav_path`, `webdav_username` | Accept only a valid URL without user info, query or fragment, a compatible path and the matching account details. Skip the group if a new password exists or the URL or username conflicts. Never import `webdav_password`. Users must re-enter the password if none is configured. |

For example, `auto_start_update=false` with `background_sync_time=1` means no
legacy Home check and an hourly background schedule. The first periodic check
is due after one hour, not immediately. An explicit `0` disables the schedule
even if the old Home switch was on.

Leave settings without equivalent behavior in the original preferences. These
include old authentication data, Home layout and simplified buttons, automatic
app and Hub configuration refresh, cloud rules and update server overrides,
cache expiration, system-app filtering, download directories and automatic
export, task and thread limits, retries and external downloader choices.

## Host-side checks

Use a consistent, checkpointed copy for the direct CLI importer:

```text
getter --data-dir <path> legacy import-room-db <db.sqlite>
```

The CLI does not prepare Android WAL files or migrate Android preferences.
For tests, `legacy import-room-bundle <bundle.json>` accepts a separate JSON
fixture. Use a separate data directory because both commands share the same
completion stamp. A bundle supplies pre-mapped state. It cannot verify Room
source selection, checkpointing or first-launch behavior.

```json
{
  "format": "upgradeall-legacy-room-bundle",
  "version": 17,
  "apps": [
    {
      "kind": "android",
      "installed_id": "org.fdroid.fdroid",
      "official_package_available": true,
      "common_conversion_available": false,
      "pin_version": "1.20.0",
      "favorite": true
    }
  ]
}
```
