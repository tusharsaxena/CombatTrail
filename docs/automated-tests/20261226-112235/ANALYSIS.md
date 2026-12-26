# Analysis — 20261226-112235

- **Addon:** CombatTrail 2.1.0 → 2.2.0 (release run, `--release 2.2.0`)
- **Verdict:** green
- **Commit:** 9e9587d (master)
- **Previous run:** 20261217-224114 (the 2.1.0 release run)

## Headline

This is the release record for 2.2.0, and the release gate passed on it: all four suites pass, no
function is above CCN 15, and `lizard` ran sighted with no blind and no crashed files
([`manifest.json`](manifest.json)). Headless tests are green on both clients: Retail 2062 passed,
1 skipped and 0 failed of 2063 ([`tests.txt`](tests.txt)), and Forever 2052 passed, 1 skipped and 0
failed of 2053 (the `KA0S_KIT_CLIENT=forever` run over this commit, which writes no bundle). Perf now
records frame budgets, and all 55 checks are within them.

The first release gate run on 2026-12-26 (20261226-111249 at d3b4a3f, not kept in this repo) was
refused: `Retention.StoreBytes` in `modules/Retention.lua` and `Fights.Facets` in
`modules/Results_Fights.lua` measured CCN 16, both from the PL-R frame-budget caches. One commit cleared
it: 9e9587d (REL: complexity: split Fights.Facets and Retention.StoreBytes under CCN 15 for the 2.2.0
gate), which moved the facet's filter count and merge into `facetFailures` and `mergeFacet`, and the
stepped count's start and callback queue into `runningCount` and `addWaiter`. This run measured that
commit.

## Suites

| Suite | Status | Result | Artifact | Moved since 20261217-224114 |
|---|---|---|---|---|
| lint | pass | 0 warnings / 0 errors in 235 files | [`lint.txt`](lint.txt) | one more file in scope, still 0/0 |
| tests | pass | 2062 passed, 1 skipped, 0 failed, 2063 total | [`tests.txt`](tests.txt) · [`test-cases.md`](test-cases.md) | 2031 to 2063; Forever run (no bundle): 2021 to 2053, 0 failed |
| perf | pass | 9 scenarios, budgets 55/55 | [`perf.txt`](perf.txt) · [`perf.json`](perf.json) | same nine scenarios; 55 frame-budget checks are new |
| complexity | pass | see below | [`complexity.txt`](complexity.txt) | 0 warnings and Max CCN 15, unchanged |

| Metric | Value |
|---|---|
| Total NLOC | 72972 |
| Functions | 8677 |
| Avg NLOC / function | 7.7 |
| Avg CCN | 2.7 |
| Max CCN | 15 |
| Avg tokens / function | 73.7 |
| Warnings (CCN > 15) | 0 |
| Warning rate (`Fun Rt` / `nloc Rt`) | 0.00 / 0.00 |
| Files in the 1000–1500 band | 14 |
| Files over the 1500 cap | 0 |
| Blind files (parity mismatch) | 0 |
| Crashed files (lizard raised) | 0 |

Every suite is a clean pass. Complexity ran sighted (`blindFiles` 0, `crashedFiles` 0), so the zero
warnings is a measurement and not an undercount. The one skipped case is the same one as in the
previous run; it is counted in the total and never in `passed`.

## What moved

- **lint:** 0/0, now over 235 files. The new file is `tests/test_icon_crop.lua` (the icon crop through
  the library, IR-R-CombatTrail).
- **tests:** 2031 to 2063 on Retail and 2021 to 2053 on Forever. The cases arrived with the frame-budget
  work (PL-R-CombatTrail F1 to F10), the icon crop, the window-title change and the 2026-12-26 test and
  sim re-look (TS-1 to TS-3). See [`test-cases.md`](test-cases.md).
- **perf:** the same nine scenarios. `logPaint` allocates 3944.2 bytes/iter against 3928.2; every other
  `notes/iter` and `bytes/iter` figure is unchanged. ms/iter moved both ways (for example `busyFight`
  0.02766 to 0.03258, `logAuraCaptureOn` 0.01766 to 0.01483); these timings depend on the host and on
  what else it was running, so read them as unchanged. New in this run: 55 frame-budget checks from
  `tests/perf.lua` (performance-§13), all within budget. The closest are `insightsFilter` (26.9 of
  32 ms), `testModeStart` (24.7 of 32 ms) and `testRaceSwitch` (24.0 of 32 ms); each also holds its
  deterministic ceilings (bytes, API calls, rows, frames), which is what protects it in the client.
- **complexity:** NLOC 71538 to 72972 and functions 8484 to 8677, from the caches, the open timers and
  their suites. Avg NLOC per function held at 7.7 and avg CCN at 2.7; avg tokens 74.1 to 73.7.
  Warnings stayed at 0 and Max CCN at 15, after 9e9587d.
- **file bands:** still 14 files in the 1000–1500 band and none over the cap. LOC moved in nine:
  `locales/enUS.lua` 1453 to 1455, `modules/RaceWindow.lua` 1362 to 1365, `modules/Results.lua` 1225 to
  1292, `modules/Results_Fights.lua` 1135 to 1264, `modules/Results_Insights.lua` 1100 to 1144,
  `modules/Results_Table.lua` 1248 to 1292, `modules/Results_Timeline.lua` 1129 to 1151,
  `modules/Style.lua` 1041 to 1008 and `tests/test_results_table.lua` 1040 to 1339.

## Complexity watch list

**Functions `lizard` warned on:**

| Function | CCN | Location | Disposition |
|---|---|---|---|

None. Zero functions above CCN 15 is what the release gate enforced.

**Files by `layout-§1` band:**

| Band | File | LOC | Disposition |
|---|---|---|---|
| 1000–1500 (on notice) | `locales/enUS.lua` | 1455 | accepted: a flat string table; third release run, owed a fix or deviation ID |
| 1000–1500 (on notice) | `modules/Hud.lua` | 1465 | watch: the next named seam goes before it nears the cap |
| 1000–1500 (on notice) | `modules/RaceWindow.lua` | 1365 | watch: a window shell; peel a named seam if it grows toward the cap |
| 1000–1500 (on notice) | `modules/RaceWindow_States.lua` | 1291 | accepted: six self-contained bodies; third release run, owed a fix or deviation ID |
| 1000–1500 (on notice) | `modules/Results.lua` | 1292 | watch: a window shell; grew 67 lines this release |
| 1000–1500 (on notice) | `modules/Results_Fights.lua` | 1264 | accepted: the filter bar and its fight table; third release run, owed a fix or deviation ID |
| 1000–1500 (on notice) | `modules/Results_Insights.lua` | 1144 | accepted: one stats pass feeding its cards; third release run, owed a fix or deviation ID |
| 1000–1500 (on notice) | `modules/Results_Table.lua` | 1292 | accepted: the pooled sortable list; third release run, owed a fix or deviation ID |
| 1000–1500 (on notice) | `modules/Results_Timeline.lua` | 1151 | accepted: drawing helpers; third release run, owed a fix or deviation ID |
| 1000–1500 (on notice) | `modules/Style.lua` | 1008 | accepted: the shared look; third release run, owed a fix or deviation ID |
| 1000–1500 (on notice) | `tests/test_combat_log.lua` | 1082 | accepted: a test file; third release run, owed a fix or deviation ID |
| 1000–1500 (on notice) | `tests/test_race.lua` | 1035 | accepted: a test file; third release run, owed a fix or deviation ID |
| 1000–1500 (on notice) | `tests/test_race_window.lua` | 1293 | accepted: a test file; third release run, owed a fix or deviation ID |
| 1000–1500 (on notice) | `tests/test_results_table.lua` | 1339 | accepted: a test file; grew 299 lines this release; third release run, owed a fix or deviation ID |

Nothing newly crossed: the same 14 files were in the band at the previous run, and the full
dispositions are in `RESULTS.md`. This is the third release run (2.0.0, 2.1.0, 2.2.0) to carry every
Accepted row above, so each is now owed a fix or a tracked deviation ID (anti-pattern #53).
`modules/Results_Fights.lua` (+129) and `tests/test_results_table.lua` (+299) grew the most.

## Preview and simulation data

- **Answer:** Refreshed
- **Asked:** 2026-12-26, by `/dev-copilot:bump-version` (the owner delegated the answer to the run
  lead, who answered Refreshed for Combat Trail)
- **Files reviewed:** test-mode data: `modules/Preview.lua`, `modules/RaceSample.lua`,
  `settings/Lanes.lua` (holds a placeholder table), plus `modules/MockFights.lua` and
  `modules/MockRotations.lua` (the sample fights and rotations, which the name heuristic missed);
  simulator: `core/SimSetup.lua` (requires `LibKa0s-Sim-1.0`), `modules/Sim.lua`, `modules/SimRace.lua`;
  suites: `tests/test_preview.lua`, `tests/test_race_preview.lua`, `tests/test_sample_names.lua`,
  `tests/test_sim.lua`, `tests/test_sim_race.lua`. No `tests/sim_support.lua` exists. The heuristic
  also matched `media/screenshots/showcase/social-preview.png`, a showcase image, so it is dropped.
- **Commits since `2.1.0-release` touching them:** 4 (3c95b1a, 10b3f82, 00e43a9, 1e1a084), against 19
  that touched `core/`, `modules/` or `settings/`.
- **Note:** refreshed by the 2026-12-26 re-look (`docs/test-sim/2026-12-26/`): 3c95b1a (TS-1, the
  Retail sample gear, trinket, potion and item levels moved to 12.1.7, each id checked in the DB2;
  TS-2, a case for test mode over an already-open Results window; TS-3, smoke SM-CT-M26). The Retail
  sample stats block is deferred: no 12.1.7 source states a Heroic-geared hunter's ratings. The
  2026-12-09 TS-10 stays deferred.

## Showcase

Showcase: captured at e43cb0f (2026-12-13), 31 UI commits since

Re-run /dev-copilot:wow-screenshot-showcase to refresh the screenshots.

## Actions

1. The eleven Accepted band rows in `RESULTS.md` have reached their third release run and are owed a
   fix or a tracked deviation ID in `docs/ARCHITECTURE.md`'s `## Documented deviations` (anti-pattern
   #53). New here.
2. The showcase refresh is the owner's call (31 UI commits since the captures).
