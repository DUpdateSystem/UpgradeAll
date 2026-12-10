# ADR-0015: No source is exempt from permissions

> Status: Accepted
> Date: 2026-12-10
> Project: UpgradeAll rewrite — Flutter APP + Rust getter core + Lua package repository model

## Decision

No source is exempt from the permissions it requests. Built-in GitHub and F-Droid sources follow the same rule as extra and third-party sources. A script permission such as `allow_free_network` is not pre-granted because the provider module shipped with getter.

This supersedes the open proposal to exempt getter-owned luaclass providers (recorded as decision D2 in `docs/V1_PLAN.md`, which would have amended ADR-0012). ADR-0012 still owns provider modules, autogen, and Manifest policy. It does not grant a permission exemption.

The user may grant every permission a source currently requests in one confirmation, including network. The confirmation lists exactly what will be granted, grouped by source. Nothing is granted before that confirmation. Revoking one permission does not revoke the others.

Until getter exposes a grant operation, the Flutter app keeps grants in `SourcePermissionGrantStore`. That store is the app-facing seam. It is not a second permission policy: getter still decides which permissions a script requests, and the app only records which of those requests the user has accepted.

## Context

Package metadata declares per-script permissions. `allow_free_network` lets a script consume a live provider response that is not listed in the package `Manifest`. Converted GitHub and F-Droid rules declare that permission, so those packages land in the Updates "needs permissions" group and Update all skips them.

An earlier draft recommended exempting first-party provider modules, because getter verifies their fetches (signed F-Droid index, GitHub API). The owner rejected that exemption. Built-in sources must ask, and the user must grant, the same way as any other source.

## Consequences

- Update all keeps skipping packages whose source still has a pending requested permission, and packages with a new install permission the user has not granted.
- Sources shows requested versus granted permissions, a per-source Grant all action, and one Grant all pending action. Both open the same confirmation sheet.
- Updates offers Authorize and update for the needs-permissions group. Confirming grants the listed permissions and then starts those updates.
- First-run setup offers the same one-click grant for built-in sources only. Those grants start empty.
- A future getter `permissions.grant` / `permissions.revoke` operation should replace the in-memory app store. The permission ids stay the script permission ids getter already validates (`allow_free_network` and any later ids). Getter must not treat built-in modules as implicitly granted.
