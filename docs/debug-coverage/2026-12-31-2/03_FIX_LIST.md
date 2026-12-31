# Combat Trail: debug coverage, fix list (2026-12-31, second run)

Nothing to fix.

The 19 rows of `docs/debug-coverage/2026-12-31/03_FIX_LIST.md` are gone from the code, and the changes made since it bring no
new flow without a line: `/ct test merged` writes `[Test] test merged`, or `test on (merged)`.

## For LibKa0s

Nothing new. These are already open there, so they are not asked again:

- LibKa0s#184: the open timer builds its text while logging is off.
- LibKa0s#185: a drag in a color picker writes one line per step.
- LibKa0s#186: a list or a color prints as `<secret>` in a `[Set]` line.

## Side findings

None of these is about the debug log, and none was changed here.

- **The HUD can come back after the player closes it early.** `modules/Hud.lua:958` keeps the close against the fight on
  screen, and `modules/Hud.lua:1177` clears it at the first hit. So a HUD that opened at the pull and was closed before the
  first hit opens again at that hit. Read in the code, not seen in the game.
- **The test kit's AceDB never fires `OnProfileDeleted`** (`tests/_kit/mock_record.lua:303` says no addon listens for it). This
  addon now does.
- Two comments in `modules/Retention.lua`, at lines 321 and 370, name `/ct diag`, which is `/ct diagnostics` now. Carried over.

The race title the earlier bundle noted is fixed: the text and its locale key match now.
