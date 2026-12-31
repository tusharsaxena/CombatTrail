# Settings review 2026-12-31, third follow-up: findings

The follow-up to `docs/settings/2026-12-31-2/`.

## Coverage now

One new value is fixed and not yet on the register. Everything else a player sees or meets is covered, on both clients.

## Missing (SC)

| Id | Priority | What | Where | Rule | Recommended |
|---|---|---|---|---|---|
| SC-1 | P3 | How far the last Insights figures dim while new ones are worked out: 35%. It shows only from 100 stored fights on, for the moment the loading sign is up. | `modules/Results_Insights.lua:59` | options-ui-§25, §27 | a *Fixed by design* row |

## Misplaced (SL)

None.

## Badly worded (SR)

None. SR-1 of the last bundle is fixed: both text rows draw the game's own text box, Enter saves, and nothing prints in chat
(options-ui-§36).

## Side findings

Carried from the last bundle, none new and none changed here:

- *Show DPS HUD in combat* off is the same as *Show the HUD: Only when you open it*, except for races.
- `defaults/Profile.lua` and some comments still speak of the retired global font scale.
- The clock is drawn about one and a half times its *Font size*. Its tooltip says so.

## Upstream items

The four of 2026-12-30 stand, and none is asked again.

## Carried forward

SC-1, to the next settings review.
