local _, NS = ...
-- locales/enUS_Lanes.lua — the Lanes page's strings (localization-§6): a topic file of the canonical
-- locale. It fills locales/enUS.lua's NS.L and nothing else: no table of its own, no metatable.

local L = NS.L

-- The Lanes page (settings/Lanes.lua): its tabs, rows, acts and the `lane` verb
L["Size and position"] = "Size and position"
L["Icons"] = "Icons"
L["Display"] = "Display"
L["Background and border"] = "Background and border"
L["Ticks and labels"] = "Ticks and labels"
L["Visibility"] = "Visibility"
L["Ignored spells"] = "Ignored spells"
L["Newest at the right, moving left"] = "Newest at the right, moving left"
L["Newest at the left, moving right"] = "Newest at the left, moving right"
L["Newest at the bottom, moving up"] = "Newest at the bottom, moving up"
L["Newest at the top, moving down"] = "Newest at the top, moving down"
L["Free"] = "Free"
L["Docked to the other lane"] = "Docked to the other lane"
L["Unit frame"] = "Unit frame"
L["Top left"] = "Top left"
L["Top"] = "Top"
L["Top right"] = "Top right"
L["Left"] = "Left"
L["Center"] = "Center"
L["Right"] = "Right"
L["Bottom left"] = "Bottom left"
L["Bottom"] = "Bottom"
L["Bottom right"] = "Bottom right"
L["Every 1.5 seconds"] = "Every 1.5 seconds"
L["Your global cooldown, with haste"] = "Your global cooldown, with haste"
L["Every second"] = "Every second"
L["Always"] = "Always"
L["Only in combat"] = "Only in combat"
L["In combat or with a target"] = "In combat or with a target"
L["Never"] = "Never"
L["Background"] = "Background"
L["Low"] = "Low"
L["Medium"] = "Medium"
L["High"] = "High"
L["Match host"] = "Match host"
L["Open world"] = "Open world"
L["Dungeons"] = "Dungeons"
L["Raids"] = "Raids"
L["Delves"] = "Delves"
L["Battlegrounds"] = "Battlegrounds"
L["Arenas"] = "Arenas"
L["Lane"] = "Lane"
L["Enable this lane"] = "Enable this lane"
L["Turn this lane on. While it is off, it draws nothing and listens for no casts. Default: on."] =
    "Turn this lane on. While it is off, it draws nothing and listens for no casts. Default: on."
L["Size"] = "Size"
L["Growth direction"] = "Growth direction"
L["Which edge new casts appear at, and which way they move from it. Default: Newest at the right, moving left."] =
    "Which edge new casts appear at, and which way they move from it. Default: Newest at the right, moving left."
L["Lane scale"] = "Lane scale"
L["Scales the whole lane: its icons, ticks and label. Default: 100%. Multiplied by Master scale on the General page > Master controls."] =
    "Scales the whole lane: its icons, ticks and label. Default: 100%. Multiplied by Master scale on the General page > Master controls."
L["Lane length (px)"] = "Lane length (px)"
L["Length of the lane, in pixels, from the now edge to the far end. Default: 480 px."] =
    "Length of the lane, in pixels, from the now edge to the far end. Default: 480 px."
L["Seconds shown"] = "Seconds shown"
L["How many seconds a cast takes to cross the lane. Default: 12 seconds."] =
    "How many seconds a cast takes to cross the lane. Default: 12 seconds."
L["Icon size (px)"] = "Icon size (px)"
L["Size of each cast's icon, in pixels. The lane is this thick. Default: 28 px."] =
    "Size of each cast's icon, in pixels. The lane is this thick. Default: 28 px."
L["Size of each cast's icon, in pixels. The lane is this thick. Default: 24 px."] =
    "Size of each cast's icon, in pixels. The lane is this thick. Default: 24 px."
L["Icon spacing (px)"] = "Icon spacing (px)"
L["Smallest gap between two icons, in pixels. A fast burst of casts pushes older icons along to keep it. Default: 0 px."] =
    "Smallest gap between two icons, in pixels. A fast burst of casts pushes older icons along to keep it. Default: 0 px."
L["Position"] = "Position"
L["Anchor"] = "Anchor"
L["What the lane follows. Free: nothing, it stays where you put it. Docked to the other lane: that lane. Unit frame: your frame, or your pet's for the Pet lane, from ElvUI, Shadowed Unit Frames, Cell, PitBull, UnhaltedUnitFrames or the game. Default: Free."] =
    "What the lane follows. Free: nothing, it stays where you put it. Docked to the other lane: that lane. Unit frame: your frame, or your pet's for the Pet lane, from ElvUI, Shadowed Unit Frames, Cell, PitBull, UnhaltedUnitFrames or the game. Default: Free."
L["What the lane follows. Free: nothing, it stays where you put it. Docked to the other lane: that lane. Unit frame: your frame, or your pet's for the Pet lane, from ElvUI, Shadowed Unit Frames, Cell, PitBull, UnhaltedUnitFrames or the game. Default: Docked to the other lane."] =
    "What the lane follows. Free: nothing, it stays where you put it. Docked to the other lane: that lane. Unit frame: your frame, or your pet's for the Pet lane, from ElvUI, Shadowed Unit Frames, Cell, PitBull, UnhaltedUnitFrames or the game. Default: Docked to the other lane."
L["Frame by name"] = "Frame by name"
L["The name of any frame to follow instead of the one found for you. Empty finds it for you. Default: empty. Needs Anchor: Unit frame."] =
    "The name of any frame to follow instead of the one found for you. Empty finds it for you. Default: empty. Needs Anchor: Unit frame."
L["Anchor point"] = "Anchor point"
L["The point of the lane pinned to what it follows, or to the screen when it is Free. Default: Center."] =
    "The point of the lane pinned to what it follows, or to the screen when it is Free. Default: Center."
L["The point of the lane pinned to what it follows, or to the screen when it is Free. Default: Top."] =
    "The point of the lane pinned to what it follows, or to the screen when it is Free. Default: Top."
L["Relative point"] = "Relative point"
L["The point the lane is pinned to: on the screen, the other lane or the unit frame. Default: Center."] =
    "The point the lane is pinned to: on the screen, the other lane or the unit frame. Default: Center."
L["The point the lane is pinned to: on the screen, the other lane or the unit frame. Default: Bottom."] =
    "The point the lane is pinned to: on the screen, the other lane or the unit frame. Default: Bottom."
L["Spacing (px)"] = "Spacing (px)"
L["Gap between the lane and what it follows, in pixels. Default: 4 px. Needs Anchor other than Free."] =
    "Gap between the lane and what it follows, in pixels. Default: 4 px. Needs Anchor other than Free."
L["Horizontal offset of the lane's own place, in pixels. A docked lane, or one on its unit frame, uses it when what it follows is missing."] =
    "Horizontal offset of the lane's own place, in pixels. A docked lane, or one on its unit frame, uses it when what it follows is missing."
L["Vertical offset of the lane's own place, in pixels. A docked lane, or one on its unit frame, uses it when what it follows is missing."] =
    "Vertical offset of the lane's own place, in pixels. A docked lane, or one on its unit frame, uses it when what it follows is missing."
L["Layer"] = "Layer"
L["Frame strata"] = "Frame strata"
L["Match host draws the lane on its unit frame's strata, and is offered while the lane is on one."] =
    "Match host draws the lane on its unit frame's strata, and is offered while the lane is on one."
L["Default: Low."] = "Default: Low."
L["Default: Medium."] = "Default: Medium."
L["Default: on."] = "Default: on."
L["Frame level"] = "Frame level"
L["Raises the lane above other frames on the same strata. Two lanes that overlap at the same level mix their icons, so give one a higher level. Default: 0."] =
    "Raises the lane above other frames on the same strata. Two lanes that overlap at the same level mix their icons, so give one a higher level. Default: 0."
L["Flat"] = "Flat"
L["Icon zoom"] = "Icon zoom"
L["How much of each icon's edge is cropped away. Default: 8%."] =
    "How much of each icon's edge is cropped away. Default: 8%."
L["Fade portion"] = "Fade portion"
L["How much of the lane, at its far end, icons fade out over. 0% never fades. Default: 20%."] =
    "How much of the lane, at its far end, icons fade out over. 0% never fades. Default: 20%."
L["Mark interrupted casts"] = "Mark interrupted casts"
L["Draw a red X on a cast that was interrupted or canceled after it started. Default: on."] =
    "Draw a red X on a cast that was interrupted or canceled after it started. Default: on."
L["Stack repeated casts"] = "Stack repeated casts"
L["Fold a repeat of the newest spell into its icon, with a count, instead of adding an icon. Default: off."] =
    "Fold a repeat of the newest spell into its icon, with a count, instead of adding an icon. Default: off."
L["Show spell tooltip"] = "Show spell tooltip"
L["Show the spell's tooltip while the mouse is over its icon. Off, the icons let the mouse through. Default: on."] =
    "Show the spell's tooltip while the mouse is over its icon. Off, the icons let the mouse through. Default: on."
L["Show spell name"] = "Show spell name"
L["Write each spell's name under its icon. Default: off."] = "Write each spell's name under its icon. Default: off."
L["Border"] = "Border"
L["The texture each icon's border is drawn with. Flat is a plain line."] =
    "The texture each icon's border is drawn with. Flat is a plain line."
L["Glow"] = "Glow"
L["Glow long cooldowns"] = "Glow long cooldowns"
L["Ring the icon of a spell with a long cooldown, by its base cooldown. Default: on."] =
    "Ring the icon of a spell with a long cooldown, by its base cooldown. Default: on."
L["Long cooldown threshold (seconds)"] = "Long cooldown threshold (seconds)"
L["Glow thickness (px)"] = "Glow thickness (px)"
L["Thickness of the glow around an icon, in pixels. Default: 2 px. Needs Glow long cooldowns."] =
    "Thickness of the glow around an icon, in pixels. Default: 2 px. Needs Glow long cooldowns."
L["A spell glows when its base cooldown reaches this. Default: 29 seconds. Needs Glow long cooldowns."] =
    "A spell glows when its base cooldown reaches this. Default: 29 seconds. Needs Glow long cooldowns."
L["Glow color"] = "Glow color"
L["Draw the glow in the skin's own color. Glow color is not read while this is on, and Use class color comes first. Default: on."] =
    "Draw the glow in the skin's own color. Glow color is not read while this is on, and Use class color comes first. Default: on."
L["Show background"] = "Show background"
L["Fill the lane behind its icons. Default: on."] = "Fill the lane behind its icons. Default: on."
L["Background texture"] = "Background texture"
L["The texture the background is drawn with, tinted by its color. Flat is a plain fill. Default: Flat. Needs Show background on and Use the skin's texture off."] =
    "The texture the background is drawn with, tinted by its color. Flat is a plain fill. Default: Flat. Needs Show background on and Use the skin's texture off."
L["Use the skin's texture"] = "Use the skin's texture"
L["Draw the background in the skin's bar texture. Default: off. Needs Show background."] =
    "Draw the background in the skin's bar texture. Default: off. Needs Show background."
L["Draw the background in the skin's own color. Background color is not read while this is on, and Use class color comes first. Default: on."] =
    "Draw the background in the skin's own color. Background color is not read while this is on, and Use class color comes first. Default: on."
L["Background color"] = "Background color"
L["Padding (px)"] = "Padding (px)"
L["Gap between the lane's edge and its icons, in pixels. Default: 0 px."] =
    "Gap between the lane's edge and its icons, in pixels. Default: 0 px."
L["The texture the lane's border is drawn with. Flat is a plain line."] =
    "The texture the lane's border is drawn with. Flat is a plain line."
L["Ticks"] = "Ticks"
L["Show GCD ticks"] = "Show GCD ticks"
L["Draw a thin line across the lane for each global cooldown gone by. Default: on."] =
    "Draw a thin line across the lane for each global cooldown gone by. Default: on."
L["Tick spacing"] = "Tick spacing"
L["How far apart the ticks are. Your global cooldown, with haste, is read out of combat. Default: Every 1.5 seconds. Needs Show GCD ticks."] =
    "How far apart the ticks are. Your global cooldown, with haste, is read out of combat. Default: Every 1.5 seconds. Needs Show GCD ticks."
L["Tick width (px)"] = "Tick width (px)"
L["Width of each tick, in pixels. Default: 1 px. Needs Show GCD ticks."] =
    "Width of each tick, in pixels. Default: 1 px. Needs Show GCD ticks."
L["Tick color"] = "Tick color"
L["Now line"] = "Now line"
L["Show now line"] = "Show now line"
L["Now line width (px)"] = "Now line width (px)"
L["Width of the now line, in pixels. Default: 2 px. Needs Show now line."] =
    "Width of the now line, in pixels. Default: 2 px. Needs Show now line."
L["Draw a line at the edge where each cast appears. Default: on."] =
    "Draw a line at the edge where each cast appears. Default: on."
L["Now line color"] = "Now line color"
L["Label"] = "Label"
L["Show label"] = "Show label"
L["Write the lane's name beside it. Default: on."] = "Write the lane's name beside it. Default: on."
L["Label position"] = "Label position"
L["Which side of the lane the label sits on. Default: Left. Needs Show label."] =
    "Which side of the lane the label sits on. Default: Left. Needs Show label."
L["Label text"] = "Label text"
L["The label's words. Empty shows your pet's name, or Pet with no pet out. Default: empty. Needs Show label."] =
    "The label's words. Empty shows your pet's name, or Pet with no pet out. Default: empty. Needs Show label."
L["The label's words. Empty shows You. Default: You. Needs Show label."] =
    "The label's words. Empty shows You. Default: You. Needs Show label."
L["Label font"] = "Label font"
L["The face the label is drawn in. Empty uses the skin's font."] =
    "The face the label is drawn in. Empty uses the skin's font."
L["When"] = "When"
L["Show the lane"] = "Show the lane"
L["When the lane shows. In combat or with a target also shows it while you have something targeted. Default: Always."] =
    "When the lane shows. In combat or with a target also shows it while you have something targeted. Default: Always."
L["Hide after combat (seconds)"] = "Hide after combat (seconds)"
L["How long the lane stays after combat ends, in seconds. Default: 5 seconds. Needs Show the lane: Only in combat, or In combat or with a target."] =
    "How long the lane stays after combat ends, in seconds. Default: 5 seconds. Needs Show the lane: Only in combat, or In combat or with a target."
L["Opacity in combat"] = "Opacity in combat"
L["Opacity of the whole lane while you are in combat. Default: 100%. Multiplied by Master opacity on the General page > Master controls."] =
    "Opacity of the whole lane while you are in combat. Default: 100%. Multiplied by Master opacity on the General page > Master controls."
L["Opacity out of combat"] = "Opacity out of combat"
L["Opacity of the whole lane out of combat. Default: 100%. Multiplied by Master opacity on the General page > Master controls."] =
    "Opacity of the whole lane out of combat. Default: 100%. Multiplied by Master opacity on the General page > Master controls."
L["Where"] = "Where"
L["Show the lane in the open world. Off, it hides there whatever Show the lane says. Default: on."] =
    "Show the lane in the open world. Off, it hides there whatever Show the lane says. Default: on."
L["Show the lane in dungeons. Off, it hides there whatever Show the lane says. Default: on."] =
    "Show the lane in dungeons. Off, it hides there whatever Show the lane says. Default: on."
L["Show the lane in delves. Off, it hides there whatever Show the lane says. Default: on."] =
    "Show the lane in delves. Off, it hides there whatever Show the lane says. Default: on."
L["Show the lane in raids. Off, it hides there whatever Show the lane says. Default: on."] =
    "Show the lane in raids. Off, it hides there whatever Show the lane says. Default: on."
L["Show the lane in battlegrounds. Off, it hides there whatever Show the lane says. Default: on."] =
    "Show the lane in battlegrounds. Off, it hides there whatever Show the lane says. Default: on."
L["Show the lane in arenas. Off, it hides there whatever Show the lane says. Default: on."] =
    "Show the lane in arenas. Off, it hides there whatever Show the lane says. Default: on."
L["Hide when"] = "Hide when"
L["Hide while mounted"] = "Hide while mounted"
L["Hide the lane while you are on a mount. Default: on."] = "Hide the lane while you are on a mount. Default: on."
L["Hide in a vehicle"] = "Hide in a vehicle"
L["Hide the lane while you are in a vehicle. Default: on."] = "Hide the lane while you are in a vehicle. Default: on."
L["Hide in a pet battle"] = "Hide in a pet battle"
L["Hide the lane during a pet battle. Default: on."] = "Hide the lane during a pet battle. Default: on."
L["Hide while resting"] = "Hide while resting"
L["Hide the lane while you rest in a city or an inn. Default: off."] =
    "Hide the lane while you rest in a city or an inn. Default: off."
L["The %s now looks like the %s."] = "The %s now looks like the %s."
L["The %s is back to its defaults."] = "The %s is back to its defaults."
L["Reset the %s to its defaults? Every setting on its tabs goes back, and so does its ignore list. The other lane is not affected."] =
    "Reset the %s to its defaults? Every setting on its tabs goes back, and so does its ignore list. The other lane is not affected."
L["The %s is switched off. Enable it to see the preview."] =
    "The %s is switched off. Enable it to see the preview."
L["The %s is hidden by its Visibility tab right now. Untick Lock the lanes to see it."] =
    "The %s is hidden by its Visibility tab right now. Untick Lock the lanes to see it."
L["Usage: /ct lane player|pet on|off"] = "Usage: /ct lane player|pet on|off"
L["The %s is on."] = "The %s is on."
L["The %s is off."] = "The %s is off."
L["Both lanes"] = "Both lanes"
L["Copy settings from %s"] = "Copy settings from %s"
L["Give this lane every setting of the other lane, except where it sits, its label text, its switch and its ignore list. A linked Pet lane is unlinked."] =
    "Give this lane every setting of the other lane, except where it sits, its label text, its switch and its ignore list. A linked Pet lane is unlinked."
L["Reset lane…"] = "Reset lane…"
L["Put every setting of this lane back to its default, its ignore list included. Asks first."] =
    "Put every setting of this lane back to its default, its ignore list included. Asks first."
L["Preview lane"] = "Preview lane"
L["Fill this lane with a few made-up casts, so you can see its look while you change it."] =
    "Fill this lane with a few made-up casts, so you can see its look while you change it."
L["The spells this lane never shows."] = "The spells this lane never shows."
L["Add a spell"] = "Add a spell"
L["Type a spell's ID or name, or shift-click its link, to stop this lane showing it."] =
    "Type a spell's ID or name, or shift-click its link, to stop this lane showing it."
L["This lane ignores no spells."] = "This lane ignores no spells."
L["Reset to starting spells"] = "Reset to starting spells"
L["Put this lane's list back to the spells it ignores out of the box."] =
    "Put this lane's list back to the spells it ignores out of the box."
L["Restore every setting of both lanes on this profile to its addon default, their ignore lists and Lock the lanes included."] =
    "Restore every setting of both lanes on this profile to its addon default, their ignore lists and Lock the lanes included."
L["The lane every tab below edits."] = "The lane every tab below edits."
