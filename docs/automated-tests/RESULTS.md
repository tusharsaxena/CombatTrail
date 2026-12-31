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
| [`20270101-042630`](20270101-042630/) | `7b737d1` | clean | 2.2.0 → 2.3.0 | 0/0 | 240 | 2183/1/2184 | pass (budgets 69/69) | 75675 | 9055 | 7.6 | 2.7 | 15 | 0 | **green** |
| [`20261226-112235`](20261226-112235/) | `9e9587d` | clean | 2.1.0 → 2.2.0 | 0/0 | 235 | 2062/1/2063 | pass (budgets 55/55) | 72972 | 8677 | 7.7 | 2.7 | 15 | 0 | **green** |
| [`20261217-224114`](20261217-224114/) | `3473216` | clean | 2.0.0 → 2.1.0 | 0/0 | 234 | 2030/1/2031 | pass | 71538 | 8484 | 7.7 | 2.7 | 15 | 0 | **green** |
| [`20261210-233338`](20261210-233338/) | `91832f5` | clean | 0.1.0 → 2.0.0 | 0/0 | 230 | 1970/1/1971 | pass | 69942 | 8242 | 7.8 | 2.7 | 15 | 0 | **green** |
| [`20261209-220337`](20261209-220337/) | `a51983c` | clean | 0.1.0 | 0/0 | 229 | 1960/1/1961 | pass | 69622 | 8206 | 7.7 | 2.7 | 15 | 0 | **green** |
| [`20261209-193206`](20261209-193206/) | `179ef2c` | clean | 0.1.0 | 0/0 | 229 | 1960/1/1961 | pass | 69612 | 8202 | 7.8 | 2.7 | 17 | 2 | **green** |
| [`20261208-105055`](20261208-105055/) | `88bcdd8` | clean | 0.1.0 | 0/0 | 223 | 1902/1/1903 | pass | 68088 | 8039 | 7.7 | 2.7 | 15 | 0 | **green** |
| [`20261110-130352`](20261110-130352/) | `d8ce97c` | clean | 0.1.0 | 0/0 | 131 | 726/1/727 | skip | 29566 | 3736 | 7.1 | 2.7 | 15 | 0 | **green** |
| [`20261110-130020`](20261110-130020/) | `6e81fa8` | clean | 0.1.0 | 0/0 | 131 | 726/1/727 | skip | 29563 | 3735 | 7.1 | 2.7 | 17 | 1 | **green** |

## Test suite

**2184 cases** — 2183 passed, 0 failed, 1 skipped. The generated inventory
[`20270101-042630/test-cases.md`](20270101-042630/test-cases.md) is the authority on which cases existed at this run;
`docs/test-cases.md` is that same list at HEAD.

Moved **2063 → 2184** since the previous run.

**1 case(s) reported a `skip`.** A skip is counted in the total and never in `passed`, and at
the release gate it is NOT EVALUATED rather than passed (`automated-tests-§3`).

## Lint

**0 warnings / 0 errors over 240 files** (`luacheck .`).

Read that figure with its scope attached: `.luacheckrc` excludes 6 path(s) from it — `libs/`, `tests/_kit/`, `docs/audits/`, `docs/reviews/`, `docs/revendor/`, `_dev/` —
so nothing under them is in the count above. A `0/0` that never moves is partly a statement about
what was never looked at, which is why the exclusions are NAMED here on every run rather than left
to whoever thinks to open `.luacheckrc`.

## Perf

**9 scenarios** from `tests/perf.lua`; the measurements are in
[`20270101-042630/perf.json`](20270101-042630/perf.json).

| `scenario` | `iters` | `ms/iter` | `notes/iter` | `bytes/iter` |
|---|---|---|---|---|
| `logAuraCaptureOff` | 4000 | 0.01017 | 0.00 | 0.2 |
| `logAuraCaptureOn` | 4000 | 0.01082 | 2.00 | 0.2 |
| `logAuraDiffCaptureOff` | 4000 | 0.00426 | 0.00 | 0.2 |
| `logAuraDiffCaptureOn` | 4000 | 0.00460 | 1.00 | 0.2 |
| `logCast` | 4000 | 0.00144 | 0.00 | 0.0 |
| `busyFight` | 4000 | 0.02294 | 0.00 | 0.2 |
| `logPaint` | 4000 | 0.09252 | 0.00 | 3944.2 |
| `logPaintIdle` | 4000 | 0.00243 | 0.00 | 0.0 |
| `logPlaceIdle` | 4000 | 0.01000 | 0.00 | 0.2 |

**Frame budgets: 69 of 69 checks within budget** (`performance-§13`; the kit's
`perf_budget.lua`: ms against the budget times the machine factor, the other figures against
their ceilings).

| Check | Kind | Result | Figures |
|---|---|---|---|
| `resultsOpen` | open | ok | `ms=37.089/100 bytes=7637885/7780100 api=5686/5812 rows=0/1 frames=305/312 widgets=0` |
| `resultsReopen` | transition | ok | `ms=2.343/32 bytes=174879/176700 api=228/229 rows=19/20 frames=0/0 widgets=0` |
| `resultsTabInsights` | transition | ok | `ms=0.530/32 bytes=6661/7500 api=58/59 rows=0/0 frames=0/0 widgets=0` |
| `resultsTabBack` | transition | ok | `ms=2.215/32 bytes=176872/180100 api=241/245 rows=19/20 frames=0/0 widgets=0` |
| `insightsFilter` | repaint | ok | `ms=0.834/32 bytes=16782/17900 api=30/31 rows=0/0 frames=0/0 widgets=0` |
| `insightsPass` | step | ok | `ms=3.013/10 bytes=977048/997000 api=1414/1443 rows=0/0 steps=19 frames=0/0 widgets=0` |
| `insightsLanding` | repaint | ok | `ms=7.964/32 bytes=355754/362900 api=1734/1769 rows=0/0 frames=0/0 widgets=0` |
| `resultsSort` | repaint | ok | `ms=2.877/32 bytes=137642/140200 api=184/185 rows=19/20 frames=0/0 widgets=0` |
| `resultsFilter` | repaint | ok | `ms=7.960/32 bytes=360374/369200 api=410/473 rows=19/20 frames=0/0 widgets=0` |
| `resultsGroup` | repaint | ok | `ms=2.775/32 bytes=141535/145700 api=273/276 rows=19/20 frames=0/0 widgets=0` |
| `resultsScroll` | transition | ok | `ms=1.882/32 bytes=55725/88800 api=221/305 rows=19/20 frames=0/0 widgets=0` |
| `resultsScroll1000` | transition | ok | `ms=2.478/32 bytes=50901/79900 api=199/273 rows=19/20 frames=0/0 widgets=0` |
| `resultsSort1000` | repaint | ok | `ms=4.459/32 bytes=222691/228300 api=184/185 rows=19/20 frames=0/0 widgets=0` |
| `resultsReopen1000` | transition | ok | `ms=2.523/32 bytes=175090/178300 api=228/232 rows=19/20 frames=0/0 widgets=0` |
| `resultsFilter1000` | repaint | ok | `ms=14.866/32 bytes=634941/652400 api=656/761 rows=19/20 frames=0/0 widgets=0` |
| `resultsGroup1000` | repaint | ok | `ms=3.167/32 bytes=128514/131000 api=229/234 rows=19/20 frames=0/0 widgets=0` |
| `resultsSelect1000` | transition | ok | `ms=3.255/32 bytes=382786/389200 api=502/510 rows=0/0 frames=4/8 widgets=0` |
| `resultsShowFight1000` | transition | ok | `ms=4.812/32 bytes=293850/306000 api=891/908 rows=38/39 frames=0/0 widgets=0` |
| `resultsTabInsights1000` | transition | ok | `ms=0.594/32 bytes=6661/7300 api=58/59 rows=0/0 frames=0/0 widgets=0` |
| `insightsFilter1000` | repaint | ok | `ms=4.541/32 bytes=24514/25600 api=30/31 rows=0/0 frames=0/0 widgets=0` |
| `insightsPass1000` | step | ok | `ms=3.012/10 bytes=1844821/1882800 api=2808/2865 rows=0/0 steps=38 frames=0/0 widgets=0` |
| `insightsLanding1000` | repaint | ok | `ms=9.519/32 bytes=390526/398400 api=2336/2383 rows=0/0 frames=0/0 widgets=0` |
| `resultsSelect` | transition | ok | `ms=4.481/32 bytes=356496/387800 api=496/507 rows=0/0 frames=0/8 widgets=0` |
| `resultsShowFight` | transition | ok | `ms=5.583/32 bytes=380408/396400 api=915/933 rows=38/39 frames=0/0 widgets=0` |
| `resultsViewArrow` | transition | ok | `ms=4.231/32 bytes=321437/325800 api=552/559 rows=19/20 frames=1/1 widgets=0` |
| `resultsFold` | transition | ok | `ms=0.114/32 bytes=5512/6600 api=26/27 rows=0/0 frames=0/0 widgets=0` |
| `resultsUnfold` | transition | ok | `ms=3.275/32 bytes=190800/222200 api=310/384 rows=19/20 frames=0/0 widgets=0` |
| `timelineOpen` | open | ok | `ms=33.240/100 bytes=19661803/20007900 api=4799/4908 rows=0/0 frames=1470/1504 widgets=0` |
| `timelineReopen` | transition | ok | `ms=1.364/32 bytes=98043/100200 api=9/12 rows=0/0 frames=0/0 widgets=0` |
| `timelineZoom` | transition | ok | `ms=7.459/32 bytes=1208491/1232700 api=1528/1559 rows=0/0 frames=0/0 widgets=0` |
| `compareOpen` | open | ok | `ms=4.400/100 bytes=904903/1135100 api=705/1164 rows=0/0 frames=38/39 widgets=0` |
| `compareReopen` | transition | ok | `ms=0.650/32 bytes=43085/44100 api=112/115 rows=0/0 frames=0/0 widgets=0` |
| `gearOpen` | open | ok | `ms=3.133/100 bytes=808358/907000 api=701/1077 rows=0/0 frames=23/26 widgets=0` |
| `gearReopen` | transition | ok | `ms=0.822/32 bytes=80280/81900 api=64/66 rows=0/0 frames=0/0 widgets=0` |
| `hudShow` | open | ok | `ms=2.865/100 bytes=625740/718700 api=244/244 rows=0 frames=50/51 widgets=0` |
| `hudFold` | transition | ok | `ms=0.963/32 bytes=40166/41000 api=146/149 rows=0/0 frames=0/0 widgets=0` |
| `hudUnfold` | transition | ok | `ms=1.027/32 bytes=42154/43100 api=158/162 rows=0/0 frames=0/0 widgets=0` |
| `logWindowOpen` | open | ok | `ms=2.366/100 bytes=526620/659900 api=231/236 rows=0 frames=39/40 widgets=0` |
| `logWindowRefresh` | repaint | ok | `ms=0.175/32 bytes=2340/3500 api=35/36 rows=0 frames=0/0 widgets=0` |
| `logWindowFold` | transition | ok | `ms=1.032/32 bytes=46013/47000 api=161/165 rows=0/0 frames=0/0 widgets=0` |
| `logWindowUnfold` | transition | ok | `ms=0.979/32 bytes=46996/48000 api=150/153 rows=0/0 frames=0/0 widgets=0` |
| `raceWindowOpen` | open | ok | `ms=2.467/100 bytes=533442/542100 api=339/343 rows=0 frames=39/40 widgets=0` |
| `raceWindowRefresh` | repaint | ok | `ms=0.231/32 bytes=7514/8600 api=92/94 rows=0 frames=0/0 widgets=0` |
| `raceWindowFold` | transition | ok | `ms=0.415/32 bytes=10796/11100 api=102/105 rows=0/0 frames=0/0 widgets=0` |
| `raceWindowUnfold` | transition | ok | `ms=0.323/32 bytes=11079/11400 api=96/98 rows=0/0 frames=0/0 widgets=0` |
| `generalPageFirstDraw` | open | ok | `ms=0.620/100 bytes=340971/343500 api=3/4 rows=0 frames=6/7 widgets=25/26` |
| `generalTabAppearance` | transition | ok | `ms=1.217/32 bytes=525415/589100 api=2/3 rows=0 frames=0/0 widgets=48/49` |
| `generalTabKeybindings` | transition | ok | `ms=0.646/32 bytes=269225/273300 api=12/13 rows=0 frames=0/0 widgets=20/21` |
| `lanesPageFirstDraw` | open | ok | `ms=0.856/100 bytes=341840/347400 api=2/3 rows=0 frames=8/9 widgets=22/23` |
| `lanesTabIgnoredspells` | transition | ok | `ms=0.743/32 bytes=212568/216900 api=2/3 rows=0 frames=0/0 widgets=18/19` |
| `lanesBannerSwitch` | transition | ok | `ms=0.856/32 bytes=237776/408400 api=1/2 rows=0 frames=0/0 widgets=21/22` |
| `historyPageFirstDraw` | open | ok | `ms=0.908/100 bytes=455965/463900 api=2/3 rows=0 frames=7/8 widgets=33/34` |
| `historyTabUsage` | transition | ok | `ms=0.803/32 bytes=185049/353200 api=2/3 rows=0 frames=0/0 widgets=16/17` |
| `historyTabTrainingdummies` | transition | ok | `ms=1.628/32 bytes=627394/638700 api=128/131 rows=0 frames=0/0 widgets=58/60` |
| `historyTabNewbesttoast` | transition | ok | `ms=0.840/32 bytes=191746/192800 api=2/3 rows=0 frames=0/0 widgets=17/18` |
| `racePageFirstDraw` | open | ok | `ms=1.079/100 bytes=377968/384300 api=2/3 rows=0 frames=6/7 widgets=25/26` |
| `raceTabScoringrules` | transition | ok | `ms=1.269/32 bytes=548480/558200 api=2/3 rows=0 frames=0/0 widgets=38/39` |
| `historyTabHistory` | transition | ok | `ms=4.102/32 bytes=155567/155700 api=503/514 rows=0 frames=0/0 widgets=12/13` |
| `storeBytesCount` | step | ok | `ms=4.540/10 bytes=254631/259800 api=0/0 rows=0 steps=36 frames=0/0 widgets=0` |
| `reportDiag` | frame | ok | `ms=6.454/32 bytes=405266/411900 api=1568/1691 rows=0 frames=17/18 widgets=0` |
| `reportDiagCold` | frame | ok | `ms=3.169/32 bytes=153022/162000 api=646/656 rows=0 frames=0/0 widgets=0` |
| `reportIgnoreList` | frame | ok | `ms=0.223/32 bytes=5281/199200 api=14/70 rows=0 frames=0/18 lines=4/5 widgets=0` |
| `reportDummyShow` | frame | ok | `ms=0.192/32 bytes=4225/6100 api=3/4 rows=0 frames=0/0 lines=2/3 widgets=0` |
| `reportRaceIgnore` | frame | ok | `ms=1.383/32 bytes=7285/10100 api=14/15 rows=0 frames=0/0 lines=7/8 widgets=0` |
| `testModeStart` | transition | ok | `ms=14.953/32 bytes=993889/1039800 api=2222/2272 rows=38/39 frames=0/0 widgets=0` |
| `testModeStop` | transition | ok | `ms=0.700/32 bytes=35774/38200 api=146/151 rows=0/0 frames=0/0 widgets=0` |
| `testRaceSwitch` | transition | ok | `ms=13.248/32 bytes=1480988/1549000 api=2510/2566 rows=57/59 frames=39/40 widgets=0` |
| `simStart` | transition | ok | `ms=3.094/32 bytes=652613/669100 api=270/280 rows=0/20 frames=37/38 widgets=0` |
| `simStop` | transition | ok | `ms=0.408/32 bytes=32901/44900 api=47/50 rows=0/0 frames=0/0 widgets=0` |

`perf` never fails a run and never blocks a commit — it is recorded, read and compared, not
thresholded (`performance-§9`). It does gate the **tag** (`automated-tests-§3`).

## Complexity watch list

Current as of [`20270101-042630`](20270101-042630/) — **this run's measurement, not its diff.** Max CCN **15** across 9055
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
| 1000–1500 (on notice) | `locales/enUS.lua` | 1272 | tracked: CT-12, owner tusharsaxena, a flat string table, split by feature at 1480. |
| 1000–1500 (on notice) | `modules/Hud.lua` | 1492 | peel next: 1492, 8 under the cap, after a43588a added 27 lines of debug coverage. The title bar and footer went to modules/Hud_Chrome.lua (CT-16); the next seam goes before the next change that adds lines here (a candidate: the section "the fight, heard on the bus"). Re-ruled from "watch" at the 2.3.0 release run. |
| 1000–1500 (on notice) | `modules/RaceWindow.lua` | 1365 | watch: a window shell (build, placement, docking, view); grew 1309 to 1362 by 2.1.0 (the fold, the fade and the locked grip) and to 1365 by 2.2.0; unchanged at 2.3.0. Peel a named seam, as Hud_Chrome.lua did for the HUD, if it grows toward the cap. |
| 1000–1500 (on notice) | `modules/RaceWindow_States.lua` | 1290 | tracked: CT-12, owner tusharsaxena, split at 1400 lines (the seam: a file per body). |
| 1000–1500 (on notice) | `modules/Results.lua` | 1300 | watch: a window shell (build, list, detail placement, footer, row menu); grew 1163 to 1225 by 2.1.0 (the fold and the fade), to 1292 by 2.2.0 (the PL-R caches and open timers) and to 1300 by 2.3.0, 200 under the cap. Peel a named seam if it grows toward the cap. |
| 1000–1500 (on notice) | `modules/Results_Fights.lua` | 1264 | tracked: CT-12, owner tusharsaxena, split at 1400 lines (the seam: the filter bar out). |
| 1000–1500 (on notice) | `modules/Results_Insights.lua` | 1315 | tracked: CT-12, owner tusharsaxena, split at 1400 lines (the seam: a file per section). |
| 1000–1500 (on notice) | `modules/Results_Table.lua` | 1292 | tracked: CT-12, owner tusharsaxena, split at 1400 lines (the seam: the drawing helpers out). |
| 1000–1500 (on notice) | `modules/Results_Timeline.lua` | 1131 | tracked: CT-12, owner tusharsaxena, split at 1400 lines (the seam: the drawing helpers out). |
| 1000–1500 (on notice) | `modules/Style.lua` | 1013 | tracked: CT-12, owner tusharsaxena, split at 1400 lines (the seam: the title-bar controls out). |
| 1000–1500 (on notice) | `tests/test_combat_log.lua` | 1082 | tracked: CT-12, owner tusharsaxena, split at 1400 lines (the seam: by topic). |
| 1000–1500 (on notice) | `tests/test_race.lua` | 1035 | tracked: CT-12, owner tusharsaxena, split at 1400 lines (the seam: by topic). |
| 1000–1500 (on notice) | `tests/test_race_window.lua` | 1293 | tracked: CT-12, owner tusharsaxena, split at 1400 lines (the seam: by topic). |
| 1000–1500 (on notice) | `tests/test_results_table.lua` | 1339 | tracked: CT-12, owner tusharsaxena, split at 1400 lines (the seam: by topic). |

`lizard` counts every `and`/`or` short-circuit as a decision, so in Lua a run of
`t.k = rec.k or D.k` defaulting lines scores high with no visible branching at all: a large CCN
here usually means *this function defaults or guards a lot of fields* rather than *this function
is tangled*, and the two want different fixes (`performance-§10`).

