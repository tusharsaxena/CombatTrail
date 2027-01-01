# Settings panel — Ka0s Combat Trail

How the addon is configured (documentation-§3, Tier 1; options-ui). Everything lives under the game's
**Settings → AddOns → Ka0s Combat Trail**, built with LibKa0s-Options-1.0. The landing page carries
the logo, the version and the command list; every page under it but Profiles (AceDBOptions' own
table, untabbed and with no Defaults button) is a tab strip with a Defaults button that resets that
page on the current profile. Every row is a schema row (`settings/*.lua` through
`NS.RegisterSchemaRows`), so each is also reachable as `/ct get` and `/ct set` with the key shown.

| Page | Covers |
|---|---|
| General | The master switches (enable, visibility, scale, opacity, lock, debug console, minimap button, test mode, sim mode), the skin and its overrides, and the key bindings |
| Lanes | The Player and Pet lanes: the lanes' own lock (both lanes), then one lane at a time through the picker in the page's band: size and anchoring, icons, background and border, ticks and the label, visibility, ignored spells |
| DPS HUD | When the HUD opens (its show mode, whether each fight opens it, the pull, instances) and fades, what it paces against, which parts it shows, how often its clock redraws, and the look of each part |
| Combat Sequence | The order of your casts and your pet's, the buffs gained and lost on you, the debuffs on you and your target, and your death, with no amounts (CombatTrail #11; the Combat Log until CSEQ-2, page key `sequence`, panel `CombatTrailSequencePanel`): on or off, open now, docked in the DPS HUD or in its own window; the drawer's filter chips and rows; the window's rows, lock, scale and opacity; the sort, the display throttle, the text size, the row height, the time, the columns and the row washes; what the live views show; what each fight saves; the Results window's Combat Sequence section and its chips |
| History | What a fight must pass to be stored, how long it is kept, the Results window's scale and rows, the items Usage never lists, the training dummies (both clients) and the new-best toast (a fight's on both clients, a race's on Retail) |
| Race mode | Retail only: the Race mode switch, the length a race arms at and auto-arm on a training dummy, auto-show (the Race window and the DPS HUD with it) near one, the countdown and the buzzer, the center call-out's look and voice (its one Callout tab: a preview, then Look and Sound), the scoring rules and the late-cast ignore list, and the Race window's clock (how often it redraws is the DPS HUD page's *HUD refresh interval*), where it stands and how tall it is (its size is the grip's) |
| Profiles | AceDB's own profile controls |

The tree below is page, then tab in strip order, then row, as the schema produces it. Rows a client
cannot have are absent there (clients-§4): the Delves, Arenas, In a vehicle and In a pet battle rows
of the Lanes page's Visibility tab, the Mythic+, Delves and Arenas rows of the History page's
Recording filters, and the New-best toast's *Toast a race's new best* row exist only on Retail.
The whole Race mode page is Retail's: on WoW Forever it is not registered, and none of its rows
or stored keys exist (`settings/Race.lua`).

A note a page draws itself (`H.TextRow`: the History tabs' opening lines and readouts, the linked Pet
lane's line, the Race mode tabs' lines) passes `gapBelow = true` (LibKa0s-Options-1.0 OptionsWidgets
minor 47, LibKa0s#127), so it keeps the row gap a schema row has above whatever follows it;
`tests/test_flush_notes.lua` holds every tab of those three pages to it with the kit's `flushNotes`.

The three confirmations the pages open themselves, *Reset all settings*, *Purge history…* and *Reset
lane…*, refuse in combat twice: on the press, before the popup opens, and again on the popup's
accept, because the popup sits above the page's combat cover and can be answered mid-pull. Both checks
go through the library's `O.RefuseInCombat` (LibKa0s-Options-1.0 minor 41, options-ui-§2), so the
player sees the library's one gray notice per combat and nothing is written. `/ct resetall` opens the
same popup and keeps the slash verb's own rule, so its accept still resets in combat
(`tests/test_confirm_combat.lua`).

## General

Tabs: *Master controls*, *Window*, *Skin*, *Keybindings* (settings/General.lua).

### Master controls

| Row | Key |
|---|---|
| Enable Ka0s Combat Trail | `general.enabled` |
| General visibility | `general.visibility` |
| Master scale | `general.scale` |
| Master opacity | `general.alpha` |
| Lock frame | `general.locked` |
| Debug console | `general.debugConsole` |
| Minimap button | `general.minimap.shown` |
| Test mode | `general.testMode` |
| Sim mode | `general.simMode` |

*General visibility* (Always, Only in combat, Only out of combat, Never) gates the displays: the lanes,
the DPS HUD (and the Race window, which follows it) and the detached Combat Sequence window. A display
it hides is still wanted and comes back when it lets the display show; test mode and the sim show
everything whatever it says, and the Results window and what opens over it show when you open them.
*Master scale* and *Master opacity* multiply each window's own scale and opacity (the lanes', the
HUD's, the Combat Sequence window's, the Results window's and its followers'); those per-window rows
stay on their own pages (core/CombatTrail.lua, `NS.Master`), and each of their tooltips ends with
"Multiplied by Master scale (or opacity) on the General page > Master controls." (options-ui-§21).

The tab carries no extras (options-ui-§15: an extra is addon-wide). The settings rework of 2026-12-09
moved the two it had to the pages that draw what they change, paths unchanged: *Lock the lanes*
(`general.lanesLocked`) to Lanes > General > Both lanes, and *Show DPS HUD in combat*
(`general.hudInCombat`) to DPS HUD > Behavior > When it shows. *Lock frame*'s tooltip says so in the
composer's note slot: "It leaves the lanes alone: Lock the lanes, on Lanes > General > Both lanes,
locks them."

*Debug logging* (`general.debug`) is a developer knob, so it is not one of the tab's extras
(options-ui-§15): the row stays in the schema, drawn on no tab, and `/ct debug on|off` or
`/ct set general.debug` sets it.

### Window

The fade (LibKa0s#98; LibKa0s-Options-1.0's `FadeRows`, its labels and tooltips the library's own words,
under `general.`). Every window this addon builds (the DPS HUD, the Race window on Retail, the Results window and its compare,
gear view and timeline, the detached Combat Sequence window) and the two cast lanes fade in when they
open and out when they close, and so do the library's own windows (the debug console, the copy window,
the perf panel, the sim step panel). On by default, 0.2 s each way. The sliders run 0 to 1 s in 0.05 s
steps; 0 shows or hides at once, and while the fade is off both are disabled. Profile-scoped, read at
every show and hide (core/WidgetsSetup.lua registers `general` with the fader), so no row has a reaction.

| Row | Key |
|---|---|
| Fade windows and displays | `general.fade` |
| Fade-in duration (s) | `general.fadeIn` |
| Fade-out duration (s) | `general.fadeOut` |
| Tool window scale | `general.toolScale` |

*Tool window scale* (LibKa0s#167; `FadeRows{ toolScale = TOOL_SCALE }`) runs 0.5 to 2 in 0.05 steps and starts at
1. It scales the debug console, copy, simulator, performance and skin picker windows, separate from Master
scale. Its tooltip is the library's, composed from the windows `settings/General.lua`'s `TOOL_SCALE` names
(LibKa0s#179): "Scales this addon's debug console, copy, simulator, performance and skin picker windows.
Separate from Master scale." A change resizes the open windows at once, each around its own center, through the library's own
reaction, and the fade switch does not dim the row.

A show during a fade-out turns it back from where it stands, and a toggle reads the window's logical
state, so a second press while one fades out opens it again. Escape still closes a window at once.

### Skin

The library's tab under its own label, *Skin*, and key, `Appearance` (skinning-§3); the skin picker's
gear opens it.

| Row | Key |
|---|---|
| Skin source | `skin.source` |
| Skin | `skin.skin` |
| Ignore settings panel | `skin.ignorePanel` |
| Ignore fonts | `skin.ignoreFonts` |
| Font | `skin.font` |
| Texture | `skin.texture` |
| Font outline | `skin.outline` |
| Skin picker seen | `skin.pickerSeen` |

### Keybindings

The library's Keybindings tab over `NS.BINDINGS` (core/LauncherSetup.lua): *Toggle DPS HUD*,
*Toggle Results window*, on Retail *Toggle Race window*, and *Toggle lanes*. *Toggle DPS HUD* closes
an open Race window with the HUD, and opens the HUD alone. The keys are the game's, not the profile's, so Defaults
never reaches them; the same bindings show under Options → Keybindings → Ka0s Combat Trail.

Master controls also carries *Reset position* (the lanes, the HUD and the Results window back to their
starting places, and with them the detached Race window's place on Retail, the new-best toast's
dragged place and the detached Combat Sequence window's place: `NS.ResetPositions`, core/CombatTrail.lua) and *Reset all settings*, which asks first.
Its accept writes *Test mode*'s default, false, through the row's own set (LibKa0s
OptionsComposeMaster minor 2), so it ends test mode; that set, `NS.SetTestMode`, stops test mode alone,
so the reset (or `/ct set general.testMode false`) leaves a running sim alone and says nothing while
test mode is off (`tests/test_preview.lua`).
Race mode adds one key binding on Retail, *Toggle Race window*, after *Toggle Results window* (the
owner's decision of 2026-11-13, superseding ruling X18; its row is built under `ForClient` and its
binding lives in Retail's `Bindings_Mainline.xml`, a documented deviation). WoW Forever's tab keeps
its three.

## Lanes

The band's lane picker (session only, never stored) chooses the lane every row edits; each row below
is written to `lanes.<k>.`, `<k>` being `player` or `pet`. Tabs: *General*, *Size and position*,
*Icons*, *Background and border*, *Ticks and labels*, *Visibility*, *Ignored spells*
(settings/Lanes.lua, `NS.LANES_TAB_ORDER`).

### General

In order: *Both lanes* (Lock the lanes), *Lane* (Enable this lane, Link to Player lane), the linked
hint directly under the link, then the host-drawn acts on the lane: copy the other lane's settings onto
it, reset it, and preview it.

*Lock the lanes* (`general.lanesLocked`, under *Both lanes*) is one row for both lanes: it carries no
`lane` stamp, so it draws whichever lane the band picks, and stays while the Pet lane is linked, while
*Copy settings from* and *Reset lane…* leave it alone. On, Edit Mode does not show the lanes' move boxes;
unticked, the boxes show at once, as `/ct lanes unlock` does, and `/ct lanes lock|unlock` set the box.
It is the one lane lock: the session *Unlock the lanes* box went in the settings rework of 2026-12-09.
The page's Defaults resets it.

*Link to Player lane* is the Pet lane's alone (after KickCD's Focus-mirrors-Target, off by default).
While on, the Pet lane draws with the Player lane's look and visibility, keeping its switch, where it
sits (anchor, strata, level), its label text and its ignore list (`LaneRender.LINK_OWN`). Its tabs
then show only those rows, a tab left with none drops off the strip, and a note under the row says
why. *Copy settings from Player lane* unlinks it.

| Row | Key |
|---|---|
| Lock the lanes (Both lanes) | `general.lanesLocked` |
| Enable this lane | `lanes.<k>.enabled` |
| Link to Player lane (Pet lane only) | `lanes.<k>.link` |

### Size and position

| Row | Key |
|---|---|
| Growth direction | `lanes.<k>.direction` |
| Lane scale | `lanes.<k>.scale` |
| Lane length (px) | `lanes.<k>.width` |
| Seconds shown | `lanes.<k>.seconds` |
| Icon size (px) | `lanes.<k>.iconSize` |
| Icon spacing (px) | `lanes.<k>.spacing` |
| Anchor | `lanes.<k>.anchor.mode` |
| Frame by name (a text box, Enter saves; shown with Anchor: Unit frame) | `lanes.<k>.anchor.frameName` |
| Anchor point | `lanes.<k>.anchor.point` |
| Relative point | `lanes.<k>.anchor.relPoint` |
| Spacing (px) (hidden with Anchor: Free) | `lanes.<k>.anchor.gap` |
| X offset | `lanes.<k>.anchor.x` |
| Y offset | `lanes.<k>.anchor.y` |
| Frame strata | `lanes.<k>.strata` |
| Frame level | `lanes.<k>.levelOffset` |

### Icons

Subsections: *Display* (zoom, fade, the interrupted mark, stacking, the tooltip and the name; renamed
from *Icons* in the settings rework of 2026-12-09, as a subsection may not repeat its tab), *Border*
and *Glow*.

| Row | Key |
|---|---|
| Icon zoom (8% to 40%; a stored value under 8% draws at 8%, skinning-§11) | `lanes.<k>.zoom` |
| Fade portion | `lanes.<k>.fade` |
| Mark interrupted casts | `lanes.<k>.markInterrupted` |
| Stack repeated casts | `lanes.<k>.stack` |
| Show spell tooltip | `lanes.<k>.tooltip` |
| Show spell name | `lanes.<k>.showName` |
| Show border | `lanes.<k>.border` |
| Border style | `lanes.<k>.borderTexture` |
| Border thickness (px) | `lanes.<k>.borderSize` |
| Border color | `lanes.<k>.borderColor` |
| Use class color | `lanes.<k>.borderClassColor` |
| Use the skin's border | `lanes.<k>.borderTextureFromSkin` |
| Use the skin's color | `lanes.<k>.borderColorFromSkin` |
| Glow long cooldowns | `lanes.<k>.glowLongCD` |
| Long cooldown threshold (seconds) (gray while *Glow long cooldowns* is off) | `lanes.<k>.glowMinCD` |
| Glow thickness (px) (1 to 6, default 2; gray while *Glow long cooldowns* is off) | `lanes.<k>.glowSize` |
| Glow color | `lanes.<k>.glowColor` |
| Use class color | `lanes.<k>.glowClassColor` |
| Use the skin's color | `lanes.<k>.glowColorFromSkin` |

### Background and border

| Row | Key |
|---|---|
| Show background | `lanes.<k>.background` |
| Background texture (gray while *Show background* is off, or the skin's texture is on) | `lanes.<k>.bgTexture` |
| Use the skin's texture (off by default; on, the skin's bar texture; gray while *Show background* is off) | `lanes.<k>.bgTextureFromSkin` |
| Background color | `lanes.<k>.bgColor` |
| Use class color | `lanes.<k>.bgClassColor` |
| Use the skin's color | `lanes.<k>.bgColorFromSkin` |
| Padding (px) | `lanes.<k>.padding` |
| Show border | `lanes.<k>.laneBorder` |
| Border style | `lanes.<k>.laneBorderTexture` |
| Border thickness (px) | `lanes.<k>.laneBorderSize` |
| Border color | `lanes.<k>.laneBorderColor` |
| Use class color | `lanes.<k>.laneBorderClassColor` |
| Use the skin's border | `lanes.<k>.laneBorderTextureFromSkin` |
| Use the skin's color | `lanes.<k>.laneBorderColorFromSkin` |

### Ticks and labels

| Row | Key |
|---|---|
| Show GCD ticks | `lanes.<k>.ticks` |
| Tick spacing (gray while *Show GCD ticks* is off) | `lanes.<k>.tickSpacing` |
| Tick width (px) (gray while *Show GCD ticks* is off) | `lanes.<k>.tickWidth` |
| Tick color | `lanes.<k>.tickColor` |
| Use class color | `lanes.<k>.tickClassColor` |
| Use the skin's color (off by default; on, the skin's chart grid) | `lanes.<k>.tickColorFromSkin` |
| Show now line | `lanes.<k>.now` |
| Now line width (px) (1 to 6, default 2; gray while *Show now line* is off) | `lanes.<k>.nowWidth` |
| Now line color | `lanes.<k>.nowColor` |
| Use class color | `lanes.<k>.nowClassColor` |
| Use the skin's color (off by default; on, the skin's chart marker) | `lanes.<k>.nowColorFromSkin` |
| Show label | `lanes.<k>.label` |
| Label position (gray while *Show label* is off) | `lanes.<k>.labelPosition` |
| Label text (a text box, Enter saves; gray while *Show label* is off) | `lanes.<k>.labelText` |
| Font | `lanes.<k>.labelFont` |
| Font size | `lanes.<k>.labelSize` |
| Font color | `lanes.<k>.labelColor` |
| Use class color | `lanes.<k>.labelClassColor` |
| Font flags | `lanes.<k>.labelOutline` |
| Font shadow | `lanes.<k>.labelShadow` |
| Use the skin's font | `lanes.<k>.labelFontFromSkin` |
| Use the skin's color | `lanes.<k>.labelColorFromSkin` |
| Use the skin's shadow | `lanes.<k>.labelShadowFromSkin` |

### Visibility

| Row | Key |
|---|---|
| Show the lane | `lanes.<k>.visibility.show` |
| Hide after combat (seconds) (gray while *Show the lane* is Always or Never) | `lanes.<k>.visibility.hideAfter` |
| Opacity in combat | `lanes.<k>.visibility.alphaCombat` |
| Opacity out of combat | `lanes.<k>.visibility.alphaOOC` |
| Open world | `lanes.<k>.visibility.where.world` |
| Dungeons | `lanes.<k>.visibility.where.dungeon` |
| Raids | `lanes.<k>.visibility.where.raid` |
| Delves | `lanes.<k>.visibility.where.delve` |
| Battlegrounds | `lanes.<k>.visibility.where.bg` |
| Arenas | `lanes.<k>.visibility.where.arena` |
| Hide while mounted | `lanes.<k>.visibility.hideMounted` |
| Hide in a vehicle | `lanes.<k>.visibility.hideVehicle` |
| Hide in a pet battle | `lanes.<k>.visibility.hidePetBattle` |
| Hide while resting | `lanes.<k>.visibility.hideResting` |

### Ignored spells

A host-drawn list over `lanes.<k>.ignore` (modules/LaneIgnore.lua): add a spell by ID, name or
shift-clicked link, remove one, or reset the list to the client's seed. `/ct ignore` does the same.

## DPS HUD

Tabs: *Behavior*, *Layout*, *Clock and figures*, *Damage chart*, *Spell rows*, *Window*
(settings/Hud.lua, `NS.HUD_TAB_ORDER`). Behavior ends with a *Refresh* group whose one row, *HUD refresh
interval* (`hud.refreshRate`: 4, 5, 10 or 20 a second, default 10, on both clients), sets how often every
live part of both windows redraws, in a fight or a race: one beat reads the meter once and redraws the
clock, Damage and DPS, the pace bar, the damage chart and the spell rows, and in a race the Race
window's clock, Best by now and checkpoints from that same read. The footer says "live", with no
rate. Its tooltip names the Race window on Retail only. The Clock and figures tab holds two font blocks, the clock's
(`hud.clock.*`) and the figures' (`hud.figures.*`). The clock's Font size row is the composed one (6 to 32),
and the clock draws its value scaled to DPS Race's single clock (× 40/26: the default 26 draws 40 points high); its
tooltip says so. The figures' *Use the skin's color* draws the skin's highlight white, and the boxes' two
companions its Card's own fill and edge (skinning-§12), each with the skin's own opacity; *HUD opacity*
fades the boxes with the rest of the window, and the window's *Background color* does not reach them.
HUD width runs from `Hud.MIN_WIDTH` (260, DPS Race's) to `Hud.MAX_WIDTH` (600), default
260, the least, so a new profile starts narrow (owner feedback round 4, R4-CT-06; it was 390, feedback
item 2, and schema step 10 keeps 390 on every profile stored before). At 260 the docked Combat Sequence's three columns still fit: Time and
Event take 84 px and two 4 px gaps, Spell at least 70, 162 in all against the 236 the narrowest HUD
gives its content, so the Combat Sequence sets no width floor of its own (item 3; Amount's 50 px and
its gap went with the column, CSEQ-1).

Layout's size rows: the window has one static height (owner feedback item 12), the sum of the parts the
layout shows, Spell rows shown rows, and the docked Combat Sequence's rows while it is open; nothing a fight does moves
it. The Window size row (Fixed or Auto-grow, `hud.sizeMode`) and Grow (`hud.grow`) are retired with
schema step 6. Spell rows shown runs 3 to 15, default 5 (at least 3 since R4-CT-07). The HUD's bottom-right
grip sets the width and the rows: while the Combat Sequence is docked open it shares the height a row
at a time between Spell rows shown and the Combat Sequence's *Rows shown* (`Hud.SplitFor`: shrinking takes
from the larger side, the sequence on a tie, as 5/5, 5/4, 4/4, 4/3, 3/3; growing adds to the smaller,
the spells on a tie, to 15 spell rows, then the sequence grows to 20), its least 3 and 3, and its
release writes both; with Spell breakdown off, only the Combat Sequence's rows; with the Combat
Sequence closed or detached, Spell rows shown alone. A height the client hands back up to half a pixel short
of a pair still holds it (`HudSplit.SLACK`, owner feedback round 5, R5-CT-01: the client snaps a frame's
size to its pixels, and the default 5/5 had been read as 5/4). Spell rows shown and *Rows shown* resize the
window the moment they change, over whatever the grip set before, and the grip sizes it again from
there (R5-CT-02: the client's echo of the HUD's own size had been taken for a drag, its rows held until
the next release). Spells past the rows
scroll with the mouse wheel. The Spell rows tab's old "Spell rows shown" row (`hud.spells.rows`) is
retired into Spell rows shown.

### Behavior

Subsections: *When it shows*, *Pace*, *Fight-over card* and *Refresh*. *When it shows* holds every input
of the HUD's auto-open decision (modules/Hud.lua `autoAllowed`): *Show the HUD*, then *Show DPS HUD in
combat* (`general.hudInCombat`, moved here from General > Master controls in the settings rework of
2026-12-09, path unchanged, so this page's Defaults resets it), then *Open when a fight starts* and
*Only in instances*. *Show DPS HUD in combat* is read only under *On each fight's first hit*, and its
tooltip says so ("Needs Show the HUD: On each fight's first hit.") and it is gray otherwise; a race's fight opens the HUD either
way.

| Row | Key |
|---|---|
| Show the HUD | `hud.show` |
| Show DPS HUD in combat (gray unless *Show the HUD* is On each fight's first hit; on by default; off, *On each fight's first hit* opens nothing but a race's fight) | `general.hudInCombat` |
| Open when a fight starts (gray on Only when you open it; at the pull, even after a close in the last fight; it follows Show the HUD and Only in instances, so Only when you open it never opens it; on by default, owner 2026-11-26, SM-CT-LG22) | `hud.openOnPull` |
| Only in instances (gray unless *Show the HUD* is On each fight's first hit) | `hud.instancesOnly` |
| Fade after a fight (seconds, 0 = never) (gray on Always) | `hud.fadeAfter` |
| Stay open while the mouse is over it | `hud.holdOnMouse` |
| Pace compares against | `hud.paceAgainst` |
| Pace bar range (times the pace) (gray while *Pace compares against* is Nothing) | `hud.paceRange` |
| Show fight-over card | `hud.overCard` |
| Show why a fight was not saved (gray while *Show fight-over card* is off) | `hud.showSkipReason` |
| HUD refresh interval | `hud.refreshRate` |

### Layout

| Row | Key |
|---|---|
| Show clock | `hud.layout.clock` |
| Show target line | `hud.layout.target` |
| Show damage and DPS boxes | `hud.layout.figures` |
| Show pace bar | `hud.layout.pace` |
| Show damage chart | `hud.layout.chart` |
| Show spell rows | `hud.layout.spells` |
| Spell rows shown (gray while *Show spell rows* is off) | `hud.bars` |
| HUD width (px) | `hud.width` |
| HUD scale | `hud.scale` |

### Clock and figures

| Row | Key |
|---|---|
| Font | `hud.clock.font` |
| Font size | `hud.clock.fontSize` |
| Font color | `hud.clock.fontColor` |
| Use class color | `hud.clock.useClassColorFont` |
| Font flags | `hud.clock.fontFlags` |
| Font shadow | `hud.clock.fontShadow` |
| Use the skin's font | `hud.clock.fontFromSkin` |
| Use the skin's color | `hud.clock.fontColorFromSkin` |
| Use the skin's shadow | `hud.clock.fontShadowFromSkin` |
| Font | `hud.figures.font` |
| Font size | `hud.figures.fontSize` |
| Font color | `hud.figures.fontColor` |
| Use class color | `hud.figures.useClassColorFont` |
| Font flags | `hud.figures.fontFlags` |
| Font shadow | `hud.figures.fontShadow` |
| Use the skin's font | `hud.figures.fontFromSkin` |
| Use the skin's color | `hud.figures.fontColorFromSkin` |
| Use the skin's shadow | `hud.figures.fontShadowFromSkin` |
| Final DPS color | `hud.figures.overColor` |
| Use class color | `hud.figures.useClassColorOverColor` |
| Same color as Damage | `hud.figures.overColorMatchDamage` |
| Background color | `hud.figures.boxBg` |
| Use class color | `hud.figures.useClassColorBoxBg` |
| Use the skin's background | `hud.figures.boxBgFromSkin` |
| Border color | `hud.figures.boxBorder` |
| Use class color | `hud.figures.useClassColorBoxBorder` |
| Use the skin's color | `hud.figures.boxBorderFromSkin` |

### Damage chart

| Row | Key |
|---|---|
| Chart height (px) | `hud.chart.height` |
| Maximum columns | `hud.chart.columns` |
| Bar texture | `hud.chart.barTexture` |
| Bar opacity | `hud.chart.barAlpha` |
| Bar color | `hud.chart.barColor` |
| Use class color | `hud.chart.useClassColorBar` |
| Use the skin's texture | `hud.chart.barTextureFromSkin` |
| Pace line color | `hud.chart.bestColor` |
| Use class color | `hud.chart.useClassColorBestColor` |
| Use the skin's color (off by default; on, the skin's pace-line color) | `hud.chart.bestColorFromSkin` |
| Show zero line | `hud.chart.zeroLine` |
| Show cooldown icons | `hud.chart.cooldowns` |
| Long cooldown threshold (seconds) (gray while *Show cooldown icons* is off) | `hud.chart.cooldownMin` |

### Spell rows

*Show pet paw* and *Pet bar color* also mark the pet's casts in the Combat Sequence (the paw between
the icon and the name, the name in the pet color), in the drawer, the detached window and Results (R5-CT-04).

Subsections: *Height and icons* (Row height, Show spell icons, Show pet paw: the one-row *Size* and
the *Icons* pair merged in the settings rework of 2026-12-09), *Player bars*, *Pet bars*, *Bar border*
and *Row font*. Row height's tooltip points at *Spell rows shown*, on DPS HUD > Layout > Size, for how many
rows show.

| Row | Key |
|---|---|
| Row height (px) | `hud.spells.rowHeight` |
| Show spell icons | `hud.spells.icons` |
| Show pet paw | `hud.spells.paw` |
| Bar texture | `hud.spells.barTexture` |
| Bar opacity | `hud.spells.barAlpha` |
| Bar color | `hud.spells.barColor` |
| Use class color | `hud.spells.useClassColorBar` |
| Use the skin's texture | `hud.spells.barTextureFromSkin` |
| Pet bar color | `hud.spells.petColor` |
| Use class color | `hud.spells.useClassColorPetColor` |
| Show border (off by default: the bars draw no border) | `hud.spells.borderShow` |
| Border style | `hud.spells.borderStyle` |
| Border thickness (px) | `hud.spells.borderSize` |
| Border color | `hud.spells.borderColor` |
| Use class color | `hud.spells.useClassColorBorder` |
| Use the skin's border (the skin's bar border style and thickness; a skin with None keeps yours) | `hud.spells.borderStyleFromSkin` |
| Use the skin's color | `hud.spells.borderColorFromSkin` |
| Font | `hud.spells.font` |
| Font size | `hud.spells.fontSize` |
| Font color | `hud.spells.fontColor` |
| Use class color | `hud.spells.useClassColorFont` |
| Font flags | `hud.spells.fontFlags` |
| Font shadow | `hud.spells.fontShadow` |
| Use the skin's font | `hud.spells.fontFromSkin` |
| Use the skin's color | `hud.spells.fontColorFromSkin` |
| Use the skin's shadow | `hud.spells.fontShadowFromSkin` |

*Use the skin's texture* is on by default in both blocks, so the chart columns, the spell rows and the
pace bar (its red shortfall included) draw the skin's bar texture; the *Bar texture* pick draws only
once it is off. The Results detail's damage profile and spell breakdown follow these two blocks. The
Results table's bars, the detail's Targets bars, the compare's bars and the Race window's time bar
have no texture row and always draw the skin's (AF-CT-TEX).

### Window

| Row | Key |
|---|---|
| Show title | `hud.window.title` |
| Show footer | `hud.window.footer` |
| Background color | `hud.window.bg` |
| Use class color | `hud.window.useClassColorBg` |
| Use the skin's background | `hud.window.bgFromSkin` |
| Border color | `hud.window.border` |
| Use class color | `hud.window.useClassColorBorder` |
| Use the skin's color | `hud.window.borderFromSkin` |
| Anchor point | `hud.position.point` |
| Relative point | `hud.position.relPoint` |
| X offset | `hud.position.x` |
| Y offset | `hud.position.y` |
| Frame strata | `hud.window.strata` |
| HUD opacity | `hud.window.alpha` |
| Minimized | `hud.window.folded` (skipRender: the title bar's minimize mark is its control, MIN-CT) |

## Combat Sequence

Tabs: *General*, *Docked drawer*, *Detached window*, *Order and display*, *What to show*, *Storage*,
*Results window* (settings/Log.lua, `NS.LOG_TAB_ORDER`; CombatTrail #11, CL-11c2). The settings rework of
2026-12-09 renamed the first tab *General* (internal key `sequence`) and the last *Results window*
(key `results`), the label History's tab for the same window carries, and folded the one-row *Colors*
tab into *Order and display*. Every row writes
through `NS.SetByPath`, and its SETTINGS_CHANGED redraws whichever home is up: the DPS HUD's drawer (the
HUD's one height changes with its rows and chips, owner feedback item 12), the detached window, and the
Results fight detail's Combat Sequence section. Its own controls write the same rows: the HUD's
Combat Sequence control (the list mark) and `/ct sequence` or its alias `/ct log` (*Show the Combat
Sequence*), the drawer's eye (*Show the filter chips*), its detach mark and the window's dock mark
(*Combat Sequence location*), and a click on the Time header (*Sort
order*). The drawer has no fold (item 14) and the window no attach or pin (item 11): their rows and
keys went with schema steps 5 and 6. The detached window's place and size are
its drag's and its grip's (`sequence.window.position`, `width`, `height`), with no row, so the page's
Defaults leaves them where they are. The window's gear opens this page.

### General

*Enable the Combat Sequence* leads the tab unheaded (options-ui-§7); *Where it shows* holds the other two.

| Row | Key |
|---|---|
| Enable the Combat Sequence | `sequence.enabled` |
| Show the Combat Sequence (gray while the switch above is off) | `sequence.drawer.shown` |
| Combat Sequence location (Docked in the DPS HUD, In its own window; gray while the switch above is off) | `sequence.home` |

### Docked drawer

One subject, so no subsection heading.

| Row | Key |
|---|---|
| Show the filter chips | `sequence.drawer.chips` |
| Rows shown (3 to 20; 5 by default, R4-CT-07) | `sequence.drawer.rows` |

### Detached window

Subsections: *Rows* (the filter chips, Fill the window with rows, Rows shown) and *Lock, scale and
opacity*. *Rows shown* is drawn disabled while *Fill the window with rows* is on (`disabledIf`). The
window is standalone (owner feedback item 11): it has no attach, side, HUD-height or pin rows (schema
step 6). *Window scale* and *Window opacity* are multiplied by Master scale and Master opacity, and
their tooltips end by saying so; *Lock this window*'s names *Lock frame*, on the General page > Master
controls, which locks it too.

| Row | Key |
|---|---|
| Show the filter chips | `sequence.window.chips` |
| Fill the window with rows | `sequence.window.fill` |
| Rows shown (3 to 40) | `sequence.window.rows` |
| Lock this window | `sequence.window.locked` |
| Window scale | `sequence.window.scale` |
| Window opacity | `sequence.window.alpha` |
| Minimized | `sequence.window.folded` (skipRender: the window's minimize mark is its control, MIN-CT) |

### Order and display

Subsections: *Order* (the sort and the throttle), *Size*, *Columns* (Time format and the two column switches)
and *Color-blind safety* (Tint rows, moved in from the retired *Colors* tab; the one-row subsection
stays because its heading says why the row exists). *New row interval (ms)* is drawn disabled while *Show new rows* is Instant. The throttle delays only what the drawer and
the window show; every event is still captured and saved. *Font size* runs 8 to 16 points (10, the body
text's own) and widens the fixed columns and the icon with it; *Row height (px)* runs 12 to 28 (14), and
the drawer, the window and the Results Combat Sequence section all take their heights from it.

| Row | Key |
|---|---|
| Sort order (Newest first, Oldest first) | `sequence.view.sort` |
| Show new rows (Instant, One row at a time, In batches) | `sequence.view.throttle` |
| New row interval (ms) | `sequence.view.throttleMs` |
| Font size | `sequence.view.fontSize` |
| Row height (px) | `sequence.view.rowHeight` |
| Time format (From the pull, Clock time) | `sequence.view.timeFormat` |
| Show the Info column | `sequence.view.columns.info` |
| Show the Spell column | `sequence.view.columns.spell` |
| Tint rows | `sequence.view.washes` |

*Tint rows*, unticked, turns the row washes off; every event still differs by its tag. *School colors* went with
the schools (CSEQ-1, schema step 8). The who colors (*Your color*, *Hostile target color*, *Friendly
target color* and their switches) drew nothing once the Source and Target columns went (owner feedback
item 3), and the owner removed them (2026-11-26, SM-CT-LG27): schema step 12 drops the stored
`sequence.colors`, and the skin tokens `ct.log.hostile` and `ct.log.friendly` went with them.

### What to show

One subject, so no subsection heading. The live views' filter: the drawer and the window. These rows are the defaults of each view's chips
(Casts, Pet, Buffs, Debuffs: the window's under its status line, the drawer's under its
heading while *Show the filter chips* is on: the chips are off by default, and the eye shows them). Each view seeds its chips from them when it is built, when the Combat Sequence is opened or
moved, at each fight's start and at a write here; a click on a chip turns it in that view alone, for the
session, and is never stored. What is saved is the Storage tab's, apart from it. A buff or debuff row
covers both ends: the gain (BUFF+, DEBUFF+) and the fade (BUFF-, DEBUFF-). The *Hits taken*, *Heals
taken*, *Buffs on your target* and *Least amount shown* rows went with the hit and heal rows (CSEQ-1,
schema step 8).

| Row | Key |
|---|---|
| Your casts | `sequence.show.casts` |
| Your pet's casts | `sequence.show.petCasts` |
| Buffs on you | `sequence.show.playerBuffs` |
| Debuffs on you | `sequence.show.playerDebuffs` |
| Your debuffs on your target | `sequence.show.targetDebuffs` |
| Your death | `sequence.show.deaths` |
| Auto attacks | `sequence.show.autoAttacks` |

### Storage

*Save a sequence with each fight* leads the tab unheaded; *Limits* holds the two bounds and *Saved* the
categories. *Save a sequence with each fight* is gray while the Combat Sequence is off, and what it
saves (*Maximum lines per fight* and the six categories) while either switch is off; *Maximum saved
sequences* stays live, since it also bounds what is already saved. Each fight freezes these at its start, so a change takes hold from the next fight. *Maximum saved
sequences* is the store's own bound instead (modules/Retention.lua): each purge run (login, daily,
`/ct purge`) strips the saved sequence from every stored fight but the newest that many carrying one.

| Row | Key |
|---|---|
| Save a sequence with each fight | `sequence.store.enabled` |
| Maximum lines per fight (100 to 1000) | `sequence.store.lines` |
| Maximum saved sequences (0 = no limit) (0 to 500) | `sequence.store.fights` |
| Your casts | `sequence.store.categories.casts` |
| Your pet's casts | `sequence.store.categories.petCasts` |
| Buffs on you | `sequence.store.categories.playerBuffs` |
| Debuffs on you | `sequence.store.categories.playerDebuffs` |
| Your debuffs on your target | `sequence.store.categories.targetDebuffs` |
| Your death | `sequence.store.categories.deaths` |

### Results window

Two subgroups: *Combat Sequence section* and *Chips each fight opens on*.

| Row | Key |
|---|---|
| Open the Timeline on clicking a cast | `sequence.results.jumpToCast` |
| Casts | `sequence.results.chips.casts` |
| Pet | `sequence.results.chips.pet` |
| Buffs | `sequence.results.chips.buffs` |
| Debuffs | `sequence.results.chips.debuffs` |

## History

Tabs: *Recording filters*, *History*, *Results window*, *Usage*, *Training dummies*, *New-best toast* (settings/History.lua,
`NS.HISTORY_TAB_ORDER`; the History tab's internal key stays `retention`). The History tab also shows
the stored count and its estimated size, and carries *Purge history…*. The page's Defaults also
empties your training dummies and the account-wide hidden items and hidden buffs, and its tooltip names
all three; stored fights are not touched.

### Recording filters

| Row | Key |
|---|---|
| Minimum fight length (seconds) | `history.minLength` |
| Bosses only | `history.bossesOnly` |
| Raids | `history.content.raid` |
| Dungeons | `history.content.dungeon` |
| Mythic+ dungeons | `history.content.mplus` |
| Delves | `history.content.delve` |
| Battlegrounds | `history.content.bg` |
| Arenas | `history.content.arena` |
| Open world | `history.content.world` |
| Training dummies | `history.content.dummy` |
| Scenarios | `history.content.scenario` |

### History (tab)

| Row | Key |
|---|---|
| Keep history for (days, 0 = forever) | `history.days` |
| Never purge a fight that holds a best | `history.keepBests` |
| Maximum stored fights (0 = no limit) | `history.maxFights` |

While *Never purge a fight that holds a best* is on, *Maximum stored fights* counts only the fights that hold no
best (the owner's ruling of 2026-12-30, CT-02): the bests stay beside them. With it off, every fight counts.

### Results window

Subsections: *Size* (Window scale, Row height), *Behavior* (Close when combat starts, and Include
talents link when sharing, whose one-row *Sharing* subsection merged in at the settings rework of
2026-12-09) and *Ability timeline*. *Window scale*'s tooltip ends "Multiplied by Master scale on the
General page > Master controls." The Combat Sequence page's last tab, also named *Results window*, sets
the same window's Combat Sequence section.

| Row | Key |
|---|---|
| Window scale | `results.scale` |
| Row height (px) | `results.rowHeight` |
| Close when combat starts | `results.closeInCombat` |
| Include talents link when sharing | `results.shareTalents` |
| Casts in By ability | `results.timelineMarks` |

Under its own *Ability timeline* heading, a dropdown: *Ability icons* (`icon`, the default) or *Tick
lines* (`tick`). The timeline's *Icons* and *Ticks* words on its *By ability* heading line write the
same key, and an open timeline redraws with its zoom and pan kept.

### Usage

| Row | Key |
|---|---|
| Hidden items | `global.usage.hidden` (drawn as a list with add and remove, not a text box) |
| Hidden buffs | `global.usage.hiddenSpells` (drawn as a spell list with add and remove, under the items; CombatTrail #13) |

### Training dummies

On both clients (race plan Task A2). A blurb, *Add your target* (captures the target and counts it as
a single-target dummy), the library's ID list over the player's own dummies (a creature ID or a
captured name; the X takes one off), one checkbox per built-in (clear it to switch the built-in off;
none on WoW Forever, whose seed is empty), then *Reset list* last.

| Row | Key |
|---|---|
| Your training dummies | `dummies.custom` (skipRender: drawn as the tab's body, not a text box) |

### New-best toast

On both clients (race plan Task C2, ruling X19: the section sits on a page both clients have, with only
the races row Retail's). The rows, then *Test toast* last (a sample toast run as a real one, its title line led by *TEST*; drag it to
place it while it shows, and *Reset position*, on the General page > Master controls, puts it back). Duration and sound
are read as each toast shows; the scale re-anchors a shown toast. A race or fight toggle switched off takes
that kind's toasts down, waiting or shown, and leaves the other kind's. A new profile toasts a race's
new best and not a fight's: *Toast a fight's new best* starts off.

| Row | Key |
|---|---|
| Toast a race's new best (Retail only) | `toast.races` |
| Toast a fight's new best | `toast.fights` |
| Play a sound | `toast.sound` |
| Sound (gray while *Play a sound* is off) | `toast.soundKey` |
| Toast duration (seconds) | `toast.duration` |
| Toast scale (shown in percent; stored as a number, 1 = 100%) | `toast.scale` |

## Race mode

Retail only (race plan Task B3). Tabs: *General*, *End of the race*, *Callout*, *Scoring rules*,
*Race window* (settings/Race.lua, `NS.RACE_TABS` for the page's own four, keys `race`, `finish`, `late`
and `window`; *Callout* is LibKa0s-Callout-1.0's settings section as one tab, callout plan rows C5 and
C11). The settings rework of 2026-12-09 split the old *Race* tab so each row sits with its subject: the
first tab is *General* (options-ui-§13), the countdown and the buzzer got *End of the race*, the scoring
rules joined the late-cast list on *Scoring rules* (the old *Late-cast ignore list* tab), and the race
clock went to *Race window*. The General tab opens on the page's one note on where Race mode came
from, then the switch; the race clock's two colored clocks and the window's look are the DPS HUD page's
appearance blocks (spec §8), and its lock is General's *Lock frame*. The training dummies are the History
page's, and the New-best toast's section is History's too (ruling X19). The countdown rows carry no
reaction of their own: modules/Countdown.lua re-arms the race's call-out off their SETTINGS_CHANGED;
the buzzer row is read when the buzzer goes (Countdown.Buzzer). They decide when the call-out speaks
for the race; the call-out's own look and voice are its own tab (below).

### General

| Row | Key |
|---|---|
| Enable Race mode | `race.enabled` |
| Default race length | `race.defaultLength` |
| Arm on a training dummy | `race.autoArm` |
| Show the Race window near a dummy | `race.autoShow` |
| Show the DPS HUD near a dummy | `race.autoShowHud` |

*Enable Race mode* leads the tab unheaded (options-ui-§7); then *Starting a race* (the default length, and
*Arm on a training dummy*, since arming starts a race) and *Near a training dummy*. *Show the Race window near a
dummy* (on) opens the Race window while a dummy is the target or has its nameplate up, outside
instances; a Race window the player opens during that dummy session closes with it too, and one the
player closes stays closed until the next session. *Show the DPS HUD near a dummy* (on) does
the same: the Race window never shows without the DPS HUD (race window redesign plan W29), so either
row on opens both near a dummy, the DPS HUD as an auto open that fades after a fight by its own rules
and takes the Race window with it, both opening again at the dummy session's next ask. Both close with
the session unless a fight is on the HUD or the player opened or pinned it, and once the player closes
either, both stay closed until the next dummy session. Neither row depends on the other. *Arm on a training dummy*
(off) arms a race on targeting one out of combat. A new default length forgets the length last armed
(`Race.ForgetLength`); the switch and the three dummy rows re-sync auto-show's and auto-arm's events
(`AutoArm.Sync`), and the switch going off cancels a race still armed (one running runs on), as does a
profile switch, copy or reset that lands on Race mode off (the page's `SETTINGS_CHANGED` receiver, path
`profile`).

### End of the race

| Row | Key |
|---|---|
| Center-screen countdown | `race.centerCountdown` |
| Center countdown from (seconds) (gray while the row above is off) | `race.finalCountdown` |
| Say STOP at the end | `race.buzzer` |
| Combat hint delay (seconds) | `race.hintDelay` |

Under the headings *Countdown* and *At the buzzer*. *Center countdown from* takes 3 to 20 seconds
(`Countdown.MIN` and `MAX`; 20 is the call-out's longest countdown); numbers above the call-out's
*Speak numbers from* are shown, not said. The call-out strip's close says where to turn the countdown
back on: "Race mode > End of the race > Countdown".

### Callout

The call-out's own settings: LibKa0s-Callout-1.0's settings section as one tab (the library's
docs/api/Callout, version 9.1.1.9, The one tab), drawn by `NS.Callout:SettingsTab({ options = NS.Helpers,
key = "callout", prefix = "callout." })` as one host tab on the host's write route, labeled in the
library's own word, *Callout*. Its render calls the instance's `BuildSettings(ctx, { options, layout =
"side", prefix })`, which draws through this addon's Options instance: every control is the panel's
own dropdown, slider, checkbox, color swatch or side-tab list (`O.SideTabs`, OptionsNav minor 7), in
the skin and under the combat lock, read by the descriptor's `get` and written by its `set`, so
through `NS.SetByPath`. The rows it draws are the instance's `SchemaRows("callout.", { texts = false
})`, which settings/Race.lua registers as this page's rows: so the page's Defaults, the global reset
and `/ct get|set|list|reset` reach every one. Registered, each is skipRender (the section draws its own
copy by the same path) and grouped under the one tab's key, `callout`, so the tab takes the group's
place in the strip.

Top to bottom: a **Preview** heading (no sample line under it since LibKa0s v1.102.0, CalloutSettings
minor 5: the real call-out is where the look shows), *Test countdown* (5 to GO! on the real call-out) and *Play*, *Text to play* (the
stock words, led by *Countdown 10 to 1*, which counts the real call-out down from 10 with no finish),
*Unlock to move* (the drag strip, `?` · settings · close: its close locks the call-out and turns *Center-screen countdown* off with one chat line saying where to turn it back on, and its gear opens this tab, core/CalloutSetup.lua; the drag writes `callout.point`) and *Reset position*. None of them
touches a race. Under it, the **side tabs**: a list on the left, *Look* and *Sound*, and the selected
one's rows on the right. Look is selected first; the pick is session state, never saved.

**No stock texts.** The call-out's words and their mutes are the addon's to control (owner,
2026-11-14): `texts = false` leaves their 46 rows out, so nothing draws them, the seam refuses
`callout.texts.*` and `callout.muted.*`, and the call-out says the library's stock words in its voice.

| Side tab | Row | Key |
|---|---|---|
| Look | Font | `callout.font` |
| Look | Size | `callout.size` |
| Look | Opacity, Tag line scale (each a percent, a line of their own after Size; from LibKa0s v1.142.0) | `callout.alpha`, `callout.tagScale` |
| Look | Outline (led by From skin; Thick outline by default) | `callout.outline` |
| Look | Use the skin's shadow (off by default; on, Shadow and its offsets are not read) | `callout.fontShadowFromSkin` |
| Look | Shadow | `callout.shadow` |
| Look | Shadow X offset, Shadow Y offset (disabled with no shadow) | `callout.shadowX`, `callout.shadowY` |
| Look | Animation | `callout.anim` |
| Look | Hold | `callout.hold` |
| Look | Fade-out duration (seconds, 0 = no fade; from LibKa0s v1.142.0) | `callout.fade` |
| Look (Glow) | Glow behind the text | `callout.glow` |
| Look (Glow) | Glow color, and its swatch | `callout.glowCustom`, `callout.glowColor` |
| Look (Glow) | Use class color | `callout.useClassColorGlow` |
| Look (Glow) | Use the skin's color | `callout.glowColorFromSkin` |
| Look (Glow) | Intensity (percent), Thickness (px) | `callout.glowIntensity`, `callout.glowThickness` |
| Look (Glow) | X offset, Y offset | `callout.glowX`, `callout.glowY` |
| Look (Colors) | one swatch per kind | `callout.colors.<kind>` (`number`, `info`, `go`, `stop`, `warn`, `error`) |
| Look (Colors) | Use the skin's color, beside Numbers (off by default; on, the skin's HUD text color; the swatch stays live) | `callout.numberColorFromSkin` |
| Sound | Voice (the eight packs, Game TTS, off; Arena announcer (John) first and the default) | `callout.voice` |
| Sound | Sound channel | `callout.channel` |
| Sound | Speak numbers from | `callout.speakFrom` |
| Sound | Text to speech voice, Speech rate, Speech volume (only with a client voice listed; disabled unless the voice is Game TTS) | `callout.ttsVoice`, `callout.ttsRate`, `callout.ttsVolume` |
| Preview | Text to play, Unlock to move (session only, never stored) | `callout.play`, `callout.unlocked` |

**The glow, as AuraMaster's.** Laid out in AuraMaster's two columns under Look's *Glow* heading. The
color follows AuraMaster's order: *Use class color* wins, then *Use the skin's color*, then the
*Glow color* swatch, else each word's own kind color. A fresh profile has *Glow color* ticked on a
black swatch, at 100%, 2 px and offset 1, 1, with *Use the skin's color* unticked: Combat Trail's own
glow defaults over the library's (the owner's settings of 2026-11-20, SD-CT-DEF; the unticked companion
is a documented deviation, `docs/ARCHITECTURE.md`). The rest of the look is the owner's own too, restored on
2026-11-23 (the same deviation row): *Font* reads Oxanium SemiBold, *Outline* *Thick outline*, *Use the
skin's shadow* and Numbers' *Use the skin's color* are unticked, and the meaning kinds (info, GO, STOP,
warn, error) draw Combat Trail's own colors. The *Font* list still leads with the skin's font, and
*Outline* with *From skin*. A profile that the retired step of 2026-11-20 had moved onto the skin takes
this look back once (`docs/schema.md`, Migrations, step 4).
Every Glow row but the toggle and the
class-color pair is disabled while the glow is off. A profile from before stored *Off*, *Soft* or
*Strong*; the 2 -> 3 migration turns it into these keys (`docs/schema.md`, Migrations), and as it
named no color or offset such a profile reads the black swatch at 1, 1.

### Scoring rules

*When a race is flagged* holds the two rules a new race freezes into its part; *Late-cast ignore list*
holds the list. Grace and the restart gap apply to new races: each race keeps the values it armed with.
The list applies to every saved race.

| Row | Key |
|---|---|
| Late-cast grace (seconds) | `race.grace` |
| Damage-restart gap (seconds) | `race.restartGap` |

Under the *Late-cast ignore list* heading (declared by the list's own skipRender row), a blurb, the library's spell ID list (an add box for a spell ID, a link or a name a race cast late; the
X takes one off; 8690 says it stands for every hearthstone), then *Reset list* (the six defaults).

| Row | Key |
|---|---|
| Late-cast ignore list | `race.lateIgnore` (skipRender: drawn as the tab's body, not a text box) |

### Race window

*Clock* holds the race clock; *Place* holds where the window stands. *Race clock* offers *Elapsed and
time left*, *Time left* and *Elapsed*; *Time left* (one large countdown, green to amber to red over the
race) is a new profile's, and a profile that saved the pair keeps it. How often the race clocks and the
rest redraw is the DPS HUD page's *HUD refresh interval*. The window's clock help tip says where the row
is: "Race clock, on Race mode > Race window > Clock, picks what shows here."

| Row | Key |
|---|---|
| Race clock | `race.clock` |
| Attach to the DPS HUD | `raceWindow.attached` |
| Side of the DPS HUD (gray while *Attach to the DPS HUD* is off) | `raceWindow.side` |
| Match the DPS HUD's height (gray while *Attach to the DPS HUD* is off) | `raceWindow.matchHud` |

Attached (on), the Race window stands flush against the DPS HUD on the side picked (right by default),
its top or left edge level with the HUD's, and moves with it; off, it stands where its title bar was
dragged to, and General's *Lock frame* holds it. *Match the DPS HUD's height* (on) applies on the left
or right: the Race window takes the HUD's height and follows each HUD resize (the grip, the docked Combat Sequence opened or closed, a
part or the footer shown or hidden), never shorter than the height its tallest screen
needs. Above or below the HUD, detached, or with the row off, it keeps its own height. Both windows
take the DPS HUD's scale, so equal heights line up.

Its size and fold have three hidden rows (skipRender; the window's resize grip and its minimize mark are their controls, and the tab's
Defaults and `/ct set` reach them like any row):

| Row | Key |
|---|---|
| Race window width (px) | `raceWindow.width` (skipRender: set by the grip; 260 to 600, default 260) |
| Race window height (px) | `raceWindow.height` (skipRender: set by the grip; 0 to 1000, default 0, the content height) |
| Minimized | `raceWindow.folded` (skipRender: set by the detached window's minimize mark, MIN-CT) |

The grip shows only while the frames are unlocked (the library hides it, and refuses its press, while
locked; a fold and expand keeps it hidden). Matched left or right of the HUD it drags the width
alone (the height is the HUD's); otherwise it drags both. It never goes below 260 wide or below the
height the content needs, and the screens' bodies stretch to fill what it gives them.

## Profiles

AceDBOptions' own table, drawn by AceConfigDialog into the library's panel (settings/Profiles.lua):
choose, create, copy, reset and delete profiles. See [`profiles.md`](profiles.md).

## Fixed by design

What a player sees or the addon decides, and cannot change, each with its reason (options-ui-§27). A row
goes back to the next settings review when its *Re-open when* comes true. Colors and textures the skin
values gate allows are listed there (`tests/run.lua`), not here.

| Element | Where | Fixed value | Why | Re-open when | Ruled |
|---|---|---|---|---|---|
| Lanes: Stack count and spell name size | `modules/LaneRender.lua:397` | 40% and 35% of the icon, at least 8 pt | They follow Icon size, so they always fit the icon. | A player asks for it. | 2026-12-31, `settings/2026-12-30` |
| Lanes: Gap between a lane and its label | `modules/LaneRender.lua:566` | 4 px beside, 2 px above or below | A small gap that reads the same at every size. | A player asks for it. | 2026-12-31, `settings/2026-12-30` |
| Lanes: Pet label dimmed with no pet out | `modules/LaneRender.lua:65` | half | It says the lane is waiting; a label you type is never dimmed. | A player asks for it. | 2026-12-31, `settings/2026-12-30` |
| Lanes: Most icons on one lane | `modules/LaneRender.lua:60` | 64 | A safety cap no real cast rate reaches. | A lane is seen losing icons before its far end. | 2026-12-31, `settings/2026-12-30` |
| DPS HUD: Smallest and largest width, and spell rows | `modules/Hud.lua:162` | 260 to 600 px, 3 to 15 rows | Below them the text no longer fits; the range of the rows and of the drag. | A player asks for it. | 2026-12-31, `settings/2026-12-30` |
| DPS HUD: Closing delay when the fight-over card is off, and after the mouse leaves | `modules/Hud.lua:167` | 2 s | Just long enough not to flicker. Fade after a fight is the setting. | A player asks for it. | 2026-12-31, `settings/2026-12-30` |
| DPS HUD: Clock drawn larger than its Font size | `modules/Hud_States.lua:82` | about 1.5 times | It follows the clock's own Font size. | A player asks for it. | 2026-12-31, `settings/2026-12-30` |
| DPS HUD: Share's size and column | `modules/Hud_Breakdown.lua:47` | 2 pt under the amount, 44 px | It follows the row's Font size. | A player asks for it. | 2026-12-31, `settings/2026-12-30` |
| DPS HUD: Gap between spell rows | `modules/Hud_Breakdown.lua:44` | 2 px | Row height is the setting that makes the list airy or tight. | A player asks for it. | 2026-12-31, `settings/2026-12-30` |
| DPS HUD: Pace line's width and the chart's icon size | `modules/Hud_Chart.lua:60` | 2 px, 12 px | The icons share one row above the columns, and that row's height is part of the chart's geometry. | A player asks for it. | 2026-12-31, `settings/2026-12-30` |
| DPS HUD: Room above the best on the chart | `modules/Hud_Chart.lua:55` | 15% | Room to see yourself pass your best. | A player asks for it. | 2026-12-31, `settings/2026-12-30` |
| DPS HUD: Pace bar's height | `modules/Hud_Chart.lua:64` | 8 px | One thin bar, the same on the HUD at every width. | A player asks for it. | 2026-12-31, `settings/2026-12-30` |
| DPS HUD: Title bar | `modules/Hud.lua:172` | always shown | Ruled 2026-12-14 (D3): every window keeps its title bar. | The ruling changes. | 2026-12-31, `settings/2026-12-30` |
| Fight: How long a fight survives Feign Death or Vanish | `core/Constants.lua:69` | 4 s, then 2 s of quiet | It decides what one fight is, and records must agree on that. | Fights are seen split or merged in play. | 2026-12-31, `settings/2026-12-30` |
| Fight: Casts counted before the pull | `modules/Casts.lua:41` | 10 s | Part of what a stored fight holds, so every fight must be alike. | A player asks for it. | 2026-12-31, `settings/2026-12-30` |
| Fight: What counts as a long cooldown in the timeline and the Combat Sequence | `modules/Casts.lua:43` | 29 s | The order and the tint of saved fights stay the same for everyone. The lanes and the chart have their own setting. | A player asks why the two differ. | 2026-12-31, `settings/2026-12-30` |
| Fight: Targets kept per fight, note length | `modules/Recorder.lua:64` | 10, 200 characters | Keeps the saved history small. | A player asks for it. | 2026-12-31, `settings/2026-12-30` |
| Combat Sequence: Lines held in memory | `core/Constants.lua:80` | 2000 | A memory cap well past the 1000 lines a fight can save. | A player asks for it. | 2026-12-31, `settings/2026-12-30` |
| Results window: Smallest size and detail width | `modules/Results.lua:50` | 360 px high, detail 440 px | Below them columns and cards overlap. The grip sets the size. | A player asks for it. | 2026-12-31, `settings/2026-12-30` |
| Results window: Opacity | `modules/Results.lua:853` | Master opacity only | A reading window you open and close, never left over the game. | A player asks for it. | 2026-12-31, `settings/2026-12-30` |
| Results window: Columns and their order | `modules/Results_Fights.lua:891` | fixed | The columns are what the filters and Insights work on. | A player asks to hide or move a column. | 2026-12-31, `settings/2026-12-30` |
| Results window: Rows a wheel notch moves | `modules/Results_Table.lua:37` | 3 | The game's own habit. | A player asks for it. | 2026-12-31, `settings/2026-12-30` |
| Results window: Zoom steps and pan of the timeline | `modules/Results_TimelineData.lua:62` | 1 to 8 times, a quarter at a time | Buttons over one picture; the zoom is chosen each time. | A player asks for it. | 2026-12-31, `settings/2026-12-30` |
| Results window: Green and red limits of an Insights share | `modules/Results_Insights.lua:259` | 90% and 70% | One yardstick, so two players' windows read alike. | A player asks for it. | 2026-12-31, `settings/2026-12-30` |
| Results window: Fights before Insights rates consistency | `modules/Results_InsightsData.lua:61` | 3 | Fewer fights say nothing about consistency. | A player asks for it. | 2026-12-31, `settings/2026-12-30` |
| Share to chat: What a shared line says | `modules/Share.lua:38` | target, length, DPS, spec, item level, top 2 spells | The line must fit one chat message, and more spells rarely do. | A player asks for other parts. | 2026-12-31, `settings/2026-12-30` |
| New-best toast: Its size and what it says | `modules/BestToast.lua:73` | 355 px of text | Toast scale is the setting; the text needs the width. | A player asks for it. | 2026-12-31, `settings/2026-12-30` |
| Race mode: Races listed under Top races | `modules/RaceWindow_Board.lua:73` | 3 | The window shares the HUD's height; the full list is in the Results window. | A player asks for it. | 2026-12-31, `settings/2026-12-30` |
| Race mode: Sections of the Race window | `modules/RaceWindow_Board.lua:57` | all shown | The window is short, and each state shows only what it needs. | A player asks to hide a section. | 2026-12-31, `settings/2026-12-30` |
| Race mode: Scale and opacity of the Race window | `modules/RaceWindow.lua:257` | the DPS HUD's | The two windows stand together and always match. | A player asks for a detached Race window of another size. | 2026-12-31, `settings/2026-12-30` |
| Race mode: Clock color through a race | `modules/RaceWindow_Board.lua:79` | green for half, red for the last 10 s | A signal, and its three colors are the skin's. | A player asks for it. | 2026-12-31, `settings/2026-12-30` |
| Race mode: Race lengths offered | `modules/Race.lua:81` | 0:30 to 5:00, or 10 to 900 s typed | Each length has its own best list, so a short set keeps them full. | A player asks for it. | 2026-12-31, `settings/2026-12-30` |
| Race mode: How long the windows stay after the last dummy | `modules/AutoArm.lua:64` | 3 s | Just long enough not to flicker as you walk between dummies. | A player asks for it. | 2026-12-31, `settings/2026-12-30` |
| History: When old fights are removed | `modules/Retention.lua:38` | at login and once a day | Housekeeping; /ct purge does it now. | A player asks for it. | 2026-12-31, `settings/2026-12-30` |
| First run: When the skin picker opens | `core/CombatTrail.lua:38` | 2 s after login, once | After the login rush, and never again. | A player asks for it. | 2026-12-31, `settings/2026-12-30` |
