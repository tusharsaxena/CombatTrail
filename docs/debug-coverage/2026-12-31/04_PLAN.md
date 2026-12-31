# Combat Trail: debug coverage, plan (2026-12-31)

Status: awaiting rulings

19 rows wait for the owner. They are saved for the pre-release check in `docs/pre-release-checklist/attempt.json`,
under the same ids. Nothing in the addon's code has changed.

## The ledger

| Row | Id | Ruling | Test | Smoke row | Commit |
|---|---|---|---|---|---|
| DC-1 | `DEBUG:unsafe:modules/Fight.lua:begin` | yes, as recommended (2026-12-31) | `tests/test_debug_coverage.lua`, *DC-1 …* | SM-CT-DL1 | |
| DC-2 | `DEBUG:missing:core/Database.lua:RunMigrations` | yes, as recommended (2026-12-31) | `tests/test_debug_coverage.lua`, *DC-2 …* | none: it needs saved data from an older version, which the test plays | |
| DC-3 | `DEBUG:missing:core/Database.lua:InitDB:OnProfileDeleted` | yes, as recommended (2026-12-31) | `tests/test_debug_coverage.lua`, *DC-3 …* | SM-CT-DL2 | |
| DC-4 | `DEBUG:missing:modules/Retention.lua:Sync` | yes, as recommended (2026-12-31) | `tests/test_debug_coverage.lua`, *DC-4 …* | SM-CT-DL3 | |
| DC-5 | `DEBUG:missing:modules/Recorder.lua:Delete` | yes, as recommended (2026-12-31) | `tests/test_debug_coverage.lua`, *DC-5 …* | SM-CT-DL4 | |
| DC-6 | `DEBUG:missing:modules/LaneVisibility.lua:Decide` | yes, as recommended (2026-12-31) | `tests/test_debug_coverage.lua`, *DC-6 …* | SM-CT-DL5 | |
| DC-7 | `DEBUG:missing:modules/Hud.lua:goLive` | yes, as recommended (2026-12-31) | `tests/test_debug_coverage.lua`, *DC-7 …* | SM-CT-DL6 | |
| DC-8 | `DEBUG:missing:modules/Filters.lua:Passes` | yes, as recommended (2026-12-31) | `tests/test_debug_coverage.lua`, *DC-8 …* | SM-CT-DL4 | |
| DC-9 | `DEBUG:missing:modules/Fight.lua:OnCombatEnd` | yes, as recommended (2026-12-31) | `tests/test_debug_coverage.lua`, *DC-9 …* | SM-CT-DL8 | |
| DC-10 | `DEBUG:missing:modules/Meter.lua:ReadFinal` | yes, as recommended (2026-12-31) | `tests/test_debug_coverage.lua`, *DC-10 …* | SM-CT-DL8 | |
| DC-11 | `DEBUG:missing:modules/Recorder.lua:enemiesOf` | yes, as recommended (2026-12-31) | `tests/test_debug_coverage.lua`, *DC-11 …* | none: a sealed enemy list cannot be made by hand | |
| DC-12 | `DEBUG:missing:modules/BestToast.lua:offer` | yes, as recommended (2026-12-31) | `tests/test_debug_coverage.lua`, *DC-12 …* | SM-CT-DL10 | |
| DC-13 | `DEBUG:missing:modules/Race.lua:Finalize` | yes, as recommended (2026-12-31) | `tests/test_debug_coverage.lua`, *DC-13 …* | SM-CT-DL9 | |
| DC-14 | `DEBUG:missing:modules/LaneIgnore.lua:Add` | yes, as recommended (2026-12-31) | `tests/test_debug_coverage.lua`, *DC-14 …* | SM-CT-DL11 | |
| DC-15 | `DEBUG:missing:modules/Preview.lua:Start` | yes, as recommended (2026-12-31) | `tests/test_debug_coverage.lua`, *DC-15 …* | SM-CT-DL11 | |
| DC-16 | `DEBUG:missing:core/SkinSetup.lua:MaybeShowSkinPicker` | yes, as recommended (2026-12-31) | `tests/test_debug_coverage.lua`, *DC-16 …* | SM-CT-DL12 | |
| DC-17 | `DEBUG:missing:diagnostics:windows` | yes, as recommended (2026-12-31) | `tests/test_debug_coverage.lua`, *DC-17 …* | SM-CT-DL7 | |
| DC-18 | `DEBUG:noise:modules/Meter.lua:Call` | yes, as recommended (2026-12-31) | `tests/test_debug_coverage.lua`, *DC-18 …* | SM-CT-DL1 | |
| DC-19 | `DEBUG:noise:modules/LaneRender.lua:Sync` | yes, as recommended (2026-12-31) | `tests/test_debug_coverage.lua`, *DC-19 …* | SM-CT-DL5 | |
