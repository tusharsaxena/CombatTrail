Delta: LibKa0s v1.134.0 -> v1.135.0

# 01 Delta

Combat Trail, branch `feat/2026-12-16-owner-feedback-r8b`, item R8B-RV1 of Ka0sAddonsCommonTasks
`docs/2026-12-15-OWNER_FEEDBACK_ROUND8/` (round 8b). The run is unattended: this is
`/dev-copilot:wow-revendor-libka0s` (dev-copilot 2.31.2) with no owner interview, and the run's grip
brief (`plan-data/grip-brief.md`) pre-decides the adoption. The tag was read only through
`git -C ../LibKa0s archive v1.135.0 LibKa0s testkit tools`.

## Base and tag

- The provenance line before the copy named `v1.134.0`; the last payload commit,
  `git log -1 --format=%H -- libs/LibKa0s tests/_kit`, is `2790703` (`FF-1: re-vendor LibKa0s
  v1.134.0, standard v2.133.0`). The two agree.
- New tag: `v1.135.0`, `git -C ../LibKa0s rev-parse v1.135.0^{commit}` =
  `ec4c6d035fb527e7bc1d7d2a5beb4fa9e488fb65`, a **local** tag (not yet on GitHub).
- `git -C ../LibKa0s log --oneline v1.134.0..v1.135.0`: R8B-LK1 (`c6f27cd2`), R8B-LK2 (`07386942`,
  `ec4c6d03`), plus the v1.134.0 merge.
- `git -C ../LibKa0s diff --stat v1.134.0 v1.135.0 -- LibKa0s testkit`: 4 files, 103 insertions and
  41 deletions. The kit is unchanged (revision 76).

Step 0 pre-flight: the newest single-tag bundle, `2026-12-15-v1.134.0`, states base `v1.133.0`, which
the provenance line at its re-vendor's parent named. No base correction is owed.

## Minors

| File | Old | New |
|---|---|---|
| `Core.lua` | 21 | 22 (`MakeResizable`'s `opts.isLocked`, `grip:Sync()`, `grip:IsLocked()`, `SyncResizeGrips([owner])`) |
| `Widgets.lua` | 32 | 33 (`Footer`'s right inset follows its `opts.resize` grip's shown state) |
| `WidgetsHeader.lua` | `HEADER_MINOR` 6 | 7 (`Fold` with no `gripShown` keeps a locked Core 22 grip hidden on expand, `grip.__folded`; the marker's `m.font` wins when given, LibKa0s#143) |
| `OptionsComposeMaster.lua` | `MASTER_MINOR` 3 | 4 (*Lock frame*'s plain tooltip: "Stop the frame being dragged or resized.") |

No payload file added or removed, no major new, no `NEEDS_*` floor raised, kit revision 76 both sides.

## Both diffs

Before the copy `diff -rq` listed exactly the four files above (plus the icon and sound files the
addon's earlier prune removed). After the copy, before the prune, both directions were empty for
both payloads.

## Blockers (3g)

- **Re-pins.** No host suite pins `Core` 21, `Widgets` 32, `WidgetsHeader` 6, `OptionsComposeMaster` 3
  or the old *Lock frame* sentence (`grep` over `tests/*.lua` outside `_kit`). None owed.
- **CoreSetup stub.** `core/CoreSetup.lua`'s no-library fallback stubs `NS` members, not the Core
  library table, and no suite answers `Kit.assertSurfaceParity` against Core, so `SyncResizeGrips` is
  owed nowhere. The grip sync goes through `grip:Sync()` (feature-detected) in `modules/Sizing.lua`,
  and the fallback's `NS.MakeResizable` answers nil, so a degraded install has no grip to sync.
- **Contract change under a stable signature.** `Footer`'s inset now follows `foot.grip` only when the
  footer built the grip; this addon builds its grips on the window through `modules/Sizing.lua`, so
  nothing moves until R8B-GRIP wires the footers to their grips. The marker font change touches no
  host here: `NS.FoldMarker` passes no `font`.

## Icons and sounds

The declaration is unchanged (30 names). The tag's `tools/prune-icons.lua` kept 33 icon files and
removed 5809, and kept the 362 sound files (8 voice packs). No credit line changed.
