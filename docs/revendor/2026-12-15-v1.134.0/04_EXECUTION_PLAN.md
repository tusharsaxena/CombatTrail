# 04 Execution plan

| Step | Files | Test first | Assertion that proves it | Commit |
|---|---|---|---|---|
| Copy, provenance, prune | `libs/LibKa0s/`, `tests/_kit/`, `CLAUDE.md` | the vendor-sync suite | `tests/test_vendor_sync.lua` green against v1.134.0 | FF-1 |
| The Window tab and the fader | `settings/General.lua`, `defaults/Profile.lua`, `core/WidgetsSetup.lua`, the windows and the lanes | `tests/test_fade.lua` | each routed window and the lanes: shown at resting alpha, hidden after the fade-out, a show during a fade-out reverses it | FF-2 |
| The fold's marker | `modules/Hud.lua`, `modules/Results.lua`, `modules/LogWindow.lua`, `modules/RaceWindow.lua`, `modules/Preview.lua` | `tests/test_minimize.lua` | folded in a mode, the fold's marker reads TEST or SIM and the title keeps its own words | FF-3 |
