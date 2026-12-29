# Getter peer sessions — first implementation slice

[Plan and evidence](../docs/implementation/getter-peer-rpc-plan.md). Base: `origin/master` of UpgradeAll and Getter. Work in the separate `feat/getter-peer-session` worktrees. Do not merge the parallel desktop changes here.

- [x] Exercise a nested read on a single TCP stream via Karet's public Actor API.
- [x] Put per-session and shared admission, frame limits and deadlines under one owner. Verify that losing interest in a call does not lose its accounting.
- [x] Verify automatic retirement on overload and continued reads on a second live session, without test-side teardown of the affected session.
- [x] Check Linux and Android outputs and record resource accounting and remaining platform gates.
- [x] Measure JSON decoding and heap use across six reads on four endpoints, including net allocations after warmup.
- [x] Check known, empty, unknown and unavailable data in a single session using a local Getter CLI snapshot.
- [ ] Before product adoption, validate worst-case allocations and measure on a low-memory Android device. Do not infer a process memory bound from the frame calculation or the sample heap measurements.

The test target is the isolated `tests/peer-session` workspace in Getter. The old RPC dispatcher, product manifests, listening policy and remote updates are not part of this gate.
