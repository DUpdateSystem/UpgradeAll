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
- [ ] Before network activation, validate worst-case allocations and measure on a low-memory Android device. Do not infer a process memory bound from the frame calculation or the sample heap measurements.

The test target is the isolated `tests/peer-session` workspace in Getter. The old RPC dispatcher, product manifests, listening policy and remote updates are not part of this gate.
