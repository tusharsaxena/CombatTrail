# Test and sim mode re-look 2026-12-31, second run: 01 Inventory (Ka0s Combat Trail)

Phase 1 of `/dev-copilot:wow-test-sim-mode-data release` (dev-copilot 3.2.0), the `sim` step of the
pre-release run, on `feat/2026-12-30-pre-release` at `c7d560b5` with a clean tree. The last re-look was
`docs/test-sim/2026-12-31/` (`c1ff2bc`, earlier the same day). This bundle reads every code change since
that commit; everything else stands as the 2026-12-09 to 2026-12-31 inventories recorded it.

## What changed since, and whether a display draws it

| What changed | Commits | Drawn by a display? |
|---|---|---|
| Debug rows DC-1 to DC-19: log lines, and more fields in the diagnostics report | `98610259` to `4f01fab7` | No: the debug console and its report only |
| Seven unused exports removed | `44ffa55` to `eb2a00d` | No |
| Two WoW Forever buffs join the seed list: 473403 and 1254546 | `801c876`, `c9006c4` | Only in a real fight's Used column, whose sample already draws a buff and a food |
| LibKa0s v1.152.0: the save box leaves the settings pages | `b2ae096` | No: this addon draws no save box; the note is the client's own popup with its own Save |
| README, smoke and test-case documents | several | No |

The sample data itself did not move: no commit since touches `modules/MockFights.lua`, `modules/MockRaces.lua`,
`modules/MockRotations.lua`, `modules/RaceSample.lua` or `core/SimSetup.lua`. `modules/Preview.lua`,
`modules/Sim.lua` and `modules/SimRace.lua` changed in what they log: a refused start now says why in the log,
and the chat line a player reads is the same.

## Sources

- **Standard:** v2.154.0, from the sibling checkout (clean, HEAD equal to `git ls-remote origin master`).
  `preview-mode` has not changed since v2.153.1, which the last bundle read. The new save-box rule
  (standalone-windows) concerns stored text boxes, not sample data.
- **Library:** LibKa0s v1.152.0. No Sim file changed: `Sim.lua` 9, `SimTimeline.lua` 3, `SimPanel.lua` 14
  and `SimPanelRender.lua` 9, documented by `docs/api/Sim/version-9.3.14.9-docs.md` at that tag.
- **Clients:** `retail+forever`; TOC `## Interface: 120107, 16001`, unchanged.
- **Documented deviations:** none touches test mode or the sim.

## Files reviewed

`modules/Preview.lua`, `modules/Sim.lua`, `modules/SimRace.lua`, `modules/MockFights.lua`,
`modules/MockRaces.lua`, `modules/MockRotations.lua`, `modules/RaceSample.lua`, `core/SimSetup.lua`, and the
diff since `c1ff2bc` of `core/`, `modules/`, `settings/`, `defaults/`, `locales/` and `libs/`. Suites:
`test_preview`, `test_race_preview`, `test_sim`, `test_sim_race`, `test_showcase`, `test_real_name`,
`test_sample_names`, `test_debug_coverage`.

## Baseline at `c7d560b5`

- Retail 2164 passed and 1 skipped, WoW Forever 2153 passed and 1 skipped, 0 failed, at `--jobs 4` and at
  `--jobs 1`. luacheck 0/0 in 239 files. The seed tools' 37 tests pass.
- **One extra check.** The new log lines run inside test mode and the sim only while logging is on, and the
  suites leave it off. The suite was therefore run on a scratch copy with logging on from load, under both
  clients. All 97 preview, race preview, sim, sim race and showcase cases passed on each. The cases that
  failed there are those that need a git checkout or count log lines from a console that starts silent.
