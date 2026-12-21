Delta: LibKa0s v1.135.0 -> v1.137.0

# 01 Delta

Written before the copy, in run `feat/2026-12-19-perf-loads-windows`, item `PL-RV-CombatTrail`
(Ka0sAddonsCommonTasks `docs/2026-12-19-PERF_LOADS_WINDOWS/M4_REVENDOR_STEP.md`). The new tag is the
local tag v1.137.0, `git -C ../LibKa0s rev-parse v1.137.0^{commit}` = `3a37d229cd90d22dea42d27884e245433d6ee04a`.

## Base (3a, 3b)

- `grep -n '[Bb]undles' CLAUDE.md` -> `Bundles [LibKa0s](...) v1.135.0 (MIT).`
- `git log -1 --format=%H -- libs/LibKa0s tests/_kit`, then that commit's CLAUDE.md -> v1.135.0. They agree.
- `diff -rq` of `git -C ../LibKa0s archive v1.135.0` against both payloads: the kit matches; the library
  differs only in the `media/icons` and `media/sounds` files pruned away. The minors are v1.135.0's.
- Step 0 for this addon: newest single-tag bundle `2026-12-16-v1.135.0` states base v1.134.0; the
  provenance before re-vendor commit `82a4947` was v1.134.0. ok. No base correction owed.
- 3h: `vendored.txt` minus `recorded.txt` is empty. No span bundle owed.
- Range: `git -C ../LibKa0s log --oneline v1.135.0..v1.137.0` = 41 commits (covers v1.136.0, which this
  addon never vendored); `git diff --stat v1.135.0 v1.137.0 -- LibKa0s testkit` = 33 files, +5520 / -417.

## Per-file minors (3c), only the files that moved

| File | old | new |
|---|---|---|
| Stepper.lua | (new) | 1 |
| ForeverDB.lua | 6 | 8 |
| ForeverDBCreatures.lua | (new) | 2 |
| ForeverDBLoad.lua | (new) | 1 |
| VerdictScore.lua | 1 | 3 |
| VerdictGear.lua | 2 | 4 |
| FeedPreview.lua | 3 | 4 |
| Skin.lua | 19 | 20 |
| Widgets.lua | 33 | 34 |
| WidgetsSearchBox.lua | (new) | 1 |
| WidgetsLoading.lua | (new) | 1 |
| WidgetsVirtualList.lua | (new) | 1 |
| DebugLog.lua | 25 | 26 |
| DebugLogDiagnostics.lua | 17 | 18 |
| DebugLogTiming.lua | (new) | 1 |
| Options.lua | 41 | 42 |
| OptionsTabbed.lua | 3 | 4 |
| OptionsScroll.lua | 13 | 14 |
| OptionsSkinPicker.lua | 14 | 15 |
| OptionsSkinPickerQueue.lua | 3 | 4 |
| OptionsMedia.lua | 5 | 6 |
| IconBrowserSources.lua | 1 | 2 |
| IconBrowser.lua | 5 | 6 |

No file is behind the tag in a way the copy does not fix; no cross-major skew; no `NEEDS_*` floor rises.
One new major, `LibKa0s-Stepper-1.0`.

## Diffs (3d)

Content diff (`diff -rq --strip-trailing-cr`) against the v1.137.0 extract: the files above differ, six
library files and four kit files are only in the extract (`Stepper.lua`, `ForeverDBCreatures.lua`,
`ForeverDBLoad.lua`, `WidgetsSearchBox.lua`, `WidgetsLoading.lua`, `WidgetsVirtualList.lua`,
`DebugLogTiming.lua`; kit `foreverdb_loads.lua`, `perf_budget.lua`, `test_foreverdb_loads.lua`), and the
undeclared icons and sounds are only in the extract (the declaration working). Nothing is only in the
addon: no upstream removal to delete.

## Kit (3f)

`Kit.VERSION` 76 -> 78. Both payloads move together in one commit.

## Consumption (3e)

Lookups outside `libs/` and `tests/`: Bus, Callout (2), Charts, Compat, Core, DebugLog, Env, Launcher,
Lifecycle, Media (2), Options, Perf, Pool, Schema, Sim, Skin (2), Slash (2), Toast, Tooltip (2), Widgets.
Moved and consumed: Widgets, DebugLog, Options, Skin. Not consumed: ForeverDB, Verdict, Feed, IconBrowser,
Stepper (new).

## Contract changes (3g) and blockers

Read from the tag's `CHANGELOG.md` *What a consumer owes* lines for v1.136.0 and v1.137.0.

- `W.SearchBox` debounces `onChange` (0.15 s): `grep -rn SearchBox` outside libs/_kit finds no use in
  this addon. Not a blocker.
- `Skin:Repaint` paints only shown frames: no suite here calls `PaintPending`; the gate decides whether a
  suite reads a hidden frame's paint after a switch. Not a blocker unless the gate goes red.
- Options 42 (`ViewSwitch`, `ForgetTabs`): this addon's stub-parity cases (`tests/test_surface_parity.lua`)
  check lifecycle, bus and Callout, not Options. Not a blocker.
- ForeverDB scheduler / `__Attach*`: `grep -rn '__Attach'` finds none; ForeverDB is not consumed.
- **Required at the re-vendor (kit, revision 78):** `{ name = "test_foreverdb_loads", dir = "tests/_kit/" }`
  in `tests/run.lua`'s suite list, else the kit's suite inventory goes red. Fixed in the re-vendor commit.

**Blockers:** the suite-list row above only.

## Icon declaration (3i)

`grep -n 'LibKa0s icons:' CLAUDE.md` -> the next non-blank line under the provenance line (30 names),
followed by the `LibKa0s sounds:` line. Kept unchanged: the new search box's clear mark draws `close`,
already declared, and this addon builds no search box. No provenance split needed. Hand lists have
drifted before; the owner's in-client smoke is the backstop.

## Whole-folder icon tests (3j)

`tests/test_hud_race_button.lua:264` and `tests/test_log_window.lua:94` open declared names only;
`tests/prose_waivers.lua:17` is a comment. No blocker.

## Dead stub mirrors

`grep -rn __releaseChrome` outside libs/_kit: none.
