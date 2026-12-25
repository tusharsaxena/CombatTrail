# Summary: LibKa0s v1.141.0 -> v1.142.0

- **Tag:** v1.141.0 -> v1.142.0 (pushed tag, commit `5c3c73b7`), base from the CLAUDE.md provenance line; kit
  revision 81 unchanged. Eight library files moved a minor (Callout 8->9, CalloutSettings 7->8, Toast 5->6, Feed
  5->6, FeedModel 9->10, FeedInput 3->4, WaypointArrow 5->6, WaypointArrowSettings 3->4). No cross-major skew, no
  span bundle, no base correction.
- **Declarations:** `LibKa0s icons:`, `LibKa0s sounds:` and `LibKa0s forever: no.` kept. The prune removed what the
  copy brought back (5809 icon files, 0 sound files, 8 Forever files). TOC unchanged. No README credit change, no
  dead stub mirror, no provenance split.
- **Delivered free (class A):** the call-out's Opacity, Tag line scale and Fade-out duration rows in the Race mode
  Callout tab (`callout.alpha`, `callout.tagScale`, `callout.fade`), defaults equal to today's look.
- **Blockers (fixed in this commit):** the call-out row count in `tests/test_callout_settings.lua` (25 -> 28
  scalars) and `SetAlpha` on `NS.ToastStub` (`core/ToastSetup.lua`) for the surface-parity suite.
- **Adopted / declined:** none adopted; toast opacity and toast sound channel deferred to the next settings
  coverage pass. No issue filed (the run's brief).
- **Gate:** `lua tests/run.lua` 2060 passed / 0 failed / 1 skipped (2061) on the default client and 2050 / 0 / 1
  (2051) with `KA0S_KIT_CLIENT=forever`, the same with `--jobs auto` (16 shards); `luacheck .` 0 warnings / 0 errors
  in 235 files; seed tool 37 passed; `lua tests/perf.lua` exit 0. All through `ka0s-bounded`. Test count
  unchanged, so `docs/test-cases.md` and the README badge stay in step.
