# Automated test results

<!-- Regenerated whole by tests/_kit/run-automated-tests.sh on every run. -->
<!-- This file is OVERWRITTEN IN PLACE — the git history of this one path is the trend line. -->
<!-- Everything here is generated EXCEPT the watch list's Disposition column. -->

One row per run. The frozen evidence for each is in the dated folder beside this file;
the analysis of a given run is its `ANALYSIS.md`.

**`lint` and `tests` gate the run and gate the commit** (`testing-§4`).
**`perf` and `complexity` never fail a run and never block a commit** — they are recorded,
read and compared, not thresholded (`performance-§9`, `performance-§10`).

**The tag is gated on all four suites at `pass`, plus zero functions above CCN 15**
(`automated-tests-§3`, *The release gate*), evaluated by `/dev-copilot:bump-version` from the
`manifest.json` the release run writes — not by this script, whose exit code is unchanged.

A `skip` is a suite that did not run at all. It is never a pass, and at the release gate it is
**NOT EVALUATED** rather than passed: install the tool and re-run. A `—` is a suite that was
not selected, which is a different fact again.

The **Tests** cell reads `passed/skipped/total`.

**Commit** is the short sha the run measured and **Tree** is whether that tree was clean at the
time. Both are read from git by the runner; neither is ever typed. A **dirty** row measured bytes
that no sha can bring back, so it is kept as an experiment honestly labeled rather than dropped —
and a release record is refused outright on a dirty tree, so no release row can be one.

A row reading `unknown` in both cells was recorded before the runner emitted them. That is what
the record holds about those runs — it is not `clean`, and it is not reconstructed from git
archaeology, for the same reason a skip is never a pass (`automated-tests-§4`).

| Run | Commit | Tree | Version | Lint w/e | Files | Tests | Perf | NLOC | Funcs | Avg NLOC | Avg CCN | Max CCN | CCN warn | Verdict |
|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|
| [`20261217-224114`](20261217-224114/) | `3473216` | clean | 2.0.0 → 2.1.0 | 0/0 | 234 | 2030/1/2031 | pass | 71538 | 8484 | 7.7 | 2.7 | 15 | 0 | **green** |
| [`20261210-233338`](20261210-233338/) | `91832f5` | clean | 0.1.0 → 2.0.0 | 0/0 | 230 | 1970/1/1971 | pass | 69942 | 8242 | 7.8 | 2.7 | 15 | 0 | **green** |
| [`20261209-220337`](20261209-220337/) | `a51983c` | clean | 0.1.0 | 0/0 | 229 | 1960/1/1961 | pass | 69622 | 8206 | 7.7 | 2.7 | 15 | 0 | **green** |
| [`20261209-193206`](20261209-193206/) | `179ef2c` | clean | 0.1.0 | 0/0 | 229 | 1960/1/1961 | pass | 69612 | 8202 | 7.8 | 2.7 | 17 | 2 | **green** |
| [`20261208-105055`](20261208-105055/) | `88bcdd8` | clean | 0.1.0 | 0/0 | 223 | 1902/1/1903 | pass | 68088 | 8039 | 7.7 | 2.7 | 15 | 0 | **green** |
| [`20261110-130352`](20261110-130352/) | `d8ce97c` | clean | 0.1.0 | 0/0 | 131 | 726/1/727 | skip | 29566 | 3736 | 7.1 | 2.7 | 15 | 0 | **green** |
| [`20261110-130020`](20261110-130020/) | `6e81fa8` | clean | 0.1.0 | 0/0 | 131 | 726/1/727 | skip | 29563 | 3735 | 7.1 | 2.7 | 17 | 1 | **green** |

## Test suite

**2031 cases** — 2030 passed, 0 failed, 1 skipped. The generated inventory
[`20261217-224114/test-cases.md`](20261217-224114/test-cases.md) is the authority on which cases existed at this run;
`docs/test-cases.md` is that same list at HEAD.

Moved **1971 → 2031** since the previous run.

**1 case(s) reported a `skip`.** A skip is counted in the total and never in `passed`, and at
the release gate it is NOT EVALUATED rather than passed (`automated-tests-§3`).

## Lint

**0 warnings / 0 errors over 234 files** (`luacheck .`).

Read that figure with its scope attached: `.luacheckrc` excludes 6 path(s) from it — `libs/`, `tests/_kit/`, `docs/audits/`, `docs/reviews/`, `docs/revendor/`, `_dev/` —
so nothing under them is in the count above. A `0/0` that never moves is partly a statement about
what was never looked at, which is why the exclusions are NAMED here on every run rather than left
to whoever thinks to open `.luacheckrc`.

## Perf

**9 scenarios** from `tests/perf.lua`; the measurements are in
[`20261217-224114/perf.json`](20261217-224114/perf.json).

| `scenario` | `iters` | `ms/iter` | `notes/iter` | `bytes/iter` |
|---|---|---|---|---|
| `logAuraCaptureOff` | 4000 | 0.01491 | 0.00 | 0.2 |
| `logAuraCaptureOn` | 4000 | 0.01766 | 2.00 | 0.2 |
| `logAuraDiffCaptureOff` | 4000 | 0.00489 | 0.00 | 0.2 |
| `logAuraDiffCaptureOn` | 4000 | 0.00644 | 1.00 | 0.2 |
| `logCast` | 4000 | 0.00207 | 0.00 | 0.0 |
| `busyFight` | 4000 | 0.02766 | 0.00 | 0.2 |
| `logPaint` | 4000 | 0.11393 | 0.00 | 3928.2 |
| `logPaintIdle` | 4000 | 0.00283 | 0.00 | 0.0 |
| `logPlaceIdle` | 4000 | 0.01138 | 0.00 | 0.2 |

`perf` never fails a run and never blocks a commit — it is recorded, read and compared, not
thresholded (`performance-§9`). It does gate the **tag** (`automated-tests-§3`).

## Complexity watch list

Current as of [`20261217-224114`](20261217-224114/) — **this run's measurement, not its diff.** Max CCN **15** across 8484
functions, **0** of them warned on; 14 file(s) in the 1000–1500 band and 0 over the 1500 cap
(`layout-§1`).

Every row below is generated from this run's own `lizard` output. **The `Disposition` column is
the one authored cell in this file** (`automated-tests-§4`, *the one boundary*): it is carried
forward verbatim while its entry is unchanged, and left **blank** when the entry is new — a blank
cell is this file saying something crossed and nobody has ruled on it yet.

### Functions `lizard` warned on

| Function | CCN | Location | Disposition |
|---|---|---|---|

None.

### Files by `layout-§1` band

| Band | File | LOC | Disposition |
|---|---|---|---|
| 1000–1500 (on notice) | `locales/enUS.lua` | 1453 | accepted: a flat string table, one key per line, not tangle. Carried forward at the 2.1.0 release run (second release run: 2.0.0, 2.1.0). |
| 1000–1500 (on notice) | `modules/Hud.lua` | 1465 | watch: the title bar and footer peeled to modules/Hud_Chrome.lua (CT-16, 1441 lines after); grew 15 lines with the perf fixes (PF-CT-01, PF-CT-02) and 9 more by 2.1.0 (1465, 35 under the cap); the next named seam goes before it nears the cap. Carried forward at the 2.1.0 release run (second release run: 2.0.0, 2.1.0). |
| 1000–1500 (on notice) | `modules/RaceWindow.lua` | 1362 | watch: a window shell (build, placement, docking, view); grew 1309 to 1362 by 2.1.0 (the fold, the fade and the locked grip); peel a named seam, as Hud_Chrome.lua did for the HUD, if it grows toward the cap. Carried forward at the 2.1.0 release run (second release run: 2.0.0, 2.1.0). |
| 1000–1500 (on notice) | `modules/RaceWindow_States.lua` | 1291 | accepted: six bodies, each a self-contained builder and updater; split per body if it grows toward the cap. Carried forward at the 2.1.0 release run (second release run: 2.0.0, 2.1.0). |
| 1000–1500 (on notice) | `modules/Results.lua` | 1225 | watch: a window shell (build, list, detail placement, footer, row menu); grew 1163 to 1225 by 2.1.0 (the fold and the fade); peel a named seam if it grows toward the cap. Carried forward at the 2.1.0 release run (second release run: 2.0.0, 2.1.0). |
| 1000–1500 (on notice) | `modules/Results_Fights.lua` | 1135 | accepted: the filter bar and its fight table in one view; split the filter bar out if it grows toward the cap. Carried forward at the 2.1.0 release run (second release run: 2.0.0, 2.1.0). |
| 1000–1500 (on notice) | `modules/Results_Insights.lua` | 1100 | accepted: one stats pass feeding its cards and chart sections; split per section if it grows toward the cap. Carried forward at the 2.1.0 release run (second release run: 2.0.0, 2.1.0). |
| 1000–1500 (on notice) | `modules/Results_Table.lua` | 1248 | accepted: the pooled sortable list plus its small drawing helpers; move the helpers out if it grows toward the cap. Carried forward at the 2.1.0 release run (second release run: 2.0.0, 2.1.0). |
| 1000–1500 (on notice) | `modules/Results_Timeline.lua` | 1129 | accepted: split the drawing helpers out if it grows toward the cap. Carried forward at the 2.1.0 release run (second release run: 2.0.0, 2.1.0). |
| 1000–1500 (on notice) | `modules/Style.lua` | 1041 | accepted: the shared look the windows draw with (fonts, colors, title-bar geometry and controls); split the controls out if it grows toward the cap. Carried forward at the 2.1.0 release run (second release run: 2.0.0, 2.1.0). |
| 1000–1500 (on notice) | `tests/test_combat_log.lua` | 1082 | accepted: a test file, one case per behavior; split by topic if it grows toward the cap. Carried forward at the 2.1.0 release run (second release run: 2.0.0, 2.1.0). |
| 1000–1500 (on notice) | `tests/test_race.lua` | 1035 | accepted: a test file, one case per behavior; split by topic if it grows toward the cap. Carried forward at the 2.1.0 release run (second release run: 2.0.0, 2.1.0). |
| 1000–1500 (on notice) | `tests/test_race_window.lua` | 1293 | accepted: a test file, one case per behavior; split by topic if it grows toward the cap. Carried forward at the 2.1.0 release run (second release run: 2.0.0, 2.1.0). |
| 1000–1500 (on notice) | `tests/test_results_table.lua` | 1040 | accepted: a test file, one case per behavior; split by topic if it grows toward the cap. Carried forward at the 2.1.0 release run (second release run: 2.0.0, 2.1.0). |

`lizard` counts every `and`/`or` short-circuit as a decision, so in Lua a run of
`t.k = rec.k or D.k` defaulting lines scores high with no visible branching at all: a large CCN
here usually means *this function defaults or guards a lot of fields* rather than *this function
is tangled*, and the two want different fixes (`performance-§10`).

