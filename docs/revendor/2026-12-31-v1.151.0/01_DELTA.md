Delta: LibKa0s v1.150.0 -> v1.151.0

Step `libka0s` of the pre-release chain, 2026-12-31. The tag is local to `../LibKa0s` (`ac03634a`) and not pushed yet.

## Base

`grep -n '[Bb]undles' CLAUDE.md` named v1.150.0, and so did the line at the last commit that touched either payload
(`git log -1 -- libs/LibKa0s tests/_kit` is `825d71b`). The newest bundle (`2026-12-30-v1.150.0`) states base v1.149.0,
and `825d71b^` carried v1.149.0, so no correction is owed.

Every tag this addon vendored since the store's first bundle is recorded, so no span bundle is owed.

## Payload before the copy

`git -C ../LibKa0s archive v1.150.0 LibKa0s testkit tools`, then `diff -rq` against `libs/LibKa0s/` and `tests/_kit/`:
only the undeclared icons and sounds and the ten Forever files are missing here. Nothing had forked.

## What moved

`diff -rq` of the two tags' `LibKa0s/` and `testkit/`:

| File | Old | New |
|---|---|---|
| `LibKa0s/Options.lua` | minor 43 | minor 44 |
| `LibKa0s/OptionsWidgets.lua` | minor 49 | minor 50 |
| `LibKa0s/OptionsSaveBox.lua` | | minor 1, new |
| `LibKa0s/WidgetsSaveBox.lua` | | minor 1, new |
| `LibKa0s/LibKa0s.xml` | | loads the two new files |

`testkit/` is identical at both tags, kit revision 84. `LibKa0sForever.xml` is identical.

## Contract changes under the majors this addon looks up

This addon looks up both majors that moved: Options (`settings/OptionsSetup.lua:13`) and Widgets
(`core/WidgetsSetup.lua:24`). Read from `docs/api/Options/` and `docs/api/Widgets/`, the v1.150.0 and v1.151.0 documents.

- **Every `dialogControl = "EditBox"` row is now a save box.** `grep -rn dialogControl settings core modules` finds
  only the `Ka0sMedia_*` pickers, so no row here changes.
- **`O.RestoreDefaults` and `O.RestoreAllDefaults` forget unsaved text.** Nothing to forget here.
- **The host owes `O.DropSaveDrafts()`** in its profile changed, copied and reset handler. Done in this commit.
- **A stand-in held to the surface owes the new members.** Done in this commit.
- **A suite pinning Options 43 or OptionsWidgets 49, or a harness loading library files by name:** none here.

## Blockers

None beyond the two items owed above, each with one right fix.

## Declarations

- **Icons and sounds:** kept. No addon code changed since the last re-vendor (`825d71b`). The save box draws `confirm`,
  which is already declared.
- **Forever:** `no.` kept. No addon code reads a Forever-only member. `CombatTrail.toc:29` lists `LibKa0s.xml` alone.
