# ADR-0007: Flutter / getter bridge contract

> Status: Draft / first implementation slice accepted
> Date: 2026-06-22
> Project: UpgradeAll rewrite — Flutter APP + Rust getter core + Lua package repository model

## Decision

Flutter talks to getter through getter-owned DTOs and JSON envelopes. The initial bridge contract is read-only and snapshot-oriented so Flutter can display real getter state without copying product/domain logic into Dart.

The CLI JSON envelope from ADR-0006 is the first executable bridge oracle. It is used for development, integration/dev tests, and contract validation. Android production embedding still follows ADR-0002: the app embeds getter as a Rust library / native bridge rather than depending on a standalone long-lived getter daemon as the primary mobile path.

The first bridge implementation in Flutter therefore has two adapters:

- `FakeGetterAdapter` for deterministic widget tests and UI shell work.
- `CliGetterAdapter` for development/integration tests against a real getter data directory and the built `getter-cli` binary.

The CLI adapter is not the final Android production bridge. It exists to make the contract executable before the FFI/native bridge is stabilized.

## First bridge API surface

The first accepted API surface is intentionally read-only:

```text
initialize()
listRepositories()
listTrackedPackages()
evaluatePackage(packageId, repositoryId?)
readMigrationReports()
loadSnapshot()
```

The second accepted API surface adds the first legacy migration action boundary:

```text
importLegacyRoomDatabase(databasePath)
```

The Android platform adapter may prepare a copied/checkpointed legacy Room SQLite file and return its path to Flutter, but getter still owns the actual `legacy import-room-db` import semantics. The production Android bridge exposes `importLegacyRoomDatabase` and `legacyReportList` through JNI/MethodChannel by delegating to getter-owned `getter-operations` legacy Room code. Flutter starts the flow and renders getter reports; it must not inspect or map Room tables directly.

The third accepted API surface adds the production installed-autogen bridge boundary and must follow ADR-0009's Rust-active platform adapter direction rather than a Flutter-led inventory scan:

```text
previewInstalledAutogen(scanOptions)
applyInstalledAutogen(preview, acceptedPackages)
```

The fourth accepted API surface exposes the first F-Droid autogen native bridge slice, reusing getter-owned autogen preview/apply DTOs while keeping F-Droid catalog parsing, package-path mapping, repository coverage, and file generation in Rust getter:

```text
previewFdroidAutogen(payload)
applyFdroidAutogen(preview, acceptedPackages)
```

The initial `previewFdroidAutogen` payload is the fixture-backed/offline ADR-0006 F-Droid autogen request shape (`index_xml`, `package_names`, optional `installed_inventory`, endpoint fields, and cache mode) so bridge/widget tests can exercise the cross-boundary contract without live HTTP. Flutter may forward user/test input and render getter-owned candidate/skip/diagnostic DTOs, but it must not parse F-Droid indexes, derive UpgradeAll package paths from F-Droid package names, decide shadowing, or generate Lua.

The fifth accepted API surface adds the product installed-app F-Droid autogen bridge shape. It follows ADR-0009's Rust-active platform adapter direction and deliberately does not expose the fixture/offline F-Droid request payload to product Flutter UI:

```text
previewInstalledFdroidAutogen(scanOptions)
applyInstalledFdroidAutogen(preview, acceptedPackages)
```

`previewInstalledFdroidAutogen` scans Android installed inventory in the native/getter bridge, converts the platform inventory into getter's installed-inventory DTO, and asks getter-owned F-Droid autogen operations to build a preview from the cached default F-Droid catalog. Until a F-Droid live catalog transport slice is accepted, a missing provider cache is reported as a getter-owned autogen error/diagnostic; Flutter must not provide `index_xml`, endpoint URL, cache mode, or raw provider payload fields to this product method.

The sixth accepted API surface adds a narrow product cache bootstrap operation for that installed F-Droid flow:

```text
refreshDefaultFdroidCatalogCache()
```

`refreshDefaultFdroidCatalogCache` derives the app-private getter data directory in Android glue, asks Rust/native bridge code to refresh the default official F-Droid catalog cache from the live, signature-verified index of the built-in official endpoint through getter's shared F-Droid catalog transport (after checking the usual `source:fdroid` / `network:host:f-droid.org` grants), and returns getter-owned provider/cache DTO fields such as endpoint id/url, cache key, source, app/release counts, source response digest provenance, and diagnostics. The bridge stays narrow: Flutter/Kotlin must not pass `index_xml`, endpoint URL, cache mode, raw provider payloads, or live transport controls to it. A failed live refresh keeps the previously cached catalog and is returned as an error (`getter.permission_required` when grants are missing, otherwise `provider.fdroid_catalog.error`), not as a successful `stale` result.

The seventh accepted API surface adds the narrow product GitHub Android APK autogen bridge shape:

```text
previewGithubAutogen(owner, repo, androidPackage, displayName?)
applyGithubAutogen(preview, acceptedPackages)
```

`previewGithubAutogen` derives the app-private getter data directory in Android glue and passes only user-facing generation fields to Rust getter. Getter owns GitHub release transport/cache refresh, response parsing, provider provenance, asset matching defaults, package-directory path derivation, repository coverage, generated files, diagnostics, and apply semantics. Flutter/Kotlin must not pass `releases_json`, API-base/endpoint URLs, cache mode, raw provider payloads, asset filter controls, prerelease toggles, or live transport controls to this product method.

The Android product APK packages a slim `:getter_bridge` library under `app_flutter/android/getter_bridge`. It builds the Rust `api_proxy` cdylib and includes only the no-UI native bridge / installed-inventory provider classes needed by the Flutter product path, avoiding the legacy native `:app` UI and old `GetterPort` hub/RPC wrapper surface. `MainActivity` exposes a no-UI `net.xzos.upgradeall/getter_bridge` MethodChannel that derives the app-private getter data directory and forwards migration, installed-autogen, installed F-Droid autogen, default F-Droid catalog cache refresh, GitHub Android APK autogen, F-Droid autogen, read-model, and runtime requests to JNI entrypoints returning getter-style JSON envelopes.

Internally, Rust/native bridge code scans Android inventory through the platform adapter for installed-autogen, then asks getter-owned shared autogen operations to plan/apply output in the configured generated repository target (`generated_repository`, default `autogen`). The installed F-Droid autogen product bridge uses the same Rust-active inventory scan but routes matching package names through getter-owned F-Droid catalog/autogen operations backed by `cache.db`; it does not accept provider fixture bodies, endpoint URLs, or cache-mode controls from Flutter. The default F-Droid catalog cache refresh bridge writes the official endpoint cache before preview without moving provider parsing or cache policy into Dart/Kotlin. The GitHub Android APK autogen product bridge routes owner/repo/Android-package/display-name input through getter-owned GitHub autogen operations backed by GitHub release provider cache/live transport; it does not accept fixture bodies, endpoint/API-base URLs, cache-mode controls, asset filters, prerelease toggles, raw provider payloads, or transport controls from Flutter. F-Droid autogen bridge calls the same getter-owned F-Droid catalog/autogen operations used by the CLI for development/test payloads. `MethodChannelGetterAdapter` consumes the returned getter-style JSON envelopes. Flutter renders getter-owned preview/apply/refresh DTOs and scan/provider diagnostics, then passes the package ids from displayed accepted preview candidates back to getter on apply; it must not expose a product Dart `InstalledInventoryPlatform` scanner, convert Android/F-Droid/GitHub upstream ids into package ids, parse provider data, or generate package content.

`loadSnapshot()` composes smaller getter-owned read-model operations into the UI shell's first snapshot DTO. In the Android/native product path, `MethodChannelGetterAdapter` calls `readOperation` for `repository_list`, `tracked_package_list`, and `package_eval`; Rust getter reads SQLite repository/tracked-package state and evaluates registered Lua packages. Flutter may parse and combine those returned DTOs for rendering, but must not perform repository resolution, Lua validation/evaluation, version comparison, migration mapping, or update selection in Dart. `readMigrationReports()` must go through a getter operation such as `legacy report-list`; Flutter must not inspect getter's data-directory layout directly. Runtime task rendering must use ADR-0011 runtime task snapshot APIs and opaque action/task controls; Flutter must not synthesize task states, retry policy, installer behavior, or update decisions.

The first product click-through update flow is: App detail calls a typed getter update-check operation, receives a getter-issued `action_id`, submits only that `action_id` to the process-lifetime runtime, and opens Downloads to query authoritative task snapshots. The update-check operation may evaluate package Lua through the stable provider host for provider-backed packages, but provider/cache/Manifest logic stays in getter and the Flutter/native request remains package/update oriented: `package_id`, optional `repository_id`, `installed_version`, and `pin_version`. Flutter must not pass provider fixture bodies, cache-mode controls, endpoint URLs, raw provider payloads, or action/download details as product update-check input. GitHub releases may refresh through getter-owned Rust transport on provider-cache miss while preserving Manifest/free-network policy; other provider-backed runtime checks remain cache/bootstrap-backed until their live transport slices are accepted. Flutter may refresh the Downloads page after `RuntimeNotification.task_changed`, but the notification is only a trigger; `task_list`/equivalent runtime queries remain the source of truth.

## Local settings and backups

The CLI, embedded Android bridge and native desktop bridge share `getter_operations::local_settings`. On desktop, `api_proxy` sends `core.bridge` over the same per-profile IPC endpoint that serves the CLI. Android dispatches in process. Only these native adapters implement `LocalGetterRpcClient`. The `local.settings` request requires an ID. Generic RPC, Web forwarding and remote adapters cannot invoke it.

| `params.action` | Other fields | `result` |
| --- | --- | --- |
| `node_id` | none | `node_id` (UUIDv4 string), `preview: false` |
| `random_node_id` | none | `node_id`, `preview: true`, no write |
| `set_node_id` | `node_id`, `confirm: true` | Saved `node_id`, `preview: false` |
| `backup` | none | V2 bundle with a separate `node_id_file` and export warnings |
| `restore_backup` | Original `content` string, `confirm: false`, `restore_id: false` | `file_count`, nullable `created_at` and `node_id`, `preview: true`, optional `notice` |
| `restore_backup` | Same `content`, `confirm: true`, independent `restore_id`, `restore_permissions` and `replace` booleans | `restored`, `failed`, `skipped`, `removed`, `warnings` and `permissions_restored` |

The local adapter previews and submits the same input, including a CLI envelope if present. It never falls back to generic RPC. Getter accepts v1 and v2, migrates old repository locations and restores configuration atomically. An ID-only backup never replaces configuration. ID restoration follows configuration and reports its own failure. Script permissions and replacing existing configuration each require a separate decision. The older `restore` action retains per-file v1 behavior. A generic remote backup never carries the local node ID.

UPA shows one editor in Settings. Random generation only fills the field. Confirm submits the field to Getter. Both document and WebDAV restore display the Getter preview. The ID checkbox starts unchecked and appears only when the preview includes an ID. The help button explains replacement and warns against sharing one ID on two devices. Cancel sends no write. Android system backup and automatic device transfer exclude the raw peer directory and cache database because neither can present that choice. See [Getter ADR-0006](../../../core-getter/src/main/rust/getter/docs/adr/0006-package-centric-cli-command-contract.md#local-node-id-and-portable-backups).

### Pending device addresses

Only `LocalGetterRpcClient` can request these additional `local.settings` actions. The generic TCP dispatcher cannot manage seeds.

| `params.action` | Other fields | Behavior |
| --- | --- | --- |
| `peer_reconcile` | none | Read the [local peer inventory interval](../../../core-getter/src/main/rust/getter/docs/adr/0006-package-centric-cli-command-contract.md#peer-inventory-interval) as `{seconds}`. Zero is the default |
| `set_peer_reconcile` | `seconds` (unsigned 32-bit integer) | Save and return `{seconds}`. Zero disables the timer, not hint handling. Never start a session |
| `pairing_permissions` | Optional `permissions` array for one preview | Return `available` and preselected `permissions` without writing |
| `set_pairing_permissions` | Required `permissions` array | Replace only the local preset and return the same shape |
| `peer_permissions` | `peer_id` | Read this device's grant for an already paired UUID, even without a connection or a manual address |
| `set_peer_permissions` | `peer_id`, `base_hash`, required `permissions` array | Replace that grant only if the binding and revision still match. Return the updated view |
| `peer_inventory` | `peer_id` | Read the last complete local copy for the active binding. Never contact the peer |
| `peer_subscription` | `peer_id` | Read local interest in the paired device's inventory, even without an address |
| `set_peer_subscription` | `peer_id`, `base_hash`, `inventory` (boolean) | Change only that subscription if the binding and subscription still match. Return the saved view |
| `peer_list` | Optional `legacy` array of `{name, endpoint}` | List pending and paired devices, optionally importing legacy addresses once |
| `peer_save` | `address`, optional `name`, optional local `key` for edits, `force` (default false), optional `permissions` for ordinary add only | Ordinary add requires pairing. Explicit save for later or editing an existing seed uses `force: true` |
| `peer_remove` | `key` | Remove one manual address or pending entry. Keep any binding and its permissions |
| `peer_unpair` | `peer_id` | Preview the current local pairing. Return `peer_id`, `peer_fingerprint`, `addresses` and `base_hash` |
| `peer_unpair` | `peer_id`, `base_hash`, `confirm: true`, optional `keep_addresses` | Remove this local grant and subscription. Return the updated registry. Keep manual addresses as pending entries only if explicitly selected |
| `peer_decide` | `pairing_id`, with both `peer_fingerprint` and `permissions` to confirm, or neither to cancel | Answer only the pending prompt for this local connection |

UPA and [Getter CLI](../../../core-getter/src/main/rust/getter/docs/adr/0006-package-centric-cli-command-contract.md#pairing-permission-presets) use the same local defaults. `inventory`, `cache`, `forward` and `control` start checked. Keep the `forward` value for compatibility and label it accordingly. A bridge does not need this option to route data. An explicit `[]` means none. A preset never grants access or changes existing grants. UPA sends the address first, without requesting the preset separately.

For [unpairing](../../../core-getter/src/main/rust/getter/docs/adr/0006-package-centric-cli-command-contract.md#unpair-a-device), validate the preview against the requested peer, display the full fingerprint and addresses, then submit the original hash only on explicit confirmation. Cancellation makes no second call. Never retry a failed confirmation automatically. Do not expose either operation to a remote client or ask the peer to remove its own grant.

Both per-device permission actions return `{peer_id, peer_fingerprint, revision, base_hash, available, permissions}`. Display the bound peer's UUID and fingerprint with the current selection. Submit the returned `base_hash` unchanged with the full new selection. An empty array revokes all permissions without unpairing. A missing binding, stale edit or invalid selection returns `-32602`. Require a new review instead of retrying automatically. The [edit precondition](../../../core-getter/src/main/rust/getter/docs/adr/0004-sqlite-main-db-and-cache-db.md#local-peer-grants) is not a credential. Neither action initiates contact or edits the pairing defaults.

Settings shows **Inventory check interval** only for a local Getter. Opening the dialog reads `peer_reconcile` once. Only Save submits `set_peer_reconcile` with a decimal whole number of seconds from 0 to 4294967295. Cancel sends no write. A missing, malformed or mismatched reply requires reopening the editor. Do not assume an unreadable interval is zero. This setting does not control the Android background update check. Flutter neither schedules inventory requests nor opens a connection.

`peer_inventory` returns the same `{peer_id, peer_fingerprint, cached_inventory}` as [Getter CLI](../../../core-getter/src/main/rust/getter/docs/adr/0006-package-centric-cli-command-contract.md#cached-inventory-for-a-paired-device). A null `cached_inventory` means unknown. A present object contains `generation`, `revision`, `captured_at_unix` (original Unix seconds) and `apps`. An empty array is a known empty list. Missing bindings return `-32602`. Read or verification failures return `-32603`. Never infer online status or use the copy as a local install action.

UPA shows **Saved inventory** for paired devices in Sources and Settings, including peers with no address. The device list remains available while the Sources snapshot loads or if it fails. Opening the page reads `peer_inventory` once through the local Getter. Show the source UUID and fingerprint. For a stored copy, display the original capture time in UTC, revision, a stale-data warning and read-only app facts. Validate the complete reply before displaying any app. Require exactly the six app fields and an ID of the form `kind/name`, including nested names. If the capture time exceeds Dart's calendar range, show the original Unix seconds (UTC). A missing `cached_inventory` key is an error, not an explicit null. Close and reopen to read again.

Both [subscription actions](../../../core-getter/src/main/rust/getter/docs/adr/0006-package-centric-cli-command-contract.md#inventory-subscription-for-a-paired-device) return `{peer_id, peer_fingerprint, base_hash, inventory}`. Sources and Settings share one editor for paired devices. Load the current choice only when the user opens it. Show the bound UUID and fingerprint. Submit the subscription hash unchanged with the new boolean choice. Cancel sends no write. Confirm a change only if the identity matches, the hash changes and the returned choice matches. On error, reopen rather than retrying a stale choice. Neither action dials, modifies a grant or clears a cached inventory.

The response contract for first contact is `{pairing: {pairing_id, address, peer_id, local_fingerprint, peer_fingerprint, available, permissions}, remaining_ms}`. The host reports the remaining review time in milliseconds, outside the prompt. The [interactive CLI client](../../../core-getter/src/main/rust/getter/crates/getter-cli/src/core_pairing.rs) keeps one local IPC session open while it waits for input. The host still enforces the original deadline. Each device uses its own opaque, one-use `pairing_id`. The fingerprints are 64 lowercase hexadecimal digits each (SHA-256 of DER SPKI). The TLS channel binding stays with Getter. The UI displays both fingerprints and the editable selection together. Only after the user checks the fingerprints may UPA send the checked peer fingerprint and the selected permissions. Cancelling sends just the local prompt ID. The host reports `{paired:true}` only for a locally confirmed binding or a verified reconnect. This is not proof of a remote write. A decision alone cannot create a grant.

During [pairing recovery](../../../core-getter/src/main/rust/getter/docs/adr/0004-sqlite-main-db-and-cache-db.md#local-peer-grants) the prompt also contains `recheck: true`. Show a warning that the records differ. Render the local choices supplied by Getter and require a new fingerprint check. Never echo the flag in `peer_decide`. A retained grant is the initial selection, not approval. A known UUID with a different public key does not enter recovery.

The bridge reserves errors for unreachable (`-32010`), identity mismatch (`-32011`), changed binding (`-32012`), cancellation (`-32013`) and unconfirmed or stale attempts (`-32014`). Pairing failures also carry the stable CLI code in `error.data.code`. `peer.identity_busy` shares `-32603` with storage failures. The client distinguishes them by the stable code, not the message text. An identity or binding mismatch is not a reason to save an address or replace a key.

On desktop, a trusted Rust launcher can pass a host to [Getter's existing IPC core](../../../core-getter/src/main/rust/getter/crates/getter-rpc/src/local_ipc.rs) with `run_core_with_host`. Use an absolute profile path and a runtime with I/O and timers enabled. The core drives this runtime and retains the original peer stream across separate `core.bridge` calls. It stops the host before releasing the profile lock. The [Linux integration test](../../../core-getter/src/main/rust/getter/crates/getter-rpc/tests/linux_pairing.rs) uses real local IPC and an injected memory stream. The shipped daemon still starts without a peer host.

A trusted Linux caller can retain an `Incoming` handle before handing the host to the core. It supplies a connected stream and receives the local review. The local bridge can answer with `peer_decide` on the same profile. The incoming address is for display only. No JSON method injects a stream. The [two-core test](../../../core-getter/src/main/rust/getter/crates/getter-cli/tests/terminal_pairing.rs) uses the local IPC watch, not a Flutter widget.

On a dedicated desktop IPC connection, the `core.bridge` notification `watchPeerReviews` takes empty `args`. The [core](../../../core-getter/src/main/rust/getter/crates/getter-rpc/src/local_ipc.rs) sends `peer.review` with `params: {pairing, remaining_ms}` for the next incoming review, or `params: {}` to clear it. This is current state, not an event history. Reconnecting clients get the current state. Discard incomplete lines and clear the displayed state on disconnect. Frame delivery can lag behind expiry or another client's decision. The watch does not expose outgoing reviews or accept decisions. Use `peer_decide` on the original local profile. Expiry and one-time use remain Getter checks.

The Android-only `net.xzos.upgradeall/pairing_scan` channel is a local camera adapter, not a Getter RPC. The user starts `scan` with the current review ID. The [scanner](../../../app_flutter/android/app/src/main/kotlin/net/xzos/upgradeall/PairingScanner.kt) accepts only a QR code containing exactly 64 lowercase hex digits. It returns the fingerprint, an empty string for invalid contents, or null for no result. `cancel` targets only that review. Neither a scan nor closing the scanner submits `peer_decide`. Flutter compares the result with the current peer fingerprint. The user must still check both fingerprints and confirm the permissions.

The [Linux adapter](../../../app_flutter/lib/linux/peer_review_watch.dart) listens on the current profile's local socket. It accepts only LF-terminated review frames (up to 4096 bytes before LF). After a disconnect it retries the local subscription with a delay from one to 30 seconds. A core that does not support the operation gets a 30-second delay. Cancelling the last listener stops retries. This path does not start a core, dial a peer or poll task state. The [shell](../../../app_flutter/lib/shared/incoming_pairing_host.dart) displays the review only for its own local Getter. Decisions use the existing native `peer_decide` path, never the read-only socket.

The embedded bridge holds one [Getter local host](../../../core-getter/src/main/rust/getter/crates/getter-rpc/src/pairing/host.rs) by value. Desktop and tests can pass it to `initialize_bridge(Some(host))`. Android production code exposes only the protected `peer::start` registration path. Call this from synchronous code outside Tokio. Rejected registration drops the supplied runtime on the calling thread. Use a multi-thread Tokio runtime with the time driver enabled. The bridge rejects a current-thread runtime, even if it works for a short CLI command. The process owns the host across `peer_save` and `peer_decide`. A second host cannot displace it. Repeated initialization calls from the activity or a background worker initialize local operations without starting or stopping peers. Only the matching local data directory can use the host. No JSON parameter attaches, replaces or stops one.

Only the process owner calls `stop_peer_host` outside Tokio. This detaches the host, rejects replacements while it releases streams, then allows a fresh start. It does not stop the application task runtime. Do not stop peers when one activity or worker finishes. The native dispatch test uses memory streams with simulated transport evidence. It checks a reverse grant read, a second pending review, shutdown of both streams and rejection of the old decision after restart.

After JVM initialization a trusted Android Rust launcher can call [`peer::start`](../../../core-getter/src/main/rust/api_proxy/src/peer.rs) instead. It supplies the existing transport and installs a protected Getter host. Both directions use [the dedicated Keystore adapter](../../../core-getter/src/main/java/net/xzos/upgradeall/getter/platform/PeerKeyStore.kt) via a private JNI byte-array call. The adapter checks the app's `filesDir/getter` profile and `UserManager.isUserUnlocked`. It uses AES-256-GCM with a fresh IV and a separate alias, `net.xzos.upgradeall.peer_identity.v1`. It never invokes the provider credential store. Getter owns the signing key and validates its [sealed state](../../../core-getter/src/main/rust/getter/docs/adr/0004-sqlite-main-db-and-cache-db.md#protected-embedded-signing-key). No private key enters Dart, JSON, portable backup or device transfer.

After first unlock, locking the screen does not prevent an active host from authenticating an existing binding. No per-use unlock, new service or automatic pairing approval is involved. Stopping the host disables new contacts. This does not guarantee the OS will keep the process running. Android startup still supplies no host. Without one the bridge reports pairing unavailable and rejects decisions without a live prompt. The host-only TLS test verifies first contact and `Admission::Bound` on reconnect. The Flutter test supplies a mock `{paired:true}` reconnect response. A separate local-settings test injects the unreachable error; it does not dial a device.

Successful list, address-only save, edit and remove operations return `{legacy_imported, peers}`. A pending row has `{key, id: null, name, seeds}`. Its `seeds` contains one canonical address or is empty when a legacy address needs correction. A paired row has `{key, id, name, seeds, permissions, manual: [{key, name, address}]}`. The UUID and local permissions come from the active binding. An empty permission array grants nothing. Only the keys in `manual` select editable addresses on a paired device. A passive peer can have none.

After `{paired:true}` on add or confirmation, UPA requests `peer_list` once from the same local Getter. It does not infer connectivity or create a package endpoint. A failed refresh retains the previous list, reports a load error and does not request another decision. Getter returns `-32602` for invalid input, `-32603` for storage errors and `-32001` when pairing is unavailable. UPA must not retry with `force: true` unless the user chooses **Save for later**.

On startup UPA first reads the registry. If `legacy_imported` is false and the platform supplies records, UPA passes only names and endpoints to Getter. Desktop reads `remote_devices.json` from the application configuration directory. On Android, the `devices.remote.list` host call with `migration: true` returns the original `remote_devices` string as `devices_json` without checking token presence. Dart strictly decodes the array of `{id, name, endpoint}` records before forwarding names and endpoints. The older call without the flag keeps its existing response. An unavailable host or a failed read does not complete migration. A successful empty list does. A malformed list causes a load error. **Retry** on the Devices page reloads the registry and retries outstanding migration after the host or daemon recovers. Saving or removing an address does not clear this error. The next startup also retries an incomplete import. Neither a saved token nor the old `remote_N` key becomes a peer credential. The old preferences remain unchanged for rollback. Pending rows appear in Sources and Settings, never as active adapters or local fallback data in Updates or Library. See [Getter ADR-0004](../../../core-getter/src/main/rust/getter/docs/adr/0004-sqlite-main-db-and-cache-db.md#pending-device-addresses).

Android excludes `upgradeall_data_backup.xml` and its `.bak` from automatic backup and device transfer. Otherwise restoring old addresses without the import marker could recreate deleted devices. Before the older 0.x preference migration, an empty `upgradeall_webdav` store receives only the previous WebDAV URL, path, filename and username and the existing 0.x migration marker, if present. Android can still back up that separate store. This does not copy passwords or device records, change user-exported bundles, or update the rollback copy when settings change.

## Flutter DTOs

The Flutter shell may use DTOs that mirror getter output for rendering:

```text
GetterSnapshot
AppSummary
RepositorySummary
TrackedPackageSummary
PackageEvaluation
MigrationReportSummary
LegacyMigrationImportResult
MigrationWarningSummary
MigrationSourceCounts
RuntimeUpdateCheckResult
RuntimePackageSummary
RuntimeUpdateSummary
RuntimeIssuedAction
RuntimeTaskSnapshot
RuntimeTaskPhase
RuntimeTaskProgress
RuntimeTaskCapabilities
RuntimeTaskDiagnostic
RuntimeNotificationEnvelope
GetterError
InstalledAutogenPreview
InstalledAutogenCandidate
InstalledAutogenSkip
InstalledAutogenScanStats
InstalledAutogenApplyResult
FdroidCatalogCacheRefreshResult
ProviderCacheDiagnosticSummary
GithubAutogenPreviewInput
```

DTOs are a UI transport shape, not a new product model. Any field whose value requires domain interpretation must be supplied by getter or by a platform capability explicitly documented in a later ADR.

## JSON envelope contract

The CLI bridge consumes the ADR-0006 envelope shape:

```json
{
  "ok": true,
  "command": "repo list",
  "data": {},
  "warnings": []
}
```

and structured error envelopes:

```json
{
  "ok": false,
  "command": "package eval",
  "error": {
    "code": "package.eval_error",
    "message": "Getter package evaluation failed",
    "detail": "..."
  }
}
```

Flutter adapter code may parse and display these fields, but it must not infer missing domain state from them. If the UI needs a richer field, add it to getter output first and cover it with getter tests.

For installed-autogen flows, CLI/dev tests may continue to pass fixture inventory JSON to `getter autogen installed preview/apply`. The Android product bridge does not expose that fixture boundary as a Flutter-owned scanning API; it wraps scan + getter autogen planning behind a getter/native bridge operation.

## Error model

The bridge maps getter errors into `GetterError`:

- `code`: stable machine-readable getter/platform code.
- `message`: short user/log-facing message.
- `detail`: optional diagnostic detail.

Flutter may choose presentation, but the source classification belongs to getter or a documented platform adapter.

## Legacy migration platform adapter

Flutter owns the migration screen and user-visible flow. Android-native code exposes a no-UI platform adapter over `net.xzos.upgradeall/legacy_migration` with `prepareLegacyRoomImport`.

That adapter may:

- locate `app_metadata_database.db` in the app database directory;
- copy the SQLite triplet (`.db`, `-wal`, `-shm`) into an app-private getter-import path;
- checkpoint/canonicalize the copied database into a standalone SQLite file;
- return `{ found, database_path, message }` to Flutter.

That adapter must not:

- show Android-native UI;
- map legacy rows into package IDs;
- decide what fields are dropped/imported;
- write getter storage directly.

Flutter then calls a getter bridge operation equivalent to `legacy import-room-db <database_path>` and renders getter-owned reports.

## Event model

The initial bridge slice was snapshot-only. ADR-0011 supersedes the old persisted fake-task CLI scaffold for product task flow: runtime task state is process-memory only in the native getter singleton, `RuntimeNotification.task_changed` is pushed over the bridge, and current-state task query operations remain authoritative. The remaining `debug fake-task ...` CLI commands are development scaffolding, not a Flutter/product task API. CLI runtime task coverage uses `runtime script --script <script.json>`, which executes within one process and intentionally drops runtime task state after the command exits.

Flutter should not maintain its own task state machine; it renders getter-owned runtime task snapshots and invokes getter-owned task controls/update operations using opaque `action_id`s.

Android platform install remains a handoff boundary. Getter may request/record an abstract install handoff, but Android permissions, notifications, PackageInstaller/Shizuku/root execution, and path-versus-URI/SAF semantics belong to platform adapter work and remain outside this bridge slice.

## Android production bridge direction

The Android production path should embed getter through a native bridge once the DTO contract is stable. The native bridge should expose getter-owned operations and platform callbacks/capabilities; it should not force all in-app UI calls through a heavyweight local JSON-RPC server unless a future ADR accepts that lifecycle cost.

Local RPC remains acceptable for debug tooling, external integration, and development workflows.

## APIs forbidden in Flutter UI code

Flutter UI code must not implement:

- repository priority/overlay resolution
- Lua package validation or evaluation semantics
- version comparison/update selection
- legacy Room mapping decisions
- cache invalidation rules
- provider/source selection
- download task state machines
- package ID normalization beyond display-safe handling

If a feature requires one of these decisions, add or extend a getter operation instead.

## Consequences

Positive:

- The early bridge was executable in CI before the native bridge stabilized.
- CLI output remains a headless oracle for storage/repository/migration coverage.
- Flutter can consume real getter data while preserving the Rust-owned domain boundary.
- The native bridge now has a concrete DTO/error/runtime notification contract to preserve.

Costs:

- The CLI adapter is development/test infrastructure, not the final mobile path.
- Runtime task UI still exposes only the first read-only snapshot rendering slice until live provider/downloader/installer ADRs are accepted.
- Getter output schemas must evolve carefully because they are now a cross-boundary contract.

## Validation

The first implementation slice must provide:

- Flutter widget tests that continue to use `FakeGetterAdapter`.
- Flutter widget tests for the migration flow using fake platform/getter adapters.
- A Flutter/Dart integration test that builds or receives a real `getter-cli` binary, initializes a real getter data directory, and reads repositories, tracked packages, package evaluation output, migration reports, and direct Room import output through `CliGetterAdapter`.
- `just verify` coverage for the bridge integration test.

## Non-goals

- No product-complete live provider/downloader/installer execution beyond the ADR-0011 in-memory runtime operation and notification skeleton.
- No durable update/download/install event log or cross-process task recovery.
- No Android-owned legacy Room mapping/import semantics; Android only prepares a copied DB file for getter.
- No product-complete Flutter UI.
- No product/domain decisions in Dart.
