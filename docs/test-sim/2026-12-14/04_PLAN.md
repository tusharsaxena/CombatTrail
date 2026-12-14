# Test and sim mode re-look 2026-12-14 — 04 Plan (Ka0s Combat Trail)

Phase 2b of `/dev-copilot:wow-test-sim-mode-data`, run from `03_FIX_LIST.md` (committed in `c53d1e7`)
as its *Owner approval* section answers it. `01_INVENTORY.md`, `02_COVERAGE.md` and `03_FIX_LIST.md`
are frozen from approval on; only the ledger below moves.

**Branch.** `feat/2026-12-14-test-sim`, which the run lead had already checked out for this work. No
branch was created.

**Gate.** Before every commit: `~/.claude/dev-copilot/bin/ka0s-bounded luacheck .` at 0/0, and
`~/.claude/dev-copilot/bin/ka0s-bounded lua tests/run.lua` green under both kit profiles (the second
with `KA0S_KIT_CLIENT=forever`; the roster gives `retail+forever`), every file under the 1500-line
cap, `docs/test-cases.md` and the README badge regenerated when the count moves, and CRLF kept
(`git check-attr eol` answers `crlf` for every tracked text file here).

**Baseline** (01's, re-run at the start of this phase): Retail 1992 passed, 0 failed, 1 skipped;
WoW Forever 1982 passed, 0 failed, 1 skipped; luacheck 0 warnings / 0 errors in 232 files.

## Approved rows

TS-1 to TS-8, every row in 03 (the owner's instruction for this run, recorded in 03's *Owner
approval*: test and sim data for every feature the 2026-12-13 batch added).

| Row | Priority | What |
|---|---|---|
| TS-1 | P1 | Folded, each window's title carries the mode's tag: TEST or SIM |
| TS-2 | P1 | With *Show title* off, a folded window still carries the tag |
| TS-3 | P2 | `/ct test notree` (WoW Forever): the footer naming a character with no talent tree |
| TS-4 | P2 | The scenario list says why no step folds a window; smoke SM-CT-M22 |
| TS-5 | P3 | A sim played under a folded HUD and Combat Sequence catches up on expand |
| TS-6 | P3 | The Race window's fold under a sample race and a race scenario (Retail) |
| TS-7 | P3 | A session played folded writes nothing, and the Results step opens folded |
| TS-8 | P3 | The detached Combat Sequence's strips with a stale *Show title bar* off |

## The owner's answers

The owner's instruction is the approval; 03 records Claude's calls on its open decisions (the tag's
wording, *Show title* off, the `notree` word, no fold step), and this phase follows them.

## Claude's calls in this phase

- **TS-1, one helper.** `Preview.TitleText(plain, tagged, due)` writes every window's title, so the
  four windows read one rule: while the mode's word is due (a mode on and no strip showing, folded or
  with no Widgets library), the window's own `"<title> · %s"` key with `Preview.ModeTag()`, else its
  own words. The four retired keys (`Combat Trail (sample)`, `Race (sample)`, `Combat Trail — Results ·
  Test`, `Combat Trail · Combat Sequence (sample)`) give way to four `… · %s` keys in their places.
  The no-Widgets cases in `tests/test_window_chrome.lua` move with them.

- **TS-2, where the title is written.** `Preview.WriteTitle` sets the text and the shown state
  together, and each window with a *Show title* option (the DPS HUD, the Race window, the detached
  Combat Sequence) calls it from `applyWindow`; `applyStrip` only records whether the tag is due
  (`ui.tagDue`) and lays the window out again when the mode or the fold moves. The rule is "the mode's
  word is due", not "folded", so the no-Widgets load with *Show title* off (03's first side finding)
  is covered too: there is no strip, so the title shows the tag alone.
- **TS-3, the held view.** `MockFights.Character(key, noTree)` drops the talent read (`specID`,
  `specName`, `specIcon`, `trees`) from the library's protagonist, never a second person, and
  `MockFights.Sample` passes `o.noTree` through. The board key moves with the spec (`Bests.Key`), so
  the sample history holds no best for the tree-less fight: the DPS HUD holds the `noBest` view, the
  pace bar reading as on a first fight (03 asked which; the case pins it). The Results window, the
  sample history and the lanes are plain test mode's. `Preview.SetRace` and `Preview.TestNoTree`
  share one in-place release (`releaseHeld`). The WoW Forever help line names the word, and
  `docs/slash-dispatch.md` records it per client (the hub, `docs/ARCHITECTURE.md`, is at its
  400-line cap, so its per-client table gains no row).
- **TS-5, the reference.** The case plays `newbest` to its card twice per home (the HUD's docked
  drawer, then the detached window), once never folded and once folded at *Combat starts* and
  expanded after the card, and holds the folded run's Combat Sequence count to the unfolded one's.
  It passed before any change (the behavior was right, only unpinned), so it was seen red under a
  mutation instead: a fold that ends the sample seam (`CombatLog.EndSample` in `Hud.SetFolded`)
  turns it red, *expected 5 shown, got* nothing.
- **TS-6, the end of the scenario.** 03 asked the sim race case to see the session end with reason
  `done`. A scenario that plays to its end parks in the `results` phase with its session still up
  until the player stops it (`tests/test_sim.lua`'s byte-for-byte case stops it by hand), so there is
  no `done` stop reason to read; the case asserts the `results` phase instead, after the race read
  under the fold and the result card showed on expand. Both cases passed once TS-1 had landed and were
  seen red against the Race window before it (`c53d1e7`): *expected Race · TEST, got Race (sample)*.
- **TS-7, the snapshot.** The player's own folds (the three `*.folded` keys) are written before the
  snapshot, so the byte-for-byte compare reads only what the session did. The Results window is
  folded and then closed, so the *Results window* step is the one that opens it. The case passed
  first (the behavior was right); it was seen red under a step that expands the window
  (`Results.SetFolded(false)` in `Preview.OpenResults`): *folded, as the player left it*.
- **TS-8.** The case passed first (TB-CT had already fixed the window); it was seen red under the
  pre-TB-CT `contentTop` that read `hud.window.titleBar`: *expected -58, got -30*. The run's doc
  updates land with it: `docs/testing.md`'s counts and a line on the test and sim cases.
  `docs/test-sim/` was already registered in `docs/ARCHITECTURE.md`'s Documentation map as a
  repo-own frozen store, so the hub is unchanged.

## Result

- Gate after the last fix: Retail 2001 passed, 0 failed, 1 skipped; WoW Forever 1991 passed,
  0 failed, 1 skipped; luacheck 0 warnings / 0 errors in 232 files. Nine new cases (TS-1, TS-2,
  TS-3 twice, TS-5, TS-6 twice, TS-7, TS-8), the README badge at 2001.
- Smoke rows owed, Results blank in `docs/smoke-tests.md`'s sign-off table: SM-CT-MN8 (amended),
  SM-CT-M20, M21 (WoW Forever), M22 and M23 (Retail).
- Upstream item left for the owner (03): a `TestStrip` folded word in LibKa0s, so each host stops
  writing its own.

## Rows left for later

| Row | Why |
|---|---|
| 2026-12-09 TS-10 | Deferred again (03, *Deferred carry-overs*): an older feature, for the owner to choose later. |
| 2026-12-09 TS-15 | Deferred again to the next release's Step 1b, with SM-CT-M16 holding the in-game check. |

## Ledger

| Row | What | Status | Commit |
|---|---|---|---|
| TS-1 | Folded titles carry TEST or SIM; SM-CT-MN8 amended | done | 5ddf72c |
| TS-2 | Show title off still shows the folded tag; SM-CT-M20 | done | 0960bb8 |
| TS-3 | `/ct test notree` on WoW Forever; SM-CT-M21 | done | f5b240d |
| TS-4 | Why no step folds a window; SM-CT-M22 | done | 6d1cad4 |
| TS-5 | A sim under a folded HUD and Combat Sequence | done | 74455fe |
| TS-6 | The Race window's fold under a sample race (Retail); SM-CT-M23 | done | 3bcc37d |
| TS-7 | A folded session writes nothing; Results opens folded | done | c03aaaa |
| TS-8 | The detached Combat Sequence's strips, stale title bar off; the docs | done | (this row's `TS-8:` commit) |
