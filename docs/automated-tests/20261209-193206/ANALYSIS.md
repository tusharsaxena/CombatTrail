# Analysis — 20261209-193206

- **Addon:** CombatTrail 0.1.0
- **Verdict:** green
- **Commit:** 179ef2c (feat/2026-12-09-addon-polish), clean tree
- **Previous run:** 20261208-105055 (88bcdd8, 62 commits behind this one)

## Headline

Green on both kit profiles. Lint is 0/0 over 229 files. Retail ran 1960 passed, 1 skipped and 0 failed
of 1961, and Forever 1950 passed, 1 skipped and 0 failed of 1951. Perf passed nine offline scenarios.
Complexity passed, with no blind and no crashed files. Two functions now sit above CCN 15:
`Preview.Start` (17) and one test case in `tests/test_preview.lua` (17), both new since the previous
run, which read zero. That does not fail this run or a commit. It does block the next tag, so both
need peeling before a release. This run is not a release, so it carries no *Preview and simulation
data* section (the playbook's template omits that section on a non-release run).

## Suites

| Suite | Status | Result | Artifact | Moved since 20261208-105055 |
|---|---|---|---|---|
| lint | pass | 0 warnings / 0 errors in 229 files | [`lint.txt`](lint.txt) | 223 to 229 files, still 0/0 |
| tests | pass | 1960 passed, 1 skipped, 0 failed, 1961 total (Retail); Forever, `KA0S_KIT_CLIENT=forever ka0s-bounded lua tests/run.lua` at this commit: 1950 passed, 1 skipped, 0 failed, 1951 total | [`tests.txt`](tests.txt) · [`test-cases.md`](test-cases.md) | 1903 to 1961 cases (Retail); 1893 to 1951 (Forever) |
| perf | pass | 9 scenarios | [`perf.txt`](perf.txt) · [`perf.json`](perf.json) | same nine scenarios; no notes/iter or bytes/iter moved |
| complexity | pass | see below | [`complexity.txt`](complexity.txt) | 0 to 2 warnings, Max CCN 15 to 17 |

| Metric | Value |
|---|---|
| Total NLOC | 69612 |
| Functions | 8202 |
| Avg NLOC / function | 7.8 |
| Avg CCN | 2.7 |
| Max CCN | 17 |
| Avg tokens / function | 74.4 |
| Warnings (CCN > 15) | 2 |
| Warning rate (`Fun Rt` / `nloc Rt`) | 0.00 / 0.00 |
| Files in the 1000–1500 band | 14 |
| Files over the 1500 cap | 0 |
| Blind files (parity mismatch) | 0 |
| Crashed files (lizard raised) | 0 |

Every value comes from [`manifest.json`](manifest.json), `suites.complexity`. The run is sighted:
`blindFiles` and `crashedFiles` are both 0, so every function was measured.

**tests, the one skip.** The skip is the kit's diagnostics-contract case for an addon that opts out of
logging ([`tests.txt`](tests.txt), line 1884). This addon keeps the default, so the opt-out branch does
not apply, and the case above it covers the branch that does. The same case skipped in the previous
run and skips under Forever. It is not counted as a pass, and at the release gate it reads as NOT
EVALUATED.

**tests, the Forever profile.** The Forever figure comes from the bounded headless run at 179ef2c
(`KA0S_KIT_CLIENT=forever`), which writes nothing. It is not an artifact in this bundle:
`tests.txt` is the Retail run.

**complexity, the two warnings.** The complexity suite passed, but it now reports two functions above
CCN 15 ([`complexity.txt`](complexity.txt)):

- `Preview.Start@379-404@./modules/Preview.lua`: CCN 17, 26 NLOC. This is a regression against the
  previous run's zero. The function was last changed by b3f7205 (TS-3, the sim refuses in test mode,
  an instance and a group). The score comes from guarding: a stand-down check, a delegate-to-session
  check joined by `and`s, and a three-way pick of the refusal line. It is not tangled control flow.
- `(anonymous)@280-314@./tests/test_preview.lua`: CCN 17, 34 NLOC. This is the "a sample record carries
  a Combat Sequence" case, also a regression against zero. It last grew in 2a20b4f (TS-7, the made-up
  debuff on the player). The score comes from `and`/`or` in its per-kind assertions and the
  client-keyed `want` table.

The release gate counts every function above CCN 15, test files included, so both have to come under
the ceiling before the next tag.

## What moved

- **lint:** 223 to 229 files, still 0/0. `.luacheckrc` excludes the same six paths as before (see
  `RESULTS.md`, *Lint*).
- **tests:** Retail went from 1903 to 1961 cases (58 new) and Forever from 1893 to 1951. They come
  from the 62 commits since 88bcdd8: the collection-sweep fixes (CT-*), the LibKa0s v1.129.0
  and v1.130.0 re-vendors, and the test-sim (TS-*) and LG-* commits. The skip count stayed at 1.
- **perf:** the same nine scenarios. Every `notes/iter` and `bytes/iter` figure is unchanged
  (`logPaint` still allocates 3928.2 bytes/iter). The ms/iter readings are lower in eight of nine
  scenarios, for example `busyFight` went from 0.02991 to 0.02493 ([`perf.json`](perf.json)). Those
  timings depend on the host and are only for orientation within one run, so read them as unchanged.
- **complexity:** NLOC went from 68088 to 69612 and functions from 8039 to 8202. Avg CCN held at 2.7.
  Avg NLOC per function went from 7.7 to 7.8 and avg tokens from 74.1 to 74.4. The averages barely
  moved, so the addon grew without getting denser. The real change is the two new functions above
  CCN 15 (Max CCN went from 15 to 17).
- **file bands:** still 14 files in the 1000–1500 band and none over the cap. `modules/Hud.lua` went
  from 1495 to 1441 when its title bar and footer moved into `modules/Hud_Chrome.lua` (CT-16).
  `locales/enUS.lua` went from 1418 to 1443, `modules/RaceWindow.lua` from 1291 to 1309 and
  `tests/test_results_table.lua` from 1019 to 1040. The other band files moved by two lines or fewer.

## Complexity watch list

**Functions `lizard` warned on:**

| Function | CCN | Location | Disposition |
|---|---|---|---|
| `Preview.Start` | 17 | `modules/Preview.lua` | **Peel next, before the next tag** (new this run): guarding, not tangle; hoist the three-way refusal pick into a named local |
| `(anonymous)` | 17 | `tests/test_preview.lua` | **Peel next, before the next tag** (new this run): dense `and`/`or` in the per-kind assertions of the case at lines 280-314; hoist the per-line kind check into a named helper |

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

The full disposition text for each row is in `RESULTS.md`. The band dispositions carry over from the
previous run unchanged. This run is not a release, so it does not advance any Accepted entry's
three-release count.

## Actions

1. `modules/Preview.lua`, `Preview.Start`: hoist the refusal-line pick (the `if opts.mode ~= "sim"
   ... elseif opts.session ... else` block) into a named local helper. That should bring CCN under 15
   with no behavior change (performance-§11), and it has to happen before the next tag. New here: no
   deviation ID or review finding owns it yet.
2. `tests/test_preview.lua`, the "sample record carries a Combat Sequence" case at lines 280-314:
   hoist the per-line kind and unit check out of the loop into a named helper, so that case also comes
   under CCN 15 before the next tag. New here, like item 1.
