# 03: Evidence, Ka0s Combat Trail

Audited on 2026-12-31 against the Ka0s WoW Addon Standard **v2.153.1** (sibling checkout `../WowAddonStandards` at `2a41941c8c3a2b9353ee26bb52b428234448a5c8`). Every citation was checked by script against the tree at `b4cc93a` when this file was written.

## Commands run

From the repo root, each through `~/.claude/dev-copilot/bin/ka0s-bounded`.

| Check | Command | Result |
|---|---|---|
| Harness, Retail | `lua tests/run.lua --jobs 4` | 2141 passed, 0 failed, 1 skipped, 2142 total |
| Harness, Forever | `KA0S_KIT_CLIENT=forever lua tests/run.lua --jobs 4` | 2131 passed, 0 failed, 1 skipped, 2132 total |
| Lint | `luacheck .` | 0 warnings / 0 errors in 238 files |
| Seeds | `python3 -m pytest -q -p no:cacheprovider tools/seeds` | 37 passed |
| Complexity | `bash tests/_kit/run-automated-tests.sh --suite complexity --no-bundle` | pass, 0 warnings, 74378 NLOC, 8829 functions, max CCN 15 |
| Perf | `lua tests/perf.lua` | 64 checks. No count ceiling over. Time limits: see the next table |

The skipped case is the diagnostics contract's opt-out arm, which this addon does not use.

**Complexity drift since `20261226-112235`:** NLOC 72972 to 74378, functions 8677 to 8829, max CCN still 15, no
function warned. The band still holds 14 files (`Hud.lua` 1465, `RaceWindow.lua` 1365, `Results.lua` 1284,
`locales/enUS.lua` 1282). `git rev-list --count 9e9587d..HEAD` gives 65.

**Perf time limits.** The machine was busy (load 10 to 17 on 16 cores), so the suite was run again, in turn, on a
copy of this tree and on a copy of the `2.2.0-release` tag. ms against the doubled budget:

| Check | Limit | In the repo, 2 runs | This tree, 3 runs | 2.2.0, 3 runs |
|---|---|---|---|---|
| `insightsFilter` (500 fights) | 32 | 39.2, 37.9 | 43.2, 38.1, 31.1 | 30.3, 29.0, 30.0 |
| `testRaceSwitch` | 32 | 43.1, 35.6 | 33.1, 39.0, 28.4 | 32.9, 35.8, 31.3 |
| `testModeStart` | 32 | 34.0, 34.8 | 31.7, 28.5, 29.8 | 29.6, 30.2, 24.1 |
| `resultsFilter1000` | 32 | ok, 40.6 | 31.4, 32.2, 28.6 | 28.3, 35.4, 43.7 |

The third run of this tree, at the lowest load, exited 0. The rest of the over figures are spikes that the release
tree shows too, and `docs/performance.md` already describes such spikes. `insightsFilter` is the one that rose.

## Censuses

| Question | Command | Answer |
|---|---|---|
| Authored Lua files | `git ls-files '*.lua' \| grep -vE '^(libs/\|tests/_kit/)' \| wc -l` | 238 (tests and tools in, vendored code out) |
| Over 1500 lines, and 1000 to 1500 | the same list through `wc -l` | 0 and 14 |
| Off the line-ending pin | the byte-count check of line-endings-§7 over all of `git ls-files -z` | 0 (vendored files in) |
| Ship folder at v1.152.0 | `diff -r <tag>/LibKa0s libs/LibKa0s` | no `differ` line; only undeclared icons and sounds and the Forever files are absent |
| Test kit at v1.152.0 | `diff -r <tag>/testkit tests/_kit` | empty |
| Provenance line | `grep -n 'Bundles \[LibKa0s\]' CLAUDE.md README.md` | one hit, `CLAUDE.md:65` |
| Locale keys | a script over `git ls-files '*.lua'` without `libs/` and `tests/`: `L["..."]` read outside `locales/` against `L["..."] =` inside it, escapes decoded | 1342 read, 1530 defined, 0 missing, 2 in two files, 2 twice in one file, 5 read by nothing |
| Characters outside the safe set | string literals of the 125 authored Lua files outside `libs/`, `tests/` and `tools/`, comments dropped | one hit, `»` in `modules/Results_Compare.lua:85`, which the kit's own guard allows |
| Glyph guard calls | `git grep -n 'glyphUnsafe\|assertGlyphSafe' -- tests/*.lua` | none outside `tests/_kit/` |

The script first listed seven keys nothing reads. Two were wrong and are not counted: the *Whisper* label and
*Races By Character × Length* are read through a table field. The five left were each searched for by a fragment
with `git grep` over `core`, `modules`, `settings` and `tests`, with no hit.

## CT-25

| Citation | Text on that line |
|---|---|
| `modules/Results_Insights.lua:1148` | `function View:SetFilter(key, value)` |
| `modules/Results_Insights.lua:1130` | `Data().Normalize(all, self.filters, now, self.keep)` |
| `modules/Results_Insights.lua:1134` | `self.stats = Data().Compute(self.filtered)` |
| `modules/Results_Insights.lua:1173` | `View.SetFilter = NS.TimedFn("Insights filter", "transition", View.SetFilter)` |
| `settings/History.lua:135` | `min = 0, max = 1000, step = 50,` |
| `defaults/Profile.lua:249` | `maxFights = 500` |
| `tests/perf.lua:451` | `B:repaint("insightsFilter", function()` |
| `docs/performance.md:362` | `- **An Insights filter change at 1000 fights** measures 26.6 to 56.7 ms offline` |

The probe ran in a scratch copy of this tree: `tests/perf.lua` with a loop put in where the 1000-fight history is
already loaded, ten changes of the date filter a round, three rounds, run twice. Load was about 10.

| Round | 1 | 2 | 3 | 4 | 5 | 6 |
|---|---|---|---|---|---|---|
| Slowest, ms | 59.9 | 93.9 | 62.7 | 58.0 | 68.5 | 43.8 |
| Average, ms | 50.5 | 60.8 | 54.0 | 45.5 | 53.8 | 36.8 |

Every average is over the doubled budget of 32 ms, so this is not a spike. The headless mocks leave out most of the
cost of drawing, so the game is not faster for it.

## CT-24

| Citation | Text on that line |
|---|---|
| `locales/enUS.lua:767` | `L["Icons"] = "Icons"` |
| `locales/enUS_Lanes.lua:9` | `L["Icons"] = "Icons"` |
| `locales/enUS.lua:768` | `L["Ticks"] = "Ticks"` |
| `locales/enUS_Lanes.lua:160` | `L["Ticks"] = "Ticks"` |
| `modules/Results_TimelineMarks.lua:229` | `L["Icons"]` |
| `settings/Lanes.lua:55` | `icons = L["Icons"]` |
| `modules/Results_TimelineMarks.lua:228` | `L["Ticks"]` |
| `settings/Lanes.lua:344` | `L["Ticks"]` |
| `locales/enUS.lua:1002` | `L["Single target"] = "Single target"` |
| `locales/enUS.lua:1040` | `L["Single target"] = "Single target"` |
| `locales/enUS_Race.lua:283` | `L["%+.1f%% vs best"] = "%+.1f%% vs best"` |
| `locales/enUS_Race.lua:337` | `L["%+.1f%% vs best"] = "%+.1f%% vs best"` |
| `locales/enUS.lua:66` | `L["Restore every Lanes setting on this profile to its addon default."] =` |
| `locales/enUS.lua:301` | `L["The color of the columns in the seconds after you use a long cooldown."] =` |
| `locales/enUS.lua:488` | `L["Right-click a fight for options"]` |
| `locales/enUS.lua:626` | `L["Best: your best fight on its board (this character and spec against` |
| `locales/enUS.lua:628` | `L["Best: your best fight on its board (this character and talent tree against` |
| `CombatTrail.toc:38` | `# LOAD-BEARING: Race mode's topic file (localization-§6)` |
| `CombatTrail.toc:41` | `# The Insights tab's strings` |
| `CombatTrail.toc:42` | `locales\enUS_Insights.lua` |
| `CombatTrail.toc:43` | `locales\enUS_Lanes.lua` |
| `tests/test_loadorder.lua:23` | `at["locales/enUS_Lanes.lua"], 4` |

`grep -ln 'enUS' tests/*.lua` names two suites. `tests/test_dummies.lua` checks the dummy categories' labels and
`tests/test_loadorder.lua` the load order. Neither reads the files' keys.

## The disabled probe

A scratch script outside the repo loaded the addon through `tests/run.lua`'s own instance builder and mocks.

| Reading | Retail | WoW Forever |
|---|---|---|
| Before: registrations, timers, OnUpdate scripts | 123, 9, 3 | 88, 8, 2 |
| After disabling through the write seam | 0, 0, 0 | 0, 0, 0 |
| Named windows of the addon still shown | none | none |
| Events fired anyway, handlers reached, events with no handler | 27, 39, 0 | 20, 27, 0 |
| Saved-data writes, chat lines, new frames, timers after that | 0, 0, 0, 0 | 0, 0, 0, 0 |

| Citation | Text on that line |
|---|---|
| `core/LifecycleSetup.lua:14` | `local MODULES = {` |
| `core/LifecycleSetup.lua:50` | `addon:UnregisterAllEvents()` |
| `core/LifecycleSetup.lua:52` | `addon:CancelAllTimers()` |
| `core/LifecycleSetup.lua:55` | `NS.BusStandDown()` |

## The closed rows of 2026-12-30

| Citation | Text on that line |
|---|---|
| `tests/test_disabled.lua:129` | `red under` |
| `tests/test_disabled.lua:165` | `red under` |
| `tests/test_surface_parity.lua:183` | `parity: the Skin stub carries` |
| `tests/test_surface_parity.lua:292` | `parity: with no Tooltip major` |
| `modules/Hud_Chart.lua:660` | `LAYERS.LEVEL.PACE_MARKS` |
| `modules/Results_RaceDetail.lua:284` | `LAYERS.LEVEL.TIMING_MARKS` |
| `modules/Results_Table.lua:632` | `LAYERS.LEVEL.COLUMN_GRIP` |
| `docs/automated-tests/RESULTS.md:168` | `tracked: CT-12, owner tusharsaxena` |
| `modules/Results.lua:221` | `L["Combat Trail \194\183 Results"]` |
| `modules/RaceWindow.lua:297` | `L["Combat Trail \194\183 Race"]` |
| `modules/Results_Compare.lua:403` | `L["Combat Trail \194\183 Compare"]` |
| `modules/Results_Gear.lua:338` | `L["Combat Trail \194\183 Gear view"]` |
| `modules/Results_Timeline.lua:143` | `L["Combat Trail \194\183 Ability timeline"]` |
| `tests/test_fade.lua:128` | `WINDOW_STRINGS` |
| `tests/perf.lua:567` | `"timelineZoom"` |
| `tests/perf.lua:594` | `"hudFold"` |
| `tests/perf.lua:608` | `"logWindowFold"` |
| `tests/perf.lua:624` | `"raceWindowFold"` |
| `tests/perf.lua:753` | `"testModeStop"` |
| `tests/perf.lua:767` | `"simStop"` |
| `modules/Results_Timeline.lua:267` | `control("zoom-in", "+"` |
| `modules/Results_Timeline.lua:269` | `control("zoom-out", "-"` |
