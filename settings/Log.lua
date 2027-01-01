local _, NS = ...
-- settings/Log.lua — the Combat Sequence page (CombatTrail #11, plan item CL-11c2; the spec's addendum,
-- *Settings*; the Combat Log until CSEQ-2, page key `sequence`): seven tabs over every `sequence.*` key a
-- player chooses, in strip order General (internal key `sequence`: the master switch unheaded, then
-- Where it shows, the sequence open now and where it lives; the open at each fight's start is the DPS
-- HUD's, LG22, R4-CT-08), Docked drawer (its filter chips, its rows), Detached window (Rows: its filter
-- chips and rows; Lock, scale and opacity; a standalone window, owner feedback item 11, so no attach,
-- side, HUD-height match or pin), Order and display (the sort and the display throttle, the rows' text
-- size and height, the time and the columns, and Color-blind safety's row washes; the who colors went,
-- LG27, R4-CT-08), What to show (the live views' categories, the auto attacks), Storage (a sequence with
-- each fight unheaded, the limits, the categories saved) and Results window (internal key `results`:
-- the Combat Sequence section's chips, the jump to the Timeline; the same window History > Results
-- window sets). Settings rework 2026-12-09 folded the one-row Colors tab into Order and display. The keys are
-- modules/CombatLog.lua's, modules/LogTable.lua's, modules/LogTable_View.lua's, modules/Hud_Log.lua's,
-- modules/LogWindow.lua's and modules/Results_Log.lua's (defaults/Profile.lua).
--
-- `sequence.window.folded`, the window's minimize mark's state (WowAddonStandards#31), is a skipRender row:
-- the mark is its control, and the Detached window tab's Defaults expands the window.
--
-- NOT HERE: `sequence.window.position`, `sequence.window.width` and `sequence.window.height`, the detached window's
-- geometry, which only its drag and its grip choose (written raw, as the Race window's own place is).
--
-- WRITES: every row writes through the seam (NS.SetByPath), whose SETTINGS_CHANGED on a `sequence.` path
-- the drawer (a HUD refresh), the detached window (a relayout) and the Results Combat Sequence section (a redraw)
-- answer, so no row carries an onChange. A fight freezes its Storage settings at its start, so a
-- change there takes hold from the next fight (CombatLog's capture).

local L = NS.L
local PAGE = "sequence"
local D = NS.defaults.profile.sequence
local LOG = NS.Constants.LOG

--- The seven tabs, by key, in strip order.
NS.LOG_TAB_ORDER = { "sequence", "drawer", "window", "display", "show", "store", "results" }
NS.LOG_TABS = {
    sequence = L["General"], drawer = L["Docked drawer"], window = L["Detached window"],
    display = L["Order and display"], show = L["What to show"], store = L["Storage"],
    results = L["Results window"],
}
local TAB = NS.LOG_TABS

-- An aura row's tooltip: what it changes, WoW Forever's aura note where there is one (R5-CT-07), then
-- `tail`, its default and what it needs (options-ui-§32).
local function auraTip(text, key, tail)
    local note = NS.LogTable.AuraNote(key)
    return text .. " " .. (note and (note .. " ") or "") .. tail
end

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

local HOMES, HOME_OK = choices("docked", L["Docked in the DPS HUD"], "detached", L["In its own window"])
local SORTS, SORT_OK = choices("newest", L["Newest first"], "oldest", L["Oldest first"])
local THROTTLES, THROTTLE_OK = choices(
    "instant", L["Instant"], "every", L["One row at a time"], "batch", L["In batches"])
local TIMES, TIME_OK = choices("pull", L["From the pull"], "clock", L["Clock time"])

-- ── the rows ───────────────────────────────────────────────────────────────────────────────────

local function read(t, key)
    for part in key:gmatch("[^.]+") do
        if type(t) ~= "table" then return nil end
        t = t[part]
    end
    return t
end

local out = {}
local group, subgroup
local function at(g, s) group, subgroup = g, s end

-- A hand row: `key` relative to `sequence.`, its default read from the profile's defaults.
local function row(key, t)
    t.path, t.page, t.group, t.subgroup = "sequence." .. key, PAGE, group, subgroup
    t.default = read(D, key)
    out[#out + 1] = t
    return t
end

local function on(path) return NS.GetSetting(path) ~= false end

-- The gray-outs under the two master switches (options-ui-§32). Storage's rows need the sequence
-- itself too: with it off nothing is recorded, so nothing is saved.
local function sequenceOff() return not on("sequence.enabled") end
local function savingOff() return sequenceOff() or not on("sequence.store.enabled") end

-- General: the master switch unheaded (options-ui-§7), then Where it shows
at(TAB.sequence, nil)
row("enabled", { type = "bool", label = L["Enable the Combat Sequence"], startsLine = true,
    tooltip = L["Turn the Combat Sequence on. While it is off, no sequence is recorded or saved, and its control on the DPS HUD is hidden. Default: on."] })
at(TAB.sequence, L["Where it shows"])
row("drawer.shown", { type = "bool", label = L["Show the Combat Sequence"], startsLine = true,
    disabledIf = sequenceOff,
    tooltip = L["Open the Combat Sequence, docked in the DPS HUD or in its own window. Its control on the HUD and /ct sequence do the same. Default: on. Needs Enable the Combat Sequence."] })
row("home", { type = "string", label = L["Combat Sequence location"], values = HOMES, validate = HOME_OK, startsLine = true,
    disabledIf = sequenceOff,
    tooltip = L["Docked: under the DPS HUD's spell rows, at the HUD's width. In its own window: a wider window with an Info column. The detach and dock marks do the same. Default: Docked in the DPS HUD. Needs Enable the Combat Sequence."] })

-- Docked drawer: one subject, so no subsection
at(TAB.drawer, nil)
row("drawer.chips", { type = "bool", label = L["Show the filter chips"], startsLine = true,
    tooltip = L["Show the Casts, Pet, Buffs and Debuffs chips under the drawer's heading. The eye in the heading does the same. Default: off."] })
row("drawer.rows", { type = "number", label = L["Rows shown"], min = NS.HudLog.MIN_ROWS, max = NS.HudLog.MAX_ROWS,
    step = 1, startsLine = true,
    tooltip = L["How many events the drawer shows; older ones scroll with the mouse wheel. Dragging the DPS HUD's corner sets it too. Default: 5."] })

-- Detached window
at(TAB.window, L["Rows"])
row("window.chips", { type = "bool", label = L["Show the filter chips"], startsLine = true,
    tooltip = L["Show the Casts, Pet, Buffs and Debuffs chips under the window's status line. The eye on the title bar does the same. Default: off."] })
row("window.fill", { type = "bool", label = L["Fill the window with rows"], startsLine = true,
    tooltip = L["Show as many events as the window's height holds. Off, the window is as tall as Rows shown needs. Default: on."] })
row("window.rows", { type = "number", label = L["Rows shown"], min = NS.LogWindow.MIN_ROWS, max = NS.LogWindow.MAX_ROWS,
    step = 1, disabledIf = function() return on("sequence.window.fill") end,
    tooltip = L["How many events the window shows. Default: 12. Needs Fill the window with rows off."] })
at(TAB.window, L["Lock, scale and opacity"])
row("window.locked", { type = "bool", label = L["Lock this window"], startsLine = true,
    tooltip = L["Stop this window being dragged or resized. Lock frame on the General page > Master controls locks it too. Default: off."] })
row("window.scale", { type = "number", label = L["Window scale"], min = 0.5, max = 2, step = 0.05, isPercent = true,
    startsLine = true,
    tooltip = L["Scales the Combat Sequence window, its text included. Default: 100%. Multiplied by Master scale on the General page > Master controls."] })
row("window.alpha", { type = "number", label = L["Window opacity"], min = 0.1, max = 1, step = 0.05, isPercent = true,
    tooltip = L["Opacity of the Combat Sequence window, its text included. Default: 100%. Multiplied by Master opacity on the General page > Master controls."] })
row("window.folded", { type = "bool", label = L["Minimized"], skipRender = true })

-- Order and display
at(TAB.display, L["Order"])
row("view.sort", { type = "string", label = L["Sort order"], values = SORTS, validate = SORT_OK, startsLine = true,
    tooltip = L["Whether the newest event is at the top or the bottom. Clicking the Time header does the same. Default: Newest first."] })
row("view.throttle", { type = "string", label = L["Show new rows"], values = THROTTLES, validate = THROTTLE_OK,
    startsLine = true,
    tooltip = L["How new events appear in the drawer and the window. Instant: at once. One row at a time, or In batches: after each New row interval. Every event is still recorded and saved. Default: Instant."] })
row("view.throttleMs", { type = "number", label = L["New row interval (ms)"], min = 50, max = 1000, step = 10,
    disabledIf = function() return NS.GetSetting("sequence.view.throttle") == "instant" end,
    tooltip = L["How often a new row, or a batch of rows, appears. Default: 250 ms. Needs Show new rows other than Instant."] })
at(TAB.display, L["Size"])
row("view.fontSize", { type = "number", label = L["Font size"], min = NS.LogTable.FONT_MIN, max = NS.LogTable.FONT_MAX,
    step = 1, startsLine = true,
    tooltip = L["Height of the events' text, in points. Larger text widens the columns. Default: 10."] })
row("view.rowHeight", { type = "number", label = L["Row height (px)"], min = NS.LogTable.ROW_H_MIN,
    max = NS.LogTable.ROW_H_MAX, step = 1,
    tooltip = L["Height of each event's row, in pixels. Default: 14 px."] })
at(TAB.display, L["Columns"])
row("view.timeFormat", { type = "string", label = L["Time format"], values = TIMES, validate = TIME_OK, startsLine = true,
    tooltip = L["What the Time column shows. From the pull: seconds since the fight started. Clock time: the time of day. Default: From the pull."] })
row("view.columns.info", { type = "bool", label = L["Show the Info column"], startsLine = true,
    tooltip = L["Show the Info column, which says when a cast was interrupted. It draws in the detached window and in a fight's detail, where there is room. Default: on."] })
row("view.columns.spell", { type = "bool", label = L["Show the Spell column"], startsLine = true,
    tooltip = L["Show the Spell column, with each spell's icon and name. Default: on."] })
at(TAB.display, L["Color-blind safety"])
row("view.washes", { type = "bool", label = L["Tint rows"], startsLine = true,
    tooltip = L["Tint the rows of new debuffs and of long-cooldown casts. Off, every row has the plain stripe. Default: on."] })

-- What to show: one subject, so no subsection
at(TAB.show, nil)
row("show.casts", { type = "bool", label = L["Your casts"], startsLine = true,
    tooltip = L["Show the spells you cast. Default: on."] })
row("show.petCasts", { type = "bool", label = L["Your pet's casts"],
    tooltip = L["Show the spells your pet casts. Default: on."] })
row("show.playerBuffs", { type = "bool", label = L["Buffs on you"], startsLine = true,
    tooltip = auraTip(L["Show the buffs you gain, and when each one ends."], "playerBuffs", L["Default: on."]) })
row("show.playerDebuffs", { type = "bool", label = L["Debuffs on you"],
    tooltip = auraTip(L["Show the debuffs put on you, and when each one ends."], "playerDebuffs", L["Default: on."]) })
row("show.targetDebuffs", { type = "bool", label = L["Your debuffs on your target"], startsLine = true,
    tooltip = auraTip(L["Show the debuffs you put on your target, and when each one ends."], "targetDebuffs", L["Default: on."]) })
row("show.deaths", { type = "bool", label = L["Your death"],
    tooltip = L["Show your death. Default: on."] })
row("show.autoAttacks", { type = "bool", label = L["Auto attacks"], startsLine = true,
    tooltip = L["Show Auto Shot and Shoot among your casts. A saved sequence never keeps them. Default: off."] })

-- Storage: the tab's master switch unheaded (options-ui-§7), then the limits and the categories saved
at(TAB.store, nil)
row("store.enabled", { type = "bool", label = L["Save a sequence with each fight"], startsLine = true,
    disabledIf = sequenceOff,
    tooltip = L["Save each stored fight's Combat Sequence, for its section in the fight's detail. Applies from the next fight. Default: on. Needs Enable the Combat Sequence."] })
at(TAB.store, L["Limits"])
row("store.lines", { type = "number", label = L["Maximum lines per fight"], min = LOG.MIN_PER_FIGHT, max = LOG.MAX_LINES,
    step = 50, startsLine = true, disabledIf = savingOff,
    tooltip = L["The most lines a saved sequence keeps, the newest first. More lines make the saved history larger. Default: 400. Needs Save a sequence with each fight."] })
row("store.fights", { type = "number", label = L["Maximum saved sequences (0 = no limit)"], min = 0,
    max = LOG.MAX_FIGHTS, step = 10, startsLine = true,
    tooltip = L["The most fights that keep their sequence, the newest first. Older fights stay in the history without it. Applied at login, once a day and on /ct purge. Default: 100."] })
at(TAB.store, L["Saved"])
local SAVED = {
    { "casts", L["Your casts"], L["Save your casts with each fight. What to show filters the live views only."] },
    { "petCasts", L["Your pet's casts"],
      L["Save your pet's casts with each fight. What to show filters the live views only."] },
    { "playerBuffs", L["Buffs on you"],
      L["Save the buffs you gain and lose with each fight. What to show filters the live views only."] },
    { "playerDebuffs", L["Debuffs on you"],
      L["Save the debuffs on you with each fight. What to show filters the live views only."] },
    { "targetDebuffs", L["Your debuffs on your target"],
      L["Save your debuffs on your target with each fight. What to show filters the live views only."] },
    { "deaths", L["Your death"], L["Save your death with each fight. What to show filters the live views only."] },
}
for i, c in ipairs(SAVED) do
    row("store.categories." .. c[1], { type = "bool", label = c[2], startsLine = i % 2 == 1 or nil,
        disabledIf = savingOff,
        tooltip = auraTip(c[3], c[1], L["Default: on. Needs Save a sequence with each fight."]) })
end

-- Results window
at(TAB.results, L["Combat Sequence section"])
row("results.jumpToCast", { type = "bool", label = L["Open the Timeline on clicking a cast"], startsLine = true,
    tooltip = L["Clicking a cast in a fight's Combat Sequence section opens the ability timeline at that cast. Default: on."] })
at(TAB.results, L["Chips each fight opens on"])
for i, chip in ipairs(NS.ResultsLog.CHIPS) do
    row("results.chips." .. chip.key, { type = "bool", label = L[chip.label], startsLine = i % 2 == 1 or nil,
        tooltip = auraTip(
            L["Turn the %s chip on when a fight's Combat Sequence section opens. You can still click the chip."]:format(L[chip.label]),
            chip.key, L["Default: on."]) })
end

-- One running order, so a composed block (which numbers its own rows) sorts where it is declared.
for i, r in ipairs(out) do r.order = i end
NS.RegisterSchemaRows(out)

NS.RegisterTabbedPage({
    key             = PAGE,
    title           = L["Combat Sequence"],
    panelName       = "CombatTrailSequencePanel",
    defaultsTooltip = L["Restore every Combat Sequence setting on this profile to its addon default."],
})
