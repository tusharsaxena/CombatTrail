# Settings review 2026-12-31, third follow-up: the proposal

The target panel is the panel as built. No row is added, moved or re-worded.

## Decisions

None is asked in this release. SC-1 is a small leftover no player is likely to notice, so it waits for the next review.

## Fixed by design

The draft for SC-1, not written to the register until the owner rules it:

| Element | Where | Fixed value | Why | Re-open when | Ruled |
|---|---|---|---|---|---|
| Results window: How far the last Insights figures dim while new ones are worked out | `modules/Results_Insights.lua:59` | 35% | Dim enough for the loading sign to read over them; it lasts a moment. | A player asks for it, or the sign is hard to read. | pending |

## Standards check

The panel meets options-ui-§36 with D-1 of the last bundle built. Nothing else in the checks of 2026-12-30 changes.
