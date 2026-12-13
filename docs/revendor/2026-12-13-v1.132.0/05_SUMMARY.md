# 05 Summary

- **Tag:** LibKa0s v1.131.1 -> v1.132.0 (`0c70eaf4`, a local tag pushed at the run's finalize). The base
  is the provenance line's v1.131.1, which the last payload commit `b500144` agrees with.
- **Minors:** SkinEUI 4 -> 5, WidgetsHeader 4 -> 5, WidgetsFramePick new at 1, OptionsTabs 18 -> 19,
  OptionsComposeMaster 2 -> 3, Perf 18 -> 19, Sim 8 -> 9. Kit revision 74 -> 75. One file added, none
  removed, no major new, no floor raised.
- **Span bundle:** `2026-12-13-v1.131.1-v1.131.1/`, one tag (v1.131.1, vendored in `b500144` with no
  bundle). **Base correction:** none owed (Step 0 ok).
- **For free (class A):** Perf's `client:` line and WoW Forever's whole-name `who:` line in every
  capture (SM-CT-L10).
- **Blockers:** none. The Lock frame preview sentence (OptionsComposeMaster 3) reaches no Combat Trail
  row, since the addon passes no `lockIsPreview`.
- **Icons:** the 28-name declaration and the eight-pack sound declaration kept; the prune removed the
  5811 catalog files the whole copy brought back and kept 31 icon files and 362 sound files. No
  credit line changed. No provenance split was needed, and no dead stub mirror exists.
- **Re-pins:** none needed. No suite pins a moved minor or `KIT_VERSION`, stubs the Widgets or Sim
  table by name, counts a Perf report's context lines or compares the Lock frame preview sentence.
- **Adopted:** the kit 75 real-name check over test mode and the sim (`0c3e00f`). Nothing in either
  draws the player, so no `SampleYouAs` call was needed (`03_DECISIONS.md` row 1).
- **Declined (recorded here, no GitHub writes in this run):** `W.FramePick` for the lane's *Frame by
  name* (not now), `W.Fold` (never for now), the muted tab (not now).
- **Same branch, not re-vendor work:** LibKa0s#135's Combat Trail rows, both in `0c3e00f`. CT S-1
  retires *Global font scale* (`general.fontScale`: the row, its default, its two strings and its
  tests; schema step 13, `NS.DropFontScale`, drops the stored value; SM-CT-S21). CT RM-1 corrects
  `docs/settings-panel.md`: the Combat Sequence filter chips are off by default and the eye shows them.
- **Found, not fixed (pre-existing):** `Identity.WhoLine` builds its parts with `ipairs` over
  `{ specName, name }`, so a `who` with no spec name draws an empty footer, not the name alone (WoW
  Forever before a talent tree is read, `modules/Identity.lua:304`).
- **Gates:** `lua tests/run.lua` 1974 passed, 0 failed, 1 skipped; `KA0S_KIT_CLIENT=forever lua
  tests/run.lua` 1964 passed, 0 failed, 1 skipped; `ka0s-bounded luacheck .` 0 warnings / 0 errors in
  231 files; `pytest tools/seeds` 37 passed. After the copy alone: 1970 and 1960 passed.
