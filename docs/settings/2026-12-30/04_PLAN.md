Status: building
Lenses: coverage, layout, words

# Settings review 2026-12-30: plan

## Rulings

The owner answered every decision "yes, as recommended" on 2026-12-31. The answers are kept in
`docs/pre-release-checklist/attempt.json`, under the ids below.

| Decision | Question id | Recommended | Ruling | Date |
|---|---|---|---|---|
| D-1 | `SETTINGS:gap:modules/LaneRender.lua:line-thickness` | build | build, as recommended | 2026-12-31 |
| D-2 | `SETTINGS:gap:docs/settings-panel.md:fixed-by-design` | fixed | fixed, as recommended | 2026-12-31 |
| D-3 | `SETTINGS:words:lanes/General` | fix | fix, as recommended | 2026-12-31 |
| D-4 | `SETTINGS:words:lanes/Size and position` | fix | fix, as recommended | 2026-12-31 |
| D-5 | `SETTINGS:words:lanes/Icons` | fix | fix, as recommended | 2026-12-31 |
| D-6 | `SETTINGS:words:lanes/Background and border` | fix | fix, as recommended | 2026-12-31 |
| D-7 | `SETTINGS:words:lanes/Ticks and labels` | fix | fix, as recommended | 2026-12-31 |
| D-8 | `SETTINGS:words:lanes/Visibility` | fix | fix, as recommended | 2026-12-31 |
| D-9 | `SETTINGS:words:hud/Behavior` | fix | fix, as recommended | 2026-12-31 |
| D-10 | `SETTINGS:words:hud/Layout` | fix | fix, as recommended | 2026-12-31 |
| D-11 | `SETTINGS:words:hud/Clock and figures` | fix | fix, as recommended | 2026-12-31 |
| D-12 | `SETTINGS:words:hud/Damage chart` | fix | fix, as recommended | 2026-12-31 |
| D-13 | `SETTINGS:words:hud/Spell rows` | fix | fix, as recommended | 2026-12-31 |
| D-14 | `SETTINGS:words:hud/Window` | fix | fix, as recommended | 2026-12-31 |
| D-15 | `SETTINGS:words:sequence/General` | fix | fix, as recommended | 2026-12-31 |
| D-16 | `SETTINGS:words:sequence/Docked drawer` | fix | fix, as recommended | 2026-12-31 |
| D-17 | `SETTINGS:words:sequence/Detached window` | fix | fix, as recommended | 2026-12-31 |
| D-18 | `SETTINGS:words:sequence/Order and display` | fix | fix, as recommended | 2026-12-31 |
| D-19 | `SETTINGS:words:sequence/What to show` | fix | fix, as recommended | 2026-12-31 |
| D-20 | `SETTINGS:words:sequence/Storage` | fix | fix, as recommended | 2026-12-31 |
| D-21 | `SETTINGS:words:sequence/Results window` | fix | fix, as recommended | 2026-12-31 |
| D-22 | `SETTINGS:words:history/Recording filters` | fix | fix, as recommended | 2026-12-31 |
| D-23 | `SETTINGS:words:history/History` | fix | fix, as recommended | 2026-12-31 |
| D-24 | `SETTINGS:words:history/Results window` | fix | fix, as recommended | 2026-12-31 |
| D-25 | `SETTINGS:words:history/New-best toast` | fix | fix, as recommended | 2026-12-31 |
| D-26 | `SETTINGS:words:race/General` | fix | fix, as recommended | 2026-12-31 |
| D-27 | `SETTINGS:words:race/End of the race` | fix | fix, as recommended | 2026-12-31 |
| D-28 | `SETTINGS:words:race/Scoring rules` | fix | fix, as recommended | 2026-12-31 |
| D-29 | `SETTINGS:words:race/Race window` | fix | fix, as recommended | 2026-12-31 |

## Final layout

Worked out from the rulings, before any code. Every decision was ruled as recommended, so the target panel of
`03_PROPOSAL.md` stands whole and no condition or fallback applies. No row moves and no tab is added, split or folded.

| Tab | Section | Rows before | Rows after | Sections |
|---|---|---|---|---|
| Lanes > Icons | Glow | 5 | 6 (Glow thickness (px), after the threshold) | 3 |
| Lanes > Ticks and labels | Now line | 4 | 5 (Now line width (px), after Show now line) | 4 |

Every other tab keeps its rows, its sections and their order. All stay within options-ui-§34's limits.

## Claude's calls

- The missing default sentences are ruled with each tab's wording, not as a question of their own.
- Graying a row that has no effect is part of its tab's wording, because the *Needs ...* sentence and the gray row go together.
- The now line and the glow are one question: they are the same gap on the same surface.
- The library's own words are not asked. Sibling reviews of the same day already raised them.
- General gets no question: its rows are the library's, and the audit's CT-21 covers the Window tab.
- Folding *Show DPS HUD in combat* into *Show the HUD* stays a side finding, as the 2026-12-09 rework left it.
- The word decisions land in one commit, not one per tab: their pages share the locale file and one suite, and each commit needs the full gate on both clients. The ledger still closes them one by one.
- *Frame by name* and *Spacing (px)* are hidden, not grayed, when *Anchor* does not use them: they already were, and `03_PROPOSAL.md` was wrong to say they stay live.
- On WoW Forever the tooltips of *HUD scale*, *Show title*, *Show footer* and *Show DPS HUD in combat* leave out the Race window and the race, which that client does not have (clients-§4).
- WoW Forever keeps its own sentence in *HUD refresh interval*, *Never purge a fight that holds a best* and *Toast a fight's new best*, with the default added, as the proposal ruled for these tabs.
- *Maximum saved sequences* stays live while saving is off: it also bounds what is already saved.

## Ledger

The *Commit* column gives the start of the commit's subject.

| Decision | Findings | Ruling | Files | Test | Smoke row | Status | Commit |
|---|---|---|---|---|---|---|---|
| D-1 | SC-1, SC-2 | build | `modules/LaneRender.lua`, `settings/Lanes.lua`, `defaults/Profile.lua` | `test_lane_render`, `test_lanes_page` | SM-CT-N28, SM-CT-N29 | done | SET-1 |
| D-2 | SC-3 to SC-36, and the title bar | fixed | `docs/settings-panel.md` | none, documentation only | none | done | SET-2 |
| D-3 | SR-1 | fix | `settings/Lanes.lua`, the locale files | `test_settings_words` | SM-CT-S25 | done | SET-3 |
| D-4 | SR-2 | fix | `settings/Lanes.lua`, the locale files | `test_settings_words` | SM-CT-S25 | done | SET-3 |
| D-5 | SR-3 | fix | `settings/Lanes.lua`, the locale files | `test_settings_words` | SM-CT-S25 | done | SET-3 |
| D-6 | SR-4 | fix | `settings/Lanes.lua`, the locale files | `test_settings_words` | SM-CT-S25 | done | SET-3 |
| D-7 | SR-5 | fix | `settings/Lanes.lua`, the locale files | `test_settings_words` | SM-CT-S25 | done | SET-3 |
| D-8 | SR-6 | fix | `settings/Lanes.lua`, the locale files | `test_settings_words` | SM-CT-S25 | done | SET-3 |
| D-9 | SR-7 | fix | `settings/Hud.lua`, the locale files | `test_settings_words` | SM-CT-S26 | done | SET-3 |
| D-10 | SR-8 | fix | `settings/Hud.lua`, the locale files | `test_settings_words` | SM-CT-S26 | done | SET-3 |
| D-11 | SR-9 | fix | `settings/Hud.lua`, the locale files | `test_settings_words` | SM-CT-S26 | done | SET-3 |
| D-12 | SR-10 | fix | `settings/Hud.lua`, the locale files | `test_settings_words` | SM-CT-S26 | done | SET-3 |
| D-13 | SR-11 | fix | `settings/Hud.lua`, the locale files | `test_settings_words` | SM-CT-S26 | done | SET-3 |
| D-14 | SR-12 | fix | `settings/Hud.lua`, the locale files | `test_settings_words` | SM-CT-S26 | done | SET-3 |
| D-15 | SR-13 | fix | `settings/Log.lua`, the locale files | `test_settings_words` | SM-CT-S27 | done | SET-3 |
| D-16 | SR-14 | fix | `settings/Log.lua`, the locale files | `test_settings_words` | SM-CT-S27 | done | SET-3 |
| D-17 | SR-15 | fix | `settings/Log.lua`, the locale files | `test_settings_words` | SM-CT-S27 | done | SET-3 |
| D-18 | SR-16 | fix | `settings/Log.lua`, the locale files | `test_settings_words` | SM-CT-S27 | done | SET-3 |
| D-19 | SR-17 | fix | `settings/Log.lua`, the locale files | `test_settings_words` | SM-CT-S27 | done | SET-3 |
| D-20 | SR-18 | fix | `settings/Log.lua`, the locale files | `test_settings_words` | SM-CT-S27 | done | SET-3 |
| D-21 | SR-19 | fix | `settings/Log.lua`, the locale files | `test_settings_words` | SM-CT-S27 | done | SET-3 |
| D-22 | SR-20 | fix | `settings/History.lua`, the locale files | `test_settings_words` | SM-CT-S28 | done | SET-3 |
| D-23 | SR-21 | fix | `settings/History.lua`, the locale files | `test_settings_words` | SM-CT-S28 | done | SET-3 |
| D-24 | SR-22 | fix | `settings/History.lua`, the locale files | `test_settings_words` | SM-CT-S28 | done | SET-3 |
| D-25 | SR-23 | fix | `settings/History.lua`, the locale files | `test_settings_words` | SM-CT-S28 | done | SET-3 |
| D-26 | SR-24 | fix | `settings/Race.lua`, the locale files | `test_settings_words` | SM-CT-S29 | done | SET-3 |
| D-27 | SR-25 | fix | `settings/Race.lua`, the locale files | `test_settings_words` | SM-CT-S29 | done | SET-3 |
| D-28 | SR-26 | fix | `settings/Race.lua`, the locale files | `test_settings_words` | SM-CT-S29 | done | SET-3 |
| D-29 | SR-27 | fix | `settings/Race.lua`, the locale files | `test_settings_words` | SM-CT-S29 | done | SET-3 |
