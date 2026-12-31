local _, NS = ...
-- settings/Race.lua — the Race mode page (Race mode spec §8, plan Task B3), Retail only: five tabs in
-- strip order (settings rework 2026-12-09 split the old Race tab). General (internal key `race`) holds
-- the page's history note, then the switch unheaded (`race.enabled`: off stops new races,
-- NS.RaceMode.On()), then Starting a race (the length a race arms at, auto-arm on a training dummy)
-- and Near a training dummy (auto-show, and the DPS HUD opening with it; modules/AutoArm.lua). End of
-- the race (key `finish`) holds the countdown (when the call-out counts, and from what second; its
-- look and voice are the call-out's own settings) and At the buzzer (STOP, the sticky-combat hint's
-- delay). Callout is the library's tab (below). Scoring rules (key `late`) holds When a race is
-- flagged, the rules a new race freezes into its part (grace, restart gap), then the Late-cast ignore
-- list (modules/LateIgnore.lua), read when a race's flags are, drawn as the library's spell ID list.
-- Race window holds the race clock's mode (Clock) and where the window stands (Place): attached
-- beside the DPS HUD, and on which side (Task C1 reads both), and whether, on the left or right, it
-- takes the HUD's height (race window redesign plan Task W4); its width and height, written by its
-- grip, are rows the tab does not draw (skipRender). The Race window's look is the DPS HUD page's
-- appearance blocks (spec §8), so it has no styling rows here; its lock is Master controls' Lock
-- frame (general.locked), as every placed frame's is.
--
-- NOT HERE: the training dummies are the History page's (Task A2), and so is the New-best toast section
-- (Task C2, ruling X19: a fight's toast is on both clients and this page is Retail's, so the section
-- stands on a page both have, with only its races row Retail's).
--
-- CLIENTS (clients-§4). The page is declared `clients = { "retail" }` (the library never builds it on
-- WoW Forever), and its rows are registered only on Retail, each declared retail too: WoW Forever has
-- no row, no `/ct get` path and no label naming Race mode. The race table's shared keys (the length,
-- the scoring rules, the late-cast list) keep their defaults there, as a saved race re-scores on any
-- client (defaults/Profile.lua).
--
-- THE CALL-OUT'S TAB (callout plan rows C5, C11): one "Callout" tab after End of the race,
-- LibKa0s-Callout-1.0's own settings section, drawn by its SettingsTab (a Preview block over the
-- Look and Sound side tabs, BuildSettings' `layout = "side"`) with this addon's Options instance
-- (NS.Helpers) on the host's write route. Its rows are the instance's SchemaRows("callout.",
-- { texts = false }), registered here as this page's rows (so `/ct get|set|list|reset`, the page's
-- Defaults, the global reset and the boot check all reach them), each declared retail like every
-- row here, and skipRender: the section draws its own copy of each, by the same path, read and
-- written through the Options descriptor, so through NS.SetByPath. Every row's group is the one
-- tab's key (`callout`), so the tab takes the group's place in the strip. `texts = false` leaves
-- out the stock texts' words and mutes (owner, 2026-11-14): the words the call-out says are the
-- addon's, so no row, and the seam refuses `callout.texts.*` and `callout.muted.*`. Their AceDB
-- defaults are seeded from the rows, before AceDB:New (the library's docs/api/Callout version 4.5,
-- Adopting it), and the drag's `callout.point` from the instance's default place; that path is the
-- schema's writeThrough (settings/Schema.lua).
--
-- WRITES: every row writes through the seam (NS.SetByPath). The race reads its keys at call time and
-- freezes grace and the restart gap into each race as it arms; a new default length forgets the last
-- one armed (Race.ForgetLength); auto-show, its DPS HUD row, auto-arm and the switch re-sync AutoArm,
-- and the switch going off (or a profile that has it off) cancels a race still armed.
-- The countdown re-arms the race's call-out off its rows' SETTINGS_CHANGED and the buzzer reads its row
-- as it says STOP (modules/Countdown.lua); the Race window reads its keys off SETTINGS_CHANGED (Task C1).

local L = NS.L
local PAGE = "race"
local RETAIL = { "retail" }

if not NS.Compat.ForClient(RETAIL) then return end

local D = NS.defaults.profile

--- The page's own tabs, by key (the strip runs race, finish, the Callout tab, late, window).
NS.RACE_TABS = { race = L["General"], finish = L["End of the race"], late = L["Scoring rules"],
                 window = L["Race window"] }
local TAB = NS.RACE_TABS

local RacePage = {}
NS.RacePage = RacePage

-- ── the rows ───────────────────────────────────────────────────────────────────────────────────

local function within(lo, hi, step)
    return function(v)
        if type(v) ~= "number" or v < lo or v > hi then return false end
        return step == nil or math.abs(v / step - math.floor(v / step + 0.5)) < 1e-6
    end
end

local function oneOf(list)
    local set = {}
    for _, item in ipairs(list) do set[type(item) == "table" and item.value or item] = true end
    return function(v) return set[v] == true end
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

-- A row at profile path `path`, its default read from the profile's defaults, declared retail.
local function row(path, t)
    t.path, t.page, t.group, t.subgroup, t.clients = path, PAGE, group, subgroup, RETAIL
    t.default = read(D, path)
    out[#out + 1] = t
    return t
end

-- A dependent row is gray while the switch at `path` is off (options-ui-§32).
local function off(path) return function() return NS.GetSetting(path) == false end end

local function syncAutoArm() NS.AutoArm.Sync() end

-- The presets a race offers (Race.LENGTHS), as a numeric dropdown: "3:00" for 180.
local LENGTHS = {}
for i, n in ipairs(NS.Race.LENGTHS) do LENGTHS[i] = { value = n, text = NS.Format.Length(n) } end

local CLOCKS = {
    { value = "both", text = L["Elapsed and time left"] },
    { value = "left", text = L["Time left"] },
    { value = "elapsed", text = L["Elapsed"] },
}

local SIDES = {
    { value = "RIGHT", text = L["Right"] }, { value = "LEFT", text = L["Left"] },
    { value = "TOP", text = L["Top"] }, { value = "BOTTOM", text = L["Bottom"] },
}

-- General: the switch first and unheaded (options-ui-§7), then the race's own order.
at(TAB.race, nil)
-- Off: an armed race (no first hit yet) is canceled with it; a race already running runs on to its result.
-- A profile switch, copy or reset that lands on Race mode off does the same (the bus receiver below),
-- so no race starts while Race mode is off.
local function cancelArmedIfOff()
    if not NS.RaceMode.On() and NS.Race.State() == NS.Race.STATE.ARMED then NS.Race.Cancel() end
end

local function onSwitch()
    syncAutoArm()
    cancelArmedIfOff()
end

row("race.enabled", { type = "bool", label = L["Enable Race mode"], startsLine = true, onChange = onSwitch,
    tooltip = L["Turn Race mode on. While it is off, no race starts and the Race window stays hidden. Your saved races stay in the history. Default: on."] })

at(TAB.race, L["Starting a race"])
row("race.defaultLength", { type = "number", label = L["Default race length"], values = LENGTHS,
    validate = oneOf(LENGTHS), onChange = function() NS.Race.ForgetLength() end,
    tooltip = L["The length the Race window offers first. The last length you arm is remembered until you change this. Default: 1:00."] })
row("race.autoArm", { type = "bool", label = L["Arm on a training dummy"], startsLine = true, onChange = syncAutoArm,
    tooltip = L["Arm a race by itself when you target a training dummy out of combat; your first hit starts it. Targeting anything else first cancels it. Default: off."] })

at(TAB.race, L["Near a training dummy"])
row("race.autoShow", { type = "bool", label = L["Show the Race window near a dummy"], startsLine = true,
    onChange = syncAutoArm,
    tooltip = L["Open the Race window, with the DPS HUD beside it, while a training dummy is your target or in view. It closes a few seconds after the last one is gone. Default: on."] })
-- Either row is auto-show (owner, 2026-11-13, race window redesign plan W29 decision D4): the Race
-- window never shows without the DPS HUD, so each opens both, and neither depends on the other.
row("race.autoShowHud", { type = "bool", label = L["Show the DPS HUD near a dummy"], startsLine = true,
    onChange = syncAutoArm,
    tooltip = L["Open the DPS HUD near a training dummy, with the Race window beside it. The two always open together, so either row opens both. Once you close one, they stay closed until you next come near a dummy. Default: on."] })

-- End of the race: the countdown, then the buzzer.
at(TAB.finish, L["Countdown"])
row("race.centerCountdown", { type = "bool", label = L["Center-screen countdown"], startsLine = true,
    tooltip = L["Count down the last seconds of a race in large numbers in the middle of your screen. Default: on."] })
row("race.finalCountdown", { type = "number", label = L["Center countdown from (seconds)"],
    min = NS.Countdown.MIN, max = NS.Countdown.MAX, step = 1, validate = within(NS.Countdown.MIN, NS.Countdown.MAX, 1),
    disabledIf = off("race.centerCountdown"),
    tooltip = L["How many seconds before the end the center countdown starts. Speak numbers from, on the Callout tab, sets which are spoken. Default: 10 seconds. Needs Center-screen countdown."] })

at(TAB.finish, L["At the buzzer"])
row("race.buzzer", { type = "bool", label = L["Say STOP at the end"], startsLine = true,
    tooltip = L["Show STOP in the middle of the screen, with its voice, when the race ends. Default: on."] })
row("race.hintDelay", { type = "number", label = L["Combat hint delay (seconds)"], min = 5, max = 60, step = 1,
    validate = within(5, 60, 1),
    tooltip = L["How long combat may last after a race ends before the Race window suggests ways to leave it. Default: 15 seconds."] })

-- The call-out's tab (THE CALL-OUT'S TAB, above), in the library's own words ("Callout").
local CALLOUT_TAB = "callout"

local function copyOf(v)
    if type(v) ~= "table" then return v end
    local t = {}
    for k, x in pairs(v) do t[k] = copyOf(x) end
    return t
end

-- Combat Trail's own call-out defaults over the library's: the owner's glow (2026-11-20, SD-CT-DEF:
-- 2 px thick, 1 px right and 1 px up, in the black swatch) and, from 2026-11-23 over U-1 and U-2, the
-- owner's face, outline, shadow and colors. Every companion off is a documented deviation from
-- skinning-§9 (docs/ARCHITECTURE.md); a follow-the-skin sweep does not flip them.
--
-- THE FIVE HUES SIT ONE 8-BIT STEP (0.004) OFF THE v1.107.0 ONES. The library reads a swatch within
-- 0.002 of its own default, or of that older one, as "no pick" and draws the skin's sem.* instead
-- (Callout minor 5's colorOf), and it offers a host no switch for that. One step is not visible, and
-- it makes each default a color of Combat Trail's own.
--
-- A row's default is what the page's Defaults, `/ct reset` and a fresh profile read. Reset a key
-- through those (or the schema's ApplyDefault), never `NS.Callout:Set(key, nil)`: the instance writes
-- the library's own default back.
local function hue(r, g, b) return { r = r, g = g, b = b, a = 1 } end
NS.CALLOUT_DEFAULTS = {
    glowThickness = 2, glowY = 1, glowColorFromSkin = false,
    font = "Ka0s Oxanium SemiBold", outline = "THICKOUTLINE",
    fontShadowFromSkin = false, numberColorFromSkin = false,
    ["colors.info"]  = hue(0.354, 0.75, 1),
    ["colors.go"]    = hue(0.304, 1, 0.45),
    ["colors.stop"]  = hue(1, 0.354, 0.3),
    ["colors.warn"]  = hue(1, 0.784, 0.2),
    ["colors.error"] = hue(1, 0.204, 0.25),
}

do
    local prefix = NS.Countdown.PREFIX
    local rows, named = NS.Callout:SchemaRows(prefix, { page = PAGE, texts = false })
    local Write = NS.__schemaLib.Write
    for _, r in ipairs(rows) do
        r.clients, r.skipRender = RETAIL, true
        r.group = CALLOUT_TAB
        local own = NS.CALLOUT_DEFAULTS[r.path:sub(#prefix + 1)]
        if own ~= nil then r.default = copyOf(own) end
        if not r.sessionOnly then Write(D, r.path, copyOf(r.default)) end
        out[#out + 1] = r
    end
    if named[1] then Write(D, named[1], copyOf(NS.Callout:Get("point"))) end
end

-- Scoring rules: the two rules a new race freezes into its part (When a race is flagged), then the
-- Late-cast ignore list: one plain string of spell IDs written WHOLE through the seam (the Usage tab's
-- hidden items' shape, settings/History.lua), so the CLI and the page's Defaults reach it like any row.
-- It carries skipRender: the tab draws it as the library's ID list (afterLate, which fires after the
-- group's last row), and its subgroup still draws the Late-cast ignore list heading over that body.
at(TAB.late, L["When a race is flagged"])
row("race.grace", { type = "number", label = L["Late-cast grace (seconds)"], min = 0, max = 5, step = 0.1,
    validate = within(0, 5, 0.1), startsLine = true,
    tooltip = L["A cast that starts later than this after the end flags the race. Applies to new races. Default: 1 second."] })
row("race.restartGap", { type = "number", label = L["Damage-restart gap (seconds)"], min = 3, max = 15, step = 1,
    validate = within(3, 15, 1),
    tooltip = L["Damage that stops for this long after the end and then lands again flags the race. Applies to new races. Default: 6 seconds."] })

at(TAB.late, L["Late-cast ignore list"])
row(NS.LateIgnore.PATH, { type = "string", label = L["Late-cast ignore list"], skipRender = true,
    validate = function(v) return NS.LateIgnore.Parse(v) ~= nil end,
    normalize = function(v) return NS.LateIgnore.Normalize(v) end,
    tooltip = L["Spell IDs, comma-separated, whose casts after the grace never flag a race. Applies to every saved race: a race keeps its casts, so taking a spell off the list flags them again. Unlike the grace, nothing is frozen into a race. 8690 stands for every hearthstone."] })

-- Race window: its clock, then where it stands (Task C1).
at(TAB.window, L["Clock"])
row("race.clock", { type = "string", label = L["Race clock"], values = CLOCKS, validate = oneOf(CLOCKS),
    startsLine = true,
    tooltip = L["What the Race window's clock shows during a race. Default: Time left."] })
at(TAB.window, L["Place"])
row("raceWindow.attached", { type = "bool", label = L["Attach to the DPS HUD"], startsLine = true,
    tooltip = L["Keep the Race window beside the DPS HUD, moving with it. Off, it stays where you drag it. Default: on."] })
row("raceWindow.side", { type = "string", label = L["Side of the DPS HUD"], values = SIDES, validate = oneOf(SIDES),
    disabledIf = off("raceWindow.attached"),
    tooltip = L["Which side of the DPS HUD the Race window stands on. Default: Right. Needs Attach to the DPS HUD."] })
row("raceWindow.matchHud", { type = "bool", label = L["Match the DPS HUD's height"], startsLine = true,
    disabledIf = off("raceWindow.attached"),
    tooltip = L["Give the Race window the DPS HUD's height while it stands on the HUD's left or right. Default: on. Needs Attach to the DPS HUD."] })
-- Its size, written by its grip (owner, 2026-11-13): skipRender, the grip is their control; the
-- tab's Defaults and the CLI reach them like any row.
row("raceWindow.width", { type = "number", label = L["Race window width (px)"], min = NS.RaceWindow.WIDTH,
    max = NS.RaceWindow.MAX_WIDTH, step = 1, validate = within(NS.RaceWindow.WIDTH, NS.RaceWindow.MAX_WIDTH, 1),
    skipRender = true })
row("raceWindow.height", { type = "number", label = L["Race window height (px)"], min = 0,
    max = NS.RaceWindow.MAX_HEIGHT, step = 1, validate = within(0, NS.RaceWindow.MAX_HEIGHT, 1),
    skipRender = true })
-- The detached window's minimize mark's state (WowAddonStandards#31, ruling D2): skipRender, the mark is
-- its control; attached, the window follows the DPS HUD's instead.
row("raceWindow.folded", { type = "bool", label = L["Minimized"], skipRender = true })

for i, r in ipairs(out) do r.order = i end
NS.RegisterSchemaRows(out)

-- ── the tabs' bodies ────────────────────────────────────────────────────────────────────────────

-- Before the General tab's rows: the page's one history note (the plan's Words rule).
local function beforeRace(ctx)
    NS.Helpers.TextRow(ctx, L["Race mode is DPS Race, now part of Combat Trail: a race is a fight on a training dummy, timed to a set length and kept in your history."], { gapBelow = true })
end

-- The Late-cast ignore list's body, after its one skipRender row: a blurb, the library's ID list (an
-- add box over one line per listed spell, each with its X), then the list's own reset. The widget
-- never writes: LateIgnore.Ignore, Unignore and Reset write the whole value. 8690 is one entry that
-- stands for every hearthstone, so its line says so.
local SPELL_KIND = { base = "spell", resolve = function(text, candidates) return NS.LateIgnore.Resolve(text, candidates) end }

local function ignoreEntries()
    local LI, list = NS.LateIgnore, {}
    local suffix = L["(all hearthstones, %d)"]:format(#(NS.HEARTHSTONE_SPELLS or {}))
    for i, id in ipairs(LI.List()) do
        list[i] = { id = id, suffix = id == LI.HEARTHSTONE and suffix or nil }
    end
    return list
end

--- The Reset list button's tooltip (one function, so a suite reads the words the button carries).
function RacePage.RESET_TOOLTIP()
    return L["Put the list back to its six defaults: Invisibility, Vanish, Feign Death, every hearthstone, Shadowmeld and Greater Invisibility. The other Race mode settings are not touched."]
end

local function afterLate(ctx)
    local H, LI = NS.Helpers, NS.LateIgnore
    H.TextRow(ctx, L["Spells whose casts after the grace never flag a race, on every saved race. Taking one off flags its casts again."], { gapBelow = true })
    H.IdList(ctx, {
        kind        = SPELL_KIND,
        label       = L["Ignore a spell"],
        tooltip     = L["A spell ID, a shift-clicked spell link, or the name of a spell a race cast late. \"Hearthstone\" adds every hearthstone."],
        emptyText   = L["No spell is ignored: every late cast flags its race."],
        entries     = ignoreEntries,
        candidates  = function() return LI.KnownSpells() end,
        onAdd       = function(id) LI.Ignore(id) end,
        onRemove    = function(id) LI.Unignore(id) end,
        removeStyle = "icon",
        columns     = 2,
    })
    -- The page's Defaults resets every Race mode row with the list; this resets the list alone, in the
    -- one write `/ct race ignore defaults` makes.
    H.InlineButtonPair(ctx, {
        text    = L["Reset list"],
        tooltip = RacePage.RESET_TOOLTIP(),
        onClick = function() LI.Reset() end,
    })
end

NS.RegisterTabbedPage({
    key             = PAGE,
    title           = L["Race mode"],
    panelName       = "CombatTrailRacePanel",
    clients         = RETAIL,
    defaultsTooltip = L["Restore every Race mode setting on this profile to its addon default, the late-cast ignore list and the call-out's look and voice among them. Saved races are not touched."],
    afterGroup      = { [TAB.late] = afterLate },
    beforeGroup     = { [TAB.race] = beforeRace },
    tabs            = { NS.Callout:SettingsTab({ options = NS.Helpers, key = CALLOUT_TAB, prefix = NS.Countdown.PREFIX }) },
})

-- The ignore list repaints when it changes from anywhere (`/ct race ignore`, `/ct set`, a right-click)
-- or the profile does; a hidden page is only flagged, and repaints on its next show. A new profile
-- with Race mode off cancels an armed race, as the switch does.
local function repaint()
    local ctx = NS.pageCtx[PAGE]
    if ctx and NS.Helpers.RefreshPanel then NS.Helpers.RefreshPanel(ctx, true) end
end

do
    local bus = NS.NewBusTarget()
    if bus then
        bus:RegisterMessage(NS.MSG.SETTINGS_CHANGED, function(_, path)
            if path == "profile" then cancelArmedIfOff() end
            if path == NS.LateIgnore.PATH or path == "profile" then repaint() end
        end)
    end
end
