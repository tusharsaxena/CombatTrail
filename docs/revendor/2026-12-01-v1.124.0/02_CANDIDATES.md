# 02 Candidates: LibKa0s v1.113.0 -> v1.124.0

Source: Ka0sAddonsCommonTasks `docs/2026-12-01-REVENDOR_LIBKA0S_V1_124/inputs/discovery.json`, entry
`"addon": "CombatTrail"` (a scan and a skeptic pass, both read-only), re-verified against the code after RV124-CT.
Line numbers are as of RV124-CT, before RV124A-CT.

| Id | Surface | Both passes | Effort |
|---|---|---|---|
| followgrowth | Tooltip minor 2: `FollowGrowth` (re-place a tooltip that grows after Show) | adopt | S |
| pixelsize | CorePixel minor 2: `Core.PixelSize` | dropped (refuted by the skeptic) | S |
| placeor | Tooltip minor 2: `PlaceOr` | dropped (refuted by the skeptic) | S |

The skeptic also checked and skipped every other new surface in the span (the list at the end).

## followgrowth

- **Evidence.** Four hovers fill a client item tooltip, then place it once through `Style.PlaceBody`
  (`modules/Style.lua:626-631`): the gear view's slot (`modules/Results_Gear.lua:446-464`, `pcall` `SetHyperlink`,
  `Show`, `PlaceBody`), the Gear and Talents cell (`modules/Results_Loadout.lua:205-214`, `SetHyperlink`), the
  compare's used-item line (`modules/Results_Compare.lua:713-728`, `SetItemByID` or `SetSpellByID`) and the Usage row
  (`modules/Results_Usage.lua:288-306`, `SetItemByID` or `SetSpellByID`). Spell-only fills place the same way
  (`Results_Table.lua` `Tbl.SpellTip`, `Hud_Breakdown.lua:110-114`, `Hud_Chart.lua:270-288`, `LogTable_View.lua:177-182`,
  `LaneRender.lua:313-320`). Nothing re-places a tooltip after that first placement.
- **Library.** `libs/LibKa0s/Tooltip.lua` `lib.FollowGrowth` hooks `OnSizeChanged` and `OnHide` once per tooltip and
  queues one `C_Timer.After(0)` pass; `lib.__regrow` stops when the element no longer owns the shown tooltip;
  `lib.Replace` re-runs the remembered placer. `PlaceBeside` remembers itself even when it falls back, so `Replace`
  re-runs the body chain. LibKa0s `docs/api/Tooltip/version-2-docs.md`, *FollowGrowth*.
- **Change.** `Style.FollowTip(tip, el)` in `modules/Style.lua`: `Tip.FollowGrowth(tip, el)` only when
  `type(Tip.FollowGrowth) == "function"`, so a library-absent load and a version 1 copy that wins LibStub do nothing.
  Called right after `Style.PlaceBody` at the four item sites. The spell-only sites are optional (their data is ready
  at Show).
- **Why.** An uncached item ("Retrieving item information") grows after it is placed. The client clamps the grown
  tooltip back on screen, over the window or the hovered row, so it stops being beside and level.
- **Risk.** Low. `HookScript` on `GameTooltip` is non-tainting and happens once per session. A resize while not
  following returns early. Following ends on `OnHide` or a new owner. In the kit `C_Timer.After` only queues and
  nothing fires `OnSizeChanged`, so the existing placement suites see no extra placements.

## pixelsize (dropped)

- **Evidence.** `core/Compat.lua:663-679` `Compat.PixelSize` computes the same factor and scale as
  `libs/LibKa0s/CorePixel.lua:52-61` `Core.PixelSize`.
- **Why dropped.** No change for the player, and no code goes away: the local body stays for library-absent loads
  (`T.load{ libFiles = {} }` in `tests/test_load.lua`, `test_showcase.lua`, `test_settings.lua`) and an older Core copy.
  Kit frames answer `GetEffectiveScale` with a table, so delegating would turn the `pixelFight` cases of
  `tests/test_hud_breakdown.lua` red without new mocks. LibKa0s#117 was filed for Loot History's and Item Search's
  `__PixelSize` reads, not Combat Trail's copy. Follow-up for sync-docs: the comment at `core/Compat.lua:663-664`
  calls CorePixel's sum internal, which is now false (comment only).

## placeor (dropped)

- **Evidence.** `Style.PlaceBody` (`modules/Style.lua:626-631`) is PlaceBeside, else attach-above; `PlaceBeside`
  already falls back to `PlaceAttached` and remembers itself (`Tooltip.lua` `lib.PlaceBeside`). `Style.PlaceChrome`
  (`:638-643`) is PlaceAttached, else attach-above, which is PlaceOr's `chrome`.
- **Why dropped.** No behavior change and no code saved: `tipLib()` and the local attach-above must stay for
  library-absent loads and version 1 copies, so adopting would add a branch, not remove one. FollowGrowth does not
  need it.

## Checked and skipped by the skeptic

- Tooltip `HideFor`: leave handlers hide unconditionally, several on frames that do not own the tooltip.
- Tooltip `ShowLines`: the line tooltips use addon tokens and client fills.
- TooltipBlock: Combat Trail never appends into tooltips other code owns.
- WidgetsHeader 3 badge, crop and shown state: Combat Trail crops its marks itself (`Style.ART_BOX`, `FitControlArt`),
  and the HUD strip is laid with `place = false`.
- DragHandle place spec, `dock = "anchor"`, WidgetsDragPlace: no `W.DragHandle` in the addon.
- `O.IconChooser`, IconBrowser lease: no icon picking.
- `shownWhen { all = }`: `settings/Lanes.lua:219` and `:226` are single-path.
- PageBanner acts, Feed, FeedPreview, ForeverDB, Verdict, Sim Cover, class-list seeds, Media `dash`, the kit's
  `keybindThroughTab` mock, `PlaceLauncher` and `SetAnchorType`: no matching surface in the addon.
