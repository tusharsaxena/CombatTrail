# Analysis — 20261208-105055

- **Addon:** CombatTrail 0.1.0
- **Verdict:** green
- **Commit:** 88bcdd8 (feat/2026-12-08-collection-sweep), clean tree
- **Previous run:** 20261110-130352 (d8ce97c, 297 commits behind this one)

## Headline

Green on both kit profiles, and the first run that clears the release gate's complexity half: lint
0/0 over 223 files; 1902 passed, 1 skipped, 0 failed of 1903 on Retail and 1892 of 1893 on Forever;
perf at `pass` with nine offline scenarios; complexity at `pass` with zero functions above CCN 15
(Max CCN 15). The ten functions the 2026-12-08 audit found above the ceiling (CT-3) were brought
under it at 88bcdd8 by named helpers, with no behavior change. This run records; it is not a release.

## Suites

| Suite | Status | Result | Artifact | Moved since 20261110-130352 |
|---|---|---|---|---|
| lint | pass | 0 warnings / 0 errors in 223 files | [`lint.txt`](lint.txt) | 131 to 223 files |
| tests | pass | 1902 passed, 1 skipped, 0 failed, 1903 total (Retail); Forever, run by the runner with `KA0S_KIT_CLIENT=forever --suite tests --suite perf --no-bundle` at this commit: 1892 passed, 0 failed, 1 skipped, 1893 total | [`tests.txt`](tests.txt) · [`test-cases.md`](test-cases.md) | 727 to 1903 cases |
| perf | pass | 9 scenarios | [`perf.txt`](perf.txt) · [`perf.json`](perf.json) | skip to pass (`tests/perf.lua` now exists) |
| complexity | pass | see below | [`complexity.txt`](complexity.txt) | 0 warnings, unchanged at the bundle level |

| Metric | Value |
|---|---|
| Total NLOC | 68088 |
| Functions | 8039 |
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

**tests, the Forever profile.** The Forever figure is from the runner's own `--no-bundle` run at
88bcdd8 (stamp 20261208-110122, nothing written), as the playbook's dual-client step asks. It is not
an artifact in this bundle; `tests.txt` is the Retail run. That run's perf suite also passed, nine
scenarios.

## What moved

- **lint:** 131 to 223 files, still 0/0: the Race mode, Combat Sequence and Results work since d8ce97c.
- **tests:** 727 to 1903 cases on Retail. Among them the disabled-state conformance suite
  (`tests/test_disabled.lua`, CT-2) and the stub-surface parity suite (`tests/test_surface_parity.lua`,
  CT-4) of this sweep.
- **perf:** skip to pass. `tests/perf.lua` measures the Combat Sequence's capture and paint (the
  aura capture on and off, the aura diff on and off, a cast, a busy fight, the paint and the idle
  paint and placement). Timings are for orientation within this run only.
- **complexity:** the previous bundle's 0 warnings was measured at d8ce97c; between it and this run
  the sighted shadow had grown to 10 warnings (Max CCN 30), never recorded in a bundle. CT-3 cleared
  them, so this run reads 0 again with Max CCN 15, over 8039 functions where the last read 3736.

## Complexity watch list

**Functions `lizard` warned on:**

None.
