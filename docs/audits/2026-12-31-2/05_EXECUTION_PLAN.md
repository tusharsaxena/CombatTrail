# 05: Execution plan, Ka0s Combat Trail

Audited on 2026-12-31 against the Ka0s WoW Addon Standard **v2.154.0** (sibling checkout `../WowAddonStandards` at `e0d5927ba4b214e60a2c6542a2f2ed0e1246ba60`). 3 root deviations (2 Medium, 1 Low), 7 with the four dependents of CT-24, all MUST: the same figures as
`02_DEVIATIONS.md`. The owner has said yes to every step.

Every step runs `lua tests/run.lua` on both clients and `luacheck .` through `ka0s-bounded` before its commit. Each
commit subject opens with the ID.

| Step | ID | Rule | Work | Done when |
|---|---|---|---|---|
| 1.1 | CT-26 | options-ui-§36 | The two rows draw a text box. Built by the settings step, under its own question id. | The new `test_lanes_page` case is green and opening the tabs prints nothing. |
| 1.2 | CT-24 (with a, b, c, d) | localization-§6, §3, §7 | Add `tests/test_locale.lua`, see it fail, then clean up and add the two TOC notes. | The suite is green, and putting `Icons` back in `enUS_Lanes.lua` turns it red. |
| 2.1 | CT-25 | performance-§13 | Pin the figures of the one-pass result in a case. | The case is green before any change to the pass. |
| 2.2 | CT-25 | performance-§13 | Step the two passes behind the loading sign. | The case of 2.1 still holds, and `tests/test_disabled.lua` stays green with a pass under way. |
| 2.3 | CT-25 | performance-§13 | Budget checks at 500 and 1000 fights, `docs/performance.md`, a smoke row. | `tests/perf.lua` exits 0 with the 1000-fight check in. |

The release is held by CT-25 and CT-26 until they are built.
