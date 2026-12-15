# 04 Execution plan

| Step | Files | Test first | Assertion that proves it | Commit |
|---|---|---|---|---|
| Copy, provenance, prune, standard v2.134.0 | `libs/LibKa0s/`, `tests/_kit/`, `CLAUDE.md`, `docs/midnight-quirks.md`, `docs/forever-quirks.md` | the vendor-sync suite | `tests/test_vendor_sync.lua` green against v1.135.0 | R8B-RV1 |
| The lock-aware grip | `modules/Sizing.lua`, `modules/Hud.lua`, `modules/Hud_Chrome.lua`, `modules/LogWindow.lua`, `modules/RaceWindow.lua`, `core/WidgetsSetup.lua` | `tests/test_grip_lock.lua` | per window: locked hides the grip and refuses a press through the library (`grip:IsLocked()`, `grip:Sync()`), unlock shows it, a fold and expand while locked keeps it hidden, a lock while hidden then a show keeps it hidden | R8B-GRIP |
