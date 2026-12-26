# Architecture Decision Records (archived)

The ADRs that used to live directly in this directory are **archived and superseded**. They were moved to [`archive/`](archive/) unchanged:

- [archive/0001: Flutter shell with getter-owned product logic](archive/0001-flutter-shell-rust-core.md)
- [archive/0002: Rust-managed SQLite storage](archive/0002-rust-sqlite-storage.md)
- [archive/0003: Source-level page customization](archive/0003-source-level-page-customization.md)
- [archive/0004: First-class legacy Room migration](archive/0004-legacy-room-migration.md)
- [archive/0005: TDD and Cucumber behavior coverage policy](archive/0005-tdd-bdd-cucumber-policy.md)
- [archive/0006: Getter as both library and CLI](archive/0006-getter-library-and-cli.md)
- [archive/0007: Getter CLI command contract](archive/0007-getter-cli-command-contract.md)

They are kept only as historical/refactor-phase context. Current decisions live in:

- [`docs/architecture/adr/`](../architecture/adr/) — the canonical architecture ADR set for UpgradeAll (app, bridge and Android platform decisions);
- [`DUpdateSystem/getter` `docs/adr/`](https://github.com/DUpdateSystem/getter/blob/master/docs/adr/README.md) — getter-owned ADRs (library and Lua contract, package/repository model, provider modules, runtime, storage, CLI contract), per [`docs/V1_PLAN.md` §3](../V1_PLAN.md#3-documentation-ownership).

Note that the numbering here differs from `docs/architecture/adr/`; do not mix the two.
