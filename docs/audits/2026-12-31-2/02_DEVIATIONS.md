# 02: Deviations, Ka0s Combat Trail

Audited on 2026-12-31 against the Ka0s WoW Addon Standard **v2.154.0** (sibling checkout `../WowAddonStandards` at `e0d5927ba4b214e60a2c6542a2f2ed0e1246ba60`). Prefix **`CT-`**. New IDs start at CT-26.

Grades are impact, not rule strength. **High**: a player, their saved data or their session is hit today.
**Medium**: reachable and degraded. **Low**: a latent risk, a convention or a test or doc gap. **Info**: an
observation. A Low row that fails a MUST still names the MUST.

## Tally

| Basis | High | Medium | Low | Info | Total | MUST failures |
|---|---|---|---|---|---|---|
| **Headline: roots only** | 0 | 2 | 1 | 0 | **3** | **3** |
| **Including dependents** | 0 | 2 | 5 | 0 | **7** | **7** |

The four dependents all come from CT-24. The three ratified register rows are not counted. **Verdict: minor
deviations.** CT-25 and CT-26 are MUSTs graded Medium, so each blocks a release under releasing-§2.B17 until it is fixed
or recorded. The owner has already said yes to all three fixes; none is built yet.

## Roots

| ID | Rule | Strength | Grade | Description | Fix direction | The owner's answer |
|---|---|---|---|---|---|---|
| CT-25 | performance-§13 | MUST | Medium | Changing a filter on the Results window's Insights tab reads every stored fight in the frame of the click. With 1000 stored fights that took 41 to 84 ms in this run's probe, against a 16 ms budget that the kit doubles to 32. At the default 500 fights it is inside the limit, 29 ms. | Work the figures out in steps behind the library's loading state. | `CT-25`: yes, before the release |
| CT-26 | options-ui-§36 (*A text row is AceGUI's own EditBox*) | MUST | Medium | *Frame by name* and *Label text* on the Lanes page name no control, so the library draws each as a dropdown with nothing in it and prints a line meant for the author in chat. Neither can be set from the panel, on both lanes and both clients. `/ct set` still works, so it is degraded and not lost. | `dialogControl = "EditBox"` on the two rows. | `SETTINGS:gap:settings/Lanes.lua:text-rows`: yes |
| CT-24 | localization-§6 (*The gates read the union*) | MUST | Low | The enUS strings are split over four files, and no test reads them for a key in two files, a key nothing reads or a missing key. No player sees a wrong word today. | One new suite, `tests/test_locale.lua`, and the clean-up it asks for. | `CT-24`: yes |

CT-26 is the finding the settings review of the same evening made as SR-1. It has an ID here so the audit's record is
whole; its question is not asked a second time.

## Dependents

| ID | Derived from | Rule | Strength | Grade | Description |
|---|---|---|---|---|---|
| CT-24a | CT-24 | localization-§6; anti-patterns #94 | MUST | Low | `Icons` and `Ticks` are defined in both `locales/enUS.lua` and `locales/enUS_Lanes.lua`. `Single target` and `%+.1f%% vs best` are defined twice in one file. |
| CT-24b | CT-24 | localization-§3 | MUST | Low | Five keys in `locales/enUS.lua` are read by nothing. |
| CT-24c | CT-24 | localization-§7 | MUST | Low | The addon's suite never calls the kit's glyph guard. |
| CT-24d | CT-24 | localization-§6 (*Load order*) | MUST | Low | The TOC lines of `enUS_Insights.lua` and `enUS_Lanes.lua` carry no `LOAD-BEARING` note. |

## Checked for v2.154.0 and clear

The save-box rule (standalone-windows, anti-pattern #151): no window box stores text without its own button, so no
`W.SaveBox` is owed, and no settings page builds one.
