# Getter peer sessions — first implementation slice

[Plan and evidence](../docs/implementation/getter-peer-rpc-plan.md). Base: `origin/master` of UpgradeAll and Getter. Work in the separate `feat/getter-peer-session` worktrees. Do not merge the parallel desktop changes here.

- [x] Exercise a nested read on a single TCP stream via Karet's public Actor API.
- [x] Put per-session and shared admission, frame limits and deadlines under one owner. Verify that losing interest in a call does not lose its accounting.
- [x] Verify automatic retirement on overload and continued reads on a second live session, without test-side teardown of the affected session.
- [x] Check Linux and Android outputs and record resource accounting and remaining platform gates.
- [x] Measure JSON decoding and heap use across six reads on four endpoints, including net allocations after warmup.
- [x] Check known, empty, unknown and unavailable data in a single session using a local Getter CLI snapshot.
- [x] Run the standalone checks with synthetic data on an Android 16 arm64 handset.
- [x] Move the field allowlist into Getter and consume `startup --peer-summary` in the host integration test. Keep ordinary `startup` unchanged.
- [x] Verify the 78/79-app frame boundary and restore an offline copy across bounded reads. Check reuse after insertion and keep the old list on disconnect or invalid blocks.
- [x] Fetch verified blocks by hash from differently ordered copies. Reserve time for another source when the first stops responding.
- [x] Persist complete per-source inventories in Getter `cache.db`. Verify revision ordering, rollback, reopen, cache clearing and reuse after reopen.
- [x] Exercise the shared Getter CLI and native node-ID operations and independent ID restore choice, including legacy configuration-only backups. UPA owns the dialog only.
- [x] Check 10 s RTT, 125 application bytes/s and nine omitted replies in ten using virtual time. Preserve the last verified inventory on timeout.
- [x] Check receiver deadlines, retries, conflicts, quotas and atomic admission across restarts in temporary SQLite fixtures. Verify that rollback on both clocks cannot expose an older update. Reclaim a marker only when all earlier creations are outside the window. No product command dispatch.
- [x] Exercise separate origin, relay and target databases. Check local subscriptions, grant revisions, relay clearing, expiry and explicit resend with lost or delayed target receipts. Use synthetic inputs only.
- [x] Import old RPC addresses once as unavailable `id: null` seed records. Support local `peer add <host:port> --force` and UPA save, edit and remove without dialing.
- [x] In virtual time, drive immediate and deferred contact, 30-second offline retries and bounded same-stream heartbeat. Drop overdue attempts and ignore late replies.
- [x] Share local pairing permission presets between Getter CLI and UPA. Start with inventory, cache, forwarding and control selected. Keep an explicit empty set. Allow a per-attempt `--permission` list or editable checkboxes. Neither a preset nor an address grants access.
- [x] In a host-only memory stream, require TLS 1.3 hybrid key exchange and mutual ML-DSA key proof. Check both independently supplied fingerprints and reject stale, cancelled and expired local confirmations before opening the lab RPC stream.
- [x] Exchange independent confirmations on the same isolated TLS stream. Require the peer's matching decision and acknowledgment. Keep unilateral approval, missing replies and stale decisions out of the RPC pool.
- [x] Persist local grants only after mutual confirmation. Bind both UUIDs and key fingerprints, require the current revision for changes, and check the granting device’s current permissions on every read. Test asymmetric choices, revocation, reopening the policy, identity changes and stale decisions.
- [x] On a second host TLS stream, resume only matching bindings. Skip first-use permission presets and reject a one-sided binding without a new grant.
- [x] Use the same Getter contact input for ordinary add and a saved seed in the host TLS check. Only show a one-use identity and permission review after key proof. Distinguish unavailable transport, unreachable address, cancellation, missing confirmation, and a binding that needs review.
- [x] Show the two fingerprints and editable selection together in UPA when the local bridge supplies a review. Do not prompt before contact or on a confirmed reconnect.
- [x] Reopen a saved address in a new Getter instance. In a host-only loopback test, let only that instance dial and retry. Hold its TLS stream until a separate local decision or the original deadline. Reject late decisions without touching another attempt. Verify that the same owner can detect a later offline-to-online transition after an unanswered prompt.
- [x] Keep confirmed manual addresses and the local grant together. Verify the CLI list after reopening, including a grant with no permissions. Never promote an edited or deleted pending target from an old decision, or save a passive socket's source port.
- [x] Refresh UPA's local device list after confirmation. Show a stored binding separately from a live connection.
- [x] Run ordinary add through the CLI command runner with a trusted test host. Distinguish a loopback refusal from a disabled transport, and verify cancellation, first review and authenticated reconnect through the same runner. The shipped binary still has no pairing host.
- [x] Bound ordinary CLI review by the connection deadline. With cancellable test input held open, verify no binding, stream closure and a fresh review on the same input. Do not start a background stdin reader.
- [x] Print a scannable local SPKI fingerprint on the CLI review stream. Preserve both text fingerprints, JSON stdout and the independent confirmation on each device.
- [x] Read and replace one paired device's local permissions from Getter CLI and the embedded bridge, even offline without a manual address. Reject stale edits. Check the next read on an active stream.
- [x] Edit that grant from the shared UPA device list without changing pairing defaults or inferring connectivity.
- [x] Exchange the caller's grant on authenticated host streams. Keep the last known selection on timeout. Verify that a later reconnect carries the revocation and an older revision cannot undo it. Never authorize from the copy.
- [x] Keep one saved key under the same host owner through an online session and a disconnect. Retry once after 30 seconds, reread the edited address, resume without prompting and refresh the grant on the new stream.
- [x] Group a paired device's verified manual addresses under one owner. Rotate on failed contact. Keep pending keys separate until authentication and retain a live stream when a duplicate key disappears.
- [x] Reopen grouped addresses under one local host. Bound active owners and dials separately. Reach a migrated peer behind more refusals than owner slots. Retry after a shared pool slot becomes available without displacing an online peer.
- [x] Move the fixed-snapshot retry queue and verified alias arbitration into Getter. Keep transport and pool adapters in the test host and preserve the existing loopback checks.
- [x] Let the running Getter queue discover newly saved or repaired addresses. Preserve active streams and retry state. Skip deleted targets and missed rounds.
- [x] Read a prepared Getter summary over a verified loopback stream. Check the source grant for each manifest and block. Revoke between blocks, keep the old copy and retry after a new grant.
- [x] Store the Linux ML-DSA-65 key in `<data-dir>/etc/private-keys/`. Verify private access, backup isolation and mutual authentication in a new process. Never replace a missing or damaged established key automatically.
- [x] Bind inventory headers to the subscribed origin on a verified stream. Reuse complete cached blocks, reject mismatched or late versions and commit only a verified replacement.
- [x] Publish the local six-field summary with a durable generation, capture time and revision. Reopen the same origin without a fixture-supplied next revision. Keep remote reads separate from startup.
- [x] On an authenticated origin connection, let Getter check the local subscription and reconcile on that stream. Reopen both profiles and verify no requests when unsubscribed, unknown before capture, a head-only check when unchanged and one missing block after one package changes.
- [x] On the original stream, follow the first local publication after an unknown head and later changes. Require a fresh authorized head and a current subscription. Coalesce pending hints and preserve heartbeat.
- [x] Enable periodic inventory checks on a live stream after a missed hint. Share local interval reloads across the profile. Recover on the accepting end after a settings repair. Never overlap transfers, replay missed rounds, redial or refresh upstream sources.
- [x] Read and change a paired peer's inventory subscription from the CLI and UPA through the same local Getter operation, including offline without an address. Reject stale choices. Never dial, change grants or erase a copy. Verify the next check uses the saved choice.
- [x] On an already authenticated stream with periodic checks off, notice a new local subscription without a publication hint. Check once per new subscription in either direction, not on each settings reload.
- [x] Let UPA read and save the local inventory interval in seconds. Zero disables only periodic checks. Cancel never writes. Reject invalid input and unconfirmed replies. No Dart timer or connection.
- [x] On local network recovery, check subscribed inventories on surviving authenticated streams. Recover a missed change with the timer off, reuse verified blocks and coalesce pending work. No redial, new publication or upstream refresh.
- [ ] Default add starts real pairing. On failure to reach the peer, report the error and offer `--force` without saving. Retry known offline peers every 30 seconds while active. Use heartbeats on existing sessions, separate from reconciliation.
- [ ] On a later peer connection, start pairing automatically and prompt for confirmation. Connect UPA scanning and the CLI review to the product transport. Do not trust an address or UUID.
- [ ] Measure UI latency, traffic, recovery and stale data under real packet loss, separately and combined with delay and throttling.
- [ ] Before network activation, validate worst-case allocations and measure on a low-memory Android device. Do not infer a process memory bound from the frame calculation or the sample heap measurements.

Session tests stay in the isolated `tests/peer-session` workspace. Local identity and backup commands live in Getter operations and the CLI. The old network RPC dispatcher, listening policy and remote execution remain unchanged. UPA must no longer treat a saved legacy RPC address as a trusted, connected device.
