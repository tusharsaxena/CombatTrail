# CombatTrail: release checklist, 2027-01-02

HEAD 35b30e90 on master. Moment: after-bump. Standard v2.154.0. Carried rows speak of the commit they were read at, and their lists are in the ready record: `git show 3bd663f8^:docs/pre-release-checklist/2027-01-02/01_CHECKLIST.md`.

| Id | Check | State | Evidence |
|---|---|---|---|
| releasing-§2.B1 | Clean, current branch | pass | `git status --porcelain` empty; on master; HEAD and origin/master are both 35b30e90 after `git fetch` |
| releasing-§2.B2 | LibKa0s is the newest tag | pass | carried from the ready record of 2027-01-02: `CLAUDE.md:65` names v1.152.0, the newest remote tag; the vendor-sync suite is green in the gate at b7b5a95 |
| releasing-§2.B3 | Standard reference current | pass | carried from the ready record of 2027-01-02: the TOC line, the README badge and the `CLAUDE.md` section are there; both quirks stamps read 2.154.0, the current version |
| releasing-§2.B4 | Four-suite battery | pass | The gate on this tree, in a clone (3bd663f8, the same tree as HEAD): Total: 0 warnings / 0 errors in 240 files; 2183 passed, 0 failed, 1 skipped, 2184 total (4 shards); 2172 passed, 0 failed, 1 skipped, 2173 total (4 shards). The battery docs/automated-tests/20270101-042630 for 2.3.0 still covers it (`holds --step tests` prints `holds`) |
| releasing-§2.B5 | Interface numbers | pass | carried from the ready record of 2027-01-02: `CombatTrail.toc` has `120107, 16001`, equal to this run's `retail=` and `forever=` (found by command, not confirmed by the owner); the README badges match |
| releasing-§2.B6 | Quirks catalogs | pass | carried from the ready record of 2027-01-02: `docs/midnight-quirks.md` and `docs/forever-quirks.md`, both stamped 2.154.0 |
| releasing-§2.B7 | Clean load on each client | pass | carried from the ready record of 2027-01-02: SM-CT-L13 `docs/smoke-tests.md:121`: "Retail: owner reported pass (2027-01-01); Forever: owner reported pass (2027-01-01)", both after the tag (2026-12-26) |
| releasing-§2.B8 | Smoke checks since the last release | pass | carried from the ready record of 2027-01-02: all 63 checks new or changed since the tag are cleared; the helper's `smoke.blocking` is empty. The owner's word, recorded in 296fb8f |
| releasing-§2.B9 | No critical or high bug | pass | `gh issue list --repo tusharsaxena/CombatTrail --state open --label bug` with `severity:critical`, then `severity:high`: both list nothing |
| releasing-§2.B10 | Upgrade test for a changed schema | n/a | carried from the ready record of 2027-01-02: `NS.SCHEMA_VERSION` is 14 at the tag and at HEAD (`core/Database.lua:77`). The diff of that file adds no migration step: it drops a test seam and adds two log lines |
| releasing-§2.B11 | Capture for changed hot paths | block (waived by the owner 2027-01-01: "skip perf") | carried from the ready record of 2027-01-02: Code the lanes' `UNIT_SPELLCAST_*` handler runs changed since the tag (below). The newest capture, `docs/perf-analysis/20261210-125819` (7011d6f, 2026-12-10), is older. The waiver is in the attempt file |
| releasing-§2.B12 | Version named everywhere | pass | `CombatTrail.toc` and the README Version History top row (2027-01-02) say 2.3.0, and so does `core/Namespace.lua:26` |
| releasing-§2.B13 | Docs match the code | pass | Only the files changed since the ready record were looked at, 8 of them: each change is the version number (and its release date), the README row. None misstates the code |
| releasing-§2.B14 | CurseForge page | pass | The live project, read on authors.curseforge.com after the last save, against master at 35b30e90: all 19 fields `same` (`preview` false) |
| releasing-§2.B15 | Test and sim data re-look | pass | carried from the ready record of 2027-01-02: the battery's `ANALYSIS.md`, *Preview and simulation data*: Refreshed. `docs/test-sim/2026-12-31-3/03_FIX_LIST.md:3`: no open P1 |
| releasing-§2.B16 | README shape | pass | carried from the ready record of 2027-01-02: No finding. Its changed lines were read against the code. 258 lines, Usage 1334 words (cap 1500), no sub-section over 300 |
| releasing-§2.B17 | No open Medium MUST deviation | pass | carried from the ready record of 2027-01-02: no row open in `docs/audits/2026-12-31-2/`. CT-25 and CT-26 (Medium) are closed, each by a commit and by the lines read at HEAD (below) |
| releasing-§2.B18 | Debug log coverage | pass | carried from the ready record of 2027-01-02: `docs/debug-coverage/2026-12-31-3/03_FIX_LIST.md`: nothing to fix, status closed; `holds --step debug` prints `holds` |
| releasing-§2.W1 | Older smoke debt | warn | carried from the ready record of 2027-01-02: 312 checks from earlier releases still open (below) |
| releasing-§2.W2 | Lesser bugs and enhancements | warn | carried from the ready record of 2027-01-02: 1 medium bug, #14 "Retail: BM hunter pet damage credited to the free spec pet, not the tamed pet"; 0 low; 2 enhancements, #1 "Add Target, Focus and Party 1-5 lanes" and #8 "Enable Race mode on WoW Forever if target dummies are added" |
| releasing-§2.W3 | Screenshots older than the look | warn | carried from the ready record of 2027-01-02: `media/screenshots/` last changed in 20bfcb2 (2026-12-27); visible changes came after (below). Showcase: captured at e43cb0f (2026-12-13), 71 UI commits since. Re-run /dev-copilot:wow-screenshot-showcase to refresh the screenshots. |
| releasing-§2.W4 | Nothing for players changed | pass | carried from the ready record of 2027-01-02: player files changed since the tag |
| releasing-§2.W5 | Seed lists current | warn | carried from the ready record of 2027-01-02: Retail is current at 12.1.7.71586 (`2026-12-30-retail`). Forever: the game build 1.60.1.71619 is current, but ForeverDB is at v2027.01.01.381 and the last ruling was on v2026.12.31.377 (`2027-01-01-forever`) |
| releasing-§2.W6 | Open Low MUST deviations | pass | carried from the ready record of 2027-01-02: none: CT-24 and its four dependents are closed (below) |
| releasing-§2.W7 | Noisy debug output | pass | carried from the ready record of 2027-01-02: no open row. Bundle counts: a normal session 170 to 173 lines on Retail and 132 to 138 on Forever; a steady state 0; the report 61 and 55 |

## B13: the files changed since the ready record

- `CombatTrail.toc`
- `README.md`
- `core/Namespace.lua`
- `docs/known-limitations.md`
- `docs/scope.md`
- `tests/test_load.lua`
- `tests/test_slash.lua`
- `tests/wow_mock.lua`
