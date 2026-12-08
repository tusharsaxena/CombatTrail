# Settings rework 2026-12-09 — 01 Inventory and diagnosis (Ka0s Combat Trail)

Phase 1 of `/dev-copilot:wow-settings-rework`. Read-only on addon code. No earlier
`docs/settings-rework/` bundle exists, so this one starts from scratch.

- **Standard:** v2.128.0 (2026-12-08). Read from the sibling `../WowAddonStandards` checkout, which
  is clean and whose HEAD (`913f5eb`) equals `git ls-remote origin master`. Sections read: the
  Sections list in `standards/STANDARDS.md`, then `options-ui`, `skinning`, `preview-mode`,
  `launcher`, `savedvariables`, `localization`, `testing`, `documentation` and `anti-patterns`.
- **Library:** LibKa0s v1.129.0, vendored in `libs/LibKa0s/` (CLAUDE.md provenance line).
- **Register:** `docs/ARCHITECTURE.md` → `## Documented deviations` holds three rows:
  slash-commands-§2 (`/ct`), the Retail-only `Bindings_Mainline.xml`, and the owner-look option
  defaults (skinning-§9). None of them touches the panel's layout.
- **Audit:** `docs/audits/2026-12-08/02_DEVIATIONS.md` carries two settings findings, CT-04 and
  CT-05 (options-ui-§15). Both are closed in the current code: `settings/General.lua:56-93` omits
  nothing, and `general.debug` is `skipRender` (`settings/General.lua:98-102`).

## 1.1 The row inventory

The schema was measured, not read off `docs/settings-panel.md`. A scratch copy of `tests/run.lua`
loaded the addon on the vendored kit under each client profile and dumped `NS.SchemaForPage` for
every page, in drawn order.

| Page | Retail rows | WoW Forever rows |
|---|---|---|
| General | 21 | 21 |
| Lanes | 169 (84 per lane, plus the Pet lane's `link`) | 157 |
| DPS HUD | 100 | 100 |
| Combat Sequence | 41 | 41 |
| History | 28 | 25 |
| Race mode | 51 (not registered on WoW Forever) | 0 |
| Profiles | 0 (AceDBOptions' table) | 0 |
| **Total** | **410** | **347** |

Below, each Lanes setting appears once as `lanes.<k>.…`, where `<k>` is `player` or `pet`. Both
lanes' rows share their page, tab, subsection and readers. The Tab column holds the row's `group`.
On the General page the Skin tab's group is the library key `Appearance`, drawn under the label
*Skin*. *Read by* lists the files under `core/`, `modules/` and `settings/` (other than the file
that declares the row) that name the path or its key. Where no file names it, the column says what
reads it: a composed key built by name, the library, or **none**.

| Path | Page | Tab (`group`) | Subsection (`subgroup`) | Type | solo / skipRender / disabledIf / shownWhen | Read by | Surface it changes |
|---|---|---|---|---|---|---|---|
| `general.enabled` | General | Master controls | (none) | bool |  | Diagnostics.lua, core/LifecycleSetup.lua, settings/Schema.lua, settings/Slash.lua | the addon as a whole |
| `general.debug` | General | Master controls | (none) | bool | skipRender, session | AutoArm.lua, BestToast.lua, Casts.lua, CombatLog.lua, Countdown.lua, Diagnostics.lua, D... | the addon as a whole |
| `general.visibility` | General | Master controls | (none) | string |  | core/CombatTrail.lua | the addon as a whole |
| `general.scale` | General | Master controls | (none) | number |  | core/CombatTrail.lua | the addon as a whole |
| `general.alpha` | General | Master controls | (none) | number |  | core/CombatTrail.lua | the addon as a whole |
| `general.locked` | General | Master controls | (none) | bool |  | Hud.lua, LogWindow.lua, RaceWindow.lua, core/CombatTrail.lua, core/Database.lua, core/L... | the addon as a whole |
| `general.debugConsole` | General | Master controls | (none) | bool | session | LibKa0s-DebugLog (the row's own get/set) | the addon as a whole |
| `general.minimap.shown` | General | Master controls | (none) | bool |  | settings/Schema.lua | the addon as a whole |
| `general.testMode` | General | Master controls | (none) | bool | session | Preview.lua, core/CombatTrail.lua | the addon as a whole |
| `general.simMode` | General | Master controls | (none) | bool | session | core/SimSetup.lua (NS.IsSimMode / NS.ToggleSim) | the addon as a whole |
| `general.hudInCombat` | General | Master controls | (none) | bool |  | Hud.lua, core/CombatTrail.lua | decision: when the DPS HUD opens |
| `general.lanesLocked` | General | Master controls | (none) | bool |  | LaneAnchor.lua, core/CombatTrail.lua, core/Database.lua, settings/Schema.lua, settings/... | the lanes (edit overlay, Edit Mode) |
| `skin.source` | General | Appearance | (none) | string | skipRender | core/SkinSetup.lua | every window and the panel (skin) |
| `skin.skin` | General | Appearance | (none) | string | skipRender | core/SkinSetup.lua | every window and the panel (skin) |
| `skin.ignorePanel` | General | Appearance | (none) | bool | skipRender | core/SkinSetup.lua | every window and the panel (skin) |
| `skin.ignoreFonts` | General | Appearance | (none) | bool | skipRender | core/SkinSetup.lua | every window and the panel (skin) |
| `skin.font` | General | Appearance | (none) | string | skipRender | core/SkinSetup.lua | every window and the panel (skin) |
| `skin.texture` | General | Appearance | (none) | string | skipRender | core/SkinSetup.lua | every window and the panel (skin) |
| `skin.outline` | General | Appearance | (none) | string | skipRender | core/SkinSetup.lua | every window and the panel (skin) |
| `skin.pickerSeen` | General | Appearance | (none) | bool | skipRender | core/SkinSetup.lua | every window and the panel (skin) |
| `general.fontScale` | General | Appearance | (none) | number |  | **none** (no reader anywhere) | text in the lanes, the HUD and the Results window |
| `lanes.<k>.enabled` | Lanes | General | Lane | bool |  | Diagnostics.lua | a lane (switch, link) |
| `lanes.<k>.link (Pet only)` | Lanes | General | Lane | bool |  | LaneRender.lua | a lane (switch, link) |
| `lanes.<k>.direction` | Lanes | Size and position | Size | string |  | LaneLayout.lua, LaneRender.lua | a lane (look) |
| `lanes.<k>.scale` | Lanes | Size and position | Size | number |  | LaneRender.lua | a lane (look) |
| `lanes.<k>.width` | Lanes | Size and position | Size | number |  | LaneAnchor.lua, LaneLayout.lua, LaneRender.lua | a lane (look) |
| `lanes.<k>.seconds` | Lanes | Size and position | Size | number |  | LaneLayout.lua, LaneVisibility.lua | a lane (look) |
| `lanes.<k>.iconSize` | Lanes | Size and position | Size | number |  | LaneLayout.lua, LaneRender.lua | a lane (look) |
| `lanes.<k>.spacing` | Lanes | Size and position | Size | number |  | LaneLayout.lua | a lane (look) |
| `lanes.<k>.anchor.mode` | Lanes | Size and position | Position | string |  | LaneAnchor.lua | a lane (place and layer) |
| `lanes.<k>.anchor.frameName` | Lanes | Size and position | Position | string | shownWhen | LaneAnchor.lua | a lane (place and layer) |
| `lanes.<k>.anchor.point` | Lanes | Size and position | Position | string |  | LaneAnchor.lua | a lane (place and layer) |
| `lanes.<k>.anchor.relPoint` | Lanes | Size and position | Position | string |  | LaneAnchor.lua | a lane (place and layer) |
| `lanes.<k>.anchor.gap` | Lanes | Size and position | Position | number | shownWhen | LaneAnchor.lua | a lane (place and layer) |
| `lanes.<k>.anchor.x` | Lanes | Size and position | Position | number | composed | LaneAnchor.lua | a lane (place and layer) |
| `lanes.<k>.anchor.y` | Lanes | Size and position | Position | number | composed | LaneAnchor.lua | a lane (place and layer) |
| `lanes.<k>.strata` | Lanes | Size and position | Layer | string |  | LaneAnchor.lua, LaneRender.lua | a lane (place and layer) |
| `lanes.<k>.levelOffset` | Lanes | Size and position | Layer | number |  | LaneAnchor.lua, LaneRender.lua | a lane (place and layer) |
| `lanes.<k>.zoom` | Lanes | Icons | Icons | number |  | LaneRender.lua | a lane (look) |
| `lanes.<k>.fade` | Lanes | Icons | Icons | number |  | LaneLayout.lua | a lane (look) |
| `lanes.<k>.markInterrupted` | Lanes | Icons | Icons | bool |  | LaneCasts.lua | a lane (look) |
| `lanes.<k>.stack` | Lanes | Icons | Icons | bool |  | LaneRender.lua | a lane (look) |
| `lanes.<k>.tooltip` | Lanes | Icons | Icons | bool |  | LaneAnchor.lua, LaneRender.lua | a lane (look) |
| `lanes.<k>.showName` | Lanes | Icons | Icons | bool |  | LaneRender.lua | a lane (look) |
| `lanes.<k>.border` | Lanes | Icons | Border | bool | composed | LaneAnchor.lua, LaneRender.lua | a lane (look) |
| `lanes.<k>.borderTexture` | Lanes | Icons | Border | string | disabledIf, composed | LaneRender.lua | a lane (look) |
| `lanes.<k>.borderSize` | Lanes | Icons | Border | number | disabledIf, composed | LaneRender.lua | a lane (look) |
| `lanes.<k>.borderColor` | Lanes | Icons | Border | color | composed | LaneRender.lua | a lane (look) |
| `lanes.<k>.borderClassColor` | Lanes | Icons | Border | bool | composed | LaneRender.lua | a lane (look) |
| `lanes.<k>.borderTextureFromSkin` | Lanes | Icons | Border | bool | composed | LaneRender.lua | a lane (look) |
| `lanes.<k>.borderColorFromSkin` | Lanes | Icons | Border | bool |  | LaneRender.lua (key .. "FromSkin") | a lane (look) |
| `lanes.<k>.glowLongCD` | Lanes | Icons | Glow | bool |  | LaneRender.lua | a lane (look) |
| `lanes.<k>.glowMinCD` | Lanes | Icons | Glow | number |  | LaneRender.lua | a lane (look) |
| `lanes.<k>.glowColor` | Lanes | Icons | Glow | color | composed | LaneRender.lua | a lane (look) |
| `lanes.<k>.glowClassColor` | Lanes | Icons | Glow | bool | composed | LaneRender.lua | a lane (look) |
| `lanes.<k>.glowColorFromSkin` | Lanes | Icons | Glow | bool |  | LaneRender.lua (key .. "FromSkin") | a lane (look) |
| `lanes.<k>.background` | Lanes | Background and border | Background | bool |  | LaneRender.lua | a lane (look) |
| `lanes.<k>.bgTexture` | Lanes | Background and border | Background | string | disabledIf | core/Database.lua | a lane (look) |
| `lanes.<k>.bgTextureFromSkin` | Lanes | Background and border | Background | bool |  | core/Database.lua | a lane (look) |
| `lanes.<k>.bgColor` | Lanes | Background and border | Background | color | composed | LaneRender.lua | a lane (look) |
| `lanes.<k>.bgClassColor` | Lanes | Background and border | Background | bool | composed | LaneRender.lua | a lane (look) |
| `lanes.<k>.bgColorFromSkin` | Lanes | Background and border | Background | bool |  | LaneRender.lua (key .. "FromSkin") | a lane (look) |
| `lanes.<k>.padding` | Lanes | Background and border | Background | number |  | LaneLayout.lua, LaneRender.lua | a lane (look) |
| `lanes.<k>.laneBorder` | Lanes | Background and border | Border | bool | disabledIf, composed | LaneRender.lua | a lane (look) |
| `lanes.<k>.laneBorderTexture` | Lanes | Background and border | Border | string | disabledIf, composed | LaneRender.lua | a lane (look) |
| `lanes.<k>.laneBorderSize` | Lanes | Background and border | Border | number | disabledIf, composed | LaneRender.lua | a lane (look) |
| `lanes.<k>.laneBorderColor` | Lanes | Background and border | Border | color | composed | LaneRender.lua | a lane (look) |
| `lanes.<k>.laneBorderClassColor` | Lanes | Background and border | Border | bool | composed | LaneRender.lua | a lane (look) |
| `lanes.<k>.laneBorderTextureFromSkin` | Lanes | Background and border | Border | bool | composed | LaneRender.lua | a lane (look) |
| `lanes.<k>.laneBorderColorFromSkin` | Lanes | Background and border | Border | bool |  | LaneRender.lua (key .. "FromSkin") | a lane (look) |
| `lanes.<k>.ticks` | Lanes | Ticks and labels | Ticks | bool |  | LaneLayout.lua, LaneRender.lua | a lane (look) |
| `lanes.<k>.tickSpacing` | Lanes | Ticks and labels | Ticks | string |  | LaneLayout.lua, LaneRender.lua | a lane (look) |
| `lanes.<k>.tickWidth` | Lanes | Ticks and labels | Ticks | number |  | LaneRender.lua | a lane (look) |
| `lanes.<k>.tickColor` | Lanes | Ticks and labels | Ticks | color | composed | core/Database.lua | a lane (look) |
| `lanes.<k>.tickClassColor` | Lanes | Ticks and labels | Ticks | bool | composed | LaneRender.lua | a lane (look) |
| `lanes.<k>.tickColorFromSkin` | Lanes | Ticks and labels | Ticks | bool | composed | core/Database.lua | a lane (look) |
| `lanes.<k>.now` | Lanes | Ticks and labels | Now line | bool |  | core/Database.lua | a lane (look) |
| `lanes.<k>.nowColor` | Lanes | Ticks and labels | Now line | color | composed | core/Database.lua | a lane (look) |
| `lanes.<k>.nowClassColor` | Lanes | Ticks and labels | Now line | bool | composed | LaneRender.lua | a lane (look) |
| `lanes.<k>.nowColorFromSkin` | Lanes | Ticks and labels | Now line | bool | composed | core/Database.lua | a lane (look) |
| `lanes.<k>.label` | Lanes | Ticks and labels | Label | bool |  | LaneCasts.lua, LaneIgnore.lua, LaneRender.lua, LaneVisibility.lua | a lane (look) |
| `lanes.<k>.labelPosition` | Lanes | Ticks and labels | Label | string |  | LaneRender.lua | a lane (look) |
| `lanes.<k>.labelText` | Lanes | Ticks and labels | Label | string |  | LaneCasts.lua, LaneRender.lua | a lane (look) |
| `lanes.<k>.labelFont` | Lanes | Ticks and labels | Label font | string | disabledIf, composed | LaneRender.lua | a lane (look) |
| `lanes.<k>.labelSize` | Lanes | Ticks and labels | Label font | number | composed | LaneRender.lua | a lane (look) |
| `lanes.<k>.labelColor` | Lanes | Ticks and labels | Label font | color | composed | LaneRender.lua | a lane (look) |
| `lanes.<k>.labelClassColor` | Lanes | Ticks and labels | Label font | bool | composed | LaneRender.lua | a lane (look) |
| `lanes.<k>.labelOutline` | Lanes | Ticks and labels | Label font | string | composed | LaneRender.lua | a lane (look) |
| `lanes.<k>.labelShadow` | Lanes | Ticks and labels | Label font | bool | disabledIf, composed | LaneRender.lua | a lane (look) |
| `lanes.<k>.labelFontFromSkin` | Lanes | Ticks and labels | Label font | bool | composed | LaneRender.lua | a lane (look) |
| `lanes.<k>.labelColorFromSkin` | Lanes | Ticks and labels | Label font | bool |  | LaneRender.lua (key .. "FromSkin") | a lane (look) |
| `lanes.<k>.labelShadowFromSkin` | Lanes | Ticks and labels | Label font | bool |  | LaneRender.lua | a lane (look) |
| `lanes.<k>.visibility.show` | Lanes | Visibility | When | string |  | LaneVisibility.lua | decision: when a lane shows |
| `lanes.<k>.visibility.hideAfter` | Lanes | Visibility | When | number |  | LaneVisibility.lua | decision: when a lane shows |
| `lanes.<k>.visibility.alphaCombat` | Lanes | Visibility | When | number |  | LaneVisibility.lua | decision: when a lane shows |
| `lanes.<k>.visibility.alphaOOC` | Lanes | Visibility | When | number |  | LaneVisibility.lua | decision: when a lane shows |
| `lanes.<k>.visibility.where.world` | Lanes | Visibility | Where | bool |  | LaneVisibility.lua | decision: when a lane shows |
| `lanes.<k>.visibility.where.dungeon` | Lanes | Visibility | Where | bool |  | LaneVisibility.lua | decision: when a lane shows |
| `lanes.<k>.visibility.where.raid` | Lanes | Visibility | Where | bool |  | LaneVisibility.lua | decision: when a lane shows |
| `lanes.<k>.visibility.where.delve` | Lanes | Visibility | Where | bool | clients=retail, Retail only | LaneVisibility.lua | decision: when a lane shows |
| `lanes.<k>.visibility.where.bg` | Lanes | Visibility | Where | bool |  | LaneAnchor.lua, LaneRender.lua, LaneVisibility.lua | decision: when a lane shows |
| `lanes.<k>.visibility.where.arena` | Lanes | Visibility | Where | bool | clients=retail, Retail only | LaneVisibility.lua | decision: when a lane shows |
| `lanes.<k>.visibility.hideMounted` | Lanes | Visibility | Hide when | bool |  | LaneVisibility.lua | decision: when a lane shows |
| `lanes.<k>.visibility.hideVehicle` | Lanes | Visibility | Hide when | bool | clients=retail, Retail only | LaneVisibility.lua | decision: when a lane shows |
| `lanes.<k>.visibility.hidePetBattle` | Lanes | Visibility | Hide when | bool | clients=retail, Retail only | LaneVisibility.lua | decision: when a lane shows |
| `lanes.<k>.visibility.hideResting` | Lanes | Visibility | Hide when | bool |  | LaneVisibility.lua | decision: when a lane shows |
| `hud.show` | DPS HUD | Behavior | When it shows | string |  | Hud.lua | decision: when the DPS HUD opens and closes |
| `hud.openOnPull` | DPS HUD | Behavior | When it shows | bool |  | Hud.lua, Hud_Log.lua, core/Database.lua | decision: when the DPS HUD opens and closes |
| `hud.instancesOnly` | DPS HUD | Behavior | When it shows | bool |  | Hud.lua | decision: when the DPS HUD opens and closes |
| `hud.fadeAfter` | DPS HUD | Behavior | When it shows | number |  | Hud.lua, Hud_Chrome.lua | decision: when the DPS HUD opens and closes |
| `hud.holdOnMouse` | DPS HUD | Behavior | When it shows | bool |  | Hud.lua | decision: when the DPS HUD opens and closes |
| `hud.paceAgainst` | DPS HUD | Behavior | Pace | string |  | Hud.lua, Hud_Best.lua, Hud_States.lua | the HUD's pace bar (what it compares) |
| `hud.paceRange` | DPS HUD | Behavior | Pace | number |  | Hud_Best.lua | the HUD's pace bar (what it compares) |
| `hud.overCard` | DPS HUD | Behavior | Fight-over card | bool |  | Hud.lua, RaceWindow.lua | the HUD's fight-over card |
| `hud.showSkipReason` | DPS HUD | Behavior | Fight-over card | bool |  | Hud.lua | the HUD's fight-over card |
| `hud.refreshRate` | DPS HUD | Behavior | Refresh | number |  | Hud.lua, Meter.lua, RaceClock.lua, RaceWindow.lua, core/Constants.lua, core/PerfSetup.lua | the DPS HUD and the Race window (redraw rate) |
| `hud.layout.clock` | DPS HUD | Layout | Parts | bool |  | Hud_States.lua | the DPS HUD (look) |
| `hud.layout.target` | DPS HUD | Layout | Parts | bool |  | Hud_States.lua | the DPS HUD (look) |
| `hud.layout.figures` | DPS HUD | Layout | Parts | bool |  | Hud_States.lua | the DPS HUD (look) |
| `hud.layout.pace` | DPS HUD | Layout | Parts | bool |  | Hud_States.lua | the DPS HUD (look) |
| `hud.layout.chart` | DPS HUD | Layout | Parts | bool |  | Hud_States.lua | the DPS HUD (look) |
| `hud.layout.spells` | DPS HUD | Layout | Parts | bool |  | Hud_States.lua | the DPS HUD (look) |
| `hud.bars` | DPS HUD | Layout | Size | number |  | Hud.lua, Hud_Breakdown.lua, Hud_States.lua, Sizing.lua | the DPS HUD (look) |
| `hud.width` | DPS HUD | Layout | Size | number |  | Hud.lua, Sizing.lua, core/Database.lua | the DPS HUD (look) |
| `hud.scale` | DPS HUD | Layout | Size | number |  | Hud.lua, RaceWindow.lua | the DPS HUD (look) |
| `hud.clock.font` | DPS HUD | Clock and figures | Clock font | string | disabledIf, composed | Hud_States.lua, core/Database.lua | the DPS HUD (look) |
| `hud.clock.fontSize` | DPS HUD | Clock and figures | Clock font | number | composed | Hud_States.lua | the DPS HUD (look) |
| `hud.clock.fontColor` | DPS HUD | Clock and figures | Clock font | color | composed | Hud_Appearance.lua | the DPS HUD (look) |
| `hud.clock.useClassColorFont` | DPS HUD | Clock and figures | Clock font | bool | composed | Hud_Appearance.lua | the DPS HUD (look) |
| `hud.clock.fontFlags` | DPS HUD | Clock and figures | Clock font | string | composed | core/Database.lua | the DPS HUD (look) |
| `hud.clock.fontShadow` | DPS HUD | Clock and figures | Clock font | bool | disabledIf, composed | Hud_Appearance.lua | the DPS HUD (look) |
| `hud.clock.fontFromSkin` | DPS HUD | Clock and figures | Clock font | bool | composed | Hud_Appearance.lua (composed key, built by name) | the DPS HUD (look) |
| `hud.clock.fontColorFromSkin` | DPS HUD | Clock and figures | Clock font | bool |  | Hud_Appearance.lua | the DPS HUD (look) |
| `hud.clock.fontShadowFromSkin` | DPS HUD | Clock and figures | Clock font | bool |  | Hud_Appearance.lua | the DPS HUD (look) |
| `hud.figures.font` | DPS HUD | Clock and figures | Figures font | string | disabledIf, composed | Hud_Appearance.lua, Style.lua | the DPS HUD (look) |
| `hud.figures.fontSize` | DPS HUD | Clock and figures | Figures font | number | composed | Hud_Appearance.lua, Hud_States.lua, LogTable_View.lua, Style.lua | the DPS HUD (look) |
| `hud.figures.fontColor` | DPS HUD | Clock and figures | Figures font | color | composed | Hud_Appearance.lua | the DPS HUD (look) |
| `hud.figures.useClassColorFont` | DPS HUD | Clock and figures | Figures font | bool | composed | Hud_Appearance.lua | the DPS HUD (look) |
| `hud.figures.fontFlags` | DPS HUD | Clock and figures | Figures font | string | composed | Hud_Appearance.lua | the DPS HUD (look) |
| `hud.figures.fontShadow` | DPS HUD | Clock and figures | Figures font | bool | disabledIf, composed | Hud_Appearance.lua | the DPS HUD (look) |
| `hud.figures.fontFromSkin` | DPS HUD | Clock and figures | Figures font | bool | composed | Hud_Appearance.lua (composed key, built by name) | the DPS HUD (look) |
| `hud.figures.fontColorFromSkin` | DPS HUD | Clock and figures | Figures font | bool |  | Hud_Appearance.lua | the DPS HUD (look) |
| `hud.figures.fontShadowFromSkin` | DPS HUD | Clock and figures | Figures font | bool |  | Hud_Appearance.lua | the DPS HUD (look) |
| `hud.figures.overColor` | DPS HUD | Clock and figures | Fight-over card | color | composed | Hud_States.lua | the DPS HUD (look) |
| `hud.figures.useClassColorOverColor` | DPS HUD | Clock and figures | Fight-over card | bool | composed | Hud_Appearance.lua (composed key, built by name) | the DPS HUD (look) |
| `hud.figures.overColorMatchDamage` | DPS HUD | Clock and figures | Fight-over card | bool |  | Hud_States.lua | the DPS HUD (look) |
| `hud.figures.boxBg` | DPS HUD | Clock and figures | Box background | color | composed | Hud_Appearance.lua | the DPS HUD (look) |
| `hud.figures.useClassColorBoxBg` | DPS HUD | Clock and figures | Box background | bool | composed | Hud_Appearance.lua (composed key, built by name) | the DPS HUD (look) |
| `hud.figures.boxBgFromSkin` | DPS HUD | Clock and figures | Box background | bool |  | Hud_Appearance.lua (composed key, built by name) | the DPS HUD (look) |
| `hud.figures.boxBorder` | DPS HUD | Clock and figures | Box border | color | composed | Hud_Appearance.lua | the DPS HUD (look) |
| `hud.figures.useClassColorBoxBorder` | DPS HUD | Clock and figures | Box border | bool | composed | Hud_Appearance.lua (composed key, built by name) | the DPS HUD (look) |
| `hud.figures.boxBorderFromSkin` | DPS HUD | Clock and figures | Box border | bool |  | Hud_Appearance.lua (composed key, built by name) | the DPS HUD (look) |
| `hud.chart.height` | DPS HUD | Damage chart | Size | number |  | Hud_Chart.lua | the DPS HUD (look) |
| `hud.chart.columns` | DPS HUD | Damage chart | Size | number |  | Hud_Chart.lua, Slices.lua | the DPS HUD (look) |
| `hud.chart.barTexture` | DPS HUD | Damage chart | Columns | string | disabledIf, composed | Hud_Appearance.lua | the HUD and the Results detail's charts |
| `hud.chart.barAlpha` | DPS HUD | Damage chart | Columns | number | composed | Hud_Appearance.lua | the HUD and the Results detail's charts |
| `hud.chart.barColor` | DPS HUD | Damage chart | Columns | color | composed | Hud_Appearance.lua | the HUD and the Results detail's charts |
| `hud.chart.useClassColorBar` | DPS HUD | Damage chart | Columns | bool | composed | Hud_Appearance.lua | the DPS HUD (look) |
| `hud.chart.barTextureFromSkin` | DPS HUD | Damage chart | Columns | bool | composed | Hud_Appearance.lua | the HUD and the Results detail's charts |
| `hud.chart.bestColor` | DPS HUD | Damage chart | Lines | color | composed | Hud_Chart.lua, core/Database.lua | the DPS HUD (look) |
| `hud.chart.useClassColorBestColor` | DPS HUD | Damage chart | Lines | bool | composed | Hud_Appearance.lua (composed key, built by name) | the DPS HUD (look) |
| `hud.chart.bestColorFromSkin` | DPS HUD | Damage chart | Lines | bool | composed | Hud_Chart.lua, core/Database.lua | the DPS HUD (look) |
| `hud.chart.zeroLine` | DPS HUD | Damage chart | Lines | bool |  | Hud_Chart.lua | the DPS HUD (look) |
| `hud.chart.cooldowns` | DPS HUD | Damage chart | Cooldowns | bool |  | Hud_Chart.lua | the DPS HUD (look) |
| `hud.chart.cooldownMin` | DPS HUD | Damage chart | Cooldowns | number |  | Hud_Chart.lua | the DPS HUD (look) |
| `hud.spells.rowHeight` | DPS HUD | Spell rows | Size | number |  | Hud_Breakdown.lua | the DPS HUD (look) |
| `hud.spells.icons` | DPS HUD | Spell rows | Icons | bool |  | Hud_Breakdown.lua | the DPS HUD (look) |
| `hud.spells.paw` | DPS HUD | Spell rows | Icons | bool |  | Hud_Breakdown.lua, LogTable.lua | the HUD's spell rows and the Combat Sequence's pet casts |
| `hud.spells.barTexture` | DPS HUD | Spell rows | Player bars | string | disabledIf, composed | Hud_Appearance.lua | the HUD and the Results detail's charts |
| `hud.spells.barAlpha` | DPS HUD | Spell rows | Player bars | number | composed | Hud_Appearance.lua | the HUD and the Results detail's charts |
| `hud.spells.barColor` | DPS HUD | Spell rows | Player bars | color | composed | Hud_Appearance.lua | the HUD and the Results detail's charts |
| `hud.spells.useClassColorBar` | DPS HUD | Spell rows | Player bars | bool | composed | Hud_Appearance.lua | the DPS HUD (look) |
| `hud.spells.barTextureFromSkin` | DPS HUD | Spell rows | Player bars | bool | composed | Hud_Appearance.lua | the HUD and the Results detail's charts |
| `hud.spells.petColor` | DPS HUD | Spell rows | Pet bars | color | composed | Hud_Appearance.lua, Hud_Breakdown.lua, LogTable.lua | the HUD's spell rows and the Combat Sequence's pet casts |
| `hud.spells.useClassColorPetColor` | DPS HUD | Spell rows | Pet bars | bool | composed | Hud_Appearance.lua (composed key, built by name) | the DPS HUD (look) |
| `hud.spells.borderShow` | DPS HUD | Spell rows | Bar border | bool | disabledIf, composed | Hud_Appearance.lua | the HUD's spell rows and the Results fight detail |
| `hud.spells.borderStyle` | DPS HUD | Spell rows | Bar border | string | disabledIf, composed | core/Database.lua | the HUD's spell rows and the Results fight detail |
| `hud.spells.borderSize` | DPS HUD | Spell rows | Bar border | number | disabledIf, composed | Hud_Appearance.lua, Style.lua | the HUD's spell rows and the Results fight detail |
| `hud.spells.borderColor` | DPS HUD | Spell rows | Bar border | color | composed | core/Database.lua | the HUD's spell rows and the Results fight detail |
| `hud.spells.useClassColorBorder` | DPS HUD | Spell rows | Bar border | bool | composed | Hud_Appearance.lua | the DPS HUD (look) |
| `hud.spells.borderStyleFromSkin` | DPS HUD | Spell rows | Bar border | bool | composed | core/Database.lua | the HUD's spell rows and the Results fight detail |
| `hud.spells.borderColorFromSkin` | DPS HUD | Spell rows | Bar border | bool |  | core/Database.lua | the HUD's spell rows and the Results fight detail |
| `hud.spells.font` | DPS HUD | Spell rows | Row font | string | disabledIf, composed | Hud_Appearance.lua, Style.lua | the DPS HUD (look) |
| `hud.spells.fontSize` | DPS HUD | Spell rows | Row font | number | composed | Hud_Appearance.lua, Hud_States.lua, LogTable_View.lua, Style.lua | the DPS HUD (look) |
| `hud.spells.fontColor` | DPS HUD | Spell rows | Row font | color | composed | Hud_Appearance.lua | the DPS HUD (look) |
| `hud.spells.useClassColorFont` | DPS HUD | Spell rows | Row font | bool | composed | Hud_Appearance.lua | the DPS HUD (look) |
| `hud.spells.fontFlags` | DPS HUD | Spell rows | Row font | string | composed | Hud_Appearance.lua | the DPS HUD (look) |
| `hud.spells.fontShadow` | DPS HUD | Spell rows | Row font | bool | disabledIf, composed | Hud_Appearance.lua | the DPS HUD (look) |
| `hud.spells.fontFromSkin` | DPS HUD | Spell rows | Row font | bool | composed | Hud_Appearance.lua (composed key, built by name) | the DPS HUD (look) |
| `hud.spells.fontColorFromSkin` | DPS HUD | Spell rows | Row font | bool |  | Hud_Appearance.lua | the DPS HUD (look) |
| `hud.spells.fontShadowFromSkin` | DPS HUD | Spell rows | Row font | bool |  | Hud_Appearance.lua | the DPS HUD (look) |
| `hud.window.titleBar` | DPS HUD | Window | Title bar and footer | bool |  | Hud.lua, LogWindow.lua, RaceWindow.lua | the DPS HUD (look) |
| `hud.window.title` | DPS HUD | Window | Title bar and footer | bool |  | Hud.lua, LogWindow.lua, RaceWindow.lua | the DPS HUD (look) |
| `hud.window.footer` | DPS HUD | Window | Title bar and footer | bool |  | Hud.lua, LogWindow.lua, RaceWindow.lua | the DPS HUD (look) |
| `hud.window.bg` | DPS HUD | Window | Background | color | composed | Hud_Appearance.lua, Hud_Chart.lua, LogTable_View.lua, RaceWindow_States.lua, Results_De... | the DPS HUD (look) |
| `hud.window.useClassColorBg` | DPS HUD | Window | Background | bool | composed | Hud_Appearance.lua (composed key, built by name) | the DPS HUD (look) |
| `hud.window.bgFromSkin` | DPS HUD | Window | Background | bool |  | Hud_Appearance.lua (composed key, built by name) | the DPS HUD (look) |
| `hud.window.border` | DPS HUD | Window | Border | color | composed | Hud_Appearance.lua, Hud_States.lua, RaceWindow_States.lua, Style.lua | the DPS HUD (look) |
| `hud.window.useClassColorBorder` | DPS HUD | Window | Border | bool | composed | Hud_Appearance.lua | the DPS HUD (look) |
| `hud.window.borderFromSkin` | DPS HUD | Window | Border | bool |  | Hud_Appearance.lua (composed key, built by name) | the DPS HUD (look) |
| `hud.position.point` | DPS HUD | Window | Position | string |  | Hud.lua, RaceWindow.lua | the DPS HUD (look) |
| `hud.position.relPoint` | DPS HUD | Window | Position | string |  | Hud.lua, RaceWindow.lua | the DPS HUD (look) |
| `hud.position.x` | DPS HUD | Window | Position | number | composed | Hud.lua, Hud_Chart.lua, LogTable_View.lua, RaceWindow.lua, RaceWindow_Best.lua, RaceWin... | the DPS HUD (look) |
| `hud.position.y` | DPS HUD | Window | Position | number | composed | Hud.lua, Hud_States.lua, RaceWindow.lua, RaceWindow_States.lua | the DPS HUD (look) |
| `hud.window.strata` | DPS HUD | Window | Layer | string |  | Hud.lua, Hud_Appearance.lua | the DPS HUD (look) |
| `hud.window.alpha` | DPS HUD | Window | Layer | number |  | Hud.lua, Hud_Appearance.lua | the DPS HUD (look) |
| `sequence.enabled` | Combat Sequence | Combat Sequence | Combat Sequence | bool |  | CombatLog.lua, Hud.lua, Hud_Log.lua | the Combat Sequence (switch, where it lives) |
| `sequence.drawer.shown` | Combat Sequence | Combat Sequence | Combat Sequence | bool |  | Hud_Log.lua, LogTable.lua, LogWindow.lua | the Combat Sequence (switch, where it lives) |
| `sequence.home` | Combat Sequence | Combat Sequence | Where it lives | string |  | Hud_Log.lua, LogTable.lua, LogWindow.lua | the Combat Sequence (switch, where it lives) |
| `sequence.drawer.chips` | Combat Sequence | Docked drawer | Docked drawer | bool |  | Hud_Log.lua, LogTable.lua | the docked drawer in the HUD |
| `sequence.drawer.rows` | Combat Sequence | Docked drawer | Docked drawer | number |  | Hud.lua, Hud_Log.lua | the docked drawer in the HUD |
| `sequence.window.chips` | Combat Sequence | Detached window | Filter chips | bool |  | LogWindow.lua | the detached Combat Sequence window |
| `sequence.window.fill` | Combat Sequence | Detached window | Rows | bool |  | LogWindow.lua | the detached Combat Sequence window |
| `sequence.window.rows` | Combat Sequence | Detached window | Rows | number | disabledIf | LogWindow.lua | the detached Combat Sequence window |
| `sequence.window.locked` | Combat Sequence | Detached window | Place | bool |  | LogWindow.lua | the detached Combat Sequence window |
| `sequence.window.scale` | Combat Sequence | Detached window | Look | number |  | LogWindow.lua | the detached Combat Sequence window |
| `sequence.window.alpha` | Combat Sequence | Detached window | Look | number |  | LogWindow.lua | the detached Combat Sequence window |
| `sequence.view.sort` | Combat Sequence | Order and display | Order | string |  | Hud_Log.lua, LogTable.lua, LogTable_View.lua, LogWindow.lua, Results_Log.lua | the drawer, the window and the Results section (look) |
| `sequence.view.throttle` | Combat Sequence | Order and display | Order | string |  | Hud_Log.lua, LogTable.lua, LogWindow.lua | the drawer, the window and the Results section (look) |
| `sequence.view.throttleMs` | Combat Sequence | Order and display | Order | number | disabledIf | Hud_Log.lua, LogTable.lua, LogWindow.lua | the drawer, the window and the Results section (look) |
| `sequence.view.fontSize` | Combat Sequence | Order and display | Size | number |  | LogTable_View.lua, Style.lua | the drawer, the window and the Results section (look) |
| `sequence.view.rowHeight` | Combat Sequence | Order and display | Size | number |  | LogTable_View.lua | the drawer, the window and the Results section (look) |
| `sequence.view.timeFormat` | Combat Sequence | Order and display | Time | string |  | LogTable.lua, Results_Log.lua | the drawer, the window and the Results section (look) |
| `sequence.view.columns.info` | Combat Sequence | Order and display | Columns | bool |  | CombatLog.lua, LogTable.lua, LogTable_View.lua | the drawer, the window and the Results section (look) |
| `sequence.view.columns.spell` | Combat Sequence | Order and display | Columns | bool |  | CombatLog.lua, LogTable.lua, LogTable_View.lua | the drawer, the window and the Results section (look) |
| `sequence.show.casts` | Combat Sequence | What to show | Events | bool |  | CombatLog.lua, LogTable.lua | the live drawer and window (filter) |
| `sequence.show.petCasts` | Combat Sequence | What to show | Events | bool |  | CombatLog.lua, LogTable.lua | the live drawer and window (filter) |
| `sequence.show.playerBuffs` | Combat Sequence | What to show | Events | bool |  | CombatLog.lua, LogTable.lua | the live drawer and window (filter) |
| `sequence.show.playerDebuffs` | Combat Sequence | What to show | Events | bool |  | CombatLog.lua, LogTable.lua | the live drawer and window (filter) |
| `sequence.show.targetDebuffs` | Combat Sequence | What to show | Events | bool |  | CombatLog.lua, LogTable.lua | the live drawer and window (filter) |
| `sequence.show.deaths` | Combat Sequence | What to show | Events | bool |  | Results_Log.lua | the live drawer and window (filter) |
| `sequence.show.autoAttacks` | Combat Sequence | What to show | Filters | bool |  | LogTable.lua | the live drawer and window (filter) |
| `sequence.view.washes` | Combat Sequence | Colors | Color-blind safety | bool |  | LogTable.lua, Results_Log.lua | the drawer, the window and the Results section (look) |
| `sequence.store.enabled` | Combat Sequence | Storage | Storage | bool |  | CombatLog.lua | data: what each fight saves |
| `sequence.store.lines` | Combat Sequence | Storage | Storage | number |  | core/Constants.lua | data: what each fight saves |
| `sequence.store.fights` | Combat Sequence | Storage | Storage | number |  | Retention.lua, core/Constants.lua | data: what each fight saves |
| `sequence.store.categories.casts` | Combat Sequence | Storage | Saved | bool |  | CombatLog.lua, LogTable.lua | data: what each fight saves |
| `sequence.store.categories.petCasts` | Combat Sequence | Storage | Saved | bool |  | CombatLog.lua, LogTable.lua | data: what each fight saves |
| `sequence.store.categories.playerBuffs` | Combat Sequence | Storage | Saved | bool |  | CombatLog.lua, LogTable.lua | data: what each fight saves |
| `sequence.store.categories.playerDebuffs` | Combat Sequence | Storage | Saved | bool |  | CombatLog.lua, LogTable.lua | data: what each fight saves |
| `sequence.store.categories.targetDebuffs` | Combat Sequence | Storage | Saved | bool |  | CombatLog.lua, LogTable.lua | data: what each fight saves |
| `sequence.store.categories.deaths` | Combat Sequence | Storage | Saved | bool |  | CombatLog.lua, Results_Log.lua | data: what each fight saves |
| `sequence.results.jumpToCast` | Combat Sequence | Results | Combat Sequence section | bool |  | Results_Log.lua | the Results window's Combat Sequence section |
| `sequence.results.chips.casts` | Combat Sequence | Results | Chips each fight opens on | bool |  | CombatLog.lua, LogTable.lua | the Results window's Combat Sequence section |
| `sequence.results.chips.pet` | Combat Sequence | Results | Chips each fight opens on | bool |  | CombatLog.lua, LogTable.lua | the Results window's Combat Sequence section |
| `sequence.results.chips.buffs` | Combat Sequence | Results | Chips each fight opens on | bool |  | LogTable.lua | the Results window's Combat Sequence section |
| `sequence.results.chips.debuffs` | Combat Sequence | Results | Chips each fight opens on | bool |  | LogTable.lua | the Results window's Combat Sequence section |
| `history.minLength` | History | Recording filters | Which fights | number |  | Filters.lua, Hud.lua | decision: which fights are stored |
| `history.bossesOnly` | History | Recording filters | Which fights | bool |  | Filters.lua | decision: which fights are stored |
| `history.content.raid` | History | Recording filters | Content to store | bool |  | Filters.lua (content[kind]) | decision: which fights are stored |
| `history.content.dungeon` | History | Recording filters | Content to store | bool |  | Filters.lua (content[kind]) | decision: which fights are stored |
| `history.content.mplus` | History | Recording filters | Content to store | bool | clients=retail, Retail only | Filters.lua (content[kind]) | decision: which fights are stored |
| `history.content.delve` | History | Recording filters | Content to store | bool | clients=retail, Retail only | Filters.lua (content[kind]) | decision: which fights are stored |
| `history.content.bg` | History | Recording filters | Content to store | bool |  | Filters.lua (content[kind]) | decision: which fights are stored |
| `history.content.arena` | History | Recording filters | Content to store | bool | clients=retail, Retail only | Filters.lua (content[kind]) | decision: which fights are stored |
| `history.content.world` | History | Recording filters | Content to store | bool |  | Filters.lua (content[kind]) | decision: which fights are stored |
| `history.content.dummy` | History | Recording filters | Content to store | bool |  | Filters.lua (content[kind]) | decision: which fights are stored |
| `history.content.scenario` | History | Recording filters | Content to store | bool |  | Filters.lua (content[kind]) | decision: which fights are stored |
| `history.days` | History | History | (none) | number |  | Results.lua, Retention.lua | data: how long fights are kept |
| `history.keepBests` | History | History | (none) | bool |  | Retention.lua | data: how long fights are kept |
| `history.maxFights` | History | History | (none) | number |  | Retention.lua | data: how long fights are kept |
| `results.scale` | History | Results window | Size | number |  | Results.lua, Results_Compare.lua, Results_Gear.lua, Results_Timeline.lua | the Results window |
| `results.rowHeight` | History | Results window | Size | number |  | Results.lua, Results_Table.lua | the Results window |
| `results.closeInCombat` | History | Results window | Behavior | bool |  | Results.lua | the Results window |
| `results.shareTalents` | History | Results window | Sharing | bool |  | Share.lua | the Results window |
| `results.timelineMarks` | History | Results window | Ability timeline | string |  | Results.lua, Results_Timeline.lua, Results_TimelineMarks.lua | the Results window |
| `global.usage.hidden` | History | Usage | (none) | string | skipRender | Usage.lua | data: the Results window's Usage list (account-wide) |
| `global.usage.hiddenSpells` | History | Usage | (none) | string | skipRender | Usage.lua | data: the Results window's Usage list (account-wide) |
| `dummies.custom` | History | Training dummies | (none) | string | skipRender | Dummies.lua | data and decision: what counts as a training dummy (recording, race auto-arm) |
| `toast.races` | History | New-best toast | (none) | bool | clients=retail, Retail only | BestToast.lua | the new-best toast |
| `toast.fights` | History | New-best toast | (none) | bool |  | BestToast.lua, Sim.lua | the new-best toast |
| `toast.sound` | History | New-best toast | (none) | bool |  | BestToast.lua | the new-best toast |
| `toast.soundKey` | History | New-best toast | (none) | string |  | BestToast.lua | the new-best toast |
| `toast.duration` | History | New-best toast | (none) | number |  | BestToast.lua | the new-best toast |
| `toast.scale` | History | New-best toast | (none) | number |  | BestToast.lua | the new-best toast |
| `race.enabled` | Race mode | Race | Race mode | bool | clients=retail, Retail only | Hud.lua, Race.lua, RaceWindow.lua | Race mode (switch, length) |
| `race.defaultLength` | Race mode | Race | Length | number | clients=retail, Retail only | RaceWindow.lua | Race mode (switch, length) |
| `race.autoShow` | Race mode | Race | Near a training dummy | bool | clients=retail, Retail only | AutoArm.lua, Hud.lua | decision: auto-show and auto-arm near a dummy |
| `race.autoShowHud` | Race mode | Race | Near a training dummy | bool | clients=retail, Retail only | AutoArm.lua, Hud.lua | decision: auto-show and auto-arm near a dummy |
| `race.autoArm` | Race mode | Race | Near a training dummy | bool | clients=retail, Retail only | AutoArm.lua | decision: auto-show and auto-arm near a dummy |
| `race.clock` | Race mode | Race | Clock | string | clients=retail, Retail only | RaceWindow.lua, RaceWindow_States.lua | the Race window's clock |
| `race.centerCountdown` | Race mode | Race | Countdown | bool | clients=retail, Retail only | Countdown.lua, core/CalloutSetup.lua | the call-out at the end of a race |
| `race.finalCountdown` | Race mode | Race | Countdown | number | clients=retail, Retail only | Countdown.lua | the call-out at the end of a race |
| `race.buzzer` | Race mode | Race | At the buzzer | bool | clients=retail, Retail only | Countdown.lua | the call-out at the end of a race |
| `race.hintDelay` | Race mode | Race | At the buzzer | number | clients=retail, Retail only | RaceWindow.lua, SimRace.lua | the Race window's sticky-combat hint |
| `race.grace` | Race mode | Race | Scoring rules | number | clients=retail, Retail only | MockRaces.lua, Race.lua, RaceWindow.lua, Results_RaceDetail.lua | decision: when a race is flagged |
| `race.restartGap` | Race mode | Race | Scoring rules | number | clients=retail, Retail only | MockRaces.lua, Race.lua | decision: when a race is flagged |
| `callout.font` | Race mode | callout | (none) | string | skipRender, clients=retail, Retail only | core/Database.lua | the race call-out (look and voice) |
| `callout.size` | Race mode | callout | (none) | number | skipRender, clients=retail, Retail only | LibKa0s-Callout-1.0 (core/CalloutSetup.lua's instance) | the race call-out (look and voice) |
| `callout.outline` | Race mode | callout | (none) | string | skipRender, clients=retail, Retail only | core/Database.lua | the race call-out (look and voice) |
| `callout.shadow` | Race mode | callout | (none) | bool | skipRender, disabledIf, clients=retail, Retail only | LibKa0s-Callout-1.0 (core/CalloutSetup.lua's instance) | the race call-out (look and voice) |
| `callout.fontShadowFromSkin` | Race mode | callout | (none) | bool | skipRender, clients=retail, Retail only | core/Database.lua | the race call-out (look and voice) |
| `callout.shadowX` | Race mode | callout | (none) | number | skipRender, disabledIf, clients=retail, Retail only | LibKa0s-Callout-1.0 (core/CalloutSetup.lua's instance) | the race call-out (look and voice) |
| `callout.shadowY` | Race mode | callout | (none) | number | skipRender, disabledIf, clients=retail, Retail only | LibKa0s-Callout-1.0 (core/CalloutSetup.lua's instance) | the race call-out (look and voice) |
| `callout.anim` | Race mode | callout | (none) | string | skipRender, clients=retail, Retail only | core/CalloutSetup.lua | the race call-out (look and voice) |
| `callout.hold` | Race mode | callout | (none) | number | skipRender, clients=retail, Retail only | core/CalloutSetup.lua | the race call-out (look and voice) |
| `callout.glow` | Race mode | callout | Glow | bool | skipRender, clients=retail, Retail only | core/Database.lua | the race call-out (look and voice) |
| `callout.glowCustom` | Race mode | callout | Glow | bool | skipRender, disabledIf, clients=retail, Retail only | LibKa0s-Callout-1.0 (core/CalloutSetup.lua's instance) | the race call-out (look and voice) |
| `callout.glowColor` | Race mode | callout | Glow | color | skipRender, clients=retail, Retail only | LibKa0s-Callout-1.0 (core/CalloutSetup.lua's instance) | the race call-out (look and voice) |
| `callout.useClassColorGlow` | Race mode | callout | Glow | bool | skipRender, clients=retail, Retail only | LibKa0s-Callout-1.0 (core/CalloutSetup.lua's instance) | the race call-out (look and voice) |
| `callout.glowColorFromSkin` | Race mode | callout | Glow | bool | skipRender, disabledIf, clients=retail, Retail only | LibKa0s-Callout-1.0 (core/CalloutSetup.lua's instance) | the race call-out (look and voice) |
| `callout.glowIntensity` | Race mode | callout | Glow | number | skipRender, disabledIf, clients=retail, Retail only | LibKa0s-Callout-1.0 (core/CalloutSetup.lua's instance) | the race call-out (look and voice) |
| `callout.glowThickness` | Race mode | callout | Glow | number | skipRender, disabledIf, clients=retail, Retail only | LibKa0s-Callout-1.0 (core/CalloutSetup.lua's instance) | the race call-out (look and voice) |
| `callout.glowX` | Race mode | callout | Glow | number | skipRender, disabledIf, clients=retail, Retail only | LibKa0s-Callout-1.0 (core/CalloutSetup.lua's instance) | the race call-out (look and voice) |
| `callout.glowY` | Race mode | callout | Glow | number | skipRender, disabledIf, clients=retail, Retail only | LibKa0s-Callout-1.0 (core/CalloutSetup.lua's instance) | the race call-out (look and voice) |
| `callout.colors.number` | Race mode | callout | Colors | color | skipRender, clients=retail, Retail only | LibKa0s-Callout-1.0 (core/CalloutSetup.lua's instance) | the race call-out (look and voice) |
| `callout.numberColorFromSkin` | Race mode | callout | Colors | bool | skipRender, clients=retail, Retail only | core/Database.lua | the race call-out (look and voice) |
| `callout.colors.info` | Race mode | callout | Colors | color | skipRender, clients=retail, Retail only | LibKa0s-Callout-1.0 (core/CalloutSetup.lua's instance) | the race call-out (look and voice) |
| `callout.colors.go` | Race mode | callout | Colors | color | skipRender, clients=retail, Retail only | LibKa0s-Callout-1.0 (core/CalloutSetup.lua's instance) | the race call-out (look and voice) |
| `callout.colors.stop` | Race mode | callout | Colors | color | skipRender, clients=retail, Retail only | LibKa0s-Callout-1.0 (core/CalloutSetup.lua's instance) | the race call-out (look and voice) |
| `callout.colors.warn` | Race mode | callout | Colors | color | skipRender, clients=retail, Retail only | LibKa0s-Callout-1.0 (core/CalloutSetup.lua's instance) | the race call-out (look and voice) |
| `callout.colors.error` | Race mode | callout | Colors | color | skipRender, clients=retail, Retail only | LibKa0s-Callout-1.0 (core/CalloutSetup.lua's instance) | the race call-out (look and voice) |
| `callout.voice` | Race mode | callout | (none) | string | skipRender, clients=retail, Retail only | core/CalloutSetup.lua | the race call-out (look and voice) |
| `callout.channel` | Race mode | callout | (none) | string | skipRender, clients=retail, Retail only | LibKa0s-Callout-1.0 (core/CalloutSetup.lua's instance) | the race call-out (look and voice) |
| `callout.speakFrom` | Race mode | callout | (none) | number | skipRender, clients=retail, Retail only | LibKa0s-Callout-1.0 (core/CalloutSetup.lua's instance) | the race call-out (look and voice) |
| `callout.ttsVoice` | Race mode | callout | (none) | number | skipRender, disabledIf, clients=retail, Retail only | LibKa0s-Callout-1.0 (core/CalloutSetup.lua's instance) | the race call-out (look and voice) |
| `callout.ttsRate` | Race mode | callout | (none) | number | skipRender, disabledIf, clients=retail, Retail only | LibKa0s-Callout-1.0 (core/CalloutSetup.lua's instance) | the race call-out (look and voice) |
| `callout.ttsVolume` | Race mode | callout | (none) | number | skipRender, disabledIf, clients=retail, Retail only | LibKa0s-Callout-1.0 (core/CalloutSetup.lua's instance) | the race call-out (look and voice) |
| `callout.play` | Race mode | callout | (none) | string | skipRender, session, clients=retail, Retail only | core/CalloutSetup.lua | the race call-out (look and voice) |
| `callout.unlocked` | Race mode | callout | (none) | bool | skipRender, session, clients=retail, Retail only | core/CalloutSetup.lua | the race call-out (look and voice) |
| `race.lateIgnore` | Race mode | Late-cast ignore list | (none) | string | skipRender, clients=retail, Retail only | LateIgnore.lua | decision: when a race is flagged |
| `raceWindow.attached` | Race mode | Race window | (none) | bool | clients=retail, Retail only | RaceWindow.lua | the Race window (place, size) |
| `raceWindow.side` | Race mode | Race window | (none) | string | clients=retail, Retail only | RaceWindow.lua | the Race window (place, size) |
| `raceWindow.matchHud` | Race mode | Race window | (none) | bool | clients=retail, Retail only | Hud.lua, RaceWindow.lua | the Race window (place, size) |
| `raceWindow.width` | Race mode | Race window | (none) | number | skipRender, clients=retail, Retail only | RaceWindow.lua | the Race window (place, size) |
| `raceWindow.height` | Race mode | Race window | (none) | number | skipRender, clients=retail, Retail only | RaceWindow.lua | the Race window (place, size) |

### Library drop-ins

| Drop-in | Where | Takes `page` / `group` / words from |
|---|---|---|
| `MasterControls` composer (OptionsComposeMaster) | General > Master controls | `page = "general"`, `prefix = "general."`. The group is the library's `H.MASTER_GROUP`. The words are the composer's, plus `notes.visibility`, `notes.scale`, `notes.alpha`, `notes.testMode`, `resetPositionTooltip`, and two `extra` rows in the host's own words (`settings/General.lua:56-93`) |
| `AppearanceTab` / `AppearanceRows` (OptionsAppearance) | General > Skin | The library's label *Skin* and its key `Appearance` (`NS.SKIN_TAB_KEY`). The `skin.*` rows are `skipRender` and the library draws them. `general.fontScale` is the host's row, drawn under them (`settings/General.lua:157-235`) |
| `KeybindingsTab` (OptionsKeybinds) | General > Keybindings, last | `NS.BINDINGS`. The library's intro sentence (`settings/General.lua:239`) |
| `ColorPair`, `FontGroup`, `BorderGroup`, `BarGroup`, `PositionBlock` (OptionsCompose) | Lanes and DPS HUD tabs | Each takes the host's `page`, `group` and `subgroup` through `spec()` (`settings/Lanes.lua:147-150`, `settings/Hud.lua:111-115`). The words are the composer's. The `<key>FromSkin` companions are the host's own `extra` rows |
| `Callout:SettingsTab` and `SchemaRows` (LibKa0s-Callout-1.0) | Race mode > Callout | `page = "race"`. Every row is regrouped to `callout` and made `skipRender` (`settings/Race.lua:214-224`). The tab label *Callout* and the side tabs *Look* and *Sound* are the library's words |

### Host tabs, hooks and Defaults

| Page | `opts.tabs` | `afterGroup` / `beforeGroup` | Banner | Defaults tooltip |
|---|---|---|---|---|
| General | `LOOK_TAB` in the Appearance group's place; `KeybindingsTab` last (`settings/General.lua:225-239`) | afterGroup `Master controls` = the composer's tail (the reset pair) | none | "Restore every General setting on this profile to its addon default: Master controls and the skin." + `KEYBINDS_UNCHANGED` |
| Lanes | `GENERAL_TAB` in the General group's place (draws the rows, then a session *Unlock the lanes* row that is not a schema row, the link note, Copy from / Reset lane… / Preview lane); `IGNORE_TAB` last (`settings/Lanes.lua:536-598`) | none | the lane picker (`PageBanner`) | "Restore every setting of both lanes on this profile to its addon default, their ignore lists included." |
| DPS HUD | none | none | none | "Restore every DPS HUD setting on this profile to its addon default." |
| Combat Sequence | none | none | none | "Restore every Combat Sequence setting on this profile to its addon default." |
| History | none | after `History` (readout, *Purge history…*), `Usage` (two ID lists), `Training dummies` (Add your target, ID list, built-ins, Reset list), `New-best toast` (*Test toast*); before `Recording filters` (a note) (`settings/History.lua:404-411`) | none | "… your training dummies among them, and empty the account-wide hidden items. Stored fights are not touched." |
| Race mode | the Callout tab, keyed by group `callout` (`settings/Race.lua:315`) | after `Late-cast ignore list` (blurb, ID list, Reset list); before `Race` (a history note) | none | "… the late-cast ignore list and the call-out's look and voice among them. Saved races are not touched." |

No page is registered inside an `if Library then … end`. Race mode's file returns early on WoW
Forever (`settings/Race.lua:53`), which is a client gate (clients-§4) and not a library gate.

### Duplicates

- **The lanes' lock is drawn twice, on two pages, in opposite senses.**
  - General > Master controls > *Lock the lanes* is stored at `general.lanesLocked`
    (`settings/General.lua:88-91`). It keeps Edit Mode from showing the move boxes, and its
    reaction `NS.ApplyLanesLocked` also calls `LaneAnchor.SetUnlocked(not locked)`
    (`modules/LaneAnchor.lua:441-443`).
  - Lanes > General > *Unlock the lanes* is a session checkbox that is not a schema row. It sets
    only `LaneAnchor.SetUnlocked` (`settings/Lanes.lua:536-541`).
  - The second row's tooltip says it does what `/ct lanes unlock` does. It no longer does:
    `/ct lanes unlock` writes `general.lanesLocked` as well (`settings/Slash.lua:306-309`).
  - `git log -S UNLOCK_ROW` finds the Lanes row in the first Lanes page (`f9460e6`, 2026-11-10).
    The stored lock came fifteen days later with owner feedback item 15 (`47ec5ab`, CLF-3,
    2026-11-25). No ruling keeps both. One predates the other.
- No other control is drawn on two pages. There is one Keybindings tab, on General.

### Location strings and dependent-row tails

| String | Where | Today |
|---|---|---|
| "…Reset position (General > Master controls) puts it back." | `locales/enUS.lua:1254`, *Test toast* tooltip | The addon also has a General **tab** (Lanes), so options-ui-§21 wants "the General page > Master controls" |
| "…General > Master controls' Lock frame locks it too." | `locales/enUS.lua:1354`, *Lock the window* tooltip | Same |
| "…Lock frame on the General page holds it in place." | `locales/enUS_Race.lua:127`, *Attach to the DPS HUD* | Right as worded |
| "…How many rows show is Layout > Spell bars." | `locales/enUS.lua:512`, *Row height (px)* | Has no page: "DPS HUD > Layout > Spell bars" |
| "…only the ones that pass History > Recording filters are stored." | `locales/enUS.lua:633` | Right |
| "Center-screen countdown off. Turn it back on in Race mode > Race > Countdown." | `core/CalloutSetup.lua:71` (chat route line) | Moves if the Race tab moves |
| "The race's clock. Race mode > Race clock picks what shows here." | `modules/RaceWindow_States.lua:146` (help tip) | Names no tab. The row is on the Race tab |

Dependent rows that already name their parent: *Show why a fight was not saved* ("Needs Show
fight-over card."), *Shortest cooldown* ("Needs Show cooldown icons."), *Show title* ("Needs Show
title bar."), *Rows shown* (detached window) and *N (ms)*. Each parent is on the same tab. *Show DPS
HUD in combat* (General) depends on *Show the HUD* = *On each fight's first hit* (DPS HUD > Behavior)
and does not say so (`modules/Hud.lua:256-265`).

## 1.2 The renderer's rules, read from LibKa0s v1.129.0

- **Tab order.** `O.RenderTabbedSchema` partitions the page's rows by `group`, in the order the
  rows come back from `rowsForPage` (`libs/LibKa0s/OptionsTabbed.lua:45`, `:227-262`). This addon's
  `rowsForPage` is `NS.SchemaForPage` (`settings/Schema.lua:191-210`). It sorts groups by the
  position of each group's first row in `NS.Schema`, then by `order` inside a group, then by
  position. The TOC load order of the settings files therefore decides which page a page key's
  first rows come from. It cannot reorder tabs inside one page file: each file numbers its own rows
  (`r.order = i`). A row moved into another page's file takes that file's numbering. A row that
  stays declared in its old file while stamped to another page has to be given an `order` that
  sorts where it is meant to be drawn.
- **Subsection headings.** A heading is drawn when a row's `subgroup` differs from the last one drawn
  in the same group. A group boundary resets the tracker (`libs/LibKa0s/OptionsFlow.lua:80-92`,
  `:107-112`). A subgroup that comes back after another draws its heading again. The heading is
  drawn **before** the `skipRender` check (`OptionsFlow.lua:366-370`), so a subgroup carried only by
  a `skipRender` row still draws its heading.
- **Rows with no `subgroup`.** These draw no heading (`OptionsFlow.lua:108`). That is how a leading
  master switch sits unheaded (options-ui-§7).
- **Hooks.** `afterGroup` fires after a group's last row, a `skipRender` row included, once per
  render (`OptionsFlow.lua:165-171`). `afterSubgroup` fires after a subgroup's last row, keyed by
  group and name (`:181-191`). `beforeGroup` fires as a group opens (`:80-84`). A tabbed page passes
  `noHeadings = true`, which suppresses the group heading only. Subsection headings are still drawn
  (`OptionsTabbed.lua:251-252`).
- **Host tabs.** A host tab keyed by a group takes that group's place in the strip and is handed its
  rows. Any other host tab goes ahead of the tab its `before` names, or last
  (`OptionsTabbed.lua:200-203`).

## 1.3 Diagnosis

Each finding gives its evidence, the row, the tab it sits on, and the surface it actually changes.

### D1. One decision's inputs are on two pages: when the DPS HUD opens

*Show DPS HUD in combat* (`general.hudInCombat`) sits on General > Master controls as an `extra`.
`modules/Hud.lua:256-265` reads it as one input of the auto-open decision, along with
`hud.show`, `hud.instancesOnly` and `hud.openOnPull` (DPS HUD > Behavior > *When it shows*). It is
read only while *Show the HUD* is *On each fight's first hit*. A player asking "why didn't the HUD
open?" finds three of the four inputs on the DPS HUD page and the fourth on General.

Unticked, it does what *Show the HUD: Only when you open it* already does, apart from a race's
fight, which opens the HUD either way. options-ui-§15's extras bullet asks for an addon-wide switch
the player looks for beside *Enable*. This row is one HUD behavior among four.

### D2. The same control twice: the lanes' lock

See *Duplicates* above. A player sees *Lock the lanes* on General and *Unlock the lanes* on
Lanes > General, with opposite senses and different storage. Ticking one does not move the
other. The Lanes tooltip names a slash verb that does something else.

### D3. A first tab named for its page, on two feature pages

- **Combat Sequence.** The first tab is *Combat Sequence*, and it holds the page's switch
  (`settings/Log.lua:85-92`). Its subsection *Combat Sequence* repeats the tab label, which
  options-ui-§7 forbids.
- **Race mode.** The first tab is *Race*, and it holds the switch and the race's settings.
- options-ui-§13 (*Tab names*) says the first tab of a feature page, holding its switch, is
  *General*. The Lanes page already follows this (`settings/Lanes.lua:47`). Whether the bullet binds
  a page with no nav rail is unclear (gap row filed, see `02_PROPOSAL.md`).

### D4. Subsections that repeat their tab (options-ui-§7, MUST)

| Tab | Subsection | Evidence |
|---|---|---|
| Combat Sequence > Combat Sequence | *Combat Sequence* | `settings/Log.lua:85` |
| Combat Sequence > Docked drawer | *Docked drawer* | `settings/Log.lua:95` |
| Combat Sequence > Storage | *Storage* | `settings/Log.lua:172` |
| Lanes > Icons | *Icons* | `settings/Lanes.lua:243` |

The two-subject tabs *Size and position* (Lanes: *Size*, *Position*, *Layer*) and *Background and
border* (Lanes: *Background*, *Border*) name one subject per subsection, which is each
subsection's stem. options-ui-§21 joins two subjects in one tab label with "and". options-ui-§7
forbids a subsection that restates its tab "stems included". The standard does not say which rule
wins here (gap row filed).

### D5. Rows that change one surface, filed on another surface's tab

- **Race mode > Race > *Clock* > *Race clock*** (`race.clock`) changes only the Race window's clock.
  The Race window tab sits two tabs to the right. The help tip on the window's clock says "Race mode
  > Race clock" and names no tab (`modules/RaceWindow_States.lua:146`).
- **Race mode > Race > *Scoring rules*** (`race.grace`, `race.restartGap`) and the
  **Late-cast ignore list** tab (`race.lateIgnore`) are the three inputs of one decision: when a
  race is flagged. They sit on two tabs.
- **Race mode > Race** has seven subsections on one tab: Race mode, Length, Near a training dummy,
  Clock, Countdown, At the buzzer and Scoring rules. That covers the switch, arming, the window's
  clock, the call-out's timing and the scoring.

### D6. A one-row tab and one-row subsections (options-ui-§7 SHOULD, options-ui-§13 SHOULD)

- **Tab:** Combat Sequence > *Colors* holds one row, *Row washes*. options-ui-§13 (U-06a) asks for at
  least two lines.
- **Subsections:**
  - Combat Sequence: *Filter chips* and *Place* (Detached window), *Time* (Order and display),
    *Filters* (What to show).
  - History > Results window: *Behavior* and *Sharing*.
  - Race mode > Race: *Length* and *Clock*.
  - DPS HUD: *Refresh* (Behavior) and *Size* (Spell rows).
- Headings that tell the player something the row label does not, and so may stay: *Color-blind
  safety*, *Ability timeline*, *Combat Sequence section* (it says where in Results the row acts),
  and *Fight-over card*.

### D7. Two "Results" tabs on two pages

History > *Results window* holds the Results window's size, behavior, sharing and ability-timeline
rows. Combat Sequence > *Results* holds the same window's Combat Sequence section (the jump to the
Timeline and the chips each fight opens on). The labels differ while the surface is the same, so a
player looking for "the Results window" settings stops at the first tab.

### D8. A Defaults button that resets cheap looks along with costly user data

The History page's Defaults is page-wide (options-ui-§13). It resets the Results window's scale and
row height and the toast's sound, duration and scale. In the same click it empties the player's own
training dummies (`dummies.custom`) and both account-wide Usage lists (`global.usage.hidden`,
`global.usage.hiddenSpells`). The tooltip names the dummies and the hidden items but not the hidden
buffs (`settings/History.lua:407`, options-ui-§13: "Its tooltip says what it resets").

### D9. Overloaded tabs

- **Lanes > Icons**: three subjects (display, border, glow), 18 rows, fine with headings.
- **DPS HUD > Clock and figures** (5 subsections) and **Spell rows** (6 subsections) are long but each
  subject is headed. Both are within options-ui-§7. No change proposed.
- **Race mode > Race** is D5's case, the one tab that needs splitting.

### Not confusing, checked and left alone

- Landing page, Keybindings tab, Skin tab, Profiles page: library-owned or mandated as they are.
- Master controls' canonical set and order: composed (options-ui-§15).
- Lanes: the band picker plus the General escape for the acts (options-ui-§14). Seven tabs, under the
  strip ceiling of eight.
- History > *History*: options-ui-§21's data-lifetime family name, on purpose.
- The training dummies and the New-best toast on History: ruling X19 and race plan Task A2 put them
  on a page both clients have. Moving them to Race mode would take them away from WoW Forever.

### Side findings (reported, not part of the layout)

| # | Finding | Evidence | Rule |
|---|---|---|---|
| S1 | *Global font scale* (`general.fontScale`) is read by nothing. Its tooltip promises "every text in the lanes, the DPS HUD and the Results window". `git log -S fontScale -- modules core` returns nothing: no module has ever read it | `settings/General.lua:216-219`; the only other hits are `defaults/Profile.lua:146` and `tests/test_settings.lua:89,157-161` | A control that does nothing (options-ui-§21 wording aside, the row lies). Either wire it or retire it: retiring is a `savedvariables` migration |
| S2 | The sub-page count is 7 on Retail (General, Lanes, DPS HUD, Combat Sequence, History, Race mode, Profiles) and 6 on WoW Forever. options-ui-§4 asks a panel with 5 or more sub-pages to load on demand. There is no register row | `settings/Schema.lua:215`; `tests/test_settings.lua:19-20` | options-ui-§4 (SHOULD) |
| S3 | Per-window scale and opacity rows do not end with "Multiplied by Master scale/opacity on the General page > Master controls." | `settings/Hud.lua:200,292`, `settings/Log.lua:116-121`, `settings/History.lua:132`, `settings/Lanes.lua:203`, `:342-345`. The detached window multiplies Master opacity (`modules/LogWindow.lua:347`), yet its *Window opacity* tooltip names only "the DPS HUD's own opacity" (`settings/Log.lua:121`) | options-ui-§21 (SHOULD) |
