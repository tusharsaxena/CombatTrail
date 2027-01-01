# CombatTrail: release checklist, 2027-01-02

Last release: 2.2.0-release (2026-12-26), 106 commits since, merges included. HEAD 5998c548 on feat/2026-12-30-pre-release. Moment: check. Standard v2.154.0.

| Id | Check | State | Evidence |
|---|---|---|---|
| releasing-§2.B1 | Clean, current branch | pass | `git status --porcelain` empty; after `git fetch`, `git rev-list --count HEAD..origin/master` prints 0; on feat/2026-12-30-pre-release |
| releasing-§2.B2 | LibKa0s is the newest tag | pass | `CLAUDE.md:65` names v1.152.0, the newest remote tag; the vendor-sync suite is green in the gate at b7b5a95 |
| releasing-§2.B3 | Standard reference current | pass | the TOC line, the README badge and the `CLAUDE.md` section are there; both quirks stamps read 2.154.0, the current version |
| releasing-§2.B4 | Four-suite battery | pass | The gate at HEAD 5998c548, in a clone of that commit: Total: 0 warnings / 0 errors in 240 files; Retail 2183 passed, 0 failed, 1 skipped, 2184 total (4 shards); Forever 2172 passed, 0 failed, 1 skipped, 2173 total (4 shards). The battery, docs/automated-tests/20270101-042630 for 2.3.0, still covers the tree (`holds --step tests` prints `holds`): only documents changed since |
| releasing-§2.B5 | Interface numbers | pass | `CombatTrail.toc` has `120107, 16001`, equal to this run's `retail=` and `forever=` (found by command, not confirmed by the owner); the README badges match |
| releasing-§2.B6 | Quirks catalogs | pass | `docs/midnight-quirks.md` and `docs/forever-quirks.md`, both stamped 2.154.0 |
| releasing-§2.B7 | Clean load on each client | pass | SM-CT-L13 `docs/smoke-tests.md:121`: "Retail: owner reported pass (2027-01-01); Forever: owner reported pass (2027-01-01)", both after the tag (2026-12-26) |
| releasing-§2.B8 | Smoke checks since the last release | pass | all 63 checks new or changed since the tag are cleared; the helper's `smoke.blocking` is empty. The owner's word, recorded in 296fb8f |
| releasing-§2.B9 | No critical or high bug | pass | `gh issue list` with `bug` and `severity:critical`, then `severity:high`: both empty |
| releasing-§2.B10 | Upgrade test for a changed schema | n/a | `NS.SCHEMA_VERSION` is 14 at the tag and at HEAD (`core/Database.lua:77`). The diff of that file adds no migration step: it drops a test seam and adds two log lines |
| releasing-§2.B11 | Capture for changed hot paths | block (waived by the owner 2027-01-01: "skip perf") | Code the lanes' `UNIT_SPELLCAST_*` handler runs changed since the tag (below). The newest capture, `docs/perf-analysis/20261210-125819` (7011d6f, 2026-12-10), is older. The waiver is in the attempt file |
| releasing-§2.B12 | Version named everywhere | owed | at the bump; the TOC and the README's top row read 2.2.0 |
| releasing-§2.B13 | Docs match the code | pass | The sync-docs analysis was run over the whole addon again on 2027-01-02. What it found wrong in the live docs is fixed in the commits named below the table |
| releasing-§2.B14 | CurseForge page | owed | `docs/curseforge.json` exists (project 1864863, `CombatTrail.toc:13`); after the bump, `/dev-copilot:wow-update-curseforge-project apply` |
| releasing-§2.B15 | Test and sim data re-look | pass | the battery's `ANALYSIS.md`, *Preview and simulation data*: Refreshed. `docs/test-sim/2026-12-31-3/03_FIX_LIST.md:3`: no open P1 |
| releasing-§2.B16 | README shape | pass | No finding. Its changed lines were read against the code. 258 lines, Usage 1334 words (cap 1500), no sub-section over 300 |
| releasing-§2.B17 | No open Medium MUST deviation | pass | no row open in `docs/audits/2026-12-31-2/`. CT-25 and CT-26 (Medium) are closed, each by a commit and by the lines read at HEAD (below) |
| releasing-§2.B18 | Debug log coverage | pass | `docs/debug-coverage/2026-12-31-3/03_FIX_LIST.md`: nothing to fix, status closed; `holds --step debug` prints `holds` |
| releasing-§2.W1 | Older smoke debt | warn | 312 checks from earlier releases still open (below) |
| releasing-§2.W2 | Lesser bugs and enhancements | warn | 1 medium bug, #14 "Retail: BM hunter pet damage credited to the free spec pet, not the tamed pet"; 0 low; 2 enhancements, #1 "Add Target, Focus and Party 1-5 lanes" and #8 "Enable Race mode on WoW Forever if target dummies are added" |
| releasing-§2.W3 | Screenshots older than the look | warn | `media/screenshots/` last changed in 20bfcb2 (2026-12-27); visible changes came after (below). Showcase: captured at e43cb0f (2026-12-13), 71 UI commits since. Re-run /dev-copilot:wow-screenshot-showcase to refresh the screenshots. |
| releasing-§2.W4 | Nothing for players changed | pass | player files changed since the tag |
| releasing-§2.W5 | Seed lists current | warn | Retail is current at 12.1.7.71586 (`2026-12-30-retail`). Forever: the game build 1.60.1.71619 is current, but ForeverDB is at v2027.01.01.381 and the last ruling was on v2026.12.31.377 (`2027-01-01-forever`) |
| releasing-§2.W6 | Open Low MUST deviations | pass | none: CT-24 and its four dependents are closed (below) |
| releasing-§2.W7 | Noisy debug output | pass | no open row. Bundle counts: a normal session 170 to 173 lines on Retail and 132 to 138 on Forever; a steady state 0; the report 61 and 55 |

## What changed since the last record (2027-01-01, at b7b5a95d)

Only documents. Every row but B1, B4, B13 and B16 is carried, and the facts behind them were read again for this record.

- 5998c54 Docs: last sync before 2.3.0 (the README names Tool window scale)
- 52f6033 Docs: last sync before 2.3.0 (the call-out library's version)

## The last docs sync

- docs/schema.md and docs/settings-panel.md gave the vendored call-out library as 4.5; it is 9.1.1.9 (libs/LibKa0s/Callout.lua:104).
- README.md did not name Tool window scale (settings/General.lua:173).

# The lists of the last record, carried

Where these name a count, a line or a HEAD, they speak of b7b5a95d.

## B8: cleared since the tag (63)

None blocks. Lines are in `docs/smoke-tests.md`.

SM-CT-L9 (:117), SM-CT-L14 (:122), SM-CT-L15 (:123), SM-CT-N15 (:143), SM-CT-N28 (:156), SM-CT-N29 (:157), SM-CT-H16 (:203), SM-CT-MN8 (:346), SM-CT-FD13 (:370), SM-CT-FD14 (:371), SM-CT-FD15 (:372), SM-CT-FD16 (:373), SM-CT-R26 (:418), SM-CT-R46 (:438), SM-CT-R47 (:439), SM-CT-R48 (:440), SM-CT-R49 (:441), SM-CT-R50 (:442), SM-CT-R51 (:443), SM-CT-R52 (:444), SM-CT-T18 (:467), SM-CT-S16 (:505), SM-CT-S23 (:512), SM-CT-S24 (:513), SM-CT-S25 (:514), SM-CT-S26 (:515), SM-CT-S27 (:516), SM-CT-S28 (:517), SM-CT-S29 (:518), SM-CT-S30 (:519), SM-CT-M22 (:546), SM-CT-M23 (:547), SM-CT-M27 (:551), SM-CT-M28 (:552), SM-CT-M29 (:553), SM-CT-M30 (:554), SM-CT-M31 (:555), SM-CT-RM52 (:682), SM-CT-RM71 (:701), SM-CT-RM94 (:708), SM-CT-PL10 (:766), SM-CT-PL12 (:768), SM-CT-FB1 (:794), SM-CT-FB2 (:795), SM-CT-FB3 (:796), SM-CT-FB4 (:797), SM-CT-FB5 (:798), SM-CT-FB6 (:799), SM-CT-FB7 (:800), SM-CT-FB8 (:801), SM-CT-FB9 (:802), SM-CT-DL1 (:808), SM-CT-DL2 (:809), SM-CT-DL3 (:810), SM-CT-DL4 (:811), SM-CT-DL5 (:812), SM-CT-DL6 (:813), SM-CT-DL7 (:814), SM-CT-DL8 (:815), SM-CT-DL9 (:816), SM-CT-DL10 (:817), SM-CT-DL11 (:818), SM-CT-DL12 (:819).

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

- Counts: 2183 and 2172 cases in `docs/testing.md:136-138`, `docs/test-cases.md` and the README badge match the runs at b7b5a95.
- Slash parity: all 28 rows of `NS.COMMANDS` are in `docs/slash-dispatch.md` and in the README, and neither names another verb.
- The 17 bus messages are all in `docs/message-bus.md`; every addon file is in `docs/module-map.md` and the TOC; every `docs/` store is in the hub.
- Every relative link in the docs resolves. Each cited path that is not in this repo names another repo (DPS Race, Ka0sAddonsCommonTasks or a vendored quirks entry). No cited line is past its file's end.
- Dead exports: none. The members only a library-absent stand-in defines mirror the library's own.
- Not counted as drift: two comments, `modules/Retention.lua:321` and `:370`, still say `/ct diag` for `/ct diagnostics`. They cite no path, symbol or version.

## B17 and W6: the audit's rows

| Row | Grade | State | What was read |
|---|---|---|---|
| CT-25 | Medium | closed by 5a3831b | `modules/Results_Insights.lua:1276`: from 100 fights on, a filter change starts a stepped pass; the battery's `insightsFilter`, `insightsPass` and `insightsLanding` checks are inside their budgets |
| CT-26 | Medium | closed by 0536c5e | `settings/Lanes.lua:251` and `:369` both carry `dialogControl = "EditBox"`, so the rule is met. 0536c5e changes no file and names 35fb6b3, "SET-5: ...", which made the change |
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
