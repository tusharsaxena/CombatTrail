# Candidates: LibKa0s v1.145.0 -> v1.148.0

Read from the library's `CHANGELOG.md` blocks v1.146.0 to v1.148.0 and the API documents of the moved majors.

## Delivered by the copy alone

- A composed row's tooltip says its default at the hover, the call-out's rows included (LibKa0s#168).
- The complexity suite counts a loop whose header spans lines (kit revision 83, LibKa0s#170).

## Candidates

| Surface | What it is | Files here | Kind |
|---|---|---|---|
| `FadeRows{ toolScale = true }` (LibKa0s#167) | Tool window scale: one size for the debug console, copy, performance, simulator and skin picker windows | `settings/General.lua`, `defaults/Profile.lua`, `locales/enUS.lua` | Additive |
| Charts `ctx:renderHeatmap` (LibKa0s#169) | Weekday by hour cells | `modules/Results_Insights.lua`, `modules/Results_InsightsData.lua` | Additive |
| Verdict `questItems` (DropWatcher#26) | A kind for a quest item that can be traded | none | Major not looked up |
| Export `marker`, Widgets `TitleMarker` and `win:Show(text, marker)` (LibKa0s#171) | A strip that says exported rows are samples | none | No export here |
| `Stepper.Index`, `ForeverDB.UseIndexStore`, `DescribeSources`, `GatherKind` | Shared indexes and ForeverDB rules | none | No ForeverDB here |
| TooltipBlock `Header`, `Gap`, `Hint` (v1.146.0, v1.147.0) | The shape of a block added to the game's tooltip | none | Major not looked up |
