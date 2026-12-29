# Summary: LibKa0s v1.145.0 -> v1.148.0

- **Base:** v1.145.0, from the provenance line. Per-file minors are in `01_DELTA.md`. Test kit 82 -> 83.
- **For free:** composed rows say their default at the hover, the call-out's rows included.
- **Blockers:** none.
- **Declarations:** icons, sounds and forever lines kept. The prune removed 5,809 icon files and the ten Forever files; the
  eight voice packs are all declared. No TOC line and no README credit changed.
- **Adopted:** Tool window scale (`general.toolScale`), in the re-vendor's own commit.
- **Later item:** CT-169 (heatmap). Nothing declined, so no issue was filed.
- **Owed in game:** SM-CT-FD13 and SM-CT-FD14, not run yet.
- **Gate:** `lua tests/run.lua` 2075 passed, 0 failed, 1 skipped on Retail; 2065, 0, 1 on WoW Forever; the same with
  `--jobs`. `luacheck` 0/0. Complexity: 0 over CCN 15 (max 15). `tools/seeds`: 37 passed.
- **Offline perf** (recorded, not a commit gate): `simStart` makes 3 API calls more on Retail, the step window taking its
  scale as it opens, so its call ceiling moved from 271 to 280. Every other scenario is within its budget on both profiles.
