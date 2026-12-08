# 04 — Execution plan

The finding and change IDs are those in `01_FINDINGS.md` and `02_PROPOSED_CHANGES.md`. Work lands on the
current branch, `feat/2026-12-08-collection-sweep` (versioning-git). Every commit passes the commit gate:
both kit profiles green, luacheck 0/0, and the seed tests green. Nothing is pushed, merged or tagged
without the owner's instruction. Owner-declined proposals go to the collated declines document for later
review, never to an issue.

## M1 — Evidence first (done when `tests/test_disabled.lua` is green on both profiles and the inventory and badge moved with it)

| Task | Owner role | Implements | Files |
|---|---|---|---|
| T1.1 | test-author | C-01 / F-001 | `tests/test_disabled.lua` (new), `tests/run.lua` (`SUITES`), `docs/test-cases.md` (regenerated), `README.md` (badge), `docs/testing.md` (counts) |

**Checkpoint A:** the coordinator runs the new suite with one `MODULES` entry removed from
`core/LifecycleSetup.lua`, in a throwaway working copy, and confirms step 3 goes red. That edit is reverted
and never committed.

## M2 — Small behavior fixes (done when C-04 and C-05 land with their cases)

| Task | Owner role | Implements | Files |
|---|---|---|---|
| T2.1 | lua-fixer | C-04 / F-004 | `modules/Retention.lua`, `tests/test_retention.lua`, `docs/test-cases.md`, `README.md`, `docs/testing.md` |
| T2.2 | lua-fixer | C-05 / F-005 | `modules/Share.lua`, `modules/Format.lua`, `modules/Recorder.lua` (if `ClampNote` reuses the walk), `tests/test_share.lua`, `docs/test-cases.md`, `README.md`, `docs/testing.md` |

## M3 — Complexity and the HUD peel (done when the sighted complexity run reports 0 warnings and `modules/Hud.lua` has headroom)

| Task | Owner role | Implements | Files |
|---|---|---|---|
| T3.1 | lua-refactorer | C-03 / F-003 (+ `footer` from C-02) | `modules/Hud.lua`, `modules/Hud_Footer.lua` (new), `CombatTrail.toc`, `docs/module-map.md`, `docs/ARCHITECTURE.md` (module map) |
| T3.2 | lua-refactorer | C-02 (`Meter.ReadLive`, `liveFolded`) | `modules/Meter.lua`, `tests/test_meter.lua` (characterization first, if needed) |
| T3.3 | lua-refactorer | C-02 (`Strip.Draw`, `placeProfile`) | `modules/Hud_Chart.lua`, `modules/Hud_States.lua` |
| T3.4 | lua-refactorer | C-02 (`Style.TipGroup`, `Format.Trial`) | `modules/Style.lua`, `modules/Format.lua` |
| T3.5 | lua-refactorer | C-02 (`onSettings`, `mapped`) | `modules/RaceWindow.lua`, `modules/CombatLog.lua` |
| T3.6 | test-author | C-02 (`geometry`) | `tests/test_hud_idle_layout.lua` |

**Checkpoint B:** after T3.2 and T3.5 (the secret-handling paths), run `tests/perf.lua`. `logAura*`, `logCast`
and `busyFight` must stay at their current 0.0 to 0.2 bytes per iteration. Then run the in-client C-02 smoke
test on both clients before M4.

## M4 — Docs (done when the drift in F-006 and F-007 is gone)

| Task | Owner role | Implements | Files |
|---|---|---|---|
| T4.1 | docs | C-06 / F-006, F-007 | `docs/performance.md`, `tests/perf.lua` (comments), `CLAUDE.md` |

## M5 — Cross-addon (the sweep's, outside this review's code changes)

| Task | Owner role | Implements | Files |
|---|---|---|---|
| T5.1 | revendor | C-07 / F-008 | `libs/LibKa0s/` (whole folder), `tests/_kit/` (whole folder), `CLAUDE.md` provenance and declaration lines. One commit of its own. |

## Critical path and concurrency

- `docs/test-cases.md`, `README.md` and `docs/testing.md` are touched by **T1.1, T2.1 and T2.2**, so those
  must serialize. Regenerate the inventory once per commit, last.
- `modules/Format.lua` is touched by **T2.2 and T3.4**, so serialize them (T2.2 first).
- `modules/Hud.lua` is touched by **T3.1** only. The `footer` reduction rides inside the peel.
- `tests/perf.lua` is touched by **T4.1** (comments only). It can run in parallel with anything except a
  task that changes perf ceilings, and none does.
- `CLAUDE.md` is touched by **T4.1 and T5.1**, so serialize them (T5.1's provenance line first, if the
  sweep runs it).
- **Parallelizable:** T3.2, T3.3, T3.5 and T3.6 have disjoint file sets. T3.4 can join them once T2.2
  has landed.

## Commit strategy

One commit per task, in milestone order:

1. `tests: add the disabled-state conformance suite (slash-commands-§7) — F-001`
2. `fix(retention): the login and stand-up purge waits for combat — F-004`
3. `fix(share): cut an over-long line on a character boundary — F-005`
4. `refactor(hud): peel the footer into modules/Hud_Footer.lua — F-003`
5. `refactor(meter): name ReadLive's and liveFolded's decisions — F-002`
6. `refactor: bring Strip.Draw, placeProfile under CCN 16 — F-002`, and so on for T3.4 to T3.6
7. `docs: refresh logPaint, the perf runner's row count and CLAUDE.md's doc list — F-006, F-007`
8. (the sweep) `RV-CT: re-vendor LibKa0s <tag> — F-008`

Each message ends with the session's attribution lines.
