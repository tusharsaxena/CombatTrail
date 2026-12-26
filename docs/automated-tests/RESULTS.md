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
| [`20261226-112235`](20261226-112235/) | `9e9587d` | clean | 2.1.0 → 2.2.0 | 0/0 | 235 | 2062/1/2063 | pass (budgets 55/55) | 72972 | 8677 | 7.7 | 2.7 | 15 | 0 | **green** |
| [`20261217-224114`](20261217-224114/) | `3473216` | clean | 2.0.0 → 2.1.0 | 0/0 | 234 | 2030/1/2031 | pass | 71538 | 8484 | 7.7 | 2.7 | 15 | 0 | **green** |
| [`20261210-233338`](20261210-233338/) | `91832f5` | clean | 0.1.0 → 2.0.0 | 0/0 | 230 | 1970/1/1971 | pass | 69942 | 8242 | 7.8 | 2.7 | 15 | 0 | **green** |
| [`20261209-220337`](20261209-220337/) | `a51983c` | clean | 0.1.0 | 0/0 | 229 | 1960/1/1961 | pass | 69622 | 8206 | 7.7 | 2.7 | 15 | 0 | **green** |
| [`20261209-193206`](20261209-193206/) | `179ef2c` | clean | 0.1.0 | 0/0 | 229 | 1960/1/1961 | pass | 69612 | 8202 | 7.8 | 2.7 | 17 | 2 | **green** |
| [`20261208-105055`](20261208-105055/) | `88bcdd8` | clean | 0.1.0 | 0/0 | 223 | 1902/1/1903 | pass | 68088 | 8039 | 7.7 | 2.7 | 15 | 0 | **green** |
| [`20261110-130352`](20261110-130352/) | `d8ce97c` | clean | 0.1.0 | 0/0 | 131 | 726/1/727 | skip | 29566 | 3736 | 7.1 | 2.7 | 15 | 0 | **green** |
| [`20261110-130020`](20261110-130020/) | `6e81fa8` | clean | 0.1.0 | 0/0 | 131 | 726/1/727 | skip | 29563 | 3735 | 7.1 | 2.7 | 17 | 1 | **green** |

## Test suite

**2063 cases** — 2062 passed, 0 failed, 1 skipped. The generated inventory
[`20261226-112235/test-cases.md`](20261226-112235/test-cases.md) is the authority on which cases existed at this run;
`docs/test-cases.md` is that same list at HEAD.

Moved **2031 → 2063** since the previous run.

**1 case(s) reported a `skip`.** A skip is counted in the total and never in `passed`, and at
the release gate it is NOT EVALUATED rather than passed (`automated-tests-§3`).

## Lint

**0 warnings / 0 errors over 235 files** (`luacheck .`).

Read that figure with its scope attached: `.luacheckrc` excludes 6 path(s) from it — `libs/`, `tests/_kit/`, `docs/audits/`, `docs/reviews/`, `docs/revendor/`, `_dev/` —
so nothing under them is in the count above. A `0/0` that never moves is partly a statement about
what was never looked at, which is why the exclusions are NAMED here on every run rather than left
to whoever thinks to open `.luacheckrc`.

## Perf

**9 scenarios** from `tests/perf.lua`; the measurements are in
[`20261226-112235/perf.json`](20261226-112235/perf.json).

| `scenario` | `iters` | `ms/iter` | `notes/iter` | `bytes/iter` |
|---|---|---|---|---|
| `logAuraCaptureOff` | 4000 | 0.01451 | 0.00 | 0.2 |
| `logAuraCaptureOn` | 4000 | 0.01483 | 2.00 | 0.2 |
| `logAuraDiffCaptureOff` | 4000 | 0.00605 | 0.00 | 0.2 |
| `logAuraDiffCaptureOn` | 4000 | 0.00546 | 1.00 | 0.2 |
| `logCast` | 4000 | 0.00170 | 0.00 | 0.0 |
| `busyFight` | 4000 | 0.03258 | 0.00 | 0.2 |
| `logPaint` | 4000 | 0.12808 | 0.00 | 3944.2 |
| `logPaintIdle` | 4000 | 0.00311 | 0.00 | 0.0 |
| `logPlaceIdle` | 4000 | 0.01310 | 0.00 | 0.2 |

**Frame budgets: 55 of 55 checks within budget** (`performance-§13`; the kit's
`perf_budget.lua`: ms against the budget times the machine factor, the other figures against
their ceilings).

| Check | Kind | Result | Figures |
|---|---|---|---|
| `resultsOpen` | open | ok | `ms=57.637/100 bytes=7648411/7780100 api=5802/5812 rows=0/1 frames=305/312 widgets=0` |
| `resultsReopen` | transition | ok | `ms=5.475/32 bytes=174879/176700 api=228/229 rows=19/20 frames=0/0 widgets=0` |
| `resultsTabInsights` | transition | ok | `ms=1.022/32 bytes=6466/7500 api=58/59 rows=0/0 frames=0/0 widgets=0` |
| `resultsTabBack` | transition | ok | `ms=6.407/32 bytes=176872/180100 api=241/245 rows=19/20 frames=0/0 widgets=0` |
| `insightsFilter` | repaint | ok | `ms=26.911/32 bytes=1263639/1286400 api=2678/2729 rows=0/0 frames=0/0 widgets=0` |
| `resultsSort` | repaint | ok | `ms=5.797/32 bytes=137546/140200 api=184/185 rows=19/20 frames=0/0 widgets=0` |
| `resultsFilter` | repaint | ok | `ms=15.057/32 bytes=363764/369200 api=466/473 rows=19/20 frames=0/0 widgets=0` |
| `resultsGroup` | repaint | ok | `ms=6.325/32 bytes=140075/145700 api=273/276 rows=19/20 frames=0/0 widgets=0` |
| `resultsScroll` | transition | ok | `ms=4.321/32 bytes=55725/88800 api=221/305 rows=19/20 frames=0/0 widgets=0` |
| `resultsScroll1000` | transition | ok | `ms=4.369/32 bytes=50901/79900 api=199/273 rows=19/20 frames=0/0 widgets=0` |
| `resultsSort1000` | repaint | ok | `ms=8.514/32 bytes=222563/228300 api=184/185 rows=19/20 frames=0/0 widgets=0` |
| `resultsReopen1000` | transition | ok | `ms=4.748/32 bytes=175090/178300 api=228/232 rows=19/20 frames=0/0 widgets=0` |
| `resultsFilter1000` | repaint | ok | `ms=22.258/32 bytes=639531/652400 api=746/761 rows=19/20 frames=0/0 widgets=0` |
| `resultsGroup1000` | repaint | ok | `ms=5.875/32 bytes=128334/131000 api=229/234 rows=19/20 frames=0/0 widgets=0` |
| `resultsSelect1000` | transition | ok | `ms=6.789/32 bytes=382602/389200 api=502/510 rows=0/0 frames=4/8 widgets=0` |
| `resultsShowFight1000` | transition | ok | `ms=8.690/32 bytes=293754/306000 api=891/908 rows=38/39 frames=0/0 widgets=0` |
| `resultsTabInsights1000` | transition | ok | `ms=1.724/32 bytes=6466/7300 api=58/59 rows=0/0 frames=0/0 widgets=0` |
| `resultsSelect` | transition | ok | `ms=7.715/32 bytes=356312/387800 api=496/507 rows=0/0 frames=0/8 widgets=0` |
| `resultsShowFight` | transition | ok | `ms=9.483/32 bytes=380472/396400 api=915/933 rows=38/39 frames=0/0 widgets=0` |
| `resultsViewArrow` | transition | ok | `ms=8.851/32 bytes=321117/325800 api=552/559 rows=19/20 frames=1/1 widgets=0` |
| `resultsFold` | transition | ok | `ms=0.596/32 bytes=5480/6600 api=26/27 rows=0/0 frames=0/0 widgets=0` |
| `resultsUnfold` | transition | ok | `ms=6.018/32 bytes=190800/222200 api=310/384 rows=19/20 frames=0/0 widgets=0` |
| `timelineOpen` | open | ok | `ms=48.370/100 bytes=19752491/20007900 api=4799/4908 rows=0/0 frames=1470/1504 widgets=0` |
| `timelineReopen` | transition | ok | `ms=2.413/32 bytes=98043/100200 api=9/12 rows=0/0 frames=0/0 widgets=0` |
| `compareOpen` | open | ok | `ms=6.020/100 bytes=942106/1135100 api=705/1164 rows=0/0 frames=38/39 widgets=0` |
| `compareReopen` | transition | ok | `ms=1.256/32 bytes=43085/44100 api=112/115 rows=0/0 frames=0/0 widgets=0` |
| `gearOpen` | open | ok | `ms=4.472/100 bytes=808358/907000 api=701/1077 rows=0/0 frames=23/26 widgets=0` |
| `gearReopen` | transition | ok | `ms=1.571/32 bytes=80280/81900 api=64/66 rows=0/0 frames=0/0 widgets=0` |
| `hudShow` | open | ok | `ms=4.876/100 bytes=627487/718700 api=244/244 rows=0 frames=50/51 widgets=0` |
| `logWindowOpen` | open | ok | `ms=4.581/100 bytes=509943/659900 api=194/236 rows=0 frames=39/40 widgets=0` |
| `logWindowRefresh` | repaint | ok | `ms=0.338/32 bytes=2420/3500 api=35/36 rows=0 frames=0/0 widgets=0` |
| `raceWindowOpen` | open | ok | `ms=3.636/100 bytes=534483/542100 api=339/343 rows=0 frames=39/40 widgets=0` |
| `raceWindowRefresh` | repaint | ok | `ms=0.913/32 bytes=7514/8600 api=92/94 rows=0 frames=0/0 widgets=0` |
| `generalPageFirstDraw` | open | ok | `ms=1.113/100 bytes=338235/343500 api=3/4 rows=0 frames=6/7 widgets=25/26` |
| `generalTabAppearance` | transition | ok | `ms=1.866/32 bytes=525469/589100 api=2/3 rows=0 frames=0/0 widgets=48/49` |
| `generalTabKeybindings` | transition | ok | `ms=1.636/32 bytes=269225/273300 api=12/13 rows=0 frames=0/0 widgets=20/21` |
| `lanesPageFirstDraw` | open | ok | `ms=1.172/100 bytes=341831/347400 api=2/3 rows=0 frames=8/9 widgets=22/23` |
| `lanesTabIgnoredspells` | transition | ok | `ms=1.669/32 bytes=212568/216900 api=2/3 rows=0 frames=0/0 widgets=18/19` |
| `lanesBannerSwitch` | transition | ok | `ms=1.778/32 bytes=401561/408400 api=1/2 rows=0 frames=0/0 widgets=21/22` |
| `historyPageFirstDraw` | open | ok | `ms=1.855/100 bytes=455965/463900 api=2/3 rows=0 frames=7/8 widgets=33/34` |
| `historyTabUsage` | transition | ok | `ms=1.397/32 bytes=185049/353200 api=2/3 rows=0 frames=0/0 widgets=16/17` |
| `historyTabTrainingdummies` | transition | ok | `ms=2.566/32 bytes=627394/638700 api=128/131 rows=0 frames=0/0 widgets=58/60` |
| `historyTabNewbesttoast` | transition | ok | `ms=1.490/32 bytes=191554/192800 api=2/3 rows=0 frames=0/0 widgets=17/18` |
| `racePageFirstDraw` | open | ok | `ms=1.302/100 bytes=377968/384300 api=2/3 rows=0 frames=6/7 widgets=25/26` |
| `raceTabScoringrules` | transition | ok | `ms=2.068/32 bytes=548480/558200 api=2/3 rows=0 frames=0/0 widgets=38/39` |
| `historyTabHistory` | transition | ok | `ms=7.783/32 bytes=155567/155700 api=503/514 rows=0 frames=0/0 widgets=12/13` |
| `storeBytesCount` | step | ok | `ms=4.781/10 bytes=219514/224200 api=0/0 rows=0 steps=35 frames=0/0 widgets=0` |
| `reportDiag` | frame | ok | `ms=7.149/32 bytes=352417/361400 api=779/799 rows=0 frames=17/18 widgets=0` |
| `reportDiagCold` | frame | ok | `ms=3.222/32 bytes=136723/152000 api=337/347 rows=0 frames=0/0 widgets=0` |
| `reportIgnoreList` | frame | ok | `ms=0.415/32 bytes=5283/199200 api=14/70 rows=0 frames=0/18 lines=4/5 widgets=0` |
| `reportDummyShow` | frame | ok | `ms=0.355/32 bytes=4362/6100 api=3/4 rows=0 frames=0/0 lines=2/3 widgets=0` |
| `reportRaceIgnore` | frame | ok | `ms=0.316/32 bytes=7285/10100 api=14/15 rows=0 frames=0/0 lines=7/8 widgets=0` |
| `testModeStart` | transition | ok | `ms=24.706/32 bytes=941632/950100 api=2175/2219 rows=38/39 frames=0/0 widgets=0` |
| `testRaceSwitch` | transition | ok | `ms=23.997/32 bytes=1462656/1463800 api=2463/2513 rows=57/59 frames=39/40 widgets=0` |
| `simStart` | transition | ok | `ms=8.913/32 bytes=632225/641900 api=269/271 rows=0/20 frames=37/38 widgets=0` |

`perf` never fails a run and never blocks a commit — it is recorded, read and compared, not
thresholded (`performance-§9`). It does gate the **tag** (`automated-tests-§3`).

## Complexity watch list

Current as of [`20261226-112235`](20261226-112235/) — **this run's measurement, not its diff.** Max CCN **15** across 8677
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
| 1000–1500 (on notice) | `locales/enUS.lua` | 1455 | accepted: a flat string table, one key per line, not tangle. Carried forward at the 2.2.0 release run, the third release run to accept it (2.0.0, 2.1.0, 2.2.0): owed a fix or a tracked deviation ID (anti-pattern #53). |
| 1000–1500 (on notice) | `modules/Hud.lua` | 1465 | watch: the title bar and footer peeled to modules/Hud_Chrome.lua (CT-16, 1441 lines after); grew 15 lines with the perf fixes (PF-CT-01, PF-CT-02) and 9 more by 2.1.0 (1465, 35 under the cap); the next named seam goes before it nears the cap. Carried forward at the 2.2.0 release run (third release run: 2.0.0, 2.1.0, 2.2.0). |
| 1000–1500 (on notice) | `modules/RaceWindow.lua` | 1365 | watch: a window shell (build, placement, docking, view); grew 1309 to 1362 by 2.1.0 (the fold, the fade and the locked grip); peel a named seam, as Hud_Chrome.lua did for the HUD, if it grows toward the cap. Carried forward at the 2.2.0 release run (third release run: 2.0.0, 2.1.0, 2.2.0). 1362 to 1365 by 2.2.0. |
| 1000–1500 (on notice) | `modules/RaceWindow_States.lua` | 1291 | accepted: six bodies, each a self-contained builder and updater; split per body if it grows toward the cap. Carried forward at the 2.2.0 release run, the third release run to accept it (2.0.0, 2.1.0, 2.2.0): owed a fix or a tracked deviation ID (anti-pattern #53). |
| 1000–1500 (on notice) | `modules/Results.lua` | 1292 | watch: a window shell (build, list, detail placement, footer, row menu); grew 1163 to 1225 by 2.1.0 (the fold and the fade); peel a named seam if it grows toward the cap. Carried forward at the 2.2.0 release run (third release run: 2.0.0, 2.1.0, 2.2.0). Grew 1225 to 1292 by 2.2.0 (the PL-R caches and open timers); still 208 under the cap. |
| 1000–1500 (on notice) | `modules/Results_Fights.lua` | 1264 | accepted: the filter bar and its fight table in one view; split the filter bar out if it grows toward the cap. Carried forward at the 2.2.0 release run, the third release run to accept it (2.0.0, 2.1.0, 2.2.0): owed a fix or a tracked deviation ID (anti-pattern #53). |
| 1000–1500 (on notice) | `modules/Results_Insights.lua` | 1144 | accepted: one stats pass feeding its cards and chart sections; split per section if it grows toward the cap. Carried forward at the 2.2.0 release run, the third release run to accept it (2.0.0, 2.1.0, 2.2.0): owed a fix or a tracked deviation ID (anti-pattern #53). |
| 1000–1500 (on notice) | `modules/Results_Table.lua` | 1292 | accepted: the pooled sortable list plus its small drawing helpers; move the helpers out if it grows toward the cap. Carried forward at the 2.2.0 release run, the third release run to accept it (2.0.0, 2.1.0, 2.2.0): owed a fix or a tracked deviation ID (anti-pattern #53). |
| 1000–1500 (on notice) | `modules/Results_Timeline.lua` | 1151 | accepted: split the drawing helpers out if it grows toward the cap. Carried forward at the 2.2.0 release run, the third release run to accept it (2.0.0, 2.1.0, 2.2.0): owed a fix or a tracked deviation ID (anti-pattern #53). |
| 1000–1500 (on notice) | `modules/Style.lua` | 1008 | accepted: the shared look the windows draw with (fonts, colors, title-bar geometry and controls); split the controls out if it grows toward the cap. Carried forward at the 2.2.0 release run, the third release run to accept it (2.0.0, 2.1.0, 2.2.0): owed a fix or a tracked deviation ID (anti-pattern #53). |
| 1000–1500 (on notice) | `tests/test_combat_log.lua` | 1082 | accepted: a test file, one case per behavior; split by topic if it grows toward the cap. Carried forward at the 2.2.0 release run, the third release run to accept it (2.0.0, 2.1.0, 2.2.0): owed a fix or a tracked deviation ID (anti-pattern #53). |
| 1000–1500 (on notice) | `tests/test_race.lua` | 1035 | accepted: a test file, one case per behavior; split by topic if it grows toward the cap. Carried forward at the 2.2.0 release run, the third release run to accept it (2.0.0, 2.1.0, 2.2.0): owed a fix or a tracked deviation ID (anti-pattern #53). |
| 1000–1500 (on notice) | `tests/test_race_window.lua` | 1293 | accepted: a test file, one case per behavior; split by topic if it grows toward the cap. Carried forward at the 2.2.0 release run, the third release run to accept it (2.0.0, 2.1.0, 2.2.0): owed a fix or a tracked deviation ID (anti-pattern #53). |
| 1000–1500 (on notice) | `tests/test_results_table.lua` | 1339 | accepted: a test file, one case per behavior; split by topic if it grows toward the cap. Carried forward at the 2.2.0 release run, the third release run to accept it (2.0.0, 2.1.0, 2.2.0): owed a fix or a tracked deviation ID (anti-pattern #53). |

`lizard` counts every `and`/`or` short-circuit as a decision, so in Lua a run of
`t.k = rec.k or D.k` defaulting lines scores high with no visible branching at all: a large CCN
here usually means *this function defaults or guards a lot of fields* rather than *this function
is tangled*, and the two want different fixes (`performance-§10`).

