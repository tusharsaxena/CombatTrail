# Summary: LibKa0s v1.140.1 -> v1.141.0

- **Tag:** v1.140.1 -> v1.141.0 (pushed tag, commit `93ce128f`), base from the CLAUDE.md provenance line; kit
  revision 81 unchanged. No file in `LibKa0s.xml` moved a minor; the range is Forever data only (ForeverDB 10 -> 11,
  new `ForeverDBSpots.lua`). No cross-major skew, no span bundle, no base correction.
- **Declarations:** `LibKa0s icons:`, `LibKa0s sounds:` and `LibKa0s forever: no.` kept as they stand. The prune
  removed what the copy brought back (5809 icon files, 0 sound files, 8 Forever files including the new
  `ForeverDBSpots.lua`). TOC unchanged. No README credit change, no dead stub mirror, no provenance split, no
  refresh file.
- **Delivered free (class A):** nothing that reaches this addon.
- **Blockers:** none.
- **Adopted / declined:** none; no issue owed.
- **Gate:** `lua tests/run.lua` 2059 passed / 0 failed / 1 skipped (2060) on the default client and 2049 / 0 / 1
  (2050) with `KA0S_KIT_CLIENT=forever`, the same with `--jobs auto` (16 shards); `luacheck .` 0 warnings / 0 errors
  in 235 files; seed tool 37 passed; `lua tests/perf.lua` exit 0 (two of three runs went over on `testRaceSwitch`
  wall time alone, 32.4 and 33.1 ms against 32 ms, bytes and API counts unchanged, with no shipped byte changed:
  machine noise). All through `ka0s-bounded`. Test count unchanged, so `docs/test-cases.md` and the README badge stay
  in step.
