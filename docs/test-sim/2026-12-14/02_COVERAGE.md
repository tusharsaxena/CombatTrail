# Test and sim mode re-look 2026-12-14 — 02 Coverage (Ka0s Combat Trail)

This is the matrix for the focus features (01, *Focus area*), with the standards check under it. Rows
come from 01's section 1.1. The other surfaces' matrices stand as `docs/test-sim/2026-12-09/02_COVERAGE.md`
left them, closed by that run's Phase 2 (its `04_PLAN.md`).

**Marks** (the playbook's): `T` test mode draws it; `S:<scenario>#<step>` a scenario step drives it;
`K:<file>:<line>` only a headless case covers it; `M:<ID>` a smoke row checks it; `—` not covered;
`n/a` cannot apply (the note says why). A fold row's `T` or `S` means the mode draws the state once
the player folds the window with its mark. Neither mode folds a window itself, and neither may (C3
below). **wrong** marks a cell where the mode draws the state but the marker the standard asks for is
wrong or missing.

Columns: **T** test mode, **S** the sim, **K** headless cases, **M** smoke rows. Each is given per
client as Retail / WoW Forever.

## The minimize mark (MIN-CT)

| # | Row | T (R / F) | S (R / F) | K (R / F) | M |
|---|---|---|---|---|---|
| M1 | DPS HUD folded in test mode: strip hidden, the title carries the word | T / T | n/a (test only) | K:test_minimize:311 / same | M:MN8 |
| M2 | DPS HUD folded in a sim: the title names the sim | n/a (sim only) | **wrong**: S:newbest (any step) draws *Combat Trail (sample)*, not the sim's word / same | — / — | M:MN8 (pins *(sample)*) |
| M3 | Race window folded in test mode, attached (following the HUD) and detached | T (`test race <state>`) / n/a (no Race window) | n/a | — / n/a | — |
| M4 | Race window folded in a sim | n/a | **wrong**: S:race-newbest draws *Race (sample)* / n/a | — / n/a | — |
| M5 | Results window folded in test mode | T (*… Results · Test*) / T | n/a | — / — | M:MN8 |
| M6 | Results window folded in a sim | n/a | **wrong**: S:newbest#5 draws *… Results · Test* in a sim / same | — / — | M:MN8 (pins *Test* in the sim) |
| M7 | Detached Combat Sequence folded in test mode | T / T | n/a | — / — | M:MN8 |
| M8 | Detached Combat Sequence folded in a sim | n/a | **wrong**: S:newbest draws *… Combat Sequence (sample)* / same | — / — | M:MN8 |
| M9 | Folded with *Show title* off, a mode on (DPS HUD, Race window, detached Combat Sequence) | **—**: no marker at all / **—** | **—** / **—** | — / — | — |
| M10 | DPS HUD folded mid-sim, then expanded: the drawer catches up with the sample lines; the card drawn while folded shows | n/a | S:newbest#2–#4 / same | — / — | — |
| M11 | Race window attached follows the HUD's fold in a sample race and a race scenario | T / n/a | S:race-newbest / n/a | live only, K:test_minimize:210 / n/a | live only, M:MN3 |
| M12 | The sim's *Results window* step opens a folded Results window folded | n/a | S:newbest#5 / same | — / — | — |
| M13 | Detached Combat Sequence folded mid-sim, then expanded: its lines catch up | n/a | S:newbest#2–#4 / same | — / — | — |
| M14 | A session played with windows folded writes no fold key; CombatTrailDB byte for byte | n/a | S:newbest / same | expanded only, K:test_sim:420 / same | — |
| M15 | Fold in combat (no secure child) | n/a (test mode ends on combat) | n/a (the sim refuses combat) | K:test_minimize:200 / same | M:MN1, MN7 |
| M16 | Fold across `/reload` and a profile switch | n/a (session-only modes end at reload) | n/a | K:test_minimize:184 / same | M:MN2 |

## The title bar always shows (TB-CT)

| # | Row | T (R / F) | S (R / F) | K (R / F) | M |
|---|---|---|---|---|---|
| T1 | DPS HUD: the strip under the title bar with a stale stored *Show title bar* off | T / T | S:newbest / same | K:test_window_chrome:137 / same | M:H8, S22 |
| T2 | Race window: the same | T / n/a | S:race-newbest / n/a | K:test_window_chrome:232, K:test_race_window:730 / n/a | M:RM94 |
| T3 | Detached Combat Sequence: the same | T / T | S:newbest / same | — / — | M:M11 |
| T4 | Results window | n/a: never had the option | n/a | n/a | n/a |

## The footer with no spec name (CT-REV)

| # | Row | T (R / F) | S (R / F) | K (R / F) | M |
|---|---|---|---|---|---|
| W1 | DPS HUD footer *<spec> · <name>* on a sample | T / T | S:newbest / same | K:test_real_name:66 / same | M:M19 |
| W2 | DPS HUD footer *<name>* alone, no spec name | n/a: rule 3 gives a Retail sample a spec, and a Retail `who` has one / **—** | n/a / **—** | live only, K:test_identity:739, K:test_hud_idle_layout:174 | live only, M:H26 |
| W3 | Race window footer on a sample (Retail) | T / n/a | S:race-newbest / n/a | K:test_real_name:80 / n/a | M:M19 |

## Totals

There are 23 rows per client. A row counts as covered when test mode or a scenario draws it correctly.

| | Retail | WoW Forever |
|---|---|---|
| Covered by `T` or `S` | 14 (M1, M3, M5, M7, M10–M14, T1–T3, W1, W3) | 10 (M1, M5, M7, M10, M12–M14, T1, T3, W1) |
| Drawn, but the marker is **wrong** | 4 (M2, M4, M6, M8) | 3 (M2, M6, M8) |
| `—` (no marker, or no sample) | 1 (M9) | 2 (M9, W2) |
| `K` only (the modes cannot reach it) | 2 (M15, M16) | 2 (M15, M16) |
| `n/a` | 2 (T4, W2) | 6 (M3, M4, M11, T2, T4, W3) |

Of the covered rows, these have neither a case nor a smoke row on the folded or sample path: M3, M10,
M12, M13 and M14 on both clients, and T3, which has a smoke row but no case.

## Event-driven features with no scenario step

| Feature (01, 1.1) | Step, or why not |
|---|---|
| *I fold the HUD mid-fight and expand it after* | **Why not:** the fold is a stored profile key (standalone-windows, *The minimize mark*), and a sim never writes SavedVariables (preview-mode, *The in-game simulator*; H4). The player folds during any fight scenario, and the scenario plays on. TS-4 writes this into the scenario list's *why not*, TS-5 pins the catch-up, and a smoke row walks it. |
| *I fold the HUD while racing (Retail)* | **Why not:** as above. Any `race-*` scenario plays on under a fold (TS-6). |
| *A fight ends while the Results window is folded* | Played by every fight scenario's *Results window* step when the player left the window folded (M12). No new step is needed. TS-7 pins it. |
| *The footer names a character with no talent tree (WoW Forever)* | **Not an event:** it is a read state. A held state word draws it (TS-3). No scenario is needed. |

## Standards check

Each item cites the standard v2.132.0 and the Sim document 9.3.13.7, and says whether the addon
complies.

| # | Rule | Status | Evidence |
|---|---|---|---|
| C1 | preview-mode, *Where the strip sits*: "A minimized window keeps a marker", the strip hidden and **the mode word** or a badge in the title bar | **Not compliant in a sim.** Folded in a sim, the Results window says *Test* (M6), and the HUD, the Race window and the detached Combat Sequence say *(sample)*, which names neither mode (M2, M4, M8). In test mode every window carries a word (M1, M3, M5, M7). | `modules/Results.lua:651-653`, `modules/Hud.lua:632`, `modules/RaceWindow.lua:439`, `modules/LogWindow.lua:545`. SM-CT-MN8 (`docs/smoke-tests.md:315`) pins the wrong word for the sim. → TS-1 |
| C2 | preview-mode, the marker "is visible in every layout in which the placeholder data is visible" and *A minimized window keeps a marker*; anti-pattern #97 (layout-hidden) | **Not compliant.** With *Show title* off, a folded HUD, Race window or detached Combat Sequence under test mode or a sim shows no marker: the strip hides with the fold and the word rides a title that `hud.window.title` hides. | `modules/Hud.lua:644`, `modules/RaceWindow.lua:451`, `modules/LogWindow.lua:361` → TS-2 |
| C3 | preview-mode, *The in-game simulator*, MUST NOT write SavedVariables; H4 (a byte-identical before/after test across a whole session); standalone-windows, *The minimize mark* (the fold is stored in the profile) | **Compliant by construction:** no step folds or expands, so the fold keys are never written by the sim. **Not pinned:** H4's case plays expanded only. | `tests/test_sim.lua:420` → TS-7 |
| C4 | preview-mode, *One marker per mode on screen* | Compliant: the strip and the title word never show together on any of the four windows (strip shown only while expanded, word only while folded). | the four `applyStrip` functions above |
| C5 | preview-mode, *In a simulation the step panel stays*; H8 | Compliant: the panel docks beside the HUD or the Race window whether folded or not, and stays on screen for the session. A sim with every window folded is still marked by it. | `modules/Sim.lua:303-313`, `:345-350` |
| C6 | standalone-windows, *A window's title bar is never player-hideable* (ruling D3); anti-pattern #133 | Compliant. Fidelity: no test-mode data, scenario step or showcase reads or writes the retired `hud.window.titleBar`. The only shipped reads are the step-14 migration and comments. | `core/Database.lua:175-178`, `:326-332`; the grep in 01, group A |
| C7 | preview-mode, *Where the strip sits*, the window bullet (the strip directly under the title bar) | Compliant on all four windows. A stale stored off moves nothing, which is pinned on the HUD and the Race window, but not on the detached Combat Sequence. | T3 → TS-8 |
| C8 | standalone-windows, *The minimize mark*: a docked window shows the mark only while it floats (ruling D2) | Compliant: attached, the Race window's mark hides and it follows the HUD's fold. Pinned live only, not under a sample race. | `modules/RaceWindow.lua:303-304`; K:test_minimize:210 → TS-6 |
| C9 | preview-mode, *Kept current at every release*, Coverage: every display element the release adds is in the placeholder data, or the scenario list says why not | **Not met** for the footer with no spec name on WoW Forever (W2) and for the fold's *why not* (the scenario list in `docs/slash-dispatch.md:96-114` does not mention it). | → TS-3, TS-4 |
| C10 | preview-mode, *Sample characters*, rules 3 and 6 | Compliant today. TS-3 keeps them: the person stays `Sim.Sample()[1]` in *First Surname* shape, and only the held fight's snapshot loses its talent read (01, group E). | `modules/MockFights.lua:69-111`, `:259-266` |
| C11 | localization: new labels go through `L`; names never do | Compliant today. TS-1 reuses `L["TEST"]` and `L["SIM"]` through `Preview.ModeTag()` (`modules/Preview.lua:97`). TS-3's usage line is a new `L` key. | `locales/enUS.lua:689` |
| C12 | slash-commands, the verbs' rows and their usage lines | `test`'s row documents only `race` (`docs/slash-dispatch.md:62`). TS-3 adds `notree` on WoW Forever, which needs the row and the help line to follow. | `settings/Slash.lua:71-73`, `:312-318` |
| C13 | testing, characterization first and a case that can fail | The one fold × mode case can fail. The rows marked `—` under K above have no case. | `tests/test_minimize.lua:311-322` |
