Delta: LibKa0s v1.138.0 -> v1.139.0

# 01 Delta

Written before the copy, in run `feat/2026-12-22-ir-followups`, item `FU-RV-CombatTrail`
(Ka0sAddonsCommonTasks `docs/2026-12-22-IR_FOLLOWUPS/03_SPEC.md` section 2, `04_EXECUTION_PLAN.md` M2). The
new tag is the local tag v1.139.0, `git -C ../LibKa0s rev-parse v1.139.0^{commit}` =
`d4f231622e6c4f66cb8ba96d8c0ac70913d048bb`.

## Base (3a, 3b)

- `grep -n '[Bb]undles' CLAUDE.md` -> `Bundles [LibKa0s](...) v1.138.0 (MIT).`
- `git log -1 --format=%H -- libs/LibKa0s tests/_kit` = `fb3086b` (IR-RV-CombatTrail); its CLAUDE.md names
  v1.138.0. They agree.
- `diff -rq --strip-trailing-cr` of `git -C ../LibKa0s archive v1.138.0 LibKa0s testkit` against both
  payloads: the kit matches; the library differs only by the pruned `media/icons`, `media/sounds` and the
  seven `LibKa0s forever: no.` files. The minors are v1.138.0's.
- Step 0 for this addon: newest single-tag bundle `2026-12-22-v1.138.0` states base v1.137.0; the
  provenance before re-vendor commit `fb3086b` was v1.137.0. ok. No base correction owed.
- 3h: every tag vendored since the store's horizon has a bundle. No span bundle owed.
- Range: `git -C ../LibKa0s log --oneline v1.138.0..v1.139.0` = 9 commits;
  `git diff --stat v1.138.0 v1.139.0 -- LibKa0s testkit` = 9 files, +2153 / -186, all under `LibKa0s/`.

## Per-file minors (3c), only the files that moved

| File | old | new |
|---|---|---|
| ExportChat.lua | (new) | 1 |
| ExportWindow.lua | 3 | 4 |
| OptionsTabbed.lua | 5 | 6 |
| TooltipBlock.lua | 4 | 5 |
| TooltipBlockRoles.lua | 1 | 2 |
| WidgetsReorder.lua | 8 | 9 |
| WidgetsReorderPool.lua | 1 | 2 |
| WidgetsVirtualBand.lua | 1 | 2 |

`LibKa0s.xml` gains `ExportChat.lua` after `ExportWindow.lua`. No file is behind the tag in a way the
copy does not fix; no cross-major skew; no new major and no `NEEDS_*` floor rises.

## Diffs (3d)

Content diff against the v1.139.0 extract before the copy: the eight files above and `LibKa0s.xml`
differ or are new; the undeclared icons and sounds and the seven Forever files are only in the extract
(the declarations working). Nothing is only in the addon: no upstream removal to delete.

## Kit revision (3f)

`grep -n 'Kit.VERSION'`: addon 81, tag 81. The kit did not move in this range; both payloads are still
copied whole in one commit (the pairing rule).

## Consumption map (3e)

`grep -rhoE 'LibStub\("LibKa0s-[A-Za-z]+-1\.0", true\)' core modules settings defaults locales`: Bus,
Callout, Charts, Compat, Core, DebugLog, Env, Launcher, Lifecycle, Media, Options, Perf, Pool, Schema,
Sim, Skin, Slash, Stepper, Toast, Tooltip, Widgets. Not consumed: Export, TooltipBlock, ForeverDB,
Recipes.

## Contract delta (3g)

Majors that moved and that this addon consumes: Options (OptionsTabbed 6) and Widgets (WidgetsReorder
9, WidgetsReorderPool 2, WidgetsVirtualBand 2). From the tag's `CHANGELOG.md` v1.139.0 block, *What a
consumer owes*:

- OptionsTabbed 6: `O.KeepOwn` and `O.KeepDefer`, opt-in; "A host that calls neither sees minor 5
  exactly." A degraded stub checked by `Kit.assertSurfaceParity` would add both; this addon's parity
  suite (`tests/test_surface_parity.lua`) checks lifecycle, bus and Callout only, not the Options
  instance. Its tabbed pages (`settings/OptionsSetup.lua:89` `NS.RegisterTabbedPage`) call neither.
- WidgetsReorder 9 / WidgetsReorderPool 2 / WidgetsVirtualBand 2: opt-in options, no member moves; the
  addon uses none of the three surfaces.
- A suite pinning any moved minor or `MODULES` set re-pins: `grep -rn "MODULES\|_MINOR" tests` outside
  `_kit` finds no such pin.

`grep -rn '__Attach'` outside libs: none. **Blockers:** none.

## Forever declaration

`LibKa0s forever: no.` kept: the copy is pruned of `LibKa0sForever.xml` and the six files it lists; the
TOC lists only `libs\LibKa0s\LibKa0s.xml`.

## Icon declaration (3i) and whole-folder icon tests (3j)

`LibKa0s icons:` and `LibKa0s sounds:` kept unchanged (no new catalog name is drawn). `grep -rn
"media/icons" tests`: `tests/test_hud_race_button.lua:264` and `tests/test_log_window.lua:94` open
declared names only; nothing to narrow. `__releaseChrome` mirrors: none.
