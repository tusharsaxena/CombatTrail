# Combat Trail: debug coverage, plan (2026-12-31)

Status: closed

The owner answered all 19 rows on 2026-12-31, each with "yes, as recommended". All 19 are built. The check that
followed is `docs/debug-coverage/2026-12-31-2/`.

## The ledger

| Row | Id | Ruling | Test | Smoke row | Commit |
|---|---|---|---|---|---|
| DC-1 | `DEBUG:unsafe:modules/Fight.lua:begin` | yes, as recommended (2026-12-31) | `tests/test_debug_coverage.lua`, *DC-1 …* | SM-CT-DL1 | `98610259` |
| DC-2 | `DEBUG:missing:core/Database.lua:RunMigrations` | yes, as recommended (2026-12-31) | `tests/test_debug_coverage.lua`, *DC-2 …* | none: it needs saved data from an older version, which the test plays | `509ae33d` |
| DC-3 | `DEBUG:missing:core/Database.lua:InitDB:OnProfileDeleted` | yes, as recommended (2026-12-31) | `tests/test_debug_coverage.lua`, *DC-3 …* | SM-CT-DL2 | `509ae33d` |
| DC-4 | `DEBUG:missing:modules/Retention.lua:Sync` | yes, as recommended (2026-12-31) | `tests/test_debug_coverage.lua`, *DC-4 …* | SM-CT-DL3 | `02a70657` |
| DC-5 | `DEBUG:missing:modules/Recorder.lua:Delete` | yes, as recommended (2026-12-31) | `tests/test_debug_coverage.lua`, *DC-5 …* | SM-CT-DL4 | `37147fd3` |
| DC-6 | `DEBUG:missing:modules/LaneVisibility.lua:Decide` | yes, as recommended (2026-12-31) | `tests/test_debug_coverage.lua`, *DC-6 …* | SM-CT-DL5 | `d18d6167` |
| DC-7 | `DEBUG:missing:modules/Hud.lua:goLive` | yes, as recommended (2026-12-31) | `tests/test_debug_coverage.lua`, *DC-7 …* | SM-CT-DL6 | `a43588a6` |
| DC-8 | `DEBUG:missing:modules/Filters.lua:Passes` | yes, as recommended (2026-12-31) | `tests/test_debug_coverage.lua`, *DC-8 …* | SM-CT-DL4 | `37147fd3` |
| DC-9 | `DEBUG:missing:modules/Fight.lua:OnCombatEnd` | yes, as recommended (2026-12-31) | `tests/test_debug_coverage.lua`, *DC-9 …* | SM-CT-DL8 | `0a38b45d` |
| DC-10 | `DEBUG:missing:modules/Meter.lua:ReadFinal` | yes, as recommended (2026-12-31) | `tests/test_debug_coverage.lua`, *DC-10 …* | SM-CT-DL8 | `0a38b45d`, `4f01fab7` |
| DC-11 | `DEBUG:missing:modules/Recorder.lua:enemiesOf` | yes, as recommended (2026-12-31) | `tests/test_debug_coverage.lua`, *DC-11 …* | none: a sealed enemy list cannot be made by hand | `37147fd3` |
| DC-12 | `DEBUG:missing:modules/BestToast.lua:offer` | yes, as recommended (2026-12-31) | `tests/test_debug_coverage.lua`, *DC-12 …* | SM-CT-DL10 | `75fc8946` |
| DC-13 | `DEBUG:missing:modules/Race.lua:Finalize` | yes, as recommended (2026-12-31) | `tests/test_debug_coverage.lua`, *DC-13 …* | SM-CT-DL9 | `0a38b45d` |
| DC-14 | `DEBUG:missing:modules/LaneIgnore.lua:Add` | yes, as recommended (2026-12-31) | `tests/test_debug_coverage.lua`, *DC-14 …* | SM-CT-DL11 | `75fc8946` |
| DC-15 | `DEBUG:missing:modules/Preview.lua:Start` | yes, as recommended (2026-12-31) | `tests/test_debug_coverage.lua`, *DC-15 …* | SM-CT-DL11 | `75fc8946` |
| DC-16 | `DEBUG:missing:core/SkinSetup.lua:MaybeShowSkinPicker` | yes, as recommended (2026-12-31) | `tests/test_debug_coverage.lua`, *DC-16 …* | SM-CT-DL12 | `75fc8946` |
| DC-17 | `DEBUG:missing:diagnostics:windows` | yes, as recommended (2026-12-31) | `tests/test_debug_coverage.lua`, *DC-17 …* | SM-CT-DL7 | `a43588a6`, `4f01fab7` |
| DC-18 | `DEBUG:noise:modules/Meter.lua:Call` | yes, as recommended (2026-12-31) | `tests/test_debug_coverage.lua`, *DC-18 …* | SM-CT-DL1 | `98610259` |
| DC-19 | `DEBUG:noise:modules/LaneRender.lua:Sync` | yes, as recommended (2026-12-31) | `tests/test_debug_coverage.lua`, *DC-19 …* | SM-CT-DL5 | `d18d6167` |

The short ids are commits on `feat/2026-12-30-pre-release`. Each case was seen failing before its change, but one: DC-1's
case that a secret error reads `<secret>` passed on the old code too, and stays as a guard.

## Where the wording differs from the fix list

| Row | As built |
|---|---|
| DC-7 | A close reads `closed by the player`, `closed by its fade`, `closed with its fight`, `closed with the sample`, `closed as the race that opened it is idle` or `closed as the training dummy session ended`. An open also has `at the first hit`, `to stay up always`, `for a sample fight`, `for the race` and `for the Race window`. |
| DC-9 | The combat-ended line is written at every end of combat, also when the fight carries on a moment later. |
| DC-16 | Two more ends are named: another addon's picker is open, and a hold that combat's end let go. |
| DC-17 | A chosen character is written `character:chosen`, never by name. |

DC-1 also changed `tests/perf.lua`: it turns logging off again after its report scenarios. Without that, the scenarios after
them counted debug lines, and closing test mode read 38,504 bytes against a ceiling of 38,200. No ceiling was moved.

## The counts, before and after

The same script and the same session, headless, with the suite's fakes. Three runs of each, since the fakes run timers due
together in no fixed order.

| | Retail before | Retail after | WoW Forever before | WoW Forever after |
|---|---|---|---|---|
| Lines in a normal session | 133, 127, 127 | 155, 158, 155 | 92, 98, 92 | 123, 123, 117 |
| Lines in a steady state of 100 passes | 0 | 0 | 0 | 0 |
| Lines in the diagnostics report | 57 | 58 | 52 | 52 |
| Lines in the report, stood down | 41 | 41 | 40 | 40 |
| Lines written with logging off | 0 | 0 | 0 | 0 |
| Texts built for a debug line with logging off | 55 | 0 | 31 | 0 |
| Lines in one fight whose meter reads raise | 143 | 7 | 143 | 7 |

What raised the session's total: the end of combat (DC-9), the HUD's opens and closes (DC-7), a purge that waits for combat
(DC-4), a stored fight's missing toast (DC-12), a lane shown or hidden (DC-6), a note, a deletion and an empty `/ct purge`
(DC-4, DC-5) and the skin picker (DC-16). Each one answers a question the log could not answer before.

## Smoke rows owed

SM-CT-DL1 to SM-CT-DL12 in `docs/smoke-tests.md`, all with a blank Result. DC-2 and DC-11 have none: the first needs saved
data from an older version, the second a sealed enemy list, and neither can be made by hand. Both are played by the suite.
