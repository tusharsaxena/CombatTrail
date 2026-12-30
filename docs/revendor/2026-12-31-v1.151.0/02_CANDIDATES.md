# Candidates: LibKa0s v1.150.0 -> v1.151.0

Read from the library's `CHANGELOG.md` block v1.151.0 and its Options and Widgets API documents.

## Delivered by the copy alone

Nothing a player sees. The save box reaches a settings page through its text rows, and this addon has none.

## Candidates

The release's one new surface is the save box (`W.SaveBox`, `O.SaveBox`). The owner approved it for the collection, so
it was not asked. This addon has three boxes a player types in, and none of them is one:

| Box | Where | Why it stays |
|---|---|---|
| The fight note | `modules/Results.lua:1079` | A popup with its own button |
| The Whisper popup's name | `modules/Share.lua:275` | A popup with its own Send button; it stores nothing |
| The custom race length | `modules/RaceWindow_States.lua:512` | A pick for the next race, not stored text |

The first and the third are named under *Left alone* in Ka0sAddonsCommonTasks
`docs/2026-12-31-SAVE_BOXES/00_SPEC.md`.
