# Test and sim mode re-look 2026-12-31 — 01 Inventory (Ka0s Combat Trail)

Phase 1 of `/dev-copilot:wow-test-sim-mode-data release` (dev-copilot 3.1.1), the `sim` step of the
pre-release run, on `feat/2026-12-30-pre-release` at `bfa402d` with a clean tree. The last re-look was
`docs/test-sim/2026-12-26/` (`3c95b1a`). This bundle re-reads what landed since that commit and is drawn;
everything else stands as the 2026-12-09 to 2026-12-26 inventories recorded it.

## What changed and is drawn

| What the player meets | Reaches test or sim data? |
|---|---|
| Insights' *When You Fight* heatmap (CT-169) | **Yes**: shades by the sample history's counts |
| Fights kept 90 days by default (CT-01), the cap counting only fights with no best (CT-02) | **Yes**: the sample history was one week long |
| The damage chart scaled to the merged damage when no pet part stands beside (CT-CHART) | **Yes**: a state test mode never drew |
| Glow thickness and Now line width, one pair a lane (SET-1, D-1) | **Yes**: a glow needs a long cooldown on the lane |
| Live DPS on the number ladder (CT-FMT), figure boxes (skinning-§12) | Drawn by the samples as they are |
| Window titles *Combat Trail · View* (CT-20) | **Yes**: the Race window's title line in test mode |
| The timeline's marks from the catalog (CT-23) | Drawn by the samples as they are |
| Tool window scale (LibKa0s#167) | The step panel; the library's own |
| Reworded settings, no line under the tabs, seed lists, frame levels | No: not a display's data |

## Sources

- **Standard:** v2.153.1, from the sibling checkout (clean, HEAD equal to `git ls-remote origin master`).
  `preview-mode` moved in wording alone since v2.142.0: the re-look runs before the bump, and an open P1
  blocks the release (releasing-§2.B15).
- **Library:** LibKa0s v1.151.0. The vendored Sim files are `Sim.lua` 9, `SimTimeline.lua` 3, `SimPanel.lua`
  14 and `SimPanelRender.lua` 9, so the document read is
  `git -C ../LibKa0s show v1.151.0:docs/api/Sim/version-9.3.14.9-docs.md`. Two minors moved since the last
  re-look (13 to 14, 8 to 9: the step panel takes the Tool window scale). The document says a consumer owes
  nothing in code.
- **Clients:** `retail+forever`; TOC `## Interface: 120107, 16001`.
- **Documented deviations:** none touches test mode or the sim.
- **Baseline at `bfa402d`:** Retail 2138 passed, 1 skipped; WoW Forever 2128 passed, 1 skipped;
  luacheck 0/0 in 238 files.

## The data as found

- **The sample history** (`modules/MockFights.lua`, `HISTORY`): 40 fights and the sample races on Retail
  (56 records), 21 on WoW Forever. The oldest was 6.7 days old on both. The heatmap's largest cell held 3
  fights on Retail and 2 on WoW Forever, so 3 and 2 of its shades were ever drawn.
- **Test mode's held fight** (`modules/Preview.lua`, `holdFight`): both long cooldowns were cast in the first
  1.2 s, while the lane shows the 12 s up to second 26, so no icon glowed until the lane's 60 s loop came
  round, about 34 s after test mode opened.
- **The live read** (`MockFights.LiveAt`): always a player part and a pet part. A pet class's real fight reads
  one merged part in combat on both clients (`Slices.PlayerOnly`, `Meter.ReadLive`'s `petDash`).
- **The boards:** five Retail boards paired a name with another map's or encounter's ID
  (`evidence/dungeon-encounter-and-map.md`).
- **The state words:** `race` with its four states (Retail), `notree` (WoW Forever).
- **The sim:** 5 fight scenarios, 8 race scenarios (Retail); all play to their ends in the suites.
- **The suites:** `test_preview`, `test_sim`, `test_race_preview`, `test_sim_race`, `test_real_name`,
  `test_showcase`, and the strip and fold cases in `test_window_chrome` and `test_minimize`.
