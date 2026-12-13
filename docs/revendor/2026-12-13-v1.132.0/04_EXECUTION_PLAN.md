# 04 Execution plan

| Step | Files | Test first | Assertion that proves it | Commit |
|---|---|---|---|---|
| Copy, provenance, prune | `libs/LibKa0s/`, `tests/_kit/`, `CLAUDE.md` | the vendor-sync suite | `tests/test_vendor_sync.lua` green against the tag | `5f72a7f` |
| #138 check | `tests/test_real_name.lua`, `tests/run.lua` | the suite itself, red-checked from a scratch runner that gave the sample hunter the player's name (three cases went red, naming the HUD footer and the Results rows) | no frame, tooltip or chat line built after the guard carries the sentinel name, surname or realm in test mode or any sim scenario; the live HUD footer does (the control) | `0c3e00f` |

The same `0c3e00f` carries this repo's two LibKa0s#135 rows (CT S-1, CT RM-1), which are batch work and
not re-vendor adoption; `05_SUMMARY.md` lists them.
