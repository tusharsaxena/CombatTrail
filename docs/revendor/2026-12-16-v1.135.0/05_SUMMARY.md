# 05 Summary

- **Tag:** LibKa0s v1.134.0 -> v1.135.0 (`ec4c6d03`, a local tag). The base is the provenance line's
  v1.134.0, which the last payload commit `2790703` agrees with.
- **Minors:** Core 21 -> 22, Widgets 32 -> 33, WidgetsHeader 6 -> 7, OptionsComposeMaster 3 -> 4. Kit
  revision 76 unchanged. No file added or removed, no major new, no floor raised.
- **Span bundle:** none owed. **Base correction:** none owed.
- **For free (class A):** the Lock frame tooltip's new sentence.
- **Blockers:** none. **Re-pins:** none needed. **CoreSetup stub:** none owed (no Core table stub).
- **Icons:** the declaration is unchanged (30 names); the prune kept 33 icon files and removed 5809, and
  kept the 362 sound files.
- **Standard:** v2.134.0. The three-place reference carries no version and already matches; the two
  vendored quirks blocks are byte-identical to v2.134.0's `client-quirks` and `forever-quirks` and are
  restamped v2.134.0.
- **Adopted:** the lock-aware grip (R8B-GRIP). Declined: nothing.
- **Gates (after the copy):** `lua tests/run.lua` 2020 passed, 0 failed, 1 skipped;
  `KA0S_KIT_CLIENT=forever lua tests/run.lua` 2010 passed, 0 failed, 1 skipped;
  `ka0s-bounded luacheck .` 0 warnings / 0 errors in 233 files; `pytest tools/seeds` 37 passed.
