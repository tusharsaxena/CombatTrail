# Settings review 2026-12-31, second follow-up: findings

The follow-up to `docs/settings/2026-12-31/`.

## Coverage now

The changed files draw and decide nothing new that a player could want to set. No missing setting (SC) and no misplaced row
(SL).

## Badly worded (SR)

One, and it is about what the row is, not its words.

| Id | Tab | Severity | What is wrong | Rule | Decision |
|---|---|---|---|---|---|
| SR-1 | Lanes > Size and position, and Lanes > Ticks and labels | Medium | *Frame by name* (`settings/Lanes.lua:251`) and *Label text* (`settings/Lanes.lua:369`) ask for typed text and draw a dropdown with nothing in it (`libs/LibKa0s/OptionsWidgets.lua:1041`). Nothing can be typed or picked there. Opening the tab also prints a line meant for the author in chat: "settings row 'lanes.player.labelText' is a string with no values and no dialogControl; it renders as an empty dropdown". Both lanes, both clients, and the released 2.2.0. `/ct set` still works. | options-ui-§36 | D-1 |

*Frame by name* shows only while *Anchor* is Unit frame. *Label text* always shows.

## Side findings

For `/dev-copilot:review`, not changed here:

- *Show DPS HUD in combat* off is the same as *Show the HUD: Only when you open it*, except for races. Carried from S-4 of
  the 2026-12-09 rework; still open.
- `defaults/Profile.lua` and some comments still speak of the retired global font scale. Carried from 2026-12-30.
- The clock is drawn about one and a half times its *Font size*. Its tooltip says so. Carried from 2026-12-30.

Closed since the last bundle: the Race window's sample title finds its text again (`locales/enUS_Race.lua:450`).

## Upstream items

The four of 2026-12-30 stand, and none is asked again. LibKa0s v1.152.0 changed none of them.

## Carried forward

No decision was left open. Every ruling of 2026-12-30 stands as built.
