# Analysis — 20270101-042630

- **Addon:** CombatTrail 2.2.0 → 2.3.0 (release run, `--release 2.3.0`)
- **Verdict:** green
- **Commit:** 7b737d1 (feat/2026-12-30-pre-release)
- **Previous run:** 20261226-112235 (the 2.2.0 release run)

## Headline

This is the release record for 2.3.0, and the release gate passed: all four suites pass, no function is
above CCN 15, and `lizard` ran sighted with no blind and no crashed files ([`manifest.json`](manifest.json)).
The headless tests are green on both clients: Retail 2183 passed, 1 skipped and 0 failed of 2184
([`tests.txt`](tests.txt)), and WoW Forever 2172 passed, 1 skipped and 0 failed of 2173 (the
`KA0S_KIT_CLIENT=forever` run at this commit, which writes no bundle). The one thing to act on is outside
the gate: `modules/Hud.lua` is at 1492 lines, 8 under the cap.

RELEASE GATE PASSED — 2.3.0

| Gate | Result | Detail |
|---|---|---|
| Lint | PASS | 0 warnings / 0 errors in 240 files |
| Tests | PASS | 0 failed of 2184 (1 skipped) |
| Forever tests | PASS | 0 failed of 2173 (1 skipped) |
| Perf | PASS | 9 scenarios, budgets 69/69 |
| Complexity | PASS | ran; lizard 1.24.0 |
| CCN <= 15 | PASS | 0 functions over 15, max CCN 15 |
| Sighted | PASS | blindFiles 0, crashedFiles 0 |

## Suites

| Suite | Status | Result | Artifact | Moved since 20261226-112235 |
|---|---|---|---|---|
| lint | pass | 0 warnings / 0 errors in 240 files | [`lint.txt`](lint.txt) | five more files in scope, still 0/0 |
| tests | pass | 2183 passed, 1 skipped, 0 failed, 2184 total | [`tests.txt`](tests.txt) · [`test-cases.md`](test-cases.md) | 2063 to 2184; Forever run (no bundle): 2053 to 2173, 0 failed |
| perf | pass | 9 scenarios, budgets 69/69 | [`perf.txt`](perf.txt) · [`perf.json`](perf.json) | same nine scenarios; 55 to 69 budget checks |
| complexity | pass | see below | [`complexity.txt`](complexity.txt) | 0 warnings and Max CCN 15, unchanged |

| Metric | Value |
|---|---|
| Total NLOC | 75675 |
| Functions | 9055 |
| Avg NLOC / function | 7.6 |
| Avg CCN | 2.7 |
| Max CCN | 15 |
| Avg tokens / function | 73.3 |
| Warnings (CCN > 15) | 0 |
| Warning rate (`Fun Rt` / `nloc Rt`) | 0.00 / 0.00 |
| Files in the 1000–1500 band | 14 |
| Files over the 1500 cap | 0 |
| Blind files (parity mismatch) | 0 |
| Crashed files (lizard raised) | 0 |

Every suite is a clean pass. The one skipped case, on both clients, is the kit's *an addon that opts out
lands the report and leaves logging off*. It cannot apply here, because this addon's report turns logging on
and the case above it holds that ([`tests.txt`](tests.txt)). It is counted in the total and never in `passed`.

## What moved

- **lint:** 0/0, now over 240 files. The five new files are `locales/enUS_Lanes.lua`,
  `tests/test_debug_coverage.lua`, `tests/test_figure_boxes.lua`, `tests/test_locale.lua` and
  `tests/test_settings_words.lua`. `.luacheckrc` is unchanged.
- **tests:** 2063 to 2184 on Retail and 2053 to 2173 on Forever. See [`test-cases.md`](test-cases.md).
- **perf, scenarios:** every `notes/iter` and `bytes/iter` figure is unchanged. Every ms/iter figure is lower
  (for example `busyFight` 0.03258 to 0.02294, `logPaint` 0.12808 to 0.09252). Timings depend on the host and
  its load, so read them as unchanged.
- **perf, budgets:** 69 of 69 within budget, 0 over. The 14 new checks are the stepped Insights pass
  (`insightsPass`, `insightsLanding`, and with `insightsFilter` the same at 1000 fights), `timelineZoom`, the
  folds of the HUD, log and Race windows, `testModeStop` and `simStop`. The nearest to a time budget are
  `testModeStart` (14.953 of 32 ms), `resultsFilter1000` (14.866 of 32 ms) and `storeBytesCount` (4.540 of
  10 ms a step). Each check also holds deterministic ceilings (bytes, API calls, rows, frames or widgets),
  which is what protects it in the client.
- **perf, ceilings:** seven existing checks have new deterministic ceilings since the last run, each changed
  with the work that moved it. No time budget changed.
  - `insightsFilter` went down, bytes 1286400 to 17900 and API calls 2729 to 31, because 5a3831b moved the
    work into the stepped pass.
  - Up with the 90-day store (dad66a1): `reportDiag`, bytes 361400 to 411900 and API calls 799 to 1691, and
    `reportDiagCold`, bytes 152000 to 162000 and API calls 347 to 656.
  - Up with the longer sample history (c1ff2bc): `storeBytesCount` bytes 224200 to 259800, `testModeStart`
    950100 to 1039800, `testRaceSwitch` 1463800 to 1549000 and `simStart` 641900 to 669100. The last three
    also allow a few more API calls.
- **complexity:** NLOC 72972 to 75675 and functions 8677 to 9055. Avg NLOC per function 7.7 to 7.6, avg
  tokens 73.7 to 73.3, avg CCN still 2.7: the addon grew and did not get denser. Warnings stayed at 0 and Max
  CCN at 15.
- **file bands:** the same 14 files in the 1000–1500 band and none over the cap. LOC moved in seven:
  `locales/enUS.lua` 1455 to 1272, `modules/Hud.lua` 1465 to 1492, `modules/RaceWindow_States.lua` 1291 to
  1290, `modules/Results.lua` 1292 to 1300, `modules/Results_Insights.lua` 1144 to 1315,
  `modules/Results_Timeline.lua` 1151 to 1131 and `modules/Style.lua` 1008 to 1013.

## Complexity watch list

**Functions `lizard` warned on:**

| Function | CCN | Location | Disposition |
|---|---|---|---|

None. Zero functions above CCN 15 is what the release gate asks.

**Files by `layout-§1` band:**

| Band | File | LOC | Disposition |
|---|---|---|---|
| 1000–1500 (on notice) | `locales/enUS.lua` | 1272 | tracked: CT-12, split by feature at 1480 |
| 1000–1500 (on notice) | `modules/Hud.lua` | 1492 | peel next: 8 lines under the cap |
| 1000–1500 (on notice) | `modules/RaceWindow.lua` | 1365 | watch: a window shell; unchanged in size |
| 1000–1500 (on notice) | `modules/RaceWindow_States.lua` | 1290 | tracked: CT-12, split at 1400 |
| 1000–1500 (on notice) | `modules/Results.lua` | 1300 | watch: a window shell; grew 8 lines this release |
| 1000–1500 (on notice) | `modules/Results_Fights.lua` | 1264 | tracked: CT-12, split at 1400 |
| 1000–1500 (on notice) | `modules/Results_Insights.lua` | 1315 | tracked: CT-12, split at 1400; grew 171 lines this release |
| 1000–1500 (on notice) | `modules/Results_Table.lua` | 1292 | tracked: CT-12, split at 1400 |
| 1000–1500 (on notice) | `modules/Results_Timeline.lua` | 1131 | tracked: CT-12, split at 1400 |
| 1000–1500 (on notice) | `modules/Style.lua` | 1013 | tracked: CT-12, split at 1400 |
| 1000–1500 (on notice) | `tests/test_combat_log.lua` | 1082 | tracked: CT-12, split at 1400 |
| 1000–1500 (on notice) | `tests/test_race.lua` | 1035 | tracked: CT-12, split at 1400 |
| 1000–1500 (on notice) | `tests/test_race_window.lua` | 1293 | tracked: CT-12, split at 1400 |
| 1000–1500 (on notice) | `tests/test_results_table.lua` | 1339 | tracked: CT-12, split at 1400 |

Nothing newly crossed. The full dispositions, with owner and seam, are in `RESULTS.md`. No row reads
"accepted": 6fbd404 turned the eleven that did into tracked entries. `modules/Hud.lua` moves from "watch" to
"peel next", because its own row said the next seam goes before it nears the cap, and it has.

## Preview and simulation data

- **Answer:** Refreshed
- **Asked:** 2027-01-01, by `/dev-copilot:wow-pre-release`. The newest bundle is `docs/test-sim/2026-12-31-3/`,
  made for this release, after `docs/test-sim/2026-12-31/` and `docs/test-sim/2026-12-31-2/`.
- **Files reviewed:** test-mode data and simulator: `modules/MockFights.lua`, `modules/MockRaces.lua`,
  `modules/MockRotations.lua`, `modules/RaceSample.lua`, `modules/Preview.lua`, `modules/Sim.lua`,
  `modules/SimRace.lua`, `core/SimSetup.lua`; what draws them: `modules/Results_Source.lua`,
  `modules/Results.lua`; suites: `test_preview`, `test_race_preview`, `test_real_name`, `test_sample_names`,
  `test_showcase`, `test_sim`, `test_sim_race`, `test_debug_coverage`, `test_insights`, `test_results_table`.
  The bundles also read the diff of `core/`, `modules/`, `settings/`, `defaults/` and `locales/`.
- **Commits since `2.2.0-release` touching them:** 16, one merge included. Three of them touch the data and
  simulator files: c1ff2bc, 9861025 and 75fc894.
- **Note:** refreshed by c1ff2bc (the sample history reaches back 84 days, `/ct test merged`, a glowed icon as
  test mode opens, and Retail boards on their own IDs) and 1709a81 (a case and smoke row SM-CT-M31 for test
  mode over a stepped Insights pass; no addon code). No P1 and no P2 row is open. Two P3 rows stay for later,
  both answered "leave" by the owner on 2026-12-31: 2026-12-09 TS-10 (no scenario for a canceled, timed-out
  or restarted race) and the rest of 2026-12-26 TS-1 (the sample hunter's stats block is on last season's
  scale, and no client table gives a true figure).

## Actions

1. `modules/Hud.lua` (1492 lines): move the next seam out before the next change that adds lines to it. The
   section *the fight, heard on the bus* is a candidate. It does not block 2.3.0. The 2026-12-31-2 audit
   notes the same; it has no tracked id yet.
