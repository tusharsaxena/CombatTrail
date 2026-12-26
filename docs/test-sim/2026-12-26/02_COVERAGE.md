# Test and sim mode re-look 2026-12-26 — 02 Coverage (Ka0s Combat Trail)

The rows are 01's section 1.1: what changed since `2.1.0-release` and reaches test or sim data, plus a
re-check of the 2026-12-16 rows and the carried currency row. Marks follow the playbook: `T` test mode,
`S:<scenario>#<step>` a scenario step, `K:<file>:<line>` a headless case only, `M:<ID>` a smoke row,
`—` not covered, `n/a` cannot apply. "Both" where Retail and WoW Forever do not differ.

## The session's sample build (F2)

| # | Row | Test mode (R / F) | Scenario (R / F) | Suite | Smoke |
|---|---|---|---|---|---|
| SB-a | Test mode's sample history reads as it did before F2 (every board, note, race on Retail) | T / T | S: any (the sim's history) / same | K:test_preview:208, :233; K:test_race_preview:245 | M:PL3 |
| SB-b | The second and later starts are quick (one build a session) | T / T | S: a second scenario / same | K:test_preview:253 | M:PL3 |
| SB-c | A note, usage edit or delete on a sample stays on that copy; the next test mode starts without it | T / T | n/a (the sim's history is not edited by a step) | K:test_preview:253 | **—** |
| SB-d | A copy is dated from the ask (the list's "N h ago" column moves with the clock) | T / T | S: any / same | K:test_preview:253 | M:PL3 (reads "as before") |
| SB-e | A settings change (the dummies, the late-cast list, a profile) rebuilds: a race's kind and flags follow it | T / n/a (no races) | S:race-flagged#any / n/a | K:test_preview:253 (the rebuild), K:test_sim_race:281 (the flag) | — (no row edits the lists between two test starts) |

## The Results window's source swap under the caches (F3 to F9)

| # | Row | Test mode (R / F) | Scenario (R / F) | Suite | Smoke |
|---|---|---|---|---|---|
| RC-a | Test mode turned on over a Results window **already open and painted on the live store**: the Fights list redraws to the samples under the TEST strip | T / T | S:newbest#Results window (opens it, usually from closed) / same | **—** (`K:test_results_table:885` reads the source, not the rows) | **—** |
| RC-b | The same with the Insights tab shown, and a hidden Insights tab showing the samples on its next show (F7's quiet `SampleView`) | T / T | n/a (no step switches tabs) | K:test_insights:363 (by `ResultsSource.Use`, not through test mode) | **—** |
| RC-c | Test mode off over the open window: the live list and Insights come back, selection and grouping as the player left them | T / T | S: any, at stop / same | **—** | **—** |
| RC-d | A re-open or tab switch with nothing moved repaints nothing (live) | n/a (live store) | n/a | K:test_results_table (F6 cases) | M:PL4 |
| RC-e | A saved fight appears one frame later in an open window (live) | n/a | n/a (the sim opens the window after its save) | K:test_results_table (F6 cases) | M:PL5 |

RC-a to RC-c are drawn today (01: the route moves the sequence on every swap), so the player meets
them correctly; what is missing is the case that would go red if a later cache change dropped the
swap from the key, and the smoke row that looks at it.

## The icon crop (IR-R)

| # | Row | Test mode (R / F) | Scenario (R / F) | Suite | Smoke |
|---|---|---|---|---|---|
| IC-a | Every sample spell, trinket and potion icon on the lanes, HUD, Results rows and tooltips is cropped 0.08 | T / T | S: any / same | K:test_icon_crop | M: section 12 (owner reported pass) |
| IC-b | A lane's *Icon zoom* at its new minimum (8%) and at 40% | T / T (the sample lanes) | S: any / same | K:test_icon_crop | M: section 12 |

## Currency (carried, 2026-12-09 TS-15)

| # | Row | Test mode (R / F) | Scenario (R / F) | Suite | Smoke |
|---|---|---|---|---|---|
| CU-a | The sample fight's Loadout gear is the release's season | **— (The War Within S1) / T (1.60.1)** | same as test mode | K:test_showcase:142 (Forever spells only) | M:M16 (Retail; notes the season) |
| CU-b | The sample trinket and potion on the Usage tab and the lanes are the release's season | **— / T** | same | — | M:M16 |
| CU-c | The bosses, dungeon, key, delve and world target are the release's season | T / T | S: every fight scenario / same | K:test_showcase:282 (Forever), K:test_preview:208 | M:M16 area |
| CU-d | The character level and item levels match the release's ranges | **unverified / T** | same | — | — |

## The 2026-12-16 rows, re-checked

The fade under test mode and the sim (2026-12-16 TS-1, TS-2) and the smoke rows SM-CT-M24, M25 are
present; the cases are green in today's baseline. The fold's marker cases and the locked-grip cases
are green. **Fidelity:** no data set or step names a removed option or drives a vanished control;
`MockFights.Dataset`'s callers (`modules/Preview.lua:443`, `:475`) read the copy's shape, which is the
build's (`{ fights, slices }`). The renamed `Build` has no caller outside `Dataset` and the suites.
Both race scenarios and fight scenarios still play to their ends headless (the `test_sim*.lua` suites
are green).

## Totals

| Class | Retail | WoW Forever |
|---|---|---|
| Rows | 19 | 19 (SB-e, CU rows apply; races n/a) |
| Covered by `T`/`S` with a pinning case | 9 (SB-a, SB-b, SB-d, SB-e, IC-a, IC-b, CU-c, plus RC-d, RC-e as live-only `K`+`M`) | 9 |
| Drawn by `T` but neither pinned through test mode nor smoked | 4 (SB-c smoke only; RC-a, RC-b, RC-c) | 4 |
| Not current (`—`) | 3 (CU-a, CU-b, CU-d) | 0 |
| `n/a` | the live-only rows' test and sim columns | SB-e's test column (no races) |

## Event-driven features with no scenario step

- **F6, a saved fight appearing in an open Results window a frame later.** No step: the sim saves into
  its own store at *Combat ends* and opens the window at its last step, so the window is not open when
  the save lands. A step that opened the window first would reorder every fight scenario for a
  perf mechanism the player cannot see; it stays a suite case and SM-CT-PL5. Not a new *why not* line:
  the sim still opens the window where it did.
- **F1, the *counting…* line.** A settings-panel line, not a display; outside the sim's reach by
  definition (the History page reads the real store).
- **The earlier carry-over (2026-12-09 TS-10):** the call-out's CANCELED, TIME_UP and a race restart
  still have no step; `docs/slash-dispatch.md` records the *why not*. Unchanged.

## The standards check

| Rule | Finding |
|---|---|
| preview-mode, *Preview / test mode* (session-only, ended by combat, refused in it, not cleared by re-lock; the Master-controls row, the launcher, the picker) | Compliant, unchanged. The session build is a file-local, never SavedVariables (savedvariables). |
| preview-mode, *A test mode MUST say so on the display* and *Where the strip sits* (anti-patterns #97, #118) | Compliant, unchanged; the fold's own marker (2026-12-16) still pinned. |
| preview-mode, *A display fades in and out* (anti-pattern #134) | Compliant; 2026-12-16 TS-1, TS-2 pinned. |
| preview-mode, *MUST NOT hand an invented game-content id to the client* | Compliant. The sample's item and spell ids are real ids on each client; the copy changes none. |
| preview-mode, *The in-game simulator* (Compat routing, the seam's `Unwrapped()`, the refusals, nothing sent, no SavedVariables, a clean stop, the step panel on every start, #112, #126) | Compliant, unchanged (`tests/test_sim.lua:434`, `:473`, `:219`, `:387`). Host contract H4, H5, H8 at Sim 9.3.13.8: no change. |
| preview-mode, *Sample characters* rules 1 to 6 (#128) | Compliant. All people from `Sim.Sample`/`Sim.SampleCrowd`. |
| preview-mode, *Kept current at every release*, **Coverage** | One gap of pinning (RC-a to RC-c, SB-c): the release's Results caches change how test mode's swap reaches the window, and no case or smoke row drives it. Fix list TS-2, TS-3. |
| preview-mode, *Kept current at every release*, **Currency** | **Not current on Retail**: the sample gear, trinket and potion are The War Within Season 1's against a 12.1.7 release (CU-a, CU-b, CU-d). Deferred twice; the owner's regenerate request is the release this was deferred to. Fix list TS-1. |
| preview-mode, *Kept current at every release*, **Fidelity** | Compliant: every data field is still read, no removed option or vanished control, every scenario plays to its end. |
| testing-§12 (a test that cannot fail) | TS-2's case is written so a sequence not moved on a swap turns it red. |
| automated-tests-§5 | This bundle is evidence for the release's *Preview and simulation data* answer; the release run writes it. |
