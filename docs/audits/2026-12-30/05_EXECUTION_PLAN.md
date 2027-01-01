# 05: Execution plan, Ka0s Combat Trail

Audited on 2026-12-30 against the Ka0s WoW Addon Standard **v2.153.1** (sibling checkout `../WowAddonStandards` at `2a41941c8c3a2b9353ee26bb52b428234448a5c8`). 8 root deviations, all Low, all MUST, no dependents: the same figures as `02_DEVIATIONS.md`.

Every step runs `lua tests/run.lua` on both clients and `luacheck .` through `ka0s-bounded` before its
commit. Each commit subject opens with the ID.

## Phase 1: tests and constants, nothing changes in game

| Step | ID | Rule | Work | Done when |
|---|---|---|---|---|
| 1.1 | CT-01 | slash-commands-§7 | Widen steps 1, 4 and 5 of the disabled suite. | Dropping any one window's or lane's `Suspend` turns the suite red. |
| 1.2 | CT-03 | testing-§8 | Six more parity cases. | Every adopted module has a case that names its grep. |
| 1.3 | CT-09 | frame-layering-§5 | Name three level offsets and gate the class. | No `SetFrameLevel` in `core/`, `modules/` or `settings/` ends in a bare number. |
| 1.4 | CT-22 | performance-§13 | Budget checks for the missing transitions. | `tests/perf.lua` exits 0 with them in, and `docs/performance.md` lists them. |

## Phase 2: the record

| Step | ID | Rule | Work | Done when |
|---|---|---|---|---|
| 2.1 | CT-12 | performance-§10 | Point eleven watch-list rows at CT-12, with an owner and a split line count. | No row reads "accepted" for a third release or more. |

## Phase 3: what a player sees, after the owner's answer

| Step | ID | Rule | Work | Done when |
|---|---|---|---|---|
| 3.1 | CT-20 | standalone-windows, *Title text* | Retitle five windows. | A case per window reads `Combat Trail · <View>`; the Race title is checked at 260 px in game. |
| 3.2 | CT-21 | options-ui-§24 | Use the library's fade tooltips. | A case compares the three tooltips with the library's. |
| 3.3 | CT-23 | library-stack-§8 | Draw zoom in, zoom out and help from the catalog. | The vendored-payload suite passes with the three names declared. |

Any step the owner declines becomes a row in `docs/ARCHITECTURE.md` § `## Documented deviations`.
