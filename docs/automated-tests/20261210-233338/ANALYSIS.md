# Analysis — 20261210-233338

- **Addon:** CombatTrail 0.1.0 → 2.0.0 (release run, `--release 2.0.0`)
- **Verdict:** green
- **Commit:** 91832f5 (feat/2026-12-10-release-2.0.0)
- **Previous run:** 20261209-220337

## Headline

This is the release record for 2.0.0, and the release gate passed on it: all four suites pass, no
function is above CCN 15, and `lizard` ran sighted with no blind and no crashed files
([`manifest.json`](manifest.json)). Headless tests are green on both clients: Retail 1970 passed,
1 skipped and 0 failed of 1971 ([`tests.txt`](tests.txt)), and Forever 1960 passed, 1 skipped and
0 failed of 1961 (the `KA0S_KIT_CLIENT=forever` run, which writes no bundle). The previous run measured
a51983c, 18 commits behind this one; ten cases arrived with those commits and nothing regressed.

## Suites

| Suite | Status | Result | Artifact | Moved since 20261209-220337 |
|---|---|---|---|---|
| lint | pass | 0 warnings / 0 errors in 230 files | [`lint.txt`](lint.txt) | one more file in scope (`tests/test_perf_nesting.lua`), still 0/0 |
| tests | pass | 1970 passed, 1 skipped, 0 failed, 1971 total | [`tests.txt`](tests.txt) · [`test-cases.md`](test-cases.md) | 1961 to 1971; Forever run (no bundle): 1951 to 1961, 0 failed |
| perf | pass | 9 scenarios | [`perf.txt`](perf.txt) · [`perf.json`](perf.json) | same nine scenarios; no notes/iter or bytes/iter moved |
| complexity | pass | see below | [`complexity.txt`](complexity.txt) | 0 warnings and Max CCN 15, unchanged |

| Metric | Value |
|---|---|
| Total NLOC | 69942 |
| Functions | 8242 |
| Avg NLOC / function | 7.8 |
| Avg CCN | 2.7 |
| Max CCN | 15 |
| Avg tokens / function | 74.4 |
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

- **lint:** 0/0, now over 230 files. The new file is `tests/test_perf_nesting.lua` (PF-CT-03).
- **tests:** 1961 to 1971 on Retail and 1951 to 1961 on Forever. The ten cases came with the perf
  findings work: `tests/test_perf_nesting.lua` (the declared bucket nesting), and new cases in
  `tests/test_hud_breakdown.lua` and `tests/test_hud_chart.lua` for the HUD beat that redraws only the
  rows that changed and no longer sorts cooldowns every frame (PF-CT-01, PF-CT-02). See
  [`test-cases.md`](test-cases.md).
- **perf:** the same nine scenarios, and every `notes/iter` and `bytes/iter` figure is unchanged
  (`logPaint` still allocates 3928.2 bytes/iter). ms/iter moved both ways, for example `busyFight`
  0.03162 to 0.03850 and `logPaintIdle` 0.00353 to 0.00328 ([`perf.json`](perf.json)). This run
  shared the machine with other repos' bounded runs, and these timings depend on the host, so read
  them as unchanged. None of the nine scenarios brackets the HUD beat that PF-CT-01 and PF-CT-02
  changed.
- **complexity:** NLOC 69622 to 69942 and functions 8206 to 8242, from the perf work and the new test
  file. Avg NLOC per function 7.7 to 7.8 and avg tokens 74.3 to 74.4; avg CCN held at 2.7. Warnings
  stayed at 0 and Max CCN at 15.
- **file bands:** still 14 files in the 1000–1500 band and none over the cap. One LOC moved:
  `modules/Hud.lua` 1441 to 1456 (PF-CT-01 and PF-CT-02), 44 lines under the cap. Every other band
  file has the same LOC as the previous run.

## Complexity watch list

**Functions `lizard` warned on:**

| Function | CCN | Location | Disposition |
|---|---|---|---|

None. Zero functions above CCN 15 is what the release gate enforced.

**Files by `layout-§1` band:**

| Band | File | LOC | Disposition |
|---|---|---|---|
| 1000–1500 (on notice) | `locales/enUS.lua` | 1443 | accepted: a flat string table, one key per line, not tangle |
| 1000–1500 (on notice) | `modules/Hud.lua` | 1456 | watch: CT-16 peeled the title bar and footer; grew 15 lines with the perf fixes; the next named seam goes before it nears the cap |
| 1000–1500 (on notice) | `modules/RaceWindow.lua` | 1309 | watch: a window shell; peel a named seam if it grows toward the cap |
| 1000–1500 (on notice) | `modules/RaceWindow_States.lua` | 1291 | accepted: six self-contained bodies |
| 1000–1500 (on notice) | `modules/Results.lua` | 1163 | watch: a window shell; peel a named seam if it grows toward the cap |
| 1000–1500 (on notice) | `modules/Results_Fights.lua` | 1135 | accepted: the filter bar and its fight table in one view |
| 1000–1500 (on notice) | `modules/Results_Insights.lua` | 1100 | accepted: one stats pass feeding its cards and chart sections |
| 1000–1500 (on notice) | `modules/Results_Table.lua` | 1248 | accepted: the pooled sortable list plus its small drawing helpers |
| 1000–1500 (on notice) | `modules/Results_Timeline.lua` | 1129 | accepted: split the drawing helpers out if it grows toward the cap (re-ruled at 2.0.0; it read "accepted for v0.1.0") |
| 1000–1500 (on notice) | `modules/Style.lua` | 1041 | accepted: the shared look the windows draw with |
| 1000–1500 (on notice) | `tests/test_combat_log.lua` | 1082 | accepted: a test file, one case per behavior |
| 1000–1500 (on notice) | `tests/test_race.lua` | 1035 | accepted: a test file, one case per behavior |
| 1000–1500 (on notice) | `tests/test_race_window.lua` | 1293 | accepted: a test file, one case per behavior |
| 1000–1500 (on notice) | `tests/test_results_table.lua` | 1040 | accepted: a test file, one case per behavior |

Nothing newly crossed: the same 14 files were in the band at the previous run. The full disposition
text is in `RESULTS.md`. This is the addon's first release run, so it is the first release counted
toward any Accepted entry's three-release limit (anti-pattern #53); none has reached it.

## Preview and simulation data

- **Answer:** Refreshed
- **Asked:** 2026-12-10, by `/dev-copilot:bump-version` (owner answer given in conversation)
- **Files reviewed:** test-mode data: `modules/Preview.lua`, `modules/RaceSample.lua`,
  `settings/Lanes.lua` (holds a placeholder table); simulator: `core/SimSetup.lua` (requires
  `LibKa0s-Sim-1.0`), `modules/Sim.lua`, `modules/SimRace.lua`; suites: `tests/test_preview.lua`,
  `tests/test_race_preview.lua`, `tests/test_sample_names.lua`, `tests/test_sim.lua`,
  `tests/test_sim_race.lua`. No `tests/sim_support.lua` exists.
- **Commits since the previous release touching them:** 53. There is no previous release (no git tag,
  and the Version History's top row read `0.1.0 | Unreleased`), so the window is the whole history from
  the root commit 08b650b. Over that window, 236 commits touched `core/`, `modules/` or `settings/`.
- **Note:** refreshed by the 2026-12-09 test and sim mode re-look, `docs/test-sim/2026-12-09/`
  (approved in its `APPROVAL.md`: TS-1 to TS-9, TS-11 to TS-14 and TS-16 to TS-18 taken). Its fix
  commits that touched the files above: 6af0e9a (TS-1), e01e4f1 (TS-2), b3f7205 (TS-3), 4c982dd
  (TS-5), f821121 (TS-4), 40070cc (TS-6), 2a20b4f (TS-7), 2a8895d (TS-9), b6de073
  (TS-11), 6c7e3df (TS-12), f92654b (TS-14), 2453633 (TS-17), f4f1e61 (TS-18), 4807770 (the idle
  wording), with a51983c (Preview.Start peeled under CCN 15), 3a140a7 (a sample's toast tagged) and
  8e12106 (Reset all ends test mode) from the same polish run. The owner signed off its smoke rows
  (SM-CT-M10 to M18) on 2026-12-10. Carried as deferred from that re-look: TS-10 (a canceled or
  restarted race scenario, a rare state) and TS-15 (Retail season gear refresh; every ID resolves, and
  SM-CT-M16 checks the gear view in game).

## Actions

None. TS-10 and TS-15 stay deferred to the next test and sim re-look, as `docs/test-sim/2026-12-09/APPROVAL.md`
records.
