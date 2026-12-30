# Summary: LibKa0s v1.149.0 -> v1.150.0

- **Base:** v1.149.0, from the provenance line. The three files that moved are in `01_DELTA.md`.
- **For this addon:** test kit 83 -> 84, two files under `tests/_kit/`. `libs/LibKa0s/` has no change to commit: the one
  library file that moved, `ForeverDBCreatures.lua`, is pruned here.
- **Blockers:** none.
- **Declarations:** icons, sounds and `forever: no.` kept. The prune kept 33 icon files and 362 voice files, and removed
  5809 icon files and the ten Forever files the copy had brought back (`ForeverDB.lua`, `ForeverDBCreatures.lua`,
  `ForeverDBLoad.lua`, `ForeverDBSources.lua`, `ForeverDBSpots.lua`, `ForeverDBStore.lua`, `GatherNodes.lua`,
  `LibKa0sForever.xml`, `Recipes.lua`, `RecipesForever.lua`). No TOC line changed.
- **README credits and dead stub mirrors:** nothing to change.
- **Candidates, adopted, declined:** none.
- **Owed in game:** nothing new. The addon ships the same bytes as before.
- **Gate:** `lua tests/run.lua` 2087 passed, 0 failed, 1 skipped on Retail; 2077, 0, 1 on WoW Forever; the same totals with
  `--jobs auto`. `luacheck` 0/0 in 236 files. `tools/seeds`: 37 passed.
