# 03 Decisions

There was no interview. The run lead decides on the owner's behalf (RV-CT of Ka0sAddonsCommonTasks
`docs/2026-12-13-ISSUE_BATCH/`, whose item spec pre-decides #138's adoption). The run makes no GitHub
writes, so each decline is recorded here and not filed as an issue.

| # | Candidate | Decision | Why |
|---|---|---|---|
| 1 | Sim 9 sample "you" + kit 75 real-name check (LibKa0s#138) | **adopt (the check); no draw to swap** | A grep for `UnitName("player")`, `UnitFullName`, `GetRealmName`, `GetNormalizedRealmName`, `CharacterKey` and `RealmKey` outside `libs/` and `_kit/` finds only the live readers (`core/Compat.lua`, `modules/Identity.lua:198`). Test mode and the sim are fought by the library's sample hunter (`modules/MockFights.lua`, `Sim.Sample()[1]` and the seeded crowd), so neither draws the player: the Test toast shows a spec and class with no name (`BestToast.Payload`), and the HUD and Race window footers in test mode and the sim read the sample fight's `who`. The kit's guard, installed before the addon loads, confirmed it across test mode's every view, the Test toast, the sample race's four states and all 13 sim scenarios on both profiles. So nothing calls `SampleYouAs`: the owner's ruling (real class and spec, sample name and realm) governs a host whose sample stands for the player, and Combat Trail's sample is a made-up hunter whose rotation, pet and gear are a hunter's. `tests/test_real_name.lua` holds it (commit `0c3e00f`). |
| 2 | `W.FramePick` for the lane's *Frame by name* | **not now** | A real fit, and additive, but it is new UI with its own smoke and nothing in this batch asks for it. Recorded here, not filed (no GitHub writes in this run). |
| 3 | `W.Fold` / minimize mark | **never (for now)** | No Combat Trail window minimizes, and the DPS HUD's height is the player's choice of rows. The minimize mark's standalone-windows rule is still a follow-up upstream. |
| 4 | OptionsTabs `muted` | **not now** | The rows under a switched-off section already dim; a muted tab label is polish with no issue behind it. |
