# Settings review 2026-12-31, third follow-up: inventory

Run by `/dev-copilot:wow-pre-release` because the code changed after the last inventory. The rows were read again in full on
both clients. The elements were read again where a changed file could affect them.

- **Addon:** 2.2.0, branch `feat/2026-12-30-pre-release`, read at `35fb6b3`
- **Standard:** v2.154.0
- **Library:** LibKa0s v1.152.0, as vendored under `libs/LibKa0s/`
- **Clients:** Retail and WoW Forever
- **Follows:** `docs/settings/2026-12-31-2/`, read at `eb2a00d`. Every row, tab and element stands as that bundle and the two
  before it list it
- **Asked for by players:** 3 open GitHub issues (#1, #8, #14), the same as before; none asks for a setting

## What changed since

| Change | Commit | Does it touch the panel? |
|---|---|---|
| *Label text* and *Frame by name* are text boxes | `35fb6b3` | Yes: the ruling on D-1 of the last bundle |
| The debug log says more | after `eb2a00d` | No. Log lines only, shown in the debug console |
| Insights works a long history's figures out in steps | `5a3831b` | No. It draws one new thing, below |
| Repeated and unread words removed from the locale files | `e535dd9` | No. No row's words changed |

## Rows read again

Every schema row was loaded as each client, at `35fb6b3` and at `eb2a00d`, and compared: page, tab, section, path, type,
label, tooltip, default, range, choices, control and gray-outs. **Four rows differ on each client**, and only in their control:
*Frame by name* and *Label text*, on both lanes, are now a text box.

| | Retail | WoW Forever |
|---|---|---|
| Schema rows | 422 | 355 |
| Drawn rows, both lanes counted | 368 | 341 |
| Labels over 40 characters | 0 | 0 |
| Drawn text rows with neither choices nor a control named | 0 | 0 |

## Elements read again

| Element | Where | Value | Kind | Mark |
|---|---|---|---|---|
| Insights: the loading sign over a long history | `core/WidgetsSetup.lua:59` | the library's line, its muted text | look | `T:` the library's muted text |
| Insights: how far the last figures dim under it | `modules/Results_Insights.lua:59` | 35% | look | none, see SC-1 |
| Insights: stored fights from which it works in steps | `modules/Results_Insights.lua:58` | 100 | performance | `n/a`: it changes when the work is done, not what is shown |

## Density

No row was added or moved, so the counts of the last bundle stand: at most 9 rows in a section and 5 sections on a tab. The
limits are 12 and 6.

## The register

All 35 rows of *Fixed by design* in `docs/settings-panel.md` still name the right line and value. No *Re-open when* has come
true.

## Baseline

At `35fb6b3`:

| Run | Result |
|---|---|
| Retail, serial and with 4 jobs | 2182 passed, 0 failed, 1 skipped |
| WoW Forever, the same | 2171 passed, 0 failed, 1 skipped |
| Bounded `luacheck .` | 0 / 0 in 240 files |
| Seed tool tests | 37 passed |
