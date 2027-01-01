# Settings review 2026-12-31: inventory

A follow-up to the review of 2026-12-30, run by `/dev-copilot:wow-pre-release` because the code changed after that
inventory. Only what the changed files can affect was read again.

- **Addon:** 2.2.0, branch `feat/2026-12-30-pre-release`
- **Standard:** v2.153.1
- **Library:** LibKa0s v1.151.0, as vendored under `libs/LibKa0s/` (a local tag, not pushed yet)
- **Clients:** Retail and WoW Forever
- **Follows:** `docs/settings/2026-12-30/`, read at `ec51f02`. Every row, tab and element not named below stands as it lists it
- **Asked for by players:** not read again; the bundle it follows read the open issues the day before

## What changed since

From the 2026-12-30 inventory to `0916295`, the last commit before this step:

| Change | Commit | Does it touch the panel? |
|---|---|---|
| LibKa0s v1.151.0: save boxes, and unsaved text dropped with its profile | `fe45fa1` | No. No row here is a text box, so no row draws a save box |
| General > Window: the three fade rows read the library's own tooltips | `3844f2f` | Words only, below |
| Window titles read *Combat Trail*, a middle dot and the view | `24b504f` | No row. *Show title* still governs the same three windows |
| The timeline's help and zoom marks come from the shared icon catalog | `0916295` | No. The fixed stroke size is gone and nothing new is fixed |
| Three frame-level offsets got names | `12347e0` | No. Their values did not change |
| Seed lists re-validated | `55ff1af` | No |

This step's own work, SET-1 to SET-3, built the rulings of 2026-12-30 and is not a finding here.

## Rows read again

| Section | Path | Label | Tooltip now |
|---|---|---|---|
| none | `general.fade` | Fade windows and displays | the library's, with its default line |
| none | `general.fadeIn` | Fade-in duration (s) | the library's, with its default line |
| none | `general.fadeOut` | Fade-out duration (s) | the library's, with its default line |

Two rows a lane are new, from SET-1:

| Section | Path | Type | Label | Default | min / max / step | Flags |
|---|---|---|---|---|---|---|
| Now line | `lanes.<lane>.nowWidth` | number | Now line width (px) | 2 | 1 / 6 / 1 | disabledIf *Show now line* is off |
| Glow | `lanes.<lane>.glowSize` | number | Glow thickness (px) | 2 | 1 / 6 / 1 | disabledIf *Glow long cooldowns* is off |

## Density

Drawn rows on the whole panel, both lanes counted: Retail 364 before and 368 now, WoW Forever 337 before and 341 now.
Lanes > Icons has 19 rows a lane (18 before) and Lanes > Ticks and labels 23 (22 before). Their *Glow* section has 6
rows and *Now line* 5, under the limit of 12. Every other tab has the rows it had.

## Baseline

At `0916295`, before this step's work, and at the end of SET-3:

| Run | Before | After |
|---|---|---|
| Retail, `lua tests/run.lua` | 2098 passed, 0 failed, 1 skipped | 2138 passed, 0 failed, 1 skipped |
| WoW Forever, the same | 2088 passed, 0 failed, 1 skipped | 2128 passed, 0 failed, 1 skipped |
| Bounded `luacheck .` | 0 / 0 in 236 files | 0 / 0 in 238 files |
