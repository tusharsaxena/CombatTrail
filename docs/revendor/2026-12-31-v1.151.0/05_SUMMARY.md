# Summary: LibKa0s v1.150.0 -> v1.151.0

- **Base:** v1.150.0, from the provenance line. The files that moved are in `01_DELTA.md`. The test kit did not move.
- **Done for the save box:** `NS.OnProfileChanged` (`core/Database.lua`), which serves a profile switch, copy and reset,
  calls `O.DropSaveDrafts()` before anything redraws. The library-absent Options stub (`settings/OptionsSetup.lua`)
  gains `SaveBox`, `SaveBoxState` and `DropSaveDrafts`. One new case in `tests/test_master.lua` covers all three
  profile acts, and it fails with the call removed.
- **Blockers:** none left.
- **Declarations:** icons, sounds and `forever: no.` kept. The prune kept 33 icon files and 362 voice files, and removed
  5809 icon files and the ten Forever files the copy had brought back (`ForeverDB.lua`, `ForeverDBCreatures.lua`,
  `ForeverDBLoad.lua`, `ForeverDBSources.lua`, `ForeverDBSpots.lua`, `ForeverDBStore.lua`, `GatherNodes.lua`,
  `LibKa0sForever.xml`, `Recipes.lua`, `RecipesForever.lua`). No TOC line changed.
- **README credits and dead stub mirrors:** nothing to change. The Tests badge moves to 2088.
- **Declined, skipped:** none.
- **Owed in game:** nothing new. The library asks for a smoke row for a host's text rows, and this addon has none.
- **Gate:** `lua tests/run.lua` 2088 passed, 0 failed, 1 skipped on Retail; 2078, 0, 1 on WoW Forever; the same totals
  with `--jobs 4`. `luacheck` 0/0 in 236 files. `tools/seeds`: 37 passed.
