# 05 Summary

**Combat Trail: LibKa0s v1.113.0 -> v1.124.0**, test kit revision 60 -> 68, on
`feat/2026-12-01-revendor-libka0s-v1-124`, item `RV124-CT`. Tag `v1.124.0`, commit
`d77d485868032116922d67f107cc4482fa8e2c9e`. The base comes from the provenance line. A span bundle was
owed and was written, `2026-12-01-v1.109.0-v1.113.0/`. No base correction was owed.

The run's milestone M2 adds `02_CANDIDATES.md`, `03_DECISIONS.md` and `04_EXECUTION_PLAN.md` to this
bundle, and it adds to this summary too. The owner decided the adoptions upfront for the whole run
(Ka0sAddonsCommonTasks `docs/2026-12-01-REVENDOR_LIBKA0S_V1_124/00_PLAN.md`), so no interview was held here.

## What landed in the copy commit

- Both payloads whole from the tag. Content diffs against the extract were empty before the prune, and
  nothing was `Only in` the addon. `tools/prune-icons.lua` kept the 28 declared icons (31 files) and
  removed 5811 files. It kept the 8 declared voice packs (362 files) and removed none.
- New library files: TooltipBlock, ForeverDB, Verdict (eleven files), Feed (six files), WidgetsDragPlace
  and OptionsIconChooser. New kit files: `toc_paths.lua`, `test_toc_paths.lua` and `mock_foreverdb.lua`.
- `CLAUDE.md`: the provenance line and the archive sentence move to v1.124.0 (`d77d4858`). The icon and
  sound declarations are unchanged. The README credits are unchanged because the same icon sets ship.

## Blockers fixed in the same commit

- `tests/run.lua` declares the kit suite `{ name = "test_toc_paths", dir = "tests/_kit/" }`, which kit
  revision 68's inventory requires.

Nothing else was owed. No test pins a library minor exactly. `LIB_FILES` comes from `LibKa0s.xml`, so it
needs no edit. No surface-parity test or stub enumerates the Options instance's `O.IconChooser*` members.
Every TOC comment path resolves.
