Status: awaiting rulings
Lenses: coverage, layout, words

# Settings review 2026-12-30: plan

## Rulings

None yet. Each decision is saved as a question of the `settings` step in `docs/pre-release-checklist/attempt.json`, under
the id below.

| Decision | Question id | Recommended | Ruling | Date |
|---|---|---|---|---|
| D-1 | `SETTINGS:gap:modules/LaneRender.lua:line-thickness` | build |  |  |
| D-2 | `SETTINGS:gap:docs/settings-panel.md:fixed-by-design` | fixed |  |  |
| D-3 | `SETTINGS:words:lanes/General` | fix |  |  |
| D-4 | `SETTINGS:words:lanes/Size and position` | fix |  |  |
| D-5 | `SETTINGS:words:lanes/Icons` | fix |  |  |
| D-6 | `SETTINGS:words:lanes/Background and border` | fix |  |  |
| D-7 | `SETTINGS:words:lanes/Ticks and labels` | fix |  |  |
| D-8 | `SETTINGS:words:lanes/Visibility` | fix |  |  |
| D-9 | `SETTINGS:words:hud/Behavior` | fix |  |  |
| D-10 | `SETTINGS:words:hud/Layout` | fix |  |  |
| D-11 | `SETTINGS:words:hud/Clock and figures` | fix |  |  |
| D-12 | `SETTINGS:words:hud/Damage chart` | fix |  |  |
| D-13 | `SETTINGS:words:hud/Spell rows` | fix |  |  |
| D-14 | `SETTINGS:words:hud/Window` | fix |  |  |
| D-15 | `SETTINGS:words:sequence/General` | fix |  |  |
| D-16 | `SETTINGS:words:sequence/Docked drawer` | fix |  |  |
| D-17 | `SETTINGS:words:sequence/Detached window` | fix |  |  |
| D-18 | `SETTINGS:words:sequence/Order and display` | fix |  |  |
| D-19 | `SETTINGS:words:sequence/What to show` | fix |  |  |
| D-20 | `SETTINGS:words:sequence/Storage` | fix |  |  |
| D-21 | `SETTINGS:words:sequence/Results window` | fix |  |  |
| D-22 | `SETTINGS:words:history/Recording filters` | fix |  |  |
| D-23 | `SETTINGS:words:history/History` | fix |  |  |
| D-24 | `SETTINGS:words:history/Results window` | fix |  |  |
| D-25 | `SETTINGS:words:history/New-best toast` | fix |  |  |
| D-26 | `SETTINGS:words:race/General` | fix |  |  |
| D-27 | `SETTINGS:words:race/End of the race` | fix |  |  |
| D-28 | `SETTINGS:words:race/Scoring rules` | fix |  |  |
| D-29 | `SETTINGS:words:race/Race window` | fix |  |  |

## Final layout

Written from the rulings, before any code. Until then `03_PROPOSAL.md` holds the target panel.

## Claude's calls

- The missing default sentences are ruled with each tab's wording, not as a question of their own.
- Graying a row that has no effect is part of its tab's wording, because the *Needs ...* sentence and the gray row go together.
- The now line and the glow are one question: they are the same gap on the same surface.
- The library's own words are not asked. Sibling reviews of the same day already raised them.
- General gets no question: its rows are the library's, and the audit's CT-21 covers the Window tab.
- Folding *Show DPS HUD in combat* into *Show the HUD* stays a side finding, as the 2026-12-09 rework left it.

## Ledger

Filled once the rulings are in.

| Decision | Findings | Ruling | Files | Test | Smoke row | Status | Commit |
|---|---|---|---|---|---|---|---|
