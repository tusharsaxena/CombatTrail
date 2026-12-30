# 03: Evidence, Ka0s Combat Trail

Audited on 2026-12-30 against the Ka0s WoW Addon Standard **v2.153.1** (sibling checkout `../WowAddonStandards` at `2a41941c8c3a2b9353ee26bb52b428234448a5c8`). Every citation was read again from the tree at `825d71b` when this file was written, and the text beside it is quoted from that line.

## Commands run

Every run went through `~/.claude/dev-copilot/bin/ka0s-bounded`, from the repo root.

| Check | Command | Result | Scope |
|---|---|---|---|
| Harness, Retail | `lua tests/run.lua` | 2087 passed, 0 failed, 1 skipped, 2088 total | every declared suite |
| Harness, Forever | `KA0S_KIT_CLIENT=forever lua tests/run.lua` | 2077 passed, 0 failed, 1 skipped, 2078 total | every declared suite |
| Lint | `luacheck .` | 0 warnings / 0 errors in 236 files | `.luacheckrc` leaves out `libs/`, `tests/_kit/` and frozen docs |
| Complexity | `bash tests/_kit/run-automated-tests.sh --suite complexity --no-bundle` | 0 warnings, max CCN 15, 73517 NLOC, 8742 functions | sighted, no crashed files reported |
| Perf | `lua tests/perf.lua` | exit 0, `budget: 55 checks, 0 over (factor 2)` | Retail |
| Seeds | `python3 -m pytest -q -p no:cacheprovider tools/seeds` | 37 passed | `tools/seeds` |

The one skipped case is the same on both clients: the diagnostics contract's opt-out arm, which this addon
does not use.

**Complexity drift since `20261226-112235`:** NLOC 72972 to 73517, functions 8677 to 8742, max CCN still 15.
The band holds the same 14 files; `modules/Results.lua` fell from 1292 to 1284 lines,
`modules/Results_Insights.lua` rose from 1144 to 1173, `modules/Style.lua` from 1008 to 1014 and
`locales/enUS.lua` from 1455 to 1456. The record is 38 commits behind HEAD, as expected between releases.

## Censuses

| Question | Command | Answer |
|---|---|---|
| Authored Lua files | `git ls-files '*.lua' \| grep -vE '^(libs/\|tests/_kit/)' \| wc -l` | 236 (tests and tools in, vendored code out) |
| Files over 1500 lines | the same list through `wc -l` | 0 |
| Files of 1000 to 1500 lines | the same list through `wc -l` | 14 |
| Files off the line-ending pin | the byte-count check of line-endings-§7 over all of `git ls-files -z` | 0 (vendored files in) |
| `differ` lines, ship folder at v1.150.0 | `diff -r <tag>/LibKa0s libs/LibKa0s` | 0; the only lines are undeclared icons and sounds and the Forever files (`LibKa0s forever: no.`) |
| Test kit at v1.150.0 | `diff -r <tag>/testkit tests/_kit` | empty |
| Provenance line | `grep -n 'Bundles \[LibKa0s\]' CLAUDE.md README.md` | one hit, in `CLAUDE.md` |

## The disabled probe

A scratch script outside the repo loads `tests/run.lua`'s own instance builder and mocks, opens the HUD,
the Results window, the Race window and both lanes, starts combat, then writes `general.enabled` false
through `NS.SetByPath`. The figures, condensed from two runs:

```
Hud false / Results false / RaceWindow false        (each window's frame:IsShown())
timers 0  regs 0
lane on player true / lane on pet true
lane off player false / lane off pet false
shown frames with OnUpdate 0
```

Nine frames stay shown in the mock. Each is unparented, 0 by 0 and unnamed: event carriers and measurers,
which draw nothing.

A second probe loaded the addon with no library files: `NS.Skin.BarBorder` answered, and showing the HUD,
the lanes and the Results window and starting test mode raised nothing.

## CT-01

- `tests/test_disabled.lua:78`

  ```
  test("disabled 1: enabled, the addon registers something and shows something", function()
  ```
- `tests/test_disabled.lua:103`

  ```
  test("disabled 4: no timer, ticker or OnUpdate is left armed, and none re-arms", function()
  ```
- `tests/test_disabled.lua:110`

  ```
  assertEqual(#M.__timers(), 0, "still armed after the stand-down")
  ```
- `tests/test_disabled.lua:116`

  ```
  test("disabled 5: every window that was shown is hidden, refused at the source", function()
  ```
- `tests/test_disabled.lua:122`

  ```
  assertFalse(NS.Hud.IsShown(), "the HUD still decides to show")
  ```
- `tests/test_disabled.lua:125`

  ```
  assertTrue(hud ~= nil)
  ```

The word `OnUpdate` occurs in the file once, in the step 4 title. No case names the lanes' frames, the Race
window or the detached Combat Sequence. Other suites check some of them one at a time
(`tests/test_lane_visibility.lua`, `tests/test_race_window.lua`).

## CT-03

- `core/SkinSetup.lua:615`

  ```
  -- raises. The list is LibKa0s-Skin-1.0's VOCAB, copied by hand. No suite holds it to the live
  ```
- `tests/test_surface_parity.lua:103`

  ```
  test("parity: the Core seam carries every member this addon reads", function()
  ```

`grep -rnoE 'LibKa0s-[A-Za-z]+-1\.0"' core modules settings defaults` (tests and libs out) names 21 adopted
modules. `grep -n 'test("' tests/test_surface_parity.lua` lists 15 cases over the other 15 modules, none for Skin, Schema, Compat,
Charts, Stepper or Tooltip.

## CT-09

- `modules/Hud_Chart.lua:660`

  ```
  p.over:SetFrameLevel((p.bar:GetFrameLevel() or 0) + 2)
  ```
- `modules/Results_RaceDetail.lua:284`

  ```
  x.marks:SetFrameLevel((x.strip:GetFrameLevel() or 0) + 2)
  ```
- `modules/Results_Table.lua:632`

  ```
  g:SetFrameLevel((b:GetFrameLevel() or 0) + 2)
  ```

`git grep -n 'SetFrameLevel(' -- core modules settings` lists every call; these three are the ones with a
bare number. `modules/LaneRender.lua` orders icons inside the named `ICON_BAND` and complies.

## CT-12

- `docs/automated-tests/RESULTS.md:168`

  ```
  | 1000–1500 (on notice) | `locales/enUS.lua` | 1455 | accepted: a flat string table, one key per line, not tangle. Carried forward at the 2.2.0 release run, the third release run to accept it (2.0.0, 2.1.0, 2.2.0): owed a fix or a tracked deviation ID (anti-pattern #53). |
  ```

`grep -c 'the third release run to accept it' docs/automated-tests/RESULTS.md` prints 11. The rows are
`locales/enUS.lua`, `modules/RaceWindow_States.lua`, `modules/Results_Fights.lua`,
`modules/Results_Insights.lua`, `modules/Results_Table.lua`, `modules/Results_Timeline.lua`,
`modules/Style.lua`, `tests/test_combat_log.lua`, `tests/test_race.lua`, `tests/test_race_window.lua` and
`tests/test_results_table.lua`.

## CT-20

- `modules/Results.lua:221`

  ```
  f.title:SetText(L["Combat Trail \226\128\148 Results"])
  ```
- `modules/RaceWindow.lua:297`

  ```
  f.title:SetText(L["Race"])
  ```
- `modules/Results_Compare.lua:403`

  ```
  f.title:SetText(L["Compare"])
  ```
- `modules/Results_Gear.lua:338`

  ```
  f.title:SetText(L["Gear view"])
  ```
- `modules/Results_Timeline.lua:145`

  ```
  f.title:SetText(L["Ability timeline"])
  ```

(`\226\128\148` is the long dash.) The detached Combat Sequence already has the asked form:

- `modules/LogWindow.lua:254`

  ```
  f.title:SetText(L["Combat Trail \194\183 Combat Sequence"])
  ```

The one title case covers the library's windows only:

- `tests/test_load.lua:467`

  ```
  test("load: the debug console and perf panel titles read the plain name, without Ka0s", function()
  ```

## CT-21

- `settings/General.lua:170`

  ```
  FADE_TIP = NS.Compat.ForClient({ "retail" })
  ```
- `settings/General.lua:174`

  ```
  FADE_IN_TIP = L["How long a window or a lane takes to fade in, in seconds. 0 shows it at once."],
  ```
- `settings/General.lua:176`

  ```
  FADE_OUT_TIP = L["How long a window or a lane takes to fade out, in seconds. 0 hides it at once."],
  ```
- `settings/General.lua:153`

  ```
  -- three rows (Options FadeRows) under `general.`, in this addon's words; registered here, so the tab
  ```

The library's words:

- `libs/LibKa0s/OptionsWindowTab.lua:51`

  ```
  FADE_TIP     = "Fade this addon's windows and displays in when they open and out when they close, " ..
  ```
- `libs/LibKa0s/OptionsWindowTab.lua:54`

  ```
  FADE_IN_TIP  = "How long a window or display takes to fade in, in seconds. 0 shows it at once.",
  ```
- `libs/LibKa0s/OptionsWindowTab.lua:56`

  ```
  FADE_OUT_TIP = "How long a window or display takes to fade out, in seconds. 0 hides it at once.",
  ```

## CT-22

- `tests/perf.lua:532`

  ```
  B:transition("resultsFold", function() R.SetFolded(true) end,
  ```
- `tests/perf.lua:563`

  ```
  B:open("hudShow", function() NS.Hud.Show() end, { ceilings = ceil("hudShow") })
  ```
- `tests/perf.lua:570`

  ```
  B:open("logWindowOpen", function() click(NS.HudLog.__ui().detach) end, { ceilings = ceil("logWindowOpen") })
  ```
- `tests/perf.lua:579`

  ```
  B:open("raceWindowOpen", function() NS.RaceWindow.Show() end, { ceilings = ceil("raceWindowOpen") })
  ```
- `tests/perf.lua:541`

  ```
  B:open("timelineOpen", function() NS.ResultsTimeline.Open(pane) end, { ceilings = ceil("timelineOpen") })
  ```
- `tests/perf.lua:702`

  ```
  B:transition("testModeStart", function() P.Start({ mode = "test" }) end, {
  ```

`grep -nE 'Fold|ZoomBy|P\.Stop|Sim\.Stop' tests/perf.lua` shows no budget check over a fold of another window, a
zoom or a mode's end.

## CT-23

- `modules/Results_Timeline.lua:287`

  ```
  ui.zoomIn = strokes(control(nil, "+", L["Zoom in (or Ctrl+mouse wheel up)"], function() Timeline.ZoomBy(1) end), true)
  ```
- `modules/Results_Timeline.lua:289`

  ```
  ui.zoomOut = strokes(control(nil, "-", L["Zoom out (or Ctrl+mouse wheel down)"], function() Timeline.ZoomBy(-1) end))
  ```
- `modules/Results_Timeline.lua:277`

  ```
  ui.help = control(nil, "?", nil, function() end, helpTip)
  ```
- `modules/Results_Timeline.lua:239`

  ```
  local function strokes(b, plus)
  ```

The catalog's names:

- `libs/LibKa0s/Media.lua:136`

  ```
  "wrench", "terminal", "monitor", "video", "aperture", "zoom-in", "zoom-out",
  ```
- `libs/LibKa0s/Media.lua:107`

  ```
  "info", "warning", "help", "ban", "bug",
  ```

The declaration, with none of the three:

- `CLAUDE.md:66`

  ```
  LibKa0s icons: chart, chevron-down, chevron-left, chevron-right, chevron-up, clear, close, confirm, copy, expand, eye, flag, info, lock, minimise, move, ph:check, ph:flag, ph:ghost, ph:list-bullets, ph:paw-print, ph:skull, ph:trophy, ph:x, reset, settings, sort-down, sort-up, unlock, volume-high.
  ```
