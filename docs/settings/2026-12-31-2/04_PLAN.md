Status: closed
Lenses: coverage, layout, words

# Settings review 2026-12-31, second follow-up: plan

## Rulings

The owner answered "yes, as recommended" on 2026-12-31. The answer is kept in `docs/pre-release-checklist/attempt.json`.

| Decision | Question id | Recommended | Ruling | Date |
|---|---|---|---|---|
| D-1 | `SETTINGS:gap:settings/Lanes.lua:text-rows` | fix | fix, as recommended | 2026-12-31 |

## Final layout

No row moves and no tab changes. The two rows keep their places on *Size and position* and *Ticks and labels*, on both lanes.

## Claude's calls

- Both text rows are one question: they are the same slip with one fix.
- *Label text* stands with *Frame by name* as a decision for the settings step, not a defect handed to the review, because
  options-ui-§36 names the control a text row uses.
- The custom length box of the Race window is not raised: it stores nothing, so it is no save box.
- A second test reads every settings page's drawn text rows, so the next one that names neither its choices nor its control fails.

## Ledger

The *Commit* column gives the start of the commit's subject.

| Decision | Findings | Ruling | Files | Test | Smoke row | Status | Commit |
|---|---|---|---|---|---|---|---|
| D-1 | SR-1 | fix | `settings/Lanes.lua` | `test_lanes_page`, two cases | SM-CT-S30 | done | SET-5 |
