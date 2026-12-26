# CombatTrail: checklist, 2026-12-26

Standard v2.142.0 (WowAddonStandards master 10ff37b, clean sibling checkout at origin master). HEAD d3b4a3f on master when checked; the bump's Step 2 then added 9e9587d (REL: complexity: split Fights.Facets and Retention.StoreBytes under CCN 15), the commit the release battery measured. Last tag 2.1.0-release (2026-12-17), 46 commits since. Run as `/dev-copilot:bump-version`'s Step 0b.

| Id | Check | State | Evidence |
|---|---|---|---|
| releasing-§2.B1 | Clean, current default branch | pass | `master` = default; `branch.dirty` empty (the untracked `docs/pre-release-checklist/` record left out); after `git fetch`, 0 ahead / 0 behind origin/master |
| releasing-§2.B2 | Vendored LibKa0s is the newest tag | pass | `CLAUDE.md:65` v1.142.0 = newest remote tag v1.142.0 (byte-identity half rides B4) |
| releasing-§2.B3 | Standard reference current | pass | three places present (TOC `## X-Standard:` `CombatTrail.toc:12`, README badge, CLAUDE.md compliance section); quirks stamps 2.142.0 = current |
| releasing-§2.B4 | Four-suite battery | owed | owed — Step 2 (bump-version's battery decides both halves; commit gate not run here) |
| releasing-§2.B5 | Interface numbers current | pass | `CombatTrail.toc` `## Interface: 120107, 16001`, shape matches roster `retail+forever`; Retail 120107 confirmed by the owner (`interface=120107`, 00_PLAN ruling 2026-12-26); Forever 16001 = clients-§1 table; README badges Midnight 12.1.7 / Forever 1.60.1, `badges_match: true` |
| releasing-§2.B6 | Quirks catalogs current | pass | `docs/midnight-quirks.md` and `docs/forever-quirks.md` both expected, present, stamped 2.142.0 |
| releasing-§2.B7 | Dual-client load check | pass | SM-CT-L13 `docs/smoke-tests.md:111`: `Retail: owner reported pass (2026-12-25); Forever: owner reported pass (2026-12-25)`; both cleared, dated on or after 2026-12-17 |
| releasing-§2.B8 | No smoke debt since tag | pass | 24 checks new since 2.1.0-release, `smoke.blocking` empty (SM-CT-M26 `ruled passed (owner, 2026-12-26)`) |
| releasing-§2.B9 | No open critical/high bug | pass | `timeout 30 gh issue list --repo tusharsaxena/CombatTrail --state open --label bug --label severity:critical`, then `severity:high`: both empty |
| releasing-§2.B10 | Changed schema has upgrade test | n/a | `NS.SCHEMA_VERSION` 14 at tag and HEAD (`core/Database.lua:77`); `schema.changed: false` |
| releasing-§2.B11 | Changed hot paths have fresh capture | n/a | diffs from 2.1.0-release read: no OnUpdate body, combat-event handler or tooltip fill changed in own files (Results/Retention caches, icon crop in the style path, open timers, sample data in MockFights/MockRotations); vendored `DebugLogTiming` OnUpdate is debug-gated (`libs/LibKa0s/DebugLogTiming.lua:202-209`) |
| releasing-§2.B12 | Version named everywhere | owed | owed — Step 4 (TOC 2.1.0 = tag version) |
| releasing-§2.B13 | No doc drift outside README | pass | report-only analysis: the earlier same-day pass at a5e66b5 was clean; the four commits since (5d10a98, 3c95b1a, 2fee136, d3b4a3f) keep counts in step (`docs/testing.md` 2062/2052 = `docs/test-cases.md` Total, `tests/test_docs.lua` gate), add `docs/pre-release-checklist/<date>/` to the Documentation map and to the test's FROZEN list, and amend SM-CT-M16 for the 12.1.7 loadout; comment citations and doc links resolve |
| releasing-§2.B14 | CurseForge page matches repo | owed | owed — after the bump (`/dev-copilot:wow-update-curseforge-project apply`); published (`## X-Curse-Project-ID: 1864863`), `docs/curseforge.json` present at HEAD |
| releasing-§2.B15 | Test and sim re-look | owed | owed — Step 1b |
| releasing-§2.B16 | README passes wow-readme check | pass | 254 lines; the only README change since the same-day full pass is the Tests badge 2060 → 2062 (= `docs/test-cases.md` Total); Usage rows unchanged: Getting started 205, The lanes 113, The DPS HUD 218, The Combat Sequence 100, The Results window 153, Fight details 129, Race mode 193, Test mode, sim and looks 145, config line 24, total 1280 |
| releasing-§2.W1 | Older smoke debt | warn | 317 older checks open (blank), themes below |
| releasing-§2.W2 | Open lesser bugs and enhancements | warn | bug severity:medium 1 (#14 Retail: BM hunter pet damage credited to the free spec pet, not the tamed pet); severity:low 0; enhancement 2 (#8 Race mode on WoW Forever if target dummies are added, #1 Target, Focus and Party 1-5 lanes) |
| releasing-§2.W3 | Screenshots older than the look | warn | `media/screenshots/` last 2026-12-13; visual commits since: 10b3f82 (icon art cropped 0.08), ef702b7 (window titles), fb3086b/d8ebe00 (LibKa0s v1.138.0/v1.142.0 looks, new Callout rows). Fix: `/dev-copilot:wow-screenshot-showcase` |
| releasing-§2.W4 | Nothing for players changed | pass | `pkgmeta.nothing_for_players: false` (core/, modules/, settings/, libs/LibKa0s/, README.md, TOC changed) |

### B8: checks new since 2.1.0-release (all cleared)

SM-CT-L12, SM-CT-L13, SM-CT-M26, SM-CT-RM104 to SM-CT-RM106, SM-CT-PL1 to SM-CT-PL11, SM-CT-IC1 to SM-CT-IC7 (24; `why`: new since tag).

### W1: older open checks (317, blank), by theme

- Probe SM-CT-P (9), Lanes/load SM-CT-L (9), Notes SM-CT-N (25), Fights SM-CT-F (20), HUD SM-CT-H (22)
- Combat Sequence SM-CT-LG (25) and SM-CT-SQ (10), Results SM-CT-R (41), Timeline SM-CT-T (17)
- Settings/skin SM-CT-S (14), Misc SM-CT-M (5), Dummies SM-CT-D (13), Race mode SM-CT-RM (90)
- Skin rounds R4-CT-SM (7), R4-REV-SM (2), R5-CT-SM (5), R6-CT-SM (1), R7-CT-SM (2)

### B11: files changed since 2.1.0-release (91; 55 vendored)

Own files read: core/CoreSetup.lua (icon crop helpers), core/PerfSetup.lua (title string), modules/CombatLog.lua (dead export removed), modules/LaneRender.lua (`styleIcon` crop, style path), modules/RaceWindow.lua (open timer), modules/Results*.lua and modules/Retention.lua (caches, stepped size count), modules/MockFights.lua and modules/MockRotations.lua (12.1.7 sample loadout), settings/*.lua; none touches an OnUpdate body, a combat-event handler or a tooltip fill. Vendored: DebugLogTiming.lua OnUpdate (debug gate, :202-209), TooltipBlock.lua/TooltipBlockRoles.lua (no host block), Stepper.lua (paused in combat, C_Timer steps).

### Commits since 2.1.0-release

46 commits; see `03_VERSION.md`.
