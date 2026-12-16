# Test and sim mode re-look 2026-12-16 — 02 Coverage (Ka0s Combat Trail)

The rows are 01's section 1.1: the features the coming release adds since the 2026-12-14 re-look (the
fade, the fold's own marker, the locked grip), plus a re-check of the 2026-12-14 rows. Marks follow the
playbook: `T` test mode, `S:<scenario>#<step>` a scenario step, `K:<file>:<line>` a headless case only,
`M:<ID>` a smoke row, `—` not covered, `n/a` cannot apply. Retail and WoW Forever are one column pair
per source where they differ; "Both" when they do not.

A `T` here means the player sees the row by turning test mode on and doing what they would do anyway
(open, close, fold, lock); the `K` and `M` columns then say whether that **mode interaction** is pinned.

## The fade (FF-2, FF-REV)

| # | Row | Test mode (R / F) | Scenario (R / F) | Suite | Smoke |
|---|---|---|---|---|---|
| FD-a | The HUD fades in when test mode opens it (closed before) | T / T | S:newbest#Combat starts / same | — (live verbs only: `K:test_fade:135`) | — |
| FD-b | The HUD test mode opened fades out at its stop (the switch, combat) | T / T | S: any, at stop / same | — | — (M2 checks the stop, not the fade) |
| FD-c | `/ct test` pressed again inside the HUD's fade-out turns it back | T / T | n/a (a sim restart is not a toggle) | — (the HUD's own toggle: `K:test_fade:143`) | — (FD3 is the HUD's key) |
| FD-d | A lane set to *In combat* fades in at test start, out at stop | T / T | S:newbest#Combat starts / same | — (live rule only: `K:test_fade:282`) | — (FD7 is live) |
| FD-e | The Results window fades in when test mode or the *Results window* step opens it, out at stop; the fade's own Hide is not a close | T / T | S:newbest#Results window / same | — (live verbs only: `K:test_fade:186`) | — |
| FD-f | The Race window fades in under `/ct test race <state>` and a race scenario (Retail) | T / n/a | S:race-newbest#Armed / n/a | — (live only: `K:test_fade:226`) | — (FD6 is live) |
| FD-g | The sim step panel fades | n/a (library) | the library's panel / same | library | M:FD10 |
| FD-h | Fade off, and 0 s and 1 s durations | T / T | S: any / same | K:test_fade:355 | M:FD9, FD10 |
| FD-i | Each window's and lane's opacity is the fader's resting alpha | T / T | S: any / same | K:test_fade:292, :321 | M:FD8 |
| FD-j | Escape during a fade-in is the player's close | T / T | n/a | K:test_fade:176 | M:FD2 |

## The fold's own mode marker (FF-3)

| # | Row | Test mode (R / F) | Scenario (R / F) | Suite | Smoke |
|---|---|---|---|---|---|
| MK-a | The folded HUD reads TEST / SIM after its title | T / T | S:newbest#any / same | K:test_minimize:320, :368 | M:MN8, MN10 |
| MK-b | The folded Results window reads TEST / SIM; the *Results window* step opens it folded and marked | T / T | S:newbest#Results window / same | K:test_minimize:368, K:test_sim:507 | M:MN8, M22 |
| MK-c | The folded detached Combat Sequence reads TEST / SIM | T / T | S:newbest#any / same | K:test_minimize:368 | M:MN8, M20, M22 |
| MK-d | The folded detached Race window reads TEST under each race word and SIM in a race scenario | T / n/a | S:race-newbest#any / n/a | K:test_race_preview:303, K:test_sim_race:538 | M:M23 / n/a |
| MK-e | *Show title* off: the marker still shows, the title hidden and empty | T / T | S: any / same | K:test_minimize:405 | M:M20 |
| MK-f | The marker wears the skin's strip color (amber, cyan) | T / T | S: any / same | K:test_minimize:445 | M:MN10 (three skins) |
| MK-g | The mode ending while folded takes the marker away; expanding brings the strip back | T / T | S: any, at stop / same | K:test_minimize:320, :368 | M:MN8 |
| MK-h | No Widgets library: the title carries the tag | n/a in game (a degraded load) | n/a | K:test_window_chrome | n/a |

## The locked grip (R8B-GRIP)

| # | Row | Test mode (R / F) | Scenario (R / F) | Suite | Smoke |
|---|---|---|---|---|---|
| GL-a | Locked, each lockable window's grip is hidden and a press refused | T / T (the lock reads no mode) | n/a (the sim never locks: a stored key) | K:test_grip_lock:89, :125, :140, :176 | M:GL1, GL2, GL3 (R) |
| GL-b | Folded and expanded while locked, the grip stays hidden | T / T | n/a | K:test_grip_lock:102 | M:GL1-GL3 |
| GL-c | The Results window and the Fight Timeline keep their grip (no lock) | T / T | n/a | K:test_grip_lock:165 | M:GL4 |

## The 2026-12-14 rows, re-checked

Every row the 2026-12-14 matrix marked as a gap was closed by its Phase 2 (TS-1 to TS-8, ledger in
its `04_PLAN.md`), and FF-3 moved TS-1's and TS-2's folded word from the title to the fold's marker
(rows MK-a to MK-e above). Re-checked today: the `notree` state (`modules/Preview.lua:517`) and its
cases, the folded-sim cases (`tests/test_sim.lua`, `tests/test_sim_race.lua`), the stale-title-bar
cases (`tests/test_window_chrome.lua`) and the real-name guard (`tests/test_real_name.lua`) are present
and green in the baseline. **Fidelity:** no data set, step or showcase names the retired
`general.fontScale` (a grep over shipped files finds it only in the schema step 13 migration) or the
retired `hud.window.titleBar`, and no step drives the removed `canResize` or the folds' `gripShown`.

## Totals

21 rows (FD 10, MK 8, GL 3).

| | Retail | WoW Forever |
|---|---|---|
| Covered by `T` / `S` / `P` | 19 | 17 |
| `K` only | 1 (MK-h) | 1 (MK-h) |
| `—` (in every column) | 0 | 0 |
| `n/a` | 1 (FD-g, the library's) | 3 (FD-g, FD-f, MK-d) |

No row is uncovered. **The gap is depth:** rows FD-a to FD-f, the six places test mode and the sim
open and let go of windows and lanes, have a `T` and an `S` but **no case observes the fade on those
paths** (the kit's instant fade ends each fade inside its call) **and no smoke row runs them**.
Everything else on the three new features has a case and a signed-off row.

## Event-driven features with no scenario step

| Feature | A step? | Why not, or which |
|---|---|---|
| A window fades in or out | Covered by the existing steps | *Combat starts* opens the HUD, *Results window* opens the Results window, the race scenarios open the Race window, and every stop lets them go: each runs through the fader. No new step. |
| The fade settings change | No | The Window tab's rows are stored profile keys (`general.fade*`), and a sim never writes SavedVariables (preview-mode, *The in-game simulator*; H4). The player's act; the list should say so (03, TS-4). |
| A window is locked or unlocked, and its grip hides or shows | No | `general.locked` and `sequence.window.locked` are stored keys, so the same reason. The list should say so (03, TS-4). |
| A window folds and its marker appears | No | Already in the list (2026-12-14 TS-4, `docs/slash-dispatch.md:115-123`). |

## Standards check

Standard v2.134.0. Each rule is cited, never restated.

| # | Rule | Verdict | Evidence |
|---|---|---|---|
| C1 | preview-mode, *A display fades in and out* (the test- or sim-started show through the fader) | Compliant | Every preview open and let-go is a window's own fader route: `Hud.Refresh` (`modules/Hud.lua:897`), `Preview.OpenResults` → `Results.Show` (`modules/Results.lua:749`), `RaceWindow` (`:966`), the lanes (`modules/LaneRender.lua:698-704`); every stop through `NS.FadeHide`. Toggles read `NS.FadeShown`. |
| C2 | standalone-windows, *Fading in and out*, the Testing bullet (each routed toggle SHOULD carry one live case pressed twice inside a fade-out) | **Gap (SHOULD)** | The test-mode switch shows and hides the HUD, the Results window and the lanes, and has no live case (01, group F). The HUD's own toggle has one (`tests/test_fade.lua:143`). → TS-1. |
| C3 | standalone-windows, *Fading in and out* (secure frames fade in only; no fade delays a secure change) | Compliant | No routed frame is secure (`tests/test_minimize.lua:200`); test mode's combat stop fades non-secure frames only. |
| C4 | options-ui-§24, the Window tab | Compliant | General > Window, three rows (`tests/test_fade.lua:94`); neither mode writes them. |
| C5 | preview-mode, *A minimized window keeps a marker* (the fold's own marker from LibKa0s v1.134.0) | Compliant | `spec.marker` on all four `W.Fold`s; no hand-built folded word left (FF-3). `strips` is not passed; FF-3 recorded that each window's own strip logic hides its strip while folded, which gives the outcome the bullet describes, so this is not a finding. |
| C6 | preview-mode, the marker in every layout; anti-patterns #97, #118 | Compliant | *Show title* off keeps the marker (`tests/test_minimize.lua:405`); the strips dock under the always-shown title bar. |
| C7 | standalone-windows, *Locking*; anti-pattern #135 | Compliant | Core 22 `isLocked` on the three lockable windows; the Verification bullet's cases (`tests/test_grip_lock.lua`) and one row per lockable window (SM-CT-GL1 to GL3). The lock reads no mode, so test mode and the sim need nothing of their own. |
| C8 | preview-mode, *The in-game simulator* (no SavedVariables written; H4) | Compliant | No step writes a fade, lock or fold key; `tests/test_sim.lua`'s byte-for-byte cases (whole session, and folded) stay green. |
| C9 | preview-mode, the step panel on every start route; anti-pattern #126; the *Sim mode* row, #112 | Compliant, unchanged | 2026-12-09 TS rows; the panel now also fades (library, FD10). |
| C10 | preview-mode, *Sample characters*, rules 1 to 6; anti-pattern #128 | Compliant, unchanged | `Sim.Sample`, `Sim.SampleCrowd`; `tests/test_real_name.lua`. |
| C11 | preview-mode, *Kept current at every release*: **Coverage** | Compliant in data; depth owed | Every element the release adds that the preview draws is drawn (21 rows, no `—`). The scenario list's *why not* lacks the lock and the fade settings (→ TS-4). |
| C12 | preview-mode, *Kept current at every release*: **Currency** | Carry-over | The new features name no game content. Retail's sample gear and trinket (2026-12-09 TS-15) still name the 212xxx items (`modules/MockFights.lua:65`, `modules/MockRotations.lua:51`): an older, unchanged feature, carried as DEFERRED (03). |
| C13 | preview-mode, *Kept current at every release*: **Fidelity** | Compliant | Every scenario plays to its end headless (`tests/test_sim.lua`, `tests/test_sim_race.lua` green); no retired key or removed control is driven (above). |
| C14 | localization | Compliant | TEST and SIM through `L` (`core/WidgetsSetup.lua:311`); the fade rows' labels through `L`. |
| C15 | testing-§12 (a test that cannot fail) | Compliant | The marker, fade and grip cases each name what turns them red (`-- red under:`) and drive the real frames. |
| C16 | documentation (the Documentation map) | Compliant | `docs/test-sim/<date>/` registered (`docs/ARCHITECTURE.md:327`). |
