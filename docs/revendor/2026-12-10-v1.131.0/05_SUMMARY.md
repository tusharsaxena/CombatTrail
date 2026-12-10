# 05 Summary

- **Tag:** LibKa0s v1.130.1 -> v1.131.0 (`1eb4f011`, a local tag pushed at the run's finalize). The base
  is the provenance line's v1.130.1, which the last payload commit `c1159de` agrees with.
- **Minors:** TooltipBlock 2 -> 3, OptionsSkinPicker 12 -> 13, OptionsSkinPickerQueue 2 -> 3, Perf
  17 -> 18. Kit revision 74 on both sides. No file added or removed, no major new, no floor raised.
- **Span bundle:** none owed (3h prints nothing). **Base correction:** none owed (Step 0 ok).
- **For free (class A):** Perf's `(no bucket fired)` report line; the skin picker's close default
  (a player's close with no choice leaves `Skin:DefaultSkin()`, WoW Forever on Forever and Ka0s Default
  on Retail). Combat Trail already stored that default on a new profile (`defaults/Profile.lua:373`,
  `core/SkinSetup.lua:90`), so the settle is a no-op here; the re-vendor commit adds
  `preview: the first-run skin picker closed with no choice leaves the client's default skin`
  (`tests/test_preview.lua`), green on both kit profiles, to pin it.
- **Contract blockers:** none.
- **Icons:** the `LibKa0s icons:` line (28 names) and the `LibKa0s sounds:` line (8 packs) kept. The
  prune kept 31 icon files and removed 5811 (the undeclared Open Iconic, Phosphor and Game-icons marks
  the whole-folder copy brought back), and removed no voice pack. No provenance split.
- **Credits:** unchanged (Open Iconic and Phosphor still ship, no `gi:` mark). No dead stub mirror.
- **Refresh file:** none.
- **Adopted:** nothing beyond the class A arrivals (the brief: adopt only what the run needs).
- **Declined:** TooltipBlock `perfParent` (no tooltip block here) and the unconsumed majors (settled).
  Not filed as GitHub issues: the run makes no GitHub writes.
- **Gate:** `ka0s-bounded luacheck .` 0 warnings / 0 errors in 230 files; `ka0s-bounded lua
  tests/run.lua` 1970 passed, 0 failed, 1 skipped; `KA0S_KIT_CLIENT=forever` 1960 passed, 0 failed,
  1 skipped. `docs/test-cases.md`, the README badge and `docs/testing.md` move to 1970.
