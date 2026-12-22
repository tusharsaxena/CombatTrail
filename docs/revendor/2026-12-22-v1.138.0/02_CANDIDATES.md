# 02 Candidates

Sources: the tag's `CHANGELOG.md` v1.138.0 block (*What a consumer owes* / *To adopt* per item) and the
`docs/api/` documents it links, read against this addon's consumption map (`01_DELTA.md`, 3e). The run's
plan (Ka0sAddonsCommonTasks `docs/2026-12-21-IS_REDESIGN_LK140/04_EXECUTION_PLAN.md`, M3) pre-decides the
adoptions, so nothing is interviewed (`03_DECISIONS.md`).

## A. Delivered on the re-vendor alone

- **Header title bounding** (SkinPaintTitle minor 1, LibKa0s#140): a centered header title stays centered
  while it fits, else slides left and ends in an ellipsis, re-laid on a bar resize. Reaches every
  `S.Header`/`S.TitleBar` the addon draws. It costs the Results window's fold a re-lay (perf ceilings
  re-pinned, `05_SUMMARY.md`).
- **`S.IconBorder` default zoom 0.08** (SkinPaintControls minor 22, R10): the addon's `S.IconBorder` calls
  without a `zoom` (`modules/Style.lua:737`, `:765`, `modules/Hud_Chart.lua:503`) crop at 0.08.
- **Options kept bodies** (Options 43, #160): rail, section, profile and skin switches keep built bodies.
- **Kit revisions 79-81**: mask-texture mocks, the Forever declaration in `vendor_sync`, the diagnostics
  contract's drain.

## B. Host change required

| Candidate | Evidence | Files here | Recommendation | Blast radius |
|---|---|---|---|---|
| Icon crop API (`Core.CropIcon`, `Core.SetIcon`, `W.IconText`, `Core.IconFloor`) | CHANGELOG v1.138.0, CoreIcon minor 1, *To adopt* (R18) | `modules/Style.lua:742-776` (own 0.07-plus crop), `modules/RaceWindow_Best.lua:85` and `modules/Results_Usage.lua:271` (`5:59` markup) | adopt | replaces host crop code |
| `ReorderPool` / `IsDragging()` (#161) | CHANGELOG v1.138.0, WidgetsReorderPool minor 1 | the `.dragging` test the plan names | adopt | replaces a read |
| `Skin:RelayTitle` after a header title's text changes | CHANGELOG v1.138.0, SkinPaintTitle *To adopt* | any header title set after `S.Header` | check in the run | additive |

## C. Whole-module adoption

- `LibKa0s-ForeverDB-1.0`, `LibKa0s-Recipes-1.0`: not consumed; the copy carries neither
  (`LibKa0s forever: no.`). Nothing new changes the premise.
- `LibKa0s-TooltipBlock-1.0` roles (#142), `WaypointArrowProvider` (#141), `W.VirtualBand` (#162),
  `Export.Job` (#159): no surface here uses the majors they extend.
