# Settings review 2026-12-31, second follow-up: the proposal

The target panel is the one of `docs/settings/2026-12-30/03_PROPOSAL.md`, as built, with two rows a lane drawn as text boxes.
No row moves, no tab changes and no stored path changes.

## Decisions

### D-1. The lanes' two text rows draw a text box

- **Question id:** `SETTINGS:gap:settings/Lanes.lua:text-rows`
- **Findings:** SR-1
- **Recommended:** fix

| Row | Now | Then |
|---|---|---|
| *Frame by name*, on Size and position | an empty dropdown and a line in chat | the game's own text box; Enter or Okay saves |
| *Label text*, on Ticks and labels | the same | the same |

- **Change:** `dialogControl = "EditBox"` on the two rows in `settings/Lanes.lua`. Labels, tooltips, defaults and gray-outs
  stay. A stored value stays, because the path does not move.
- **Not a save box:** a settings page keeps the game's own box (options-ui-§36, the owner's ruling of 2026-12-31).
- **Test:** `test_lanes_page`: both rows draw an EditBox on each lane, Enter stores the text, and opening the tabs prints
  nothing. It fails today.
- **Smoke:** a new row: type a name in *Label text* and press Enter, and the lane's label changes at once; empty it, and the
  label is You again. With *Anchor* on Unit frame, *Frame by name* takes a frame's name.
- **Clients:** both.

## Standards check

With D-1 built, the panel meets options-ui-§36. Nothing else in the checks of 2026-12-30 changes.

## Fixed by design

No new row. The register is `docs/settings-panel.md`, *Fixed by design*.
