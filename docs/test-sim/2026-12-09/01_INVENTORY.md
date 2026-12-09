# Test and sim mode re-look 2026-12-09 — 01 Inventory (Ka0s Combat Trail)

Phase 1 of `/dev-copilot:wow-test-sim-mode-data`, whole addon (no focus area). Read-only on addon
code. This is the first `docs/test-sim/` bundle, so nothing is carried forward from an earlier one.

- **Standard:** v2.128.0 (2026-12-08), fetched from raw GitHub `master` into the session scratchpad
  (the sibling `../WowAddonStandards` checkout is on a feature branch, so it could not stand in).
  Sections read whole, each found by following the Sections list in `standards/STANDARDS.md`:
  `preview-mode`, `options-ui`, `launcher`, `slash-commands`, `skinning`, `standalone-windows`,
  `frame-layering`, `compat`, `clients`, `client-quirks`, `forever-quirks`, `events-frames-taint`,
  `localization`, `savedvariables`, `library-stack`, `testing`, `automated-tests`, `documentation`
  and `anti-patterns`.
- **Library:** LibKa0s v1.129.0 (root `CLAUDE.md` provenance line). The vendored
  `libs/LibKa0s/Sim.lua` is `LibKa0s-Sim-1.0` minor 7 and `SimPanel.lua` panel minor 12, so the Sim
  document read is `git -C ../LibKa0s show v1.129.0:docs/api/Sim/version-7.3.12.5-docs.md`. The parts
  used are *The host contract (H1–H10)*, *What the library enforces, and what it only documents*,
  the descriptor table and *Sample characters*.
- **Clients:** `retail+forever` (`scripts/roster_clients.py CombatTrail`). Every matrix carries a
  Retail and a Forever column.
- **Register:** `docs/ARCHITECTURE.md` → `## Documented deviations` has three rows: the `/ct` slash
  (slash-commands-§2), the Retail-only `Bindings_Mainline.xml`, and the owner-look option defaults
  (skinning-§9). None of them touches test mode, the simulator or the sample data.
- **Earlier answers:** no `docs/automated-tests/<run>/ANALYSIS.md` carries
  `## Preview and simulation data`. The three run bundles (`20261110-130020`, `20261110-130352`,
  `20261208-105055`) are not releases: the TOC is still at 0.1.0, and preview-mode's *Kept current at
  every release* starts at the first release after v2.87.0. No earlier `docs/test-sim/` bundle exists.
- **Fresh audit:** `docs/audits/2026-12-08/02_DEVIATIONS.md` has no preview-mode finding. Its CT-10
  (events-frames-taint-§11) notes that the Share button is disabled under test mode, not made to
  print (`modules/Results.lua:275-277`). That one is the audit's to fix and is not repeated below.

## 1.1 What the addon draws

The surfaces, the states each one can be in, and every option a render path reads. This was built
from the code (`modules/`, `core/`, `defaults/Profile.lua`, `settings/`) and checked against
`docs/scope.md`, `docs/module-map.md` and the README's feature list.

### The lanes (`modules/LaneRender.lua`, `LaneAnchor.lua`, `LaneVisibility.lua`)

Two lanes, the Player lane and the Pet lane, each drawing the casts as icons sliding along a strip.
By default the Player lane sits free at `CENTER 0,-200` and the Pet lane is docked under it
(`defaults/Profile.lua:84-85`, `:154-155`).

- **Elements:** cast icons, the interrupted mark, the long-cooldown glow (`glowMinCD` 29 s), GCD
  ticks, the now line, the label, the background and the borders, and an ignored spell left out
  (the per-client seed in `defaults/IgnoreSeeds.lua`).
- **Options:** direction, scale, width, seconds, icon size, spacing, stack, show name, fade, zoom, the
  border, background, tick, now and label blocks, each with its *from skin* and class-color companions,
  and `lanes.pet.link`. Anchoring is free, docked or on a unit frame, and each lane has its own strata
  and level.
- **States:** empty (no cast yet), typical, a lane full of icons across its width, the pet lane with
  no pet, unlocked (the edit overlay, `modules/LaneAnchor.lua:391-411`), hidden by its visibility
  rules (hide after N s, mounted, vehicle, pet battle, resting, combat and out-of-combat alpha), and
  test mode or a sim running.
- **Combat:** on Retail a cast's spell ID can arrive secret (the casts capture,
  `modules/LaneCasts.lua`).

### The DPS HUD (`modules/Hud*.lua`)

A window with a title bar, footer and resize grip.

- **Bodies:** idle (*No fight yet*, `modules/Hud_States.lua:403`), live, and the fight-over card.
- **Live parts:** the clock, the target line, the Damage and DPS boxes with the pet's figures, the pace
  bar (ahead, behind, or none with no best), the damage chart, the spell rows (paw on pet rows,
  overflow scrolling past `hud.bars`) and the breakdown tooltip. The race button sits on the title
  bar on Retail.
- **The card's chips:** New best (with its gain), Saved, and Not saved, with or without the reason:
  `short`, `filtered`, `lost` or `unknown` (`modules/Hud_States.lua:246-263`).
- **The docked Combat Sequence drawer** (`modules/Hud_Log.lua`).
- **Options:** `hud.layout.*` (clock, target, figures, pace, chart, spells), `hud.window.titleBar`,
  `title`, `footer`, strata and alpha, `hud.bars` (3 to 15), `hud.width` (260 to 600), `paceAgainst`
  (`best`, `last`, `none`), `paceRange`, `overCard`, `showSkipReason`, `refreshRate`, and the
  `hud.clock`, `hud.figures`, `hud.chart` and `hud.spells` look blocks.
- **Behavior:** `hud.show` (auto, always, never), `openOnPull`, `fadeAfter`, `holdOnMouse`,
  `instancesOnly` and `general.hudInCombat`.
- **States:** locked and unlocked, the title bar hidden, test mode (the amber strip), and a sim (the
  cyan strip, `modules/Hud.lua:599-630`).
- **Combat:** on Retail the figures, chart and pace bar are fed secret values in combat. A secret is
  only ever copied into a widget, never inspected (`docs/ARCHITECTURE.md` secret-value invariants).

### The Combat Sequence (`modules/CombatLog.lua`, `LogTable*.lua`, `Hud_Log.lua`, `LogWindow.lua`)

This one surface has two homes: the HUD drawer and the detached window (`sequence.home`).

- **Line kinds:** cast (the player's and the pet's, interrupted marked), buff gained and lost on the
  player, debuff gained and lost on the player, debuff gained and lost on the target, and death
  (`modules/CombatLog.lua:103-111`).
- **Options:** `sequence.show.*` categories, `sequence.view.*` (sort, throttle, font size, row
  height, time format, columns, washes), and the drawer's and the window's rows (3 to 20 and 3 to 40).
  The window also has chips, fill, scale, alpha and lock.
- **States:** empty, overflow (scrolling), test mode and a sim.

### The Results window (`modules/Results*.lua`)

- **Fights tab:** the list (filters, grouping, sort, content kinds, character, spec, days). The empty
  list, a list filtered to nothing, and overflow (scrolling).
- **Fight detail:** chart, Timing and Flags (race), spells, loadout (talents, gear, stats), usage,
  targets, the Combat Sequence section, and the note.
- **Other views:** the ability timeline (marks as icons or ticks, `results.timelineMarks`), the gear
  view, the compare view, and the Insights tab.
- **Sample-only refusals:** Save and Reset view refuse while the sample history shows
  (`modules/Results_Fights.lua:939-981`).
- **States:** the test strip and the sim strip (`modules/Results.lua:562-581`).

### The Race window (Retail only, `modules/RaceWindow*.lua`)

- **Six bodies** (`modules/RaceWindow_States.lua:2-9`): idle (length presets, Custom, the target card,
  Your best, Top races, Arm and why it cannot arm), armed, running (the clock, the time bar, chips,
  Best to beat, Best by now, Checkpoints), Stop! (tail, time in combat, late casts, Stop Now), waiting
  (the sticky-combat hint), and the result card.
- **The result card's variants:** new best, behind, first race, incomplete, died, flagged (late cast)
  and shared session.
- **Options:** `raceWindow.attached`, `side` (RIGHT, LEFT, TOP, BOTTOM), `matchHud`, the size, and
  `race.clock`.

### The other surfaces

- **The center call-out** (Retail, `modules/Countdown.lua`, LibKa0s-Callout-1.0): the countdown
  numbers and the words STOP, FAILED, NEW_BEST, CANCELED and TIME_UP, in the chosen voice. Its place
  is positionable (`callout.point`).
- **The new-best toast** (`modules/BestToast.lua`): a fight's new best (`toast.fights`, both clients)
  and a race's (`toast.races`, Retail), plus the *Test toast* sample.
- **Chat lines** (`modules/Share.lua`): the race-armed line, the race-result line and the share line.
  Under test mode and the sim they print instead of sending.
- **Other displays:** the launcher tooltip (*Test mode: On*), the diagnostics dump's preview and sim
  lines, and the `/ct probe` report (a developer surface, outside this matrix).

### Event-driven features (in the player's words)

1. A fight starts: the HUD opens on the pull and the lanes start moving.
2. The fight runs: the figures, chart, pace and spell rows move, and casts slide along the lanes.
3. The fight ends: the card shows, the fight is saved or not saved (and why), and the HUD fades
   after N s.
4. A saved fight is a new best on its board: the chip, the toast, and on Retail with Race mode on the
   call-out's NEW BEST.
5. Buffs and debuffs come and go, and the player dies: Combat Sequence lines.
6. The pet is summoned or dismissed: the pet lane and the pet's figures appear or go.
7. A training dummy is targeted (Retail): the Race window and the HUD show, and the race auto-arms
   (`race.autoArm`).
8. A race arms, the first hit starts its clock, the countdown runs, the buzzer goes, and the read
   lands: Stop!, waiting, then the result card.
9. A race ends early (combat ends, or the player dies), is flagged by a late cast, shares a meter
   session, is restarted within `race.restartGap`, is canceled, or runs out of time.
10. A race is resumed after `/reload`.
11. The purge runs and old fights go (not drawn).

## 1.2 The inventory of test and sim data

Discovery ran both commands from the playbook, by name and by switch. Name-matched files outside
`libs/`, `tests/_kit/` and `docs/` are `core/SimSetup.lua`, `modules/MockRotations.lua`,
`MockFights.lua`, `MockRaces.lua`, `RaceSample.lua`, `Preview.lua`, `SimRace.lua` and `Sim.lua`. The
tests are `tests/test_preview.lua`, `test_race_preview.lua`, `test_sim.lua`, `test_sim_race.lua`,
`test_showcase.lua`, `test_sample_names.lua`, `mock_meter.lua` and `mock_formatter.lua`. The switch
grep adds `core/CombatTrail.lua:224-240` (`NS.IsTestMode`, `NS.ToggleTestMode`, `NS.IsSimMode`,
`NS.ToggleSim`), `core/LauncherSetup.lua:117-123`, `settings/General.lua:53-74`,
`core/SkinSetup.lua` (the picker's eye), `core/WidgetsSetup.lua:123-145` (the strips) and the strip
users `modules/Hud.lua:599-630`, `modules/Results.lua:555-581` and `modules/RaceWindow.lua:366-400`.

### A. Test mode

- **The switch and the one handler.** `modules/Preview.lua` `Preview.Start`/`Stop` (`:334-438`)
  through `NS.ToggleTestMode` (`core/CombatTrail.lua:224-240`). Every surface drives that same
  handler: the `test` verb (`settings/Slash.lua:71-73`), the Master-controls *Test mode* row on its
  virtual path `general.testMode` (`settings/General.lua:53-74`), the launcher's *Test mode* entry
  (`core/LauncherSetup.lua:117-118`), and the skin picker's eye (`core/SkinSetup.lua`).
- **What turns it off:** its own switch; combat start (`FIGHT_STARTED`, `modules/Preview.lua:468-470`,
  printing *Test mode ended: you entered combat.*); a real race's arm on Retail (`:471-476`);
  *Reset all settings* (the row's default); and the stand-down, silently (`Preview.Suspend`,
  `:443-451`).
- **Refused:** in combat, while a real fight is still being read, and during a real race
  (`Preview.Refusal`, `:302-307`).
- **What it fills:**
  - **The lanes:** the held fight's rotation on a loop, one beat every 0.25 s, filling the 15 s
    before the held moment (`:180-206`).
  - **The HUD:** a 60 s sample fight held still 25 s past its first hit at 3 percent over the board's
    best (`:55-60`, `:210-231`). This draws the live body, the chart, the pace bar ahead, the spell
    rows and the drawer's sequence.
  - **The detached Combat Sequence window:** the same sample sequence (`Preview.BeginSequence`, `:155-163`).
  - **The Results window:** the sample history (`NS.ResultsSource.Use`, `:349-350`).
- **Data sets:**
  - **`MockFights.Dataset()`** (`modules/MockFights.lua:289-306`) is the history, built fresh on
    each call and never stored. Retail has 40 fights over every content kind plus 16 races. Forever
    has 21 fights: the raid, dungeon, battleground and world boards only (`:131-164`,
    `:176-217`).
  - **`MockFights.Sample()`** (`:329-340`) is the HUD's fight.
  - **`MockFights.Plan()`** (`:335-347`) plans every fight from the client's rotation
    (`modules/MockRotations.lua:32-66`) with a Park-Miller generator seeded by the fight's id
    (`:244-256`, "Never math.random here").
  - All of it is deterministic and session-only.
- **State words:** `/ct test race [armed|running|result]` (Retail, `Preview.RACE_STATES`,
  `modules/Preview.lua:67`). *running* (the default) holds the HUD on the race's fight at 18 race
  seconds and the Race window's running body. *result* holds the HUD's card and the Race window's
  result card on a sample new best, with the toast's preview and the call-out's NEW_BEST
  (`:259-274`). *armed* holds the Race window's armed body over the plain held fight. With Race mode
  off the word is refused (`:395-411`). On Forever there is no race word (`test race` is plain test
  mode, SM-CT-RM46).
- **Read paths:** the HUD reads a sample fight's figures from its plan
  (`modules/MockFights.lua:395-405`). Pacing reads the sample history
  (`modules/Hud_Best.lua:280-282`). The Results window reads `ResultsSource`. The Race window reads
  `NS.RaceSample` (`modules/RaceSample.lua`), the stand-in for `NS.Race`.

### B. The unlock preview

None. Combat Trail has the explicit test mode, so the preview-mode exception does not apply.
Unlocking the HUD only frees its drag. Unlocking the lanes (`/ct lanes unlock`, or Edit Mode) shows
each lane's edit overlay, whose text reads *Player: drag to move* or a docked or unit-frame line
(`modules/LaneAnchor.lua:391-411`). It carries no `TEST` tag and draws no placeholder data.

### C. The simulator

- **The setup file.** `core/SimSetup.lua`, in the TOC straight after `core/Compat.lua` with its
  LOAD-BEARING comment (`CombatTrail.toc`, the Core group). It walks every `NS.Compat` function into
  `opts.pure` (`:21-24`), so the seam wraps nothing and guards nothing. That is deliberate (`:3-6`):
  the sim drives the addon's own modules with made-up data and fakes no client answer. With no
  library, `NS.SimSeam` is an inert stub (`:10-17`).
- **The descriptor** (`modules/Sim.lua:351-381`):
  - `seam = NS.SimSeam`, `slash = "/ct sim"`, and `deliver` returns 0 (no event is fired).
  - `isStoodDown = NS.IsStoodDown`, `scenarios`, `prepare` (`:306-317`), `play = playStep`
    (`:286-290`) and `gate = Sim.Gate` (`:275-284`).
  - `refusal = Preview.Refusal` (combat, a fight being read, a real race), `usage`, and
    `stepDelay = 1.5`.
  - `panel = { title, anchorTo = dockFrame, onShown }`. There is no host `verbs`, no `stopText`, no
    `guarded` and no `close = false`: the windows carry the sim strip, so the panel may keep its
    close mark.
- **The world `prepare` builds:** `Preview.Start({ mode = "sim", session = true })`, which builds the
  sample history and parks the scenario's fight (`modules/Sim.lua:224-238`).
- **The drivers:**
  - **Fight scenarios:** one AceTimer beat at 4 Hz (`Sim.Beat`, `:187-201`). It feeds the lanes and
    the sequence, records the chart's slices, ticks the HUD, ends combat at the length, reads after
    `SETTLE` (2 s), judges the recording filters with the player's own settings, puts the record into
    the sample history, then shows the card and the Results window after `RESULT_HOLD` (4 s).
  - **Race scenarios:** a 10 Hz beat (`modules/SimRace.lua`).
- **The scenario table:**

| Scenario | Label | Sizes | Steps (kind: label) | Clients |
|---|---|---|---|---|
| `newbest` (default) | New best | 15 s, ×1.04 of the best on Vorasius | combat: *Combat starts*; fight: *Fighting (15 s)*; ending: *Combat ends*; card: *Fight-over card*; results: *Results window* | Both |
| `behind` | Behind the best | 15 s, ×0.93 | as above | Both |
| `first` | First fight | 15 s, board Salhadaar (no history) | as above | Both |
| `short` | Too short | 10 s, ×0.98, judged at its length | as above (*Fighting (10 s)*) | Both |
| `lost` | Lost fight | 15 s, ×0.97, the meter loses it | as above | Both |
| `race-newbest` | Race: new best | 30 s race, ×1.04, single-target dummy | raceArmed: *Armed*; raceStart: *Race starts*; raceRun: *Racing (30 s)*; raceEnd: *Buzzer*; raceCard: *Result card*; raceResults: *Results window* | Retail |
| `race-behind` | Race: behind the best | ×0.93 | as above | Retail |
| `race-first` | Race: first race | boss dummy (no history) | as above | Retail |
| `race-incomplete` | Race: incomplete | ×0.96, combat ends at 9 s | as above, raceEnd: *Combat ends* | Retail |
| `race-died` | Race: you die | ×0.90, ends at 6 s, died | as above, raceEnd: *Combat ends* | Retail |
| `race-flagged` | Race: late cast | ×0.98, a late cast 1.4 s after the buzzer | as `race-newbest` | Retail |
| `race-shared` | Race: shared session | ×0.99, shared | as `race-newbest` | Retail |
| `race-sticky` | Race: combat holds on | ×0.97, combat past the hint's delay | as `race-newbest` | Retail |

  Fight scenarios: `modules/Sim.lua:83-91`, `:258-268`. Race scenarios:
  `modules/SimRace.lua:48-68`, `:150-158`.
  The race eight load only on Retail: `modules/SimRace.lua` returns at once on Forever (`:41`), and
  `Sim.SCENARIOS` appends them only if present (`modules/Sim.lua:93`). With Race mode off they are
  refused with one line (`SR.Refusal`, `modules/SimRace.lua:96-99`).
- **The three surfaces onto one handler:** `/ct sim …` (`Sim.RunVerb`, `:493-499`), the launcher's
  *Sim mode* (`core/LauncherSetup.lua:122-123`) and the Master-controls *Sim mode* checkbox
  (`settings/General.lua:54-67`) all go through `Sim.Toggle` (`:513-523`). The checkbox reads
  `Sim.IsOn` (panel shown or session active, `:503-507`) and repaints on every edge (`:343-349`,
  `:378`).

### D. One-shot previews and showcases

- **The new-best toast's preview** (`BestToast.ShowPreview`, `modules/BestToast.lua:450-457`):
  shown by `/ct test race result`.
- **The History page's *Test toast*** (`BestToast.Test`, `:436-443`): a made-up record built from
  the player's own identity.
- **The skin picker** enters test mode (`core/SkinSetup.lua`, covered by
  `tests/test_preview.lua` "the first-run skin picker shows the HUD's sample in the skin").
- **There is no `debug hold`.**

### E. Sample people

Every named person comes from LibKa0s-Sim-1.0 (`modules/MockFights.lua:69-111`):

- **The main hunter** is `Sim.Sample()[1]` (`Samplehunter`, pet `Mockfang`, realm `Samplerealm`).
- **The alt hunter and the battleground and arena targets** are the first of their class in
  `Sim.SampleCrowd(client, 13, 13307)`.
- **With no library,** each is `?` (`NAMELESS`, `:80`).
- **Literal names:** `tests/test_sample_names.lua` asserts that no `Sample…`/`Mock…` person literal
  lives outside `tests/`. The only `Sample` literals in shipped code are a target, *Sample add*
  (`modules/MockFights.lua:254-255`), and the sample notes. Neither is a person.
- **Realms:** no real realm appears, and no real-looking `Name-Realm` pair.

**One shape problem.** `MockFights.Character` builds a `who` from the row's `name` alone, plus
`realm = MockFights.REALM` (`:107-111`, `:226-231`), on both clients. On Forever the library's row
also carries `surname` and `fullName` (`Samplehunter Mockstride`, `libs/LibKa0s/Sim.lua:396-416`),
and a real Forever `who.name` is the whole *First Surname* (`modules/Identity.lua:51-52`, `:198`).
So the Forever sample draws a one-word name in a two-word world. See 02, standards check S-9.

### F. Suites

**Case counts:** `tests/test_preview.lua` 14, `test_race_preview.lua` 8, `test_sim.lua` 11,
`test_sim_race.lua` 14, `test_showcase.lua` 16 and `test_sample_names.lua` 2. Each case drives the
real render or engine path and asserts what the views received. They would go red if the data
stopped reaching the renderer.

- **Test mode, lanes, HUD and Results:** `test_preview` "test mode fills lanes, HUD and Results with
  sample strip, nothing written to db" asserts the strips, a lane push and an empty
  `db.global.fights`. "test mode shows the sample sequence in the detached window too" asserts what
  the window draws.
- **The sim:** `test_sim` "sim newbest ends with New best chip" and "sim short ends Not saved" assert
  the card's chips.
- **The race eight:** `test_sim_race`, each with its body, flag and refusal.
- **The figures:** `test_showcase` holds every record's rows to its damage, Forever's spell rows to a
  named spell, the fixed set, the library's people and the HUD's self-consistency.
- **Gaps in the suites:**
  - No case asserts `seam:Unwrapped()` empty after load. `tests/test_surface_parity.lua:100` checks
    only that the stub has the member names.
  - No case compares the saved tables byte for byte before and after a whole session.
    `tests/test_sim.lua:46-47` and `tests/test_sim_race.lua:83-84` check selected keys.
  - No case drives a sim or test start in an instance, in a group, or with test mode on.

### G. Smoke rows

**Section 8 rows** (`docs/smoke-tests.md:388-401`):

| Row | Client | Covers |
|---|---|---|
| SM-CT-M1 | Both | `/ct test` |
| SM-CT-M2 | Both | combat ends test mode |
| SM-CT-M3 | Both | `newbest`, `short` and `lost` |
| SM-CT-M4 | Both | docking the step window |
| SM-CT-M5 | Forever | spell IDs |
| SM-CT-M6 | Both | the showcase on two characters |
| SM-CT-M7 | Both | the toast and the call-out |
| SM-CT-M8 | Both | every start route shows the panel |
| SM-CT-M9 | Both | the library's names |

**Section 10 rows** (`:498-512`):

| Row | Client | Covers |
|---|---|---|
| SM-CT-RM41 | Retail | the race words |
| SM-CT-RM42 | Retail | the race scenarios |
| SM-CT-RM43 | Retail | the refusals with Race mode off, and the arm ending test mode |
| SM-CT-RM46 | Forever | no race word or scenario |
| SM-CT-RM87 | Retail | the held race figures and NEW BEST |
| SM-CT-RM88 | Retail | the call-out's words in the sim |

The strip rows are SM-CT-H8, SM-CT-R26 and SM-CT-RM94. None is signed off: every build row in the
sign-off table reads *(not run yet)* (`docs/smoke-tests.md:8-28`).

### H. Docs

- The README's usage paragraph (`README.md:26`).
- `docs/scope.md` (Race mode on WoW Forever absent).
- `docs/slash-dispatch.md` (the `test` and `sim` verbs).
- `docs/debug.md` (the diagnostics' preview and sim lines).
- `docs/testing.md`.
- The headers of `modules/Preview.lua`, `Sim.lua`, `SimRace.lua`, `MockFights.lua` and
  `MockRaces.lua`, which are the scenario list's fullest statement.

**Doc drift:** the README says each surface shows "a strip saying the numbers are samples" in test
mode. The lanes and the detached Combat Sequence window carry none (02, S-1, S-2).

## 1.4 The client split

**What exists per client:**

- **Retail only:** Race mode (the race words, the eight race scenarios, the Race window, the
  call-out, the race toast and the race chat lines); the Mythic+, delve, arena and training-dummy
  boards; the race button on the HUD.
- **Both clients:** the five fight scenarios, test mode's lanes, HUD and Results, the fight toast,
  and the Combat Sequence.
- The gating is the addon's own client check (`NS.Compat.ForClient({ "retail" })` at FILE SCOPE in
  `modules/MockRaces.lua:20`, `SimRace.lua:41`, `MockFights.lua:149`, `Preview.lua:471`).
  `tests/test_sim_race.lua` "WoW Forever has no race scenario" and `tests/test_race_preview.lua` "on
  WoW Forever there is no sample race…" pin it.

**What differs between the clients:**

- **The rotation:** a Beast Mastery hunter on Retail; on Forever a hunter of the older ranks, its
  long cooldowns Bestial Wrath and Rapid Fire (`modules/MockRotations.lua:33-63`).
- **The figures' scale:** ×1000 on Retail, ×4 on Forever.
- **The character:** level 90 and 721.4 item level on Retail; level 60 and 66.2 on Forever.
- **Spec and stats:** specID 253 on Retail; on Forever the predominant tree `tree:HUNTER:1` with
  `trees = { 31, 20, 0 }`, and stats per client.
- **Gear:** a different set per client (`modules/MockFights.lua:53-66`, `:109-110`).
- **The identity shape:** see E. The Forever `who` is not the client's shape.

**Currency of game content per client.** These were checked against wago.tools DB2 at the live
builds of 2026-12-09, through `tools/seeds/seeds.py`'s own fetch (scratchpad cache, never the repo).

**Retail `wow` 12.1.7.71319:**

- **Spells (every one named):** 19574 Bestial Wrath, 359844 Call of the Wild, 217200 Barbed Shot,
  34026 and 83381 Kill Command, 193455 Cobra Shot, 466930 Black Arrow, 53351 Kill Shot, 2643
  Multi-Shot, 75 Auto Shot, 16827 Claw, 118459 Beast Cleave, 201754 Stomp, 6603 Auto Attack, 443124
  Abyssal Gluttony, 431932 Tempered Potion and 8690 Hearthstone.
- **Items (every one present):** 212454 Mad Queen's Mandate, 212265 Tempered Potion, 212000, 212002
  and 212004 (Exhumed Centurion's), and 212395 Blood-Kissed Kukri. These resolve, but they are The
  War Within Season 1 items in a Midnight raid at 721.4 item level. That is a season-currency
  question: see 02, *currency*.
- **Not checked this way:** the encounter and instance IDs (Vorasius 3176, The Voidspire 2912,
  Windrunner Spire 2805, and the rest) are never resolved through the client. They are literal
  names in a fight's `where`, read back by `modules/Identity.lua` and `Results_Fights.lua:113-121`,
  so they draw no *Unknown* whatever the ID. The race dummies come from the measured seed,
  `defaults/Dummies.lua`.
- **Interface:** the TOC says `## Interface: 120105` while live Retail is 12.1.7. That is a side
  finding for `/dev-copilot:wow-bump-interface` (03).

**Forever `wowf` 1.60.1.71346:**

- **Spells (every one named):** 19574 Bestial Wrath, 3045 Rapid Fire, 25295 Serpent Sting, 20904
  Aimed Shot, 2643 Multi-Shot, 14287 Arcane Shot, 75 Auto Shot, 3009 Claw, 17253 Bite, 6603
  (*Attack*), 24352 Devilsaur Glare and 17531 Restore Mana.
- **Items:** 19991, 13444 (Major Mana Potion), 16939, 16942, 16938 and 18855 (Grand Marshal's Hand
  Cannon) all exist in `Item`. Four of them, 19991, 16939, 16942 and 16938, have no `ItemSparse`
  name on this build. The client fetches those names at run time, so a smoke row has to read the gear
  view on Forever (SM-CT-M5 reads only the spell rows).
- **Content Forever does not have:** the Forever history names the Retail content it shares the
  boards with: *The Voidspire* (40 Player), Vorasius, Imperator Averzian, Fallen-King Salhadaar,
  *Murder Row* and Gutterlord Vex, and *Eversong Woods* with Gorehide Alpha
  (`modules/MockFights.lua:117-148`). None of that is Forever content. Warsong Gulch is.

## 1.5 Secret values and combat

Test mode ends when combat starts and refuses in it (`modules/Preview.lua:302-307`, `:468-470`). The
sim refuses in combat (the same `Preview.Refusal`). So neither mode can show a combat state.

| Surface | Values secret on Retail in combat (client-quirks-§2) | Render path | Headless coverage with secrets |
|---|---|---|---|
| Lanes | a cast's spell ID | `modules/LaneCasts.lua` → `LaneRender.Push` | `K`: `tests/test_lane_casts.lua` (12 secret cases), `test_lane_render.lua`, `test_lane_anchor.lua` |
| HUD figures | damage, DPS, the pet's | `modules/Hud_States.lua` | `K`: `tests/test_hud_states.lua:261-268` (the figure is the secret itself, the trusted formatter) |
| HUD chart | each step's total | `modules/Hud_Chart.lua` | `K`: `tests/test_hud_chart.lua:121`, `:150` |
| HUD pace | the live total | `modules/Hud_Best.lua`, `Hud_Chart.lua` | `K`: `tests/test_hud_pace.lua:65`, `:113` |
| Spell rows and breakdown | per-spell totals | `modules/Hud_Breakdown.lua` (`Secrets.SafeIterate`) | `K`: `tests/test_hud_breakdown.lua` (24 secret uses) |
| The meter | every value | `modules/Meter.lua` | `K`: `tests/test_meter.lua:381-405`, `tests/mock_meter.lua` (the kit's wrappers) |
| Combat Sequence | aura and cast fields | `modules/CombatLog.lua` | `K`: `tests/test_combat_log.lua` (27 secret uses) |
| Race window, call-out | plain only, by design (`modules/RaceWindow_States.lua:43-44`) | `modules/RaceWindow*.lua` | `K`: `tests/test_race.lua`, `tests/test_race_record.lua` (secret reads refused) |

**Forever:** the secret-value restriction is Retail's, so these rows are `n/a` on Forever.

**The combat transition:**

- Test mode ending on combat start: `K` (`tests/test_preview.lua` "entering combat ends test
  mode") and `M:SM-CT-M2`.
- A sim refusing in combat: `K` (`tests/test_sim.lua` "combat ends it; a refused start leaves
  nothing on").
- No scenario plays a simulated combat edge through the seam, because the seam wraps nothing
  (`core/SimSetup.lua:21-24`). The sim's "combat" is the addon's own fight object, handed to the HUD
  directly.

**The restriction model:** the share line refuses in combat and under the chat lockdown
(`modules/Share.lua`, CT-10). No scenario drives it. The race chat lines print under the sim.

## 1.7 The baseline

Run from the repo root on 2026-12-09, at `3d51e0e`. Output went to the scratchpad.

| Gate | Result |
|---|---|
| `~/.claude/dev-copilot/bin/ka0s-bounded luacheck .` | 0 warnings / 0 errors in 227 files |
| `~/.claude/dev-copilot/bin/ka0s-bounded lua tests/run.lua` (Retail) | 1934 passed, 0 failed, 1 skipped (1935) |
| `KA0S_KIT_CLIENT=forever ~/.claude/dev-copilot/bin/ka0s-bounded lua tests/run.lua` | 1924 passed, 0 failed, 1 skipped (1925) |
| `python3 -m pytest -q -p no:cacheprovider tools/seeds` | 37 passed |

The baseline is green, so Phase 2 does not wait on it.
