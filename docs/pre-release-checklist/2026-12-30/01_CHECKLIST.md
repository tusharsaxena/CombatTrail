# CombatTrail: checklist, 2026-12-30

| Id | Check | State | Evidence |
|---|---|---|---|
| B1 | tree clean, on origin | pass | `git status --porcelain` empty at 978379a; 0 behind `origin/master` after a fetch, 5 ahead (this pre-release's own commits) |
| B2 | LibKa0s current | pass | `CLAUDE.md:65` names v1.150.0, the newest remote tag |
| B3 | standard current | pass | the three places are true; the quirks stamps read 2.153.1, today's version |
| B4 | test battery | block | no release battery for 2.3.0 under `docs/automated-tests/` (the newest, 20261226-112235, is 2.2.0's); the chain stopped at the seeds step before it. The quick gate at 978379a is green: luacheck 0/0 in 236 files; suite 2087 passed, 0 failed, 1 skipped on Retail and 2077 passed, 0 failed, 1 skipped on Forever, the same with `--jobs auto`; pytest `tools/seeds` 37 passed. It does not stand in for the battery |
| B5 | interface numbers | pass | `CombatTrail.toc` has `120107, 16001`, as the roster's two clients ask; both numbers came as this run's arguments (found by command, not confirmed by the owner); the badges match |
| B6 | quirks files | pass | `docs/midnight-quirks.md` and `docs/forever-quirks.md` present, both stamped 2.153.1 |
| B7 | load check per client | block | SM-CT-L13 `docs/smoke-tests.md:115`: both clients' passes are dated 2026-12-25, before the 2026-12-26 tag |
| B8 | new and changed smoke checks | block | 11 of the 19 checks new or changed since the tag have a blank `Result:` (listed below) |
| B9 | no critical or high bug | pass | `gh issue list` for `severity:critical` and `severity:high`: both empty |
| B10 | schema migration | n/a | `SCHEMA_VERSION` is 14 at the tag and at HEAD (`core/Database.lua:77`) |
| B11 | capture of changed hot paths | n/a | no `OnUpdate`, combat event handler or tooltip fill changed since 2.2.0-release. The HUD's timed redraw did change; see *Hot paths* below |
| B12 | version named everywhere | owed | at the bump; the TOC and the README's top row read 2.2.0 |
| B13 | docs match the code | block | one stale count (two lines) and 6 dead exports (listed below) |
| B14 | CurseForge page | owed | `docs/curseforge.json` exists (project 1864863, `CombatTrail.toc:13`); after the bump |
| B15 | test and sim data re-look | block | no 2.3.0 release bundle, so no `ANALYSIS.md` records the re-look; the newest fix list, `docs/test-sim/2026-12-26/03_FIX_LIST.md:7`, has no P1 row |
| B16 | README shape | pass | 255 lines; Usage 1293 words of a 1500 cap (Getting started 205, lanes 113, HUD 218, Combat Sequence 100, Results 159, Fight details 136, Race mode 193, test/sim/looks 145, configuration line 24); no finding |
| B17 | audit deviations | pass | newest audit `docs/audits/2026-12-30/` (standard 2.153.1): 8 open MUST rows, all Low |
| B18 | debug log coverage | not evaluated | there is no `docs/debug-coverage/` bundle; the debug step did not run |
| W1 | older open smoke checks | warn | 315 checks from earlier releases still open (listed below) |
| W2 | open medium and low issues | warn | 1 medium bug, #14 "Retail: BM hunter pet damage credited to the free spec pet, not the tamed pet"; 0 low; 2 enhancements, #1 and #8 |
| W3 | screenshots age | warn | `Showcase: captured at e43cb0f (2026-12-13), 42 UI commits since. Re-run /dev-copilot:wow-screenshot-showcase to refresh the screenshots.` `media/screenshots/` last changed in 20bfcb2 (2026-12-27); the chart bars (8eb384a), Tool window scale (bdffa36), When You Fight (a0c9d3e), the live DPS format (806515d) and the damage chart (c97f1b6) came after |
| W4 | something for players | pass | player files changed since the tag |
| W5 | seed lists current | warn | Retail is current at 12.1.7.71586 (`2026-12-30-retail`). Forever is behind: build 1.60.1.71619 with ForeverDB v2026.12.30.371, last ruled at 1.60.1.71091 with v2026.11.24.46 (`2026-11-25-forever-buffs`) |
| W6 | Low audit rows | warn | 8 open: CT-01, CT-03, CT-09, CT-12, CT-20, CT-21, CT-22, CT-23 |
| W7 | noisy debug output | not evaluated | no `docs/debug-coverage/` bundle |

## B8: checks that block

All in `docs/smoke-tests.md`, all with a blank `Result:`.

| Check | Line | Why |
|---|---|---|
| SM-CT-FD15 | :362 | new, both clients |
| SM-CT-R46 | :427 | new, both clients |
| SM-CT-RM52 | :637 | its line changed since the tag (Retail) |
| SM-CT-RM71 | :656 | its line changed since the tag (Retail) |
| SM-CT-FB1 | :748 | new |
| SM-CT-FB2 | :749 | new |
| SM-CT-FB3 | :750 | new |
| SM-CT-FB4 | :751 | new |
| SM-CT-FB5 | :752 | new (Retail) |
| SM-CT-FB6 | :753 | new |
| SM-CT-FB7 | :754 | new |

Cleared since the tag: SM-CT-FD13 (:360), FD14 (:361), R26 (:407), R47 (:428), S23 (:478), S24 (:479), FB8 (:755), FB9 (:756).

## Hot paths (B11)

Base: the tag 2.2.0-release, later than the newest capture (`docs/perf-analysis/20261210-125819`, 2026-12-10). The diff of each changed file was read.

- Vendored `libs/LibKa0s/`: no `OnUpdate`, event handler or tooltip fill changed. The new heatmap cells have their own mouse-over scripts.
- Own files: the DPS HUD's redraw changed in two places, the damage chart's live view (`modules/Hud_Chart.lua:213`) and the number format of the live figures (`modules/Format.lua:157`). An AceTimer drives that redraw (`modules/Hud.lua:1245`), and the HUD sets no `OnUpdate` (`modules/Hud.lua:79`), so by the rule's own list it is not hot-path code.
- `docs/performance.md` still counts the `hud` bucket among the busy ones, so the owner may want a capture of it anyway. This row does not ask for one.

## B13: findings

- `docs/testing.md:128` says 2071 cases; the Retail suite has 2087 (`docs/test-cases.md:2552`).
- `docs/testing.md:130` says 2061 on Forever; the Forever suite passed 2077 today.
- Exports no addon code and no test uses:
  - `core/Bus.lua:123` `NS.BusLib`
  - `modules/Countdown.lua:208` `Countdown.SAMPLE_WORDS`
  - `modules/RaceWindow_States.lua:174` `States.TIPS`
  - `modules/Results_Races.lua:180` `Races.FILTER_KEYS`
  - `modules/Share.lua:256` `Share.AcceptWhisper`
  - `settings/Slash.lua:227` `Sl.__dispatcher`

## W1: older open checks (315)

- `SM-CT-P`: 9 (1-9)
- `SM-CT-L`: 9 (1-9)
- `SM-CT-N`: 25 (1-23, 25-26)
- `SM-CT-F`: 20 (1-20)
- `SM-CT-H`: 22 (1-7, 9-16, 18-22, 24-25)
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
