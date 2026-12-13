# 02 Candidates

From `git -C ../LibKa0s log --oneline v1.131.1..v1.132.0`, the tag's `CHANGELOG.md` v1.132.0 block and
the `Since` markers of the new API documents (`docs/api/Sim/version-9.3.13.7-docs.md`,
`docs/api/testkit/version-75-docs.md` and the Widgets, Options, Skin and Perf documents for the new
composite keys).

## A. Delivered by the copy (not offered)

- **Perf 19:** every `/ct perf` capture records its client and prints a `client:` line; on WoW Forever
  the `who:` line names the whole character and its ruleset instead of `Name-`. Smoke row SM-CT-L10.
- **OptionsTabs 19, SkinEUI 5:** the muted tab and the EllesmereUI checkbox inset reach any host that
  asks for them; Combat Trail asks for neither, so nothing changes on screen.

## B. Host change required (candidates)

1. **Sim 9 `SampleYou` / `SampleYouAs` and kit 75 `assertNoRealName` (LibKa0s#138).** Draw the sample
   "you" wherever test mode or the sim would name the player, and hold the fixtures to the check.
   Evidence: `docs/api/Sim/version-9.3.13.7-docs.md:573-611`, `docs/api/testkit/version-75-docs.md:37-100`.
   Touches `tests/` (a new suite) and, if anything drew the player, the drawing module. Additive.
2. **WidgetsFramePick 1 `W.FramePick` (LK-FP).** A "Pick a frame" button beside Lanes > Size and
   position > *Frame by name* (`anchor.frameName`, `settings/Lanes.lua:226`), with `W.ResolveFrame`
   in place of the lane's own lookup. Evidence: the tag's `CHANGELOG.md` v1.132.0 block (LK-FP) and the
   Widgets document for `32.4.7.19.3.8.8.8.5.2.3.1`. Touches `settings/Lanes.lua` and
   `modules/LaneAnchor.lua`. Replaces nothing; adds a control.
3. **WidgetsHeader 5 `W.Fold` and the minimize mark (LK-137).** A fold for the HUD, the Results window
   or the Race window. Evidence: the tag's `CHANGELOG.md` v1.132.0 block (LK-137). Would touch
   `core/WidgetsSetup.lua` and each window. Combat Trail's windows have no minimize today.
4. **OptionsTabs 19 `muted` (LK-TABS).** Gray a tab whose section is switched off. Combat Trail's tabs
   with a leading switch (Combat Sequence > General, Race mode > General) already dim their rows.

## C. Whole-module adoption

None: every major in the payload that Combat Trail's features need is already looked up (3e).
