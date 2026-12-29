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

- **Remote device management = the PC's getter exposes its existing JSON‑RPC (same methods)
  over the network, and the app connects to it as just another getter endpoint.**
  No special remote API is proposed.
- A **device** in the UI is `{display name, getter RPC endpoint}`, where the endpoint is
  local (in‑process / native bridge) or a remote URL. The display name comes from the
  endpoint/connection config on the app side.
- Updates and Library are **one list**, with **one segment per connected getter endpoint**.
  The local device comes first, then remote endpoints in the order they were added.
- Each segment starts with a **dashed divider whose centered label is the device name**:
  "┄┄ 📱 Pixel 8 · This device ┄┄", "┄┄ 🖥 xz-desktop ┄┄". With only the local endpoint no
  divider is shown.
- Platform tags (`android` / `cli` / `pc`) remain as **per‑row tags** and as **filter chips** in
  Library (after the status chips). They are *not* the divider label.
- Selection / Update all operate across all segments (eligibility is per package); progress is
  shown on the row regardless of segment.

### 5.1 Add device (mocked)

Sources and Settings contain a **Devices** section: list of endpoints (local + remotes) and an
**Add device** dialog with two fields, *Device name* and *Getter RPC URL*. Remote entries can be
removed. This is mocked: the remote entry reuses the local/demo adapter and does not dial.
Connection management is intentionally minimal.

## 6. Getter API needs (proposed, app side)

See `lib/data/proposed_getter_api.dart`. Needed from getter for the full experience:
- **Package facts**: new install permissions (permission deltas), whether the source needs
  the network permission (`allow_free_network`), platform tag.
- Pin policy (pinned version).
- Package insight (release notes, sources, security advisories), provider catalog, package
  input resolver, tracked‑package policy writer.

**Remote hosts:** no special remote API. Remote = existing getter RPC exposed over the network;
device name = endpoint/config. `DeviceCatalogSource`/`DeviceSummary` are app‑side models only.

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
  and device dividers can scroll clear of the "Add package" FAB. Wider windows (FAB in the rail)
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
