# CombatTrail: checklist, 2026-12-26

Standard v2.142.0 (WowAddonStandards master 10ff37b, clean sibling checkout at origin master). HEAD 9133974 (REL: pre-release record after the bump and the CurseForge sync) on master, pushed. Last tag 2.1.0-release (2026-12-17), 49 commits since. Re-run of releasing-§4 step 7, after the bump (c8b9cfb), the push and the CurseForge sync; rewrites the earlier same-day record for the current HEAD.

| Id | Check | State | Evidence |
|---|---|---|---|
| releasing-§2.B1 | Clean, current default branch | pass | `master` = default; `branch.dirty` empty (the record folder left out); after `git fetch`, 0 ahead / 0 behind origin/master |
| releasing-§2.B2 | Vendored LibKa0s is the newest tag | pass | `CLAUDE.md:65` v1.142.0 = newest remote tag v1.142.0; byte-identity proved by the commit gate (B4) |
| releasing-§2.B3 | Standard reference current | pass | three places present (TOC `## X-Standard:` `CombatTrail.toc:12`, README badge, CLAUDE.md compliance section); quirks stamps 2.142.0 = current |
| releasing-§2.B4 | Four-suite battery | pass | **Bump:** `docs/automated-tests/20261226-112235/manifest.json` (committed in c8b9cfb, measured 9e9587d, `release: 2.2.0`): lint pass 0/0 over 235 files, tests pass 2062/0/1, perf pass 9 scenarios 55/55 budgets, complexity pass 0 warnings, max CCN 15, blindFiles 0, crashedFiles 0. **Check:** commit gate at HEAD 9133974 (record files in place, CRLF), through `~/.claude/dev-copilot/bin/ka0s-bounded`: `lua tests/run.lua --jobs auto` 2062 passed, 0 failed, 1 skipped; `KA0S_KIT_CLIENT=forever lua tests/run.lua --jobs auto` 2052 passed, 0 failed, 1 skipped; `luacheck .` 0 warnings / 0 errors in 235 files; `python3 -m pytest -q -p no:cacheprovider tools/seeds` 37 passed. The payload byte-identity suite `tests/test_vendor_sync.lua` (testing-§11) passes inside it (B2) |
| releasing-§2.B5 | Interface numbers current | pass | `CombatTrail.toc` `## Interface: 120107, 16001`, shape matches roster `retail+forever`; Retail 120107 confirmed by the owner (`interface=120107`, Ka0sAddonsCommonTasks `docs/2026-12-26-RELEASE/00_PLAN.md` *Rulings*); Forever 16001 = clients-§1 table; README badges Midnight 12.1.7 / Forever 1.60.1, `badges_match: true` |
| releasing-§2.B6 | Quirks catalogs current | pass | `docs/midnight-quirks.md` and `docs/forever-quirks.md` both expected, present, stamped 2.142.0 |
| releasing-§2.B7 | Dual-client load check | pass | SM-CT-L13 `docs/smoke-tests.md:111`: `Retail: owner reported pass (2026-12-25); Forever: owner reported pass (2026-12-25)`; both cleared, dated on or after 2026-12-17 |
| releasing-§2.B8 | No smoke debt since tag | pass | 24 checks new since 2.1.0-release, `smoke.blocking` empty (SM-CT-M26 and the amended SM-CT-M16 `ruled passed (owner, 2026-12-26)`); `docs/smoke-tests.md` unchanged since 2fee136 |
| releasing-§2.B9 | No open critical/high bug | pass | `timeout 30 gh issue list --repo tusharsaxena/CombatTrail --state open --label bug --label severity:critical`, then `severity:high`: both empty |
| releasing-§2.B10 | Changed schema has upgrade test | n/a | `NS.SCHEMA_VERSION` 14 at tag and HEAD (`core/Database.lua:77`); `schema.changed: false` |
| releasing-§2.B11 | Changed hot paths have fresh capture | n/a | diffs from 2.1.0-release read: no OnUpdate body, combat-event handler or tooltip fill changed in own files; 9e9587d only splits `Fights.Facets` (`modules/Results_Fights.lua:473`) and `Retention.StoreBytes` (`modules/Retention.lua:418`), behavior unchanged, neither a hot path; c8b9cfb and 9133974 change version strings and docs only; vendored `DebugLogTiming` OnUpdate is debug-gated (`libs/LibKa0s/DebugLogTiming.lua:202-209`) |
| releasing-§2.B12 | Version named everywhere | pass | `CombatTrail.toc:5` `## Version: 2.2.0`; README Version History top row `README.md:241` 2.2.0, 2026-12-26; `core/Namespace.lua:26` `NS.FALLBACK_VERSION = "2.2.0"`; no version badge; `git grep '"2.1.0"'` over code, TOC and README: nothing |
| releasing-§2.B13 | No doc drift outside README | pass | report-only analysis: the same-day full pass at d3b4a3f was clean; since then 9e9587d (two local helpers, comments cite no path), c8b9cfb (version 2.2.0 in `docs/known-limitations.md`, `docs/scope.md`, the version tests, the battery bundle and its `docs/automated-tests/RESULTS.md` row) and 9133974 (this record only, `git diff --stat c8b9cfb HEAD`: 5 files under `docs/pre-release-checklist/2026-12-26/`) keep every count in step (tests 2062/2052 = Tests badge = `docs/test-cases.md` Total); `git grep '\b2\.1\.0\b'` over live docs names no current version |
| releasing-§2.B14 | CurseForge page matches repo | pass | published (`CombatTrail.toc:13` `## X-Curse-Project-ID: 1864863`), `docs/curseforge.json` present at HEAD. After the 2.2.0 bump was on master and pushed, the lead ran `/dev-copilot:wow-update-curseforge-project apply`: the save PUT answered 200 with the new row, the public page shows 2.2.0 dated 2026-12-26, name, slug and summary match, and no other managed source changed since the 2026-12-24/25 sync (Ka0sAddonsCommonTasks `docs/2026-12-26-RELEASE/CF_SYNC.md:23`; its *Second pass* section `:41` confirms CombatTrail's README unchanged since, only `docs/pre-release-checklist/` moved). No browser opened by this run |
| releasing-§2.B15 | Test and sim re-look | pass | `docs/automated-tests/20261226-112235/ANALYSIS.md:109` *Preview and simulation data*, `:123` refreshed by the 2026-12-26 re-look (`docs/test-sim/2026-12-26/`, 3c95b1a TS-1 to TS-3) |
| releasing-§2.B16 | README passes wow-readme check | pass | 255 lines; README unchanged since c8b9cfb, whose only README change after the same-day full pass is the 2.2.0 Version History row (`README.md:241`, bulleted with `<br>-`, no numbered list, no placeholder); Usage rows unchanged: Getting started 205, The lanes 113, The DPS HUD 218, The Combat Sequence 100, The Results window 153, Fight details 129, Race mode 193, Test mode, sim and looks 145, config line 24, total 1280 |
| releasing-§2.W1 | Older smoke debt | warn | 317 older checks open (blank), themes below |
| releasing-§2.W2 | Open lesser bugs and enhancements | warn | bug severity:medium 1 (#14 Retail: BM hunter pet damage credited to the free spec pet, not the tamed pet); severity:low 0; enhancement 2 (#8, #1) |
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

Own files read: core/CoreSetup.lua (icon crop helpers), core/PerfSetup.lua (title string), modules/CombatLog.lua (dead export removed), modules/LaneRender.lua (`styleIcon` crop, style path), modules/RaceWindow.lua (open timer), modules/Results*.lua and modules/Retention.lua (caches, stepped size count; 9e9587d's helpers `facetFailures`, `mergeFacet`, `addWaiter`, `runningCount`), modules/MockFights.lua and modules/MockRotations.lua (12.1.7 sample loadout), settings/*.lua; none touches an OnUpdate body, a combat-event handler or a tooltip fill. Vendored: DebugLogTiming.lua OnUpdate (debug gate, :202-209), TooltipBlock.lua/TooltipBlockRoles.lua (no host block), Stepper.lua (paused in combat, C_Timer steps).

### Commits since 2.1.0-release

49 commits (61 with merges); see `03_VERSION.md`. The last three: 9e9587d (complexity split), c8b9cfb (Release 2.2.0), 9133974 (the earlier same-day record, rewritten here).
