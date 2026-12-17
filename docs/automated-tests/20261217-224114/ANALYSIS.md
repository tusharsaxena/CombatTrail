# Analysis — 20261217-224114

- **Addon:** CombatTrail 2.0.0 → 2.1.0 (release run, `--release 2.1.0`)
- **Verdict:** green
- **Commit:** 3473216 (feat/2026-12-17-release-2.1.0)
- **Previous run:** 20261210-233338 (the 2.0.0 release run)

## Headline

This is the release record for 2.1.0, and the release gate passed on it: all four suites pass, no
function is above CCN 15, and `lizard` ran sighted with no blind and no crashed files
([`manifest.json`](manifest.json)). Headless tests are green on both clients: Retail 2030 passed,
1 skipped and 0 failed of 2031 ([`tests.txt`](tests.txt)), and Forever 2020 passed, 1 skipped and 0 failed of 2021 (the
`KA0S_KIT_CLIENT=forever` run over this commit plus the version edits, which writes no bundle). The previous run measured 91832f5, 65 commits
behind this one; sixty cases arrived with them and nothing regressed.

The first release gate run on 2026-12-17 (20261217-214542 at 8ec7039, not kept in this repo) was
refused: `applyStrip` in `modules/LogWindow.lua` measured CCN 16. Its record is in
Ka0sAddonsCommonTasks `docs/2026-12-17-RELEASE_2_1_0/inputs/gate-run-1-refused/CombatTrail/`. One
commit cleared it: 3473216 (REL-FIX: split CCN>15 function (applyStrip) for the 2.1.0 gate), which
moved the wanted mode to `wantedStrip()` and the show/hide loop to `showOnlyStrip()`. This run
measured that commit.

## Suites

| Suite | Status | Result | Artifact | Moved since 20261210-233338 |
|---|---|---|---|---|
| lint | pass | 0 warnings / 0 errors in 234 files | [`lint.txt`](lint.txt) | four more files in scope, still 0/0 |
| tests | pass | 2030 passed, 1 skipped, 0 failed, 2031 total | [`tests.txt`](tests.txt) · [`test-cases.md`](test-cases.md) | 1971 to 2031; Forever run (no bundle): 1961 to 2021, 0 failed |
| perf | pass | 9 scenarios | [`perf.txt`](perf.txt) · [`perf.json`](perf.json) | same nine scenarios; no notes/iter or bytes/iter moved |
| complexity | pass | see below | [`complexity.txt`](complexity.txt) | 0 warnings and Max CCN 15, unchanged |

| Metric | Value |
|---|---|
| Total NLOC | 71538 |
| Functions | 8484 |
| Avg NLOC / function | 7.7 |
| Avg CCN | 2.7 |
| Max CCN | 15 |
| Avg tokens / function | 74.1 |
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

- **lint:** 0/0, now over 234 files. The four new files are suites: `tests/test_minimize.lua` (the
  fold, MIN-CT), `tests/test_fade.lua` (the fade, FF-2), `tests/test_grip_lock.lua` (the locked grip,
  R8B-GRIP) and `tests/test_real_name.lua` (no real name in test mode or the sim, RV-CT).
- **tests:** 1971 to 2031 on Retail and 1961 to 2021 on Forever. The new suites carry 52
  of the sixty cases (`test_minimize` 19, `test_fade` 20, `test_grip_lock` 8, `test_real_name` 5); the
  rest are single cases in `test_load` (2), `test_identity`, `test_window_chrome`, `test_preview`,
  `test_sim` (2), `test_race_preview` and `test_sim_race`, while `test_settings` lost one with the
  retired Global font scale row. See [`test-cases.md`](test-cases.md).
- **perf:** the same nine scenarios, and every `notes/iter` and `bytes/iter` figure is unchanged
  (`logPaint` still allocates 3928.2 bytes/iter). ms/iter fell in eight of nine, for example
  `busyFight` 0.03850 to 0.02766 and `logPaint` 0.14465 to 0.11393, and rose in one,
  `logAuraCaptureOn` 0.01332 to 0.01766 ([`perf.json`](perf.json)). These timings depend on the host
  and on what else it was running, so read them as unchanged.
- **complexity:** NLOC 69942 to 71538 and functions 8242 to 8484, from the fold, the fade, the locked
  grip and their suites. Avg NLOC per function 7.8 to 7.7 and avg tokens 74.4 to 74.1; avg CCN held at
  2.7. Warnings stayed at 0 and Max CCN at 15.
- **file bands:** still 14 files in the 1000–1500 band and none over the cap. Four LOC moved:
  `locales/enUS.lua` 1443 to 1453, `modules/Hud.lua` 1456 to 1465 (35 lines under the cap),
  `modules/RaceWindow.lua` 1309 to 1362 and `modules/Results.lua` 1163 to 1225. Every other band file
  has the same LOC as the previous run.

## Complexity watch list

**Functions `lizard` warned on:**

| Function | CCN | Location | Disposition |
|---|---|---|---|

None. Zero functions above CCN 15 is what the release gate enforced.

**Files by `layout-§1` band:**

| Band | File | LOC | Disposition |
|---|---|---|---|
| 1000–1500 (on notice) | `locales/enUS.lua` | 1453 | accepted: a flat string table, one key per line, not tangle |
| 1000–1500 (on notice) | `modules/Hud.lua` | 1465 | watch: CT-16 peeled the title bar and footer; the next named seam goes before it nears the cap |
| 1000–1500 (on notice) | `modules/RaceWindow.lua` | 1362 | watch: a window shell; peel a named seam if it grows toward the cap |
| 1000–1500 (on notice) | `modules/RaceWindow_States.lua` | 1291 | accepted: six self-contained bodies |
| 1000–1500 (on notice) | `modules/Results.lua` | 1225 | watch: a window shell; peel a named seam if it grows toward the cap |
| 1000–1500 (on notice) | `modules/Results_Fights.lua` | 1135 | accepted: the filter bar and its fight table in one view |
| 1000–1500 (on notice) | `modules/Results_Insights.lua` | 1100 | accepted: one stats pass feeding its cards and chart sections |
| 1000–1500 (on notice) | `modules/Results_Table.lua` | 1248 | accepted: the pooled sortable list plus its small drawing helpers |
| 1000–1500 (on notice) | `modules/Results_Timeline.lua` | 1129 | accepted: split the drawing helpers out if it grows toward the cap |
| 1000–1500 (on notice) | `modules/Style.lua` | 1041 | accepted: the shared look the windows draw with |
| 1000–1500 (on notice) | `tests/test_combat_log.lua` | 1082 | accepted: a test file, one case per behavior |
| 1000–1500 (on notice) | `tests/test_race.lua` | 1035 | accepted: a test file, one case per behavior |
| 1000–1500 (on notice) | `tests/test_race_window.lua` | 1293 | accepted: a test file, one case per behavior |
| 1000–1500 (on notice) | `tests/test_results_table.lua` | 1040 | accepted: a test file, one case per behavior |

Nothing newly crossed: the same 14 files were in the band at the previous run, and every disposition
carries forward (the full text is in `RESULTS.md`). This is the second release run to carry the
Accepted entries (2.0.0, 2.1.0), so none has reached the three-release limit (anti-pattern #53); the
2.2.0 release run is the third for every Accepted row above. `modules/RaceWindow.lua` (+53) and
`modules/Results.lua` (+62) grew the most this release and stay on watch.

## Preview and simulation data

- **Answer:** Refreshed
- **Asked:** 2026-12-17, by `/dev-copilot:bump-version` (owner answer given in conversation, for all
  21 addons)
- **Files reviewed:** test-mode data: `modules/Preview.lua`, `modules/RaceSample.lua`,
  `settings/Lanes.lua` (holds a placeholder table); simulator: `core/SimSetup.lua` (requires
  `LibKa0s-Sim-1.0`), `modules/Sim.lua`, `modules/SimRace.lua`; suites: `tests/test_preview.lua`,
  `tests/test_race_preview.lua`, `tests/test_sample_names.lua`, `tests/test_sim.lua`,
  `tests/test_sim_race.lua`. No `tests/sim_support.lua` exists. The name heuristic also matched
  `media/screenshots/showcase/social-preview.png`, a showcase image and not test-mode data, so it is
  dropped.
- **Commits since `2.0.0-release` touching them:** 7, against 11 that touched `core/`, `modules/` or
  `settings/`.
- **Note:** refreshed twice since 2.0.0. The 2026-12-14 re-look (`docs/test-sim/2026-12-14/`, TS-1 to
  TS-8) covered the fold, the always-shown title bar and the no-spec footer: 5ddf72c (TS-1), 0960bb8
  (TS-2), f5b240d (TS-3, `/ct test notree`), 74455fe (TS-5), 3bcc37d (TS-6), c03aaaa (TS-7). The TS2
  pass of the 2026-12-16 pre-release run (`docs/test-sim/2026-12-16/`, merged 2026-12-17) covered the
  fade: 1347198 (TS2-0, the re-look), 4110560 (TS2-1, test mode's windows and lane fade),
  5948412 (TS2-2, a sim's windows fade at their steps), b2bb409 (TS2-3, smoke SM-CT-M24 and M25),
  7630475 and 0fb671d (TS2-4, the sim's why-not list and the ledger). The TS2 cases live in
  `tests/test_fade.lua`, which is why they do not count against the listed files. The 2026-12-09 TS-10
  and TS-15 stay deferred.

## Showcase

Showcase: captured at e43cb0f (2026-12-13), 11 UI commits since

Re-run /dev-copilot:wow-screenshot-showcase to refresh the screenshots.

## Actions

None. TS-10 and TS-15 stay deferred to the next test and sim re-look, and the showcase refresh is the
owner's call.
