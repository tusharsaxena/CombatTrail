local _, NS = ...
-- settings/Hud.lua — the DPS HUD page (spec §6 and §8, the mockup's DPS HUD tabs, plan Task 3.3): six
-- tabs over every `hud.*` key, in strip order Behavior (when the HUD opens and fades, what the pace
-- compares against, the fight-over card), Layout (which parts the stack holds, and its size), Clock
-- and figures, Damage chart, Spell rows and Window (its chrome, background and border, its place and
-- its layer). The keys are modules/Hud.lua's and modules/Hud_Appearance.lua's (defaults/Profile.lua).
--
-- COMPOSED BLOCKS (options-ui-§16/§17): every font is the library's FontGroup, every status bar its
-- BarGroup and every color a ColorPair with its Use class color companion, all over this addon's
-- leaves and the profile's own defaults (`defaults`), so every block's Font flags lead with From skin
-- and default to the skin's outline ("@skin"), the clock's too: the HUD fight clock is no race clock
-- (the owner's U-14 of 2026-11-20, skinning-§9). The
-- clock draws the skin's HUD face by default, as DPS Race's does (v0.2 Task B2), and its stored size
-- scaled to DPS Race's single clock (Hud_States' ClockSize: 26 draws 40), which its size row says.
-- The skin companions the composer has no row for (a font block's text color and shadow, a backdrop
-- swatch) are this addon's own rows in the block's `extra`, in its own words, so they carry no
-- `composed` mark (skinning-§6).
--
-- THE SIZE (Layout > Size): Spell rows shown (`hud.bars`, 3-15, the window's spell rows) and the width. The
-- HUD is one window of one static height (owner feedback item 12): the Window size and Grow rows went
-- with the auto-grow mode (schema step 6). The window has no Lock row: Lock frame is General >
-- Master controls' (`general.locked`).
--
-- SHOW DPS HUD IN COMBAT (`general.hudInCombat`) sits on Behavior > When it shows, directly after Show
-- the HUD: it is one of the four inputs of the HUD's auto-open decision (modules/Hud.lua autoAllowed),
-- so it is drawn beside the other three. Its path stays under `general.` (settings rework 2026-12-09
-- moved it here from Master controls), so it is declared by hand, not through row().
--
-- WRITES: every row writes through the seam (NS.SetByPath), whose SETTINGS_CHANGED on a `hud.*` path
-- the HUD answers with Hud.Apply (a restyle and a redraw), so no `hud.*` row carries an onChange. Show
-- DPS HUD in combat carries NS.OnHudInCombatChanged, which has the HUD decide again.

local L = NS.L
local H = NS.Helpers
local PAGE = "hud"
local D = NS.defaults.profile.hud

--- The six tabs, by the plan's key, in strip order.
NS.HUD_TAB_ORDER = { "behavior", "layout", "clock", "chart", "spells", "window" }
NS.HUD_TABS = {
    behavior = L["Behavior"], layout = L["Layout"], clock = L["Clock and figures"],
    chart = L["Damage chart"], spells = L["Spell rows"], window = L["Window"],
}
local TAB = NS.HUD_TABS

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

local SHOWS, SHOW_OK = choices(
    "auto", L["On each fight's first hit"], "always", L["Always"], "toggle", L["Only when you open it"])
local PACES, PACE_OK = choices(
    "best", L["Your best on this boss or target"], "last", L["Your last fight there"], "none", L["Nothing"])
local POINTS, POINT_OK = choices(
    "TOPLEFT", L["Top left"], "TOP", L["Top"], "TOPRIGHT", L["Top right"], "LEFT", L["Left"],
    "CENTER", L["Center"], "RIGHT", L["Right"], "BOTTOMLEFT", L["Bottom left"], "BOTTOM", L["Bottom"],
    "BOTTOMRIGHT", L["Bottom right"])
-- The live refreshes a second (`hud.refreshRate`: modules/Hud.lua's beat and the race beat,
-- modules/RaceClock.lua, so both windows in encounters and races alike).
local RATES, RATE_OK = choices(4, L["%d a second"]:format(4), 5, L["%d a second"]:format(5),
    10, L["%d a second"]:format(10), 20, L["%d a second"]:format(20))
-- frame-layering-§1: a player-chosen strata offers BACKGROUND to HIGH, never DIALOG.
local STRATA = { "BACKGROUND", "LOW", "MEDIUM", "HIGH" }
local STRATAS, STRATA_OK = choices(
    "BACKGROUND", L["Background"], "LOW", L["Low"], "MEDIUM", L["Medium"], "HIGH", L["High"])

-- ── the rows ───────────────────────────────────────────────────────────────────────────────────

local function read(t, key)
    for part in key:gmatch("[^.]+") do
        if type(t) ~= "table" then return nil end
        t = t[part]
    end
    return t
end

-- The Race window is Retail's, so WoW Forever's words never name it (clients-§4).
local RETAIL = NS.Compat.ForClient({ "retail" })

-- A dependent row's gray-outs (options-ui-§32): true while the switch at `path` is off, while the
-- choice at `path` is `value`, or while it is anything else.
local function off(path) return function() return NS.GetSetting(path) == false end end
local function whenIs(path, value) return function() return NS.GetSetting(path) == value end end
local function unlessIs(path, value) return function() return NS.GetSetting(path) ~= value end end

local PLAYER_CLASS = { source = "player" }   -- every HUD surface describes the player

-- OWNS_ITS_COLOR (LibKa0s v1.108.0, whose composers emit a `<key>FromSkin` companion for every swatch
-- unless the host opts out): the swatches no skin reaches, so they carry no companion. The bars' fills
-- (the chart's columns, the player's and the pet's spell rows) are skinning-§9's Leave "Combat Trail's
-- bar colors" (the audit's OVERRIDE row, owner's call 2026-10-31); the over card's DPS color already
-- follows the skin through `overColorMatchDamage` (on: the Damage figure's color, the skin's HUD text).
-- The Pace line color is no Leave: it takes the composer's `bestColorFromSkin`, the skin's
-- ct.chart.diag while on (R-2, SD-SK-CT.4).
local out = {}
local group, subgroup
local function at(g, s) group, subgroup = g, s end

-- A hand row: `key` relative to `hud.`, its default read from the profile's defaults.
local function row(key, t)
    t.path, t.page, t.group, t.subgroup = "hud." .. key, PAGE, group, subgroup
    t.default = read(D, key)
    out[#out + 1] = t
    return t
end

-- A composed block: the library's words, but on the rows this addon appended (`extra`).
local function block(rows)
    for _, r in ipairs(rows) do
        if not r.own then r.composed = true end
        r.own = nil
        out[#out + 1] = r
    end
    return rows
end

-- A composer spec over block `name` (`hud.<name>.`), its defaults the profile's.
local function spec(name, t)
    t.prefix, t.page, t.group, t.subgroup, t.classColor = "hud." .. name .. ".", PAGE, group, subgroup, PLAYER_CLASS
    t.defaults = t.defaults or D[name]
    return t
end

-- A companion of this addon's own, appended to a block (`own`: not the library's words).
local function companion(name, key, label, tooltip)
    return { path = "hud." .. name .. "." .. key, type = "bool", startsLine = true, own = true,
             label = label, tooltip = tooltip, default = D[name][key] }
end

-- `held`: a swatch the skin never reaches (OWNS_ITS_COLOR, above), so the composer emits no
-- `<key>FromSkin` companion for it (compose minor 20's `colorFromSkin = false`).
local function colorPair(name, key, label, tooltip, extra, held)
    local cc = "useClassColor" .. key:sub(1, 1):upper() .. key:sub(2)
    local t = { key = key, companionKey = cc, label = label,
        defaults = { [key] = D[name][key], [cc] = D[name][cc], [key .. "FromSkin"] = D[name][key .. "FromSkin"] },
        tooltips = tooltip and { [key] = tooltip } or nil, extra = extra }
    if held then t.colorFromSkin = false end
    return block(H.ColorPair(spec(name, t)))
end

-- A font block with the skin's text color and shadow companions after it (skinning-§6), `skinTips` their
-- two tooltips.
local function fontBlock(name, flagsFromSkin, tooltips, skinTips)
    return block(H.FontGroup(spec(name, { fromSkin = true, flagsFromSkin = flagsFromSkin, tooltips = tooltips,
        extra = {
            companion(name, "fontColorFromSkin", L["Use the skin's color"],
                skinTips[1]),
            companion(name, "fontShadowFromSkin", L["Use the skin's shadow"],
                skinTips[2]),
        } })))
end

-- Behavior
at(TAB.behavior, L["When it shows"])
row("show", { type = "string", label = L["Show the HUD"], values = SHOWS, validate = SHOW_OK,
    tooltip = L["When the DPS HUD opens. On each fight's first hit: as your damage starts, and it fades after the fight. Always: it stays up. Only when you open it: from /ct hud, the minimap button or its key binding. Default: On each fight's first hit."] })
out[#out + 1] = {
    path = "general.hudInCombat", page = PAGE, group = group, subgroup = subgroup, type = "bool",
    startsLine = true, label = L["Show DPS HUD in combat"], default = NS.defaults.profile.general.hudInCombat,
    disabledIf = unlessIs("hud.show", "auto"),
    tooltip = RETAIL and L["Let the DPS HUD open by itself on each fight. Off, it opens only when you show it, or for a race. Default: on. Needs Show the HUD: On each fight's first hit."]
        or L["Let the DPS HUD open by itself on each fight. Off, it opens only when you show it. Default: on. Needs Show the HUD: On each fight's first hit."],
    onChange = function(v) NS.OnHudInCombatChanged(v) end,
}
row("openOnPull", { type = "bool", label = L["Open when a fight starts"], startsLine = true,
    disabledIf = whenIs("hud.show", "toggle"),
    tooltip = L["Open the DPS HUD as the fight starts instead of at your first hit, even if you closed it during the last one. Default: on. Needs Show the HUD other than Only when you open it."] })
row("instancesOnly", { type = "bool", label = L["Only in instances"], startsLine = true,
    disabledIf = unlessIs("hud.show", "auto"),
    tooltip = L["Open the DPS HUD by itself only inside a dungeon, raid or other instance. Default: off. Needs Show the HUD: On each fight's first hit."] })
row("fadeAfter", { type = "number", label = L["Fade after a fight (seconds, 0 = never)"], min = 0, max = 60, step = 1,
    startsLine = true, disabledIf = whenIs("hud.show", "always"),
    tooltip = L["How long the DPS HUD stays up after a fight ends, in seconds. 0 keeps it up until you close it. Default: 8 seconds. Needs Show the HUD other than Always."] })
row("holdOnMouse", { type = "bool", label = L["Stay open while the mouse is over it"],
    tooltip = L["Keep the DPS HUD open while the mouse is over it. Default: on."] })

at(TAB.behavior, L["Pace"])
row("paceAgainst", { type = "string", label = L["Pace compares against"], values = PACES, validate = PACE_OK,
    startsLine = true,
    tooltip = L["Which stored fight the pace bar measures you against. Nothing hides the pace bar. Default: Your best on this boss or target."] })
row("paceRange", { type = "number", label = L["Pace bar range (times the pace)"], min = 1.1, max = 2.0, step = 0.05,
    disabledIf = whenIs("hud.paceAgainst", "none"),
    tooltip = L["How far the pace bar reaches. 1.5 runs from half the pace's damage so far to one and a half times it; the tick in the middle is the pace. Default: 1.5. Needs Pace compares against other than Nothing."] })

at(TAB.behavior, L["Fight-over card"])
row("overCard", { type = "bool", label = L["Show fight-over card"], startsLine = true,
    tooltip = L["Show your final damage, DPS and spell shares when the fight ends. Off, a HUD that opened by itself closes instead. Default: on."] })
row("showSkipReason", { type = "bool", label = L["Show why a fight was not saved"], disabledIf = off("hud.overCard"),
    tooltip = L["Say on the card why a fight was not saved, such as too short or filtered out. Default: on. Needs Show fight-over card."] })
at(TAB.behavior, L["Refresh"])
row("refreshRate", { type = "number", label = L["HUD refresh interval"], values = RATES, validate = RATE_OK,
    startsLine = true,
    tooltip = RETAIL
        and L["How often the DPS HUD and the Race window redraw during a fight or a race. More often costs more frame time. Default: 10 a second."]
        or L["How many times a second everything live on the DPS HUD redraws during a fight: the clock, Damage and DPS, the pace bar, the damage chart and the spell rows. Faster reads the damage meter more often. Default: 10 a second."] })

-- Layout
at(TAB.layout, L["Parts"])
row("layout.clock", { type = "bool", label = L["Show clock"], startsLine = true,
    tooltip = L["Show the fight's clock, counting up from the first hit. Default: on."] })
row("layout.target", { type = "bool", label = L["Show target line"],
    tooltip = L["Show the encounter or target, the instance and the difficulty under the clock. Default: on."] })
row("layout.figures", { type = "bool", label = L["Show damage and DPS boxes"], startsLine = true,
    tooltip = L["Show the Damage and DPS boxes, with your pet's figure beside them. Default: on."] })
row("layout.pace", { type = "bool", label = L["Show pace bar"],
    tooltip = L["Show the bar that measures your damage so far against the pace. It is hidden while there is nothing to pace against. Default: on."] })
row("layout.chart", { type = "bool", label = L["Show damage chart"], startsLine = true,
    tooltip = L["Show your damage over the fight as columns, with the pace as a line and your long cooldowns as icons. Default: on."] })
row("layout.spells", { type = "bool", label = L["Show spell rows"],
    tooltip = L["Show your spells and your pet's, one row each, in the order the damage meter gives them. Default: on."] })

at(TAB.layout, L["Size"])
row("bars", { type = "number", label = L["Spell rows shown"], min = NS.Hud.MIN_BARS, max = NS.Hud.MAX_BARS, step = 1,
    startsLine = true, disabledIf = off("hud.layout.spells"),
    tooltip = L["How many spell rows the DPS HUD shows; more scroll with the mouse wheel. Dragging the HUD's bottom-right corner sets it too. Default: 5. Needs Show spell rows."] })
row("width", { type = "number", label = L["HUD width (px)"], min = NS.Hud.MIN_WIDTH, max = NS.Hud.MAX_WIDTH, step = 10,
    startsLine = true,
    tooltip = L["Width of the DPS HUD, in pixels. Dragging its bottom-right corner sets it too. Default: 260 px."] })
row("scale", { type = "number", label = L["HUD scale"], min = 0.5, max = 2, step = 0.05, isPercent = true,
    tooltip = RETAIL and L["Scales the whole DPS HUD, its text included, and the Race window with it. Default: 100%. Multiplied by Master scale on the General page > Master controls."]
        or L["Scales the whole DPS HUD, its text included. Default: 100%. Multiplied by Master scale on the General page > Master controls."] })

-- Clock and figures
at(TAB.clock, L["Clock font"])
fontBlock("clock", true, { font = L["The face the clock is drawn in. A face with even-width digits keeps the clock from jumping as it counts."],
    fontSize = L["Height of the clock, in points. The clock is drawn about one and a half times this size."] },
    { L["Draw the clock in the skin's HUD text color. Font color is not read while this is on, and Use class color comes first. Default: on."],
      L["Draw the clock with the skin's shadow. Font shadow is not read while this is on. Default: on."] })
at(TAB.clock, L["Figures font"])
fontBlock("figures", true, { font = L["The face the Damage and DPS figures are drawn in."] },
    { L["Draw the figures in the skin's HUD text color. Font color is not read while this is on, and Use class color comes first. Default: on."],
      L["Draw the figures with the skin's shadow. Font shadow is not read while this is on. Default: on."] })
at(TAB.clock, L["Fight-over card"])
colorPair("figures", "overColor", L["Final DPS color"], L["The color of the DPS figure on the fight-over card."], {
    companion("figures", "overColorMatchDamage", L["Same color as Damage"],
        L["Draw the DPS on the fight-over card in the same color as your Damage. Final DPS color is not read while this is on. Default: on."]) },
    true)
at(TAB.clock, L["Box background"])
colorPair("figures", "boxBg", L["Background color"], L["The fill behind the Damage and DPS boxes."], {
    companion("figures", "boxBgFromSkin", L["Use the skin's background"],
        L["Fill the boxes in the skin's own color. Background color is not read while this is on. Default: on."]) })
at(TAB.clock, L["Box border"])
colorPair("figures", "boxBorder", L["Border color"], L["The edge around the Damage and DPS boxes."], {
    companion("figures", "boxBorderFromSkin", L["Use the skin's color"],
        L["Draw the boxes' edge in the skin's own color. Border color is not read while this is on. Default: on."]) })

-- Damage chart
at(TAB.chart, L["Size"])
row("chart.height", { type = "number", label = L["Chart height (px)"], min = 40, max = 200, step = 2, startsLine = true,
    tooltip = L["Height of the damage chart, in pixels, without its time labels. Default: 80 px."] })
row("chart.columns", { type = "number", label = L["Maximum columns"], min = 8, max = NS.Slices.MAX, step = 1,
    tooltip = L["The most columns the chart draws. A long fight folds more seconds into each column. Default: 48."] })
at(TAB.chart, L["Columns"])
block(H.BarGroup(spec("chart", { fromSkin = true, colorFromSkin = false })))
at(TAB.chart, L["Lines"])
colorPair("chart", "bestColor", L["Pace line color"], L["The color of the line that marks the pace."])
row("chart.zeroLine", { type = "bool", label = L["Show zero line"], startsLine = true,
    tooltip = L["Draw a thin line along the chart's bottom edge. Default: on."] })
at(TAB.chart, L["Cooldowns"])
row("chart.cooldowns", { type = "bool", label = L["Show cooldown icons"], startsLine = true,
    tooltip = L["Mark each cast of a long-cooldown spell with its icon along the top of the chart. Default: on."] })
row("chart.cooldownMin", { type = "number", label = L["Long cooldown threshold (seconds)"], min = 5, max = 600, step = 1,
    disabledIf = off("hud.chart.cooldowns"),
    tooltip = L["A cast gets an icon when the spell's base cooldown reaches this. Default: 29 seconds. Needs Show cooldown icons."] })

-- Spell rows
at(TAB.spells, L["Height and icons"])
row("spells.rowHeight", { type = "number", label = L["Row height (px)"], min = 12, max = 40, step = 1,
    startsLine = true, tooltip = L["Height of each spell row, in pixels. Spell rows shown, on the Layout tab, sets how many there are. Default: 18 px."] })
row("spells.icons", { type = "bool", label = L["Show spell icons"], startsLine = true,
    tooltip = L["Draw each spell's icon at the start of its row. Default: on."] })
row("spells.paw", { type = "bool", label = L["Show pet paw"],
    tooltip = L["Mark your pet's spells with a paw. Default: on."] })
at(TAB.spells, L["Player bars"])
block(H.BarGroup(spec("spells", { fromSkin = true, colorFromSkin = false,
    tooltips = { barTexture = L["The texture your spell rows' bars and the pace bar's fills are drawn with."] } })))
at(TAB.spells, L["Pet bars"])
colorPair("spells", "petColor", L["Pet bar color"],
    L["The color of your pet's spell rows, and of its casts' names in the Combat Sequence."], nil, true)
at(TAB.spells, L["Bar border"])
block(H.BorderGroup(spec("spells", { show = true, fromSkin = "bar",
    tooltips = { borderShow = L["Draw a border round each spell row's bar, on the HUD and in the fight detail."] },
    extra = { companion("spells", "borderColorFromSkin", L["Use the skin's color"],
        L["Draw the border in the skin's bar border color. Border color is not read while this is on, and Use class color comes first. Default: off."]) } })))
at(TAB.spells, L["Row font"])
fontBlock("spells", true, { font = L["The face the spell names and amounts are drawn in."] },
    { L["Draw the rows' text in the skin's HUD text color. Font color is not read while this is on, and Use class color comes first. Default: on."],
      L["Draw the rows' text with the skin's shadow. Font shadow is not read while this is on. Default: on."] })

-- Window
at(TAB.window, L["Title bar and footer"])
-- The title bar always shows (owner ruling D3, 2026-12-14, TB-CT): `window.titleBar` is retired, its
-- stored value dropped by schema step 14 (core/Database.lua).
row("window.title", { type = "bool", label = L["Show title"], startsLine = true,
    tooltip = RETAIL and L["Write Combat Trail in the title bars of the DPS HUD, the Race window and the Combat Sequence window. Default: on."]
        or L["Write Combat Trail in the title bars of the DPS HUD and the Combat Sequence window. Default: on."] })
row("window.footer", { type = "bool", label = L["Show footer"], startsLine = true,
    tooltip = RETAIL and L["Show the line along the bottom of the DPS HUD, the Race window and the Combat Sequence window that says what each is doing. Default: on."]
        or L["Show the line along the bottom of the DPS HUD and the Combat Sequence window that says what each is doing. Default: on."] })
-- The minimize mark's state (WowAddonStandards#31, ruling D4): skipRender, the title bar's mark is its
-- control; the tab's Defaults and the CLI reach it like any row, so Defaults expands the HUD.
row("window.folded", { type = "bool", label = L["Minimized"], skipRender = true })
at(TAB.window, L["Background"])
colorPair("window", "bg", L["Background color"], L["The fill behind the whole HUD."], {
    companion("window", "bgFromSkin", L["Use the skin's background"],
        L["Fill the DPS HUD in the skin's own color. Background color is not read while this is on. Default: on."]) })
at(TAB.window, L["Border"])
colorPair("window", "border", L["Border color"], L["The edge around the whole HUD."], {
    companion("window", "borderFromSkin", L["Use the skin's color"],
        L["Draw the DPS HUD's edge in the skin's own color. Border color is not read while this is on. Default: on."]) })
at(TAB.window, L["Position"])
row("position.point", { type = "string", label = L["Anchor point"], values = POINTS, validate = POINT_OK, startsLine = true,
    tooltip = L["The point of the DPS HUD pinned to the screen. Default: Top right."] })
row("position.relPoint", { type = "string", label = L["Relative point"], values = POINTS, validate = POINT_OK,
    tooltip = L["The point of the screen the DPS HUD is pinned to. Default: Top right."] })
block(H.PositionBlock({ prefix = "hud.", page = PAGE, group = group, subgroup = subgroup,
    keys = { x = "position.x", y = "position.y" }, defaults = { x = D.position.x, y = D.position.y },
    tooltips = { x = L["Horizontal offset of the HUD from its point, in pixels. Dragging the title bar sets it too."],
                 y = L["Vertical offset of the HUD from its point, in pixels. Dragging the title bar sets it too."] } }))
at(TAB.window, L["Layer"])
row("window.strata", { type = "string", label = L["Frame strata"], values = STRATAS, validate = STRATA_OK,
    startsLine = true, tooltip = H.StrataTooltip(STRATA) .. " " .. L["Default: Medium."] })
row("window.alpha", { type = "number", label = L["HUD opacity"], min = 0.1, max = 1, step = 0.05, isPercent = true,
    tooltip = L["Opacity of the whole DPS HUD. Default: 100%. Multiplied by Master opacity on the General page > Master controls."] })

-- One running order, so a composed block (which numbers its own rows) sorts where it is declared.
for i, r in ipairs(out) do r.order = i end
NS.RegisterSchemaRows(out)

NS.RegisterTabbedPage({
    key             = PAGE,
    title           = L["DPS HUD"],
    panelName       = "CombatTrailHudPanel",
    defaultsTooltip = L["Restore every DPS HUD setting on this profile to its addon default."],
})
