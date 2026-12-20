# 05 Summary

- **Tag:** LibKa0s v1.135.0 -> v1.137.0 (`3a37d229`, a local tag). The base is the provenance line's
  v1.135.0, which the last payload commit agrees with; v1.136.0 was never vendored here.
- **Minors:** see `01_DELTA.md`. New files: Stepper 1 (new major), ForeverDBCreatures 2, ForeverDBLoad 1,
  WidgetsSearchBox 1, WidgetsLoading 1, WidgetsVirtualList 1, DebugLogTiming 1. Kit revision 76 -> 78
  (new `foreverdb_loads.lua`, `perf_budget.lua`, `test_foreverdb_loads.lua`). No floor raised, no file
  removed upstream.
- **Span bundle:** none owed. **Base correction:** none owed.
- **For free (class A):** shown-only skin repaint, the settings font preload and the picker's face warm
  off the first frame onto the idle queue, Options' kept-tab plumbing (off without `keep`).
- **Blockers, fixed in the re-vendor commit (`tests/run.lua` only):**
  1. the kit's new `test_foreverdb_loads` suite joined the suite list (the kit inventory requires it);
  2. the library's shared idle frames (`Stepper.__idleFrame`, `ForeverDB.__loadFrame`) hold
     PLAYER_ENTERING_WORLD until it first fires. The harness never fired it, so six cases read that
     library registration as the addon's (`disabled 2+3` x2, `disabled 9`, `disabled 10`, `no authored
     frame carries a non-unit event registration`, `gear sets: a stand-down drops the events`). The load
     kick now delivers PLAYER_ENTERING_WORLD to those two frames alone after OnEnable, as every real
     session has, and drops the idle timer it arms (seconds away, never reached by a suite). No addon
     code changed.
- **Search box debounce / Skin repaint contract changes:** this addon builds no `W.SearchBox` and no suite
  read a hidden frame's paint; nothing to fix.
- **Icons:** the declaration is unchanged (30 names); the prune kept 33 icon files and removed 5809, and
  kept the 362 sound files (8 voice packs). No provenance split. README credits unchanged (Open Iconic
  and Phosphor still ship). No dead stub mirrors.
- **Adopted:** nothing in this step; every class B candidate is `adopt: PL-R-CombatTrail`. Declined:
  nothing. No issues filed.
- **Gates (after the copy):** `lua tests/run.lua` 2034 passed, 0 failed, 1 skipped;
  `KA0S_KIT_CLIENT=forever lua tests/run.lua` 2024 passed, 0 failed, 1 skipped; both again with
  `--jobs auto` (16 shards) the same; `ka0s-bounded luacheck .` 0 warnings / 0 errors in 234 files;
  `lua tests/perf.lua` exit 0; `pytest tools/seeds` 37 passed. Before the harness fix: 6 failed on each
  profile, as listed above.
