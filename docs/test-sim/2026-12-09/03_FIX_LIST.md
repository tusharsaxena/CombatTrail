# Test and sim mode re-look 2026-12-09 — 03 Fix list (Ka0s Combat Trail)

Phase 2a of `/dev-copilot:wow-test-sim-mode-data`. These are the gaps from 02, ranked by priority.
Nothing here is changed yet: this file is the proposal Phase 2b executes once it is approved.

**Fix kinds:** data, state, scenario, step, suite-only, smoke, doc, standard. "Both" means Retail and
WoW Forever.

## P1 — wrong or unsafe

### TS-1 — The lanes carry no test or sim marker

- **Closes:** L11, L12 (both clients), and part of S-9c.
- **Kind:** standard (preview-mode, *A test mode MUST say so on the display*, *Where the strip
  sits*; anti-pattern #97).
- **Evidence:** test mode loops sample casts on the lanes (`modules/Preview.lua:180-206`), and the
  sim feeds them (`modules/Sim.lua:151`), but no lane carries a strip, a badge or a tagged handle.
  The edit overlay's text has no mode tag (`modules/LaneAnchor.lua:391-411`).
- **Fix:** the library's `TestStrip` (amber) and its sim flavor (cyan), through `NS.MakeTestStrip`
  and `NS.MakeSimStrip` (`core/WidgetsSetup.lua:123-145`). Each is docked to a lane's top edge,
  outside it, in the chrome band, taking no mouse. A strip goes on every lane the player positions
  on its own (free or on a unit frame). A lane docked to the other lane rides under that lane's
  strip, because "each HUD display the player positions on its own carries its own strip". Shown
  while `Preview.Mode()` is `test` or `sim` and the lane is shown; hidden on every stop. The strip
  text goes through the locale table.
- **Files:** `modules/LaneRender.lua` (or `LaneAnchor.lua`, beside the overlay), `locales/enUS.lua`,
  `README.md:26`, `docs/scope.md`, and the module headers.
- **Test:** `tests/test_preview.lua` "test mode puts a strip on each free lane, and the sim its cyan
  one; a docked lane carries none" (`-- red under:` the lanes building no strip). It asserts the
  Player lane's strip is shown in test mode, the sim strip in a sim, the Pet lane (docked) has none,
  and both are hidden after `Preview.Stop`.
- **Smoke:** SM-CT-M10, Both: `/ct test`, then `/ct sim newbest`, with the Pet lane free and then
  docked.
- **Clients:** Both.

### TS-2 — The detached Combat Sequence window carries no test or sim marker

- **Closes:** Q3, Q4 (both clients), and part of S-9c.
- **Kind:** standard (preview-mode, *Where the strip sits*, the window bullet; anti-pattern #97).
- **Evidence:** `modules/LogWindow.lua:294-327` builds a title-bar window that draws the sample
  sequence in test mode and in a sim (`K:test_preview` "…in the detached window too"). It builds no
  strip.
- **Fix:** the strip pair under its title bar, docked by the library as `modules/Results.lua:555-581`
  does, with the content moved down by the strip's offset. Shown while the window shows a sample
  sequence (`CombatLog`'s sample seam is up).
- **Files:** `modules/LogWindow.lua`, `locales/enUS.lua`.
- **Test:** `tests/test_preview.lua` "the detached Combat Sequence window carries the test strip,
  and the sim's in a sim" (`-- red under:` the window building no strip).
- **Smoke:** SM-CT-M11, Both: `sequence.home` detached, `/ct test`, then `/ct sim newbest`.
- **Clients:** Both.

### TS-3 — The sim's refusals: test mode, instance, group

- **Closes:** S-7.
- **Kind:** standard (preview-mode, *The in-game simulator*, *MUST refuse to start*; Sim document
  H5).
- **Evidence:** `Preview.Refusal` (`modules/Preview.lua:302-307`) covers combat, a fight being read
  and a real race only, and it is the descriptor's `refusal` (`modules/Sim.lua:369`).
  - With test mode on, `/ct sim newbest` switches test mode to the sim in place
    (`modules/Preview.lua:338-352`, `modules/Sim.lua:420-431`).
  - `/ct test` during a sim switches back.
  - There is no instance or group rule.
- **Fix:** a sim refusal beside the test refusal:
  - while test mode is on (*Sim mode is not available in test mode.*);
  - in an instance or in a group, through `NS.Compat` members read at call time;
  - test mode refusing while a sim session runs.

  Each refusal prints one line, and a refused tick leaves the box unticked.
- **Files:** `modules/Preview.lua`, `modules/Sim.lua`, `core/Compat.lua` (if the instance or group
  reads are not members yet), `locales/enUS.lua`, `docs/slash-dispatch.md`.
- **Test:** `tests/test_sim.lua` "the sim refuses in test mode, in an instance and in a group; test
  mode refuses during a sim" (`-- red under:` `Preview.Refusal` alone). Each refusal leaves
  `Sim.IsOn()` false and prints its line.
- **Test churn:** any case that switches test mode to the sim in place. `tests/test_sim.lua` and
  `tests/test_showcase.lua` start each from a clean state, to be confirmed in 2b.
- **Smoke:** SM-CT-M12, Both: each refusal in game, in a party and in a dungeon.
- **Clients:** Both.
- **Open decision D1:** conform, or ratify a deviation. The sim reads no world and sends nothing,
  so a deviation row is arguable. The recommendation is to conform.

### TS-4 — The Forever sample identity is not the client's shape

- **Closes:** S-9 (rule 3) and the Forever half of SM-CT-M6.
- **Kind:** standard (preview-mode, *Sample characters*, rule 3; forever-quirks-§4).
- **Evidence:** `MockFights.Character` writes `name = row.name` and `realm = MockFights.REALM` on
  both clients (`modules/MockFights.lua:107-111`, `:226-231`). The library's Forever row is
  `Samplehunter`, surname `Mockstride`, `fullName = "Samplehunter Mockstride"`
  (`libs/LibKa0s/Sim.lua:396-416`). A real Forever `who.name` is the whole pair, with the ruleset as
  the realm key (`modules/Identity.lua:51-52`, `:198`).
- **Fix:** on Forever, take each sample person's `fullName` as `who.name`. The realm stays a key the
  views never draw, because the Results window shows a realm only to tell two same-named characters
  apart (`modules/Results_Fights.lua:330-335`). Applies to the protagonist, the alt and the crowd
  targets' names.
- **Files:** `modules/MockFights.lua`, the `tests/test_showcase.lua` expectations, and
  `docs/smoke-tests.md` SM-CT-M6's Expect.
- **Test:** `tests/test_showcase.lua` "on WoW Forever every sample person is First Surname, as the
  client names one" (`-- red under:` the one-word name). Under `KA0S_KIT_CLIENT=forever` it asserts
  the main hunter's `who.name == Sim.Sample("forever")[1].fullName`. Retail is unchanged.
- **Smoke:** SM-CT-M6's Expect gains the Forever shape. The row has no sign-off, so nothing is
  cleared.
- **Clients:** Forever.

### TS-5 — No case asserts `seam:Unwrapped()` empty

- **Closes:** S-6.
- **Kind:** suite-only (preview-mode, *The in-game simulator*, the last bullet; Sim document H2).
- **Evidence:** no case. `tests/test_surface_parity.lua:100` checks only the stub's member names.
- **Fix:** one case, after the whole addon loads with the library present.
- **Files:** `tests/test_sim.lua`.
- **Test:** "sim: the seam wraps every Compat member: Unwrapped() is empty after load" (`-- red
  under:` a Compat member added after `core/SimSetup.lua`). In 2b, plant a member to see it fail,
  then remove it.
- **Smoke:** none. **Clients:** Both.

## P2 — a player-visible gap

### TS-6 — The Forever sample history names Retail content

- **Closes:** R16 (Forever) and part of S-13.
- **Kind:** data.
- **Evidence:** on Forever the boards are *The Voidspire* (Vorasius, Imperator Averzian,
  Fallen-King Salhadaar), *Murder Row* (Gutterlord Vex) and *Eversong Woods* (Gorehide Alpha)
  (`modules/MockFights.lua:117-148`). None is Forever content. Warsong Gulch is.
- **Fix:** a Forever board set picked once at FILE SCOPE (clients-§5): a 40-player raid and its
  bosses, a 5-player dungeon and its boss, and a world zone and creature that Forever has. Every
  instance, encounter and creature ID is checked against the `wowf` DB2 before it lands. The sim's
  `first` board needs a Forever boss with no history row.
- **Files:** `modules/MockFights.lua`; `tests/test_preview.lua` "the sample history spans the
  client's content kinds" (expectations).
- **Test:** `tests/test_showcase.lua` "on WoW Forever every sample board is Forever content"
  (`-- red under:` the shared Retail names). It asserts no Forever board names a Retail-only
  instance.
- **Smoke:** SM-CT-M13, Forever: `/ct test`, then read the Results list's targets and instances.
- **Clients:** Forever.

### TS-7 — The Combat Sequence never draws a debuff on the player or a death

- **Closes:** H20, H21, Q5 (both clients), and the fidelity exception in S-14.
- **Kind:** data and step.
- **Evidence:** `MockFights.SequenceOf` makes cast lines, buffs on the player and debuffs on the
  target only (`modules/MockFights.lua:515-531`). The `race-died` scenario says "you die"
  (`modules/SimRace.lua:59`) but plays no DIES line.
- **Fix:**
  - A made-up debuff on the player in each client's rotation, from a real ID per client, checked
    in the DB2. It feeds the sequence only, never the damage, like the `buff` and `debuff` rows.
  - A DIES line at `race-died`'s end, through the sample seam (`CombatLog.SampleAppend`).
  - Optionally a death line on one sample history fight, so the Results detail draws it in test
    mode.
- **Files:** `modules/MockRotations.lua`, `modules/MockFights.lua`, `modules/SimRace.lua`.
- **Test:**
  - `tests/test_preview.lua` "a sample sequence carries a debuff on the player, gained and lost"
    (`-- red under:` no player-debuff row).
  - `tests/test_sim_race.lua` "race-died's sequence ends with the player's death" (`-- red under:` no
    DIES line).
- **Test churn:** cases that count a sample fight's lines (`tests/test_preview.lua` "a long sample
  fight keeps the newest lines…").
- **Smoke:** SM-CT-M14, Both: `/ct test`, then read the drawer's DEBUFF rows. On Retail, also
  `/ct sim race-died`.
- **Clients:** Both (the death step is Retail's).

### TS-8 — The Results detail's talents part never draws in test mode

- **Closes:** R5 (both clients).
- **Kind:** data, plus a small read path.
- **Evidence:** a sample record carries no talent loadout, because interning one writes
  `db.global.loadouts` (`modules/MockFights.lua:8-12`). `Loadouts.Get` reads only the store
  (`modules/Loadouts.lua:194`). Gear already has an inline fallback for samples,
  `Loadouts.GearOf` (`:306-316`).
- **Fix:** carry the talents inline on a sample record and add `Loadouts.TalentsOf(record)`, the
  store key first and then the inline copy, mirroring `GearOf`. The Results loadout reads through it.
  The talent data is per client: a Retail loadout string, and on Forever the tree points already
  carried in `who.trees`.
- **Files:** `modules/Loadouts.lua`, `modules/MockFights.lua`, `modules/Results_Loadout.lua`.
- **Test:** `tests/test_results_detail.lua` "a sample fight's loadout draws its talents, and nothing
  reaches db.global.loadouts" (`-- red under:` no inline talents).
- **Smoke:** SM-CT-M15, Both: `/ct test`, open a fight's Loadout.
- **Clients:** Both.
- **Open decision D2:** take it now or defer it. It costs a render-path change.

### TS-9 — The Race window's idle body is never drawn on sample data

- **Closes:** W1 (Retail).
- **Kind:** a held state word.
- **Evidence:** `Preview.RACE_STATES = { "armed", "running", "result" }` (`modules/Preview.lua:67`).
  Live, the idle body draws the player's own race history, which is empty until they race.
- **Fix:** add the state word `idle`. `/ct test race idle` holds the Race window's idle body on a
  sample dummy board, with Your best and Top races from the sample races. It goes through
  `RaceSample.Hold` in an idle state, and the usage line changes to `[idle|armed|running|result]`.
- **Files:** `modules/Preview.lua`, `modules/RaceSample.lua`, `locales/enUS_Race.lua`,
  `docs/slash-dispatch.md`, the README's usage.
- **Test:** `tests/test_race_preview.lua` "the idle word holds the idle body with the sample
  board's best and Top races" (`-- red under:` the word refused).
- **Test churn:** the usage-line case ("an unknown word prints the usage…").
- **Smoke:** SM-CT-RM102, Retail: `/ct test race idle`.
- **Clients:** Retail.
- **Open decision D3:** the word's spelling. The recommendation is `idle`.

## P3 — depth

### TS-10 — The call-out's CANCELED and TIME_UP, and a race restart, have no step

- **Closes:** C4, and two rows of 2.7.
- **Kind:** scenario.
- **Evidence:** "No scenario is canceled or runs out of time past its buzzer, so CANCELED and
  TIME_UP are never said" (`modules/SimRace.lua:31-32`).
- **Fix:** `race-canceled` (a cancel step mid-race) and `race-restart` (a re-engage within
  `race.restartGap`). TIME_UP needs a race that never reads, which may not be reachable by a sample.
- **Files:** `modules/SimRace.lua`, `locales/enUS_Race.lua`.
- **Test:** `tests/test_sim_race.lua`, one case per scenario.
- **Test churn:** "the eight follow the fight scenarios…", because the scenario count moves.
- **Smoke:** SM-CT-RM103. **Clients:** Retail.
- **Recommendation:** defer. These are cost against a rare state.

### TS-11 — Suite depth: byte-identical saved tables, and the sample refusals

- **Closes:** S-8b (H4) and R14.
- **Kind:** suite-only.
- **Evidence:** `tests/test_sim.lua:46-47` and `tests/test_sim_race.lua:83-84` check selected keys
  only. `modules/Results_Fights.lua:939-981` has no case.
- **Fix:**
  - One case serializes `CombatTrailDB` before a whole `newbest` session and after it, and compares
    them byte for byte (Retail also `race-newbest`).
  - One case asserts Save view and Reset view refuse, with their line, while the sample shows.
- **Files:** `tests/test_sim.lua`, `tests/test_sim_race.lua`, `tests/test_results_table.lua`.
- **Smoke:** none. **Clients:** Both.

### TS-12 — The stand-down stops the session as `"stop"`, not `"standDown"`

- **Closes:** S-8b (H6).
- **Kind:** suite and a small code change.
- **Evidence:** `Preview.Suspend` → `Sim.Cancel` → `stopSession("stop")`
  (`modules/Preview.lua:443-451`, `modules/Sim.lua:407-414`, `:441-448`).
- **Fix:** `Sim.Cancel` takes a reason. The stand-down passes `"standDown"`, so the library's own
  stand-down path runs and the session's `OnStop` sees it.
- **Files:** `modules/Sim.lua`, `modules/Preview.lua`.
- **Test:** `tests/test_sim.lua` "the stand-down stops a running session with reason standDown"
  (`-- red under:` reason "stop").
- **Smoke:** none. **Clients:** Both.

### TS-13 — `/ct purge` runs while a session is active

- **Closes:** S-8b (H5, destructive commands).
- **Kind:** standard (Sim document H5; preview-mode's host-contract pointer).
- **Evidence:** `settings/Slash.lua:77-78`, `modules/Retention.lua:134`. The purge touches only the
  real store, never the sample.
- **Fix:** while `Sim.IsOn()` is true and a session is active, the purge refuses with one line. The
  daily timer's purge waits for the session to end.
- **Files:** `modules/Retention.lua`, `locales/enUS.lua`.
- **Test:** `tests/test_retention.lua` "the purge refuses while a sim session runs".
- **Smoke:** none. **Clients:** Both.

### TS-14 — The interrupted mark rests on a seeded 2 percent chance

- **Closes:** L3.
- **Kind:** data.
- **Evidence:** `INTERRUPT = 0.02` (`modules/MockFights.lua:46`), drawn per cast (`:291`). Nothing
  pins that test mode's held 15 s window, or a 15 s scenario, shows an interrupted cast.
- **Fix:** a test asserting at least one interrupted cast inside the held window on each client. If
  the seed gives none, mark one cast in the held fight's plan as interrupted, deterministically.
- **Files:** `modules/MockFights.lua` (if needed), `tests/test_showcase.lua`.
- **Smoke:** SM-CT-M1's Expect names the mark. **Clients:** Both.

### TS-15 — Retail's sample gear, trinket, potion and item level are last expansion's

- **Closes:** R15 (Retail) and part of S-13.
- **Kind:** data.
- **Evidence:**
  - The trinket Mad Queen's Mandate (212454) and Tempered Potion (212265, cast 431932)
    (`modules/MockRotations.lua:47-48`).
  - The Exhumed Centurion's set and Blood-Kissed Kukri (`modules/MockFights.lua:65`).
  - Item level 721.4 and 716.0 (`:109-110`).

  These are The War Within Season 1 items, in a Midnight raid. Every ID resolves on 12.1.7.71319, so
  nothing draws *Unknown*.
- **Fix:** current-season Retail items and a current item level, with each ID checked in the `wow`
  DB2. The season's item-level range cannot be checked offline, so a smoke row reads the gear view
  in game.
- **Files:** `modules/MockRotations.lua`, `modules/MockFights.lua`; `tests/test_showcase.lua` (ID
  expectations, if any).
- **Smoke:** SM-CT-M16, Retail: the gear view and Usage names.
- **Clients:** Retail.
- **Open decision D4:** take it now, or defer it to the release re-look.

### TS-16 — Forever gear names have no static row

- **Closes:** R6 (Forever).
- **Kind:** smoke.
- **Evidence:** 19991, 16939, 16942 and 16938 exist in `Item` on 1.60.1.71346 but have no
  `ItemSparse` name. SM-CT-M5 reads only the spell rows.
- **Fix:** extend SM-CT-M5, or add SM-CT-M17: the gear view's item names and icons on Forever. A
  blank name becomes a data fix.
- **Files:** `docs/smoke-tests.md`. **Clients:** Forever.

### TS-17 — A note at its 200-character limit

- **Closes:** R8.
- **Kind:** data.
- **Evidence:** the longest sample note is under 50 characters (`modules/MockFights.lua:177`,
  `:202`, `:211`). `Recorder.ClampNote` allows 200.
- **Fix:** one history fight carries a 200-character sample note (a sample's text, through `L`).
- **Files:** `modules/MockFights.lua`, `locales/enUS.lua`.
- **Test:** `tests/test_preview.lua` "one sample note is at the note limit".
- **Smoke:** SM-CT-M1's Expect. **Clients:** Both.

### TS-18 — The scenario list does not say why some events have no step

- **Closes:** S-12, and the why-nots in 2.7.
- **Kind:** doc.
- **Evidence:** preview-mode *Kept current at every release*, the Coverage count: "or the scenario
  list says why it is not". The why-nots (auto-open and fade, the filtered and unknown skips, the pet
  dismissed, the dummy auto-arm, the resume after `/reload`) are recorded only here.
- **Fix:** a "What the sim does not play, and why" list beside the scenario list in
  `docs/slash-dispatch.md` (or `docs/debug.md`), and one line in `modules/Sim.lua`'s header.
- **Files:** `docs/slash-dispatch.md`, `modules/Sim.lua` (header comment only). **Clients:** Both.

## Side findings (reported, left alone)

| ID | Finding | Evidence | Severity |
|---|---|---|---|
| SF-1 | The TOC's Retail interface is 120105 while live Retail is 12.1.7 (build 71319, wago.tools, 2026-12-09) | `CombatTrail.toc:1` | Low; `/dev-copilot:wow-bump-interface` owns it |
| SF-2 | `MockFights.lua`'s board comment says "Names are made up", but the Retail board names are real Midnight content | `modules/MockFights.lua:115` | Low; a comment, corrected with TS-6 if taken |
| SF-3 | The README promises a strip on every surface in test mode | `README.md:26` | Low; corrected with TS-1 and TS-2 |
| — | The Share button is disabled rather than printing under test mode | audit CT-10, `modules/Results.lua:275-277` | The audit's, not repeated |

## Upstream items and gaps

- **G-1 (standard):** preview-mode rules a marker for "every window and every HUD display" that
  draws test or simulated data, but says nothing of transient displays.
  - On Retail the center call-out says a sample's NEW_BEST, FAILED and STOP, with countdown
    numbers (`modules/Countdown.lua:243-245`, `modules/Preview.lua:267`, `modules/SimRace.lua`).
  - The new-best toast shows a sample's record (`modules/BestToast.lua:450-457`).
  - Neither carries a marker, and LibKa0s-Callout-1.0 offers none.

  The question is whether a transient call-out or a toast owes one. If it does, the library owes the
  means. This is recorded in the run's gaps file, and P4 handles it. C5 and B3 stay open until then.
- **No LibKa0s defect** was found in the step panel, the strip, `Sim.SAMPLE`, the crowd or the kit's
  secret simulator.

## Deferred carry-overs

None. This is the first bundle, and no release answer exists yet (01, Earlier answers).

## Trade-offs, and the choice made

- **One data set against many states:** TS-9 adds a held state word (`idle`) rather than crowding
  the default `/ct test`, which stays the HUD's own (owner, 2026-11-14,
  `modules/Preview.lua:41-43`).
- **Overflow without noise:** nothing new. The held fight's spell rows already overflow at the
  default five bars and fit at fifteen on both clients. The note in TS-17 is tuned to the Results
  detail at the default font size.
- **Determinism:** every new sample stays on the seeded plan. TS-14 pins the interrupted cast rather
  than trusting the seed.
- **A scenario against a suite case:** a scenario is proposed only where a player would want to
  watch (TS-10, deferred). The safety contract items (TS-5, TS-11, TS-12, TS-13) are cases.
- **Per-client scenarios:** no new Forever scenario. TS-7's death step rides `race-died`, which is
  Retail's.
- **Test churn:**
  - TS-3: the switch-in-place cases.
  - TS-6: the content-kinds case.
  - TS-7: the line-count case.
  - TS-9: the usage-line case.
  - TS-10: the scenario-count case.

  Each is named on its row.

## Open decisions (for the approver)

| # | Decision | Recommendation |
|---|---|---|
| D1 | TS-3: conform to the sim refusals, or ratify a deviation (the sim reads no world) | Conform |
| D2 | TS-8: take the talents part now, or defer it | Take it |
| D3 | TS-9: the idle state word's spelling | `idle` |
| D4 | TS-15: refresh Retail's season gear now, or at the release re-look | Defer to the release re-look, keeping SM-CT-M16 |
| D5 | Which P3 rows to take now | Take TS-11, TS-12, TS-13, TS-14, TS-17 and TS-18. Defer TS-10. TS-16 is one smoke row, so take it |

Every other call is made above.
