local _, NS = ...
-- settings/Lanes.lua — the Lanes page (spec §4, options-ui-§13/§14): the lane picker in the band,
-- and seven tabs under it that edit the lane it names: General, Size and position, Icons, Background
-- and border, Ticks and labels, Visibility and Ignored spells. Also the `/ct lane` verb
-- (NS.Lanes.OnVerb), which writes the same Enable row.
--
-- ONE ROW PER LANE AND SETTING. Every setting is registered twice, `lanes.player.<key>` and
-- `lanes.pet.<key>`, each row stamped with its `lane`. The band's picker is session state (never
-- stored, options-ui-§13): each render hands it to the rows filter as the page ctx's `unit`
-- (NS.SchemaForPage), so every control on screen is bound to the picked lane's own path, and the
-- CLI, the resets and the Defaults reach both lanes as ordinary rows. Picking a lane keeps the tab.
--
-- THE LINK (Pet lane only, after KickCD's Focus-mirrors-Target): "Link to Player lane" on the
-- General tab. While it is on, the Pet lane's mirrored rows are left off its tabs (a tab with none
-- left drops off the strip) and a note says why; only the rows it keeps of its own draw
-- (modules/LaneRender.lua LINK_OWN). The schema keeps every row, so the CLI, Reset lane and the
-- Defaults still reach them.
--
-- BOTH LANES: the General tab opens on the lanes' own lock, `general.lanesLocked` (Lock the lanes,
-- under *Both lanes*). It is one row for both lanes, so it carries no `lane` stamp: every lane's view
-- draws it (NS.SchemaForPage keeps an unstamped row, LanesPage.ShownRows keeps it while the Pet lane is
-- linked) and the page's Defaults resets it, while Copy settings from and Reset lane, which walk one lane's
-- stamped rows (LanesPage.Rows), leave it alone. Its path stays under `general.` (settings rework
-- 2026-12-09 moved it here from Master controls), and `/ct lanes lock|unlock` writes the same row.
--
-- THE ACTS on the lane (copy from the other lane, reset, preview) sit on the General tab, the page's
-- first (options-ui-§14's escape). The ignore list is no schema row: the Ignored spells
-- tab draws it through modules/LaneIgnore.lua, and the page's Defaults and Reset lane put it back to
-- its starting spells there.
--
-- COMPOSED BLOCKS (options-ui-§16/§17): the label's Font block, the icon border and the lane border
-- are the library's groups over this addon's keys (`keys`), and every color is a ColorPair with its
-- Use class color companion. The border style rows pick a statusbar texture, which is what the lanes
-- draw their edges with (modules/LaneRender.lua). Every style a skin describes takes the composer's
-- `fromSkin` companion (the label's face, the icon border on the icon family, the lane border on the
-- bar family), the label's Font flags lead with From skin (`flagsFromSkin`), and every color a skin
-- describes, and the label's shadow, carries this addon's own `<key>FromSkin` row in the block's
-- `extra` (options-ui-§16, skinning-§6), each on by default as defaults/Profile.lua stores it.
--
-- WRITES: every row writes through the seam (NS.SetByPath), whose SETTINGS_CHANGED the lane modules
-- already redraw from, so no lane row carries an onChange. Lock the lanes carries NS.ApplyLanesLocked,
-- which shows or hides the move boxes at once.

local L = NS.L
local H = NS.Helpers
local PAGE = "lanes"
local LANES = { "player", "pet" }
local IS_LANE = { player = true, pet = true }
local OTHER = { player = "pet", pet = "player" }
local LANE_NAME = { player = L["Player lane"], pet = L["Pet lane"] }

--- The seven tabs, by the plan's key, in strip order.
NS.LANES_TAB_ORDER = { "general", "size", "icons", "bg", "ticks", "vis", "ignore" }
NS.LANES_TABS = {
    general = L["General"], size = L["Size and position"], icons = L["Icons"],
    bg = L["Background and border"], ticks = L["Ticks and labels"], vis = L["Visibility"],
    ignore = L["Ignored spells"],
}
local TAB = NS.LANES_TABS

local LanesPage = {}
NS.LanesPage = LanesPage
local selected = "player"   -- the band's picker: session state, never stored

-- ── value lists ────────────────────────────────────────────────────────────────────────────────

local function choices(...)
    local list, ok = {}, {}
    for i = 1, select("#", ...), 2 do
        local value, text = select(i, ...)
        list[#list + 1] = { value = value, text = text }
        ok[value] = true
    end
    return list, function(v) return ok[v] == true end
end

local DIRECTIONS, DIRECTION_OK = choices(
    "left", L["Newest at the right, moving left"], "right", L["Newest at the left, moving right"],
    "up", L["Newest at the bottom, moving up"], "down", L["Newest at the top, moving down"])
local MODES, MODE_OK = choices(
    "free", L["Free"], "dock", L["Docked to the other lane"], "unit", L["Unit frame"])
local POINTS, POINT_OK = choices(
    "TOPLEFT", L["Top left"], "TOP", L["Top"], "TOPRIGHT", L["Top right"], "LEFT", L["Left"],
    "CENTER", L["Center"], "RIGHT", L["Right"], "BOTTOMLEFT", L["Bottom left"], "BOTTOM", L["Bottom"],
    "BOTTOMRIGHT", L["Bottom right"])
local SPACINGS, SPACING_OK = choices(
    "gcd15", L["Every 1.5 seconds"], "haste", L["Your global cooldown, with haste"], "1s", L["Every second"])
local LABEL_SIDES, LABEL_SIDE_OK = choices(
    "LEFT", L["Left"], "RIGHT", L["Right"], "TOP", L["Top"], "BOTTOM", L["Bottom"])
local SHOWS, SHOW_OK = choices(
    "always", L["Always"], "combat", L["Only in combat"], "combatOrTarget", L["In combat or with a target"],
    "never", L["Never"])

-- frame-layering-§1: a player-chosen strata offers BACKGROUND to HIGH. Match host joins them while
-- the lane is on a unit frame (spec §4), or while it is stored.
local STRATA = { "BACKGROUND", "LOW", "MEDIUM", "HIGH" }
local STRATA_TEXT = { BACKGROUND = L["Background"], LOW = L["Low"], MEDIUM = L["Medium"],
                      HIGH = L["High"], HOST = L["Match host"] }
local STRATA_OK = { BACKGROUND = true, LOW = true, MEDIUM = true, HIGH = true, HOST = true }

local function strataValues(lane)
    return function()
        local out = {}
        for i, k in ipairs(STRATA) do out[i] = { value = k, text = STRATA_TEXT[k] } end
        local P = "lanes." .. lane .. "."
        if NS.GetSetting(P .. "anchor.mode") == "unit" or NS.GetSetting(P .. "strata") == "HOST" then
            out[#out + 1] = { value = "HOST", text = STRATA_TEXT.HOST }
        end
        return out
    end
end

-- The Where rows, in the Visibility tab's order. Delves and arenas are Retail-only: on WoW Forever
-- their keys are absent from the defaults (defaults/Profile.lua), so their rows are never built.
local WHERE = {
    { "world", L["Open world"], L["Show the lane in the open world. Off, it hides there whatever Show the lane says. Default: on."] },
    { "dungeon", L["Dungeons"], L["Show the lane in dungeons. Off, it hides there whatever Show the lane says. Default: on."] },
    { "raid", L["Raids"], L["Show the lane in raids. Off, it hides there whatever Show the lane says. Default: on."] },
    { "delve", L["Delves"], L["Show the lane in delves. Off, it hides there whatever Show the lane says. Default: on."], { "retail" } },
    { "bg", L["Battlegrounds"], L["Show the lane in battlegrounds. Off, it hides there whatever Show the lane says. Default: on."] },
    { "arena", L["Arenas"], L["Show the lane in arenas. Off, it hides there whatever Show the lane says. Default: on."], { "retail" } },
}

-- ── the rows of one lane ───────────────────────────────────────────────────────────────────────

local function read(t, key)
    for part in key:gmatch("[^.]+") do
        if type(t) ~= "table" then return nil end
        t = t[part]
    end
    return t
end

local PLAYER_CLASS = { source = "player" }

-- A dependent row's gray-out (options-ui-§32): true while the switch at `path` is off.
local function off(path)
    return function() return NS.GetSetting(path) == false end
end

-- Background texture: read only with the background on and the skin's texture off.
local function noBgTexture(P)
    return function()
        return NS.GetSetting(P .. "background") == false or NS.GetSetting(P .. "bgTextureFromSkin") == true
    end
end

-- Hide after combat: read only where combat's end hides the lane (modules/LaneVisibility.lua).
local function noHideAfter(P)
    return function()
        local show = NS.GetSetting(P .. "visibility.show")
        return show ~= "combat" and show ~= "combatOrTarget"
    end
end

-- One lane's rows, built tab by tab into `out` (declaration order is the drawn order).
local function laneRows(lane)
    local D = NS.defaults.profile.lanes[lane]
    local P = "lanes." .. lane .. "."
    local out = {}
    local group, subgroup
    local function at(g, s) group, subgroup = g, s end
    -- A hand row: `key` relative to the lane, its default read from the lane's defaults.
    local function row(key, t)
        t.path, t.page, t.group, t.subgroup = P .. key, PAGE, group, subgroup
        t.default = read(D, key)
        out[#out + 1] = t
        return t
    end
    -- The words of this lane, where the two lanes' defaults differ.
    local function mine(player, pet) return lane == "pet" and pet or player end
    -- A composed block: the library's words, this lane's keys.
    local function block(rows)
        for _, r in ipairs(rows) do
            if not r.own then r.composed = true end
            r.own = nil
            out[#out + 1] = r
        end
        return rows
    end
    local function spec(t)
        t.prefix, t.page, t.group, t.subgroup, t.classColor = P, PAGE, group, subgroup, PLAYER_CLASS
        return t
    end
    -- A companion of this addon's own after a composed block (`own`: not the library's words).
    local function skinRow(key, label, tooltip)
        return { path = P .. key, type = "bool", startsLine = true, own = true, label = label,
                 tooltip = tooltip, default = D[key] }
    end
    local function colorSkin(key, tooltip) return skinRow(key .. "FromSkin", L["Use the skin's color"], tooltip) end
    -- `skinTip`: the swatch's `<key>FromSkin` row is this addon's own (`extra`), in these words;
    -- otherwise the composer's own companion follows the pair (compose minor 20, LibKa0s v1.108.0:
    -- the tick and now line colors, SD-SK-CT.6).
    local function colorPair(key, companion, label, skinTip)
        return block(H.ColorPair(spec({ key = key, companionKey = companion, label = label,
            defaults = { [key] = D[key], [companion] = D[companion], [key .. "FromSkin"] = D[key .. "FromSkin"] },
            extra = skinTip and { colorSkin(key, skinTip) } or nil })))
    end
    -- A border style row picks a statusbar texture: the edges are strips (modules/LaneRender.lua).
    -- Its tooltip comes in through the composer's `tooltips` (options-ui-§16, anti-pattern #106).
    -- The statusbar textures with a "Flat" entry for "": the three texture rows store "" by default
    -- (drawn flat), and a list without it would leave the default unpickable once changed.
    local function flatTextures()
        local list = H.LSMValues("statusbar")
        return function()
            local textures = {}
            for k, v in pairs(list()) do textures[k] = v end
            textures[""] = L["Flat"]
            return textures
        end
    end

    local function statusbarStyle(rows)
        for _, r in ipairs(rows) do
            if r.dialogControl == "Ka0sMedia_Border" then
                r.dialogControl, r.values = "Ka0sMedia_Statusbar", flatTextures()
            end
        end
    end

    -- General
    at(TAB.general, L["Lane"])
    row("enabled", { type = "bool", label = L["Enable this lane"],
        tooltip = L["Turn this lane on. While it is off, it draws nothing and listens for no casts. Default: on."] })
    if lane == "pet" then
        row("link", { type = "bool", label = L["Link to Player lane"],
            tooltip = L["The Pet lane takes the Player lane's size, icons, background, border, ticks, label look and visibility. Where it sits, its label text, its switch and its ignored spells stay its own. Default: off."] })
    end

    -- Size and position
    at(TAB.size, L["Size"])
    row("direction", { type = "string", label = L["Growth direction"], values = DIRECTIONS, validate = DIRECTION_OK,
        tooltip = L["Which edge new casts appear at, and which way they move from it. Default: Newest at the right, moving left."] })
    row("scale", { type = "number", label = L["Lane scale"], min = 0.5, max = 2, step = 0.05, isPercent = true,
        tooltip = L["Scales the whole lane: its icons, ticks and label. Default: 100%. Multiplied by Master scale on the General page > Master controls."] })
    row("width", { type = "number", label = L["Lane length (px)"], min = 100, max = 1200, step = 10, startsLine = true,
        tooltip = L["Length of the lane, in pixels, from the now edge to the far end. Default: 480 px."] })
    row("seconds", { type = "number", label = L["Seconds shown"], min = 3, max = 30, step = 1,
        tooltip = L["How many seconds a cast takes to cross the lane. Default: 12 seconds."] })
    row("iconSize", { type = "number", label = L["Icon size (px)"], min = 12, max = 64, step = 1, startsLine = true,
        tooltip = mine(L["Size of each cast's icon, in pixels. The lane is this thick. Default: 28 px."],
            L["Size of each cast's icon, in pixels. The lane is this thick. Default: 24 px."]) })
    row("spacing", { type = "number", label = L["Icon spacing (px)"], min = 0, max = 20, step = 1,
        tooltip = L["Smallest gap between two icons, in pixels. A fast burst of casts pushes older icons along to keep it. Default: 0 px."] })

    at(TAB.size, L["Position"])
    local mode = P .. "anchor.mode"
    row("anchor.mode", { type = "string", label = L["Anchor"], values = MODES, validate = MODE_OK,
        tooltip = mine(L["What the lane follows. Free: nothing, it stays where you put it. Docked to the other lane: that lane. Unit frame: your frame, or your pet's for the Pet lane, from ElvUI, Shadowed Unit Frames, Cell, PitBull, UnhaltedUnitFrames or the game. Default: Free."],
            L["What the lane follows. Free: nothing, it stays where you put it. Docked to the other lane: that lane. Unit frame: your frame, or your pet's for the Pet lane, from ElvUI, Shadowed Unit Frames, Cell, PitBull, UnhaltedUnitFrames or the game. Default: Docked to the other lane."]) })
    row("anchor.frameName", { type = "string", label = L["Frame by name"], dialogControl = "EditBox",
        shownWhen = { path = mode, equals = "unit" },
        tooltip = L["The name of any frame to follow instead of the one found for you. Empty finds it for you. Default: empty. Needs Anchor: Unit frame."] })
    row("anchor.point", { type = "string", label = L["Anchor point"], values = POINTS, validate = POINT_OK, startsLine = true,
        tooltip = mine(L["The point of the lane pinned to what it follows, or to the screen when it is Free. Default: Center."],
            L["The point of the lane pinned to what it follows, or to the screen when it is Free. Default: Top."]) })
    row("anchor.relPoint", { type = "string", label = L["Relative point"], values = POINTS, validate = POINT_OK,
        tooltip = mine(L["The point the lane is pinned to: on the screen, the other lane or the unit frame. Default: Center."],
            L["The point the lane is pinned to: on the screen, the other lane or the unit frame. Default: Bottom."]) })
    row("anchor.gap", { type = "number", label = L["Spacing (px)"], min = 0, max = 50, step = 1, startsLine = true,
        shownWhen = { path = mode, equals = { "dock", "unit" } },
        tooltip = L["Gap between the lane and what it follows, in pixels. Default: 4 px. Needs Anchor other than Free."] })
    block(H.PositionBlock(spec({ keys = { x = "anchor.x", y = "anchor.y" }, subgroup = L["Position"],
        defaults = { x = D.anchor.x, y = D.anchor.y },
        tooltips = { x = L["Horizontal offset of the lane's own place, in pixels. A docked lane, or one on its unit frame, uses it when what it follows is missing."],
                     y = L["Vertical offset of the lane's own place, in pixels. A docked lane, or one on its unit frame, uses it when what it follows is missing."] } })))

    at(TAB.size, L["Layer"])
    row("strata", { type = "string", label = L["Frame strata"], values = strataValues(lane),
        validate = function(v) return STRATA_OK[v] == true end, startsLine = true,
        -- frame-layering-§1: a row-specific sentence MAY precede the library's tiers, never follow them.
        tooltip = L["Match host draws the lane on its unit frame's strata, and is offered while the lane is on one."] .. " "
            .. H.StrataTooltip(STRATA) .. " " .. L["Default: Low."] })
    row("levelOffset", { type = "number", label = L["Frame level"], min = 0, max = 50, step = 1,
        tooltip = L["Raises the lane above other frames on the same strata. Two lanes that overlap at the same level mix their icons, so give one a higher level. Default: 0."] })

    -- Icons
    at(TAB.icons, L["Display"])
    -- min: the library's crop (8%), the floor every game icon draws at (skinning-§11, R11).
    row("zoom", { type = "number", label = L["Icon zoom"], min = NS.ICON_CROP, max = 0.4, step = 0.01, isPercent = true,
        tooltip = L["How much of each icon's edge is cropped away. Default: 8%."] })
    row("fade", { type = "number", label = L["Fade portion"], min = 0, max = 1, step = 0.05, isPercent = true,
        tooltip = L["How much of the lane, at its far end, icons fade out over. 0% never fades. Default: 20%."] })
    row("markInterrupted", { type = "bool", label = L["Mark interrupted casts"], startsLine = true,
        tooltip = L["Draw a red X on a cast that was interrupted or canceled after it started. Default: on."] })
    row("stack", { type = "bool", label = L["Stack repeated casts"],
        tooltip = L["Fold a repeat of the newest spell into its icon, with a count, instead of adding an icon. Default: off."] })
    row("tooltip", { type = "bool", label = L["Show spell tooltip"], startsLine = true,
        tooltip = L["Show the spell's tooltip while the mouse is over its icon. Off, the icons let the mouse through. Default: on."] })
    row("showName", { type = "bool", label = L["Show spell name"],
        tooltip = L["Write each spell's name under its icon. Default: off."] })

    at(TAB.icons, L["Border"])
    local iconBorder = block(H.BorderGroup(spec({ show = true, fromSkin = "icon",
        keys = { borderShow = "border", borderStyle = "borderTexture", borderSize = "borderSize",
                 borderColor = "borderColor", useClassColorBorder = "borderClassColor" },
        defaults = { borderShow = D.border, borderStyle = D.borderTexture, borderSize = D.borderSize,
                     borderColor = D.borderColor, useClassColorBorder = D.borderClassColor },
        tooltips = { borderStyle = L["The texture each icon's border is drawn with. Flat is a plain line."] },
        extra = { colorSkin("borderColor",
            L["Draw the border in the skin's own color. Border color is not read while this is on, and Use class color comes first. Default: on."]) } })))
    statusbarStyle(iconBorder)

    at(TAB.icons, L["Glow"])
    row("glowLongCD", { type = "bool", label = L["Glow long cooldowns"], startsLine = true,
        tooltip = L["Ring the icon of a spell with a long cooldown, by its base cooldown. Default: on."] })
    row("glowMinCD", { type = "number", label = L["Long cooldown threshold (seconds)"], min = 5, max = 300, step = 1,
        disabledIf = off(P .. "glowLongCD"),
        tooltip = L["A spell glows when its base cooldown reaches this. Default: 29 seconds. Needs Glow long cooldowns."] })
    row("glowSize", { type = "number", label = L["Glow thickness (px)"], min = 1, max = 6, step = 1, startsLine = true,
        disabledIf = off(P .. "glowLongCD"),
        tooltip = L["Thickness of the glow around an icon, in pixels. Default: 2 px. Needs Glow long cooldowns."] })
    colorPair("glowColor", "glowClassColor", L["Glow color"],
        L["Draw the glow in the skin's own color. Glow color is not read while this is on, and Use class color comes first. Default: on."])

    -- Background and border
    at(TAB.bg, L["Background"])
    row("background", { type = "bool", label = L["Show background"], startsLine = true,
        tooltip = L["Fill the lane behind its icons. Default: on."] })
    row("bgTexture", { type = "string", label = L["Background texture"], dialogControl = "Ka0sMedia_Statusbar",
        values = flatTextures(),
        disabledIf = noBgTexture(P),
        tooltip = L["The texture the background is drawn with, tinted by its color. Flat is a plain fill. Default: Flat. Needs Show background on and Use the skin's texture off."] })
    row("bgTextureFromSkin", { type = "bool", label = L["Use the skin's texture"],
        disabledIf = off(P .. "background"),
        tooltip = L["Draw the background in the skin's bar texture. Default: off. Needs Show background."] })
    colorPair("bgColor", "bgClassColor", L["Background color"],
        L["Draw the background in the skin's own color. Background color is not read while this is on, and Use class color comes first. Default: on."])
    row("padding", { type = "number", label = L["Padding (px)"], min = 0, max = 20, step = 1, startsLine = true,
        tooltip = L["Gap between the lane's edge and its icons, in pixels. Default: 0 px."] })

    at(TAB.bg, L["Border"])
    local laneBorder = block(H.BorderGroup(spec({ show = true, fromSkin = "bar",
        keys = { borderShow = "laneBorder", borderStyle = "laneBorderTexture", borderSize = "laneBorderSize",
                 borderColor = "laneBorderColor", useClassColorBorder = "laneBorderClassColor" },
        defaults = { borderShow = D.laneBorder, borderStyle = D.laneBorderTexture, borderSize = D.laneBorderSize,
                     borderColor = D.laneBorderColor, useClassColorBorder = D.laneBorderClassColor },
        tooltips = { borderStyle = L["The texture the lane's border is drawn with. Flat is a plain line."] },
        extra = { colorSkin("laneBorderColor",
            L["Draw the border in the skin's own color. Border color is not read while this is on, and Use class color comes first. Default: on."]) } })))
    statusbarStyle(laneBorder)

    -- Ticks and labels
    at(TAB.ticks, L["Ticks"])
    row("ticks", { type = "bool", label = L["Show GCD ticks"], startsLine = true,
        tooltip = L["Draw a thin line across the lane for each global cooldown gone by. Default: on."] })
    row("tickSpacing", { type = "string", label = L["Tick spacing"], values = SPACINGS, validate = SPACING_OK,
        disabledIf = off(P .. "ticks"),
        tooltip = L["How far apart the ticks are. Your global cooldown, with haste, is read out of combat. Default: Every 1.5 seconds. Needs Show GCD ticks."] })
    row("tickWidth", { type = "number", label = L["Tick width (px)"], min = 1, max = 6, step = 1, startsLine = true,
        disabledIf = off(P .. "ticks"),
        tooltip = L["Width of each tick, in pixels. Default: 1 px. Needs Show GCD ticks."] })
    colorPair("tickColor", "tickClassColor", L["Tick color"])

    at(TAB.ticks, L["Now line"])
    row("now", { type = "bool", label = L["Show now line"], startsLine = true,
        tooltip = L["Draw a line at the edge where each cast appears. Default: on."] })
    row("nowWidth", { type = "number", label = L["Now line width (px)"], min = 1, max = 6, step = 1,
        disabledIf = off(P .. "now"),
        tooltip = L["Width of the now line, in pixels. Default: 2 px. Needs Show now line."] })
    colorPair("nowColor", "nowClassColor", L["Now line color"])

    at(TAB.ticks, L["Label"])
    row("label", { type = "bool", label = L["Show label"], startsLine = true,
        tooltip = L["Write the lane's name beside it. Default: on."] })
    row("labelPosition", { type = "string", label = L["Label position"], values = LABEL_SIDES, validate = LABEL_SIDE_OK,
        disabledIf = off(P .. "label"),
        tooltip = L["Which side of the lane the label sits on. Default: Left. Needs Show label."] })
    row("labelText", { type = "string", label = L["Label text"], dialogControl = "EditBox", startsLine = true,
        disabledIf = off(P .. "label"),
        tooltip = mine(L["The label's words. Empty shows You. Default: You. Needs Show label."],
            L["The label's words. Empty shows your pet's name, or Pet with no pet out. Default: empty. Needs Show label."]) })

    at(TAB.ticks, L["Label font"])
    block(H.FontGroup(spec({ fromSkin = true, flagsFromSkin = true,
        keys = { font = "labelFont", fontSize = "labelSize", fontColor = "labelColor",
                 useClassColorFont = "labelClassColor", fontFlags = "labelOutline", fontShadow = "labelShadow" },
        defaults = { font = D.labelFont, fontSize = D.labelSize, fontColor = D.labelColor,
                     useClassColorFont = D.labelClassColor, fontFlags = D.labelOutline, fontShadow = D.labelShadow },
        tooltips = { font = L["The face the label is drawn in. Empty uses the skin's font."] },
        extra = {
            skinRow("labelColorFromSkin", L["Use the skin's color"],
                L["Draw the label in the skin's HUD label color. The Font color swatch is not read while this is on, and Use class color comes first. Default: on."]),
            skinRow("labelShadowFromSkin", L["Use the skin's shadow"],
                L["Draw the label with the skin's shadow. Font shadow is not read while this is on. Default: on."]),
        } })))

    -- Visibility
    at(TAB.vis, L["When"])
    row("visibility.show", { type = "string", label = L["Show the lane"], values = SHOWS, validate = SHOW_OK,
        tooltip = L["When the lane shows. In combat or with a target also shows it while you have something targeted. Default: Always."] })
    row("visibility.hideAfter", { type = "number", label = L["Hide after combat (seconds)"], min = 0, max = 60, step = 1,
        disabledIf = noHideAfter(P),
        tooltip = L["How long the lane stays after combat ends, in seconds. Default: 5 seconds. Needs Show the lane: Only in combat, or In combat or with a target."] })
    row("visibility.alphaCombat", { type = "number", label = L["Opacity in combat"], min = 0, max = 1, step = 0.05,
        isPercent = true, startsLine = true, tooltip = L["Opacity of the whole lane while you are in combat. Default: 100%. Multiplied by Master opacity on the General page > Master controls."] })
    row("visibility.alphaOOC", { type = "number", label = L["Opacity out of combat"], min = 0, max = 1, step = 0.05,
        isPercent = true, tooltip = L["Opacity of the whole lane out of combat. Default: 100%. Multiplied by Master opacity on the General page > Master controls."] })

    at(TAB.vis, L["Where"])
    for _, w in ipairs(WHERE) do
        if D.visibility.where[w[1]] ~= nil then
            row("visibility.where." .. w[1], { type = "bool", label = w[2], clients = w[4], tooltip = w[3] })
        end
    end

    at(TAB.vis, L["Hide when"])
    row("visibility.hideMounted", { type = "bool", label = L["Hide while mounted"], startsLine = true,
        tooltip = L["Hide the lane while you are on a mount. Default: on."] })
    -- Vehicles and pet battles are Retail-only: built only where the defaults hold their keys.
    local retailHides = D.visibility.hidePetBattle ~= nil
    if retailHides then
        row("visibility.hideVehicle", { type = "bool", label = L["Hide in a vehicle"], clients = { "retail" },
            tooltip = L["Hide the lane while you are in a vehicle. Default: on."] })
        row("visibility.hidePetBattle", { type = "bool", label = L["Hide in a pet battle"], startsLine = true,
            clients = { "retail" }, tooltip = L["Hide the lane during a pet battle. Default: on."] })
    end
    row("visibility.hideResting", { type = "bool", label = L["Hide while resting"],
        tooltip = L["Hide the lane while you rest in a city or an inn. Default: off."] })

    -- One running order, so a composed block (which numbers its own rows) sorts where it is declared.
    for i, r in ipairs(out) do
        r.lane, r.order = lane, i
    end
    return out
end

-- Both lanes: the lanes' own lock, drawn first on the General tab of either lane (BOTH LANES,
-- above). `order = 0` sorts it ahead of every lane row, which number from 1 (laneRows).
NS.RegisterSchemaRows({ {
    path = "general.lanesLocked", page = PAGE, group = TAB.general, subgroup = L["Both lanes"],
    type = "bool", order = 0, startsLine = true, label = L["Lock the lanes"],
    default = NS.defaults.profile.general.lanesLocked,
    tooltip = L["Keep Edit Mode from showing both lanes' move boxes. Untick it to show them now; /ct lanes lock and /ct lanes unlock do the same. Default: off."],
    onChange = function(v) NS.ApplyLanesLocked(v) end,
} })

for _, lane in ipairs(LANES) do NS.RegisterSchemaRows(laneRows(lane)) end

--- The schema rows of one lane, in page order.
function LanesPage.Rows(lane)
    local out = {}
    for _, row in ipairs(NS.SchemaForPage(PAGE, lane)) do
        if row.lane == lane then out[#out + 1] = row end
    end
    return out
end

-- ── the acts ───────────────────────────────────────────────────────────────────────────────────

local function redraw()
    local ctx = NS.pageCtx and NS.pageCtx[PAGE]
    if ctx then H.RefreshPanel(ctx, true) end
end

local function copy(v)
    if type(v) ~= "table" then return v end
    local out = {}
    for k, x in pairs(v) do out[k] = copy(x) end
    return out
end

--- The rows the page draws for lane `filter`: all of them, but while the Pet lane is linked only the
--- ones it keeps of its own (LaneRender.LINK_OWN). The panel's rowsForPage asks this; the schema
--- itself, and every reset and CLI path, keep every row.
--- @param pageKey string
--- @param filter string|nil  the picked lane
--- @param rows table  NS.SchemaForPage's
--- @return table
function LanesPage.ShownRows(pageKey, filter, rows)
    if pageKey ~= PAGE or filter ~= "pet" or not (NS.LaneRender and NS.LaneRender.IsLinked("pet")) then
        return rows
    end
    local own, out = NS.LaneRender.LINK_OWN, {}
    for _, row in ipairs(rows) do
        local root = type(row.path) == "string" and row.path:match("^lanes%.pet%.([^.]+)")
        if row.lane ~= "pet" or (root and own[root]) then out[#out + 1] = row end
    end
    return out
end

-- A link flip redraws the page: its tabs change (a CLI write included).
local linkBus = NS.NewBusTarget and NS.NewBusTarget()
if linkBus then
    linkBus:RegisterMessage(NS.MSG.SETTINGS_CHANGED, function(_, path)
        if path == "lanes.pet.link" then redraw() end
    end)
end

--- The lane the band's picker names.
function LanesPage.Selected() return selected end

--- Pick the lane every tab edits (the band's picker; session only). Keeps the tab.
function LanesPage.Select(lane)
    if not IS_LANE[lane] then return false end
    selected = lane
    redraw()
    return true
end

-- What Copy settings from leaves alone: where the lane sits, its own words, its switch, the link. The ignore
-- list is no row, so it stays the lane's own too.
local COPY_SKIP = { enabled = true, labelText = true, link = true }

--- Copy every setting of lane `from` onto lane `to`, but its place (anchor), its label text and its
--- switch, through the write seam.
function LanesPage.CopyFrom(from, to)
    if not (IS_LANE[from] and IS_LANE[to]) or from == to then return false end
    local prefix = "lanes." .. to .. "."
    NS.Bulk.Run("copy", "lanes." .. to, function()
        for _, row in ipairs(LanesPage.Rows(to)) do
            local rel = row.path:sub(#prefix + 1)
            if not COPY_SKIP[rel] and not rel:match("^anchor%.") then
                NS.SetByPath(row.path, copy(NS.GetSetting("lanes." .. from .. "." .. rel)))
            end
        end
        -- A copy is a look of the lane's own from here on (KickCD's Copy from Target): it unlinks.
        if NS.LaneRender and NS.LaneRender.IsLinked(to) then NS.SetByPath("lanes." .. to .. ".link", false) end
    end)
    redraw()
    NS.Print(L["The %s now looks like the %s."]:format(LANE_NAME[to], LANE_NAME[from]))
    return true
end

--- Reset lane's accept: every row of that lane to its default, and its ignore list to its starting
--- spells. The other lane is untouched.
function LanesPage.AcceptReset(lane)
    if not IS_LANE[lane] then return false end
    NS.Bulk.Run("reset", "lanes." .. lane, function()
        for _, row in ipairs(LanesPage.Rows(lane)) do NS.ApplyDefault(row) end
    end)
    NS.LaneIgnore.ResetToSeed(lane)
    redraw()
    NS.Print(L["The %s is back to its defaults."]:format(LANE_NAME[lane]))
    return true
end

StaticPopupDialogs["COMBATTRAIL_RESET_LANE"] = {
    text         = L["Reset the %s to its defaults? Every setting on its tabs goes back, and so does its ignore list. The other lane is not affected."],
    button1      = L["Yes"],
    button2      = L["No"],
    timeout      = 0,
    whileDead    = true,
    hideOnEscape = true,
    -- Refused in combat here as on the press (options-ui-§2): the popup can be accepted mid-pull.
    OnAccept     = function(_, lane)
        if NS.Helpers.RefuseInCombat("reset", "lanes." .. tostring(lane)) then return end
        LanesPage.AcceptReset(lane)
    end,
}

--- Reset lane asks first, naming the lane, and not in combat (the library's refusal, options-ui-§2).
function LanesPage.ConfirmReset(lane)
    if NS.Helpers.RefuseInCombat("reset", "lanes." .. tostring(lane)) then return nil end
    return StaticPopup_Show("COMBATTRAIL_RESET_LANE", LANE_NAME[lane], nil, lane)
end

-- The preview's casts: icon file IDs the client ships, oldest first, the third one interrupted.
local PREVIEW = { 135808, 136048, 135812, 136075, 132369 }
local PREVIEW_STEP = 1.6

--- Fill a lane with a few made-up casts, so its look shows on screen. Nothing is recorded.
function LanesPage.Preview(lane)
    local R = NS.LaneRender
    if not (IS_LANE[lane] and R) then return 0 end
    if NS.GetSetting("lanes." .. lane .. ".enabled") == false then
        NS.Print(L["The %s is switched off. Enable it to see the preview."]:format(LANE_NAME[lane]))
        return 0
    end
    R.Clear(lane)
    local now = GetTime()
    for i, texture in ipairs(PREVIEW) do
        R.Push(lane, { texture = texture, t = now - (#PREVIEW - i) * PREVIEW_STEP, interrupted = i == 3 })
    end
    local n = #(R.__icons(lane) or {})
    if n == 0 then
        NS.Print(L["The %s is hidden by its Visibility tab right now. Untick Lock the lanes to see it."]:format(LANE_NAME[lane]))
    end
    return n
end

-- ── `/ct lane player|pet on|off` ──────────────────────────────────────────────────────────────

--- The `lane` verb (settings/Slash.lua): the lane's Enable row, through the seam. With no on or off,
--- it flips the lane.
function NS.Lanes.OnVerb(rest)
    local lane, state = tostring(rest or ""):lower():match("^%s*(%S*)%s*(%S*)")
    local path = "lanes." .. tostring(lane) .. ".enabled"
    local want
    if state == "on" then want = true
    elseif state == "off" then want = false
    elseif state == "" then want = NS.GetSetting(path) == false end
    if not IS_LANE[lane] or want == nil then
        return NS.Print(L["Usage: /ct lane player|pet on|off"])
    end
    NS.SetByPath(path, want)
    NS.Print((want and L["The %s is on."] or L["The %s is off."]):format(LANE_NAME[lane]))
end

-- ── the page ───────────────────────────────────────────────────────────────────────────────────

-- The General tab: Both lanes (the lanes' own lock), then the lane's rows under Lane, the linked hint
-- directly under Link to Player lane, then the lane's acts (options-ui-§14's General escape).
local GENERAL_TAB = {
    key = TAB.general, label = TAB.general,
    render = function(ctx, rows)
        H.RenderRows(ctx, rows or {}, nil, nil, { noHeadings = true })
        local lane = selected
        if NS.LaneRender and NS.LaneRender.IsLinked(lane) then
            H.TextRow(ctx, L["Linked to the Player lane. Only where this lane sits and its label text are set here; untick Link to Player lane to give it its own look."], { gapBelow = true })
        end
        H.InlineButtonPair(ctx,
            { text = L["Copy settings from %s"]:format(LANE_NAME[OTHER[lane]]),
              tooltip = L["Give this lane every setting of the other lane, except where it sits, its label text, its switch and its ignore list. A linked Pet lane is unlinked."],
              onClick = function() LanesPage.CopyFrom(OTHER[lane], lane) end },
            { text = L["Reset lane…"],
              tooltip = L["Put every setting of this lane back to its default, its ignore list included. Asks first."],
              onClick = function() LanesPage.ConfirmReset(lane) end })
        H.InlineButtonPair(ctx,
            { text = L["Preview lane"],
              tooltip = L["Fill this lane with a few made-up casts, so you can see its look while you change it."],
              onClick = function() LanesPage.Preview(lane) end }, nil)
    end,
}

-- The Ignored spells tab: the lane's list, with an add box, and the way back to its starting spells.
local IGNORE_TAB = {
    key = TAB.ignore, label = TAB.ignore,
    tooltip = L["The spells this lane never shows."],
    render = function(ctx)
        local lane = selected
        H.IdList(ctx, {
            kind      = "spell",
            label     = L["Add a spell"],
            tooltip   = L["Type a spell's ID or name, or shift-click its link, to stop this lane showing it."],
            entries   = function()
                local out = {}
                for i, id in ipairs(NS.LaneIgnore.Entries(lane)) do out[i] = { id = id } end
                return out
            end,
            onAdd     = function(id) NS.LaneIgnore.Add(lane, id) end,
            onRemove  = function(id) NS.LaneIgnore.Remove(lane, id) end,
            emptyText = L["This lane ignores no spells."],
        })
        H.InlineButtonPair(ctx,
            { text = L["Reset to starting spells"],
              tooltip = L["Put this lane's list back to the spells it ignores out of the box."],
              onClick = function()
                  NS.LaneIgnore.ResetToSeed(lane)
                  redraw()
              end }, nil)
    end,
}

--- The page's two host tabs, General (in its group's place) and Ignored spells (last).
LanesPage.HOST_TABS = { GENERAL_TAB, IGNORE_TAB }

NS.RegisterTabbedPage({
    key             = PAGE,
    title           = L["Lanes"],
    panelName       = "CombatTrailLanesPanel",
    defaultsTooltip = L["Restore every setting of both lanes on this profile to its addon default, their ignore lists and Lock the lanes included."],
    tabs            = LanesPage.HOST_TABS,
    unit            = function() return selected end,
    banner          = function(ctx)
        H.PageBanner(ctx, {
            label    = L["Lane"],
            list     = { player = LANE_NAME.player, pet = LANE_NAME.pet },
            order    = LANES,
            value    = selected,
            tooltip  = L["The lane every tab below edits."],
            onSelect = function(lane) LanesPage.Select(lane) end,
        })
    end,
    afterDefaults   = function()
        for _, lane in ipairs(LANES) do NS.LaneIgnore.ResetToSeed(lane) end
    end,
    -- The Defaults can change what a selector picks (the anchor mode), so the page redraws.
    redrawOnDefaults = true,
})
