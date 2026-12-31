local _, NS = ...
-- settings/History.lua — the History page (spec §5, §7 and §8, the mockup's History tabs, plan Task
-- 4.5; race plan Tasks A2 and C2): six tabs in strip order. Recording filters holds what a fight must pass to be stored
-- (modules/Filters.lua: `history.minLength`, `history.bossesOnly`, one `history.content.<kind>` per
-- content kind this client has). History (internal key `retention`, plan decision D6) holds how long
-- and how many are kept (modules/Retention.lua and modules/Bests.lua: `history.days`,
-- `history.keepBests`, `history.maxFights`), then the stored count and size, then Purge history…
-- last. Results window holds the window's scale and its list's row height (Size), whether it closes
-- when combat starts and whether Share appends the talents link (Behavior), and how the ability
-- timeline's By ability lanes draw a cast (`results.scale`, `results.rowHeight`, `results.closeInCombat`, `results.shareTalents`,
-- `results.timelineMarks`). Usage holds the "never show" list
-- (`global.usage.hidden`), drawn as the library's ID list. Training dummies holds the player's own
-- dummies (`dummies.custom`, modules/Dummies.lua) on both clients: Add your target, the library's ID
-- list, one checkbox per built-in (none on WoW Forever, whose seed is empty) and the list's reset.
-- New-best toast (modules/BestToast.lua) holds the alert for a new best: a fight's on both clients
-- (`toast.fights`) and a race's on Retail only (`toast.races`, race plan ruling X19: the section is on a
-- page both clients have, with only the races row Retail's), its sound and which one, how long it
-- stays and its scale, then *Test toast*.
--
-- NOT ROWS: `results.view` (the filters, the grouping and the sort Save view captures) and
-- `results.window` (the place and size the drag and the grip set, and the fold the arrow sets) and
-- `results.columns` (the widths a column header's edge was dragged to) are
-- window state, architecture-§5's named non-setting state (a remembered view, geometry only a drag or
-- a resize determines): no control here sets them, so no row addresses them, and Save view and the
-- drag keep writing them whole. The mockup's Default grouping, Default date range and Open on current
-- character are therefore the window's own Save view.
--
-- CLIENTS (clients-§4): the content rows are built from the profile's defaults, whose Mythic+, delve
-- and arena keys are ABSENT on WoW Forever, and each Retail-only row is declared `clients = { "retail" }`.
-- No label or tooltip on WoW Forever names a Retail-only feature, or a specialization: there the
-- predominant talent tree stands in for the spec, and the words name a talent tree (v0.2 plan D11).
--
-- WRITES: every row writes through the seam (NS.SetByPath). Filters and Retention read their keys at
-- call time; the Results window answers `results.scale`, `results.rowHeight` and
-- `results.timelineMarks` off SETTINGS_CHANGED (modules/Results.lua), so no row carries an onChange.

local L = NS.L
local PAGE = "history"
local D = NS.defaults.profile

--- The six tabs, by the plan's key, in strip order.
NS.HISTORY_TAB_ORDER = { "recording", "retention", "results", "usage", "dummies", "toast" }
NS.HISTORY_TABS = {
    recording = L["Recording filters"], retention = L["History"], results = L["Results window"], usage = L["Usage"],
    dummies = L["Training dummies"], toast = L["New-best toast"],
}
local TAB = NS.HISTORY_TABS

local HistoryPage = {}
NS.HistoryPage = HistoryPage

local RETAIL = { "retail" }

-- ── the rows ───────────────────────────────────────────────────────────────────────────────────

-- A whole number from `lo` to `hi`, the slider's range (the seam does not clamp a typed value).
local function whole(lo, hi)
    return function(v)
        return type(v) == "number" and v >= lo and v <= hi and v == math.floor(v)
    end
end

local function within(lo, hi)
    return function(v) return type(v) == "number" and v >= lo and v <= hi end
end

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

-- A row at profile path `path`, its default read from the profile's defaults.
local function row(path, t)
    t.path, t.page, t.group, t.subgroup = path, PAGE, group, subgroup
    t.default = read(D, path)
    out[#out + 1] = t
    return t
end

-- The content kinds, in modules/Identity.lua's order, each with its label, its tooltip and its clients.
local CONTENT = {
    { "raid", L["Raids"],
      L["Store the fights you have in raids. Off, they still show on the DPS HUD. Default: on."] },
    { "dungeon", L["Dungeons"],
      L["Store the fights you have in dungeons. Off, they still show on the DPS HUD. Default: on."] },
    { "mplus", L["Mythic+ dungeons"],
      L["Store the fights you have in Mythic+ dungeons. Off, they still show on the DPS HUD. Default: on."], RETAIL },
    { "delve", L["Delves"],
      L["Store the fights you have in delves. Off, they still show on the DPS HUD. Default: on."], RETAIL },
    { "bg", L["Battlegrounds"],
      L["Store the fights you have in battlegrounds. Off, they still show on the DPS HUD. Default: on."] },
    { "arena", L["Arenas"],
      L["Store the fights you have in arenas. Off, they still show on the DPS HUD. Default: on."], RETAIL },
    { "world", L["Open world"],
      L["Store the fights you have in the open world. Off, they still show on the DPS HUD. Default: on."] },
    { "dummy", L["Training dummies"],
      L["Store the fights you have on training dummies. Off, they still show on the DPS HUD. Default: on."] },
    { "scenario", L["Scenarios"],
      L["Store the fights you have in scenarios. Off, they still show on the DPS HUD. Default: on."] },
}

-- Recording filters
at(TAB.recording, L["Which fights"])
row("history.minLength", { type = "number", label = L["Minimum fight length (seconds)"], min = 0, max = 300, step = 5,
    validate = whole(0, 300), startsLine = true,
    tooltip = L["A shorter fight shows on the DPS HUD but is not stored. Default: %d seconds."]
        :format(D.history.minLength) })
row("history.bossesOnly", { type = "bool", label = L["Bosses only"],
    tooltip = L["Store boss encounters only. Everything else still shows on the DPS HUD. Default: off."] })

at(TAB.recording, L["Content to store"])
for i, c in ipairs(CONTENT) do
    if D.history.content[c[1]] ~= nil then
        row("history.content." .. c[1], { type = "bool", label = c[2], clients = c[4], startsLine = i % 2 == 1,
            tooltip = c[3] })
    end
end

-- The History tab (options-ui-§21's data-lifetime family: how long, then the readout, then the purge last)
at(TAB.retention, nil)
row("history.days", { type = "number", label = L["Keep history for (days, 0 = forever)"], min = 0, max = 365, step = 1,
    validate = whole(0, 365), startsLine = true,
    tooltip = L["Stored fights older than this many days are removed, at login and once a day. 0 keeps every fight. Default: 90 days."] })
row("history.keepBests", { type = "bool", label = L["Never purge a fight that holds a best"],
    tooltip = NS.Compat.ForClient(RETAIL)
        and L["Keep a fight of any age while it is your best: your top DPS for one character and spec on one target at one difficulty. Default: on."]
        or L["Keep a fight however old it is while it is your best on its board: your top DPS for one character and talent tree on one encounter or target at one difficulty. Default: on."] })
row("history.maxFights", { type = "number", label = L["Maximum stored fights (0 = no limit)"], min = 0, max = 1000, step = 50,
    validate = whole(0, 1000), startsLine = true,
    tooltip = L["The most fights kept; past it, the oldest go first. A fight kept by Never purge a fight that holds a best is not counted. Default: 500."] })

-- Results window
at(TAB.results, L["Size"])
row("results.scale", { type = "number", label = L["Window scale"], min = 0.5, max = 2, step = 0.05, isPercent = true,
    validate = within(0.5, 2), startsLine = true,
    tooltip = L["Scales the Results window, and the ability timeline, gear view and compare that open over it. Default: 100%. Multiplied by Master scale on the General page > Master controls."] })
row("results.rowHeight", { type = "number", label = L["Row height (px)"],
    min = NS.ResultsTable.ROW_H_MIN, max = NS.ResultsTable.ROW_H_MAX, step = 1,
    validate = whole(NS.ResultsTable.ROW_H_MIN, NS.ResultsTable.ROW_H_MAX),
    tooltip = L["Height of each row in the list of fights, in pixels. Default: 18 px."] })
at(TAB.results, L["Behavior"])
row("results.closeInCombat", { type = "bool", label = L["Close when combat starts"], startsLine = true,
    tooltip = L["Close the Results window, and what is open over it, when you enter combat. Opened again mid-fight, it stays until the next pull. Default: on."] })
row("results.shareTalents", { type = "bool", label = L["Include talents link when sharing"], startsLine = true,
    tooltip = L["Add a link to the fight's talents to the line you share. If both do not fit in one chat message, the link follows as a second one. Default: on."] })
-- The ability timeline (v0.2 Task D1, modules/Results_TimelineMarks.lua): how By ability draws each
-- cast, its ability's icon or a thin tick, in its caster's color either way. The timeline's two words
-- on the By ability heading line write the same row.
at(TAB.results, L["Ability timeline"])
row("results.timelineMarks", { type = "string", label = L["Casts in By ability"], startsLine = true,
    values = { { value = "icon", text = L["Ability icons"] }, { value = "tick", text = L["Tick lines"] } },
    validate = function(v) return NS.ResultsTimeline.MARK_MODES[v] == true end,
    tooltip = L["How the ability timeline's By ability view draws each cast. The timeline's Icons and Ticks words do the same. Default: Ability icons."] })

-- Usage: the "never show" list (modules/Usage.lua, spec §7). One plain string of item IDs written
-- WHOLE through the seam (a value, architecture-§5), so the CLI's get, set and reset and the page's
-- Defaults reach it like any row. Global, as the fight store it filters is. The row carries
-- skipRender: the tab draws it as the library's ID list (afterUsage). The page's Defaults empties it,
-- as DPS Race's does, and its tooltip says so first.
at(TAB.usage, nil)
out[#out + 1] = {
    path = NS.Usage.HIDDEN_PATH, page = PAGE, group = TAB.usage, type = "string", skipRender = true,
    label = L["Hidden items"], default = NS.defaults.global.usage.hidden,
    validate = function(v) return NS.Usage.ParseHidden(v) ~= nil end,
    normalize = function(v) return NS.Usage.NormalizeHidden(v) end,
    tooltip = L["Account-wide: shared by every profile. Item IDs, comma-separated, that the Results window's Usage never lists, on any fight. A fight that used one still records it, so taking it off the list brings it back."],
}
-- The hidden buffs (CombatTrail #13), beside the hidden items: spell IDs, the same shape and seam.
out[#out + 1] = {
    path = NS.Usage.HIDDEN_SPELLS_PATH, page = PAGE, group = TAB.usage, type = "string", skipRender = true,
    label = L["Hidden buffs"], default = NS.defaults.global.usage.hiddenSpells,
    validate = function(v) return NS.Usage.ParseHidden(v) ~= nil end,
    normalize = function(v) return NS.Usage.NormalizeHidden(v) end,
    tooltip = L["Account-wide: shared by every profile. Buff spell IDs, comma-separated, that the Results window's Usage never lists, on any fight. A fight that had one still records it, so taking it off the list brings it back."],
}

-- Training dummies: the player's own list (modules/Dummies.lua, race plan Task A2). One plain string
-- written WHOLE through the seam, as the hidden items are, so the CLI and the page's Defaults reach it;
-- per profile. The row carries skipRender: the tab draws it (afterDummies). Both clients.
at(TAB.dummies, nil)
out[#out + 1] = {
    path = NS.Dummies.PATH, page = PAGE, group = TAB.dummies, type = "string", skipRender = true,
    label = L["Your training dummies"], default = NS.Dummies.DEFAULT,
    validate = function(v) return NS.Dummies.Parse(v) ~= nil end,
    normalize = function(v) return NS.Dummies.Normalize(v) end,
    tooltip = L["The creatures this profile counts as training dummies, and any built-in it switches off: id:category entries and -id, comma-separated. A fight on one is stored as a Training dummies fight."],
}

-- New-best toast (race plan Task C2, modules/BestToast.lua): which new bests toast, then its sound
-- and which one, how long it stays and its scale. Duration and sound are read as each toast shows,
-- so they need no reaction; the scale re-anchors a shown toast. Its place is *Test toast*'s (drag the
-- sample there), stored outside the seam (`toast.point`).
at(TAB.toast, nil)
if NS.Compat.ForClient(RETAIL) then
    row("toast.races", { type = "bool", label = L["Toast a race's new best"], clients = RETAIL, startsLine = true,
        tooltip = L["Show a toast near the top of the screen when a race sets a new best. The first race on a dummy and length shows none. Default: on."] })
end
row("toast.fights", { type = "bool", label = L["Toast a fight's new best"], startsLine = true,
    tooltip = NS.Compat.ForClient(RETAIL)
        and L["Show a toast near the top of the screen when a stored fight sets a new best. The first fight on a target shows none. Default: off."]
        or L["When a stored fight sets a new best on its board (character and talent tree on one boss or target at one difficulty), a toast near the top of the screen says by how much. A board's first fight has nothing to beat and shows none. Default: off."] })
row("toast.sound", { type = "bool", label = L["Play a sound"], startsLine = true,
    tooltip = L["Play a sound as the toast appears. Default: on."] })
-- Which sound: gray while Play a sound is off (options-ui-§32). Free of `validate`: a
-- key a media pack dropped still reads, and plays Default (BestToast.SoundFile).
row("toast.soundKey", { type = "string", label = L["Sound"], dialogControl = "Ka0sMedia_Sound",
    disabledIf = function() return NS.GetSetting("toast.sound") == false end,
    values = function() return NS.BestToast.SoundValues() end,
    tooltip = L["Which sound the toast plays. Default is the game's alert. Default: Default. Needs Play a sound."] })
row("toast.duration", { type = "number", label = L["Toast duration (seconds)"], min = 3, max = 30, step = 1,
    validate = whole(3, 30), startsLine = true,
    tooltip = L["How long the toast stays, in seconds. It waits while the mouse is over it, and its X or a right-click closes it. Default: 10 seconds."] })
row("toast.scale", { type = "number", label = L["Toast scale"], min = 0.5, max = 2, step = 0.05, isPercent = true,
    validate = within(0.5, 2), onChange = function() NS.BestToast.Refresh() end,
    tooltip = L["Scales the toast. Default: 100%."] })

for i, r in ipairs(out) do r.order = i end
NS.RegisterSchemaRows(out)

-- ── the History tab's readout and act ───────────────────────────────────────────────────────────

local KB, MB = 1024, 1024 * 1024

--- About `bytes`, in words: "512 bytes", "2.0 KB", "3.1 MB".
function HistoryPage.SizeText(bytes)
    bytes = tonumber(bytes) or 0
    if bytes < KB then return L["%d bytes"]:format(bytes) end
    if bytes < MB then return L["%.1f KB"]:format(bytes / KB) end
    return L["%.1f MB"]:format(bytes / MB)
end

local repaint   -- the page's repaint, below: a stepped size count lands through it

--- "Stored now: 142 fights, about 640.0 KB of saved variables." With the size still being counted
--- (a cold store, Retention.StoreBytes): "Stored now: 142 fights, counting…", and the page repaints
--- when the count lands.
function HistoryPage.StoredLine()
    local n = NS.Recorder.Count()
    local bytes = NS.Retention.StoreBytes(function() if repaint then repaint() end end)
    if bytes == nil then
        if n == 1 then return L["Stored now: 1 fight, counting\226\128\166"] end
        return L["Stored now: %d fights, counting\226\128\166"]:format(n)
    end
    local size = HistoryPage.SizeText(bytes)
    if n == 1 then return L["Stored now: 1 fight, about %s of saved variables."]:format(size) end
    return L["Stored now: %d fights, about %s of saved variables."]:format(n, size)
end

--- The Purge history… tooltip (one function, so a suite reads the words the button carries).
function HistoryPage.PURGE_TOOLTIP()
    return L["Remove now the stored fights these settings no longer keep, as the purge at login does. Asks for confirmation."]
end

HistoryPage.POPUP = "COMBATTRAIL_PURGE_FIGHTS"

StaticPopupDialogs[HistoryPage.POPUP] = {
    text         = L["Remove the stored fights that Keep history for and Maximum stored fights no longer keep? This cannot be undone."],
    button1      = L["Remove"],
    button2      = L["Cancel"],
    timeout      = 0,
    whileDead    = true,
    hideOnEscape = true,
    -- Refused in combat here as on the press (options-ui-§2): the popup can be accepted mid-pull.
    OnAccept     = function()
        if NS.Helpers.RefuseInCombat("purge", "history") then return end
        NS.Retention.OnVerb()
    end,
}

--- Purge history…: asks first, through the one popup, and not in combat (the library's refusal,
--- options-ui-§2). The answer runs `/ct purge`'s purge.
function HistoryPage.ConfirmPurge()
    if NS.Helpers.RefuseInCombat("purge", "history") then return nil end
    return StaticPopup_Show(HistoryPage.POPUP)
end

-- After the History tab's rows: the readout, then Purge history… as the tab's last act, with no heading over
-- it (options-ui-§7, §21).
local function afterRetention(ctx)
    local H = NS.Helpers
    H.TextRow(ctx, HistoryPage.StoredLine(), { gapBelow = true })
    H.InlineButtonPair(ctx, {
        text    = L["Purge history\226\128\166"],
        tooltip = HistoryPage.PURGE_TOOLTIP(),
        onClick = function() HistoryPage.ConfirmPurge() end,
    })
end

-- Before the Recording filters' rows: what they decide.
local function beforeRecording(ctx)
    NS.Helpers.TextRow(ctx, L["Every fight is tracked live on the DPS HUD. A fight is stored only when it passes all of these."], { gapBelow = true })
end

-- The Usage tab's list: a blurb, then the library's ID list (an add box over one line per hidden
-- item, each with its X). The widget never writes: Usage.Hide and Usage.Unhide write the whole value.
local function afterUsage(ctx)
    local H = NS.Helpers
    H.TextRow(ctx, L["Items the Results window's Usage never lists, on any fight. Right-click an item in a fight's Usage edit to add it here."], { gapBelow = true })
    H.IdList(ctx, {
        kind        = "item",
        label       = L["Hide an item"],
        tooltip     = L["An item ID, a shift-clicked item link, or the name of an item a fight listed."],
        emptyText   = L["No item is hidden."],
        entries     = function()
            local list = {}
            for i, id in ipairs(NS.Usage.HiddenList()) do list[i] = { id = id } end
            return list
        end,
        candidates  = function() return NS.Usage.KnownItems() end,
        onAdd       = function(id) NS.Usage.Hide(id) end,
        onRemove    = function(id) NS.Usage.Unhide(id) end,
        removeStyle = "icon",
        columns     = 2,
    })
    -- The buffs (CombatTrail #13): world, camp, zone and event buffs Usage lists by their spell.
    H.TextRow(ctx, L["Buffs the Results window's Usage never lists, on any fight. Right-click a buff in a fight's Usage edit to add it here."], { gapBelow = true })
    H.IdList(ctx, {
        kind        = "spell",
        label       = L["Hide a buff"],
        tooltip     = L["A spell ID, a shift-clicked spell link, or the name of a buff a fight listed."],
        emptyText   = L["No buff is hidden."],
        entries     = function()
            local list = {}
            for i, id in ipairs(NS.Usage.HiddenSpellList()) do list[i] = { id = id } end
            return list
        end,
        candidates  = function() return NS.Usage.KnownSpells() end,
        onAdd       = function(id) NS.Usage.HideSpell(id) end,
        onRemove    = function(id) NS.Usage.UnhideSpell(id) end,
        removeStyle = "icon",
        columns     = 2,
    })
end

-- The Training dummies tab's body, after its one skipRender row: a blurb, Add your target, the
-- library's ID list over the player's own dummies (an add box for a creature ID or a captured name, the
-- X takes one off), one checkbox per built-in (clear it to switch it off), then the list's own reset.
-- Nothing here writes a path: Dummies' writes write the whole row.
local DUMMY_KIND = {
    noun = "creature", plural = "creatures",
    resolve = function(text) return NS.Dummies.Resolve(text) end,
    info = function(id) return NS.Dummies.NameOf(id) end,
}

local function ownDummies()
    local list = {}
    for _, e in ipairs(NS.Dummies.Entries()) do
        if not e.hidden then
            list[#list + 1] = { id = e.id, suffix = L["\194\183 %s"]:format(NS.Dummies.Label(e.category)) }
        end
    end
    return list
end

-- The built-ins, ascending by creature ID (none on WoW Forever).
local function builtInIds()
    local ids = {}
    for id in pairs(NS.DUMMY_SEED) do ids[#ids + 1] = id end
    table.sort(ids)
    return ids
end

--- Add your target: capture it and count it as a dummy (single target, or the built-in switched back
--- on), in `/ct dummy add`'s words: what changed, that nothing did, or why there is no creature.
function HistoryPage.AddTargetDummy()
    NS.Dummies.AddTarget()
end

local function builtInBoxes(ctx)
    local H, Dum = NS.Helpers, NS.Dummies
    local ids = builtInIds()
    if #ids == 0 then return end
    H.TextRow(ctx, L["Built-in training dummies. Clear one to stop counting it as a dummy."], { gapBelow = true })
    for _, id in ipairs(ids) do
        local d = Dum.BuiltIn(id)
        H.SessionCheckbox(ctx, nil, 1, {
            label   = L["%s (%d) \194\183 %s"]:format(d.name, id, Dum.Label(d.category)),
            tooltip = L["Count this built-in as a training dummy. Cleared, a fight on it is stored as open world."],
            get     = function() return Dum.Lookup(id) ~= nil end,
            set     = function(on) if on then Dum.Add(id) else Dum.Remove(id) end end,
        })
    end
end

local function afterDummies(ctx)
    local H, Dum = NS.Helpers, NS.Dummies
    H.TextRow(ctx, L["Your own training dummies: a fight on one is stored as a Training dummies fight. Target a dummy and click Add your target, or type /ct dummy add; either saves what the game says about it."], { gapBelow = true })
    H.InlineButtonPair(ctx, {
        text    = L["Add your target"],
        tooltip = L["Count your target as a training dummy (single target; /ct dummy add <category> gives another) and save what the game says about it: its level, health, zone and where you stand. A built-in that is switched off is switched back on."],
        onClick = function() HistoryPage.AddTargetDummy() end,
    })
    H.IdList(ctx, {
        kind        = DUMMY_KIND,
        label       = L["Add a creature"],
        tooltip     = L["A creature ID, or the name of a creature you captured. It is counted as single target."],
        emptyText   = L["No training dummies of your own yet."],
        entries     = ownDummies,
        onAdd       = function(id) Dum.Add(id) end,
        onRemove    = function(id) Dum.Remove(id) end,
        removeStyle = "icon",
    })
    builtInBoxes(ctx)
    H.InlineButtonPair(ctx, {
        text    = L["Reset list"],
        tooltip = L["Remove your own training dummies, and switch back on any built-in you switched off. Stored fights are not touched."],
        onClick = function() Dum.Defaults() end,
    })
end

-- After the toast's rows: a sample toast, run as a real one is (options-ui-§21's *Test <thing>*).
local function afterToast(ctx)
    NS.Helpers.InlineButtonPair(ctx, {
        text    = L["Test toast"],
        tooltip = L["Show a sample new-best toast with the duration, sound and scale above. Drag it to place it while it shows; Reset position, on the General page > Master controls, puts it back."],
        onClick = function() NS.BestToast.Test() end,
    })
end

NS.RegisterTabbedPage({
    key             = PAGE,
    title           = L["History"],
    panelName       = "CombatTrailHistoryPanel",
    defaultsTooltip = L["Restore every History setting on this profile to its addon default, your training dummies among them, and empty the account-wide hidden items and hidden buffs. Stored fights are not touched."],
    afterGroup      = { [TAB.retention] = afterRetention, [TAB.usage] = afterUsage, [TAB.dummies] = afterDummies,
                        [TAB.toast] = afterToast },
    beforeGroup     = { [TAB.recording] = beforeRecording },
})

-- The stored count repaints when the store changes, the hidden-items list when it changes from
-- anywhere (the detail's right-click, `/ct set` or `reset`), and the training dummies when they change
-- (`/ct dummy`, `/ct set`) or the profile does (another profile, another list); a hidden page is only
-- flagged, and repaints on its next show (the library's RefreshPanel).
repaint = function()
    local ctx = NS.pageCtx[PAGE]
    if ctx and NS.Helpers.RefreshPanel then NS.Helpers.RefreshPanel(ctx, true) end
end

do
    local bus = NS.NewBusTarget()
    if bus then
        bus:RegisterMessage(NS.MSG.FIGHTS_CHANGED, repaint)
        bus:RegisterMessage(NS.MSG.FIGHT_SAVED, repaint)
        bus:RegisterMessage(NS.MSG.SETTINGS_CHANGED, function(_, path)
            if path == NS.Usage.HIDDEN_PATH or path == NS.Usage.HIDDEN_SPELLS_PATH or path == NS.Dummies.PATH
                    or path == "profile" then
                repaint()
            end
        end)
    end
end
