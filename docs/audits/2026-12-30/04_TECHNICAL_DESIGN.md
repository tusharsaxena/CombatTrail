# 04: Technical design, Ka0s Combat Trail

Audited on 2026-12-30 against the Ka0s WoW Addon Standard **v2.153.1** (sibling checkout `../WowAddonStandards` at `2a41941c8c3a2b9353ee26bb52b428234448a5c8`). Each entry is keyed to its row in `02_DEVIATIONS.md`. Nothing here changes a stored setting or needs a migration.

## CT-01

**Before.** Step 5 reads the HUD's own yes/no answer and the Results frame. Step 4 never looks for an OnUpdate script. The lanes, the Race window and the detached Combat Sequence are not in the suite.

**After.** Step 1 records the armed timers and every shown window and lane. Step 4 also fails on any OnUpdate left on a shown frame. Step 5 fails if any recorded frame is still shown. No game code changes.

**How.** Extend `scene()` to open the detached Combat Sequence, both lanes and, on Retail, the Race window. Keep the named frames and `M.__timers()` as the baseline sets and assert neither is empty. Step 4 walks `M.__shownFrames()` for `GetScript("OnUpdate")`. Step 5 asserts `IsShown()` false on each baseline frame. Add a `-- red under:` line to both: drop `LaneRender` from the stand-down's module list, and make `Hud.Suspend` skip its hide.

## CT-03

**Before.** Six library modules have no check that the addon's stand-in for a missing library still answers every call the addon makes. A name added later could be missed and raise an error only when the library is absent.

**After.** Each of the six has a case that loads the addon with and without the library and compares the members it calls.

**How.** Use the file's own `bothArms`. For Skin take the names from `grep -rhoE "\b(NS\.Skin|S)\.[A-Z][A-Za-z]+" core modules settings` and also compare the stub's list with `lib.VOCAB`. Schema and Compat compare `NS.Schema` and `NS.Compat`. Charts, Stepper and Tooltip have no stub table, so their cases assert the caller's own fallback answers with the library absent.

## CT-09

**Before.** p.over:SetFrameLevel((p.bar:GetFrameLevel() or 0) + 2), and the same bare + 2 at two more sites.

**After.** The three sites read LAYERS.LEVEL.PACE_MARKS, LAYERS.LEVEL.TIMING_MARKS and LAYERS.LEVEL.COLUMN_GRIP, each 2, so nothing moves on screen. A test keeps new bare numbers out.

**How.** Add `PACE_MARKS = 2, TIMING_MARKS = 2, COLUMN_GRIP = 2` to `C.LAYERS.LEVEL` with a line each in the table's comment, and read them at the three sites. The new case greps the TOC's files for a `SetFrameLevel(` whose argument ends in a bare number.

## CT-12

**Before.** Eleven rows repeat "accepted ... the third release run to accept it: owed a fix or a tracked deviation ID".

**After.** Each of the eleven rows reads "tracked: CT-12, owner tusharsaxena, split at 1400 lines" (locales/enUS.lua: "tracked: CT-12, a flat string table, split by feature at 1480"), and the reasons live once in this bundle.

**How.** The Disposition column is the one authored cell of `RESULTS.md`, so only those eleven cells change. `/dev-copilot:bump-version` and the runner carry them forward as written.

## CT-20

**Before.** "Combat Trail — Results", "Race", "Compare", "Gear view", "Ability timeline".

**After.** "Combat Trail · Results", "Combat Trail · Race", "Combat Trail · Compare", "Combat Trail · Gear view", "Combat Trail · Ability timeline". The Race window can be as narrow as 260 px with five marks in its bar, so its title may be cut short there.

**How.** Change the five literals, the two sample-mode forms beside them (`%s` views) and their locale keys. The mode word still follows the view: `Combat Trail · Results · TEST`. Add one case that opens each window and reads its title, and update the smoke rows that quote the old titles.

## CT-21

**Before.** "Fade the DPS HUD, the Race window, the Results window, the Combat Sequence window and the cast lanes in when they open and out when they close, instead of showing and hiding them at once."

**After.** "Fade this addon's windows and displays in when they open and out when they close, instead of showing and hiding them at once." The two duration tooltips say "a window or display" in place of "a window or a lane".

**How.** Delete `FADE_TIP`, `FADE_IN_TIP` and `FADE_OUT_TIP` from the `strings` table and the four locale entries behind them. Extend the first case of `tests/test_fade.lua` to compare each row's tooltip with `lib.WINDOW_STRINGS`. Correct "in this addon's words" in `docs/settings-panel.md` and the comment above the call.

## CT-22

**Before.** Only the Results window's fold, the timeline's opens and the mode starts are measured.

**After.** Ten or so more checks: hudFold, hudUnfold, logWindowFold, logWindowUnfold, raceWindowFold, raceWindowUnfold, timelineZoom, testModeStop and simStop, each with a byte and call ceiling. If one is over 16 ms it becomes its own finding.

**How.** Follow the `resultsFold` pair: a `setup` that puts the window in the other state, ten iterations, a ceiling of the measured figure plus 2%. The Race pair sits in the `IS_RETAIL` block. Add the names to the table in `docs/performance.md`.

## CT-23

**Before.** The line reads "1x - + reset < > ?", with the minus and plus drawn as strokes and the "?" as text.

**After.** The same controls in the same places, with the shared magnifying-glass marks for zoom in and out and the shared help mark in place of the "?".

**How.** Add `help`, `zoom-in` and `zoom-out` to the icons line in alphabetical place, copy the three TGA files from `libs` at v1.150.0 in the same commit, pass the names to `control`, and remove `strokes`, `Timeline.BAR` and `WHITE` if nothing else reads them. The typed characters stay as the fallback the helper already draws with no library. Add a smoke row.
