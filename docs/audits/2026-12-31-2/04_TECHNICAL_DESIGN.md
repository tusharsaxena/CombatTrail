# 04: Technical design, Ka0s Combat Trail

Audited on 2026-12-31 against the Ka0s WoW Addon Standard **v2.154.0** (sibling checkout `../WowAddonStandards` at `e0d5927ba4b214e60a2c6542a2f2ed0e1246ba60`). Each entry is keyed to its row in `02_DEVIATIONS.md`. Nothing here changes a stored setting or needs a migration.

## CT-26

**Before.** *Frame by name* and *Label text* on the Lanes page are dropdowns with nothing in them, and opening their tab
prints a line meant for the author in chat.

**After.** Both are the game's own text box: type, then Enter or Okay saves. The chat line is gone. Labels, tooltips,
defaults, gray-outs and stored values stay.

**How.** `dialogControl = "EditBox"` on the two rows in `settings/Lanes.lua`. The full design is D-1 of
`docs/settings/2026-12-31-2/03_PROPOSAL.md`, test and smoke row included. It is not a save box: a settings page keeps the
game's own box.

## CT-25

Unchanged from `docs/audits/2026-12-31/04_TECHNICAL_DESIGN.md`, *CT-25*: split `Normalize` and `Compute` into slices, run
them on one LibKa0s-Stepper-1.0 stepper behind `W.LoadingState`, lay out once at the end, and cancel on a new filter, a
new fight, a hidden tab and the stand-down. Pin the figures of the one-pass result in a case first.
`modules/Results_Insights.lua` is at 1173 lines, so there is room under the cap.

## CT-24

Unchanged from `docs/audits/2026-12-31/04_TECHNICAL_DESIGN.md`, *CT-24*: `tests/test_locale.lua` reads the enUS files
named by the TOC and fails on a repeated, missing or unread key and on an unsafe character; then the four repeats and
five unread keys go, and the two TOC lines get their notes.
