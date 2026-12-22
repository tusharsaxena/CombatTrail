# 05 Summary

- **Tag:** LibKa0s v1.138.0 -> v1.139.0 (`d4f2316`), base from the provenance line; kit revision 81
  unchanged. Eight files moved (ExportChat 1 new, ExportWindow 4, OptionsTabbed 6, TooltipBlock 5,
  TooltipBlockRoles 2, WidgetsReorder 9, WidgetsReorderPool 2, WidgetsVirtualBand 2); table in
  `01_DELTA.md`. No span bundle owed, no base correction.
- **Delivered free (A):** OptionsTabbed 6 and WidgetsVirtualBand 2 reach the addon unchanged in
  behaviour (both opt-in or internal).
- **Contract blockers:** none. No suite pins a moved minor; no contract fix was needed.
- **Declarations:** `LibKa0s icons:`, `LibKa0s sounds:` and `LibKa0s forever: no.` kept unchanged. The
  tag's `tools/prune-icons.lua` cut the fresh copy back to the committed icon and sound sets (no change
  against the previous commit) and removed the 7 Forever files (`LibKa0sForever.xml` and the six it
  lists). The TOC lists `libs\LibKa0s\LibKa0s.xml` only. No provenance split.
- **README credits:** unchanged (the same Open Iconic and Phosphor sets ship). No dead stub mirror.
- **Adopted / declined:** none adopted; every candidate "deferred, out of scope" (`03_DECISIONS.md`).
  No issue filed.
- **Gates:** `lua tests/run.lua` (and `--jobs auto`) 2059 passed, 0 failed, 1 skipped;
  `KA0S_KIT_CLIENT=forever` (and `--jobs auto`) 2049 passed, 0 failed, 1 skipped; `ka0s-bounded
  luacheck .` 0 warnings / 0 errors in 235 files; `tests/perf.lua` exit 0 on both profiles; `pytest
  tools/seeds` 37 passed; no file over 1500 lines.
