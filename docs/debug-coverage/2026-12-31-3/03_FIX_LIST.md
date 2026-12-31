# Combat Trail: debug coverage, fix list (2026-12-31, third run)

Nothing to fix.

The one flow that is new since the second run, the Insights figures worked out in steps, leaves a trace at each of its ends
(`02_COVERAGE.md`, *The one new flow*).

### Small leftover, not asked

- **The report does not say which filters the Insights tab holds.** `modules/Results.lua:1177` describes the Fights list's view
  alone. The tab itself shows its filters, so a player's screenshot answers it. It blocks nothing and is older than this run.

## For LibKa0s

Nothing new. These are already open there, so they are not asked again:

- LibKa0s#184: the open timer and the stepper build their text while logging is off. The Insights figures
  now pass through both, so each filter change builds a few such texts.
- LibKa0s#185: a drag in a color picker writes one line per step.
- LibKa0s#186: a list or a color prints as `<secret>` in a `[Set]` line.

## Side findings

None of these is about the debug log, and none was changed here.

- **The HUD can come back after the player closes it early.** `modules/Hud.lua:958` keeps the close against the fight on
  screen, and `modules/Hud.lua:1177` clears it at the first hit. So a HUD that opened at the pull and was closed before the
  first hit opens again at that hit. Read in the code, not seen in the game.
- **An Insights pass that raises leaves the loading sign up.** `modules/Results_Insights.lua:1230` runs the step with nothing
  to take the sign down if it raises, so the tab stays dimmed until the next filter change or tab switch. Seen in the
  headless run, by making the work raise. No real history is known to do it, and the game shows the error.
- **The test kit's AceDB never fires `OnProfileDeleted`** (`tests/_kit/mock_record.lua:303` says no addon listens for it). This
  addon now does.
- Two comments in `modules/Retention.lua`, at lines 321 and 370, name `/ct diag`, which is `/ct diagnostics` now. Carried over.

The race title the earlier bundle noted is fixed: the text and its locale key match now.
