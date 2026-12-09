# Analysis — 20261209-220337

- **Addon:** CombatTrail 0.1.0
- **Verdict:** green
- **Commit:** a51983c (feat/2026-12-09-addon-polish)
- **Previous run:** 20261209-193206

## Headline

All four suites passed, and the two functions above CCN 15 that the previous run reported are gone:
complexity warnings went from 2 to 0 and Max CCN from 17 to 15 ([`manifest.json`](manifest.json)).
This run is labeled `release-gate` and was made to check the tag's gate: all four suites pass with
zero functions above CCN 15, so nothing in this record would refuse the next tag. It is **not** a
release record. It carries no `--release X.Y.Z` stamp (`"release": null`), because no version was
chosen and none was bumped. The release run itself is still owed at `/dev-copilot:bump-version`.
Headless tests are green on both clients: Retail 1960 passed, 1 skipped and 0 failed of 1961, and
Forever 1950 passed, 1 skipped and 0 failed of 1951.

## Suites

| Suite | Status | Result | Artifact | Moved since 20261209-193206 |
|---|---|---|---|---|
| lint | pass | 0 warnings / 0 errors in 229 files | [`lint.txt`](lint.txt) | unchanged |
| tests | pass | 1960 passed, 1 skipped, 0 failed, 1961 total | [`tests.txt`](tests.txt) · [`test-cases.md`](test-cases.md) | unchanged; Forever run (no bundle): 1950 passed, 1 skipped, 0 failed, 1951 total |
| perf | pass | 9 scenarios | [`perf.txt`](perf.txt) · [`perf.json`](perf.json) | same nine scenarios; no notes/iter or bytes/iter moved |
| complexity | pass | see below | [`complexity.txt`](complexity.txt) | 2 to 0 warnings, Max CCN 17 to 15 |

| Metric | Value |
|---|---|
| Total NLOC | 69622 |
| Functions | 8206 |
| Avg NLOC / function | 7.7 |
| Avg CCN | 2.7 |
| Max CCN | 15 |
| Avg tokens / function | 74.3 |
| Warnings (CCN > 15) | 0 |
| Warning rate (`Fun Rt` / `nloc Rt`) | 0.00 / 0.00 |
| Files in the 1000–1500 band | 14 |
| Files over the 1500 cap | 0 |
| Blind files (parity mismatch) | 0 |
| Crashed files (lizard raised) | 0 |

Every suite is a clean pass. Complexity ran sighted, with no blind and no crashed files, so the zero
warnings is a measurement and not an undercount.

The one skipped case is the same one as in the previous run. It is counted in the total and never
in `passed`.

## What moved

- **lint:** 0/0 over the same 229 files. Unchanged.
- **tests:** 1961 cases on Retail and 1951 on Forever, the same as the previous run. Commit a51983c
  added no cases. It moved two inline checks of an existing case into helpers, so the inventory
  ([`test-cases.md`](test-cases.md)) is unchanged.
- **perf:** the same nine scenarios. Every `notes/iter` and `bytes/iter` figure is unchanged
  (`logPaint` still allocates 3928.2 bytes/iter). The ms/iter readings are higher in eight of nine
  scenarios, for example `busyFight` went from 0.02493 to 0.03162 ([`perf.json`](perf.json)). This
  run queued behind other repos' bounded runs for a slot, so the host was loaded. Those timings depend
  on the host and are for orientation within one run only, so read them as unchanged. The commit
  under test touched no code path that a scenario brackets.
- **complexity:** NLOC went from 69612 to 69622 and functions from 8202 to 8206: the four new
  functions are the helpers a51983c hoisted (`delegatesToSession` and `startRefusal` in
  `modules/Preview.lua`, `assertAuraOwner` and `clientAuras` in `tests/test_preview.lua`). Avg NLOC
  per function went from 7.8 to 7.7 and avg tokens from 74.4 to 74.3. Avg CCN held at 2.7. Warnings
  went from 2 to 0 and Max CCN from 17 to 15.
- **file bands:** still 14 files in the 1000–1500 band and none over the cap, with the same LOC as
  the previous run. `modules/Preview.lua` (536) and `tests/test_preview.lua` (505) stay well below
  the band.

## Complexity watch list

**Functions `lizard` warned on:**

| Function | CCN | Location | Disposition |
|---|---|---|---|

None. `Preview.Start` (17) and the "a sample record carries a Combat Sequence" case (17) in
`tests/test_preview.lua` were peeled in a51983c with no behavior change (performance-§11). The
refusal and session-delegate paths of `Preview.Start` were already pinned by `tests/test_preview.lua`,
`tests/test_sim.lua` and `tests/test_sim_race.lua`, and they stay green on both clients.

**Files by `layout-§1` band:**

| Band | File | LOC | Disposition |
|---|---|---|---|
| 1000–1500 (on notice) | `locales/enUS.lua` | 1443 | accepted: a flat string table, one key per line, not tangle |
| 1000–1500 (on notice) | `modules/Hud.lua` | 1441 | watch: the title bar and footer peeled to modules/Hud_Chrome.lua (CT-16) |
| 1000–1500 (on notice) | `modules/RaceWindow.lua` | 1309 | watch: a window shell; peel a named seam if it grows toward the cap |
| 1000–1500 (on notice) | `modules/RaceWindow_States.lua` | 1291 | accepted: six self-contained bodies |
| 1000–1500 (on notice) | `modules/Results.lua` | 1163 | watch: a window shell; peel a named seam if it grows toward the cap |
| 1000–1500 (on notice) | `modules/Results_Fights.lua` | 1135 | accepted: the filter bar and its fight table in one view |
| 1000–1500 (on notice) | `modules/Results_Insights.lua` | 1100 | accepted: one stats pass feeding its cards and chart sections |
| 1000–1500 (on notice) | `modules/Results_Table.lua` | 1248 | accepted: the pooled sortable list plus its small drawing helpers |
| 1000–1500 (on notice) | `modules/Results_Timeline.lua` | 1129 | accepted for v0.1.0 |
| 1000–1500 (on notice) | `modules/Style.lua` | 1041 | accepted: the shared look the windows draw with |
| 1000–1500 (on notice) | `tests/test_combat_log.lua` | 1082 | accepted: a test file, one case per behavior |
| 1000–1500 (on notice) | `tests/test_race.lua` | 1035 | accepted: a test file, one case per behavior |
| 1000–1500 (on notice) | `tests/test_race_window.lua` | 1293 | accepted: a test file, one case per behavior |
| 1000–1500 (on notice) | `tests/test_results_table.lua` | 1040 | accepted: a test file, one case per behavior |

The full disposition text for each row is in `RESULTS.md`, where the runner carried every one
forward unchanged. This run is not a release, so it does not advance any Accepted entry's
three-release count.

## Actions

None. The two actions in 20261209-193206's analysis are done in a51983c (AT-1 in the 2026-12-09
addon-polish side findings). The release record itself, `--release X.Y.Z` with its *Preview and
simulation data* section, belongs to the version bump and is not this run's to make.
