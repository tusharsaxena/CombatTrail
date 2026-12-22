# Summary: LibKa0s v1.139.0 -> v1.139.1

- **Tag:** v1.139.0 -> v1.139.1 (local tag, commit `b3686ebf`), base from the CLAUDE.md provenance line;
  kit revision 81 unchanged. One file moved: WidgetsSearchBox 1 -> 2. No cross-major skew, no span
  bundle, no base correction.
- **Declarations:** `LibKa0s icons:` and `LibKa0s sounds:` kept. The prune removed the 7 Forever files
  the copy brought back (`ForeverDB.lua`, `ForeverDBCreatures.lua`, `ForeverDBLoad.lua`,
  `GatherNodes.lua`, `LibKa0sForever.xml`, `Recipes.lua`, `RecipesForever.lua`; "forever no; kept 0
  file(s), removed 7") and no icon or sound, leaving the tree as it was at v1.139.0 apart from
  WidgetsSearchBox.lua. No README credit change, no dead stub mirror.
- **Delivered free (class A):** the library search box's re-fire loop is gone (FU-LK-SBLOOP). Combat
  Trail draws no search box of its own.
- **Blockers:** none (3g).
- **Adopted / declined:** none; no issue filed.
- **Gate:** `lua tests/run.lua` (Retail) 2059 passed, 0 failed, 1 skipped (2060);
  `KA0S_KIT_CLIENT=forever lua tests/run.lua` 2049 passed, 0 failed, 1 skipped (2050);
  `luacheck .` 0 warnings / 0 errors in 235 files; `tests/perf.lua` exit 0 (55 budget checks, 0 over).
  No authored Lua changed, so the 1500-line cap is unaffected.
