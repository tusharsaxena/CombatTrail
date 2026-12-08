# 05 Summary

**Combat Trail: LibKa0s v1.124.1 -> v1.129.0**, test kit revision 68 -> 72, on
`feat/2026-12-08-collection-sweep`, item `RV-CombatTrail` of Ka0sAddonsCommonTasks
`docs/2026-12-08-COLLECTION_SWEEP/` (M6). Tag `v1.129.0`, commit
`1e8cca1116748ae4ace9700e4b81724cdaca6628`. The base comes from the provenance line, and the payload
matched v1.124.1 before the copy. No span bundle was owed (3h: every vendored tag since 2026-11-13 is
recorded) and no base correction was owed. The per-file minor table is in `01_DELTA.md`. The re-vendor
also settles `CT-21`, the vendored copy lagging the collection, which M5 deferred to this item.

## What landed in the copy commit (`10c6dcf`)

- Both payloads whole from the tag. The content diff against the extract was empty before the prune, and
  nothing was `Only in` the addon, so no file was deleted. `tools/prune-icons.lua` kept the 28 declared
  icons (31 files) and removed 5811 files; it kept the 8 declared voice packs (362 files) and removed none.
- New library files: Recipes, RecipesForever, GatherNodes, Export, ExportWindow and IconBrowserLease. New
  kit files: `flush_notes.lua` and `mock_recipes.lua`.
- `CLAUDE.md`: the provenance line and the archive sentence move to v1.129.0 (`1e8cca11`). The icon and
  sound declarations are kept. The README credits are unchanged: the same two icon sets ship.
- No contract blocker (3g), no 3j blocker and no dead stub mirror. No suite pins a library minor or kit
  71, and the load lists come from `LibKa0s.xml`, so no hand-typed file list needed extending.

## Delivered for free (class A)

The call-out preview's sample line and the Skin tab's skin note each gain an 8 px gap (CalloutSettings
minor 7, OptionsAppearance minor 8), now smoke row SM-CT-S17; the new-best toast's number readers ask
about a secret first (Toast minor 5); the kit's `M.__fire` allocates less.

## Adopted

- **`O.SkinNoticeArm`** (mandated, LIB-PCS-25), `12c32be`: the skin notice's combat retry is the
  library's, on the addon's AceTimer, canceled by the stand-down. The hand-rolled `NOTICE_RETRY` block is
  gone.
- **`O.TextRow{ gapBelow }`** (mandated, LibKa0s#127), `d39856f`: the nine notes issue-LK-127 lists keep
  the row gap above what follows them. New suite `tests/test_flush_notes.lua`; smoke SM-CT-S16.
- **Sim `panel.onShown`** (lead, LIB-ABT-13), `26c09bf`: the step window's shown edge repaints the
  settings through the descriptor. The `ShowPanel` / `HidePanel` wrappers and the frame hooked by its
  global name are gone.
- **`Skin.Escape`** (review fix, LIB-TC-35), the commit after `5a92973` ("RV-CombatTrail: fix the Skin.Escape
  decline"):
  `NS.SkinEscape(name, text)` (`core/SkinSetup.lua`) answers the facade's `S.Escape(token, text)` when
  it has one and keeps its own body, now the library's wrapped shape and clamp, as the library-absent
  stub. The row menu's Delete (`modules/Results.lua`) and a fight group header's count
  (`modules/Results_Table.lua`) pass their text through it instead of building
  `prefix .. text .. "|r"`. The strings on screen are the same bytes on Ka0s Default; a token the skin
  leaves alone now answers the bare text, with no stray `|r`. New suite `tests/test_skin_escape.lua`
  (five cases), red on the source before the change.

## Declined

Thirteen candidates, each a row in Ka0sAddonsCommonTasks
`docs/2026-12-08-COLLECTION_SWEEP/plan-data/declines/CombatTrail.md` (owner ruling: no GitHub issue):
`isPerfHeld`, `panel.close`, `unchangedSuffix`, `PixelStop` and `Footer{ pixelStopAt }`,
`place.width`, `Section{ gapAbove }`, function tooltips, `CreateMediaPicker`, the IconBrowser
`fileIdOnly` and picker seam, the WidgetsHeader rest tint, kit `__hooks` / `__fireHooks`, and the Export
and Recipes majors. Reasons are in `03_DECISIONS.md`.

**Correction (review RV-CombatTrail-skinescape).** `Skin.Escape` was first declined as "no hand-rolled
escape (no `SkinEscape`)", backed by a grep said to come back empty. It does not: `core/SkinSetup.lua:319`
defined `NS.SkinEscape`, the body the library member was written to replace, with two call sites. The
review rejected the decline; the candidate was adopted (above) and its register row deleted.

## Observed, not acted on

While writing `tests/test_flush_notes.lua`, `T.flushNotes` reported the library's own `O.IdList` empty
line ("No item is hidden.", and the like) as flush on the SimpleGroup the list draws next. That widget is
the library's, so the suite allows those lines by name and this addon changes nothing. It is reported
here for the library owner, not filed.

Nothing was skipped or left unreached.

## Gates

| Commit | luacheck | Retail | Forever | Seeds |
|---|---|---|---|---|
| `10c6dcf` re-vendor | 0/0, 225 files | 1917 passed, 1 skipped | 1907 passed, 1 skipped | 37 passed |
| `12c32be` SkinNoticeArm | 0/0, 225 files | 1919 passed, 1 skipped | 1909 passed, 1 skipped | 37 passed |
| `d39856f` gapBelow | 0/0, 226 files | 1922 passed, 1 skipped | 1912 passed, 1 skipped | 37 passed |
| `26c09bf` onShown | 0/0, 226 files | 1924 passed, 1 skipped | 1914 passed, 1 skipped | 37 passed |
| Skin.Escape (review fix) | 0/0, 227 files | 1929 passed, 1 skipped | 1919 passed, 1 skipped | 37 passed |

Every run was through `~/.claude/dev-copilot/bin/ka0s-bounded`, with 0 failed. The kit's
`test_layout_cap` held every file under the 1500-line cap.
