# 03 Decisions

No interview. The run's plan (Ka0sAddonsCommonTasks `docs/2026-12-01-REVENDOR_LIBKA0S_V1_124/00_PLAN.md`) settles this
addon's candidates through two rulings:

- **Owner ruling, Clear-win adoptions (2026-12-01):** the lead adopts every candidate both discovery passes rated
  `adopt`. For Combat Trail that is `followgrowth` alone.
- **Owner rulings on the themed items (DragHandle place spec, TooltipBlock, icon chooser, header mark badges, Skin
  Tester samples, PFE `W.DropRecord`, PanelMaster `W.SnapNearest`):** none names Combat Trail.
- **Lead, declines:** recorded here (`plan-data/declined.tsv` carries no Combat Trail row: both remaining candidates
  were refuted in discovery, not declined by a ruling). No issues are filed (owner rulings of 2026-11-06 and
  2026-12-01).

| Id | Decision | Reason |
|---|---|---|
| followgrowth | **Adopted**, RV124A-CT | Both passes rated it adopt. Re-verified against v1.124.0: the four item hovers place once and nothing re-places them; `FollowGrowth` re-runs the remembered `PlaceBeside` on each size change. It adds behavior rather than retiring host code: Combat Trail had no growth hook of its own to retire. |
| pixelsize | Not adopted (refuted) | Same figure as `Compat.PixelSize`, and the local body must stay for library-absent loads and older Core copies; delegating needs new mocks. Comment follow-up left to sync-docs (SD124-CT). |
| placeor | Not adopted (refuted) | `Style.PlaceBody` and `Style.PlaceChrome` already answer what `PlaceOr` answers; the local fallback must stay, so nothing is saved. |
| the skeptic's skip list (`02_CANDIDATES.md`) | Not adopted | No matching surface in the addon. |

The adoption keeps the degraded path: with a version 1 Tooltip copy or no library, `Style.FollowTip` answers false and
the first placement stands. The spell-only hovers were left unfollowed: their data is ready at Show, so following them
would be cosmetic.
