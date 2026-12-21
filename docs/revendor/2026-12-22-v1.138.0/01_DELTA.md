Delta: LibKa0s v1.137.0 -> v1.138.0

# 01 Delta

Written before the copy, in run `feat/2026-12-21-is-redesign-lk140`, item `IR-RV-CombatTrail`
(Ka0sAddonsCommonTasks `docs/2026-12-21-IS_REDESIGN_LK140/04_EXECUTION_PLAN.md`, M3). The new tag is the
local tag v1.138.0, `git -C ../LibKa0s rev-parse v1.138.0^{commit}` = `7ad5fbc118979794156a48e0ba8193b59276173d`.

## Base (3a, 3b)

- `grep -n '[Bb]undles' CLAUDE.md` -> `Bundles [LibKa0s](...) v1.137.0 (MIT).`
- `git log -1 --format=%H -- libs/LibKa0s tests/_kit` = `35cb74b`; its CLAUDE.md names v1.137.0. They agree.
- `diff -rq --strip-trailing-cr` of `git -C ../LibKa0s archive v1.137.0 LibKa0s testkit` against both
  payloads: the kit matches; the library differs only in the `media/icons` and `media/sounds` files
  pruned away. The minors are v1.137.0's.
- Step 0 for this addon: newest single-tag bundle `2026-12-20-v1.137.0` states base v1.135.0; the
  provenance before re-vendor commit `35cb74b` was v1.135.0. ok. No base correction owed.
- 3h: `vendored.txt` minus `recorded.txt` is empty. No span bundle owed.
- Range: `git -C ../LibKa0s log --oneline v1.137.0..v1.138.0` = 22 commits;
  `git diff --stat v1.137.0 v1.138.0 -- LibKa0s testkit` = 42 files, +4992 / -1255.

## Per-file minors (3c), only the files that moved

Files from the tag's `LibKa0s.xml` and `LibKa0sForever.xml`, constant by the spec's grep.

| File | old | new |
|---|---|---|
| CoreIcon.lua | (new) | 1 |
| TooltipBlock.lua | 3 | 4 |
| TooltipBlockRoles.lua | (new) | 1 |
| FeedModel.lua | 8 | 9 |
| FeedRow.lua | 8 | 9 |
| WaypointArrowProvider.lua | (new) | 1 |
| SkinPaintExtras.lua | 19 | 20 |
| SkinPaintTitle.lua | (new) | 1 |
| SkinPaintControls.lua | 21 | 22 |
| SkinEUI.lua | 5 | 6 |
| Widgets.lua | 34 | 35 |
| WidgetsReorder.lua | 7 | 8 |
| WidgetsAutocomplete.lua | 8 | 9 |
| WidgetsHeader.lua | 7 | 8 |
| WidgetsReorderPool.lua | (new) | 1 |
| WidgetsVirtualBand.lua | (new) | 1 |
| Export.lua | 1 | 2 |
| ExportWindow.lua | 2 | 3 |
| DebugLog.lua | 26 | 27 |
| DebugLogDiagnostics.lua | 18 | 19 |
| Options.lua | 42 | 43 |
| OptionsFlow.lua | 4 | 5 |
| OptionsIdSuggest.lua | 2 | 3 |
| OptionsIdList.lua | 9 | 10 |
| OptionsTabbed.lua | 4 | 5 |
| OptionsScroll.lua | 14 | 15 |
| OptionsNav.lua | 7 | 8 |
| OptionsIconChooser.lua | 2 | 3 |
| IconBrowserWindow.lua | 3 | 4 |
| ForeverDB.lua (pruned, see below) | 8 | 10 |
| ForeverDBCreatures.lua (pruned) | 2 | 3 |
| ForeverDBLoad.lua (pruned) | 1 | 2 |
| Recipes.lua (pruned) | 2 | 3 |
| RecipesForever.lua (pruned) | 1 | 2 |

No file is behind the tag in a way the copy does not fix; no cross-major skew; no major is new and no
`NEEDS_*` floor rises.

## Diffs (3d)

Content diff against the v1.138.0 extract before the copy: the files above differ, the six new files
are only in the extract, and the undeclared icons and sounds are only in the extract (the declaration
working). Nothing is only in the addon: no upstream removal to delete.

## Kit revision (3f)

`grep -n 'Kit.VERSION'`: addon 78, tag 81. Both payloads move together in one commit (the pairing rule).

## Consumption map (3e)

`grep -rnoE 'LibStub\("LibKa0s-[A-Za-z]+-1\.0", true\)' --exclude-dir=libs --exclude-dir=tests`: Bus,
Callout, Charts, Compat, Core, DebugLog, Env, Launcher, Lifecycle, Media, Options, Perf, Pool, Schema,
Sim, Skin, Slash, Stepper, Toast, Tooltip, Widgets. The addon looks up neither
`LibKa0s-ForeverDB-1.0` nor `LibKa0s-Recipes-1.0` (its only ForeverDB mention, in `tests/run.lua` and
`tests/perf.lua`, is a soft `LibStub(..., true)` frame check that is nil-safe).

## The Forever declaration (LibKa0s#153, kit revision 80)

New in v1.138.0: the six WoW Forever data files (`ForeverDB.lua`, `ForeverDBCreatures.lua`,
`ForeverDBLoad.lua`, `Recipes.lua`, `RecipesForever.lua`, `GatherNodes.lua`) leave `LibKa0s.xml` for a
second aggregate, `LibKa0sForever.xml`. This addon reads neither major, so it declares
`LibKa0s forever: no.` (decided by the run's plan, `04_EXECUTION_PLAN.md` M3: `no` everywhere but
TradeCraft and Item Search). The copy is pruned of `LibKa0sForever.xml` and every file it lists; the
TOC lists only `libs\LibKa0s\LibKa0s.xml` and does not list `LibKa0sForever.xml`. The installed
plugin (2.31.2) predates the rule (plugin 2.32.0), so the prune is applied by hand from the tag's
`LibKa0sForever.xml` list, and `tests/test_vendor_sync.lua` (kit revision 80) is the check.

## Contract delta (3g)

Majors that moved and that this addon consumes: Core (new CoreIcon file), Skin, Widgets, DebugLog,
Options. Read from the tag's `CHANGELOG.md` v1.138.0 block, *What a consumer owes*:

- Skin, SkinPaintControls 22: `S.IconBorder`'s default zoom is `ICON_CROP` 0.08 (was 0.07; it only
  tightens). The addon calls `S.IconBorder` (`modules/Style.lua:737`, `:765`, `:776`,
  `modules/Hud_Chart.lua:503`); the change is visual, by ruling R10, not a blocker.
- Options 43 (#160 kept bodies): a suite that reads every row of a first visit in the same call drains
  the frames first, and a suite counting widgets a rail click builds now sees none.
- DebugLog 27 / kit 81: a suite reading the console straight after a long stepped diagnostics report
  drains first (this addon does not set `stepReports`).
- Widgets 35 / WidgetsReorder 8: `IsDragging()` documented; nothing in code at the re-vendor.

No host-supplied member's call site moved (`grep -rn '__Attach'` outside libs: none). **Blockers:** none
found before the copy; any suite the gate turns red is listed in `05_SUMMARY.md` with its fix.

## Icon declaration (3i) and whole-folder icon tests (3j)

`LibKa0s icons:` kept unchanged (the line under the provenance line). `grep -rn "media/icons" tests`:
`tests/test_hud_race_button.lua:264` and `tests/test_log_window.lua:94` open declared names only, not
the whole catalog; nothing to narrow. `LibKa0s sounds:` kept unchanged.
