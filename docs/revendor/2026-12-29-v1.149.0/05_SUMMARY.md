# Summary: LibKa0s v1.148.0 -> v1.149.0

- **Base:** v1.148.0, from the provenance line. Per-file minors are in `01_DELTA.md`. Test kit 83, unchanged.
- **Blockers:** none.
- **Declarations:** kept; the prune left no file more or fewer than before.
- **Adopted:** the scale tooltip names five windows and Master scale (LibKa0s#179).
- **Declined:** nothing.
- **Owed in game:** SM-CT-FD15, not run yet.
- **Gate:** `lua tests/run.lua --jobs 3` 2079 passed, 0 failed, 1 skipped on Retail; 2069, 0, 1 on WoW Forever. `luacheck` 0/0.
  `tools/seeds`: 37 passed. Offline perf: 55 checks on Retail and 49 on WoW Forever, 0 over; no ceiling moved.
