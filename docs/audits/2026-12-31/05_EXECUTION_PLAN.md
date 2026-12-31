# 05: Execution plan, Ka0s Combat Trail

Audited on 2026-12-31 against the Ka0s WoW Addon Standard **v2.153.1** (sibling checkout `../WowAddonStandards` at `2a41941c8c3a2b9353ee26bb52b428234448a5c8`). 2 root deviations (1 Medium, 1 Low), 6 with the four dependents of CT-24, all MUST: the same figures as `02_DEVIATIONS.md`.

Every step runs `lua tests/run.lua` on both clients and `luacheck .` through `ka0s-bounded` before its commit. Each
commit subject opens with the ID.

## Phase 1: strings and tests, nothing changes in game

| Step | ID | Rule | Work | Done when |
|---|---|---|---|---|
| 1.1 | CT-24 (with a, b, c, d) | localization-§6, §3, §7 | Add `tests/test_locale.lua`, see it fail on the four repeated and five unread keys, then remove them and add the two TOC notes. | The suite is green, and putting `Icons` back in `enUS_Lanes.lua` turns it red. |

## Phase 2: what a player feels, after the owner's answer

| Step | ID | Rule | Work | Done when |
|---|---|---|---|---|
| 2.1 | CT-25 | performance-§13 | Pin the figures of the one-pass result in a case. | The case is green before any change to the pass. |
| 2.2 | CT-25 | performance-§13 | Step the two passes behind the loading sign, canceled on a new filter, a hidden tab and the stand-down. | The case of 2.1 still holds, and `tests/test_disabled.lua` stays green with a pass under way. |
| 2.3 | CT-25 | performance-§13 | Budget checks at 500 and 1000 fights, `docs/performance.md`, a smoke row. | `tests/perf.lua` exits 0 with the 1000-fight check in. |

2.1 to 2.3 can be one commit. If the owner leaves CT-25, its row goes in `docs/ARCHITECTURE.md` § `## Documented
deviations` instead, and the release is no longer blocked by it.
