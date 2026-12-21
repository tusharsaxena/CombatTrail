# 05 Summary

- **Tag:** LibKa0s v1.137.0 -> v1.138.0 (`7ad5fbc`), base from the provenance line; kit revision 78 -> 81.
  Per-file minors in `01_DELTA.md`. No span bundle owed, no base correction.
- **Delivered free (A):** header title bounding (#140), `S.IconBorder` at 0.08, Options kept bodies
  (#160), kit revisions 79-81.
- **Contract blockers:** none before the copy. The gate turned two offline perf ceilings red, fixed in
  the re-vendor commit: `resultsTabInsights` (6,242 -> 6,466 bytes, over 6,400) and `resultsFold`
  (2,832 -> 5,544 bytes, 20 -> 26 calls, over 4,000 / 21). Cause: the library now re-lays a header title
  when its bar is resized (SkinPaintTitle minor 1), and the fold resizes the window. Re-pinned in
  `tests/perf.lua` to 7,500 bytes / 59 calls and 6,600 bytes / 27 calls, with the reason beside them.
- **Declarations:** `LibKa0s icons:` and `LibKa0s sounds:` kept unchanged; new `LibKa0s forever: no.`
  under them. The prune (the tag's `tools/prune-icons.lua`, applied though the installed plugin 2.31.2
  predates the Forever rule) removed 5,809 undeclared icons from the fresh copy (kept 33 files), 0 sound
  files (kept 362), and the 7 Forever files: `LibKa0sForever.xml`, `ForeverDB.lua`,
  `ForeverDBCreatures.lua`, `ForeverDBLoad.lua`, `Recipes.lua`, `RecipesForever.lua`, `GatherNodes.lua`
  (the six Lua files were vendored at v1.137.0 and are now deleted from `libs/LibKa0s/`). The TOC
  lists `libs\LibKa0s\LibKa0s.xml` only. No provenance split.
- **README credits:** unchanged (the same Open Iconic and Phosphor sets ship). No dead stub mirror.
- **Adopted / declined:** none in this commit; see `03_DECISIONS.md` (adopt: this run, in `IR-R-CombatTrail`).
  No issue filed.
- **Gates (after the copy and re-pin):** `lua tests/run.lua --jobs auto` 2051 passed, 0 failed, 1 skipped;
  `KA0S_KIT_CLIENT=forever` 2041 passed, 0 failed, 1 skipped; `ka0s-bounded luacheck .` 0 warnings /
  0 errors in 234 files; `tests/perf.lua` exit 0 on both profiles; `pytest tools/seeds` 37 passed.
