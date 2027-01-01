# 03: Evidence, Ka0s Combat Trail

Audited on 2026-12-31 against the Ka0s WoW Addon Standard **v2.154.0** (sibling checkout `../WowAddonStandards` at `e0d5927ba4b214e60a2c6542a2f2ed0e1246ba60`). Every citation was checked by script against the tree at `0e3a136` when this file was written.

## Commands run

From the repo root, the Lua and lint ones through `~/.claude/dev-copilot/bin/ka0s-bounded`.

| Check | Command | Result |
|---|---|---|
| Harness, Retail | `lua tests/run.lua --jobs 4` | 2164 passed, 0 failed, 1 skipped, 2165 total |
| Harness, Forever | `KA0S_KIT_CLIENT=forever lua tests/run.lua --jobs 4` | 2153 passed, 0 failed, 1 skipped, 2154 total |
| Lint | `luacheck .` | 0 warnings / 0 errors in 239 files |
| Seeds | `python3 -m pytest -q -p no:cacheprovider tools/seeds` | 37 passed |
| Complexity | `bash tests/_kit/run-automated-tests.sh --suite complexity --no-bundle` | pass, 0 warnings, 75104 NLOC, 8984 functions, max CCN 15 |
| Perf | `lua tests/perf.lua` | 64 checks, 0 over (factor 2) |

The skipped case is the diagnostics contract's opt-out arm, which this addon does not use.

**Complexity drift since `20261226-112235`:** NLOC 72972 to 75104, functions 8677 to 8984, max CCN still 15, no
function warned. `git rev-list --count 9e9587d..HEAD` gives 91.

## Censuses

| Question | Command | Answer |
|---|---|---|
| Authored Lua files | `git ls-files '*.lua' \| grep -vE '^(libs/\|tests/_kit/)' \| wc -l` | 239 (tests and tools in, vendored code out) |
| Over 1500 lines, and 1000 to 1500 | the same list through `wc -l` | 0 and 14 |
| Off the line-ending pin | the byte-count check of line-endings-§7 over all of `git ls-files -z` | 0 (vendored files in) |
| Ship folder at v1.152.0 | `diff -rq <tag>/LibKa0s libs/LibKa0s` | no `differ` line; undeclared icons and the Forever files are absent |
| Test kit at v1.152.0 | `diff -rq <tag>/testkit tests/_kit` | empty |
| Provenance line | `grep -n 'Bundles \[LibKa0s\]' CLAUDE.md README.md` | one hit, `CLAUDE.md:65` |
| Quirks blocks | a script: every line of the two upstream catalogs looked up in the addon's two files | none missing |
| Locale keys | a script over `git ls-files '*.lua'` without `libs/` and `tests/`, `L["..."]` read against `L["..."] =` in `locales/`, escapes decoded | 1342 read, 1530 defined, 0 missing, 2 in two files, 2 twice in one file, 5 read by nothing |
| Glyph guard calls | `git grep -n 'glyphUnsafe\|assertGlyphSafe' -- 'tests/*.lua' ':!tests/_kit'` | none |
| Window text boxes | `grep -nE '"EditBox"\|InputBoxTemplate\|OnEditFocusLost\|OnEnterPressed\|SaveBox'` over the authored Lua outside `tests/` and `tools/` | three boxes, no `OnEditFocusLost`, no `SaveBox` |
| Text rows with no control | `git grep -n 'type = "string"' -- settings`, each row read for `values`, `dialogControl` or `skipRender` | two: `anchor.frameName` and `labelText` |

## CT-26

| Citation | Text on that line |
|---|---|
| `settings/Lanes.lua:251` | `row("anchor.frameName", { type = "string", label = L["Frame by name"],` |
| `settings/Lanes.lua:369` | `row("labelText", { type = "string", label = L["Label text"], startsLine = true,` |
| `libs/LibKa0s/OptionsWidgets.lua:1041` | `if row.dialogControl == "EditBox" then` |
| `libs/LibKa0s/OptionsWidgets.lua:894` | `if row.values == nil and #enumList(row) == 0 then` |
| `libs/LibKa0s/OptionsWidgets.lua:895` | `print(lib.STRINGS.EMPTY_DROPDOWN` |

Read from the code: a string row with no `dialogControl` goes to the dropdown maker, which warns and draws an empty list.

## CT-25

| Citation | Text on that line |
|---|---|
| `modules/Results_Insights.lua:1130` | `Data().Normalize(all, self.filters, now, self.keep)` |
| `modules/Results_Insights.lua:1134` | `self.stats = Data().Compute(self.filtered)` |
| `modules/Results_Insights.lua:1148` | `function View:SetFilter(key, value)` |
| `settings/History.lua:135` | `min = 0, max = 1000, step = 50,` |
| `defaults/Profile.lua:249` | `maxFights = 500` |
| `docs/performance.md:362` | `- **An Insights filter change at 1000 fights** measures 26.6 to 56.7 ms offline` |

The probe was a scratch copy of `tests/perf.lua` with a loop where the 1000-fight history is loaded: ten changes of the
date filter a round, three rounds, run twice, load about 14 to 19 on this machine.

| Round | 1 | 2 | 3 | 4 | 5 | 6 |
|---|---|---|---|---|---|---|
| Slowest, ms | 54.2 | 83.7 | 50.6 | 52.0 | 82.2 | 47.5 |
| Average, ms | 44.9 | 51.1 | 43.7 | 43.4 | 49.6 | 41.4 |

Every average is over the doubled budget of 32 ms. `insightsFilter` at 500 fights measured 29.3 ms in the perf suite.

## CT-24

| Citation | Text on that line |
|---|---|
| `locales/enUS.lua:767` | `L["Icons"] = "Icons"` |
| `locales/enUS_Lanes.lua:9` | `L["Icons"] = "Icons"` |
| `locales/enUS.lua:768` | `L["Ticks"] = "Ticks"` |
| `locales/enUS_Lanes.lua:160` | `L["Ticks"] = "Ticks"` |
| `locales/enUS.lua:1002` | `L["Single target"]` |
| `locales/enUS.lua:1040` | `L["Single target"]` |
| `locales/enUS_Race.lua:283` | `L["%+.1f%% vs best"]` |
| `locales/enUS_Race.lua:337` | `L["%+.1f%% vs best"]` |
| `locales/enUS.lua:66` | `L["Restore every Lanes setting on this profile to its addon default."]` |
| `locales/enUS.lua:301` | `L["The color of the columns in the seconds after you use a long cooldown."]` |
| `locales/enUS.lua:488` | `L["Right-click a fight for options"]` |
| `locales/enUS.lua:626` | `L["Best: your best fight on its board (this character and spec against` |
| `locales/enUS.lua:628` | `L["Best: your best fight on its board (this character and talent tree against` |
| `CombatTrail.toc:42` | `locales\enUS_Insights.lua` |
| `CombatTrail.toc:43` | `locales\enUS_Lanes.lua` |

## The text boxes

| Citation | Text on that line |
|---|---|
| `modules/Results.lua:1075` | `StaticPopupDialogs["COMBATTRAIL_FIGHT_NOTE"] = {` |
| `modules/Results.lua:1077` | `button1      = L["Save"],` |
| `modules/Share.lua:280` | `button1      = L["Send"],` |
| `modules/RaceWindow_States.lua:511` | `w.customBox = CreateFrame("EditBox", nil, f, "BackdropTemplate")` |
| `modules/RaceWindow_States.lua:517` | `act("customLength", self:GetText())` |
| `modules/RaceWindow.lua:158` | `local pick = {}` |
| `modules/RaceWindow.lua:1267` | `pick.length, pick.editing = n, false` |

## The disabled probe

A scratch script outside the repo loaded the addon through `tests/run.lua`'s own instance builder and mocks.

| Reading | Retail | WoW Forever |
|---|---|---|
| Before: registrations, timers, OnUpdate scripts | 123, 9, 3 | 88, 8, 2 |
| After disabling through the write seam | 0, 0, 0 | 0, 0, 0 |
| Named windows of the addon still shown | none | none |
| Events fired anyway, handlers reached, events with no handler | 27, 39, 0 | 20, 27, 0 |
| Saved-data writes, chat lines, timers after that | 0, 0, 0 | 0, 0, 0 |

On Retail no new frame was shown by the events. With debug logging then switched on and every event fired again, 16
frames were added, all rows inside the debug console, whose window stayed hidden. WoW Forever added the same number; they
were not traced there.

| Citation | Text on that line |
|---|---|
| `core/LifecycleSetup.lua:14` | `local MODULES = {` |
| `core/LifecycleSetup.lua:50` | `addon:UnregisterAllEvents()` |
| `core/LifecycleSetup.lua:52` | `addon:CancelAllTimers()` |
| `core/LifecycleSetup.lua:55` | `NS.BusStandDown()` |
| `tests/test_disabled.lua:118` | `test("disabled 1:` |
| `tests/test_disabled.lua:128` | `test("disabled 2+3:` |
| `tests/test_disabled.lua:147` | `test("disabled 4:` |
| `tests/test_disabled.lua:164` | `test("disabled 5:` |
| `tests/test_disabled.lua:180` | `test("disabled 6:` |
| `tests/test_disabled.lua:205` | `test("disabled 7:` |
| `tests/test_disabled.lua:254` | `test("disabled 8:` |
| `tests/test_disabled.lua:318` | `test("disabled 9:` |
| `tests/test_disabled.lua:342` | `test("disabled 10:` |
| `tests/test_disabled.lua:129` | `red under` |
| `tests/test_disabled.lua:181` | `red under` |
| `tests/test_disabled.lua:343` | `red under` |
