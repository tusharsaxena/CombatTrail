# 02 Candidates: LibKa0s v1.124.1 -> v1.129.0

Sources, in the command's order: `git -C ../LibKa0s log --oneline v1.124.1..v1.129.0` (69 commits), the
tag's `CHANGELOG.md` blocks v1.125.0 to v1.129.0, the *Do not hand-roll* column of the tag's
`docs/adoption-prompt.md` majors index, and the run's M3 hand-off (Ka0sAddonsCommonTasks
`docs/2026-12-08-COLLECTION_SWEEP/plan-data/m3-handoff.md`). Line numbers are the tag's `CHANGELOG.md`
unless a file is named. Addon line numbers are as of the re-vendor commit `10c6dcf`.

## Class A: reached the addon on the copy alone (delivered, not offered)

- CalloutSettings minor 7: an 8 px gap under the call-out preview's sample line, over Test countdown and
  Play (`CHANGELOG.md:89`). Combat Trail's Race mode → Callout tab is the library's `SettingsTab`.
- OptionsAppearance minor 8: an 8 px gap under the Skin tab's skin note (`CHANGELOG.md:89`).
- Toast minor 5 (LKA-25): the number readers ask about a secret first (`CHANGELOG.md:187-195`). The
  new-best toast is a Toast instance (`modules/BestToast.lua`).
- Test kit revision 72: `M.__fire` walks only the fired event's registrations (`CHANGELOG.md:65-70`), so
  the suites' event fan-out allocates less.
- The lint, doc and band hygiene of LKA-2 to LKA-16 moves minors with no behavior change.

## Class B: host change required (candidates)

| Id | Surface | Evidence | Files here | Blast radius | Recommendation |
|---|---|---|---|---|---|
| skinnoticearm | Options: `O.SkinNoticeArm(spec, store, opts)` (OptionsSkinPickerQueue 2, LIB-PCS-25) | `CHANGELOG.md:107-111`; `libs/LibKa0s/OptionsSkinPickerQueue.lua` *THE NOTICE'S COMBAT RETRY* | `core/SkinSetup.lua` (the `NOTICE_RETRY` block) | Replaces host code | **Mandated** (`01_SPEC.md` §6). Adopt, keeping the AceTimer through `schedule` / `cancel` |
| gapbelow | Options: `O.TextRow(ctx, text, { gapBelow = true })` (OptionsWidgets 47, #127) | `CHANGELOG.md:86-92`; `inputs/issue-LK-127.md:166-172, :208-209` | `settings/Lanes.lua:552`, `settings/Race.lua:260, :285`, `settings/History.lua:264, :274, :281, :299, :356, :370` | Additive option, nine sites | **Mandated**. Adopt, test with `T.flushNotes` first |
| onshown | Sim: `d.panel.onShown(shown)` (Sim 7 / SimPanel 12, LIB-ABT-13) | `CHANGELOG.md:127-132`; `libs/LibKa0s/SimPanel.lua` *THE SHOWN EDGE* | `modules/Sim.lua:363-394` (the `ShowPanel` / `HidePanel` wrappers, `PANEL_NAME`, `hookPanel`) | Replaces host code | Adopt: the same pattern the library was changed for (AbsorbTracker's AT-98), and it retires a hook on a frame found by an unpublished global name |
| perfheld | Slash: descriptor `isPerfHeld` (Slash 24, LIB-ABT-6) | `CHANGELOG.md:121-125` | `settings/Slash.lua:27` (`feature`), `:284` (`doRace`) | Would replace 16 `feature()` wraps | Decline: the library would refuse every `race` word under the hold, where ruling X10 keeps `race ignore` answering, and `NS.StoodDownRefusal` stays for the launcher and bindings |
| simclose | Sim: `d.panel.close = false` (LIB-RNG-3) | `CHANGELOG.md:134-138` | none | n/a | Decline: the window is not pinned here |
| unchangedsuffix | DebugLog: `unchangedSuffix` (DebugLogGates 2, LIB-CM-17) | `CHANGELOG.md:140-144` | none | n/a | Decline: no counted gate to retire |
| skinescape | Skin: `Skin.Escape(token, text, owner)` (LIB-TC-35) | `CHANGELOG.md:152-156`; `libs/LibKa0s/Skin.lua:903-915` | `core/SkinSetup.lua:319` (`NS.SkinEscape`), called at `modules/Results.lua:960` and `modules/Results_Table.lua:1098` | Replaces host code | Adopt: `NS.SkinEscape` is the same hand-built `\|cffRRGGBB` body LIB-TC-35 found in TradeCraft. *Corrected in review (RV-CombatTrail-skinescape): this row first read "none" and "Decline: no hand-rolled escape", which was false.* |
| pixelstop | Core: `PixelStop` / `RefreshPixels`; Widgets: `Footer{ pixelStopAt }` (#132) | `CHANGELOG.md:72-77` | `core/WidgetsSetup.lua:180` | Additive hardening | Decline: every window is the addon's own |
| placewidth | WidgetsDragPlace 3: `place.width` (#131) | `CHANGELOG.md:79-84` | none | n/a | Decline: no `spec.place` |
| gapabove | Options: `O.Section{ gapAbove }` (#127) | `CHANGELOG.md:86-92` | none | n/a | Decline: no copied section gap |
| tooltipfn | Options: a row's `tooltip` as a function (#133) | `CHANGELOG.md:94-99` | none | n/a | Decline: every tooltip is fixed at registration |
| mediapicker | Options: `lib.CreateMediaPicker` (LIB-LKST-17) | `CHANGELOG.md:101-105` | none | n/a | Decline: no host-built picker |
| iconbrowser | IconBrowser: `req.fileIdOnly`, `onPickerOpen` / `onPickerClose` | `CHANGELOG.md:113-119` | none | n/a | Decline: no IconBrowser lookup |
| resttint | WidgetsHeader 4: a mark's rest tint | `CHANGELOG.md:292-294` | `modules/Style.lua:675` (the host's own strip) | n/a | Decline: the library marks rest as wanted |
| kithooks | Kit 72: `M.__hooks()` / `M.__fireHooks` | `CHANGELOG.md:65-70` | none | n/a | Decline: no suite records or fires hooks by hand |

## Class C: whole-module adoption

| Id | Major | Evidence | Recommendation |
|---|---|---|---|
| export | `LibKa0s-Export-1.0` (Export, ExportWindow) | `CHANGELOG.md:197-205` | Decline: a new capability with no host export to retire |
| recipes | `LibKa0s-Recipes-1.0` (Recipes, RecipesForever, GatherNodes) | `CHANGELOG.md:265-272` | Decline: no recipe or gathering data in a combat log |

Feed, ForeverDB, Verdict, TooltipBlock, Item, Role and WaypointArrow were already in the payload unconsumed
at v1.124.1; their changes in this range (Feed's corner count, glow and strata, ForeverDB's combat refusal,
TooltipBlock's `LineFont`) change no premise for this addon, so they are not re-offered.
