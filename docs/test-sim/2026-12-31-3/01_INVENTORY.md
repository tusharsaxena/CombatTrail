# Test and sim mode re-look 2026-12-31, third run: 01 Inventory (Ka0s Combat Trail)

Phase 1 of `/dev-copilot:wow-test-sim-mode-data release` (dev-copilot 3.2.0), the `sim` step of the
pre-release run, on `feat/2026-12-30-pre-release` at `4ae1c6c` with a clean tree. The last re-look was
`docs/test-sim/2026-12-31-2/` (`58f78e8`, earlier the same day). This bundle reads every code change since
that commit; everything else stands as the 2026-12-09 to 2026-12-31 inventories recorded it.

## What changed since, and whether a display draws it

| What changed | Commit | Drawn by a display? |
|---|---|---|
| CT-25: from 100 stored fights on, the Insights figures are worked out a few milliseconds a frame. The last figures stay, dimmed, under *Loading...*, and the new ones are drawn once | `5a3831b` | **Yes**: the loading sign and the dimmed figures. Test mode and the sim also swap the fights under this pass |
| SET-5: *Label text* and *Frame by name* on the Lanes page are text boxes | `35fb6b3` | No: a settings page. The lane label they set was already drawn |
| CT-24: repeated and unread strings removed | `e535dd9` | No: no word on screen changed |
| The WoW Forever seed list checked again | `ccc957a` | No: a comment only |

The sample data did not move: nothing touched `modules/MockFights.lua`, `modules/MockRaces.lua`,
`modules/MockRotations.lua`, `modules/RaceSample.lua`, `modules/Preview.lua`, `modules/Sim.lua`,
`modules/SimRace.lua` or `core/SimSetup.lua`. Test mode's history holds fewer than 100 fights on both
clients, so its own Insights figures are drawn in the click's frame.

## Sources

- **Standard:** v2.154.0, from the sibling checkout (clean, HEAD equal to `git ls-remote origin master`).
  `preview-mode` has not changed since the last bundle read it.
- **Library:** LibKa0s v1.152.0, unchanged. The Sim files are `Sim.lua` 9, `SimTimeline.lua` 3,
  `SimPanel.lua` 14 and `SimPanelRender.lua` 9.
- **Clients:** `retail+forever`; TOC `## Interface: 120107, 16001`, unchanged.
- **Documented deviations:** none touches test mode or the sim.

## Files reviewed

The diff since `58f78e8` of `core/`, `modules/`, `settings/`, `defaults/`, `locales/`, the TOC and `tests/`;
`modules/Results_Source.lua`, `modules/Results.lua` (the source swap and the sample marker) and
`modules/MockFights.lua` (the history). Suites: `test_insights`, `test_preview`, `test_results_table`.

## Baseline at `4ae1c6c`

Retail 2182 passed and 1 skipped, WoW Forever 2171 passed and 1 skipped, 0 failed, at `--jobs 4`.
luacheck 0/0 in 240 files.
