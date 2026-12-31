# 02: Deviations, Ka0s Combat Trail

Audited on 2026-12-31 against the Ka0s WoW Addon Standard **v2.153.1** (sibling checkout `../WowAddonStandards` at `2a41941c8c3a2b9353ee26bb52b428234448a5c8`). Prefix **`CT-`**. New IDs start at CT-24.

Grades are impact, not rule strength. **High**: a player, their saved data or their session is hit today.
**Medium**: reachable and degraded. **Low**: a latent risk, a convention or a test or doc gap. **Info**: an
observation. A Low row that fails a MUST still names the MUST.

## Tally

| Basis | High | Medium | Low | Info | Total | MUST failures |
|---|---|---|---|---|---|---|
| **Headline: roots only** | 0 | 1 | 1 | 0 | **2** | **2** |
| **Including dependents** | 0 | 1 | 5 | 0 | **6** | **6** |

The four dependents all come from CT-24. The three ratified register rows are not counted. **Verdict: minor
deviations.** CT-25 is a MUST graded Medium, so it blocks a release under releasing-§2.B17 until it is fixed or
the owner records it as a deviation.

## Roots

| ID | Rule | Strength | Grade | Description | Fix direction |
|---|---|---|---|---|---|
| CT-25 | performance-§13 (*The budgets*; *Work that does not fit is stepped*) | MUST | Medium | Changing a filter on the Results window's Insights tab reads every stored fight in the frame of the click. With 1000 stored fights that took 37 to 94 ms in this audit's probe (the slowest of ten clicks, six rounds), against a 16 ms budget that the kit doubles to 32. A player can reach it: *Maximum stored fights* defaults to 500 and goes to 1000, or to no limit. The addon knows it: `docs/performance.md` lists it as an open item for the owner to rule on, but no register row records a decision. At the default 500 fights it sits at the edge, 31 to 43 ms in seven runs. | Work the figures out in steps through LibKa0s-Stepper-1.0 while the tab keeps its last figures under the library's loading state, and add the 1000-fight check. |
| CT-24 | localization-§6 (*The gates read the union*) | MUST | Low | The enUS strings are split over four files, and no test reads them. Nothing checks for a key in two files, a key nothing reads, or a missing key, so the four dependents below arrived unseen. No player sees a wrong word today: the repeated keys have the same text, and no key is missing. | One new suite, `tests/test_locale.lua`, reading every enUS file from the TOC, and the clean-up it asks for. |

## Dependents

| ID | Derived from | Rule | Strength | Grade | Description |
|---|---|---|---|---|---|
| CT-24a | CT-24 | localization-§6 (*Every key lives in exactly one file*); anti-patterns #94 | MUST | Low | `Icons` and `Ticks` are defined in both `locales/enUS.lua` and `locales/enUS_Lanes.lua`. Two more keys are defined twice in one file: `Single target` and `%+.1f%% vs best`. |
| CT-24b | CT-24 | localization-§3 (no keys nothing reads) | MUST | Low | Five keys in `locales/enUS.lua` are read by nothing: the old Defaults tooltip of the Lanes page, the color tooltip of the removed burst columns, *Right-click a fight for options*, and the two long *Best:* sentences. |
| CT-24c | CT-24 | localization-§7 (*Guarded*) | MUST | Low | The addon's suite never calls the kit's glyph guard. A sweep by hand found no character outside the guard's safe set. |
| CT-24d | CT-24 | localization-§6 (*Load order*) | MUST | Low | The TOC lines of `enUS_Insights.lua` and `enUS_Lanes.lua` carry no `LOAD-BEARING` note. The order itself is right and `tests/test_loadorder.lua` holds it. |

## The 2026-12-30 deviations, read again

| ID | Now |
|---|---|
| CT-01 | Closed. `tests/test_disabled.lua` records timers, OnUpdate scripts and named frames, and holds every main window and both lanes down. |
| CT-03 | Closed. Skin, Schema, Compat, Charts, Stepper and Tooltip each have a case in `tests/test_surface_parity.lua`. |
| CT-09 | Closed. The three sites read `LAYERS.LEVEL`. |
| CT-12 | Closed. The eleven rows read `tracked: CT-12` with an owner and a split line. |
| CT-20 | Closed. The five titles read `Combat Trail · <View>`, with a case for them. |
| CT-21 | Closed. The three fade tooltips are the library's. |
| CT-22 | Closed. The nine named transitions have checks, all under their count ceilings. |
| CT-23 | Closed. Zoom in, zoom out and help draw from the catalog and are declared. |
