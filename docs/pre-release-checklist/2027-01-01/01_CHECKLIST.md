# CombatTrail: checklist, 2027-01-01

Moment `check`, standard v2.154.0, HEAD 87622d9.

| Id | Check | State | Evidence |
|---|---|---|---|
| releasing-§2.B1 | Clean, current branch | pass | `git status --porcelain` empty at 87622d9; `git rev-list --count HEAD..origin/master` prints 0 after a fetch |
| releasing-§2.B2 | LibKa0s is the newest tag | pass | `CLAUDE.md:65` names v1.152.0, the newest remote tag; the vendor-sync suite is green in the gate |
| releasing-§2.B3 | Standard reference current | pass | the TOC line, the README badge and the `CLAUDE.md` section are there; both quirks stamps read 2.154.0, the current version |
| releasing-§2.B4 | Four-suite battery | pass | Gate at 87622d9: Retail 2183 passed, 1 skipped, 0 failed; Forever 2172 passed, 1 skipped, 0 failed; the same with `--jobs 4` in place of `--jobs auto`; luacheck 0/0 in 240 files; pytest 37 passed. Battery `docs/automated-tests/20270101-042630/` for 2.3.0: all four suites pass, 69 of 69 budgets, 0 functions above CCN 15, 0 blind, 0 crashed; its Forever pass has 0 failed; `holds --step tests --version 2.3.0` prints `holds` |
| releasing-§2.B5 | Interface numbers | pass | `CombatTrail.toc` has `120107, 16001`, equal to this run's `retail=` and `forever=` (found by command, not confirmed by the owner); the README badges match |
| releasing-§2.B6 | Quirks catalogs | pass | `docs/midnight-quirks.md` and `docs/forever-quirks.md`, both stamped 2.154.0 |
| releasing-§2.B7 | Clean load on each client | block | SM-CT-L13 `docs/smoke-tests.md:121`: both passes are dated 2026-12-25, before the tag (2026-12-26) |
| releasing-§2.B8 | Smoke checks since the last release | block | 50 of the 63 checks new or changed since the tag have a blank Result (listed below) |
| releasing-§2.B9 | No critical or high bug | pass | `gh issue list` with `bug` and `severity:critical`, then `severity:high`: both empty |
| releasing-§2.B10 | Upgrade test for a changed schema | n/a | `NS.SCHEMA_VERSION` is 14 at the tag and at HEAD (`core/Database.lua:77`). The diff of that file adds no migration step: it drops a test seam and adds two log lines |
| releasing-§2.B11 | Capture for changed hot paths | block | Code the lanes' `UNIT_SPELLCAST_*` handler runs changed since the tag (below). The newest capture, `docs/perf-analysis/20261210-125819` (7011d6f, 2026-12-10), is older. No waiver in the attempt file |
| releasing-§2.B12 | Version named everywhere | owed | at the bump; the TOC and the README's top row read 2.2.0 |
| releasing-§2.B13 | Docs match the code | pass | sync-docs' analysis, report only: no finding (what was read is below) |
| releasing-§2.B14 | CurseForge page | owed | `docs/curseforge.json` exists (project 1864863, `CombatTrail.toc:13`); after the bump, `/dev-copilot:wow-update-curseforge-project apply` |
| releasing-§2.B15 | Test and sim data re-look | pass | the battery's `ANALYSIS.md`, *Preview and simulation data*: Refreshed. `docs/test-sim/2026-12-31-3/03_FIX_LIST.md:3`: no open P1 |
| releasing-§2.B16 | README shape | pass | `wow-readme check`, no finding. 257 lines; Usage 1316 words of a 1500 cap: Getting started 205, The lanes 113, The DPS HUD 218, The Combat Sequence 107, The Results window 159, Fight details 136, Race mode 193, Test mode, sim and looks 161, configuration line 24 (`README.md:172`); no lead, no table |
| releasing-§2.B17 | No open Medium MUST deviation | block | CT-26 (Medium) in `docs/audits/2026-12-31-2/` is open by the letter of the rule: the code is fixed at HEAD, but no commit after the audit starts with `CT-26`. CT-25 and CT-24 are closed (below) |
| releasing-§2.B18 | Debug log coverage | pass | `docs/debug-coverage/2026-12-31-3/03_FIX_LIST.md`: nothing to fix, status closed; `holds --step debug` prints `holds` |
| releasing-§2.W1 | Older smoke debt | warn | 312 checks from earlier releases still open (below) |
| releasing-§2.W2 | Lesser bugs and enhancements | warn | 1 medium bug, #14 "Retail: BM hunter pet damage credited to the free spec pet, not the tamed pet"; 0 low; 2 enhancements, #1 "Add Target, Focus and Party 1-5 lanes" and #8 "Enable Race mode on WoW Forever if target dummies are added" |
| releasing-§2.W3 | Screenshots older than the look | warn | `media/screenshots/` last changed in 20bfcb2 (2026-12-27); visible changes came after (below). Showcase: captured at e43cb0f (2026-12-13), 71 UI commits since. Re-run /dev-copilot:wow-screenshot-showcase to refresh the screenshots. |
| releasing-§2.W4 | Nothing for players changed | pass | player files changed since the tag |
| releasing-§2.W5 | Seed lists current | warn | Retail is current at 12.1.7.71586 (`2026-12-30-retail`). Forever: the game build 1.60.1.71619 is current, but ForeverDB moved to v2026.12.31.378 after the last ruling on v2026.12.31.377 (`2027-01-01-forever`) |
| releasing-§2.W6 | Open Low MUST deviations | pass | none: CT-24 and its four dependents are closed (below) |
| releasing-§2.W7 | Noisy debug output | pass | no open row. Bundle counts: a normal session 170 to 173 lines on Retail and 132 to 138 on Forever; a steady state 0; the report 61 and 55 |

## B8: checks that block

| Check | Where | Client | Why | State |
|---|---|---|---|---|
| SM-CT-L9 | `docs/smoke-tests.md:117` | Both | its line changed since the tag | blank |
| SM-CT-L14 | `docs/smoke-tests.md:122` | Both | new since the tag | blank |
| SM-CT-L15 | `docs/smoke-tests.md:123` | Retail | new since the tag | blank |
| SM-CT-N15 | `docs/smoke-tests.md:143` | Both | its line changed since the tag | blank |
| SM-CT-N28 | `docs/smoke-tests.md:156` | Both | new since the tag | blank |
| SM-CT-N29 | `docs/smoke-tests.md:157` | Both | new since the tag | blank |
| SM-CT-H16 | `docs/smoke-tests.md:203` | Both | its line changed since the tag | blank |
| SM-CT-FD15 | `docs/smoke-tests.md:372` | Both | new since the tag | blank |
| SM-CT-FD16 | `docs/smoke-tests.md:373` | Both | new since the tag | blank |
| SM-CT-R46 | `docs/smoke-tests.md:438` | Both | new since the tag | blank |
| SM-CT-R48 | `docs/smoke-tests.md:440` | Retail | new since the tag | blank |
| SM-CT-R49 | `docs/smoke-tests.md:441` | Retail | new since the tag | blank |
| SM-CT-R50 | `docs/smoke-tests.md:442` | Retail | new since the tag | blank |
| SM-CT-R51 | `docs/smoke-tests.md:443` | Forever | new since the tag | blank |
| SM-CT-R52 | `docs/smoke-tests.md:444` | Forever | new since the tag | blank |
| SM-CT-T18 | `docs/smoke-tests.md:467` | Both | new since the tag | blank |
| SM-CT-S25 | `docs/smoke-tests.md:514` | Both | new since the tag | blank |
| SM-CT-S26 | `docs/smoke-tests.md:515` | Both | new since the tag | blank |
| SM-CT-S27 | `docs/smoke-tests.md:516` | Both | new since the tag | blank |
| SM-CT-S28 | `docs/smoke-tests.md:517` | Both | new since the tag | blank |
| SM-CT-S29 | `docs/smoke-tests.md:518` | Retail | new since the tag | blank |
| SM-CT-S30 | `docs/smoke-tests.md:519` | Both | new since the tag | blank |
| SM-CT-M23 | `docs/smoke-tests.md:547` | Retail | its line changed since the tag | blank |
| SM-CT-M27 | `docs/smoke-tests.md:551` | Both | new since the tag | blank |
| SM-CT-M28 | `docs/smoke-tests.md:552` | Both | new since the tag | blank |
| SM-CT-M29 | `docs/smoke-tests.md:553` | Both | new since the tag | blank |
| SM-CT-M30 | `docs/smoke-tests.md:554` | Retail | new since the tag | blank |
| SM-CT-M31 | `docs/smoke-tests.md:555` | Both | new since the tag | blank |
| SM-CT-RM52 | `docs/smoke-tests.md:682` | Retail | its line changed since the tag | blank |
| SM-CT-RM71 | `docs/smoke-tests.md:701` | Retail | its line changed since the tag | blank |
| SM-CT-PL12 | `docs/smoke-tests.md:768` | Both | new since the tag | blank |
| SM-CT-FB1 | `docs/smoke-tests.md:794` | Both | new since the tag | blank |
| SM-CT-FB2 | `docs/smoke-tests.md:795` | Both | new since the tag | blank |
| SM-CT-FB3 | `docs/smoke-tests.md:796` | Both | new since the tag | blank |
| SM-CT-FB4 | `docs/smoke-tests.md:797` | Both | new since the tag | blank |
| SM-CT-FB5 | `docs/smoke-tests.md:798` | Retail | new since the tag | blank |
| SM-CT-FB6 | `docs/smoke-tests.md:799` | Both | new since the tag | blank |
| SM-CT-FB7 | `docs/smoke-tests.md:800` | Both | new since the tag | blank |
| SM-CT-DL1 | `docs/smoke-tests.md:808` | Both | new since the tag | blank |
| SM-CT-DL2 | `docs/smoke-tests.md:809` | Both | new since the tag | blank |
| SM-CT-DL3 | `docs/smoke-tests.md:810` | Both | new since the tag | blank |
| SM-CT-DL4 | `docs/smoke-tests.md:811` | Both | new since the tag | blank |
| SM-CT-DL5 | `docs/smoke-tests.md:812` | Both | new since the tag | blank |
| SM-CT-DL6 | `docs/smoke-tests.md:813` | Both | new since the tag | blank |
| SM-CT-DL7 | `docs/smoke-tests.md:814` | Both | new since the tag | blank |
| SM-CT-DL8 | `docs/smoke-tests.md:815` | Both | new since the tag | blank |
| SM-CT-DL9 | `docs/smoke-tests.md:816` | Retail | new since the tag | blank |
| SM-CT-DL10 | `docs/smoke-tests.md:817` | Both | new since the tag | blank |
| SM-CT-DL11 | `docs/smoke-tests.md:818` | Both | new since the tag | blank |
| SM-CT-DL12 | `docs/smoke-tests.md:819` | Both | new since the tag | blank |

Cleared since the tag: SM-CT-MN8 (:346), SM-CT-FD13 (:370), SM-CT-FD14 (:371), SM-CT-R26 (:418), SM-CT-R47 (:439), SM-CT-S16 (:505), SM-CT-S23 (:512), SM-CT-S24 (:513), SM-CT-M22 (:546), SM-CT-RM94 (:708), SM-CT-PL10 (:766), SM-CT-FB8 (:801), SM-CT-FB9 (:802).

## B11: hot paths

Base: the tag 2.2.0-release, later than the newest capture. The diffs of the changed files were read.

Changed code that runs inside the cast handler (`hear`, `modules/LaneCasts.lua:217`), in normal play:

- `styleIcon` (`modules/LaneRender.lua:381`), for each icon a cast pushes: the glow's thickness is read from the new setting
  instead of a constant (8f4d8c0).
- `refused` and `tell` (`modules/LaneCasts.lua:205`, `:209`): the debug key is no longer joined on each refused cast, and a
  listener's error is handed over as it is (9861025).
- `judge` (`modules/Race.lua:626`), for a race's late casts: one debug argument (9861025).

All are small, and the cast ones should cost less than before. Not measured in game, and the offline suite does not stand in for that.

Also changed, but not what makes the row block: the logging in the combat start, combat end and encounter handlers
(`modules/Fight.lua`), the lane visibility answer (`modules/LaneVisibility.lua:168`), and the HUD's timed redraw (the damage
chart and the live number format), which an AceTimer drives.

Judged unchanged: the lanes' own `OnUpdate`, the `UNIT_AURA` handler (`modules/CombatLog.lua:600`), and the vendored
`libs/LibKa0s/` files, whose diffs add no `OnUpdate` or event registration.

## B13: what was read

- Counts: 2183 and 2172 cases in `docs/testing.md:136-138`, `docs/test-cases.md` and the README badge match today's runs.
- Slash parity: all 28 rows of `NS.COMMANDS` are in `docs/slash-dispatch.md` and in the README, and neither names another verb.
- The 17 bus messages are all in `docs/message-bus.md`; every addon file is in `docs/module-map.md` and the TOC; every `docs/` store is in the hub.
- Every relative link in the docs resolves. Each cited path that is not in this repo names another repo (DPS Race, Ka0sAddonsCommonTasks or a vendored quirks entry). No cited line is past its file's end.
- Dead exports: none. The members only a library-absent stand-in defines mirror the library's own.
- Not counted as drift: two comments, `modules/Retention.lua:321` and `:370`, still say `/ct diag` for `/ct diagnostics`. They cite no path, symbol or version.

## B17 and W6: the audit's rows

| Row | Grade | State | What was read |
|---|---|---|---|
| CT-25 | Medium | closed by 5a3831b | `modules/Results_Insights.lua:1276`: from 100 fights on, a filter change starts a stepped pass; the battery's `insightsFilter`, `insightsPass` and `insightsLanding` checks are inside their budgets |
| CT-26 | Medium | open | `settings/Lanes.lua:251` and `:369` both carry `dialogControl = "EditBox"`, so the rule is met. The commit is 35fb6b3, "SET-5: ...", which does not start with `CT-26`, and there is no waiver |
| CT-24, with CT-24a to CT-24d | Low | closed by e535dd9 | `tests/test_locale.lua:163` calls the glyph guard; 1525 enUS keys, none defined twice; the TOC notes are at `CombatTrail.toc:41` and `:44` |

## W3: visible changes since the screenshots

8eb384a (chart bars), a0c9d3e (When You Fight), 806515d and c97f1b6 (the live DPS and the damage chart), 24b504f (window titles),
0916295 (the timeline's marks), 8f4d8c0 (now line and glow), 1d07c2f and 35fb6b3 (settings pages).

## W1: older open checks (312)

- `SM-CT-P`: 9 (1-9)
- `SM-CT-L`: 8 (1-8)
- `SM-CT-N`: 24 (1-14, 16-23, 25-26)
- `SM-CT-F`: 20 (1-20)
- `SM-CT-H`: 21 (1-7, 9-15, 18-22, 24-25)
- `SM-CT-LG`: 25 (1-13, 15-26)
- `SM-CT-SQ`: 10 (2-11)
- `R4-CT-SM`: 7 (1-7)
- `R4-REV-SM`: 2 (1-2)
- `R5-CT-SM`: 5 (1-5)
- `R6-CT-SM`: 1 (1)
- `R7-CT-SM`: 2 (1-2)
- `SM-CT-R`: 41 (1-16, 18-25, 28-30, 32-45)
- `SM-CT-T`: 17 (1-17)
- `SM-CT-S`: 14 (1-8, 10-12, 14-15, 17)
- `SM-CT-M`: 5 (2-4, 7-8)
- `SM-CT-D`: 13 (1-13)
- `SM-CT-RM`: 88 (1-6, 8-21, 23-45, 47, 51, 53-70, 72-81, 83-85, 87-93, 96-99, 101)
