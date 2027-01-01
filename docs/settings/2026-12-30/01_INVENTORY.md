# Settings review 2026-12-30: inventory

The review step of `/dev-copilot:wow-settings` (coverage, layout, words) for Ka0s Combat Trail, run by
`/dev-copilot:wow-pre-release`. Read-only on addon code: everything here is read from the code, never from a screenshot.

- **Addon:** 2.2.0, branch `feat/2026-12-30-pre-release`, read at `ec51f02`
- **Standard:** v2.153.1
- **Library:** LibKa0s v1.150.0, as vendored under `libs/LibKa0s/`
- **Clients:** Retail and WoW Forever. The rows were read once as each client. A row marked *Retail only* is never built on
  WoW Forever
- **Follows:** no earlier `docs/settings/` bundle. The panel's last arrangement is `docs/settings-rework/2026-12-09/`, whose
  rulings (Q1 to Q5) are kept and not asked again
- **Asked for by players:** 3 open GitHub issues read (#1, #8, #14); none asks for a setting that is not tracked. The
  addon's CurseForge page has no comments

## How the panel draws

Read from `libs/LibKa0s/Options*.lua` and this addon's `settings/`:

- A tab is one `group`, in declaration order. A `subgroup` draws a heading each time it changes; a row without one draws
  none.
- A `skipRender` row is on no tab; `/ct get` and `/ct set` still reach it. Lists (ignored spells, hidden items, training
  dummies, late casts) are such rows, drawn by the host as an editor.
- The library adds *Default: ...* to a composed row's tooltip when it is hovered (`OptionsDefaultLine.lua`). It adds
  nothing to a row this addon writes itself, so those need the sentence in their own text.
- The Lanes page shows one lane at a time. Both lanes have the same rows, plus *Link to Player lane* on the Pet lane.
- Host tabs: **Skin** and **Keybindings** (General), **General** and **Ignored spells** (Lanes), **Callout** (Race mode).

## Settings rows

418 schema rows on Retail, 351 on WoW Forever. The Player lane's rows stand for both lanes; the Pet lane's own defaults
follow them. **Read by** is a search for the key outside the settings, so it lists readers and is not a call graph. Bare
names are under `modules/`. Every default agrees with the AceDB defaults; the session rows (test mode, sim mode, debug) and
the minimap button keep their value elsewhere.

### General > Master controls

| Section | Path | Type | Label | Label chars | Tooltip as a player reads it | Default | min / max / step | Flags | Composed by | Read by | Surface it changes |
|---|---|---|---|---|---|---|---|---|---|---|---|
| none | `general.enabled` | bool | Enable Ka0s Combat Trail | 24 | Turn the addon off without unloading it. | true | n/a | none | LibKa0s | Diagnostics.lua, core/LifecycleSetup.lua, CombatLog.lua and 10 more | every window |
| none | `general.debug` | bool | Debug logging | 13 | Write this session's developer log to the debug console. A reload turns it off. | false | n/a | skipRender, session | host | core/CalloutSetup.lua, core/DebugLogSetup.lua | every window |
| none | `general.visibility` | string | General visibility | 18 | When this addon's display is shown at all. It covers the lanes, the DPS HUD and the Combat Sequence window; the Results window shows when you open it, and test mode shows everything. | always (Always) | n/a | none | LibKa0s | core/CombatTrail.lua, LaneVisibility.lua | every window |
| none | `general.scale` | number | Master scale | 12 | Scales the whole addon's display. It multiplies each window's own scale. | 1 | 0.5 / 2 / 0.05 | none | LibKa0s | core/CombatTrail.lua, BestToast.lua, Hud.lua and 10 more | every window |
| none | `general.alpha` | number | Master opacity | 14 | Opacity of the whole addon's display. It multiplies each window's own opacity. | 1 | 0 / 1 / 0.05 | percent | LibKa0s | core/CombatTrail.lua, Hud.lua, Hud_Appearance.lua and 1 more | every window |
| none | `general.locked` | bool | Lock frame | 10 | Stop the frame being dragged or resized. It leaves the lanes alone: Lock the lanes, on Lanes > General > Both lanes, locks them. | false | n/a | none | LibKa0s | Hud.lua, LogWindow.lua, RaceWindow.lua and 4 more | every window |
| none | `general.debugConsole` | bool | Debug console | 13 | Show this session's developer log window. | nil | n/a | session | LibKa0s | by a computed key | every window |
| none | `general.minimap.shown` | bool | Minimap button | 14 | Show this addon's button on the minimap. | true | n/a | none | LibKa0s | BestToast.lua, Diagnostics.lua, Hud_Chart.lua and 7 more | every window |
| none | `general.testMode` | bool | Test mode | 9 | Show placeholder content, so the display can be seen and placed without waiting for the real thing. It fills the lanes, the HUD and the Results window with sample data. | false | n/a | session | LibKa0s | Preview.lua, core/CombatTrail.lua | every window |
| none | `general.simMode` | bool | Sim mode | 8 | Run the addon's simulation, the same as its sim slash command, so the display plays scripted data. Untick it to stop the simulation. Session state: a reload ends it. | false | n/a | session | LibKa0s | by a computed key | every window |

### General > Window

| Section | Path | Type | Label | Label chars | Tooltip as a player reads it | Default | min / max / step | Flags | Composed by | Read by | Surface it changes |
|---|---|---|---|---|---|---|---|---|---|---|---|
| none | `general.fade` | bool | Fade windows and displays | 25 | the library's, built when shown | true | n/a | none | LibKa0s | LaneLayout.lua, core/WidgetsSetup.lua | every window |
| none | `general.fadeIn` | number | Fade-in duration (s) | 20 | the library's, built when shown | 0.2 | 0 / 1 / 0.05 | disabledIf | LibKa0s | core/WidgetsSetup.lua | every window |
| none | `general.fadeOut` | number | Fade-out duration (s) | 21 | the library's, built when shown | 0.2 | 0 / 1 / 0.05 | disabledIf | LibKa0s | core/WidgetsSetup.lua | every window |
| none | `general.toolScale` | number | Tool window scale | 17 | the library's, built when shown | 1 | 0.5 / 2 / 0.05 | none | LibKa0s | by a computed key | every window |

### General > Appearance

| Section | Path | Type | Label | Label chars | Tooltip as a player reads it | Default | min / max / step | Flags | Composed by | Read by | Surface it changes |
|---|---|---|---|---|---|---|---|---|---|---|---|
| none | `skin.source` | string | Skin source | 11 | Where this addon's look comes from: the Ka0s skin chosen below, or EllesmereUI. | ka0s (Ka0s skins) | n/a | skipRender | host | core/SkinSetup.lua, libs/LibKa0s | every window |
| none | `skin.skin` | string | Skin | 4 | The Ka0s skin this addon wears. Changes every window and panel right away. | ka0s (Ka0s Default) | n/a | skipRender | host | core/SkinSetup.lua, libs/LibKa0s | every window |
| none | `skin.ignorePanel` | bool | Ignore settings panel | 21 | Keep this addon's settings panel in the game's own look. Its windows still wear the skin. | true | n/a | skipRender | host | core/SkinSetup.lua, libs/LibKa0s | every window |
| none | `skin.ignoreFonts` | bool | Ignore fonts | 12 | Keep every font in this addon as the game draws it. The skin still colors the text. | false | n/a | skipRender | host | core/SkinSetup.lua, libs/LibKa0s | every window |
| none | `skin.font` | string | Font | 4 | The font this addon's text uses, over the skin's own. Empty keeps the skin's. | empty | n/a | skipRender | host | core/SkinSetup.lua, libs/LibKa0s | every window |
| none | `skin.texture` | string | Texture | 7 | The texture this addon's bars use, over the skin's own. Empty keeps the skin's. | empty | n/a | skipRender | host | core/SkinSetup.lua, libs/LibKa0s | every window |
| none | `skin.outline` | string | Font outline | 12 | Where the skin outlines this addon's text: all of it, its HUD text only, or nowhere. | hud (HUD text only) | n/a | skipRender | host | core/SkinSetup.lua, libs/LibKa0s | every window |
| none | `skin.pickerSeen` | bool | Skin picker seen | 16 | Whether the first-run skin picker was closed on this profile. | false | n/a | skipRender | host | core/SkinSetup.lua, libs/LibKa0s | every window |

### Lanes > General

| Section | Path | Type | Label | Label chars | Tooltip as a player reads it | Default | min / max / step | Flags | Composed by | Read by | Surface it changes |
|---|---|---|---|---|---|---|---|---|---|---|---|
| Both lanes | `general.lanesLocked` | bool | Lock the lanes | 14 | Keep Edit Mode from showing the move boxes of both lanes. Untick to show them now, as /ct lanes unlock does; /ct lanes lock and /ct lanes unlock set this box. | false | n/a | none | host | LaneAnchor.lua, core/CombatTrail.lua, core/Database.lua | the lanes |
| Lane | `lanes.*.enabled` | bool | Enable this lane | 16 | Show this lane and listen for its casts. Off, it draws nothing and listens for nothing. | true | n/a | none | host | CombatLog.lua, Diagnostics.lua, LaneAnchor.lua and 10 more | the lanes |
| Lane | `lanes.*.link` | bool | Link to Player lane | 19 | The Pet lane mirrors the Player lane's size, icons, background and border, ticks, label look and visibility. Where it sits, its label text, its switch and its ignored spells stay its own. Untick to give the Pet lane its own look. | false | n/a | none | host | LaneVisibility.lua, Hud.lua, Hud_Log.lua and 3 more | the lanes |

### Lanes > Size and position

| Section | Path | Type | Label | Label chars | Tooltip as a player reads it | Default | min / max / step | Flags | Composed by | Read by | Surface it changes |
|---|---|---|---|---|---|---|---|---|---|---|---|
| Size | `lanes.*.direction` | string | Direction | 9 | Which edge the newest cast appears at, and which way the casts move away from it. | left (Newest at the right, moving left) | n/a | none | host | LaneLayout.lua, LaneRender.lua | the lanes |
| Size | `lanes.*.scale` | number | Scale | 5 | The size of the whole lane, its icons, ticks and label included. Multiplied by Master scale on the General page > Master controls. | 1 | 0.5 / 2 / 0.05 | percent | host | BestToast.lua, Hud.lua, LaneRender.lua and 10 more | the lanes |
| Size | `lanes.*.width` | number | Lane length (px) | 16 | How long the lane is, in pixels, from the now edge to the far end. | 480 | 100 / 1200 / 10 | none | host | LaneAnchor.lua, core/Database.lua, Hud.lua and 21 more | the lanes |
| Size | `lanes.*.seconds` | number | Seconds shown | 13 | How many seconds a cast takes to cross the lane. | 12 | 3 / 30 / 1 | none | host | LaneLayout.lua | the lanes |
| Size | `lanes.*.iconSize` | number | Icon size (px) | 14 | The size of each cast's icon, in pixels. The lane is this tall, or this wide when it runs up or down. | 28 | 12 / 64 / 1 | none | host | Hud_Breakdown.lua, LaneLayout.lua, LaneRender.lua | the lanes |
| Size | `lanes.*.spacing` | number | Icon spacing (px) | 17 | The smallest gap between two icons, in pixels. A fast burst of casts pushes older icons along to keep it. | 0 | 0 / 20 / 1 | none | host | LaneLayout.lua | the lanes |
| Position | `lanes.*.anchor.mode` | string | Anchor | 6 | Free: the lane sits where you put it. Docked: it follows the other lane. Unit frame: it follows your unit frame (the pet's for the Pet lane), from ElvUI, Shadowed Unit Frames, Cell, PitBull, UnhaltedUnitFrames or the game's own. | free (Free) | n/a | none | host | LaneAnchor.lua, Diagnostics.lua, Hud_Breakdown.lua and 1 more | the lanes |
| Position | `lanes.*.anchor.frameName` | string | Frame by name | 13 | The name of any frame to sit on instead of the one found for you. Empty finds it for you. | empty | n/a | shownWhen | host | LaneAnchor.lua | the lanes |
| Position | `lanes.*.anchor.point` | string | Point | 5 | The point of the lane that is placed. | CENTER (Center) | n/a | none | host | LaneAnchor.lua, BestToast.lua, Countdown.lua and 4 more | the lanes |
| Position | `lanes.*.anchor.relPoint` | string | Relative point | 14 | The point it is placed at: on the screen, on the other lane or on the unit frame. | CENTER (Center) | n/a | none | host | LaneAnchor.lua, Hud.lua, LogWindow.lua and 2 more | the lanes |
| Position | `lanes.*.anchor.gap` | number | Gap (px) | 8 | The space between the lane and what it follows, in pixels. | 4 | 0 / 50 / 1 | shownWhen | host | LaneAnchor.lua, MockFights.lua, RaceWindow_States.lua and 1 more | the lanes |
| Position | `lanes.*.anchor.x` | number | X offset | 8 | Horizontal offset of the lane's own place, in pixels. A docked lane, or one on its unit frame, uses it when what it follows is missing. | 0 | -2000 / 2000 / 1 | none | LibKa0s | LaneAnchor.lua, Casts.lua, CombatLog.lua and 15 more | the lanes |
| Position | `lanes.*.anchor.y` | number | Y offset | 8 | Vertical offset of the lane's own place, in pixels. A docked lane, or one on its unit frame, uses it when what it follows is missing. | -200 | -2000 / 2000 / 1 | none | LibKa0s | LaneAnchor.lua, Dummies.lua, Hud.lua and 11 more | the lanes |
| Layer | `lanes.*.strata` | string | Frame strata | 12 | Match host draws the lane on its unit frame's strata, and is offered while the lane is on one. The layer this frame draws in. Background and Low draw under most of the interface, Medium is the default for displays, and High draws over other windows, in the same layer as the game's Settings window. | LOW (Low) | n/a | none | host | LaneAnchor.lua, Hud.lua, Hud_Appearance.lua | the lanes |
| Layer | `lanes.*.levelOffset` | number | Frame level | 11 | Added to the lane's level on its strata. Raise it to draw this lane over a frame on the same strata. Two lanes at the same level that overlap mix their icons. Give one a higher level to draw it whole over the other. | 0 | 0 / 50 / 1 | none | host | LaneAnchor.lua | the lanes |

### Lanes > Icons

| Section | Path | Type | Label | Label chars | Tooltip as a player reads it | Default | min / max / step | Flags | Composed by | Read by | Surface it changes |
|---|---|---|---|---|---|---|---|---|---|---|---|
| Display | `lanes.*.zoom` | number | Icon zoom | 9 | How much of each icon's edge is cropped away. | 0.08 | 0.08 / 0.4 / 0.01 | percent | host | Diagnostics.lua, LaneRender.lua, Results_Timeline.lua | the lanes |
| Display | `lanes.*.fade` | number | Fade portion | 12 | How much of the lane, at its far end, icons fade out over. 0 never fades. | 0.2 | 0 / 1 / 0.05 | percent | host | LaneLayout.lua, core/WidgetsSetup.lua | the lanes |
| Display | `lanes.*.markInterrupted` | bool | Mark interrupted casts | 22 | Draw a red X on a cast that was interrupted or canceled after it started. | true | n/a | none | host | LaneCasts.lua | the lanes |
| Display | `lanes.*.stack` | bool | Stack repeated casts | 20 | Fold a cast of the same spell as the newest icon into it, with a count, instead of a new icon. | false | n/a | none | host | LaneRender.lua | the lanes |
| Display | `lanes.*.tooltip` | bool | Show spell tooltip | 18 | Show the spell's tooltip while the mouse is over its icon. Off, the icons let the mouse through. | true | n/a | none | host | LaneRender.lua | the lanes |
| Display | `lanes.*.showName` | bool | Show spell name | 15 | Write each spell's name under its icon. | false | n/a | none | host | LaneRender.lua | the lanes |
| Border | `lanes.*.border` | bool | Show border | 11 | Draw a border around this element. | true | n/a | none | LibKa0s | Hud_Appearance.lua, BestToast.lua, LaneAnchor.lua and 6 more | the lanes |
| Border | `lanes.*.borderTexture` | string | Border style | 12 | The texture each icon's border is drawn with. Empty draws it flat. | empty (Flat) | n/a | disabledIf | LibKa0s | LaneRender.lua | the lanes |
| Border | `lanes.*.borderSize` | number | Border thickness (px) | 21 | Border edge width, in pixels. | 1 | 0 / 16 / 1 | disabledIf | LibKa0s | Hud_Appearance.lua, LaneRender.lua, Style.lua and 1 more | the lanes |
| Border | `lanes.*.borderColor` | color | Border color | 12 | The color the border is drawn in. Not read while Use class color is on, except for its opacity, which always applies. | rgba 1,0.82,0,0.9 | n/a | none | LibKa0s | Hud_Appearance.lua, LaneRender.lua | the lanes |
| Border | `lanes.*.borderClassColor` | bool | Use class color | 15 | Draw this border in the class color instead of the swatch beside it. | false | n/a | none | LibKa0s | LaneRender.lua | the lanes |
| Border | `lanes.*.borderTextureFromSkin` | bool | Use the skin's border | 21 | Draw this border in the skin's icon border style and thickness. The border style and thickness pickers are not read while this is on. | true | n/a | none | LibKa0s | LaneRender.lua | the lanes |
| Border | `lanes.*.borderColorFromSkin` | bool | Use the skin's color | 20 | Draw this in the skin's own color. The swatch is not read while this is on, and Use class color comes first. | true | n/a | none | host | Hud_Appearance.lua, core/Database.lua | the lanes |
| Glow | `lanes.*.glowLongCD` | bool | Glow long cooldowns | 19 | Ring the icon of a spell with a long cooldown, read from the spell's base cooldown. | true | n/a | none | host | LaneRender.lua | the lanes |
| Glow | `lanes.*.glowMinCD` | number | Long cooldown (seconds) | 23 | The shortest base cooldown, in seconds, that glows. | 29 | 5 / 300 / 1 | none | host | LaneRender.lua | the lanes |
| Glow | `lanes.*.glowColor` | color | Glow color | 10 | The glow color. Not read while Use class color is on, except for its opacity, which always applies. | rgba 1,0.82,0,1 | n/a | none | LibKa0s | LaneRender.lua | the lanes |
| Glow | `lanes.*.glowClassColor` | bool | Use class color | 15 | Take this color from the class color instead of the swatch beside it. | false | n/a | none | LibKa0s | LaneRender.lua | the lanes |
| Glow | `lanes.*.glowColorFromSkin` | bool | Use the skin's color | 20 | Draw this in the skin's own color. The swatch is not read while this is on, and Use class color comes first. | true | n/a | none | host | by a computed key | the lanes |

### Lanes > Background and border

| Section | Path | Type | Label | Label chars | Tooltip as a player reads it | Default | min / max / step | Flags | Composed by | Read by | Surface it changes |
|---|---|---|---|---|---|---|---|---|---|---|---|
| Background | `lanes.*.background` | bool | Show background | 15 | Fill the lane behind its icons. | true | n/a | none | host | LaneRender.lua | the lanes |
| Background | `lanes.*.bgTexture` | string | Background texture | 18 | The texture the background is drawn with, tinted by its color. Empty fills it flat. Not read while Use the skin's texture is on. | empty (Flat) | n/a | disabledIf | host | LaneRender.lua | the lanes |
| Background | `lanes.*.bgTextureFromSkin` | bool | Use the skin's texture | 22 | Draw the background in the skin's bar texture. Background texture is not read while this is on. | false | n/a | none | host | core/Database.lua, LaneRender.lua | the lanes |
| Background | `lanes.*.bgColor` | color | Background color | 16 | The background color. Not read while Use class color is on, except for its opacity, which always applies. | rgba 0,0,0,0.35 | n/a | none | LibKa0s | LaneRender.lua | the lanes |
| Background | `lanes.*.bgClassColor` | bool | Use class color | 15 | Take this color from the class color instead of the swatch beside it. | false | n/a | none | LibKa0s | LaneRender.lua | the lanes |
| Background | `lanes.*.bgColorFromSkin` | bool | Use the skin's color | 20 | Draw this in the skin's own color. The swatch is not read while this is on, and Use class color comes first. | true | n/a | none | host | by a computed key | the lanes |
| Background | `lanes.*.padding` | number | Padding (px) | 12 | Space between the lane's edge and its icons, in pixels. | 0 | 0 / 20 / 1 | none | host | LaneLayout.lua, LaneRender.lua | the lanes |
| Border | `lanes.*.laneBorder` | bool | Show border | 11 | Draw a border around this element. | false | n/a | disabledIf | LibKa0s | LaneRender.lua | the lanes |
| Border | `lanes.*.laneBorderTexture` | string | Border style | 12 | The texture the lane's border is drawn with. Empty draws it flat. | empty (Flat) | n/a | disabledIf | LibKa0s | LaneRender.lua | the lanes |
| Border | `lanes.*.laneBorderSize` | number | Border thickness (px) | 21 | Border edge width, in pixels. | 1 | 0 / 16 / 1 | disabledIf | LibKa0s | LaneRender.lua | the lanes |
| Border | `lanes.*.laneBorderColor` | color | Border color | 12 | The color the border is drawn in. Not read while Use class color is on, except for its opacity, which always applies. | rgba 0,0,0,1 | n/a | none | LibKa0s | LaneRender.lua | the lanes |
| Border | `lanes.*.laneBorderClassColor` | bool | Use class color | 15 | Draw this border in the class color instead of the swatch beside it. | false | n/a | none | LibKa0s | LaneRender.lua | the lanes |
| Border | `lanes.*.laneBorderTextureFromSkin` | bool | Use the skin's border | 21 | Draw this border in the skin's border style and thickness. A skin with no border style of its own leaves them to the pickers and Show border. | true | n/a | none | LibKa0s | LaneRender.lua | the lanes |
| Border | `lanes.*.laneBorderColorFromSkin` | bool | Use the skin's color | 20 | Draw this in the skin's own color. The swatch is not read while this is on, and Use class color comes first. | true | n/a | none | host | by a computed key | the lanes |

### Lanes > Ticks and labels

| Section | Path | Type | Label | Label chars | Tooltip as a player reads it | Default | min / max / step | Flags | Composed by | Read by | Surface it changes |
|---|---|---|---|---|---|---|---|---|---|---|---|
| Ticks | `lanes.*.ticks` | bool | Show GCD ticks | 14 | Draw a thin line across the lane at each global cooldown back from now. | true | n/a | none | host | LaneRender.lua, MockFights.lua, Results_RaceDetail.lua and 1 more | the lanes |
| Ticks | `lanes.*.tickSpacing` | string | Tick spacing | 12 | How far apart the ticks are. With haste, they follow your global cooldown, read out of combat. | gcd15 (Every 1.5 seconds) | n/a | none | host | LaneLayout.lua, LaneRender.lua | the lanes |
| Ticks | `lanes.*.tickWidth` | number | Tick width (px) | 15 | How thick each tick is, in pixels. | 1 | 1 / 6 / 1 | none | host | LaneRender.lua | the lanes |
| Ticks | `lanes.*.tickColor` | color | Tick color | 10 | The tick color. Not read while Use class color is on, except for its opacity, which always applies. | rgba 1,1,1,0.25 | n/a | none | LibKa0s | LaneRender.lua | the lanes |
| Ticks | `lanes.*.tickClassColor` | bool | Use class color | 15 | Take this color from the class color instead of the swatch beside it. | false | n/a | none | LibKa0s | LaneRender.lua | the lanes |
| Ticks | `lanes.*.tickColorFromSkin` | bool | Use the skin's color | 20 | Draw this in the skin's color. The Tick color swatch is not read while this is on, and Use class color comes first. | false | n/a | none | LibKa0s | core/Database.lua | the lanes |
| Now line | `lanes.*.now` | bool | Show now line | 13 | Draw a line at the edge where each cast appears. | true | n/a | none | host | LaneLayout.lua, LaneRender.lua, RaceWindow_States.lua and 1 more | the lanes |
| Now line | `lanes.*.nowColor` | color | Now line color | 14 | The now line color. Not read while Use class color is on, except for its opacity, which always applies. | rgba 1,1,1,0.6 | n/a | none | LibKa0s | LaneRender.lua | the lanes |
| Now line | `lanes.*.nowClassColor` | bool | Use class color | 15 | Take this color from the class color instead of the swatch beside it. | false | n/a | none | LibKa0s | LaneRender.lua | the lanes |
| Now line | `lanes.*.nowColorFromSkin` | bool | Use the skin's color | 20 | Draw this in the skin's color. The Now line color swatch is not read while this is on, and Use class color comes first. | false | n/a | none | LibKa0s | core/Database.lua | the lanes |
| Label | `lanes.*.label` | bool | Show label | 10 | Name the lane beside it. | true | n/a | none | host | BestToast.lua, Hud_States.lua, LaneRender.lua and 21 more | the lanes |
| Label | `lanes.*.labelPosition` | string | Label position | 14 | Which side of the lane the label sits on. | LEFT (Left) | n/a | none | host | LaneRender.lua | the lanes |
| Label | `lanes.*.labelText` | string | Label text | 10 | The label's words. Empty shows You. | You | n/a | none | host | LaneCasts.lua, LaneRender.lua | the lanes |
| Label font | `lanes.*.labelFont` | string | Font | 4 | The face the label is drawn in. Empty uses the skin's font. | empty | n/a | disabledIf | LibKa0s | LaneRender.lua | the lanes |
| Label font | `lanes.*.labelSize` | number | Font size | 9 | Height of the text, in points. | 12 | 6 / 32 / 1 | none | LibKa0s | LaneRender.lua | the lanes |
| Label font | `lanes.*.labelColor` | color | Font color | 10 | The color the text is drawn in. Not read while Use class color is on, except for its opacity, which always applies. | rgba 1,1,1,1 | n/a | none | LibKa0s | LaneRender.lua | the lanes |
| Label font | `lanes.*.labelClassColor` | bool | Use class color | 15 | Draw this text in the class color instead of the swatch beside it. | false | n/a | none | LibKa0s | LaneRender.lua | the lanes |
| Label font | `lanes.*.labelOutline` | string | Font flags | 10 | Outline and monochrome rendering. From skin follows Font outline on the General page > Skin; any other choice is drawn as picked. | @skin (From skin) | n/a | none | LibKa0s | LaneRender.lua | the lanes |
| Label font | `lanes.*.labelShadow` | bool | Font shadow | 11 | Draw a soft shadow behind the text, for legibility over bright art. | false | n/a | disabledIf | LibKa0s | LaneRender.lua | the lanes |
| Label font | `lanes.*.labelFontFromSkin` | bool | Use the skin's font | 19 | Draw this text in the skin's font. The font picker is not read while this is on. The skin and its font are set on the General page > Skin. | true | n/a | none | LibKa0s | LaneRender.lua | the lanes |
| Label font | `lanes.*.labelColorFromSkin` | bool | Use the skin's color | 20 | Draw the label in the skin's HUD label color. The Font color swatch is not read while this is on, and Use class color comes first. | true | n/a | none | host | by a computed key | the lanes |
| Label font | `lanes.*.labelShadowFromSkin` | bool | Use the skin's shadow | 21 | Draw the label with the skin's shadow. Font shadow is not read while this is on. | true | n/a | none | host | LaneRender.lua | the lanes |

### Lanes > Visibility

| Section | Path | Type | Label | Label chars | Tooltip as a player reads it | Default | min / max / step | Flags | Composed by | Read by | Surface it changes |
|---|---|---|---|---|---|---|---|---|---|---|---|
| When | `lanes.*.visibility.show` | string | Show the lane | 13 | When the lane shows. In combat or with a target also shows it while you have something targeted. | always (Always) | n/a | none | host | Hud.lua, Hud_Log.lua, LaneVisibility.lua and 4 more | the lanes |
| When | `lanes.*.visibility.hideAfter` | number | Hide after combat (seconds) | 27 | How long the lane stays after combat ends, in seconds, when it shows in combat only. | 5 | 0 / 60 / 1 | none | host | LaneVisibility.lua | the lanes |
| When | `lanes.*.visibility.alphaCombat` | number | Opacity in combat | 17 | How opaque the whole lane is while you are in combat. Multiplied by Master opacity on the General page > Master controls. | 1 | 0 / 1 / 0.05 | percent | host | LaneVisibility.lua | the lanes |
| When | `lanes.*.visibility.alphaOOC` | number | Opacity out of combat | 21 | How opaque the whole lane is out of combat. Multiplied by Master opacity on the General page > Master controls. | 1 | 0 / 1 / 0.05 | percent | host | LaneVisibility.lua | the lanes |
| Where | `lanes.*.visibility.where.world` | bool | Open world | 10 | Show the lane here. Off, it hides here whatever the rules above say. | true | n/a | none | host | MockFights.lua | the lanes |
| Where | `lanes.*.visibility.where.dungeon` | bool | Dungeons | 8 | Show the lane here. Off, it hides here whatever the rules above say. | true | n/a | none | host | MockFights.lua | the lanes |
| Where | `lanes.*.visibility.where.raid` | bool | Raids | 5 | Show the lane here. Off, it hides here whatever the rules above say. | true | n/a | none | host | MockFights.lua | the lanes |
| Where | `lanes.*.visibility.where.delve` | bool | Delves | 6 | Show the lane here. Off, it hides here whatever the rules above say. | true | n/a | Retail only | host | MockFights.lua | the lanes |
| Where | `lanes.*.visibility.where.bg` | bool | Battlegrounds | 13 | Show the lane here. Off, it hides here whatever the rules above say. | true | n/a | none | host | Hud_Appearance.lua, Hud_Chart.lua, LaneAnchor.lua and 11 more | the lanes |
| Where | `lanes.*.visibility.where.arena` | bool | Arenas | 6 | Show the lane here. Off, it hides here whatever the rules above say. | true | n/a | Retail only | host | MockFights.lua | the lanes |
| Hide when | `lanes.*.visibility.hideMounted` | bool | Mounted | 7 | Hide the lane while you are mounted. | true | n/a | none | host | LaneVisibility.lua | the lanes |
| Hide when | `lanes.*.visibility.hideVehicle` | bool | In a vehicle | 12 | Hide the lane while you are in a vehicle. | true | n/a | Retail only | host | LaneVisibility.lua | the lanes |
| Hide when | `lanes.*.visibility.hidePetBattle` | bool | In a pet battle | 15 | Hide the lane during a pet battle. | true | n/a | Retail only | host | LaneVisibility.lua | the lanes |
| Hide when | `lanes.*.visibility.hideResting` | bool | Resting | 7 | Hide the lane while you rest in a city or an inn. | false | n/a | none | host | LaneVisibility.lua | the lanes |

### DPS HUD > Behavior

| Section | Path | Type | Label | Label chars | Tooltip as a player reads it | Default | min / max / step | Flags | Composed by | Read by | Surface it changes |
|---|---|---|---|---|---|---|---|---|---|---|---|
| When it shows | `hud.show` | string | Show the HUD | 12 | On each fight's first hit: it opens when your damage starts, or at the pull while Open when a fight starts is on (as it is by default), and fades after the fight. Always: it stays up. Only when you open it: from /ct hud, the launcher or its key binding. | auto (On each fight's first hit) | n/a | none | host | Hud.lua, Hud_Log.lua, LaneVisibility.lua and 4 more | DPS HUD |
| When it shows | `general.hudInCombat` | bool | Show DPS HUD in combat | 22 | Let the DPS HUD open itself on each fight. Off, it opens only when you show it, or for a race. Needs Show the HUD: On each fight's first hit. | true | n/a | none | host | Hud.lua, core/CombatTrail.lua | DPS HUD |
| When it shows | `hud.openOnPull` | bool | Open when a fight starts | 24 | Open the DPS HUD as each fight starts, even if you closed it during the last one, rather than at your first hit. It follows Show the HUD and Only in instances: Only when you open it never opens it. | true | n/a | none | host | Hud.lua, Hud_Log.lua, core/Database.lua | DPS HUD |
| When it shows | `hud.instancesOnly` | bool | Only in instances | 17 | When Show the HUD is On each fight's first hit, open it only inside a dungeon, raid or other instance. Always keeps it up everywhere. | false | n/a | none | host | Hud.lua | DPS HUD |
| When it shows | `hud.fadeAfter` | number | Fade after the fight (seconds, 0 = never) | 41 | How long the fight-over card stays after the fight ends before the HUD closes. 0 keeps it up until you close it. | 8 | 0 / 60 / 1 | none | host | Hud.lua, Hud_Chrome.lua | DPS HUD |
| When it shows | `hud.holdOnMouse` | bool | Stay open while the mouse is over it | 36 | Hold the HUD open while the pointer is over it, and fade it a moment after the pointer leaves. | true | n/a | none | host | Hud.lua | DPS HUD |
| Pace | `hud.paceAgainst` | string | Pace compares against | 21 | The stored fight the pace bar measures you against: your best on the same boss or target, the last fight you had there, or none, which hides the pace bar. | best (Your best on this boss or target) | n/a | none | host | Hud.lua, Hud_Best.lua, Hud_States.lua | DPS HUD |
| Pace | `hud.paceRange` | number | Pace bar range | 14 | How far either side of the pace the bar reaches: 1.5 runs from half the pace's damage so far to half again. The tick in the middle is the pace. | 1.5 | 1.1 / 2 / 0.05 | none | host | Hud_Best.lua | DPS HUD |
| Fight-over card | `hud.overCard` | bool | Show fight-over card | 20 | Show the final damage, DPS and spell percentages once the fight ends. Off, a HUD that opened by itself closes when the fight ends. | true | n/a | none | host | Hud.lua, RaceWindow.lua | DPS HUD |
| Fight-over card | `hud.showSkipReason` | bool | Show why a fight was not saved | 30 | Say on the card why a fight was not stored, such as too short or filtered out. Needs Show fight-over card. | true | n/a | none | host | Hud.lua, Hud_States.lua | DPS HUD |
| Refresh | `hud.refreshRate` | number | HUD refresh rate | 16 | How many times a second everything live on the DPS HUD and the Race window redraws, in a fight or a race: the clock, Damage and DPS, the pace bar, the damage chart and the spell rows, and the Race window's clock, Best by now and checkpoints. Faster reads the damage meter more often. | 10 (10 a second) | n/a | none | host | Hud.lua, RaceClock.lua, Meter.lua and 3 more | DPS HUD |

### DPS HUD > Layout

| Section | Path | Type | Label | Label chars | Tooltip as a player reads it | Default | min / max / step | Flags | Composed by | Read by | Surface it changes |
|---|---|---|---|---|---|---|---|---|---|---|---|
| Parts | `hud.layout.clock` | bool | Show clock | 10 | Show the fight's clock, counting up from the first hit. | true | n/a | none | host | Hud.lua, Hud_Appearance.lua, Hud_States.lua and 3 more | DPS HUD |
| Parts | `hud.layout.target` | bool | Show target line | 16 | Show the encounter or target, the instance and the difficulty under the clock. | true | n/a | none | host | CombatLog.lua, Hud_States.lua, Identity.lua and 11 more | DPS HUD |
| Parts | `hud.layout.figures` | bool | Show damage and DPS boxes | 25 | Show the Damage and DPS boxes, with your pet's figure beside them. | true | n/a | none | host | Hud_Appearance.lua, Hud_States.lua, RaceWindow_States.lua | DPS HUD |
| Parts | `hud.layout.pace` | bool | Show pace bar | 13 | Show the bar that measures your damage so far against the pace. Hidden while there is nothing to pace against. | true | n/a | none | host | Hud.lua, Hud_Chart.lua, Hud_States.lua and 3 more | DPS HUD |
| Parts | `hud.layout.chart` | bool | Show damage chart | 17 | Show your damage over the fight as columns, with the pace as a line and your long cooldowns as icons. | true | n/a | none | host | Hud_Appearance.lua, Hud_Chart.lua, Hud_States.lua and 11 more | DPS HUD |
| Parts | `hud.layout.spells` | bool | Show spell rows | 15 | Show your spells and your pet's, one row each, in the order the damage meter gives them. | true | n/a | none | host | Casts.lua, Fight.lua, Hud.lua and 10 more | DPS HUD |
| Size | `hud.bars` | number | Spell bars | 10 | How many spell rows the HUD shows, at least 3. More spells than this scroll with the mouse wheel. The HUD keeps one height, so a fight never moves it; dragging its bottom-right corner sets the width, and the height sets these rows, shared a row at a time with the Combat Sequence's while it is docked open. | 5 | 3 / 15 / 1 | none | host | Hud.lua, Hud_Breakdown.lua, Hud_Chrome.lua and 2 more | DPS HUD |
| Size | `hud.width` | number | HUD width (px) | 14 | How wide the HUD is, in pixels. Dragging its bottom-right corner sets it too. | 260 | 260 / 600 / 10 | none | host | Hud.lua, Hud_Chart.lua, Hud_Chrome.lua and 20 more | DPS HUD |
| Size | `hud.scale` | number | HUD scale | 9 | The size of the whole HUD, its text included. Multiplied by Master scale on the General page > Master controls. | 1 | 0.5 / 2 / 0.05 | percent | host | Hud.lua, RaceWindow.lua, BestToast.lua and 10 more | DPS HUD |

### DPS HUD > Clock and figures

| Section | Path | Type | Label | Label chars | Tooltip as a player reads it | Default | min / max / step | Flags | Composed by | Read by | Surface it changes |
|---|---|---|---|---|---|---|---|---|---|---|---|
| Clock font | `hud.clock.font` | string | Font | 4 | The face the clock is drawn in. A face with even-width digits keeps the clock from jumping as it counts. | JetBrains Mono | n/a | disabledIf | LibKa0s | Hud_Appearance.lua, LaneRender.lua, core/Database.lua and 1 more | DPS HUD |
| Clock font | `hud.clock.fontSize` | number | Font size | 9 | The clock's size. It draws about half again as tall as this, as DPS Race's clock does: 26 draws it 40 points high. | 26 | 6 / 32 / 1 | none | LibKa0s | Hud_States.lua, LogTable_View.lua | DPS HUD |
| Clock font | `hud.clock.fontColor` | color | Font color | 10 | The color the text is drawn in. Not read while Use class color is on, except for its opacity, which always applies. | rgba 0.92,0.91,0.88,1 | n/a | none | LibKa0s | by a computed key | DPS HUD |
| Clock font | `hud.clock.useClassColorFont` | bool | Use class color | 15 | Draw this text in the class color instead of the swatch beside it. | false | n/a | none | LibKa0s | by a computed key | DPS HUD |
| Clock font | `hud.clock.fontFlags` | string | Font flags | 10 | Outline and monochrome rendering. From skin follows Font outline on the General page > Skin; any other choice is drawn as picked. | empty (None) | n/a | none | LibKa0s | core/Database.lua | DPS HUD |
| Clock font | `hud.clock.fontShadow` | bool | Font shadow | 11 | Draw a soft shadow behind the text, for legibility over bright art. | false | n/a | disabledIf | LibKa0s | by a computed key | DPS HUD |
| Clock font | `hud.clock.fontFromSkin` | bool | Use the skin's font | 19 | Draw this text in the skin's font. The font picker is not read while this is on. The skin and its font are set on the General page > Skin. | true | n/a | none | LibKa0s | by a computed key | DPS HUD |
| Clock font | `hud.clock.fontColorFromSkin` | bool | Use the skin's color | 20 | Draw this text in the skin's HUD text color. The Font color swatch is not read while this is on, and Use class color comes first. | true | n/a | none | host | by a computed key | DPS HUD |
| Clock font | `hud.clock.fontShadowFromSkin` | bool | Use the skin's shadow | 21 | Draw this text with the skin's shadow. Font shadow is not read while this is on. | true | n/a | none | host | core/Database.lua | DPS HUD |
| Figures font | `hud.figures.font` | string | Font | 4 | The face the Damage and DPS figures are drawn in. | Ka0s Prototype | n/a | disabledIf | LibKa0s | Hud_Appearance.lua, LaneRender.lua, core/Database.lua and 1 more | DPS HUD |
| Figures font | `hud.figures.fontSize` | number | Font size | 9 | Height of the text, in points. | 20 | 6 / 32 / 1 | none | LibKa0s | Hud_States.lua, LogTable_View.lua | DPS HUD |
| Figures font | `hud.figures.fontColor` | color | Font color | 10 | The color the text is drawn in. Not read while Use class color is on, except for its opacity, which always applies. | rgba 0.93,0.93,0.95,1 | n/a | none | LibKa0s | by a computed key | DPS HUD |
| Figures font | `hud.figures.useClassColorFont` | bool | Use class color | 15 | Draw this text in the class color instead of the swatch beside it. | false | n/a | none | LibKa0s | by a computed key | DPS HUD |
| Figures font | `hud.figures.fontFlags` | string | Font flags | 10 | Outline and monochrome rendering. From skin follows Font outline on the General page > Skin; any other choice is drawn as picked. | @skin (From skin) | n/a | none | LibKa0s | core/Database.lua | DPS HUD |
| Figures font | `hud.figures.fontShadow` | bool | Font shadow | 11 | Draw a soft shadow behind the text, for legibility over bright art. | true | n/a | disabledIf | LibKa0s | by a computed key | DPS HUD |
| Figures font | `hud.figures.fontFromSkin` | bool | Use the skin's font | 19 | Draw this text in the skin's font. The font picker is not read while this is on. The skin and its font are set on the General page > Skin. | true | n/a | none | LibKa0s | by a computed key | DPS HUD |
| Figures font | `hud.figures.fontColorFromSkin` | bool | Use the skin's color | 20 | Draw this text in the skin's HUD text color. The Font color swatch is not read while this is on, and Use class color comes first. | true | n/a | none | host | by a computed key | DPS HUD |
| Figures font | `hud.figures.fontShadowFromSkin` | bool | Use the skin's shadow | 21 | Draw this text with the skin's shadow. Font shadow is not read while this is on. | true | n/a | none | host | core/Database.lua | DPS HUD |
| Fight-over card | `hud.figures.overColor` | color | Final DPS color | 15 | The color of the DPS figure on the fight-over card. Not read while Use class color is on, except for its opacity, which always applies. | rgba 0.29,0.82,0.42,1 | n/a | none | LibKa0s | by a computed key | DPS HUD |
| Fight-over card | `hud.figures.useClassColorOverColor` | bool | Use class color | 15 | Take this color from the class color instead of the swatch beside it. | false | n/a | none | LibKa0s | by a computed key | DPS HUD |
| Fight-over card | `hud.figures.overColorMatchDamage` | bool | Same color as Damage | 20 | Draw your DPS, live and after the fight, in the same color as your Damage. The swatch is not read while this is on. | true | n/a | none | host | Hud_States.lua | DPS HUD |
| Box background | `hud.figures.boxBg` | color | Background color | 16 | The fill behind the Damage and DPS boxes. Not read while Use class color is on, except for its opacity, which always applies. | rgba 0.06,0.07,0.09,0.8 | n/a | none | LibKa0s | Hud_Appearance.lua | DPS HUD |
| Box background | `hud.figures.useClassColorBoxBg` | bool | Use class color | 15 | Take this color from the class color instead of the swatch beside it. | false | n/a | none | LibKa0s | by a computed key | DPS HUD |
| Box background | `hud.figures.boxBgFromSkin` | bool | Use the skin's background | 25 | Fill the boxes in the skin's own color. The background swatch is not read while this is on. | true | n/a | none | host | by a computed key | DPS HUD |
| Box border | `hud.figures.boxBorder` | color | Border color | 12 | The edge around the Damage and DPS boxes. Not read while Use class color is on, except for its opacity, which always applies. | rgba 0.16,0.17,0.2,1 | n/a | none | LibKa0s | by a computed key | DPS HUD |
| Box border | `hud.figures.useClassColorBoxBorder` | bool | Use class color | 15 | Take this color from the class color instead of the swatch beside it. | false | n/a | none | LibKa0s | by a computed key | DPS HUD |
| Box border | `hud.figures.boxBorderFromSkin` | bool | Use the skin's color | 20 | Draw the boxes' edge in the skin's own color. The border swatch is not read while this is on. | true | n/a | none | host | by a computed key | DPS HUD |

### DPS HUD > Damage chart

| Section | Path | Type | Label | Label chars | Tooltip as a player reads it | Default | min / max / step | Flags | Composed by | Read by | Surface it changes |
|---|---|---|---|---|---|---|---|---|---|---|---|
| Size | `hud.chart.height` | number | Chart height (px) | 17 | The height of the chart's plot, in pixels. | 80 | 40 / 200 / 2 | none | host | Hud_Chart.lua, Hud.lua, Hud_States.lua and 14 more | DPS HUD |
| Size | `hud.chart.columns` | number | Maximum columns | 15 | The most columns the chart draws. A long fight folds more seconds into each column. | 48 | 8 / 60 / 1 | none | host | Hud_Chart.lua, Hud_Log.lua, LogTable.lua and 7 more | DPS HUD |
| Columns | `hud.chart.barTexture` | string | Bar texture | 11 | The bar's fill texture. | Ka0s Default | n/a | disabledIf | LibKa0s | by a computed key | DPS HUD |
| Columns | `hud.chart.barAlpha` | number | Bar opacity | 11 | How opaque the bar's fill is. | 0.9 | 0 / 1 / 0.05 | percent | LibKa0s | by a computed key | DPS HUD |
| Columns | `hud.chart.barColor` | color | Bar color | 9 | The color the bar's fill is drawn in. Not read while Use class color is on, except for its opacity, which always applies. | rgba 0.36,0.37,0.84,1 | n/a | none | LibKa0s | by a computed key | DPS HUD |
| Columns | `hud.chart.useClassColorBar` | bool | Use class color | 15 | Draw this bar in the class color instead of the swatch beside it. | false | n/a | none | LibKa0s | by a computed key | DPS HUD |
| Columns | `hud.chart.barTextureFromSkin` | bool | Use the skin's texture | 22 | Draw this bar in the skin's texture. The texture picker is not read while this is on. The skin and its texture are set on the General page > Skin. | true | n/a | none | LibKa0s | by a computed key | DPS HUD |
| Lines | `hud.chart.bestColor` | color | Pace line color | 15 | The color of the line that marks the pace. Not read while Use class color is on, except for its opacity, which always applies. | rgba 0.9,0.9,0.92,0.4 | n/a | none | LibKa0s | by a computed key | DPS HUD |
| Lines | `hud.chart.useClassColorBestColor` | bool | Use class color | 15 | Take this color from the class color instead of the swatch beside it. | false | n/a | none | LibKa0s | by a computed key | DPS HUD |
| Lines | `hud.chart.bestColorFromSkin` | bool | Use the skin's color | 20 | Draw this in the skin's color. The Pace line color swatch is not read while this is on, and Use class color comes first. | false | n/a | none | LibKa0s | core/Database.lua, Hud_Chart.lua | DPS HUD |
| Lines | `hud.chart.zeroLine` | bool | Show zero line | 14 | Draw a thin line along the chart's bottom edge. | true | n/a | none | host | Hud_Chart.lua | DPS HUD |
| Cooldowns | `hud.chart.cooldowns` | bool | Show cooldown icons | 19 | Mark each cast of a spell with a long cooldown with its icon along the top of the chart. | true | n/a | none | host | Hud_Chart.lua, Hud.lua, MockFights.lua and 2 more | DPS HUD |
| Cooldowns | `hud.chart.cooldownMin` | number | Shortest cooldown (seconds) | 27 | The shortest base cooldown, in seconds, that earns an icon. Needs Show cooldown icons. | 29 | 5 / 600 / 1 | none | host | Hud_Chart.lua | DPS HUD |

### DPS HUD > Spell rows

| Section | Path | Type | Label | Label chars | Tooltip as a player reads it | Default | min / max / step | Flags | Composed by | Read by | Surface it changes |
|---|---|---|---|---|---|---|---|---|---|---|---|
| Height and icons | `hud.spells.rowHeight` | number | Row height (px) | 15 | The height of each spell row, in pixels. Spell bars, on DPS HUD > Layout > Size, sets how many rows show. | 18 | 12 / 40 / 1 | none | host | Hud_Breakdown.lua, LogTable_View.lua, Results.lua and 1 more | DPS HUD |
| Height and icons | `hud.spells.icons` | bool | Show spell icons | 16 | Draw each spell's icon at the start of its row. | true | n/a | none | host | Hud_Breakdown.lua, Hud_Chart.lua, LaneRender.lua and 2 more | DPS HUD |
| Height and icons | `hud.spells.paw` | bool | Show pet paw | 12 | Mark your pet's spells with a paw. | true | n/a | none | host | Hud_Breakdown.lua, LogTable.lua, LogTable_View.lua | DPS HUD |
| Player bars | `hud.spells.barTexture` | string | Bar texture | 11 | The texture your spell rows' bars and the pace bar's fills are drawn with. | Ka0s Default | n/a | disabledIf | LibKa0s | by a computed key | DPS HUD |
| Player bars | `hud.spells.barAlpha` | number | Bar opacity | 11 | How opaque the bar's fill is. | 0.9 | 0 / 1 / 0.05 | percent | LibKa0s | by a computed key | DPS HUD |
| Player bars | `hud.spells.barColor` | color | Bar color | 9 | The color the bar's fill is drawn in. Not read while Use class color is on, except for its opacity, which always applies. | rgba 0.36,0.37,0.84,1 | n/a | none | LibKa0s | by a computed key | DPS HUD |
| Player bars | `hud.spells.useClassColorBar` | bool | Use class color | 15 | Draw this bar in the class color instead of the swatch beside it. | false | n/a | none | LibKa0s | by a computed key | DPS HUD |
| Player bars | `hud.spells.barTextureFromSkin` | bool | Use the skin's texture | 22 | Draw this bar in the skin's texture. The texture picker is not read while this is on. The skin and its texture are set on the General page > Skin. | true | n/a | none | LibKa0s | by a computed key | DPS HUD |
| Pet bars | `hud.spells.petColor` | color | Pet bar color | 13 | The color of your pet's spell rows, and of its casts' names in the Combat Sequence. Not read while Use class color is on, except for its opacity, which always applies. | rgba 0.24,0.6,0.3,0.9 | n/a | none | LibKa0s | Hud_Appearance.lua, Hud_Breakdown.lua, LogTable.lua | DPS HUD |
| Pet bars | `hud.spells.useClassColorPetColor` | bool | Use class color | 15 | Take this color from the class color instead of the swatch beside it. | false | n/a | none | LibKa0s | by a computed key | DPS HUD |
| Bar border | `hud.spells.borderShow` | bool | Show border | 11 | Draw a border round each spell row's bar, on the HUD and in the fight detail. | false | n/a | disabledIf | LibKa0s | by a computed key | DPS HUD |
| Bar border | `hud.spells.borderStyle` | string | Border style | 12 | The border texture. | Solid | n/a | disabledIf | LibKa0s | LaneRender.lua, core/SkinSetup.lua | DPS HUD |
| Bar border | `hud.spells.borderSize` | number | Border thickness (px) | 21 | Border edge width, in pixels. | 1 | 0 / 16 / 1 | disabledIf | LibKa0s | LaneRender.lua, Style.lua, core/SkinSetup.lua | DPS HUD |
| Bar border | `hud.spells.borderColor` | color | Border color | 12 | The color the border is drawn in. Not read while Use class color is on, except for its opacity, which always applies. | rgba 0,0,0,1 | n/a | none | LibKa0s | by a computed key | DPS HUD |
| Bar border | `hud.spells.useClassColorBorder` | bool | Use class color | 15 | Draw this border in the class color instead of the swatch beside it. | false | n/a | none | LibKa0s | by a computed key | DPS HUD |
| Bar border | `hud.spells.borderStyleFromSkin` | bool | Use the skin's border | 21 | Draw this border in the skin's border style and thickness. A skin with no border style of its own leaves them to the pickers and Show border. | false | n/a | none | LibKa0s | core/Database.lua | DPS HUD |
| Bar border | `hud.spells.borderColorFromSkin` | bool | Use the skin's color | 20 | Draw the border in the skin's bar border color. The border color swatch is not read while this is on, and Use class color comes first. | false | n/a | none | host | core/Database.lua | DPS HUD |
| Row font | `hud.spells.font` | string | Font | 4 | The face the spell names and amounts are drawn in. | Ka0s Prototype | n/a | disabledIf | LibKa0s | Hud_Appearance.lua, LaneRender.lua, core/Database.lua and 1 more | DPS HUD |
| Row font | `hud.spells.fontSize` | number | Font size | 9 | Height of the text, in points. | 10 | 6 / 32 / 1 | none | LibKa0s | Hud_States.lua, LogTable_View.lua | DPS HUD |
| Row font | `hud.spells.fontColor` | color | Font color | 10 | The color the text is drawn in. Not read while Use class color is on, except for its opacity, which always applies. | rgba 1,1,1,1 | n/a | none | LibKa0s | by a computed key | DPS HUD |
| Row font | `hud.spells.useClassColorFont` | bool | Use class color | 15 | Draw this text in the class color instead of the swatch beside it. | false | n/a | none | LibKa0s | by a computed key | DPS HUD |
| Row font | `hud.spells.fontFlags` | string | Font flags | 10 | Outline and monochrome rendering. From skin follows Font outline on the General page > Skin; any other choice is drawn as picked. | @skin (From skin) | n/a | none | LibKa0s | core/Database.lua | DPS HUD |
| Row font | `hud.spells.fontShadow` | bool | Font shadow | 11 | Draw a soft shadow behind the text, for legibility over bright art. | true | n/a | disabledIf | LibKa0s | by a computed key | DPS HUD |
| Row font | `hud.spells.fontFromSkin` | bool | Use the skin's font | 19 | Draw this text in the skin's font. The font picker is not read while this is on. The skin and its font are set on the General page > Skin. | true | n/a | none | LibKa0s | by a computed key | DPS HUD |
| Row font | `hud.spells.fontColorFromSkin` | bool | Use the skin's color | 20 | Draw this text in the skin's HUD text color. The Font color swatch is not read while this is on, and Use class color comes first. | true | n/a | none | host | by a computed key | DPS HUD |
| Row font | `hud.spells.fontShadowFromSkin` | bool | Use the skin's shadow | 21 | Draw this text with the skin's shadow. Font shadow is not read while this is on. | true | n/a | none | host | core/Database.lua | DPS HUD |

### DPS HUD > Window

| Section | Path | Type | Label | Label chars | Tooltip as a player reads it | Default | min / max / step | Flags | Composed by | Read by | Surface it changes |
|---|---|---|---|---|---|---|---|---|---|---|---|
| Title bar and footer | `hud.window.title` | bool | Show title | 10 | Write Combat Trail in the title bar. | true | n/a | none | host | Hud.lua, LogWindow.lua, RaceWindow.lua and 26 more | DPS HUD |
| Title bar and footer | `hud.window.footer` | bool | Show footer | 11 | Show the line along the bottom that says what the HUD is doing. | true | n/a | none | host | Hud.lua, LogWindow.lua, RaceWindow.lua and 1 more | DPS HUD |
| Title bar and footer | `hud.window.folded` | bool | Minimized | 9 | none | false | n/a | skipRender | host | Hud.lua, Hud_Chrome.lua, LogWindow.lua and 3 more | DPS HUD |
| Background | `hud.window.bg` | color | Background color | 16 | The fill behind the whole HUD. Not read while Use class color is on, except for its opacity, which always applies. | rgba 0.06,0.06,0.08,0.94 | n/a | none | LibKa0s | Hud_Appearance.lua, Hud_Chart.lua, LaneAnchor.lua and 11 more | DPS HUD |
| Background | `hud.window.useClassColorBg` | bool | Use class color | 15 | Take this color from the class color instead of the swatch beside it. | false | n/a | none | LibKa0s | by a computed key | DPS HUD |
| Background | `hud.window.bgFromSkin` | bool | Use the skin's background | 25 | Fill the HUD in the skin's own color. The background swatch is not read while this is on. | true | n/a | none | host | by a computed key | DPS HUD |
| Border | `hud.window.border` | color | Border color | 12 | The edge around the whole HUD. Not read while Use class color is on, except for its opacity, which always applies. | rgba 0.24,0.24,0.27,1 | n/a | none | LibKa0s | BestToast.lua, Hud_Appearance.lua, LaneAnchor.lua and 6 more | DPS HUD |
| Border | `hud.window.useClassColorBorder` | bool | Use class color | 15 | Take this color from the class color instead of the swatch beside it. | false | n/a | none | LibKa0s | by a computed key | DPS HUD |
| Border | `hud.window.borderFromSkin` | bool | Use the skin's color | 20 | Draw the HUD's edge in the skin's own color. The border swatch is not read while this is on. | true | n/a | none | host | by a computed key | DPS HUD |
| Position | `hud.position.point` | string | Point | 5 | The point of the HUD that is placed. | TOPRIGHT (Top right) | n/a | none | host | BestToast.lua, Countdown.lua, Hud.lua and 4 more | DPS HUD |
| Position | `hud.position.relPoint` | string | Relative point | 14 | The point of the screen it is placed at. | TOPRIGHT (Top right) | n/a | none | host | Hud.lua, LaneAnchor.lua, LogWindow.lua and 2 more | DPS HUD |
| Position | `hud.position.x` | number | X offset | 8 | Horizontal offset of the HUD from its point, in pixels. Dragging the title bar sets it too. | -60 | -2000 / 2000 / 1 | none | LibKa0s | Casts.lua, CombatLog.lua, Dummies.lua and 15 more | DPS HUD |
| Position | `hud.position.y` | number | Y offset | 8 | Vertical offset of the HUD from its point, in pixels. Dragging the title bar sets it too. | -160 | -2000 / 2000 / 1 | none | LibKa0s | Dummies.lua, Hud.lua, Hud_States.lua and 11 more | DPS HUD |
| Layer | `hud.window.strata` | string | Frame strata | 12 | The layer this frame draws in. Background and Low draw under most of the interface, Medium is the default for displays, and High draws over other windows, in the same layer as the game's Settings window. | MEDIUM (Medium) | n/a | none | host | Hud_Appearance.lua, Hud.lua, LaneAnchor.lua | DPS HUD |
| Layer | `hud.window.alpha` | number | HUD opacity | 11 | How opaque the whole HUD is. Multiplied by Master opacity on the General page > Master controls. | 1 | 0.1 / 1 / 0.05 | percent | host | Hud_Appearance.lua, Hud.lua, LogWindow.lua and 1 more | DPS HUD |

### Combat Sequence > General

| Section | Path | Type | Label | Label chars | Tooltip as a player reads it | Default | min / max / step | Flags | Composed by | Read by | Surface it changes |
|---|---|---|---|---|---|---|---|---|---|---|---|
| none | `sequence.enabled` | bool | Enable the Combat Sequence | 26 | Record your casts, your pet's casts, the buffs you gain and lose, the debuffs on you and your target, and your death during each fight, in order, and show them in the DPS HUD's Combat Sequence section or its own window. Off, nothing is recorded and the HUD's Combat Sequence control is hidden. | true | n/a | none | host | Hud_Log.lua, CombatLog.lua, Diagnostics.lua and 10 more | Combat Sequence |
| Where it shows | `sequence.drawer.shown` | bool | Show the Combat Sequence | 24 | Open the Combat Sequence now, docked in the DPS HUD or in its own window. The HUD's Combat Sequence control and /ct sequence toggle it too. | true | n/a | none | host | Hud_Log.lua, LogTable.lua, LogWindow.lua and 7 more | Combat Sequence |
| Where it shows | `sequence.home` | string | Where the Combat Sequence lives | 31 | Docked: a drawer under the DPS HUD's spell rows, at the HUD's width. In its own window: a wider companion window with an Info column. The drawer's detach mark and the window's dock mark switch it too. | docked (Docked in the DPS HUD) | n/a | none | host | Hud_Log.lua, LogTable.lua, LogWindow.lua | Combat Sequence |

### Combat Sequence > Docked drawer

| Section | Path | Type | Label | Label chars | Tooltip as a player reads it | Default | min / max / step | Flags | Composed by | Read by | Surface it changes |
|---|---|---|---|---|---|---|---|---|---|---|---|
| none | `sequence.drawer.chips` | bool | Show the filter chips | 21 | Show the Casts, Pet, Buffs and Debuffs chips under the drawer's heading. The eye in the drawer's heading shows and hides them too. | false | n/a | none | host | Hud_Log.lua, BestToast.lua, Hud.lua and 8 more | Combat Sequence |
| none | `sequence.drawer.rows` | number | Rows shown | 10 | How many events the drawer shows at a time; older ones scroll with the mouse wheel. The DPS HUD keeps one height with the drawer in it, and dragging its corner sets these rows too. | 5 | 3 / 20 / 1 | none | host | Hud.lua, Hud_Log.lua, Diagnostics.lua and 14 more | Combat Sequence |

### Combat Sequence > Detached window

| Section | Path | Type | Label | Label chars | Tooltip as a player reads it | Default | min / max / step | Flags | Composed by | Read by | Surface it changes |
|---|---|---|---|---|---|---|---|---|---|---|---|
| Rows | `sequence.window.chips` | bool | Show the filter chips | 21 | Show the Casts, Pet, Buffs and Debuffs chips under the window's status line. The eye on the window's title bar shows and hides them too. | false | n/a | none | host | LogWindow.lua, BestToast.lua, Hud.lua and 8 more | Combat Sequence |
| Rows | `sequence.window.fill` | bool | Fill the window with rows | 25 | Show as many events as the window's height holds. Off, the window shows Rows shown and is as tall as they need. | true | n/a | none | host | LogWindow.lua, RaceWindow_States.lua, Results_Targets.lua | Combat Sequence |
| Rows | `sequence.window.rows` | number | Rows shown | 10 | How many events the window shows at a time. Needs Fill the window with rows off. | 12 | 3 / 40 / 1 | disabledIf | host | LogWindow.lua, Diagnostics.lua, Hud.lua and 14 more | Combat Sequence |
| Lock, scale and opacity | `sequence.window.locked` | bool | Lock the window | 15 | Stop the window from being dragged or resized. Lock frame, on the General page > Master controls, locks it too. | false | n/a | none | host | LogWindow.lua, Diagnostics.lua, Hud.lua and 4 more | Combat Sequence |
| Lock, scale and opacity | `sequence.window.scale` | number | Window scale | 12 | The size of the window, its text included. Multiplied by Master scale on the General page > Master controls. | 1 | 0.5 / 2 / 0.05 | percent | host | LogWindow.lua, BestToast.lua, Hud.lua and 10 more | Combat Sequence |
| Lock, scale and opacity | `sequence.window.alpha` | number | Window opacity | 14 | How opaque the window is, its background and its text together. Multiplied by Master opacity on the General page > Master controls. | 1 | 0.1 / 1 / 0.05 | percent | host | LogWindow.lua, Hud.lua, Hud_Appearance.lua and 1 more | Combat Sequence |
| Lock, scale and opacity | `sequence.window.folded` | bool | Minimized | 9 | none | false | n/a | skipRender | host | LogWindow.lua, Hud.lua, Hud_Chrome.lua and 3 more | Combat Sequence |

### Combat Sequence > Order and display

| Section | Path | Type | Label | Label chars | Tooltip as a player reads it | Default | min / max / step | Flags | Composed by | Read by | Surface it changes |
|---|---|---|---|---|---|---|---|---|---|---|---|
| Order | `sequence.view.sort` | string | Sort order | 10 | Newest first puts the newest event at the top; oldest first puts it at the bottom. A click on the Time header flips it. Either way the sequence keeps the newest event in view until you scroll away. | newest (Newest first) | n/a | none | host | Hud_Log.lua, LogTable.lua, LogWindow.lua and 31 more | Combat Sequence |
| Order | `sequence.view.throttle` | string | Show new rows | 13 | How fast new events appear in the drawer and the window. Instant shows each at the next repaint; at most one row every N ms lets them in one at a time; in batches shows every waiting event together, every N ms. This only slows the display: every event is still recorded and saved. | instant (Instant) | n/a | none | host | Hud_Log.lua, LogWindow.lua, LogTable.lua | Combat Sequence |
| Order | `sequence.view.throttleMs` | number | N (ms) | 6 | The milliseconds between new rows, or between batches. Needs Show new rows other than Instant. | 250 | 50 / 1000 / 10 | disabledIf | host | Hud_Log.lua, LogWindow.lua, LogTable.lua | Combat Sequence |
| Size | `sequence.view.fontSize` | number | Text size | 9 | The size of the events' text, in points. Larger text widens the columns. | 10 | 8 / 16 / 1 | none | host | LogTable_View.lua, Hud_States.lua | Combat Sequence |
| Size | `sequence.view.rowHeight` | number | Row height (px) | 15 | The height of each event's row, in pixels. Taller rows make the drawer and the window taller. | 14 | 12 / 28 / 1 | none | host | LogTable_View.lua, Hud_Breakdown.lua, Results.lua and 1 more | Combat Sequence |
| Columns | `sequence.view.timeFormat` | string | Time | 4 | From the pull: seconds since the fight started. Clock time: the time of day. | pull (From the pull) | n/a | none | host | LogTable.lua, Results_Log.lua | Combat Sequence |
| Columns | `sequence.view.columns.info` | bool | Show the Info column | 20 | Show Interrupted, for a cast that was cut short, in its own column, where there is room: the detached window and the Results fight detail. | true | n/a | none | host | Diagnostics.lua, Hud_States.lua, LogTable.lua and 5 more | Combat Sequence |
| Columns | `sequence.view.columns.spell` | bool | Show the Spell column | 21 | Show the spell and its icon. Time and Event always show. | true | n/a | none | host | LogTable.lua, LogTable_View.lua | Combat Sequence |
| Color-blind safety | `sequence.view.washes` | bool | Row washes | 10 | Tint the rows of debuffs going on and of long-cooldown casts. Off, every row has the plain stripe. | true | n/a | none | host | LogTable.lua, Results_Log.lua | Combat Sequence |

### Combat Sequence > What to show

| Section | Path | Type | Label | Label chars | Tooltip as a player reads it | Default | min / max / step | Flags | Composed by | Read by | Surface it changes |
|---|---|---|---|---|---|---|---|---|---|---|---|
| none | `sequence.show.casts` | bool | Your casts | 10 | Show the spells you cast. | true | n/a | none | host | Casts.lua, Hud.lua, Hud_Chart.lua and 8 more | Combat Sequence |
| none | `sequence.show.petCasts` | bool | Your pet's casts | 16 | Show the spells your pet casts. | true | n/a | none | host | by a computed key | Combat Sequence |
| none | `sequence.show.playerBuffs` | bool | Buffs gained / lost on you | 26 | Show the buffs you gain, and when each one ends. | true | n/a | none | host | by a computed key | Combat Sequence |
| none | `sequence.show.playerDebuffs` | bool | Debuffs on you | 14 | Show the debuffs put on you, and when each one ends. | true | n/a | none | host | by a computed key | Combat Sequence |
| none | `sequence.show.targetDebuffs` | bool | Your debuffs on your target | 27 | Show the debuffs you put on your target, and when each one ends. | true | n/a | none | host | by a computed key | Combat Sequence |
| none | `sequence.show.deaths` | bool | Deaths | 6 | Show your death. | true | n/a | none | host | Results_Log.lua | Combat Sequence |
| none | `sequence.show.autoAttacks` | bool | Show auto attacks | 17 | Show Auto Shot and Shoot among your casts. Off, they are hidden. A fight's saved sequence never keeps them. | false | n/a | none | host | LogTable.lua | Combat Sequence |

### Combat Sequence > Storage

| Section | Path | Type | Label | Label chars | Tooltip as a player reads it | Default | min / max / step | Flags | Composed by | Read by | Surface it changes |
|---|---|---|---|---|---|---|---|---|---|---|---|
| none | `sequence.store.enabled` | bool | Save a sequence with each fight | 31 | Keep each stored fight's Combat Sequence, for the Combat Sequence section of its Results detail. Takes hold from the next fight. | true | n/a | none | host | CombatLog.lua, Diagnostics.lua, Hud.lua and 10 more | Combat Sequence |
| Limits | `sequence.store.lines` | number | Lines kept per fight | 20 | The most lines a fight's saved sequence keeps, the newest. More lines make the saved history larger. | 400 | 100 / 1000 / 50 | none | host | CombatLog.lua, Diagnostics.lua, Hud_States.lua and 3 more | Combat Sequence |
| Limits | `sequence.store.fights` | number | Fights that keep their sequence (0 = all) | 41 | Only the newest stored fights keep their saved sequence; an older fight stays in the history without it. 0 keeps every fight's sequence. Applied when the history is next tidied: at login, once a day, or with /ct purge. | 100 | 0 / 500 / 10 | none | host | Retention.lua, BestToast.lua, LateIgnore.lua and 10 more | Combat Sequence |
| Saved | `sequence.store.categories.casts` | bool | Your casts | 10 | Save these lines with each fight. Separate from What to show, which only filters the live views. | true | n/a | none | host | Casts.lua, Hud.lua, Hud_Chart.lua and 8 more | Combat Sequence |
| Saved | `sequence.store.categories.petCasts` | bool | Your pet's casts | 16 | Save these lines with each fight. Separate from What to show, which only filters the live views. | true | n/a | none | host | by a computed key | Combat Sequence |
| Saved | `sequence.store.categories.playerBuffs` | bool | Buffs gained / lost on you | 26 | Save these lines with each fight. Separate from What to show, which only filters the live views. | true | n/a | none | host | by a computed key | Combat Sequence |
| Saved | `sequence.store.categories.playerDebuffs` | bool | Debuffs on you | 14 | Save these lines with each fight. Separate from What to show, which only filters the live views. | true | n/a | none | host | by a computed key | Combat Sequence |
| Saved | `sequence.store.categories.targetDebuffs` | bool | Your debuffs on your target | 27 | Save these lines with each fight. Separate from What to show, which only filters the live views. | true | n/a | none | host | by a computed key | Combat Sequence |
| Saved | `sequence.store.categories.deaths` | bool | Deaths | 6 | Save these lines with each fight. Separate from What to show, which only filters the live views. | true | n/a | none | host | Results_Log.lua | Combat Sequence |

### Combat Sequence > Results window

| Section | Path | Type | Label | Label chars | Tooltip as a player reads it | Default | min / max / step | Flags | Composed by | Read by | Surface it changes |
|---|---|---|---|---|---|---|---|---|---|---|---|
| Combat Sequence section | `sequence.results.jumpToCast` | bool | Jump to the Timeline on clicking a cast | 39 | A click on a CAST row in a fight's Combat Sequence section opens the ability timeline at that cast. | true | n/a | none | host | Results_Log.lua | Combat Sequence |
| Chips each fight opens on | `sequence.results.chips.casts` | bool | Casts | 5 | Turn this chip on when a fight's Combat Sequence section opens. A click on the chip still turns it on or off for the fight shown. | true | n/a | none | host | Casts.lua, Hud.lua, Hud_Chart.lua and 8 more | Combat Sequence |
| Chips each fight opens on | `sequence.results.chips.pet` | bool | Pet | 3 | Turn this chip on when a fight's Combat Sequence section opens. A click on the chip still turns it on or off for the fight shown. | true | n/a | none | host | Casts.lua, CombatLog.lua, Diagnostics.lua and 18 more | Combat Sequence |
| Chips each fight opens on | `sequence.results.chips.buffs` | bool | Buffs | 5 | Turn this chip on when a fight's Combat Sequence section opens. A click on the chip still turns it on or off for the fight shown. | true | n/a | none | host | by a computed key | Combat Sequence |
| Chips each fight opens on | `sequence.results.chips.debuffs` | bool | Debuffs | 7 | Turn this chip on when a fight's Combat Sequence section opens. A click on the chip still turns it on or off for the fight shown. | true | n/a | none | host | by a computed key | Combat Sequence |

### History > Recording filters

| Section | Path | Type | Label | Label chars | Tooltip as a player reads it | Default | min / max / step | Flags | Composed by | Read by | Surface it changes |
|---|---|---|---|---|---|---|---|---|---|---|---|
| Which fights | `history.minLength` | number | Minimum fight length (seconds) | 30 | A fight shorter than this is shown on the DPS HUD but not stored. The default is 30 seconds. | 30 | 0 / 300 / 5 | none | host | Hud.lua, Filters.lua, Hud_States.lua | Results window and history |
| Which fights | `history.bossesOnly` | bool | Bosses only | 11 | Store only boss encounters. Trash, the open world and training dummies are still shown on the DPS HUD. | false | n/a | none | host | Filters.lua, Results_Fights.lua, Results_Races.lua | Results window and history |
| Content to store | `history.content.raid` | bool | Raids | 5 | Store the fights you have here. Off, they are still shown on the DPS HUD. | true | n/a | none | host | MockFights.lua | Results window and history |
| Content to store | `history.content.dungeon` | bool | Dungeons | 8 | Store the fights you have here. Off, they are still shown on the DPS HUD. | true | n/a | none | host | MockFights.lua | Results window and history |
| Content to store | `history.content.mplus` | bool | Mythic+ dungeons | 16 | Store the fights you have here. Off, they are still shown on the DPS HUD. | true | n/a | Retail only | host | by a computed key | Results window and history |
| Content to store | `history.content.delve` | bool | Delves | 6 | Store the fights you have here. Off, they are still shown on the DPS HUD. | true | n/a | Retail only | host | MockFights.lua | Results window and history |
| Content to store | `history.content.bg` | bool | Battlegrounds | 13 | Store the fights you have here. Off, they are still shown on the DPS HUD. | true | n/a | none | host | Hud_Appearance.lua, Hud_Chart.lua, LaneAnchor.lua and 11 more | Results window and history |
| Content to store | `history.content.arena` | bool | Arenas | 6 | Store the fights you have here. Off, they are still shown on the DPS HUD. | true | n/a | Retail only | host | MockFights.lua | Results window and history |
| Content to store | `history.content.world` | bool | Open world | 10 | Store the fights you have here. Off, they are still shown on the DPS HUD. | true | n/a | none | host | MockFights.lua | Results window and history |
| Content to store | `history.content.dummy` | bool | Training dummies | 16 | Store the fights you have here. Off, they are still shown on the DPS HUD. | true | n/a | none | host | BestToast.lua, MockFights.lua | Results window and history |
| Content to store | `history.content.scenario` | bool | Scenarios | 9 | Store the fights you have here. Off, they are still shown on the DPS HUD. | true | n/a | none | host | Diagnostics.lua, Preview.lua, Sim.lua | Results window and history |

### History > History

| Section | Path | Type | Label | Label chars | Tooltip as a player reads it | Default | min / max / step | Flags | Composed by | Read by | Surface it changes |
|---|---|---|---|---|---|---|---|---|---|---|---|
| none | `history.days` | number | Keep history for (days, 0 = forever) | 36 | Stored fights older than this many days are removed, at login and once a day while you play. 0 keeps every fight. | 90 | 0 / 365 / 1 | none | host | Results.lua, Results_Fights.lua, Results_InsightsData.lua and 1 more | Results window and history |
| none | `history.keepBests` | bool | Never purge a fight that holds a best | 37 | Keep a fight however old it is while it is your best on its board: your top DPS for one character and spec on one encounter or target at one difficulty. | true | n/a | none | host | Retention.lua | Results window and history |
| none | `history.maxFights` | number | Maximum stored fights (0 = no limit) | 36 | The most fights kept; past it the oldest go first. While Never purge a fight that holds a best is on, a fight that holds a best always stays and is not counted here. 0 keeps any number. | 500 | 0 / 1000 / 50 | none | host | Retention.lua | Results window and history |

### History > Results window

| Section | Path | Type | Label | Label chars | Tooltip as a player reads it | Default | min / max / step | Flags | Composed by | Read by | Surface it changes |
|---|---|---|---|---|---|---|---|---|---|---|---|
| Size | `results.scale` | number | Window scale | 12 | The size of the Results window, its text included, and of the ability timeline, the gear view and the compare that open over it. Multiplied by Master scale on the General page > Master controls. | 1 | 0.5 / 2 / 0.05 | percent | host | Results.lua, Results_Compare.lua, Results_Gear.lua and 10 more | Results window and history |
| Size | `results.rowHeight` | number | Row height (px) | 15 | The height of each row in the Results window's list of fights, in pixels. | 18 | 14 / 32 / 1 | none | host | Results.lua, Results_Table.lua, Hud_Breakdown.lua and 1 more | Results window and history |
| Behavior | `results.closeInCombat` | bool | Close when combat starts | 24 | Close the Results window, and the timeline, gear view and compare over it, when you enter combat. Open it again mid-fight and it stays open until the next pull. | true | n/a | none | host | Results.lua | Results window and history |
| Behavior | `results.shareTalents` | bool | Include talents link when sharing | 33 | Add the fight's talents to the shared line as a link others can click to see the talent tree. When the line and the link would be too long for one chat message, the link follows as a second one. | true | n/a | none | host | Share.lua | Results window and history |
| Ability timeline | `results.timelineMarks` | string | Casts in By ability | 19 | How the ability timeline's By ability lanes show each cast: the ability's icon (hover it for the spell and its time) or a thin tick line. Either way a pet's cast is green and yours blue. The timeline's Icons and Ticks words switch it too. | icon (Ability icons) | n/a | none | host | Results.lua, Results_TimelineMarks.lua, Results_Timeline.lua | Results window and history |

### History > Usage

| Section | Path | Type | Label | Label chars | Tooltip as a player reads it | Default | min / max / step | Flags | Composed by | Read by | Surface it changes |
|---|---|---|---|---|---|---|---|---|---|---|---|
| none | `global.usage.hidden` | string | Hidden items | 12 | Account-wide: shared by every profile. Item IDs, comma-separated, that the Results window's Usage never lists, on any fight. A fight that used one still records it, so taking it off the list brings it back. | empty | n/a | skipRender | host | Usage.lua, Dummies.lua, core/Database.lua | Results window and history |
| none | `global.usage.hiddenSpells` | string | Hidden buffs | 12 | Account-wide: shared by every profile. Buff spell IDs, comma-separated, that the Results window's Usage never lists, on any fight. A fight that had one still records it, so taking it off the list brings it back. | empty | n/a | skipRender | host | Usage.lua | Results window and history |

### History > Training dummies

| Section | Path | Type | Label | Label chars | Tooltip as a player reads it | Default | min / max / step | Flags | Composed by | Read by | Surface it changes |
|---|---|---|---|---|---|---|---|---|---|---|---|
| none | `dummies.custom` | string | Your training dummies | 21 | The creatures this profile counts as training dummies, and any built-in it switches off: id:category entries and -id, comma-separated. A fight on one is stored as a Training dummies fight. | empty | n/a | skipRender | host | Dummies.lua, RaceWindow_States.lua | Results window and history |

### History > New-best toast

| Section | Path | Type | Label | Label chars | Tooltip as a player reads it | Default | min / max / step | Flags | Composed by | Read by | Surface it changes |
|---|---|---|---|---|---|---|---|---|---|---|---|
| none | `toast.races` | bool | Toast a race's new best | 23 | When a race sets a new best on its board (character, spec, dummy kind and length), a toast near the top of the screen says by how much. A board's first race has nothing to beat and shows none. | true | n/a | Retail only | host | BestToast.lua, Results_Insights.lua, Results_InsightsData.lua and 1 more | Results window and history |
| none | `toast.fights` | bool | Toast a fight's new best | 24 | When a stored fight sets a new best on its board (character and spec on one boss or target at one difficulty), a toast near the top of the screen says by how much. A board's first fight has nothing to beat and shows none. | false | n/a | none | host | BestToast.lua, LateIgnore.lua, Loadouts.lua and 10 more | Results window and history |
| none | `toast.sound` | bool | Play a sound | 12 | Play an alert sound as the toast appears. | true | n/a | none | host | BestToast.lua | Results window and history |
| none | `toast.soundKey` | string | Toast sound | 11 | The sound the toast plays. Default is the game's alert; every other entry comes from LibSharedMedia. Play a sound turns it on and off. | Default | n/a | none | host | BestToast.lua | Results window and history |
| none | `toast.duration` | number | Toast duration (seconds) | 24 | How long the toast stays before it closes by itself. It waits while the pointer is over it, and closes at once on its X or a right-click. 3 to 30. | 10 | 3 / 30 / 1 | none | host | BestToast.lua, Fight.lua, Hud.lua and 13 more | Results window and history |
| none | `toast.scale` | number | Toast scale | 11 | The toast's size. It grows and shrinks about the place you dragged it to. 0.5 to 2.0. | 1 | 0.5 / 2 / 0.05 | none | host | BestToast.lua, Hud.lua, LaneRender.lua and 10 more | Results window and history |

### Race mode > General

| Section | Path | Type | Label | Label chars | Tooltip as a player reads it | Default | min / max / step | Flags | Composed by | Read by | Surface it changes |
|---|---|---|---|---|---|---|---|---|---|---|---|
| none | `race.enabled` | bool | Race mode | 9 | Time a fight on a training dummy against a set length, and keep your best on each dummy and length. Off, no new race starts: the Race window stays hidden and nothing is shown or armed by itself. Your saved races stay in your history. | true | n/a | Retail only | host | Hud.lua, RaceWindow.lua, CombatLog.lua and 10 more | Race window |
| Starting a race | `race.defaultLength` | number | Default race length | 19 | The race length the Race window offers until you pick another. The last length you arm is remembered until you change this. | 60 (1:00) | n/a | Retail only | host | RaceWindow.lua | Race window |
| Starting a race | `race.autoArm` | bool | Arm on a training dummy | 23 | Arm a race by itself when you target a training dummy out of combat, at the length Arm Race would use; your first hit starts it. Targeting anything else (or nothing) before the pull cancels it. Nothing arms in combat, in instances, over a result, or while a race waits for its result. | false | n/a | Retail only | host | AutoArm.lua | Race window |
| Near a training dummy | `race.autoShow` | bool | Show the Race window near a training dummy | 42 | Open the Race window by itself, with the DPS HUD beside it, while a training dummy is your target or has its nameplate up, outside instances. It closes a few seconds after the last one is gone, and stays closed once you close it until you next come near one. | true | n/a | Retail only | host | AutoArm.lua, Hud.lua | Race window |
| Near a training dummy | `race.autoShowHud` | bool | Show the DPS HUD near a training dummy | 38 | Open the DPS HUD by itself near a training dummy, with the Race window beside it: the Race window never shows without the DPS HUD, so this or Show the Race window near a training dummy opens both. The DPS HUD fades after a fight by its own rules and takes the Race window with it; both come back the next time a dummy is targeted or comes into view. Both close a few seconds after the last dummy is gone, unless a fight is on the DPS HUD or you opened or pinned it yourself. Once you close either, they stay closed until you next come near a dummy. | true | n/a | Retail only | host | AutoArm.lua, Hud.lua | Race window |

### Race mode > End of the race

| Section | Path | Type | Label | Label chars | Tooltip as a player reads it | Default | min / max / step | Flags | Composed by | Read by | Surface it changes |
|---|---|---|---|---|---|---|---|---|---|---|---|
| Countdown | `race.centerCountdown` | bool | Center-screen countdown | 23 | Large numbers in the middle of the screen for the last seconds of the race, one a second down to 1, like a pull timer. Only you see them. | true | n/a | Retail only | host | Countdown.lua, core/CalloutSetup.lua | Race window |
| Countdown | `race.finalCountdown` | number | Center countdown from (seconds) | 31 | How many seconds before the buzzer the center countdown starts. 3 to 20. Numbers above the call-out's Speak numbers from are shown, not said. | 10 | 3 / 20 / 1 | Retail only | host | Countdown.lua | Race window |
| At the buzzer | `race.buzzer` | bool | STOP at the buzzer | 18 | The call-out in the middle of the screen says STOP, in its voice, the moment the race ends. | true | n/a | Retail only | host | Countdown.lua, Hud_Chart.lua, Race.lua and 1 more | Race window |
| At the buzzer | `race.hintDelay` | number | Sticky-combat hint after (seconds) | 34 | How long combat may hold after the buzzer before the Race window suggests ways to drop it. 5 to 60 seconds. | 15 | 5 / 60 / 1 | Retail only | host | RaceWindow.lua, SimRace.lua | Race window |

### Race mode > callout

| Section | Path | Type | Label | Label chars | Tooltip as a player reads it | Default | min / max / step | Flags | Composed by | Read by | Surface it changes |
|---|---|---|---|---|---|---|---|---|---|---|---|
| none | `callout.font` | string | Font | 4 | The call-out's face. Skin font is your skin's, Game default the game's own. | Ka0s Oxanium SemiBold | n/a | skipRender, Retail only | LibKa0s | libs/LibKa0s/Callout.lua | Race window |
| none | `callout.size` | number | Size | 4 | The height of the call-out's text, 32 to 200. | 96 | 32 / 200 / 1 | skipRender, Retail only | LibKa0s | libs/LibKa0s/Callout.lua | Race window |
| none | `callout.alpha` | number | Opacity | 7 | Opacity of the call-out at its peak; its end fade runs from here. | 1 | 0.1 / 1 / 0.05 | skipRender, Retail only, percent | LibKa0s | libs/LibKa0s/Callout.lua | Race window |
| none | `callout.tagScale` | number | Tag line scale | 14 | Scales the smaller line under a call-out's word, as a share of the word's size. | 0.45 | 0.2 / 1 / 0.05 | skipRender, Retail only, percent | LibKa0s | libs/LibKa0s/Callout.lua | Race window |
| none | `callout.outline` | string | Outline | 7 | The outline drawn around each letter. | THICKOUTLINE (Thick outline) | n/a | skipRender, Retail only | LibKa0s | libs/LibKa0s/Callout.lua | Race window |
| none | `callout.shadow` | bool | Shadow | 6 | A black shadow behind the text, drawn while Use the skin's shadow is off. | true | n/a | skipRender, disabledIf, Retail only | LibKa0s | libs/LibKa0s/Callout.lua | Race window |
| none | `callout.fontShadowFromSkin` | bool | Use the skin's shadow | 21 | Draw the text with your skin's shadow. Shadow and its offsets are not read while this is on. | false | n/a | skipRender, Retail only | LibKa0s | libs/LibKa0s/Callout.lua | Race window |
| none | `callout.shadowX` | number | Shadow X offset | 15 | How far the shadow sits from the text, -20 to 20. | 1 | -20 / 20 / 1 | skipRender, disabledIf, Retail only | LibKa0s | libs/LibKa0s/Callout.lua | Race window |
| none | `callout.shadowY` | number | Shadow Y offset | 15 | How far the shadow sits from the text, -20 to 20. | 1 | -20 / 20 / 1 | skipRender, disabledIf, Retail only | LibKa0s | libs/LibKa0s/Callout.lua | Race window |
| none | `callout.anim` | string | Animation | 9 | How a call-out arrives on screen. | slam (Slam) | n/a | skipRender, Retail only | LibKa0s | libs/LibKa0s/Callout.lua | Race window |
| none | `callout.hold` | number | Hold (seconds) | 14 | How long a call-out stays before it fades, 0.2 to 10 seconds. | 1.5 | 0.2 / 10 / 0.1 | skipRender, Retail only | LibKa0s | libs/LibKa0s/Callout.lua | Race window |
| none | `callout.fade` | number | Fade-out duration (seconds, 0 = no fade) | 40 | How long the fade at the end of a call-out's hold lasts. 0 hides it at once. | 0.25 | 0 / 2 / 0.05 | skipRender, Retail only | LibKa0s | libs/LibKa0s/Callout.lua | Race window |
| Glow | `callout.glow` | bool | Glow behind the text | 20 | Draw a soft glow behind the text, in addition to its outline and shadow. | true | n/a | skipRender, Retail only | LibKa0s | libs/LibKa0s/Callout.lua | Race window |
| Glow | `callout.glowCustom` | bool | Glow color | 10 | Draw the glow in the color of the swatch below. Off, the glow takes each word's kind color. | true | n/a | skipRender, disabledIf, Retail only | LibKa0s | libs/LibKa0s/Callout.lua | Race window |
| Glow | `callout.glowColor` | color | Color | 5 | The glow's own color, drawn while Glow color is on. | rgba 0,0,0,1 | n/a | skipRender, Retail only | LibKa0s | libs/LibKa0s/Callout.lua | Race window |
| Glow | `callout.useClassColorGlow` | bool | Use class color | 15 | Draw the glow in your class color instead of the swatch or the kind color. | false | n/a | skipRender, Retail only | LibKa0s | libs/LibKa0s/Callout.lua | Race window |
| Glow | `callout.glowColorFromSkin` | bool | Use the skin's color | 20 | Draw the glow in your skin's glow color. Use class color, when on, wins. | false | n/a | skipRender, disabledIf, Retail only | LibKa0s | libs/LibKa0s/Callout.lua | Race window |
| Glow | `callout.glowIntensity` | number | Intensity | 9 | How strongly the glow shows, 5 to 100%. | 1 | 0.05 / 1 / 0.05 | skipRender, disabledIf, Retail only, percent | LibKa0s | libs/LibKa0s/Callout.lua | Race window |
| Glow | `callout.glowThickness` | number | Thickness (px) | 14 | How far the glow reaches out from the text, 1 to 6 pixels. | 2 | 1 / 6 / 1 | skipRender, disabledIf, Retail only | LibKa0s | libs/LibKa0s/Callout.lua | Race window |
| Glow | `callout.glowX` | number | X offset | 8 | Nudge the glow off the text, sideways, in pixels. | 1 | -20 / 20 / 1 | skipRender, disabledIf, Retail only | LibKa0s | libs/LibKa0s/Callout.lua | Race window |
| Glow | `callout.glowY` | number | Y offset | 8 | Nudge the glow off the text, up or down, in pixels. | 1 | -20 / 20 / 1 | skipRender, disabledIf, Retail only | LibKa0s | libs/LibKa0s/Callout.lua | Race window |
| Colors | `callout.colors.number` | color | Numbers | 7 | The color of every call-out of this kind. Left at its default it is your skin's matching color; a color you pick is kept. | rgba 1,1,1,1 | n/a | skipRender, Retail only | LibKa0s | libs/LibKa0s/Callout.lua | Race window |
| Colors | `callout.numberColorFromSkin` | bool | Use the skin's color | 20 | Draw the countdown numbers in your skin's HUD text color. The Numbers swatch is not read while this is on. | false | n/a | skipRender, Retail only | LibKa0s | libs/LibKa0s/Callout.lua | Race window |
| Colors | `callout.colors.info` | color | Information | 11 | The color of every call-out of this kind. Left at its default it is your skin's matching color; a color you pick is kept. | rgba 0.354,0.75,1,1 | n/a | skipRender, Retail only | LibKa0s | libs/LibKa0s/Callout.lua | Race window |
| Colors | `callout.colors.go` | color | Go | 2 | The color of every call-out of this kind. Left at its default it is your skin's matching color; a color you pick is kept. | rgba 0.304,1,0.45,1 | n/a | skipRender, Retail only | LibKa0s | libs/LibKa0s/Callout.lua | Race window |
| Colors | `callout.colors.stop` | color | Stop | 4 | The color of every call-out of this kind. Left at its default it is your skin's matching color; a color you pick is kept. | rgba 1,0.354,0.3,1 | n/a | skipRender, Retail only | LibKa0s | libs/LibKa0s/Callout.lua | Race window |
| Colors | `callout.colors.warn` | color | Warnings | 8 | The color of every call-out of this kind. Left at its default it is your skin's matching color; a color you pick is kept. | rgba 1,0.784,0.2,1 | n/a | skipRender, Retail only | LibKa0s | libs/LibKa0s/Callout.lua | Race window |
| Colors | `callout.colors.error` | color | Errors | 6 | The color of every call-out of this kind. Left at its default it is your skin's matching color; a color you pick is kept. | rgba 1,0.204,0.25,1 | n/a | skipRender, Retail only | LibKa0s | libs/LibKa0s/Callout.lua | Race window |
| none | `callout.voice` | string | Voice | 5 | A bundled voice, the game's text to speech (the voices your system has installed), or off. | male-arena-john (Arena announcer (John)) | n/a | skipRender, Retail only | LibKa0s | libs/LibKa0s/Callout.lua | Race window |
| none | `callout.channel` | string | Sound channel | 13 | The game's volume slider the voice follows. | Master | n/a | skipRender, Retail only | LibKa0s | libs/LibKa0s/Callout.lua | Race window |
| none | `callout.speakFrom` | number | Speak numbers from | 18 | Countdown numbers above this are shown but not spoken, 1 to 20. | 5 | 1 / 20 / 1 | skipRender, Retail only | LibKa0s | libs/LibKa0s/Callout.lua | Race window |
| none | `callout.ttsVoice` | number | Text to speech voice | 20 | Which of the game's voices speaks. | false | n/a | skipRender, disabledIf, Retail only | LibKa0s | libs/LibKa0s/Callout.lua | Race window |
| none | `callout.ttsRate` | number | Speech rate | 11 | How fast text to speech speaks, -10 to 10. | 0 | -10 / 10 / 1 | skipRender, disabledIf, Retail only | LibKa0s | libs/LibKa0s/Callout.lua | Race window |
| none | `callout.ttsVolume` | number | Speech volume | 13 | How loud text to speech speaks, 0 to 100. | 100 | 0 / 100 / 1 | skipRender, disabledIf, Retail only | LibKa0s | libs/LibKa0s/Callout.lua | Race window |
| none | `callout.play` | string | Text to play | 12 | The stock text Play shows, or a countdown from 10 to 1. Not saved. | GO (GO!) | n/a | skipRender, session, Retail only | LibKa0s | libs/LibKa0s/Callout.lua | Race window |
| none | `callout.unlocked` | bool | Unlock to move | 14 | Shows the call-out with a drag strip so you can move it. Lock it again when it is in place. Not saved. | false | n/a | skipRender, session, Retail only | LibKa0s | libs/LibKa0s/Callout.lua | Race window |

### Race mode > Scoring rules

| Section | Path | Type | Label | Label chars | Tooltip as a player reads it | Default | min / max / step | Flags | Composed by | Read by | Surface it changes |
|---|---|---|---|---|---|---|---|---|---|---|---|
| When a race is flagged | `race.grace` | number | Late-cast grace (seconds) | 25 | A cast that starts later than this after the buzzer flags the race. 0 to 5 seconds. Applies to new races. Saved races keep the value they were raced with. | 1 | 0 / 5 / 0.1 | Retail only | host | MockRaces.lua, Race.lua, RaceWindow.lua and 2 more | Race window |
| When a race is flagged | `race.restartGap` | number | Damage-restart gap (seconds) | 28 | Your damage going quiet for this long after the buzzer, then landing again, flags the race as damage restarted. 3 to 15 seconds. Applies to new races. Saved races keep the value they were raced with. | 6 | 3 / 15 / 1 | Retail only | host | MockRaces.lua, Race.lua | Race window |
| Late-cast ignore list | `race.lateIgnore` | string | Late-cast ignore list | 21 | Spell IDs, comma-separated, whose casts after the grace never flag a race. Applies to every saved race: a race keeps its casts, so taking a spell off the list flags them again. Unlike the grace, nothing is frozen into a race. 8690 stands for every hearthstone. | 66,1856,5384,8690,58984,110959 | n/a | skipRender, Retail only | host | LateIgnore.lua | Race window |

### Race mode > Race window

| Section | Path | Type | Label | Label chars | Tooltip as a player reads it | Default | min / max / step | Flags | Composed by | Read by | Surface it changes |
|---|---|---|---|---|---|---|---|---|---|---|---|
| Clock | `race.clock` | string | Race clock | 10 | What the Race window's clock shows while a race runs: the time elapsed and the time left side by side, or one of them alone, drawn larger. | left (Time left) | n/a | Retail only | host | RaceWindow.lua, Hud.lua, Hud_Appearance.lua and 3 more | Race window |
| Place | `raceWindow.attached` | bool | Attach to the DPS HUD | 21 | Keep the Race window beside the DPS HUD, moving with it. Off, it stands on its own wherever you drag it; Lock frame on the General page holds it in place. | true | n/a | Retail only | host | RaceWindow.lua, Diagnostics.lua, core/Database.lua | Race window |
| Place | `raceWindow.side` | string | Side of the DPS HUD | 19 | Which side of the DPS HUD the attached Race window stands on. | RIGHT (Right) | n/a | Retail only | host | RaceWindow.lua, Diagnostics.lua, Results_Gear.lua and 1 more | Race window |
| Place | `raceWindow.matchHud` | bool | Match the DPS HUD's height | 26 | Attached on the left or right of the DPS HUD, the Race window takes the HUD's height and keeps it as the HUD resizes, never shorter than it needs. Above or below the HUD, or on its own, it keeps its own height. | true | n/a | Retail only | host | RaceWindow.lua, Hud.lua, core/Database.lua | Race window |
| Place | `raceWindow.width` | number | Race window width (px) | 22 | none | 260 | 260 / 600 / 1 | skipRender, Retail only | host | RaceWindow.lua, Hud.lua, Hud_Chart.lua and 20 more | Race window |
| Place | `raceWindow.height` | number | Race window height (px) | 23 | none | 0 | 0 / 1000 / 1 | skipRender, Retail only | host | RaceWindow.lua, Hud.lua, Hud_Chart.lua and 14 more | Race window |
| Place | `raceWindow.folded` | bool | Minimized | 9 | none | false | n/a | skipRender, Retail only | host | RaceWindow.lua, Hud.lua, Hud_Chrome.lua and 3 more | Race window |

### The Pet lane's own defaults

| Path | Player lane | Pet lane |
|---|---|---|
| `lanes.*.iconSize` | 28 | 24 |
| `lanes.*.anchor.mode` | free (Free) | dock (Docked to the other lane) |
| `lanes.*.anchor.point` | CENTER (Center) | TOP (Top) |
| `lanes.*.anchor.relPoint` | CENTER (Center) | BOTTOM (Bottom) |
| `lanes.*.anchor.y` | -200 | -236 |
| `lanes.*.borderColor` | rgba 1,0.82,0,0.9 | rgba 0.4,1,0.4,0.9 |
| `lanes.*.labelText` | You | empty |

### What differs on WoW Forever

Rows never built there: `lanes.*.visibility.where.delve`, `lanes.*.visibility.where.arena`, `lanes.*.visibility.hideVehicle`, `lanes.*.visibility.hidePetBattle`, `history.content.mplus`, `history.content.delve`, `history.content.arena`, `toast.races`, `race.enabled`, `race.defaultLength`, `race.autoArm`, `race.autoShow`, `race.autoShowHud`, `race.centerCountdown`, `race.finalCountdown`, `race.buzzer`, `race.hintDelay`, `race.grace`, `race.restartGap`, `race.lateIgnore`, `race.clock`, `raceWindow.attached`, `raceWindow.side`, `raceWindow.matchHud`, `raceWindow.width`, `raceWindow.height`, `raceWindow.folded`, and the whole Callout tab.

`history.minLength` defaults to 15 seconds there and `skin.skin` to the WoW Forever skin. Six buff and debuff rows, two chips,
*Never purge a fight that holds a best* and *Toast a fight's new best* carry a sentence of their own there (hidden auras, talent trees in place of specs).

## Host tabs and widgets

| Where | What | Its control |
|---|---|---|
| General > Skin | the skin picker and overrides | the library's `AppearanceTab` |
| General > Keybindings | the addon's four bindings (three on WoW Forever) | the library's `KeybindingsTab` |
| Lanes, above the tabs | which lane is shown | a dropdown, not stored |
| Lanes > General | Copy from the other lane; Reset lane…; Preview lane | three buttons |
| Lanes > Ignored spells | the lane's list; Reset to starting spells | ID list and a button |
| History > History | how much is stored; Purge history… | text and a button |
| History > Usage | hidden items and hidden buffs | two ID lists |
| History > Training dummies | your own, the built-in ones, Reset list | list, checkboxes, two buttons |
| History > New-best toast | Test toast | button |
| Race mode > Scoring rules | spells that never flag a race; Reset list | ID list and a button |
| Race mode > Callout | look, voice, preview | the library's `CalloutSettings` |

## Density

Drawn rows and headed sections, Retail. The limits are 12 rows a section and 6 sections a tab (options-ui-§7).

| Tab | Rows | Sections |
|---|---|---|
| General > Master controls | 9 | 0 |
| General > Window | 4 | 0 |
| Lanes > General | 3 | 2 |
| Lanes > Size and position | 15 | 3 |
| Lanes > Icons | 18 | 3 |
| Lanes > Background and border | 14 | 2 |
| Lanes > Ticks and labels | 22 | 4 |
| Lanes > Visibility | 14 | 3 |
| DPS HUD > Behavior | 11 | 4 |
| DPS HUD > Layout | 9 | 2 |
| DPS HUD > Clock and figures | 27 | 5 |
| DPS HUD > Damage chart | 13 | 4 |
| DPS HUD > Spell rows | 26 | 5 |
| DPS HUD > Window | 14 | 5 |
| Combat Sequence > General | 3 | 1 |
| Combat Sequence > Docked drawer | 2 | 0 |
| Combat Sequence > Detached window | 6 | 2 |
| Combat Sequence > Order and display | 9 | 4 |
| Combat Sequence > What to show | 7 | 0 |
| Combat Sequence > Storage | 9 | 2 |
| Combat Sequence > Results window | 5 | 2 |
| History > Recording filters | 11 | 2 |
| History > History | 3 | 0 |
| History > Results window | 5 | 3 |
| History > New-best toast | 6 | 0 |
| Race mode > General | 5 | 2 |
| Race mode > End of the race | 4 | 2 |
| Race mode > Scoring rules | 2 | 1 |
| Race mode > Race window | 4 | 2 |

No tab breaks either limit.

## Elements and knobs

What a player can see or feel, and what decides it. **R** a row, **T** another control, **L** the library's tab, **F** a
ruling, **—** nothing a player can reach. *Now line's width* is drawn once per style pass, so no open line is on a hot path.

| Surface | Element | Where | Value today | Decided by |
|---|---|---|---|---|
| Lanes | On or off, per lane | `settings/Lanes.lua:200` | on | R: lanes.*.enabled |
| Lanes | Growth direction, scale, length, seconds, icon size, spacing | `settings/Lanes.lua:209` | left, 100%, 480 px, 12 s, 28 px (pet 24), 0 px | R: six rows |
| Lanes | Place: what it follows, points, spacing, offsets | `settings/Lanes.lua:224` | free (pet docked) | R: seven rows, or a drag |
| Lanes | Strata and level | `settings/Lanes.lua:242` | Low, 0 | R: two rows |
| Lanes | Icon crop, fade, X mark, stacking, tooltip, name | `settings/Lanes.lua:253` | 8%, 20%, on, off, on, off | R: six rows |
| Lanes | Icon border and glow: style, thickness, color | `settings/Lanes.lua:277` | on, flat, 1 px, the skin's | R: border block and glow rows |
| Lanes | Background, texture, padding, border | `settings/Lanes.lua:285` | on, flat, 0 px, no border | R: background and border rows |
| Lanes | GCD ticks: shown, spacing, width, color | `settings/Lanes.lua:309` | on, 1.5 s, 1 px | R: four rows |
| Lanes | Now line: shown, color | `settings/Lanes.lua:318` | on, white 60% | R: two rows |
| Lanes | Label: shown, side, words, font block | `settings/Lanes.lua:323` | on, left, You, 12 pt | R: label rows |
| Lanes | When and where shown, opacity | `settings/Lanes.lua:347` | always, everywhere | R: visibility rows |
| Lanes | Ignored spells | `settings/Lanes.lua:584` | auto attacks and the seeds | T: Lanes > Ignored spells; `/ct ignore` |
| DPS HUD | When it opens and fades | `settings/Hud.lua:153` | each fight, 8 s | R: six rows |
| DPS HUD | Pace: against what, how wide | `settings/Hud.lua:172` | best, 1.5 | R: two rows |
| DPS HUD | Fight-over card, why not saved | `settings/Hud.lua:179` | on, on | R: two rows |
| DPS HUD | Redraw rate (hot) | `settings/Hud.lua:184` | 10 a second | R: hud.refreshRate |
| DPS HUD | Six parts shown or not | `settings/Hud.lua:192` | all on | R: six rows |
| DPS HUD | Width, spell rows, scale, place, strata, opacity | `settings/Hud.lua:206` | 260 px, 5, 100%, top right | R: rows, a drag or the grip |
| DPS HUD | Clock, figures and row fonts and colors | `settings/Hud.lua:141` | the skin's | R: three font blocks and seven color pairs |
| DPS HUD | Damage chart: height, columns, zero line, icons, colors | `settings/Hud.lua:237` | 80 px, 48, on, on (29 s) | R: chart rows |
| DPS HUD | Spell rows: height, icon, paw, texture, border | `settings/Hud.lua:255` | 18 px, on, on | R: spell rows |
| Combat Sequence | On, home, filter chips, rows, sort, pace, size, columns | `settings/Log.lua:92` | on, docked, 5 rows | R: rows on five tabs |
| Combat Sequence | What is shown and what is saved | `settings/Log.lua:157` | all but auto attacks; 400 lines, 100 fights | R: rows on two tabs |
| Results window | Scale, row height, close in combat, share link, timeline marks | `settings/History.lua:132` | 100%, 18 px, on, on, icons | R: five rows |
| History | What is stored, how long, how many | `settings/History.lua:119` | 90 days, 500 fights | R: recording and history rows |
| New-best toast | Which, sound, how long, scale, place | `settings/History.lua:196` | races only, 10 s | R: six rows, and a drag |
| Race mode | Switch, length, arming, showing, countdown, scoring, clock, place | `settings/Race.lua:133` | on, 1:00 | R: rows on four tabs |
| Race mode | Call-out look, voice and place | `settings/Race.lua:323` | THICKOUTLINE, slam, a voice | L: the library's Callout tab |
| Every window | Skin, fonts, textures, fade, tool window scale | `settings/General.lua:212` | Ka0s Default | L: General > Skin and Window |
| Every window | Key bindings | `settings/General.lua:268` | none bound | L: General > Keybindings |
| Lanes | Now line's width | `modules/LaneRender.lua:66` | 2 px | — |
| Lanes | Glow's thickness | `modules/LaneRender.lua:67` | 2 px | — |
| Lanes | Stack count and spell name size | `modules/LaneRender.lua:397` | 40% and 35% of the icon, at least 8 pt | — |
| Lanes | Gap between a lane and its label | `modules/LaneRender.lua:566` | 4 px beside, 2 px above or below | — |
| Lanes | Pet label dimmed with no pet out | `modules/LaneRender.lua:65` | half | — |
| Lanes | Most icons on one lane | `modules/LaneRender.lua:60` | 64 | — |
| DPS HUD | Smallest and largest width, and spell rows | `modules/Hud.lua:162` | 260 to 600 px, 3 to 15 rows | — |
| DPS HUD | Closing delay when the fight-over card is off, and after the mouse leaves | `modules/Hud.lua:167` | 2 s | — |
| DPS HUD | Clock drawn larger than its Font size | `modules/Hud_States.lua:82` | about 1.5 times | — |
| DPS HUD | Share's size and column | `modules/Hud_Breakdown.lua:47` | 2 pt under the amount, 44 px | — |
| DPS HUD | Gap between spell rows | `modules/Hud_Breakdown.lua:44` | 2 px | — |
| DPS HUD | Pace line's width and the chart's icon size | `modules/Hud_Chart.lua:60` | 2 px, 12 px | — |
| DPS HUD | Room above the best on the chart | `modules/Hud_Chart.lua:55` | 15% | — |
| DPS HUD | Pace bar's height | `modules/Hud_Chart.lua:64` | 8 px | — |
| DPS HUD | Title bar | `modules/Hud.lua:172` | always shown | F: ruling D3, 2026-12-14 |
| Fight | How long a fight survives Feign Death or Vanish | `core/Constants.lua:66` | 4 s, then 2 s of quiet | — |
| Fight | Casts counted before the pull | `modules/Casts.lua:41` | 10 s | — |
| Fight | What counts as a long cooldown in the timeline and the Combat Sequence | `modules/Casts.lua:43` | 29 s | — |
| Fight | Targets kept per fight, note length | `modules/Recorder.lua:64` | 10, 200 characters | — |
| Combat Sequence | Lines held in memory | `core/Constants.lua:77` | 2000 | — |
| Results window | Smallest size and detail width | `modules/Results.lua:50` | 360 px high, detail 440 px | — |
| Results window | Opacity | `modules/Results.lua:853` | Master opacity only | — |
| Results window | Columns and their order | `modules/Results_Fights.lua:52` | fixed | — |
| Results window | Rows a wheel notch moves | `modules/Results_Table.lua:37` | 3 | — |
| Results window | Zoom steps and pan of the timeline | `modules/Results_TimelineData.lua:62` | 1 to 8 times, a quarter at a time | — |
| Results window | Green and red limits of an Insights share | `modules/Results_Insights.lua:246` | 90% and 70% | — |
| Results window | Fights before Insights rates consistency | `modules/Results_InsightsData.lua:56` | 3 | — |
| Share to chat | What a shared line says | `modules/Share.lua:38` | target, length, DPS, spec, item level, top 2 spells | — |
| New-best toast | Its size and what it says | `modules/BestToast.lua:73` | 355 px of text | — |
| Race mode | Races listed under Top races | `modules/RaceWindow_Board.lua:73` | 3 | — |
| Race mode | Sections of the Race window | `modules/RaceWindow_Board.lua:57` | all shown | — |
| Race mode | Scale and opacity of the Race window | `modules/RaceWindow.lua:257` | the DPS HUD's | — |
| Race mode | Clock color through a race | `modules/RaceWindow_Board.lua:79` | green for half, red for the last 10 s | — |
| Race mode | Race lengths offered | `modules/Race.lua:81` | 0:30 to 5:00, or 10 to 900 s typed | — |
| Race mode | How long the windows stay after the last dummy | `modules/AutoArm.lua:64` | 3 s | — |
| History | When old fights are removed | `modules/Retention.lua:38` | at login and once a day | — |
| First run | When the skin picker opens | `core/CombatTrail.lua:38` | 2 s after login, once | — |

Not listed, because `docs/ARCHITECTURE.md` already records the owner's ruling: `/ct` as the slash command, the Retail
key-binding file, and the looks kept on purpose in the skin (clock flags, spell row border, the Pace line, the lane's
texture, the tick and now line colors).

## Baseline

At `ec51f02`, before anything was written:

- `lua tests/run.lua`: 2087 passed, 0 failed, 1 skipped, 2088 total
- `KA0S_KIT_CLIENT=forever lua tests/run.lua`: 2077 passed, 0 failed, 1 skipped, 2078 total
- `ka0s-bounded luacheck .`: 0 warnings, 0 errors in 236 files
