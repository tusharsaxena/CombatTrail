# Test and sim mode re-look 2026-12-14 — 03 Fix list (Ka0s Combat Trail)

Phase 2a of `/dev-copilot:wow-test-sim-mode-data`. These are the gaps from 02, ranked by priority.
No addon code changes in this stage. Phase 2b executes the approved rows, writing `04_PLAN.md`
beside this file.

**Fix kinds:** data, state, scenario, step, suite-only, smoke, doc, standard. "Both" means Retail
and WoW Forever. Smoke IDs continue the file's own scheme: section 8 *Test mode and the sim* ends at
SM-CT-M19, so new rows start at SM-CT-M20.

## Owner approval

The owner's instruction for this run, given in the conversation that launched it: "add test mode/sim
mode data for all the new features you added - e.g. in AbsorbTracker, add sim mode data for the new
heal absorbs". The features here are the 2026-12-13 issue batch's: the minimize mark on the DPS HUD,
the Race window, the Results window and the Combat Sequence window; the title bar that can no longer
be hidden; and the footer that names a character with no spec name.

Under that instruction:

- every P1 row is **APPROVED**;
- every P2 or P3 row that closes a gap on one of those features is **APPROVED**;
- rows about older features are **DEFERRED** for the owner to choose later.

| Row | Priority | Feature | Decision |
|---|---|---|---|
| TS-1 | P1 | minimize | APPROVED |
| TS-2 | P1 | minimize | APPROVED |
| TS-3 | P2 | footer, no spec name | APPROVED |
| TS-4 | P2 | minimize | APPROVED |
| TS-5 | P3 | minimize | APPROVED |
| TS-6 | P3 | minimize (Retail) | APPROVED |
| TS-7 | P3 | minimize | APPROVED |
| TS-8 | P3 | title bar | APPROVED |
| 2026-12-09 TS-10 | P3 | the race call-out (older) | DEFERRED (carried over) |
| 2026-12-09 TS-15 | P2 | Retail sample gear (older) | DEFERRED (carried over) |

### Claude's calls on the open decisions

The playbook leaves these to the owner. No one could answer during this stage, so Claude made each
call, and Phase 2b follows them unless the owner overrides one.

- **The folded marker's wording (TS-1):** the window's own title, then ` · `, then the mode's tag
  from `Preview.ModeTag()`: *TEST* in test mode and *SIM* in a sim. For example *Combat Trail · SIM*,
  *Race · TEST*, *Combat Trail — Results · SIM* and *Combat Trail · Combat Sequence · TEST*. These
  are the same localized words the toast and the call-out carry (preview-mode, the toast and call-out
  bullet). The same title serves the no-Widgets load, which also has no strip. The four `(sample)`
  and `· Test` keys retire.
- **Show title off (TS-2):** while a mode's word is due (a mode on and no strip showing), the title
  shows even with *Show title* off, and then reads the tag alone (*TEST* or *SIM*). The player's
  choice still hides the words *Combat Trail* themselves.
- **The state word (TS-3):** `notree`, as in `/ct test notree`, on WoW Forever only. It names what
  the footer is missing, a talent tree, in the client's own term. On Retail the word is absent and
  `test` ignores it, as `test race` is ignored on WoW Forever.
- **No scenario folds a window (TS-4).** The fold is a stored profile key, and a sim never writes
  SavedVariables, so folding stays the player's act during any scenario. No new scenario is added.

## P1 — wrong or unsafe

### TS-1 — Folded in a sim, the windows do not say SIM

- **Closes:** M2, M4, M6 and M8 (both clients; M4 Retail only), and standards check C1.
- **Kind:** standard (preview-mode, *Where the strip sits*, *A minimized window keeps a marker*).
- **Evidence:** a folded window hides its strip and writes a fixed word into its title, whatever the
  mode:
  - The Results window writes *Combat Trail — Results · Test* in a sim too (`modules/Results.lua:651-653`).
  - The DPS HUD writes *Combat Trail (sample)* (`modules/Hud.lua:632`).
  - The Race window writes *Race (sample)* (`modules/RaceWindow.lua:439`).
  - The detached Combat Sequence writes *Combat Trail · Combat Sequence (sample)*
    (`modules/LogWindow.lua:545`).
  - SM-CT-MN8 (`docs/smoke-tests.md:315`, unsigned) pins the wrong word for the sim.
- **Fix:** each of the four `applyStrip`/`applySampleMarker` functions writes `<title> · <tag>` with
  the tag from `Preview.ModeTag()` whenever a mode is on and no strip shows (folded, or no Widgets
  library). The four old keys in `locales/enUS.lua` retire, and four new ones replace them in the
  file's own order.
- **Files:** `modules/Hud.lua`, `modules/RaceWindow.lua`, `modules/Results.lua`,
  `modules/LogWindow.lua`, `locales/enUS.lua`, `docs/smoke-tests.md` (SM-CT-MN8).
- **Test:** `tests/test_minimize.lua`, "minimize: folded, each window names its mode, TEST in test
  mode and SIM in a sim". It folds the HUD, the Results window, the detached Combat Sequence and, on
  Retail, the detached Race window. It then asserts each title under `/ct test` (and `/ct test race`
  for the Race window), and again under `/ct sim newbest` (`race-newbest` for the Race window).
  `-- red under:` the fixed `(sample)` and `· Test` words, since the sim's titles read no *SIM*.
- **Test churn:** `tests/test_minimize.lua:318` (the HUD's *Combat Trail (sample)*) changes to the
  new title.
- **Smoke:** amend SM-CT-MN8 to expect *· TEST* and then *· SIM* in each folded title, with Results
  cleared (it is unsigned, so nothing is lost).
- **Clients:** Both (the Race window on Retail).

### TS-2 — With *Show title* off, a folded window has no marker

- **Closes:** M9 (both clients), and standards check C2 (anti-pattern #97, layout-hidden).
- **Kind:** standard (preview-mode, the marker "is visible in every layout in which the placeholder
  data is visible"; *A minimized window keeps a marker*).
- **Evidence:** `modules/Hud.lua:644`, `modules/RaceWindow.lua:451` and `modules/LogWindow.lua:361`
  call `f.title:SetShown(A.On("hud.window.title"))`. Folded, the strip is hidden, so with *Show
  title* off a folded HUD, Race window or detached Combat Sequence in test mode or a sim carries no
  marker at all. The Results window has no *Show title* option.
- **Fix:** while a mode's word is due, each of the three windows shows its title whatever *Show
  title* says, and with *Show title* off it reads the tag alone (Claude's call above). The
  title's shown state is recomputed in `applyStrip` as well as `applyWindow`, so a fold, a mode change
  and a setting change each re-decide it.
- **Files:** `modules/Hud.lua`, `modules/RaceWindow.lua`, `modules/LogWindow.lua`.
- **Test:** `tests/test_minimize.lua`, "minimize: folded with Show title off, the title still
  carries the mode's tag". With `hud.window.title = false` it folds each of the three windows,
  starts test mode and then a sim, and asserts `title:IsShown()` with the text *TEST* or *SIM*. It
  then expands each window and asserts the title is hidden again under the strip. `-- red under:`
  `applyWindow`'s plain `SetShown(A.On("hud.window.title"))`.
- **Smoke:** SM-CT-M20, Both: DPS HUD → Window, untick *Show title*. Fold the DPS HUD, the
  detached Combat Sequence and (Retail) the detached Race window. Run `/ct test`, then `/ct test`
  off and `/ct sim newbest`. Expected: each folded band reads *TEST*, then *SIM*. Expanded, the strip
  shows and the band carries no words.
- **Clients:** Both (the Race window on Retail).

## P2 — a player-visible gap

### TS-3 — No test-mode state draws the footer that names a character with no talent tree

- **Closes:** W2 (WoW Forever), and standards check C9 (Coverage) and C12.
- **Kind:** state (a held state word).
- **Evidence:** CT-REV (`9f80795`) made `Identity.WhoLine` draw the name alone with no spec name
  (`modules/Identity.lua:304-312`). Every sample `who` carries a spec name on both clients
  (`modules/MockFights.lua:53-57`, `:259-266`), so neither test mode nor the sim can draw the fixed
  footer. Only `K:test_identity:739` and the live smoke row SM-CT-H26 reach it.
- **Fix:** add `/ct test notree` on WoW Forever. It holds test mode's usual sample fight, but the
  snapshot's `who` has no talent read: no `specID`, `specName`, `specIcon` or `trees`. The person
  stays the library's protagonist in *First Surname* shape (rule 3 and rule 6 kept, 01 group E). The
  DPS HUD's footer then reads the hunter's name alone. The rest of the held view is drawn as the live
  path draws such a character. Where the board key moves with the spec, the pace bar reads as on a
  first fight, and Phase 2b records which. In test mode the word switches the held fight in place,
  and a bare `/ct test` turns test mode off as before.
  - `doTest` routes `notree` on WoW Forever (`settings/Slash.lua:312-318`), and the `test` help line
    names it (`:71-73`).
  - `Preview` gains the held state beside the race words (`modules/Preview.lua:71`, `:248-253`).
  - `MockFights` builds the who with no talent read: an option to `Character` or `Sample`, never a
    second person (`modules/MockFights.lua:259-266`, `:728-739`).
- **Files:** `modules/Preview.lua` (its header's state words too), `modules/MockFights.lua`,
  `settings/Slash.lua`, `locales/enUS.lua`, `docs/slash-dispatch.md:62`, `README.md:133-136`.
- **Test:** `tests/test_preview.lua`, "preview: on WoW Forever, /ct test notree holds a fight read
  with no talent tree, and the footer names the hunter alone". On Forever it asserts that the HUD's
  `footLeft` equals the sample hunter's full name with no ` · `. On Retail it asserts that the word
  is ignored and plain test mode's footer reads *<spec> · <name>*. `-- red under:` no `notree` word,
  since the Forever footer reads *Beast Mastery · <name>*. Extend `tests/test_real_name.lua` "test
  mode draws no real name in any view" to the `notree` state on WoW Forever.
- **Smoke:** SM-CT-M21, Forever: `/ct test notree`; read the DPS HUD's footer; then `/ct test` and
  read it again. Expected: the footer names the sample hunter alone, with no tree and no ` · `. Plain
  test mode reads *Beast Mastery · <name>*. No real name is shown and there is no Lua error.
- **Clients:** WoW Forever (Retail: `n/a`, the word is absent).

### TS-4 — The scenario list does not say why no step folds a window, and no smoke row folds mid-sim

- **Closes:** the *why not* of the three fold events (02, *Event-driven features with no scenario
  step*), C3's player-visible half, and C9.
- **Kind:** doc and smoke.
- **Evidence:** `docs/slash-dispatch.md:96-114` (*What the sim does not play, and why*) does not
  mention the fold. No smoke row folds a window during a sim and expands it after (01, group G).
- **Fix:** add one bullet to that list. It says that *folding or expanding a window* is the player's
  act during any scenario, never a step, because the fold is a stored profile key that a sim never
  writes (standalone-windows, *The minimize mark*; preview-mode, *The in-game simulator*). It also
  says the scenario plays on under a fold, the step panel stays, and the *Results window* step opens
  a folded window folded.
- **Files:** `docs/slash-dispatch.md`.
- **Test:** none of its own (TS-5 and TS-7 pin the behavior).
- **Smoke:** SM-CT-M22, Both: `/ct sim newbest` with the Combat Sequence detached and open. Fold the
  DPS HUD and the detached Combat Sequence at *Combat starts*, and leave the Results window folded.
  Let the steps play, then expand the HUD and the Combat Sequence after *Fight-over card*. Expected:
  - the step panel stays on screen throughout;
  - the folded bands read *· SIM*;
  - expanded, the HUD shows the card and its drawer, and the Combat Sequence shows every line the
    fight played;
  - the *Results window* step opens the Results window folded, reading *· SIM*;
  - after `/ct sim` stops and a `/reload`, every window keeps the fold the player left;
  - there is no Lua error.
- **Clients:** Both.

## P3 — depth

### TS-5 — No case plays a sim under a folded DPS HUD or Combat Sequence window

- **Closes:** M10 and M13 (both clients).
- **Kind:** suite-only.
- **Evidence:** `tests/test_minimize.lua:169` and `:292` fold the drawer and the detached window on
  live data only. `tests/test_sim.lua:238` plays the sample sequence expanded only.
- **Test:** `tests/test_sim.lua`, "sim: a fight played under a folded HUD and Combat Sequence window
  catches up on expand". It folds both, starts `newbest`, steps to *Fight-over card*, and asserts
  that the drawer and the window stay hidden with their repaint stopped. It then expands both and
  asserts that each draws the sample lines up to the card and that the HUD's body is the over card.
  `-- red under:` a fold that dropped the sample seam's lines, or a body left on the live view.
- **Smoke:** SM-CT-M22 (TS-4).
- **Clients:** Both.

### TS-6 — The Race window's fold under a sample race and a race scenario is unpinned

- **Closes:** M3, M11 and part of M4 (Retail), and standards check C8.
- **Kind:** suite-only and smoke.
- **Evidence:** `tests/test_minimize.lua:210` and `:230` fold the Race window on live data only. No
  case or row folds it under `/ct test race <state>` or a `race-*` scenario.
- **Test:** `tests/test_sim_race.lua`, "sim race: race-newbest plays to its result card under a
  folded HUD with the Race window attached, and under a folded detached Race window". It asserts that
  the attached window folds with the HUD, that the result card is the body on expand, and that the
  session ends with reason `done`. Also `tests/test_race_preview.lua`, "race preview: each held state
  word draws under a folded Race window, its title tagged TEST". `-- red under:` a race beat that
  stops while folded, or the attached window ignoring the HUD's fold in a sample race.
- **Smoke:** SM-CT-M23, Retail: Race window attached; fold the HUD; run `/ct test race running`,
  then `result`; expand. Detach the Race window, fold it, and run `/ct test` off and `/ct sim
  race-newbest` to its end; expand. Expected: attached, it folds beside the HUD and expands at the
  HUD's height. Detached, it folds alone and its band reads *Race · TEST* or *Race · SIM*. The race
  plays to its result card, which shows on expand. There is no Lua error.
- **Clients:** Retail (WoW Forever: `n/a`, no Race window).

### TS-7 — No case proves a session played with folded windows writes no fold key

- **Closes:** M12 and M14 (both clients), and standards check C3 (H4).
- **Kind:** suite-only.
- **Evidence:** `tests/test_sim.lua:420` compares CombatTrailDB byte for byte across a whole
  `newbest` session played with every window expanded. The *Results window* step
  (`modules/Preview.lua:111-116`) opening a folded window is untested.
- **Test:** `tests/test_sim.lua`, "sim: a whole session with the HUD, the Results window and the
  Combat Sequence folded leaves CombatTrailDB byte for byte, and the Results step opens the window
  folded". It folds the three windows, snapshots the saved tables, plays `newbest` to its end and
  stops it. It asserts that the Results window opened folded with its title tagged *SIM* (TS-1),
  that the snapshot is byte-identical, and that `hud.window.folded`, `results.window.folded` and
  `sequence.window.folded` are still `true`. `-- red under:` any step that expands or writes a fold.
- **Smoke:** none of its own (SM-CT-M22 covers the window).
- **Clients:** Both.

### TS-8 — The detached Combat Sequence's strip has no stale-title-bar case

- **Closes:** T3 (both clients), and part of standards check C7.
- **Kind:** suite-only.
- **Evidence:** TB-CT pinned a stale stored *Show title bar* off on the HUD's strip
  (`tests/test_window_chrome.lua:137-143`) and the Race window's (`:232-237`), but not on the detached
  Combat Sequence's. Its old hide path (`modules/LogWindow.lua:151`, `:357-361` before `755c767`) moved
  the content to the window's top edge.
- **Test:** `tests/test_window_chrome.lua`, "window chrome: the detached Combat Sequence's strips
  stay under the title bar with a stale Show title bar off". In test mode and then a sim, with
  `hud.window.titleBar = false` stored, it asserts the strip is docked under the band, the content
  sits under the strip, and the band's marks are shown. `-- red under:` a `contentTop` that reads the
  retired key again.
- **Smoke:** none (SM-CT-M11 and S22 cover it in game).
- **Clients:** Both.

## Trade-offs

- **A state word rather than a second sample person (TS-3).** A held `notree` state shows the footer
  on demand and leaves the default sample (with its tree, its talents line and its pace) as it is. A
  second, tree-less person in the history would also change the Results list, the Insights spec
  groups and the Compare, which is more churn than the feature needs.
- **No fold step (TS-4).** A scenario that folds would write the profile, which the sim may not do,
  and a session-only fold would be a second fold path beside the stored one (standalone-windows,
  *The minimize mark*). The player folds during any scenario, and cases and smoke rows pin what
  follows.
- **The tag rather than a new phrase (TS-1).** *TEST* and *SIM* are already localized and already
  on the toast and the call-out, so one marker vocabulary covers every surface.
- **Determinism:** nothing here adds a builder. `notree` reuses the seeded sample fight.
- **A scenario against a case:** the fold paths get cases (TS-5, TS-6, TS-7, TS-8) and two smoke
  rows. They get no new scenario, since the existing ones already play under a fold.
- **Test churn:** `tests/test_minimize.lua:318` changes (TS-1). `docs/test-cases.md` and the README
  badge move by the new cases. SM-CT-MN8 is amended. No case pins a scenario's step count.

## Side findings (reported, left alone)

- **The no-Widgets load with *Show title* off has no marker, expanded too.** With no strip (no
  library), the DPS HUD's sample word rides its title (`modules/Hud.lua:632`), and *Show title* off
  hides it (`:644`). This is a degraded load. TS-2's fix covers it in passing, because the rule there
  is "a mode's word is due", but it is recorded here in case Phase 2b scopes TS-2 to the fold only.
- **SM-CT-MN8 pins the wrong word.** Its expectation says the Results title reads *… Results · Test*
  in the sim (`docs/smoke-tests.md:315`). TS-1 amends it. It was never signed off.

## Upstream items

- **LibKa0s, a folded window's mode word (suggestion, not a defect).** Each Ka0s host writes its own
  title word when `W.Fold` hides a docked `TestStrip`, and this addon got two of four windows'
  wording wrong for the sim. `TestStrip` already knows its kind (`test` or `sim`), so it could offer
  the folded word, for example a `strip:FoldedTag()` or a `fold` option that writes the tag into the
  title band. File it on LibKa0s if the owner wants one surface for every host. Until then this addon
  writes the tag itself (TS-1).

## Deferred carry-overs (older features, for the owner to choose later)

- **2026-12-09 TS-10 — The call-out's CANCELED and TIME_UP, and a race restart, have no step
  (Retail).** Deferred on 2026-12-09 (D5): two scenarios and a smoke row cost more than the rare
  states they would show, and TIME_UP needs a race that never reads, which a sample may not reach.
  `docs/slash-dispatch.md:111-113` still records the *why not*. **DEFERRED.**
- **2026-12-09 TS-15 — Retail's sample gear, trinket, potion and item level are last expansion's.**
  Deferred to the release re-look (D4), with SM-CT-M16 holding the in-game check. The 2.0.0 release
  (2026-12-13) did not refresh them: `modules/MockFights.lua:64` still names 212000, 212002, 212004,
  212454 and 212395, and `modules/MockRotations.lua` still names Tempered Potion. **DEFERRED** again,
  to the next release's Step 1b.
