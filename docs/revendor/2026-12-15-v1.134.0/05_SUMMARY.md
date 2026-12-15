# 05 Summary

- **Tag:** LibKa0s v1.133.0 -> v1.134.0 (`a7d4b3a8`, a local tag pushed at the run's finalize). The base
  is the provenance line's v1.133.0, which the last payload commit `36d8919` agrees with.
- **Minors:** WidgetsFade new at 1; WidgetsHeader 5 -> 6, WidgetsCopyWindow 8 -> 9, OptionsAppearance
  8 -> 9, OptionsSkinPicker 13 -> 14, DebugLog 24 -> 25, ExportWindow 1 -> 2, PerfPanel 14 -> 15,
  SimPanelRender 7 -> 8, IconBrowser 4 -> 5, WaypointArrow 4 -> 5. Kit revision 75 -> 76. No file
  removed, no major new, no floor raised.
- **Span bundle:** none owed. **Base correction:** none owed (Step 0 ok).
- **For free (class A):** the library windows fade (debug console, copy window, perf panel, sim step
  panel).
- **Blockers:** none. The library windows' shown reads are logical now; the one host read
  (`core/PerfSetup.lua:63`) wants the logical answer.
- **Icons:** the declaration is unchanged (30 names); the prune kept 33 icon files and removed 5809,
  and kept the 362 sound files. No credit line changed.
- **Re-pins:** none needed.
- **Adopted:** the Window tab and the fader (FF-2), the fold's marker (FF-3). Declined: nothing.
- **Gates (after the copy):** `lua tests/run.lua` 2001 passed, 0 failed, 1 skipped;
  `KA0S_KIT_CLIENT=forever lua tests/run.lua` 1991 passed, 0 failed, 1 skipped;
  `ka0s-bounded luacheck .` 0 warnings / 0 errors in 232 files; `pytest tools/seeds` 37 passed.
