# UpgradeAll Flutter shell — Material 3 (MD3) redesign spec

Branch: `ui/md3-redesign` (local only). Code: `app_flutter/`. Screenshots: `screenshots-md3/`
(Linux desktop release build of the demo entrypoint `lib/main_demo.dart`, fixture data).

## 1. Goals

- Cross‑platform, package‑manager‑style updater. Android first, desktop later.
- Material 3 look & feel: dynamic color (Android 12+ via `dynamic_color`), tonal surfaces,
  M3 navigation components, adaptive layout by window size class.
- One list of packages, segmented by **device** (see §5).

## 2. Competitor takeaways (research summary)

| Product | What we borrow |
| --- | --- |
| Obtainium | Add package by URL/repo, per‑app tracking options, update‑all. |
| Droid‑ify / Neo Store / F‑Droid | Clear "Updates" tab, per‑row version line, repository list by priority. |
| Aurora Store | Compact list rows with icon, name, version; status badges. |
| Google Play / Galaxy Store | Summary card at top of Updates, per‑row progress while updating, "Update all". |
| GNOME Software / KDE Discover | Sidebar navigation on wide windows, list–detail. |
| Topgrade / nvchecker | Cross‑platform package ids (`android/…`, `cli/…`, `pc/…`), multiple sources. |

## 3. Navigation (owner decision: keep 4 items)

Primary destinations: **Updates · Library · Tasks · Sources** (Tasks stays; it is *not*
replaced by a download bar).

| Window size class | Width | Navigation |
| --- | --- | --- |
| compact | < 600 | Bottom `NavigationBar` |
| medium / expanded | 600–1199 | `NavigationRail` |
| large / extra‑large | ≥ 1200 | Labelled sidebar, 248 wide; Library is list–detail from 840 |

Settings is reached from the gear icon in the app bar (compact) or from the rail or sidebar.
In the sidebar, Add app, the four destinations, Settings and Sign out (web) are rows with the
same icon and label edges. Settings and Sign out sit at the bottom.
Secondary pages: package detail, add package, settings, logs, migration, installed autogen.

## 4. Updates page

Sections, in order:
1. **Available updates**
2. **Needs permissions** — updates that would add new install permissions, or whose
   source still has a pending requested permission (including network /
   `allow_free_network`). Built-in GitHub and F-Droid sources are not exempt
   (ADR-0015). Subtitle: "Update all skips these. Check them to include them."
   The section also offers **Authorize and update**: one confirmation sheet lists
   exactly what will be granted, per source, then those updates start.
3. **Needs attention** (no candidates / diagnostics)
4. **Pinned**
5. **Up to date** (collapsible)

### 4.1 Update all (owner decision)

- "Update all" **skips pinned packages and updates that need new permissions**. A source
  that still has a pending requested permission (network included) puts its packages in
  the "needs new permissions" group, so they are skipped too. Built-in sources are not
  pre-granted.
- After tapping Update all:
  - every *included* updatable row shows an automatically checked checkbox rendered in a
    gray/disabled style (fill = `colorScheme.outline`, check = `surface`);
  - the right side of each included row switches from the version to a spinner, then to a
    progress indicator (circular + linear, "NN% · Downloading/Installing"), then Done/Failed;
  - rows that are *not* included (permission group, pinned, attention) show their normal
    avatar — no checkbox.
  - Owner's words: "全部更新点下后，用户会看见一个自动勾选的灰色的勾，勾上所有更新应用然后右边开始转圈和显示进度".
- The top app bar becomes a selection bar ("Update all", close ✕).
- Progress is read from the runtime tasks (`RuntimeTasksStore`, fed by
  `runtimeNotificationEnvelopes`/`listRuntimeTasks`). Before a runtime task exists the row
  shows a local phase (Checking… → Queued).

### 4.2 Manual multi‑select

- Checklist icon in the Updates app bar (or long‑press a row) enters manual selection.
- Checkboxes appear on selectable rows only: updatable and **not pinned**. The
  needs‑permissions group *is* selectable here.
- App bar: "N selected" + "Select all". FAB: **Update (n)** updates exactly the checked rows,
  including checked permission‑group rows.
- After pressing Update (n) the chosen rows behave like the update‑all run (gray check +
  progress on the right).

Eligibility is computed in `lib/shared/update_eligibility.dart`:
`includedInUpdateAll = updatable && !pinned && !needsPermissions`,
`selectable = updatable && !pinned`.
A granted source permission (app store `SourcePermissionGrantStore`, until getter
exposes grant/revoke) removes that permission from the group. Revoke is per permission.

### 4.3 One-click grant (owner decision, ADR-0015)

- No source is exempt, including built-in GitHub and F-Droid.
- **Sources:** each source shows requested versus granted permissions, one **Grant all**
  action, and the page offers **Grant all pending** for every source that still has a
  pending permission. Both open one confirmation sheet that lists the permissions per source.
- **Updates:** **Authorize and update** on the needs-permissions group uses that same sheet,
  then starts the updates. Update all does not include those rows until the grants exist.
- **First run:** setup offers the same one-click grant for built-in sources only. Grants
  start empty.
- Individual permissions can be revoked without clearing the rest.

## 5. Device‑segmented lists (owner decision)

- A pending device has a local record key, a display name, user-managed seed addresses and `id: null`.
  It is unavailable. Never use the address as an identity or query the legacy endpoint for its inventory.
- A paired device uses its verified node ID and bound key. Multiple addresses do not create multiple segments.
  The local device uses embedded Getter on Android and the per-profile Getter daemon on desktop.
  Only authorized remote inventories participate in the list.
- Updates and Library are **one list**, with **one segment per connected getter endpoint**.
  The local device comes first, then remote endpoints in the order they were added.
- Each segment starts with a **dashed divider whose centered label is the device name**:
  "┄┄ 📱 Pixel 8 · This device ┄┄", "┄┄ 🖥 xz-desktop ┄┄". With only the local endpoint no
  divider is shown.
- Platform tags (`android` / `cli` / `pc`) remain as **per‑row tags** and as **filter chips** in
  Library (after the status chips). They are *not* the divider label.
- Selection / Update all operate across all segments (eligibility is per package); progress is
  shown on the row regardless of segment.

### 5.1 Add a device before it is reachable

**Current build:** Sources and Settings open the same **Devices** page. The page remains reachable
while Sources is loading or unavailable. Only a native local Getter can manage pairings and addresses.
Product pairing is not available.
An ordinary add reports that limitation without saving or inferring that the device is offline.
**Save for later** saves just the address without connecting, like Getter CLI `peer add <host:port> --force`.
The pending device stays visible for editing or removal. It does not supply packages or accept actions.
Import existing RPC entries automatically as pending seeds, without importing tokens or trust.

**Settings → Default pairing permissions** sets the initial choices for future pairings.
All four start checked. Saving no selections must keep them all unchecked. **Save for later**
skips identity and permission review. A preset never changes an existing grant.

**Outgoing review:** Send the address to Getter first. Only a `pairing` result opens the review.
Show the address, peer UUID, local and peer SHA-256 fingerprints and editable permissions together.
Require the user to check both fingerprints before enabling **Confirm pairing**. Cancel returns to
the address form and sends no permission selection. Matching records skip review. A changed key for
a known UUID stops pairing. The production transport is still off.

**Different pairing records:** Show the warning on both devices. Each operator must check the
fingerprints again. Start with the choices returned by Getter, including an empty selection.
Cancelling a recheck does not remove the existing grant.

**Incoming review (controlled Linux core):** Show the same local fingerprint and permission dialog
without waiting for task activity or opening Devices. Require an explicit check for each new review.
Cancel submits only the local review ID. On expiry, withdrawal, replacement or disconnection, remove
only that review dialog. Do not send a decision on the user's behalf. Never retry an unconfirmed answer.

**Stored pairings:** After first confirmation or a verified reconnect, reload the local device list once.
Show one row per paired UUID with **Paired · Connection unknown**. Show each manual address with its
own edit and remove actions. Removing an address keeps the pairing. A passive peer can have no address.
Do not create a connected endpoint from a stored record. If the read fails, keep the previous list and
show the load error without asking for confirmation again.

**Unpair:** Offer this separately from removing a manual address, including on peers without addresses.
Show the reviewed UUID, fingerprint and affected addresses. Explain that local access and the inventory
subscription end. Remove addresses by default. Offer an unchecked option to keep them as pending devices
only when addresses exist. Cancel or dismiss without writing. Never retry a stale confirmation.

**Device permissions:** Show one action per paired device in Sources and Settings, even without an address.
Pending addresses have no permission editor. Each opening reads the current grant from local Getter.
Show the bound UUID, key fingerprint and editable permissions. Saving an empty selection revokes all
access but keeps the pairing. Cancel makes no change. Do not initiate contact or edit pairing defaults.
If the save fails or the reply does not match, disable submission and ask the user to reopen the editor.
Never replay the selection with a new `base_hash`.

**Android review:** **Scan QR code** opens the bundled offline scanner only on request. If camera
access is unavailable, compare both fingerprints manually. A match checks the other device’s public
fingerprint only. Check this device’s fingerprint on the other device, then confirm the selected
permissions. A mismatch is a warning, not an invitation to pair. The CLI displays its own fingerprint
as a QR code and both fingerprints as text. It never scans.

**Planned, after secure sessions are enabled:** Add starts pairing. If the device is offline,
show an error and offer **Save for later** without saving automatically.
While Getter runs, it retries known offline nodes every 30 seconds. When a pending node becomes
reachable, start pairing automatically and ask for confirmation.
Neither contact nor a matching UUID grants permission. See the [peer plan](../../docs/implementation/getter-peer-rpc-plan.md#41-一条连接两端都能请求) for implementation gates.

## 6. Getter API needs (proposed, app side)

See `lib/data/proposed_getter_api.dart`. Needed from getter for the full experience:
- **Package facts**: new install permissions (permission deltas), whether the source needs
  the network permission (`allow_free_network`), platform tag.
- Pin policy (pinned version).
- Package insight (release notes, sources, security advisories), provider catalog, package
  input resolver, tracked‑package policy writer.

**Remote hosts:** Getter owns seed storage, pairing and the authorization decision. Do not expose
the generic RPC dispatcher to peers. Flutter renders the local Getter's device and inventory views.

## 7. Screenshots

| File | Content |
| --- | --- |
| `01-phone-updates-light-en.png` | Updates, phone, light |
| `02-phone-updates-dark-zh.png` | Updates, phone, dark, Chinese |
| `03-phone-update-all-progress-light-en.png` | Update all running: gray auto‑checks + progress |
| `04-phone-manual-selection-light-en.png` | Manual selection incl. needs‑permissions rows, Update (3) |
| `05-phone-updates-devices-light-zh.png` | Multiple device segments (Pixel 8, xz-desktop), Chinese |
| `06-phone-updates-devices-dark-en.png` | Multiple device segments, dark |
| `07-desktop-updates-devices-light-en.png` | Desktop rail + device segments |
| `08-phone-library-devices-light-en.png` | Library segmented by device, platform chips |
| `09-phone-sources-devices-light-zh.png` | Sources: Devices section + Add device |
| `11-phone-detail-light-en.png` | Package detail |
| `12-tablet-updates-light-en.png` | Tablet |
| `14-phone-updates-devices-scrolled-light-en.png` | Updates scrolled to the end: bottom padding clears the FAB |
| `15-phone-library-devices-scrolled-light-en.png` | Library scrolled to the end: xz-desktop segment clears the FAB |
| `16-phone-update-all-checking-light-en.png` | Update all, initial request phase: indeterminate ring |
| `00-overview.png` | Composite |

## 8. Follow-up fixes

- **FAB overlap:** Updates and Library lists get bottom padding = extended FAB height (56) + FAB
  margin (16) + gap (16) + bottom safe-area inset (`listBottomPaddingForFab`), so the last rows
  and device dividers can scroll clear of the "Add app" FAB. Wider windows (FAB in the rail)
  use 32 + safe area.
- **Overview card with remote devices:** the title becomes "N updates available · M devices" and
  one line per connected endpoint (local first) shows "<device> · K updates available". With a
  single device the card is unchanged.
- **Row progress ring:** the ring is indeterminate only during the initial data request (no
  progress known). Once progress data arrives it switches to a determinate circular indicator in
  the same position and size (animated, 300 ms). The linear progress bar was removed from rows.
  A small "%" is shown to the left of the ring in a fixed-width slot so the ring does not move.

## 9. Page layout

Shared pieces live in `lib/shared/page_layout.dart` and `lib/shared/widgets.dart`. Use them for
new pages instead of page-specific padding and cards.

- **One column per page.** Lists use a centered column of at most 840, forms and settings 720.
  `PageAppBar` and `SliverPageAppBar` place the title and actions on the same edges as that
  column, so the title and content line up at every width.
- **Grouped rows.** Related rows share one `GroupedCard` with inset dividers. Lists that can be
  long use `GroupedListItem`, which looks the same and builds rows lazily.
- **One notice style.** Prompts, warnings and errors that need a decision use `NoticeCard`, with
  at most one main action.
- **Titles are not repeated.** Body content does not restate the page title. The package detail
  page has the app name in its title bar only. The Library detail pane has no title bar, so its
  header shows the name.
- **One permission prompt.** Package detail shows one notice for missing permissions, whether
  they were known up front or came from a failed check. Authorize opens the ADR-0015
  confirmation sheet and clears the earlier check error.
- **Plain wording.** Visible text does not contain raw permission ids, file paths or error codes
  unless the user opens details.
