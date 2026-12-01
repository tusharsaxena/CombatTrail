# 04 Execution plan

Milestone M2 of Ka0sAddonsCommonTasks `docs/2026-12-01-REVENDOR_LIBKA0S_V1_124/`. One item for this addon.

| Item | What | Commit subject |
|---|---|---|
| RV124A-CT | `followgrowth`: the four item hovers follow `GameTooltip` through `Tip.FollowGrowth` after `Style.PlaceBody` | `RV124A-CT: ...` |

Steps, in order:

1. Characterization test in `tests/test_tooltip_place.lua`, green on the old code: on the kit's fake screen a body
   tooltip placed right of its window and then grown past the screen keeps its first point when nothing follows it.
2. New-behavior tests, red on the old code: followed (`Style.FollowTip`), the grown tooltip re-places 2 px left of the
   window, level with the row, and a hide ends the follow; a version 1 copy or no library follows nothing and never
   hooks the tooltip; the gear view's slot, the Gear and Talents cell, the Usage row and the compare's used-item line
   each follow `GameTooltip` once, by the hovered element, after it is placed.
3. `modules/Style.lua`: `Style.FollowTip`, feature-detected. One call after `Style.PlaceBody` in
   `Results_Gear.lua`, `Results_Loadout.lua`, `Results_Compare.lua` and `Results_Usage.lua`.
4. Gate (both kit profiles, luacheck 0/0, the seed tool's tests, perf, the 1500-line cap), `docs/test-cases.md`
   regenerated, the README test badge, `docs/tooltips.md`, smoke check SM-CT-T17, this bundle.

No icon is drawn, so the `LibKa0s icons:` line and the prune are unchanged.
