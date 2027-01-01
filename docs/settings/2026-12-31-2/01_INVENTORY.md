# Settings review 2026-12-31, second follow-up: inventory

Run by `/dev-copilot:wow-pre-release` because the code changed after the last inventory, and because the standard's section on
settings pages has a new part. The rows were read again in full on both clients. The elements were read again where a changed
file could affect them.

- **Addon:** 2.2.0, branch `feat/2026-12-30-pre-release`, read at `eb2a00d`
- **Standard:** v2.154.0
- **Library:** LibKa0s v1.152.0, as vendored under `libs/LibKa0s/`
- **Clients:** Retail and WoW Forever
- **Follows:** `docs/settings/2026-12-31/`, read at `1d07c2f` and committed as `0bb769d`, which follows `docs/settings/2026-12-30/`. Every
  row, tab and element stands as those two list it
- **Asked for by players:** 3 open GitHub issues (#1, #8, #14), the same as on 2026-12-30; none asks for a setting

## What changed since

| Change | Commit | Does it touch the panel? |
|---|---|---|
| LibKa0s v1.152.0: a settings page keeps the game's own text box | `b2ae096` | No. The addon's hook for unsaved settings text is gone, and no row used it |
| Sample data for test mode, and `/ct test merged` | `c1ff2bc` | No. The word picks another sample for the *Test mode* row; it stores nothing and is no setting |
| The Race window's sample title finds its text | `c1ff2bc` | No. It closes a side finding of the last bundle |
| Seven unused names removed | `44ffa55` to `eb2a00d` | No |
| Seed lists re-validated for WoW Forever | `f00d701` | No. The starting lists changed, not the rows that edit them |

The standard's change is options-ui-§36, *A settings page has no save box*. Nothing else in that section changed.

## Rows read again

Every schema row was loaded as each client, at `eb2a00d` and at `0bb769d`, and compared: page, tab, section, path, type, label,
tooltip, default, range, choices and gray-outs. **No row differs on either client.**

| | Retail | WoW Forever |
|---|---|---|
| Schema rows | 422 | 355 |
| Drawn rows, both lanes counted | 368 | 341 |
| Labels over 40 characters | 0 | 0 |
| Numbers with no range | 0 | 0 |
| Rows this addon words itself with no default sentence | 0 | 0 |

Text rows, for options-ui-§36: two a lane, *Frame by name* (`lanes.<lane>.anchor.frameName`, `settings/Lanes.lua:251`) and
*Label text* (`lanes.<lane>.labelText`, `settings/Lanes.lua:369`). They are the only drawn text rows with neither a list of
choices nor a control named. The library's row maker draws such a row as a dropdown, so neither is a text box. Both were
drawn on the Lanes page under each client profile, and both came out as a dropdown with nothing in it. The earlier two
inventories give their type as text and missed this. No settings file builds a text box of its own.

## Density

Counted again from the rows: the same as in the last bundle. The fullest section is *Clock font*, *Figures font* or *Row font*
with 9 rows, and the most sections on a tab is 5. The limits are 12 and 6.

## The register

All 35 rows of *Fixed by design* in `docs/settings-panel.md` still name the right line and value. No *Re-open when* has come
true.

## Baseline

At `eb2a00d`:

| Run | Result |
|---|---|
| Retail, `lua tests/run.lua --jobs 4` | 2141 passed, 0 failed, 1 skipped |
| WoW Forever, the same | 2131 passed, 0 failed, 1 skipped |
| Bounded `luacheck .` | 0 / 0 in 238 files |
