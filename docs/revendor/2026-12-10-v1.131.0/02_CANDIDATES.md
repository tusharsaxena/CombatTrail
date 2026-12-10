# 02 Candidates

The candidates come from three sources: `git -C ../LibKa0s log --oneline v1.130.1..v1.131.0` (seven
commits, 01), the tag's `CHANGELOG.md` v1.131.0 block, and the `Since` markers of every major whose
minor moved (Perf, TooltipBlock, Options). No 3g contract change was a blocker (01), so none is listed.

## Class A: reached the addon on the re-vendor alone

| Id | What arrived | Evidence |
|---|---|---|
| A-1 | Perf 18: a capture whose bucket table is empty prints `(no bucket fired)` under its header (PF-LK-01) | `CHANGELOG.md` v1.131.0, "What a consumer owes: nothing in code; every perf host takes it at the v1.131.0 re-vendor" |
| A-2 | OptionsSkinPicker 13 / OptionsSkinPickerQueue 3: a player's close of the first-run skin picker settles a store holding no skin on `Skin:DefaultSkin()` (PF-LK-04, the owner's ruling of 2026-12-10) | `CHANGELOG.md` v1.131.0, "nothing in code ... Every picker host takes it at the v1.131.0 re-vendor". Combat Trail's get always answers a skin and its profile default is `DefaultSkin()` (01, 3g), so a close already leaves WoW Forever on Forever and Ka0s Default on Retail; the re-vendor commit pins it with a host case in `tests/test_preview.lua` |

TooltipBlock 3 (PF-LK-02, `spec.perfParent`) reaches no code here: Combat Trail builds no tooltip block.

## Class B: host change required

None this run needs. The only optional new surface in range is TooltipBlock's `spec.perfParent`, and
Combat Trail does not consume TooltipBlock, so it is not a candidate.

## Class C: whole-module adoption

None new. The majors in the payload this addon does not look up (WaypointArrow, TooltipBlock, and the
other unconsumed majors) keep their settled declines from earlier bundles
(`docs/revendor/2026-12-09-v1.130.0/03_DECISIONS.md`); no premise moved in v1.131.0. Recorded as
declined in 03 per the run's brief.
