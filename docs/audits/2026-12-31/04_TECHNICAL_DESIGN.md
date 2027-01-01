# 04: Technical design, Ka0s Combat Trail

Audited on 2026-12-31 against the Ka0s WoW Addon Standard **v2.153.1** (sibling checkout `../WowAddonStandards` at `2a41941c8c3a2b9353ee26bb52b428234448a5c8`). Each entry is keyed to its row in `02_DEVIATIONS.md`. Nothing here changes a stored setting or needs a migration.

## CT-25

**Before.** Changing an Insights filter works out every figure in the frame of the click. With 1000 stored fights the game can stop for about 40 to 90 ms.

**After.** The filter shows its new value at once and the tab keeps its last figures under a small loading sign, until the new ones are ready a moment later. The figures themselves do not change.

**How.** `View:Refresh` runs `Data().Normalize` and `Data().Compute` one after the other, each a pass over the
fights. Split both into a start, a step over a slice of fights and a finish, and drive them with one
LibKa0s-Stepper-1.0 stepper, the way `modules/Retention.lua` counts the store's size. Keep the filter's own redraw in
the click's frame, show `W.LoadingState` over the sections, and lay out once in `onDone`. A new filter change, a new
fight or a hidden tab cancels the run under way and `statsKey` still decides whether one is owed. The picked board
tab's own `Compute` (`modules/Results_Insights.lua:518`) goes the same way. `Results.Suspend` cancels the stepper. With no Stepper
the pass runs in one frame, as now. The figures must equal the one-pass result; pin that with a case first.

In `tests/perf.lua`, make `insightsFilter` measure the click's own frame, add it at 1000 fights, and add a
`B:stepped` check for the pass. Rewrite the open item in `docs/performance.md`, and add a smoke row for the loading
sign.

**If the owner prefers to leave it:** a row in `## Documented deviations` naming the tab, the figure and why, as
performance-§13 asks for a wider budget.

## CT-24

**Before.** No test reads the locale files. Two keys sit in two files, two are written twice in one file, and five are read by nothing.

**After.** Every key sits in one place and is read by something, and a test keeps it so. No word on screen changes.

**How.** Add `tests/test_locale.lua` to the suite list. It takes the enUS files from the TOC in order and reads
their text, and fails on:

- a key defined twice, in two files or in one (CT-24a);
- a key read in `core`, `modules` or `settings` that no file defines, read raw so the fallback cannot answer;
- a key nothing reads (CT-24b). Labels read through a table field (`L[spec.label]`, `L[c.label]`, `L[def.title]`)
  count as read when their text is a string literal anywhere in the addon's files, escapes decoded.

The same suite runs every enUS value through `T.assertGlyphSafe` (CT-24c).

Then clean up. Drop `Icons` and `Ticks` from `locales/enUS_Lanes.lua`: `modules/Results_TimelineMarks.lua` reads them
first in load order, so they stay in `enUS.lua`. Drop the second `Single target` and `%+.1f%% vs best`. Drop the five
unread keys. Give the two topic lines in `CombatTrail.toc` their `LOAD-BEARING` notes (CT-24d).
