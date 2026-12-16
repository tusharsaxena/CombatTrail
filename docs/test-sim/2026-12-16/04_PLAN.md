# Test and sim mode re-look 2026-12-16 — 04 Plan (Ka0s Combat Trail)

Phase 2b of `/dev-copilot:wow-test-sim-mode-data`, run from `03_FIX_LIST.md` (committed in `1347198`)
as its *Owner approval* section answers it. `01_INVENTORY.md`, `02_COVERAGE.md` and `03_FIX_LIST.md`
are frozen from approval on; only the ledger below moves.

**Branch.** `feat/2026-12-16-pre-release`, which the run lead had already checked out for this work. No
branch was created.

**Gate.** Before every commit: `~/.claude/dev-copilot/bin/ka0s-bounded luacheck .` at 0/0, and
`~/.claude/dev-copilot/bin/ka0s-bounded lua tests/run.lua --jobs auto` green under both kit profiles
(the second with `KA0S_KIT_CLIENT=forever`; the roster gives `retail+forever`), every file under the
1500-line cap, `docs/test-cases.md` and the README badge regenerated when the count moves, and CRLF
kept (`git check-attr eol` answers `crlf` for every file touched here).

**Baseline** (re-run at the start of this phase): Retail 2028 passed, 0 failed, 1 skipped; WoW
Forever 2018 passed, 0 failed, 1 skipped; luacheck 0 warnings / 0 errors in 234 files.

## Approved rows

TS-1 to TS-4, every row in 03 (the owner's instruction for this run, recorded in 03's *Owner
approval*: test and sim data for everything the coming release changes).

| Row | Priority | What |
|---|---|---|
| TS-1 | P3 | A case watching test mode's windows and lane fade in, out, and turn back |
| TS-2 | P3 | A case watching a sim's windows fade in at their steps and out at the stop |
| TS-3 | P3 | Smoke rows SM-CT-M24 (Both) and SM-CT-M25 (Retail) |
| TS-4 | P3 | `docs/slash-dispatch.md`: the lock and the fade settings are the player's act |

## The owner's answers

The owner's instruction is the approval; 03 records Claude's calls D1 to D7 on its open decisions
(one case per mode, both in `tests/test_fade.lua`, the smoke rows in section 8, no new scenario,
step or state word), and this phase follows them.

## Claude's calls in this phase

- **The red evidence.** Both cases pin behavior that was already right, so neither could be seen red
  by leaving data out. Each was seen red under mutations of the route, made in a scratch copy of the
  repo, never in the checkout:
  - TS-1: `opened` read from the HUD frame's own `IsShown` in `Preview.Start`; `resultsOpened` read
    from the Results frame's `IsShown` in `Preview.OpenResults`; and the stop's `release` hiding the
    Results window by a bare `Hide`. Each turns the case red.
  - TS-2: a Results `OnHide` that ignores `NS.FadeEnded` (the fade's own Hide taken for a close). Only
    this case goes red under it; every earlier fade case stays green, so it is the gap 03 named. A bare
    `Show` in `Results.Refresh`, `RaceWindow.Refresh` or `Hud.Refresh` also turns it red.
- **TS-1, the lane.** With the Player lane on *In combat* it is down out of combat, and test mode
  forces it on (`LaneVisibility.Decide`), so its fade is observed beside the two windows'. The Race
  window joins the same assertions under `/ct test race running` on Retail. The case also holds each
  window's test strip after the turn-back, and the HUD's and the Race window's `Closes()` unmoved.
- **TS-2, where each fade starts.** 03 said the HUD and the lanes fade in at *Combat starts*. Run, the
  lane fades in as the sim starts (parked, before any step), because the lanes show whenever the
  preview is on (`LaneVisibility.Decide`), and the HUD fades in on the fight's first hit after
  *Combat starts* (the sim's `Hud.OnFightStarted`, an auto open), not on the step itself. The case
  pins what the addon does, and SM-CT-M24's wording follows it. The Results window fades in at the
  *Results window* step, as 03 said.
- **TS-2, counting a close.** `Results.Hide` itself calls `Preview.ResultsClosed`, and the stop's
  `release` calls `Results.Hide`, so the case counts `ResultsClosed` calls in two spans: before the
  stop (0 in the plain pass, 1 after Escape) and while the stop's fade-out ends (0 in both).
- **TS-2, the race pass.** `race-newbest` opens the Race window on its armed body as the sim starts;
  the case reads `"in"` there and `"out"` at the stop, Retail only.
- **TS-3, the rows.** SM-CT-M24 and SM-CT-M25 go under section 8 after SM-CT-M23 (D3), and the
  sign-off table gains one `(not run yet)` row for this branch with its Result blank. M24's double
  press is spelled as a stop with a start inside its fade-out, and its sim half names where each fade
  starts as TS-2 found it (the lane as the sim starts, the HUD on the first hit).
- **TS-4, the docs.** The bullet joins `docs/slash-dispatch.md`'s *What the sim does not play* after
  the fold's, and the first bullet reads *closes N s after* (`Hud.LEAVE_DELAY`). `docs/test-sim/` was
  already registered in `docs/ARCHITECTURE.md`'s Documentation map as a repo-own frozen store, and no
  verb, state word or scenario changed, so `docs/scope.md`, the README's usage lines and the hub are
  unchanged. The README's own two senses of *fade* (03, *Side findings*) stay the owner's call.

## Result

- Gate after the last fix: Retail 2030 passed, 0 failed, 1 skipped; WoW Forever 2020 passed,
  0 failed, 1 skipped; luacheck 0 warnings / 0 errors in 234 files. Two new cases (TS-1, TS-2), the
  README badge at 2030.
- Smoke rows owed, Results blank: SM-CT-M24 (Both) and SM-CT-M25 (Retail), with a `(not run yet)`
  row in `docs/smoke-tests.md`'s sign-off table.
- No upstream item. Left for the owner: 03's side finding (the README's two senses of *fade*) and
  the two carry-overs below.

## Rows left for later

| Row | Why |
|---|---|
| 2026-12-09 TS-10 | Deferred again (03, *Deferred carry-overs*): an older, unchanged feature, for the owner to choose later. |
| 2026-12-09 TS-15 | Deferred again to the coming `/dev-copilot:bump-version` Step 1b, with SM-CT-M16 holding the in-game check. |

## Ledger

| Row | What | Status | Commit |
|---|---|---|---|
| TS-1 | Test mode's windows and lane fade in, out, and turn back | done | 4110560 |
| TS-2 | A sim's windows fade in at their steps and out at the stop | done | 5948412 |
| TS-3 | Smoke rows SM-CT-M24, SM-CT-M25 | done | b2bb409 |
| TS-4 | The lock and the fade settings in the sim's *why not* list | done | 7630475 |
