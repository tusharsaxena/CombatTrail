# Test and sim mode re-look 2026-12-09 — 02 Coverage and standards check (Ka0s Combat Trail)

These matrices use the rows from 01 §1.1 and the sources from 01 §1.2. Each cell names how the row is
covered on that client.

| Mark | Meaning |
|---|---|
| `T` | Plain `/ct test` (the held fight at 0:25, its lanes loop, the sample history) |
| `T:<word>` | `/ct test race <word>` (Retail) |
| `S:<scenario>#<step>` | A sim scenario step, through the real engine |
| `P` | A one-shot preview |
| `K:<file>` | Only a headless case covers it |
| `M:<ID>` | A smoke row checks it in game |
| `—` | **Not covered (a gap)** |
| `n/a` | Cannot apply, with the reason in the Notes column |

Test mode feeds the views' real render paths (01 §1.2 A), so a **rendering option** row is `T`
whenever the sample carries the fields the option reads. The player sets the option, and test mode
draws it. Such a row is `—` only when the data lacks what the option needs.

## 2.1 The lanes

| # | Row | Retail | Forever | Notes |
|---|---|---|---|---|
| L1 | Player lane casts, typical | `T`, `S:newbest#fight`, `M:SM-CT-M1` | `T`, `S:newbest#fight`, `M:SM-CT-M1` | |
| L2 | Pet lane casts | `T`, `S:newbest#fight` | `T`, `S:newbest#fight` | The pet rows are Claw, Stomp and Beast Cleave, or Claw and Bite |
| L3 | Interrupted mark | `K:test_lane_render` | `K:test_lane_render` | The sample marks a cast interrupted by a 2 percent seeded chance (`modules/MockFights.lua:46`, `:291`). Nothing pins that the held window or a 15 s scenario has one (TS-14) |
| L4 | Long-cooldown glow | `T` | `T` | Bestial Wrath (90 s and 120 s) and Call of the Wild or Rapid Fire are over `glowMinCD` |
| L5 | GCD ticks, now line, label, background, borders | `T` | `T` | Each option is read by the real render path |
| L6 | An ignored spell left out | `T` | `T` | `Preview.FeedLanes` honors `LaneCasts.IsIgnored` (`modules/Preview.lua:126`). Auto Shot 75 is in both seeds |
| L7 | Direction, stack, show name, icon size, scale, width, seconds (min and max) | `T` | `T` | |
| L8 | Free, docked and unit-frame anchoring; strata and level | `T` | `T` | The real anchoring. Unit-frame mode needs a supported unit frame addon |
| L9 | Visibility rules (hide after N s, mounted, resting, combat alpha) | `n/a` | `n/a` | By design: the preview forces the lanes up at full alpha so they can be placed (`modules/LaneVisibility.lua:165-166`) |
| L10 | Empty lane | `n/a` | `n/a` | The live default before any cast, seen without data |
| L11 | **Test-mode marker on each lane the player positions** | `—` | `—` | No strip, badge or tagged handle. The edit overlay has no `TEST` tag (`modules/LaneAnchor.lua:391-411`). TS-1 |
| L12 | **Sim marker on each lane** | `—` | `—` | TS-1 |
| L13 | A secret spell ID in combat | `K:test_lane_casts` | `n/a` | Retail only |

## 2.2 The DPS HUD

| # | Row | Retail | Forever | Notes |
|---|---|---|---|---|
| H1 | Idle body, *No fight yet* | `K:test_hud_idle_layout` | `K:test_hud_idle_layout` | The live default, seen without data, so not a gap |
| H2 | Live body: clock, target line, Damage and DPS with the pet's figures | `T`, `S:newbest#fight`, `M:SM-CT-M6` | `T`, `S:newbest#fight`, `M:SM-CT-M6` | |
| H3 | Pace bar ahead | `T`, `S:newbest#fight` | `T`, `S:newbest#fight` | `TEST_FACTOR` 1.03 |
| H4 | Pace bar behind | `S:behind#fight` | `S:behind#fight` | |
| H5 | No pace (no best on the board) | `S:first#fight` | `S:first#fight` | |
| H6 | `paceAgainst` last and none | `T` | `T` | `modules/Hud_Best.lua:280-282` paces a sample against the sample history |
| H7 | Damage chart | `T`, `S:*#fight` | `T`, `S:*#fight` | |
| H8 | Spell rows, overflow at the default 5 | `T` | `T` | About 13 rows on Retail and about 9 on Forever, so it scrolls at 3 to 8 |
| H9 | Spell rows at `hud.bars` 15 | `T` | `T` | Under full on both clients, which is still representative |
| H10 | Breakdown tooltip, the paw on pet rows | `T` | `T` | |
| H11 | Card: Saved and New best with its gain | `S:newbest#card`, `T:result` | `S:newbest#card` | |
| H12 | Card: Saved, behind the best | `S:behind#card` | `S:behind#card` | |
| H13 | Card: Not saved, shorter than N s | `S:short#card`, `M:SM-CT-M3` | `S:short#card`, `M:SM-CT-M3` | Judged with the player's own minimum |
| H14 | Card: Not saved, the meter lost it | `S:lost#card` | `S:lost#card` | |
| H15 | Card: Not saved, filtered out | `K:test_record` | `K:test_record` | A sim fight is a raid boss. Only the player's own filters (bosses only is off by default, a content kind switched off) can make it `filtered`. TS-18 records why there is no scenario |
| H16 | Card: Not saved, no readable character | `K:test_record` | `K:test_record` | A live-only fault. TS-18 records why there is no scenario |
| H17 | `showSkipReason` off (a bare *Not saved*) | `S:short#card` | `S:short#card` | With the player's setting off |
| H18 | Layout toggles (clock, target, figures, pace, chart, spells); title bar, title and footer hidden | `T` | `T` | |
| H19 | Docked Combat Sequence drawer: casts, pet casts, buffs gained and lost, target debuffs gained and lost | `T`, `S:*#fight` | `T`, `S:*#fight` | `MockFights.SequenceOf` (`modules/MockFights.lua:515-531`) |
| H20 | Drawer: a debuff on the player, gained and lost | `—` | `—` | No rotation row makes one. TS-7 |
| H21 | Drawer: the player's death | `—` | `—` | `race-died` plays no DIES line. TS-7 |
| H22 | Test strip under the title bar | `T`, `K:test_preview`, `M:SM-CT-M1`, `M:SM-CT-H8` | `T`, `K:test_preview`, `M:SM-CT-M1` | |
| H23 | Sim strip | `S:*#combat`, `K:test_sim` | `S:*#combat`, `K:test_sim` | |
| H24 | Strip with the title bar hidden | `T`, `K:test_window_chrome` | `T`, `K:test_window_chrome` | The library docks to the top edge |
| H25 | Race button on the title bar | `T:running`, `K:test_hud_race_button` | `n/a` | Race mode is Retail's (clients-§4) |
| H26 | Auto-open on the pull, fade after N s, hold on mouse | `K:test_hud_states` | `K:test_hud_states` | The preview opens the HUD itself and holds it. TS-18 records why there is no scenario |
| H27 | Secret figures, chart, pace and breakdown in combat | `K:test_hud_states`, `K:test_hud_chart`, `K:test_hud_pace`, `K:test_hud_breakdown` | `n/a` | Retail only |

## 2.3 The detached Combat Sequence window

| # | Row | Retail | Forever | Notes |
|---|---|---|---|---|
| Q1 | The window draws the sample sequence | `T`, `S:*#fight`, `K:test_preview` | `T`, `S:*#fight`, `K:test_preview` | |
| Q2 | Columns, sort, throttle, time format, washes, chips, fill, rows (3 to 40), scale, alpha | `T` | `T` | A 60 s held fight has well over 40 lines, so it overflows |
| Q3 | **Test-mode marker** | `—` | `—` | `modules/LogWindow.lua` builds a title-bar window (`:294-327`) and no strip. TS-2 |
| Q4 | **Sim marker** | `—` | `—` | TS-2 |
| Q5 | A debuff on the player; the player's death | `—` | `—` | TS-7 |

## 2.4 The Results window

| # | Row | Retail | Forever | Notes |
|---|---|---|---|---|
| R1 | Fight list, typical and overflow | `T` (40 fights, 16 races) | `T` (21 fights) | |
| R2 | Filters, grouping, sort, every content kind | `T` | `T` | Forever holds raid, dungeon, battleground and world only, by clients-§4 |
| R3 | A list filtered to nothing, and the empty list | `T` (the player's filters) | `T` | The empty list is the live default |
| R4 | Detail: chart, spells, usage (trinket, potion, food, dry), targets, Combat Sequence | `T` | `T` | |
| R5 | Detail: Loadout, talents | `—` | `—` | A sample carries no talent loadout (`modules/MockFights.lua:8-12`), so the talents part never draws. TS-8 |
| R6 | Detail: Loadout, gear and stats | `T` | `—` (the gear names; stats `T`) | Forever: four sample items have no `ItemSparse` name on 1.60.1.71346 (01 §1.4). TS-16 |
| R7 | Note, short | `T` | `T` | |
| R8 | Note at its 200-character limit | `—` | `—` | Wrapping and truncation are never drawn. TS-17 |
| R9 | Ability timeline, icons and ticks | `T` | `T` | `results.timelineMarks` |
| R10 | Gear view, compare view | `T` | `T` | |
| R11 | Insights tab | `T` | `T` | |
| R12 | Race detail: Timing and Flags, every status, kind, length and flag | `T` (`modules/MockRaces.lua:43-67`) | `n/a` | Race mode is Retail's |
| R13 | Test strip, sim strip | `T`, `S:*#results`, `M:SM-CT-R26` | `T`, `S:*#results` | |
| R14 | Save and Reset view refused on the sample, with its line | `—` | `—` | `modules/Results_Fights.lua:939-981`: no case, no smoke row. TS-11 |
| R15 | Season content (gear, trinket, potion, item level) | `—` (drawn, but last expansion's) | `T` | TWW Season 1 items at 721.4 item level beside a Midnight raid. TS-15 |
| R16 | Forever content names | `n/a` | `—` (drawn, but Retail content) | The Forever history names Midnight content. TS-6 |

## 2.5 The Race window (Retail; every row `n/a` on Forever, clients-§4)

| # | Row | Retail | Notes |
|---|---|---|---|
| W1 | Idle body with Your best and Top races on a sample board | `—` | No state word holds it. Live, it draws the player's own, usually empty, race history. TS-9 |
| W2 | Armed | `T:armed`, `S:race-*#raceArmed`, `M:SM-CT-RM41` | |
| W3 | Running: clock, time bar, chips, Best by now, Checkpoints | `T:running`, `S:race-newbest#raceRun`, `M:SM-CT-RM87` | |
| W4 | Stop!: tail, time in combat, late casts, Stop Now | `S:race-newbest#raceEnd`, `S:race-flagged#raceEnd` | |
| W5 | Waiting: the sticky-combat hint | `S:race-sticky#raceEnd` | |
| W6 | Result: new best | `T:result`, `S:race-newbest#raceCard` | |
| W7 | Result: behind, first, incomplete, died, flagged, shared | `S:race-behind`, `S:race-first`, `S:race-incomplete`, `S:race-died`, `S:race-flagged`, `S:race-shared` (each `#raceCard`), `M:SM-CT-RM42` | |
| W8 | Attached RIGHT, LEFT, TOP, BOTTOM, and detached; `matchHud`; the clock left or both | `T`, `K:test_sim_race` | |
| W9 | Test strip, sim strip | `T:*`, `S:race-*`, `M:SM-CT-RM94` | |

## 2.6 Call-out, toast and chat lines

| # | Row | Retail | Forever | Notes |
|---|---|---|---|---|
| C1 | Countdown numbers and STOP at the buzzer | `S:race-newbest#raceRun`, `S:race-newbest#raceEnd`, `M:SM-CT-RM88` | `n/a` | Race mode is Retail's |
| C2 | FAILED | `S:race-incomplete#raceEnd`, `S:race-died#raceEnd` | `n/a` | |
| C3 | NEW_BEST | `T:result`, `S:race-newbest#raceCard`, `S:newbest#card` | `n/a` | |
| C4 | CANCELED, TIME_UP | `—` | `n/a` | "CANCELED and TIME_UP are never said" (`modules/SimRace.lua:31-32`). TS-10 |
| C5 | A marker on the call-out while it says a sample's word | `—` | `n/a` | The standard is silent on a transient call-out. Recorded as a gap (03, G-1) |
| B1 | Fight new-best toast | `S:newbest#card` (`toast.fights` on), `M:SM-CT-M7` | `S:newbest#card`, `M:SM-CT-M7` | |
| B2 | Race new-best toast | `T:result` (`P`), `S:race-newbest#raceCard` | `n/a` | |
| B3 | A marker on a sample's toast | `—` | `—` | The same gap (03, G-1) |
| X1 | Race-armed and race-result chat lines, printed | `S:race-*#raceArmed`, `S:race-*#raceCard` | `n/a` | Printed, never sent (events-frames-taint-§11) |
| X2 | Share line | `K:test_share` | `K:test_share` | The Share button is disabled under test mode (audit CT-10) |

## 2.7 Event-driven features with no scenario step

| Feature (01 §1.1) | Step that would exercise it, or why a scenario cannot |
|---|---|
| 3. The HUD opens on the pull and fades N s after | A scenario that leaves the HUD closed and lets `hud.show` decide. Not taken: the sim opens the HUD itself, so its steps stay readable beside it. The fade starts only after the card, and the Results window opens at the same moment. TS-18 records the why-not |
| 3. Not saved: filtered out | A scenario judged against a content kind the player has switched off. It depends on the player's own settings, which the sim never writes. TS-18 |
| 5. A debuff on the player; the player dies | The `race-died` scenario dies but plays no DIES line, and no rotation row makes a debuff on the player. TS-7 |
| 6. The pet is summoned or dismissed mid-fight | A step that drops the pet. Not taken: the sample is a hunter whose pet is always out. Covered by `K` in the lanes and meter cases. TS-18 |
| 7. A training dummy is targeted: auto-show and auto-arm | A scenario would have to answer the target reads (`UnitGUID("target")`) through the seam, and this seam wraps nothing by design (`core/SimSetup.lua:3-6`, `:21-24`). TS-18 |
| 9. A race restarted within `restartGap` | A `race-restart` scenario. Shown as a history row (`modules/MockRaces.lua:59`, `restartedAt`). Left for later (TS-10) |
| 9. A race canceled, or out of time | Steps that say CANCELED and TIME_UP. TS-10 |
| 10. A race resumed after `/reload` | A reload ends every session-only store, the sim's included. Cannot be a scenario. TS-18 |
| 11. The purge | Draws nothing |

## 2.8 Totals

Each per-client cell is counted once, on the best mark it carries: `T`, `U`, `S` or `P` first, then
`K`, then `M`. A cell drawn with wrong or stale content (R6 on Forever, R15 on Retail, R16 on Forever)
counts as `—`.

| Client | Rows | `T`/`U`/`S`/`P` | `K` only | `—` | `n/a` |
|---|---|---|---|---|---|
| Retail | 80 | 54 | 8 | 15 | 3 |
| Forever | 80 | 39 | 6 | 13 | 22 |

The 80 rows break down as 13 lanes, 27 HUD, 5 detached window, 16 Results, 9 Race window, and 10
call-out, toast and chat. Forever's `n/a` cells are Race mode's (the Race window, the call-out, the
race toast and the race chat lines), plus the secret-value rows, the race button and the race detail.

| Client | `—` cells | `K`-only cells |
|---|---|---|
| Retail | L11, L12, H20, H21, Q3, Q4, Q5, R5, R8, R14, R15, W1, C4, C5, B3 | L3, L13, H1, H15, H16, H26, H27, X2 |
| Forever | L11, L12, H20, H21, Q3, Q4, Q5, R5, R6, R8, R14, R16, B3 | L3, H1, H15, H16, H26, X2 |

Every surface's main states are drawn by test mode or a scenario on both clients. The gaps are:

- two missing markers: the lanes and the detached window, on both clients;
- the Forever identity shape and the Forever board content;
- two Combat Sequence line kinds: a debuff on the player, and death;
- the talents part of the loadout;
- the Race window's idle body;
- last expansion's season gear on Retail;
- two call-out words (CANCELED and TIME_UP);
- a long note;
- a marker on transient displays (the call-out and the toast), which the standard does not rule on.

## 2.9 The standards check (v2.128.0)

Each item cites the rule. The rule's text is in the fetched standard, not here. preview-mode has no
numbered subsections, so its parts are named by heading.

### preview-mode, the test mode

| # | Rule | Verdict | Evidence |
|---|---|---|---|
| S-0 | *Preview / test mode*: a test mode, session-only, ended by combat and refused in it, not cleared by re-locking, a Master-controls *Test mode* row (options-ui-§15) | Compliant | `modules/Preview.lua:26-30`, `:302-307`, `:468-470`; `settings/General.lua:53-74`; `K:test_preview` (combat, Reset all settings, the stand-down) |
| S-0b | The launcher's *Test mode* entry drives the same handler (launcher-§2) | Compliant | `core/LauncherSetup.lua:117-118` → `NS.ToggleTestMode` |
| S-0c | The skin picker enters test mode (skinning-§10) | Compliant | `core/SkinSetup.lua`, `K:test_preview` (the first-run picker case) |
| S-0d | The same render path as live data | Compliant | 01 §1.2 A, read paths |
| S-1 | *A test mode MUST say so on the display* and *Where the strip sits*: every HUD display drawing placeholder data carries the strip on its edge, or its tagged drag handle. Anti-pattern #97 | **Not compliant** | The lanes draw sample casts (`modules/Preview.lua:180-206`) and carry no strip, badge or tagged handle. A free lane is a HUD display the player positions on its own (the Player lane by default, `defaults/Profile.lua:84`). Binding: the addon vendors v1.129.0, past the v1.103.0 adoption gate. TS-1 |
| S-2 | The same, for a window. Anti-pattern #97 | **Not compliant** | The detached Combat Sequence window is a title-bar window (`modules/LogWindow.lua:294-327`) and draws the sample sequence (`K:test_preview` "…in the detached window too") with no strip. TS-2 |
| S-3 | *One marker per mode on screen* | Compliant | The HUD drops the title word while a strip shows (`modules/Hud.lua:620-630`); the Results window and the Race window carry the strip alone |
| S-4 | *Where the strip sits*: placed by the library's docking, never by hand (anti-pattern #118) | Compliant | `core/WidgetsSetup.lua:123-145` passes a `dock` spec; `modules/Hud.lua:608-614`, `modules/Results.lua:555-563` |

### preview-mode, the simulator

| # | Rule | Verdict | Evidence |
|---|---|---|---|
| S-5 | *The in-game simulator*: built on LibKa0s-Sim-1.0, with Compat routing | Compliant | `core/SimSetup.lua`, `modules/Sim.lua:351-381`. Every member is declared pure, because the sim fakes no client answer (`core/SimSetup.lua:3-6`). That is allowed: what the sim reads is the addon's own data |
| S-6 | *Asserts in its own suite that `seam:Unwrapped()` is empty* (Sim document H2) | **Not compliant** | No such case. `tests/test_surface_parity.lua:100` checks the stub's member names only. TS-5 |
| S-7 | *MUST refuse to start … while test mode is on; in combat, in an instance, or in a group* (Sim document H5, which adds "test mode refuses while a simulation runs") | **Not compliant** | `Preview.Refusal` covers combat, a fight being read and a real race only (`modules/Preview.lua:302-307`). A sim start while test mode is on switches test mode to the sim in place (`modules/Preview.lua:334-352`, `modules/Sim.lua:420-431`), and `/ct test` during a sim switches back. There is no instance or group rule. TS-3 |
| S-7b | Stood-down refusal (slash-commands-§7) | Compliant | The dispatcher refuses the feature verb; `Preview.Start` is silent while stood down (`:337`); the descriptor's `isStoodDown` backstop (`modules/Sim.lua:364`) |
| S-8 | *MUST NOT* send, act on a real player, or write SavedVariables; a clean stop | Compliant | Samples go to the views' receivers, never the bus (`modules/Sim.lua:61-62`, `modules/SimRace.lua:33-36`). Chat lines print (events-frames-taint-§11). The record lives in the sample history only. `sim:After` is not used: the beats are AceTimers canceled on every stop and on the stand-down's `CancelAllTimers` (`modules/Sim.lua:52-53`, `:132-135`). `K:test_sim` checks two stores; byte identity is TS-11 |
| S-8b | Host contract H4 (byte-identical saved tables across a session), H5 (destructive commands refuse while a session is active) and H6 (`sim:Stop("standDown")` first) | Partly | H4: selected keys only (`tests/test_sim.lua:46-47`). TS-11. H5: `/ct purge` runs mid-session (`settings/Slash.lua:77-78`, `modules/Retention.lua:134`). It touches only the real store, never the sample. TS-13. H6: the stand-down stops the session with reason `"stop"` through `Preview.Suspend` → `Sim.Cancel` (`modules/Preview.lua:443-451`, `modules/Sim.lua:407-414`, `:441-448`). TS-12 |
| S-9a | The step panel on every start (anti-pattern #126) | Compliant | The library shows it from v1.113.0. `prepare` calls `ShowPanel` (`modules/Sim.lua:315`). `K:test_sim` "the window's own Start, a typed start after a close and a restart show the step window". `M:SM-CT-M8` |
| S-9b | Three surfaces onto one handler, and the Master-controls *Sim mode* checkbox reading the live state (anti-pattern #112) | Compliant | 01 §1.2 C |
| S-9c | The session marked: the step panel stays and the windows carry the cyan strip | Compliant on the HUD, Results and the Race window; **not** on the lanes and the detached window | S-1 and S-2 |

### preview-mode, the sample characters

| # | Rule | Verdict | Evidence |
|---|---|---|---|
| S-9 | *Sample characters*, rule 3: Forever is `First Surname` with no realm in the identity | **Not compliant** on Forever | `MockFights.Character` writes `name = row.name` (`Samplehunter`) and `realm = Samplerealm` on both clients (`modules/MockFights.lua:107-111`, `:226-231`). The library's Forever row carries `fullName = "Samplehunter Mockstride"` (`libs/LibKa0s/Sim.lua:396-416`). A real Forever `who.name` is the whole pair (`modules/Identity.lua:51-52`). Rules 1 to 5 bind because the addon adopted the library's sample data (AD-87-CT). TS-4 |
| S-10 | Rules 1, 2, 4 and 5 | Compliant | The library's names; `Samplerealm` and `Mockrealm`; both hunters have a pet; names never pass through `L` (`modules/MockFights.lua:108-111`) |
| S-11 | Rule 6: every name from the library (anti-pattern #128) | Compliant | `modules/MockFights.lua:69-106`; `K:test_sample_names`, `K:test_showcase` |

### preview-mode, *Kept current at every release*

| # | Count | Verdict | Evidence |
|---|---|---|---|
| S-12 | Coverage | Gaps | 2.1 to 2.7. The scenario list's why-nots are not stated where a player reads the scenario list. TS-18 |
| S-13 | Currency | Gaps | Every Retail and Forever spell and item ID resolves at the live builds (01 §1.4). Retail's gear, trinket, potion and item level are last expansion's (TS-15). Forever's boards name Retail content (TS-6). Four Forever items have no static name (TS-16) |
| S-14 | Fidelity | Compliant, with one exception | Every field the samples carry is still read: `test_showcase` holds the parts to each other, and `test_preview` holds the strip. Every option a step sets still exists (the sim writes none). Every scenario plays to its end headless (`test_sim`, `test_sim_race`). The exception: `race-died` says the player died but its Combat Sequence has no death line (TS-7) |
| S-15 | The release answer in `ANALYSIS.md` | Not yet due | No release since v2.87.0 (01, Earlier answers) |

### Neighbors

| # | Rule | Verdict | Evidence |
|---|---|---|---|
| S-16 | slash-commands: the `test` and `sim` rows; refusals by hold | Compliant | `settings/Slash.lua:71-76` |
| S-17 | events-frames-taint-§11: sends under either mode print | Compliant for the race lines; the Share button is disabled rather than printing (audit CT-10, not repeated) | `modules/SimRace.lua:118`, `:188-190` |
| S-18 | localization: labels through `L`, names never | Compliant | `modules/Sim.lua:357`, `:262-266`; `modules/SimRace.lua:150-158` |
| S-19 | savedvariables: session-only stores; `general.testMode` and `general.simMode` virtual | Compliant | `defaults/Profile.lua` carries neither key |
| S-20 | testing-§5 and testing-§12: the case inventory and badge; no test that cannot fail | Compliant | Each preview and sim case asserts what the view received |
| S-21 | clients-§4: per-client gating at registration | Compliant | 01 §1.4 |
