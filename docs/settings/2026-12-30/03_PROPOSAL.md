# Settings review 2026-12-30: the proposal

Two new settings, one table of what stays fixed, and clearer words on 27 tabs. No row moves to another tab, no stored path
changes, and every new default draws exactly what the addon draws today.

## The target panel

Pages and tabs stay as they are. **New** and **re-worded** rows are marked; every other row stays.

| Page and tab | Rows after (Retail) | What changes |
|---|---|---|
| General > Master controls | 9 | nothing |
| General > Window | 4 | nothing |
| Lanes > General | 3 | 3 re-worded (D-3) |
| Lanes > Size and position | 15 | 13 re-worded (D-4) |
| Lanes > Icons | 19 | **new** *Glow thickness (px)* (D-1); 11 re-worded (D-5) |
| Lanes > Background and border | 14 | 7 re-worded (D-6) |
| Lanes > Ticks and labels | 23 | **new** *Now line width (px)* (D-1); 9 re-worded (D-7) |
| Lanes > Visibility | 14 | 14 re-worded (D-8) |
| DPS HUD > Behavior | 11 | 11 re-worded (D-9) |
| DPS HUD > Layout | 9 | 9 re-worded (D-10) |
| DPS HUD > Clock and figures | 27 | 8 re-worded (D-11) |
| DPS HUD > Damage chart | 13 | 5 re-worded (D-12) |
| DPS HUD > Spell rows | 26 | 6 re-worded (D-13) |
| DPS HUD > Window | 14 | 8 re-worded (D-14) |
| Combat Sequence > General | 3 | 3 re-worded (D-15) |
| Combat Sequence > Docked drawer | 2 | 2 re-worded (D-16) |
| Combat Sequence > Detached window | 6 | 6 re-worded (D-17) |
| Combat Sequence > Order and display | 9 | 9 re-worded (D-18) |
| Combat Sequence > What to show | 7 | 7 re-worded (D-19) |
| Combat Sequence > Storage | 9 | 9 re-worded (D-20) |
| Combat Sequence > Results window | 5 | 5 re-worded (D-21) |
| History > Recording filters | 11 | 11 re-worded (D-22) |
| History > History | 3 | 3 re-worded (D-23) |
| History > Results window | 5 | 5 re-worded (D-24) |
| History > New-best toast | 6 | 6 re-worded (D-25) |
| Race mode > General | 5 | 5 re-worded (D-26) |
| Race mode > End of the race | 4 | 4 re-worded (D-27) |
| Race mode > Scoring rules | 2 | 2 re-worded (D-28) |
| Race mode > Race window | 4 | 4 re-worded (D-29) |

General > Skin, General > Keybindings, Lanes > Ignored spells, History > Usage, History > Training dummies and Race mode >
Callout stay as they are: an editor or the library draws them.

Fixed by the standard, and so not up for a ruling: Master controls' set and order (options-ui-§15), and Skin and Keybindings
last on General (options-ui-§20).

## Decisions

### D-1. The lanes' two fixed thicknesses: the now line and the glow

Question id `SETTINGS:gap:modules/LaneRender.lua:line-thickness`. Findings: SC-1 and SC-2. Options: **build**, fixed, later.

The GCD ticks and both borders have a width setting. The now line and the glow, drawn beside them, are always 2 pixels, so
they look thin on a lane with large icons. Consequences: both rows are per lane, a linked Pet lane follows them, and *Copy
settings from* and *Reset lane* carry them.

| Field | Now line width | Glow thickness |
|---|---|---|
| Element | The line where casts appear, `modules/LaneRender.lua:66` | The ring round a long-cooldown icon, `modules/LaneRender.lua:67` |
| Kind | row | row |
| Control | slider | slider |
| Label and tooltip | **Now line width (px).** Width of the now line, in pixels. Default: 2 px. Needs Show now line. | **Glow thickness (px).** Thickness of the glow around an icon, in pixels. Default: 2 px. Needs Glow long cooldowns. |
| Default | 2 | 2 |
| Range | 1 to 6, step 1, as Tick width | 1 to 6, step 1 |
| Scope | profile, per lane | profile, per lane |
| Placement | Lanes > Ticks and labels > Now line, after Show now line | Lanes > Icons > Glow, after the threshold |
| Hot path | no: read when a lane is styled, not when an icon moves | no: read when an icon is styled |
| Apply | live, through the lane's own style pass | live, through the lane's own style pass |
| Stored key | new, `lanes.<lane>.nowWidth` | new, `lanes.<lane>.glowSize` |
| Test | `test_lane_render`: 2 gives today's line; 6 widens it, on a lane running any way | `test_lane_render`: 2 gives today's edges; 4 moves them out by 4 |
| Smoke | Set 6: the line widens at once | Set 5 and cast a long cooldown: a thicker ring, clear of the border |
| Clients | both | both |
| Follow-ups | none | a thick glow meets the next icon when Icon spacing is small; that is the player's pick |

```text
Lanes > Ticks and labels                       Lanes > Icons
  Now line                                       Glow
  [x] Show now line   Now line width (px) [2]    [x] Glow long cooldowns  Long cooldown threshold [29]
  [#] Now line color  [ ] Use class color        Glow thickness (px) [2]
  [ ] Use the skin's color                       [#] Glow color  [ ] Use class color
                                                 [x] Use the skin's color
```

### D-2. The fixed-by-design register

Question id `SETTINGS:gap:docs/settings-panel.md:fixed-by-design`. Findings: the P3 rows of `02_FINDINGS.md`. Options: **fixed** (all rows as
drafted), or name the rows to build or leave.

The standard asks for a *Fixed by design* section at the end of `docs/settings-panel.md` (options-ui-§27), and there is none. The
draft is at the end of this file. Consequence: documentation only, no code.

### D-3. Words: Lanes > General

Question id `SETTINGS:words:lanes/General`. Finding: SR-1. Options: **fix**, keep.

*Copy from* is not in the glossary's words (*Copy settings from*), and its tooltip leaves out that it unlinks the Pet lane. *Lock the lanes* names two commands where one clause does.

| Row | Label | Tooltip after |
|---|---|---|
| `general.lanesLocked` | Lock the lanes | Keep Edit Mode from showing both lanes' move boxes. Untick it to show them now; /ct lanes lock and /ct lanes unlock do the same. Default: off. |
| `lanes.*.enabled` | Enable this lane | Turn this lane on. While it is off, it draws nothing and listens for no casts. Default: on. |
| `lanes.*.link` | Link to Player lane | The Pet lane takes the Player lane's size, icons, background, border, ticks, label look and visibility. Where it sits, its label text, its switch and its ignored spells stay its own. Default: off. |
| button | Copy from Player lane / Copy from Pet lane → **Copy settings from Player lane / Copy settings from Pet lane** | Give this lane every setting of the other lane, except where it sits, its label text, its switch and its ignore list. A linked Pet lane is unlinked. |

### D-4. Words: Lanes > Size and position

Question id `SETTINGS:words:lanes/Size and position`. Finding: SR-2. Options: **fix**, keep.

*Direction*, *Gap (px)*, *Point* and a bare *Scale* are words the glossary rules out. *Gap* does nothing on a Free lane and *Frame by name* nothing off a unit frame; both stay live and do not say so.

| Row | Label | Tooltip after |
|---|---|---|
| `lanes.*.direction` | Direction → **Growth direction** | Which edge new casts appear at, and which way they move from it. Default: Newest at the right, moving left. |
| `lanes.*.scale` | Scale → **Lane scale** | Scales the whole lane: its icons, ticks and label. Default: 100%. Multiplied by Master scale on the General page > Master controls. |
| `lanes.*.width` | Lane length (px) | Length of the lane, in pixels, from the now edge to the far end. Default: 480 px. |
| `lanes.*.seconds` | Seconds shown | How many seconds a cast takes to cross the lane. Default: 12 seconds. |
| `lanes.*.iconSize` | Icon size (px) | Size of each cast's icon, in pixels. The lane is this thick. Default: 28 px. |
| `lanes.*.spacing` | Icon spacing (px) | Smallest gap between two icons, in pixels. A fast burst of casts pushes older icons along to keep it. Default: 0 px. |
| `lanes.*.anchor.mode` | Anchor | What the lane follows. Free: nothing, it stays where you put it. Docked to the other lane: that lane. Unit frame: your frame, or your pet's for the Pet lane, from ElvUI, Shadowed Unit Frames, Cell, PitBull, UnhaltedUnitFrames or the game. Default: Free. |
| `lanes.*.anchor.frameName` | Frame by name | The name of any frame to follow instead of the one found for you. Empty finds it for you. Default: empty. Needs Anchor: Unit frame. |
| `lanes.*.anchor.point` | Point → **Anchor point** | The point of the lane pinned to what it follows, or to the screen when it is Free. Default: Center. |
| `lanes.*.anchor.relPoint` | Relative point | The point the lane is pinned to: on the screen, the other lane or the unit frame. Default: Center. |
| `lanes.*.anchor.gap` | Gap (px) → **Spacing (px)** | Gap between the lane and what it follows, in pixels. Default: 4 px. Needs Anchor other than Free. |
| `lanes.*.strata` | Frame strata | Match host draws the lane on its unit frame's strata, and is offered while the lane is on one. The layer this frame draws in. Background and Low draw under most of the interface, Medium is the default for displays, and High draws over other windows, in the same layer as the game's Settings window. Default: Low. |
| `lanes.*.levelOffset` | Frame level | Raises the lane above other frames on the same strata. Two lanes that overlap at the same level mix their icons, so give one a higher level. Default: 0. |

Gray out while what they need is off: *Frame by name*, *Spacing (px)*.

Each lane names its own default where the two differ.

### D-5. Words: Lanes > Icons

Question id `SETTINGS:words:lanes/Icons`. Finding: SR-3. Options: **fix**, keep.

*Long cooldown (seconds)* does nothing while Glow long cooldowns is off, stays live and does not say so. *Border style* says that empty draws it flat, but the value on screen is Flat. The two *Use the skin's color* rows say "Draw this" and "the swatch".

| Row | Label | Tooltip after |
|---|---|---|
| `lanes.*.zoom` | Icon zoom | How much of each icon's edge is cropped away. Default: 8%. |
| `lanes.*.fade` | Fade portion | How much of the lane, at its far end, icons fade out over. 0% never fades. Default: 20%. |
| `lanes.*.markInterrupted` | Mark interrupted casts | Draw a red X on a cast that was interrupted or canceled after it started. Default: on. |
| `lanes.*.stack` | Stack repeated casts | Fold a repeat of the newest spell into its icon, with a count, instead of adding an icon. Default: off. |
| `lanes.*.tooltip` | Show spell tooltip | Show the spell's tooltip while the mouse is over its icon. Off, the icons let the mouse through. Default: on. |
| `lanes.*.showName` | Show spell name | Write each spell's name under its icon. Default: off. |
| `lanes.*.borderTexture` | Border style | The texture each icon's border is drawn with. Flat is a plain line. |
| `lanes.*.borderColorFromSkin` | Use the skin's color | Draw the border in the skin's own color. Border color is not read while this is on, and Use class color comes first. Default: on. |
| `lanes.*.glowLongCD` | Glow long cooldowns | Ring the icon of a spell with a long cooldown, by its base cooldown. Default: on. |
| `lanes.*.glowMinCD` | Long cooldown (seconds) → **Long cooldown threshold (seconds)** | A spell glows when its base cooldown reaches this. Default: 29 seconds. Needs Glow long cooldowns. |
| `lanes.*.glowColorFromSkin` | Use the skin's color | Draw the glow in the skin's own color. Glow color is not read while this is on, and Use class color comes first. Default: on. |

Gray out while what they need is off: *Long cooldown threshold (seconds)*.

Each lane names its own default where the two differ.

### D-6. Words: Lanes > Background and border

Question id `SETTINGS:words:lanes/Background and border`. Finding: SR-4. Options: **fix**, keep.

*Background texture* and *Border style* describe an empty value, and the value on screen is Flat. The texture rows do nothing while Show background is off and stay live.

| Row | Label | Tooltip after |
|---|---|---|
| `lanes.*.background` | Show background | Fill the lane behind its icons. Default: on. |
| `lanes.*.bgTexture` | Background texture | The texture the background is drawn with, tinted by its color. Flat is a plain fill. Default: Flat. Needs Show background on and Use the skin's texture off. |
| `lanes.*.bgTextureFromSkin` | Use the skin's texture | Draw the background in the skin's bar texture. Default: off. Needs Show background. |
| `lanes.*.bgColorFromSkin` | Use the skin's color | Draw the background in the skin's own color. Background color is not read while this is on, and Use class color comes first. Default: on. |
| `lanes.*.padding` | Padding (px) | Gap between the lane's edge and its icons, in pixels. Default: 0 px. |
| `lanes.*.laneBorderTexture` | Border style | The texture the lane's border is drawn with. Flat is a plain line. |
| `lanes.*.laneBorderColorFromSkin` | Use the skin's color | Draw the border in the skin's own color. Border color is not read while this is on, and Use class color comes first. Default: on. |

Gray out while what they need is off: *Background texture*, *Use the skin's texture*.

### D-7. Words: Lanes > Ticks and labels

Question id `SETTINGS:words:lanes/Ticks and labels`. Finding: SR-5. Options: **fix**, keep.

Four rows do nothing while their Show row is off, stay live and do not say so.

| Row | Label | Tooltip after |
|---|---|---|
| `lanes.*.ticks` | Show GCD ticks | Draw a thin line across the lane for each global cooldown gone by. Default: on. |
| `lanes.*.tickSpacing` | Tick spacing | How far apart the ticks are. Your global cooldown, with haste, is read out of combat. Default: Every 1.5 seconds. Needs Show GCD ticks. |
| `lanes.*.tickWidth` | Tick width (px) | Width of each tick, in pixels. Default: 1 px. Needs Show GCD ticks. |
| `lanes.*.now` | Show now line | Draw a line at the edge where each cast appears. Default: on. |
| `lanes.*.label` | Show label | Write the lane's name beside it. Default: on. |
| `lanes.*.labelPosition` | Label position | Which side of the lane the label sits on. Default: Left. Needs Show label. |
| `lanes.*.labelText` | Label text | The label's words. Empty shows You. Default: You. Needs Show label. |
| `lanes.*.labelColorFromSkin` | Use the skin's color | Draw the label in the skin's HUD label color. The Font color swatch is not read while this is on, and Use class color comes first. Default: on. |
| `lanes.*.labelShadowFromSkin` | Use the skin's shadow | Draw the label with the skin's shadow. Font shadow is not read while this is on. Default: on. |

Gray out while what they need is off: *Tick spacing*, *Tick width (px)*, *Label position*, *Label text*.

### D-8. Words: Lanes > Visibility

Question id `SETTINGS:words:lanes/Visibility`. Finding: SR-6. Options: **fix**, keep.

*Hide after combat* says it applies "when it shows in combat only", and it also applies to In combat or with a target. It does nothing on Always, the default, and stays live. Six rows share one tooltip that never names the place. *In combat only* is Only in combat on General.

The value *In combat only* becomes *Only in combat*, as on General visibility; the stored value stays.

| Row | Label | Tooltip after |
|---|---|---|
| `lanes.*.visibility.show` | Show the lane | When the lane shows. In combat or with a target also shows it while you have something targeted. Default: Always. |
| `lanes.*.visibility.hideAfter` | Hide after combat (seconds) | How long the lane stays after combat ends, in seconds. Default: 5 seconds. Needs Show the lane: Only in combat, or In combat or with a target. |
| `lanes.*.visibility.alphaCombat` | Opacity in combat | Opacity of the whole lane while you are in combat. Default: 100%. Multiplied by Master opacity on the General page > Master controls. |
| `lanes.*.visibility.alphaOOC` | Opacity out of combat | Opacity of the whole lane out of combat. Default: 100%. Multiplied by Master opacity on the General page > Master controls. |
| `lanes.*.visibility.where.world` | Open world | Show the lane in the open world. Off, it hides there whatever Show the lane says. Default: on. |
| `lanes.*.visibility.where.dungeon` | Dungeons | Show the lane in dungeons. Off, it hides there whatever Show the lane says. Default: on. |
| `lanes.*.visibility.where.raid` | Raids | Show the lane in raids. Off, it hides there whatever Show the lane says. Default: on. |
| `lanes.*.visibility.where.delve` | Delves | Show the lane in delves. Off, it hides there whatever Show the lane says. Default: on. |
| `lanes.*.visibility.where.bg` | Battlegrounds | Show the lane in battlegrounds. Off, it hides there whatever Show the lane says. Default: on. |
| `lanes.*.visibility.where.arena` | Arenas | Show the lane in arenas. Off, it hides there whatever Show the lane says. Default: on. |
| `lanes.*.visibility.hideMounted` | Mounted → **Hide while mounted** | Hide the lane while you are on a mount. Default: on. |
| `lanes.*.visibility.hideVehicle` | In a vehicle → **Hide in a vehicle** | Hide the lane while you are in a vehicle. Default: on. |
| `lanes.*.visibility.hidePetBattle` | In a pet battle → **Hide in a pet battle** | Hide the lane during a pet battle. Default: on. |
| `lanes.*.visibility.hideResting` | Resting → **Hide while resting** | Hide the lane while you rest in a city or an inn. Default: off. |

Gray out while what they need is off: *Hide after combat (seconds)*.

### D-9. Words: DPS HUD > Behavior

Question id `SETTINGS:words:hud/Behavior`. Finding: SR-7. Options: **fix**, keep.

*Show the HUD* explains another row's default inside its own value. Six rows depend on another one; four of them do not say so in the usual words, and none grays out. *Fade after the fight* is 41 characters, one over the budget, and *refresh rate* is a word the glossary rules out.

The dropdown keeps its values (*10 a second*).

| Row | Label | Tooltip after |
|---|---|---|
| `hud.show` | Show the HUD | When the DPS HUD opens. On each fight's first hit: as your damage starts, and it fades after the fight. Always: it stays up. Only when you open it: from /ct hud, the minimap button or its key binding. Default: On each fight's first hit. |
| `general.hudInCombat` | Show DPS HUD in combat | Let the DPS HUD open by itself on each fight. Off, it opens only when you show it, or for a race. Default: on. Needs Show the HUD: On each fight's first hit. |
| `hud.openOnPull` | Open when a fight starts | Open the DPS HUD as the fight starts instead of at your first hit, even if you closed it during the last one. Default: on. Needs Show the HUD other than Only when you open it. |
| `hud.instancesOnly` | Only in instances | Open the DPS HUD by itself only inside a dungeon, raid or other instance. Default: off. Needs Show the HUD: On each fight's first hit. |
| `hud.fadeAfter` | Fade after the fight (seconds, 0 = never) → **Fade after a fight (seconds, 0 = never)** | How long the DPS HUD stays up after a fight ends, in seconds. 0 keeps it up until you close it. Default: 8 seconds. Needs Show the HUD other than Always. |
| `hud.holdOnMouse` | Stay open while the mouse is over it | Keep the DPS HUD open while the mouse is over it. Default: on. |
| `hud.paceAgainst` | Pace compares against | Which stored fight the pace bar measures you against. Nothing hides the pace bar. Default: Your best on this boss or target. |
| `hud.paceRange` | Pace bar range → **Pace bar range (times the pace)** | How far the pace bar reaches. 1.5 runs from half the pace's damage so far to one and a half times it; the tick in the middle is the pace. Default: 1.5. Needs Pace compares against other than Nothing. |
| `hud.overCard` | Show fight-over card | Show your final damage, DPS and spell shares when the fight ends. Off, a HUD that opened by itself closes instead. Default: on. |
| `hud.showSkipReason` | Show why a fight was not saved | Say on the card why a fight was not saved, such as too short or filtered out. Default: on. Needs Show fight-over card. |
| `hud.refreshRate` | HUD refresh rate → **HUD refresh interval** | How often the DPS HUD and the Race window redraw during a fight or a race. More often costs more frame time. Default: 10 a second. |

Gray out while what they need is off: *Show DPS HUD in combat*, *Open when a fight starts*, *Only in instances*, *Fade after a fight (seconds, 0 = never)*, *Pace bar range (times the pace)*, *Show why a fight was not saved*.

On WoW Forever the text keeps the sentence it has there today, before the default, and names that client's default.

### D-10. Words: DPS HUD > Layout

Question id `SETTINGS:words:hud/Layout`. Finding: SR-8. Options: **fix**, keep.

*Spell bars* are called spell rows on every other row, and its tooltip explains how the HUD shares its height.

| Row | Label | Tooltip after |
|---|---|---|
| `hud.layout.clock` | Show clock | Show the fight's clock, counting up from the first hit. Default: on. |
| `hud.layout.target` | Show target line | Show the encounter or target, the instance and the difficulty under the clock. Default: on. |
| `hud.layout.figures` | Show damage and DPS boxes | Show the Damage and DPS boxes, with your pet's figure beside them. Default: on. |
| `hud.layout.pace` | Show pace bar | Show the bar that measures your damage so far against the pace. It is hidden while there is nothing to pace against. Default: on. |
| `hud.layout.chart` | Show damage chart | Show your damage over the fight as columns, with the pace as a line and your long cooldowns as icons. Default: on. |
| `hud.layout.spells` | Show spell rows | Show your spells and your pet's, one row each, in the order the damage meter gives them. Default: on. |
| `hud.bars` | Spell bars → **Spell rows shown** | How many spell rows the DPS HUD shows; more scroll with the mouse wheel. Dragging the HUD's bottom-right corner sets it too. Default: 5. Needs Show spell rows. |
| `hud.width` | HUD width (px) | Width of the DPS HUD, in pixels. Dragging its bottom-right corner sets it too. Default: 260 px. |
| `hud.scale` | HUD scale | Scales the whole DPS HUD, its text included, and the Race window with it. Default: 100%. Multiplied by Master scale on the General page > Master controls. |

Gray out while what they need is off: *Spell rows shown*.

### D-11. Words: DPS HUD > Clock and figures

Question id `SETTINGS:words:hud/Clock and figures`. Finding: SR-9. Options: **fix**, keep.

The clock's *Font size* explains itself by a retired addon (*as DPS Race's clock does*). *Same color as Damage* says it colors your DPS live as well, and the swatch it turns off is only read on the fight-over card (`modules/Hud_States.lua:324`). The seven companions say "this text" and "the swatch" instead of naming the thing and the row.

*Font size* is a composed row, so the library adds its default.

| Row | Label | Tooltip after |
|---|---|---|
| `hud.clock.fontSize` | Font size | Height of the clock, in points. The clock is drawn about one and a half times this size. |
| `hud.clock.fontColorFromSkin` | Use the skin's color | Draw the clock in the skin's HUD text color. Font color is not read while this is on, and Use class color comes first. Default: on. |
| `hud.clock.fontShadowFromSkin` | Use the skin's shadow | Draw the clock with the skin's shadow. Font shadow is not read while this is on. Default: on. |
| `hud.figures.fontColorFromSkin` | Use the skin's color | Draw the figures in the skin's HUD text color. Font color is not read while this is on, and Use class color comes first. Default: on. |
| `hud.figures.fontShadowFromSkin` | Use the skin's shadow | Draw the figures with the skin's shadow. Font shadow is not read while this is on. Default: on. |
| `hud.figures.overColorMatchDamage` | Same color as Damage | Draw the DPS on the fight-over card in the same color as your Damage. Final DPS color is not read while this is on. Default: on. |
| `hud.figures.boxBgFromSkin` | Use the skin's background | Fill the boxes in the skin's own color. Background color is not read while this is on. Default: on. |
| `hud.figures.boxBorderFromSkin` | Use the skin's color | Draw the boxes' edge in the skin's own color. Border color is not read while this is on. Default: on. |

### D-12. Words: DPS HUD > Damage chart

Question id `SETTINGS:words:hud/Damage chart`. Finding: SR-10. Options: **fix**, keep.

*Shortest cooldown* says it needs Show cooldown icons and stays live. The same idea on the Lanes page has another name.

| Row | Label | Tooltip after |
|---|---|---|
| `hud.chart.height` | Chart height (px) | Height of the damage chart, in pixels, without its time labels. Default: 80 px. |
| `hud.chart.columns` | Maximum columns | The most columns the chart draws. A long fight folds more seconds into each column. Default: 48. |
| `hud.chart.zeroLine` | Show zero line | Draw a thin line along the chart's bottom edge. Default: on. |
| `hud.chart.cooldowns` | Show cooldown icons | Mark each cast of a long-cooldown spell with its icon along the top of the chart. Default: on. |
| `hud.chart.cooldownMin` | Shortest cooldown (seconds) → **Long cooldown threshold (seconds)** | A cast gets an icon when the spell's base cooldown reaches this. Default: 29 seconds. Needs Show cooldown icons. |

Gray out while what they need is off: *Long cooldown threshold (seconds)*.

### D-13. Words: DPS HUD > Spell rows

Question id `SETTINGS:words:hud/Spell rows`. Finding: SR-11. Options: **fix**, keep.

*Row height* names the row *Spell bars*, which D-10 renames; the rest lack their default.

| Row | Label | Tooltip after |
|---|---|---|
| `hud.spells.rowHeight` | Row height (px) | Height of each spell row, in pixels. Spell rows shown, on the Layout tab, sets how many there are. Default: 18 px. |
| `hud.spells.icons` | Show spell icons | Draw each spell's icon at the start of its row. Default: on. |
| `hud.spells.paw` | Show pet paw | Mark your pet's spells with a paw. Default: on. |
| `hud.spells.borderColorFromSkin` | Use the skin's color | Draw the border in the skin's bar border color. Border color is not read while this is on, and Use class color comes first. Default: off. |
| `hud.spells.fontColorFromSkin` | Use the skin's color | Draw the rows' text in the skin's HUD text color. Font color is not read while this is on, and Use class color comes first. Default: on. |
| `hud.spells.fontShadowFromSkin` | Use the skin's shadow | Draw the rows' text with the skin's shadow. Font shadow is not read while this is on. Default: on. |

### D-14. Words: DPS HUD > Window

Question id `SETTINGS:words:hud/Window`. Finding: SR-12. Options: **fix**, keep.

*Show title* and *Show footer* also change the Race window and the Combat Sequence window (`modules/RaceWindow.lua`, `modules/LogWindow.lua`), and the tooltips speak of the HUD alone. *Point* is the glossary's Anchor point.

| Row | Label | Tooltip after |
|---|---|---|
| `hud.window.title` | Show title | Write Combat Trail in the title bars of the DPS HUD, the Race window and the Combat Sequence window. Default: on. |
| `hud.window.footer` | Show footer | Show the line along the bottom of the DPS HUD, the Race window and the Combat Sequence window that says what each is doing. Default: on. |
| `hud.window.bgFromSkin` | Use the skin's background | Fill the DPS HUD in the skin's own color. Background color is not read while this is on. Default: on. |
| `hud.window.borderFromSkin` | Use the skin's color | Draw the DPS HUD's edge in the skin's own color. Border color is not read while this is on. Default: on. |
| `hud.position.point` | Point → **Anchor point** | The point of the DPS HUD pinned to the screen. Default: Top right. |
| `hud.position.relPoint` | Relative point | The point of the screen the DPS HUD is pinned to. Default: Top right. |
| `hud.window.strata` | Frame strata | The layer this frame draws in. Background and Low draw under most of the interface, Medium is the default for displays, and High draws over other windows, in the same layer as the game's Settings window. Default: Medium. |
| `hud.window.alpha` | HUD opacity | Opacity of the whole DPS HUD. Default: 100%. Multiplied by Master opacity on the General page > Master controls. |

### D-15. Words: Combat Sequence > General

Question id `SETTINGS:words:sequence/General`. Finding: SR-13. Options: **fix**, keep.

Both rows under the switch do nothing while it is off and stay live. *Where the Combat Sequence lives* is a sentence, not a name.

| Row | Label | Tooltip after |
|---|---|---|
| `sequence.enabled` | Enable the Combat Sequence | Turn the Combat Sequence on. While it is off, no sequence is recorded or saved, and its control on the DPS HUD is hidden. Default: on. |
| `sequence.drawer.shown` | Show the Combat Sequence | Open the Combat Sequence, docked in the DPS HUD or in its own window. Its control on the HUD and /ct sequence do the same. Default: on. Needs Enable the Combat Sequence. |
| `sequence.home` | Where the Combat Sequence lives → **Combat Sequence location** | Docked: under the DPS HUD's spell rows, at the HUD's width. In its own window: a wider window with an Info column. The detach and dock marks do the same. Default: Docked in the DPS HUD. Needs Enable the Combat Sequence. |

Gray out while what they need is off: *Show the Combat Sequence*, *Combat Sequence location*.

### D-16. Words: Combat Sequence > Docked drawer

Question id `SETTINGS:words:sequence/Docked drawer`. Finding: SR-14. Options: **fix**, keep.

*Rows shown* explains how the HUD keeps its height.

| Row | Label | Tooltip after |
|---|---|---|
| `sequence.drawer.chips` | Show the filter chips | Show the Casts, Pet, Buffs and Debuffs chips under the drawer's heading. The eye in the heading does the same. Default: off. |
| `sequence.drawer.rows` | Rows shown | How many events the drawer shows; older ones scroll with the mouse wheel. Dragging the DPS HUD's corner sets it too. Default: 5. |

### D-17. Words: Combat Sequence > Detached window

Question id `SETTINGS:words:sequence/Detached window`. Finding: SR-15. Options: **fix**, keep.

*Lock the window* is *Lock this window* in the glossary, and the scale and opacity texts do not follow the pattern.

| Row | Label | Tooltip after |
|---|---|---|
| `sequence.window.chips` | Show the filter chips | Show the Casts, Pet, Buffs and Debuffs chips under the window's status line. The eye on the title bar does the same. Default: off. |
| `sequence.window.fill` | Fill the window with rows | Show as many events as the window's height holds. Off, the window is as tall as Rows shown needs. Default: on. |
| `sequence.window.rows` | Rows shown | How many events the window shows. Default: 12. Needs Fill the window with rows off. |
| `sequence.window.locked` | Lock the window → **Lock this window** | Stop this window being dragged or resized. Lock frame on the General page > Master controls locks it too. Default: off. |
| `sequence.window.scale` | Window scale | Scales the Combat Sequence window, its text included. Default: 100%. Multiplied by Master scale on the General page > Master controls. |
| `sequence.window.alpha` | Window opacity | Opacity of the Combat Sequence window, its text included. Default: 100%. Multiplied by Master opacity on the General page > Master controls. |

### D-18. Words: Combat Sequence > Order and display

Question id `SETTINGS:words:sequence/Order and display`. Finding: SR-16. Options: **fix**, keep.

A setting is called *N (ms)*, which means nothing on its own. *Text size* is Font size in the glossary, *Time* and *Row washes* do not say what they do.

Two values of Show new rows change with the label: *At most one row every N ms* becomes *One row at a time*, and *In batches every N ms* becomes *In batches*. The stored values stay.

| Row | Label | Tooltip after |
|---|---|---|
| `sequence.view.sort` | Sort order | Whether the newest event is at the top or the bottom. Clicking the Time header does the same. Default: Newest first. |
| `sequence.view.throttle` | Show new rows | How new events appear in the drawer and the window. Instant: at once. One row at a time, or In batches: after each New row interval. Every event is still recorded and saved. Default: Instant. |
| `sequence.view.throttleMs` | N (ms) → **New row interval (ms)** | How often a new row, or a batch of rows, appears. Default: 250 ms. Needs Show new rows other than Instant. |
| `sequence.view.fontSize` | Text size → **Font size** | Height of the events' text, in points. Larger text widens the columns. Default: 10. |
| `sequence.view.rowHeight` | Row height (px) | Height of each event's row, in pixels. Default: 14 px. |
| `sequence.view.timeFormat` | Time → **Time format** | What the Time column shows. From the pull: seconds since the fight started. Clock time: the time of day. Default: From the pull. |
| `sequence.view.columns.info` | Show the Info column | Show the Info column, which says when a cast was interrupted. It draws in the detached window and in a fight's detail, where there is room. Default: on. |
| `sequence.view.columns.spell` | Show the Spell column | Show the Spell column, with each spell's icon and name. Default: on. |
| `sequence.view.washes` | Row washes → **Tint rows** | Tint the rows of new debuffs and of long-cooldown casts. Off, every row has the plain stripe. Default: on. |

### D-19. Words: Combat Sequence > What to show

Question id `SETTINGS:words:sequence/What to show`. Finding: SR-17. Options: **fix**, keep.

*Buffs gained / lost on you* uses a slash for or. None says its default.

| Row | Label | Tooltip after |
|---|---|---|
| `sequence.show.casts` | Your casts | Show the spells you cast. Default: on. |
| `sequence.show.petCasts` | Your pet's casts | Show the spells your pet casts. Default: on. |
| `sequence.show.playerBuffs` | Buffs gained / lost on you → **Buffs on you** | Show the buffs you gain, and when each one ends. Default: on. |
| `sequence.show.playerDebuffs` | Debuffs on you | Show the debuffs put on you, and when each one ends. Default: on. |
| `sequence.show.targetDebuffs` | Your debuffs on your target | Show the debuffs you put on your target, and when each one ends. Default: on. |
| `sequence.show.deaths` | Deaths → **Your death** | Show your death. Default: on. |
| `sequence.show.autoAttacks` | Show auto attacks → **Auto attacks** | Show Auto Shot and Shoot among your casts. A saved sequence never keeps them. Default: off. |

On WoW Forever the text keeps the sentence it has there today, before the default, and names that client's default.

### D-20. Words: Combat Sequence > Storage

Question id `SETTINGS:words:sequence/Storage`. Finding: SR-18. Options: **fix**, keep.

Seven rows do nothing while *Save a sequence with each fight* is off, stay live and do not say so. The six saved kinds share one tooltip. *Fights that keep their sequence (0 = all)* is 41 characters, one over the budget.

| Row | Label | Tooltip after |
|---|---|---|
| `sequence.store.enabled` | Save a sequence with each fight | Save each stored fight's Combat Sequence, for its section in the fight's detail. Applies from the next fight. Default: on. Needs Enable the Combat Sequence. |
| `sequence.store.lines` | Lines kept per fight → **Maximum lines per fight** | The most lines a saved sequence keeps, the newest first. More lines make the saved history larger. Default: 400. Needs Save a sequence with each fight. |
| `sequence.store.fights` | Fights that keep their sequence (0 = all) → **Maximum saved sequences (0 = no limit)** | The most fights that keep their sequence, the newest first. Older fights stay in the history without it. Applied at login, once a day and on /ct purge. Default: 100. |
| `sequence.store.categories.casts` | Your casts | Save your casts with each fight. What to show filters the live views only. Default: on. Needs Save a sequence with each fight. |
| `sequence.store.categories.petCasts` | Your pet's casts | Save your pet's casts with each fight. What to show filters the live views only. Default: on. Needs Save a sequence with each fight. |
| `sequence.store.categories.playerBuffs` | Buffs gained / lost on you → **Buffs on you** | Save the buffs you gain and lose with each fight. What to show filters the live views only. Default: on. Needs Save a sequence with each fight. |
| `sequence.store.categories.playerDebuffs` | Debuffs on you | Save the debuffs on you with each fight. What to show filters the live views only. Default: on. Needs Save a sequence with each fight. |
| `sequence.store.categories.targetDebuffs` | Your debuffs on your target | Save your debuffs on your target with each fight. What to show filters the live views only. Default: on. Needs Save a sequence with each fight. |
| `sequence.store.categories.deaths` | Deaths → **Your death** | Save your death with each fight. What to show filters the live views only. Default: on. Needs Save a sequence with each fight. |

Gray out while what they need is off: *Save a sequence with each fight*, *Maximum lines per fight*, *Your casts*, *Your pet's casts*, *Buffs on you*, *Debuffs on you*, *Your debuffs on your target*, *Your death*.

On WoW Forever the text keeps the sentence it has there today, before the default, and names that client's default.

### D-21. Words: Combat Sequence > Results window

Question id `SETTINGS:words:sequence/Results window`. Finding: SR-19. Options: **fix**, keep.

Four chips share one tooltip that never names the chip.

| Row | Label | Tooltip after |
|---|---|---|
| `sequence.results.jumpToCast` | Jump to the Timeline on clicking a cast → **Open the Timeline on clicking a cast** | Clicking a cast in a fight's Combat Sequence section opens the ability timeline at that cast. Default: on. |
| `sequence.results.chips.casts` | Casts | Turn the Casts chip on when a fight's Combat Sequence section opens. You can still click the chip. Default: on. |
| `sequence.results.chips.pet` | Pet | Turn the Pet chip on when a fight's Combat Sequence section opens. You can still click the chip. Default: on. |
| `sequence.results.chips.buffs` | Buffs | Turn the Buffs chip on when a fight's Combat Sequence section opens. You can still click the chip. Default: on. |
| `sequence.results.chips.debuffs` | Debuffs | Turn the Debuffs chip on when a fight's Combat Sequence section opens. You can still click the chip. Default: on. |

On WoW Forever the text keeps the sentence it has there today, before the default, and names that client's default.

### D-22. Words: History > Recording filters

Question id `SETTINGS:words:history/Recording filters`. Finding: SR-20. Options: **fix**, keep.

Nine rows share one tooltip that never names the content. *Minimum fight length* says its default in other words than every other row.

| Row | Label | Tooltip after |
|---|---|---|
| `history.minLength` | Minimum fight length (seconds) | A shorter fight shows on the DPS HUD but is not stored. Default: 30 seconds. |
| `history.bossesOnly` | Bosses only | Store boss encounters only. Everything else still shows on the DPS HUD. Default: off. |
| `history.content.raid` | Raids | Store the fights you have in raids. Off, they still show on the DPS HUD. Default: on. |
| `history.content.dungeon` | Dungeons | Store the fights you have in dungeons. Off, they still show on the DPS HUD. Default: on. |
| `history.content.mplus` | Mythic+ dungeons | Store the fights you have in Mythic+ dungeons. Off, they still show on the DPS HUD. Default: on. |
| `history.content.delve` | Delves | Store the fights you have in delves. Off, they still show on the DPS HUD. Default: on. |
| `history.content.bg` | Battlegrounds | Store the fights you have in battlegrounds. Off, they still show on the DPS HUD. Default: on. |
| `history.content.arena` | Arenas | Store the fights you have in arenas. Off, they still show on the DPS HUD. Default: on. |
| `history.content.world` | Open world | Store the fights you have in the open world. Off, they still show on the DPS HUD. Default: on. |
| `history.content.dummy` | Training dummies | Store the fights you have on training dummies. Off, they still show on the DPS HUD. Default: on. |
| `history.content.scenario` | Scenarios | Store the fights you have in scenarios. Off, they still show on the DPS HUD. Default: on. |

On WoW Forever the text keeps the sentence it has there today, before the default, and names that client's default.

### D-23. Words: History > History

Question id `SETTINGS:words:history/History`. Finding: SR-21. Options: **fix**, keep.

None says its default, and *Maximum stored fights* takes four sentences.

| Row | Label | Tooltip after |
|---|---|---|
| `history.days` | Keep history for (days, 0 = forever) | Stored fights older than this many days are removed, at login and once a day. 0 keeps every fight. Default: 90 days. |
| `history.keepBests` | Never purge a fight that holds a best | Keep a fight of any age while it is your best: your top DPS for one character and spec on one target at one difficulty. Default: on. |
| `history.maxFights` | Maximum stored fights (0 = no limit) | The most fights kept; past it, the oldest go first. A fight kept by Never purge a fight that holds a best is not counted. Default: 500. |

On WoW Forever the text keeps the sentence it has there today, before the default, and names that client's default.

### D-24. Words: History > Results window

Question id `SETTINGS:words:history/Results window`. Finding: SR-22. Options: **fix**, keep.

*Window scale* does not follow the pattern, and none says its default.

| Row | Label | Tooltip after |
|---|---|---|
| `results.scale` | Window scale | Scales the Results window, and the ability timeline, gear view and compare that open over it. Default: 100%. Multiplied by Master scale on the General page > Master controls. |
| `results.rowHeight` | Row height (px) | Height of each row in the list of fights, in pixels. Default: 18 px. |
| `results.closeInCombat` | Close when combat starts | Close the Results window, and what is open over it, when you enter combat. Opened again mid-fight, it stays until the next pull. Default: on. |
| `results.shareTalents` | Include talents link when sharing | Add a link to the fight's talents to the line you share. If both do not fit in one chat message, the link follows as a second one. Default: on. |
| `results.timelineMarks` | Casts in By ability | How the ability timeline's By ability view draws each cast. The timeline's Icons and Ticks words do the same. Default: Ability icons. |

### D-25. Words: History > New-best toast

Question id `SETTINGS:words:history/New-best toast`. Finding: SR-23. Options: **fix**, keep.

Two tooltips repeat the slider's range, *Toast scale* is the one scale not shown in percent, and *Toast sound* does nothing while Play a sound is off and stays live. The code keeps it live on purpose (`settings/History.lua:202`); no ruling records that.

*Toast scale* is shown in percent; its stored number stays.

| Row | Label | Tooltip after |
|---|---|---|
| `toast.races` | Toast a race's new best | Show a toast near the top of the screen when a race sets a new best. The first race on a dummy and length shows none. Default: on. |
| `toast.fights` | Toast a fight's new best | Show a toast near the top of the screen when a stored fight sets a new best. The first fight on a target shows none. Default: off. |
| `toast.sound` | Play a sound | Play a sound as the toast appears. Default: on. |
| `toast.soundKey` | Toast sound → **Sound** | Which sound the toast plays. Default is the game's alert. Default: Default. Needs Play a sound. |
| `toast.duration` | Toast duration (seconds) | How long the toast stays, in seconds. It waits while the mouse is over it, and its X or a right-click closes it. Default: 10 seconds. |
| `toast.scale` | Toast scale | Scales the toast. Default: 100%. |

Gray out while what they need is off: *Sound*.

On WoW Forever the text keeps the sentence it has there today, before the default, and names that client's default.

### D-26. Words: Race mode > General

Question id `SETTINGS:words:race/General`. Finding: SR-24. Options: **fix**, keep.

The switch is called *Race mode*, not Enable Race mode. *Show the Race window near a training dummy* is 42 characters, two over the budget, and the text of the row under it runs to four sentences.

| Row | Label | Tooltip after |
|---|---|---|
| `race.enabled` | Race mode → **Enable Race mode** | Turn Race mode on. While it is off, no race starts and the Race window stays hidden. Your saved races stay in the history. Default: on. |
| `race.defaultLength` | Default race length | The length the Race window offers first. The last length you arm is remembered until you change this. Default: 1:00. |
| `race.autoArm` | Arm on a training dummy | Arm a race by itself when you target a training dummy out of combat; your first hit starts it. Targeting anything else first cancels it. Default: off. |
| `race.autoShow` | Show the Race window near a training dummy → **Show the Race window near a dummy** | Open the Race window, with the DPS HUD beside it, while a training dummy is your target or in view. It closes a few seconds after the last one is gone. Default: on. |
| `race.autoShowHud` | Show the DPS HUD near a training dummy → **Show the DPS HUD near a dummy** | Open the DPS HUD near a training dummy, with the Race window beside it. The two always open together, so either row opens both. Once you close one, they stay closed until you next come near a dummy. Default: on. |

### D-27. Words: Race mode > End of the race

Question id `SETTINGS:words:race/End of the race`. Finding: SR-25. Options: **fix**, keep.

*Center countdown from* does nothing while the countdown is off and stays live. *Sticky-combat hint* and *the buzzer* are the addon's own words, and three tooltips repeat a slider's range or the pull-timer comparison.

| Row | Label | Tooltip after |
|---|---|---|
| `race.centerCountdown` | Center-screen countdown | Count down the last seconds of a race in large numbers in the middle of your screen. Default: on. |
| `race.finalCountdown` | Center countdown from (seconds) | How many seconds before the end the center countdown starts. Speak numbers from, on the Callout tab, sets which are spoken. Default: 10 seconds. Needs Center-screen countdown. |
| `race.buzzer` | STOP at the buzzer → **Say STOP at the end** | Show STOP in the middle of the screen, with its voice, when the race ends. Default: on. |
| `race.hintDelay` | Sticky-combat hint after (seconds) → **Combat hint delay (seconds)** | How long combat may last after a race ends before the Race window suggests ways to leave it. Default: 15 seconds. |

Gray out while what they need is off: *Center countdown from (seconds)*.

### D-28. Words: Race mode > Scoring rules

Question id `SETTINGS:words:race/Scoring rules`. Finding: SR-26. Options: **fix**, keep.

Both tooltips repeat the slider's range and explain how a saved race keeps its value.

| Row | Label | Tooltip after |
|---|---|---|
| `race.grace` | Late-cast grace (seconds) | A cast that starts later than this after the end flags the race. Applies to new races. Default: 1 second. |
| `race.restartGap` | Damage-restart gap (seconds) | Damage that stops for this long after the end and then lands again flags the race. Applies to new races. Default: 6 seconds. |

### D-29. Words: Race mode > Race window

Question id `SETTINGS:words:race/Race window`. Finding: SR-27. Options: **fix**, keep.

*Side of the DPS HUD* and *Match the DPS HUD's height* do nothing on a detached window, stay live and do not say so.

| Row | Label | Tooltip after |
|---|---|---|
| `race.clock` | Race clock | What the Race window's clock shows during a race. Default: Time left. |
| `raceWindow.attached` | Attach to the DPS HUD | Keep the Race window beside the DPS HUD, moving with it. Off, it stays where you drag it. Default: on. |
| `raceWindow.side` | Side of the DPS HUD | Which side of the DPS HUD the Race window stands on. Default: Right. Needs Attach to the DPS HUD. |
| `raceWindow.matchHud` | Match the DPS HUD's height | Give the Race window the DPS HUD's height while it stands on the HUD's left or right. Default: on. Needs Attach to the DPS HUD. |

Gray out while what they need is off: *Side of the DPS HUD*, *Match the DPS HUD's height*.

## Standards check

- Every new row has a label, a tooltip, a default equal to today's value, a range, a live apply, a test and a smoke row.
- No tab passes 12 rows a section or 6 sections with the additions (Ticks and labels goes from 22 to 23 rows, Icons from 18 to
  19).
- Every label is 40 characters or fewer after the fix. Three are over today.
- Defaults are written in the label's unit or in the words on screen, and *Needs ...* and *Multiplied by ...* come last.
- Every new text goes to `locales/enUS.lua` with its key, and `docs/settings-panel.md` follows the labels.

## Trade-offs

- Graying a row hides nothing but does stop a player from setting it in advance. The standard prefers it, and the tooltip says
  which row brings it back.
- Some tooltips lose detail (how the HUD shares its height, what makes a race stay armed). The README and the docs keep it.

## Draft: Fixed by design

Goes at the end of `docs/settings-panel.md` as ruled.

| Element | Where | Fixed value | Why | Re-open when | Ruled |
|---|---|---|---|---|---|
| Lanes: Stack count and spell name size | `modules/LaneRender.lua:397` | 40% and 35% of the icon, at least 8 pt | They follow Icon size, so they always fit the icon. | A player asks for it. | pending |
| Lanes: Gap between a lane and its label | `modules/LaneRender.lua:566` | 4 px beside, 2 px above or below | A small gap that reads the same at every size. | A player asks for it. | pending |
| Lanes: Pet label dimmed with no pet out | `modules/LaneRender.lua:65` | half | It says the lane is waiting; a label you type is never dimmed. | A player asks for it. | pending |
| Lanes: Most icons on one lane | `modules/LaneRender.lua:60` | 64 | A safety cap no real cast rate reaches. | A lane is seen losing icons before its far end. | pending |
| DPS HUD: Smallest and largest width, and spell rows | `modules/Hud.lua:162` | 260 to 600 px, 3 to 15 rows | Below them the text no longer fits; the range of the rows and of the drag. | A player asks for it. | pending |
| DPS HUD: Closing delay when the fight-over card is off, and after the mouse leaves | `modules/Hud.lua:167` | 2 s | Just long enough not to flicker. Fade after a fight is the setting. | A player asks for it. | pending |
| DPS HUD: Clock drawn larger than its Font size | `modules/Hud_States.lua:82` | about 1.5 times | It follows the clock's own Font size. | A player asks for it. | pending |
| DPS HUD: Share's size and column | `modules/Hud_Breakdown.lua:47` | 2 pt under the amount, 44 px | It follows the row's Font size. | A player asks for it. | pending |
| DPS HUD: Gap between spell rows | `modules/Hud_Breakdown.lua:44` | 2 px | Row height is the setting that makes the list airy or tight. | A player asks for it. | pending |
| DPS HUD: Pace line's width and the chart's icon size | `modules/Hud_Chart.lua:60` | 2 px, 12 px | The icons share one row above the columns, and that row's height is part of the chart's geometry. | A player asks for it. | pending |
| DPS HUD: Room above the best on the chart | `modules/Hud_Chart.lua:55` | 15% | Room to see yourself pass your best. | A player asks for it. | pending |
| DPS HUD: Pace bar's height | `modules/Hud_Chart.lua:64` | 8 px | One thin bar, the same on the HUD at every width. | A player asks for it. | pending |
| DPS HUD: Title bar | `modules/Hud.lua:172` | always shown | Ruled 2026-12-14 (D3): every window keeps its title bar. | The ruling changes. | pending |
| Fight: How long a fight survives Feign Death or Vanish | `core/Constants.lua:66` | 4 s, then 2 s of quiet | It decides what one fight is, and records must agree on that. | Fights are seen split or merged in play. | pending |
| Fight: Casts counted before the pull | `modules/Casts.lua:41` | 10 s | Part of what a stored fight holds, so every fight must be alike. | A player asks for it. | pending |
| Fight: What counts as a long cooldown in the timeline and the Combat Sequence | `modules/Casts.lua:43` | 29 s | The order and the tint of saved fights stay the same for everyone. The lanes and the chart have their own setting. | A player asks why the two differ. | pending |
| Fight: Targets kept per fight, note length | `modules/Recorder.lua:64` | 10, 200 characters | Keeps the saved history small. | A player asks for it. | pending |
| Combat Sequence: Lines held in memory | `core/Constants.lua:77` | 2000 | A memory cap well past the 1000 lines a fight can save. | A player asks for it. | pending |
| Results window: Smallest size and detail width | `modules/Results.lua:50` | 360 px high, detail 440 px | Below them columns and cards overlap. The grip sets the size. | A player asks for it. | pending |
| Results window: Opacity | `modules/Results.lua:853` | Master opacity only | A reading window you open and close, never left over the game. | A player asks for it. | pending |
| Results window: Columns and their order | `modules/Results_Fights.lua:52` | fixed | The columns are what the filters and Insights work on. | A player asks to hide or move a column. | pending |
| Results window: Rows a wheel notch moves | `modules/Results_Table.lua:37` | 3 | The game's own habit. | A player asks for it. | pending |
| Results window: Zoom steps and pan of the timeline | `modules/Results_TimelineData.lua:62` | 1 to 8 times, a quarter at a time | Buttons over one picture; the zoom is chosen each time. | A player asks for it. | pending |
| Results window: Green and red limits of an Insights share | `modules/Results_Insights.lua:246` | 90% and 70% | One yardstick, so two players' windows read alike. | A player asks for it. | pending |
| Results window: Fights before Insights rates consistency | `modules/Results_InsightsData.lua:56` | 3 | Fewer fights say nothing about consistency. | A player asks for it. | pending |
| Share to chat: What a shared line says | `modules/Share.lua:38` | target, length, DPS, spec, item level, top 2 spells | The line must fit one chat message, and more spells rarely do. | A player asks for other parts. | pending |
| New-best toast: Its size and what it says | `modules/BestToast.lua:73` | 355 px of text | Toast scale is the setting; the text needs the width. | A player asks for it. | pending |
| Race mode: Races listed under Top races | `modules/RaceWindow_Board.lua:73` | 3 | The window shares the HUD's height; the full list is in the Results window. | A player asks for it. | pending |
| Race mode: Sections of the Race window | `modules/RaceWindow_Board.lua:57` | all shown | The window is short, and each state shows only what it needs. | A player asks to hide a section. | pending |
| Race mode: Scale and opacity of the Race window | `modules/RaceWindow.lua:257` | the DPS HUD's | The two windows stand together and always match. | A player asks for a detached Race window of another size. | pending |
| Race mode: Clock color through a race | `modules/RaceWindow_Board.lua:79` | green for half, red for the last 10 s | A signal, and its three colors are the skin's. | A player asks for it. | pending |
| Race mode: Race lengths offered | `modules/Race.lua:81` | 0:30 to 5:00, or 10 to 900 s typed | Each length has its own best list, so a short set keeps them full. | A player asks for it. | pending |
| Race mode: How long the windows stay after the last dummy | `modules/AutoArm.lua:64` | 3 s | Just long enough not to flicker as you walk between dummies. | A player asks for it. | pending |
| History: When old fights are removed | `modules/Retention.lua:38` | at login and once a day | Housekeeping; /ct purge does it now. | A player asks for it. | pending |
| First run: When the skin picker opens | `core/CombatTrail.lua:38` | 2 s after login, once | After the login rush, and never again. | A player asks for it. | pending |
