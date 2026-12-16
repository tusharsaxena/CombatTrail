# Test and sim mode re-look 2026-12-16 — 03 Fix list (Ka0s Combat Trail)

Phase 2a of `/dev-copilot:wow-test-sim-mode-data`. These are the gaps from 02, ranked by priority. No
addon code changes in this stage. Phase 2b executes the approved rows and writes `04_PLAN.md` beside
this file.

**Fix kinds:** data, state, scenario, step, suite-only, smoke, doc, standard. "Both" means Retail and
WoW Forever. Smoke IDs continue the file's own scheme: section 8 *Test mode and the sim* ends at
SM-CT-M23, so new rows start at SM-CT-M24.

**Summary.** No P1 and no P2 row: every element the release adds that the preview draws is drawn, the
fold's marker is the library's and fully pinned, and the locked grip reads no mode. The four rows are
P3 depth on the fade, the one new feature whose test-mode and sim paths no case observes and no smoke
row runs.

## Owner approval

The owner's instruction for this run, given on 2026-12-16 to the run that launched this stage:

> "update test/sim mode data (we'll be releasing changes soon) for all addons that support it"

The release carries everything on `master` since `2.0.0-release` (01, the table under *Why now*).
Under that instruction:

- every P1 row is **APPROVED** (there are none);
- every P2 or P3 row that closes a gap on a feature changed since `2.0.0-release` (test-mode data, a
  held state word, a scenario or step, a characterization case, a smoke row, a doc line) is
  **APPROVED**;
- rows only about older, unchanged features are **DEFERRED** for the owner.

| Row | Priority | Feature (since 2.0.0-release) | Decision |
|---|---|---|---|
| TS-1 | P3 | the fade (FF-2), under test mode | APPROVED |
| TS-2 | P3 | the fade (FF-2), under the sim | APPROVED |
| TS-3 | P3 | the fade (FF-2), smoke | APPROVED |
| TS-4 | P3 | the fade (FF-2) and the locked grip (R8B-GRIP), the sim's *why not* list | APPROVED |
| 2026-12-09 TS-10 | P2 | the race call-out's CANCELED, TIME_UP and restart (older, unchanged) | DEFERRED (carried over) |
| 2026-12-09 TS-15 | P2 | Retail sample gear, trinket and potion (older, unchanged) | DEFERRED (carried over) |

### Claude's calls on the open decisions

Nobody could answer during this stage, so Claude made each call; Phase 2b follows them unless the owner
overrides one.

- **D1. One case per mode, not per window (TS-1, TS-2).** Each case walks every window and lane that
  mode opens, so a single case pins the mode's route through the fader, and the per-window fade
  mechanics stay where `tests/test_fade.lua` already pins them.
- **D2. Where the cases live.** In `tests/test_fade.lua` beside the live-mode helpers it already has
  (`W.FadeMode("live")`, `W.FadeStep`, `W.FadeFinish`, restored with `W.FadeMode(nil)`), not in
  `test_preview.lua`, so the fade's cases stay in one file.
- **D3. Smoke rows in section 8, not the fade section.** They run test mode and the sim, so they sit
  with SM-CT-M1 to M23 as SM-CT-M24 (Both) and SM-CT-M25 (Retail, the Race window).
- **D4. No new scenario, step or state word.** The fade, the marker and the grip are not game events:
  every existing step that opens a window already runs the fader, and the lock and fade settings are
  stored keys a sim may not write.
- **D5. The marker's `strips` field (02, C5).** Not a finding: FF-3 recorded why it is left out, and
  each window's own strip logic gives the outcome the rule describes.
- **D6. No second-skin case for the marker's paint.** The paint reads the skin's token, so a second
  skin runs the same code path; SM-CT-MN10 checks three skins in game.
- **D7. The two carry-overs stay DEFERRED.** Both are older, unchanged features. TS-15 (the season's
  Retail gear) is the *currency* count of the coming `/dev-copilot:bump-version` Step 1b, and that
  question should be answered there.

## P3 — depth

### TS-1 — No case watches test mode's windows and lanes fade

- **Closes:** FD-a, FD-b, FD-c, FD-d, FD-e (test-mode half) and FD-f (test-mode half, Retail) in their
  Suite column; standards check C2 (standalone-windows, *Fading in and out*, the Testing bullet).
- **Kind:** suite-only.
- **Evidence:** every case in `tests/test_fade.lua` opens its window by a live verb or rule (01, group
  F). Test mode's opens (`modules/Preview.lua:441`, `Preview.OpenResults` at `:146-151`, the lanes
  forced on at `modules/LaneVisibility.lua:165-166`) and its let-go (`release`, `modules/Preview.lua:534`)
  run in every other suite with the kit's instant fade, so the fade path is never observed. A preview
  route that showed the HUD with a bare `Show`, or a stop that hid it with a bare `Hide`, would leave
  the suite green.
- **Test:** `tests/test_fade.lua`, "fade: test mode fades its windows and lanes in and out, and a
  second /ct test inside the fade-out turns them back". Under `W.FadeMode("live")`, with the HUD and
  the Results window closed and the Player lane set to *In combat*:
  - `/ct test`: `W.FadeIsFading` reads `"in"` on the HUD, the Results window and the lane; finished,
    each rests at its own alpha.
  - `/ct test` (off): each reads `"out"`, and `NS.FadeShown` is false on each at once.
  - `/ct test` again after `W.FadeStep(0.1)`: each reads `"in"` again, the HUD is still the one test
    mode opened (a later stop hides it), and after `W.FadeFinish()` each is shown with its strip.
  - Stop, finish: each is hidden, and the HUD's close count did not move (the fade's own Hide is not
    the player's close, `NS.FadeEnded`).
  - On Retail, `/ct test race running` adds the Race window to the same assertions.
  `-- red under:` a preview route that shows or hides any of these with a bare `Show`/`Hide` (no fade
  observed), or an `opened` read from `frame:IsShown()` rather than the logical state (the third press
  then leaves the HUD to the player).
- **Test churn:** none. `docs/test-cases.md` and the README badge move by one case.
- **Smoke:** SM-CT-M24 (TS-3).
- **Clients:** Both (the Race window on Retail).

### TS-2 — No case watches the sim's windows fade

- **Closes:** FD-a, FD-b, FD-d, FD-e (the sim's half) and FD-f (the race scenario, Retail) in their
  Suite column.
- **Kind:** suite-only.
- **Evidence:** the sim opens the HUD at *Combat starts* and the Results window at *Results window*
  (`modules/Sim.lua:234-238`, `Preview.OpenResults`), and the race scenarios open the Race window. The
  sim's cases (`tests/test_sim.lua`, `tests/test_sim_race.lua`) all run with the instant fade.
- **Test:** `tests/test_fade.lua`, "fade: a sim's windows fade in at their steps and out when it
  stops; Escape during the Results window's fade-in is still the player's close". Under
  `W.FadeMode("live")`, with every window closed, `newbest` is stepped through:
  - at *Combat starts* the HUD and the lanes read `"in"`;
  - at *Results window* the Results window reads `"in"`;
  - the stop fades each out, and none of the fades' own Hides counts as a close.
  A second pass presses Escape on the Results window inside its fade-in: it hides at once, and the stop
  then leaves it closed (`Preview.ResultsClosed` ran). On Retail a `race-newbest` pass reads `"in"` on
  the Race window at *Armed*. `-- red under:` `Preview.OpenResults` showing the window by a bare `Show`,
  or a Results `OnHide` that takes the fade's end for a close (the stop would then miss
  `resultsOpened`).
- **Test churn:** none. The count moves by one more case.
- **Smoke:** SM-CT-M24 and SM-CT-M25 (TS-3).
- **Clients:** Both (the race pass on Retail).

### TS-3 — No smoke row fades a window by turning test mode or a sim on or off

- **Closes:** FD-a to FD-f in their Smoke column.
- **Kind:** smoke.
- **Evidence:** SM-CT-FD1 to FD12 open windows by their own verbs; FD10 opens the sim's step panel, not
  the windows the sim opens. No row in section 8 mentions the fade (01, group G).
- **Rows** (Results blank):
  - **SM-CT-M24, Both.** With the fade on (General > Window, the defaults), the HUD and the Results
    window closed, and the Player lane's *Show* set to *In combat*: `/ct test`, then `/ct test` again,
    then `/ct test` twice quickly; then `/ct test` off and `/ct sim newbest` to its end, and stop it.
    Expected: test mode fades the HUD, the Results window and the lane in, each under its strip; off,
    they fade out; the quick double press turns them back from where they were rather than blinking;
    the sim fades the HUD and the lane in at *Combat starts* and the Results window at *Results window*,
    and its stop fades each out. No window stays open that was closed before, and there is no Lua error.
  - **SM-CT-M25, Retail.** Race mode on, the Race window closed: `/ct test race running`, then
    `/ct test` off; then `/ct sim race-newbest` to *Armed*, and stop it. Expected: the Race window fades
    in and out with test mode and with the scenario, attached or detached, and there is no Lua error.
- **Clients:** Both; M25 Retail (WoW Forever: `n/a`, no Race window).

### TS-4 — The sim's *why not* list lacks the lock and the fade settings

- **Closes:** the *why not* rows for the lock and the fade settings (02, *Event-driven features with no
  scenario step*), and C11's player-visible half.
- **Kind:** doc.
- **Evidence:** `docs/slash-dispatch.md:96-123` lists the fold but not locking or a fade setting, both
  changed or added since `2.0.0-release`. Its first bullet, *The HUD opens on the pull and fades N s
  after* (`:99-101`), means the HUD's older auto-hide after a fight, and now reads as the new fade.
- **Fix:** one bullet: *Locking a window, or changing General > Window's fade*. Both are stored profile
  keys (`general.locked`, `sequence.window.locked`, `general.fade`, `general.fadeIn`,
  `general.fadeOut`), and a sim never writes SavedVariables (preview-mode, *The in-game simulator*), so
  each stays the player's act during any scenario. Every window a step opens or a stop lets go fades
  through the fader (standalone-windows, *Fading in and out*), and a locked window's grip stays hidden
  in either mode (standalone-windows, *Locking*). It is covered by TS-1, TS-2 and SM-CT-M24, M25. In
  the first bullet, "fades N s after" becomes "closes N s after", which is what `Hud.LEAVE_DELAY` does.
- **Files:** `docs/slash-dispatch.md`.
- **Test:** none of its own.
- **Smoke:** none of its own.
- **Clients:** Both.

## Trade-offs

- **Cases over a scenario.** The fade is not a game event a player waits for; it runs on every open
  and close. Existing steps already open the windows, so the cost goes on cases that watch the fade and
  smoke rows that look at it, not on a new scenario.
- **One case per mode (D1)** keeps the churn to two cases and pins the route, not the per-window
  mechanics `test_fade.lua` already pins.
- **Determinism:** nothing here adds or changes a data set. The cases step the fader by fixed amounts.
- **Live fade mode is global.** Each new case restores `W.FadeMode(nil)` at its end, as the file's
  existing cases do, so no later suite runs with a live fade.
- **Test churn:** none on existing cases. `docs/test-cases.md`, `docs/testing.md`'s counts and the
  README badge move by two cases per client.

## Side findings (reported, left alone)

- **"Fade" names two things in the README.** `README.md:83` says the HUD "fades a few seconds after"
  a fight ends (the older auto-hide, `Hud.LEAVE_DELAY`), and `:145-146` describes the new window fade.
  A player reading both may take the first for the second. TS-4 fixes the same wording in
  `docs/slash-dispatch.md` only; the README is the owner's call (or the next `sync-docs`).

## Upstream items

- **Closed: a folded window's mode word (the 2026-12-14 suggestion).** LibKa0s v1.134.0 shipped it as
  WidgetsHeader 6's `spec.marker` (LK-FOLD), and FF-3 adopted it. Nothing to file.
- **None new.** The fade, the marker and the grip are the library's, and nothing found here is a
  library defect: the kit's instant fade is the documented default, and the live mode the cases need
  is already in the vendored payload.

## Deferred carry-overs (older features, for the owner to choose later)

- **2026-12-09 TS-10: the call-out's CANCELED and TIME_UP, and a race restart, have no step
  (Retail).** Deferred on 2026-12-09 (D5) and again on 2026-12-14: two scenarios and a smoke row cost
  more than the rare states they would show, and TIME_UP needs a race that never reads, which a sample
  may not reach. `docs/slash-dispatch.md:112-114` still records the *why not*. No change since.
  **DEFERRED.**
- **2026-12-09 TS-15: Retail's sample gear, trinket, potion and item level are last expansion's.**
  `modules/MockFights.lua:65` still names 212000, 212002, 212004, 212454 and 212395, and
  `modules/MockRotations.lua:51` the trinket 212454; SM-CT-M16 holds the in-game read. An older,
  unchanged data set, so **DEFERRED** under this run's instruction. It is the *currency* count of
  preview-mode's *Kept current at every release*, which the coming `/dev-copilot:bump-version` Step 1b
  asks, and should be answered there (refresh, or record why not).
