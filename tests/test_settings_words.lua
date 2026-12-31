-- tests/test_settings_words.lua — how the settings pages read (settings review 2026-12-30, options-ui-§21,
-- §32, §33 and §35): every row this addon words itself, tab by tab, fits its label in 40 characters, says
-- its default in its tooltip in the words or the unit on screen, and ends in the fixed tails; a row that
-- depends on another says what it needs and is grayed or hidden without it; and the names the review gave.
-- A composed row's words are the library's, so they are not read here. Runs under both kit profiles.

local T = _G.CT_TEST
local test, assertEqual, assertTrue, assertFalse = T.test, T.assertEqual, T.assertTrue, T.assertFalse

-- The pages the review re-worded, each with its tabs in strip order (the names on screen). Race mode is
-- Retail's, so WoW Forever has no row of it.
local PAGES = {
    { key = "lanes", name = "Lanes",
      "General", "Size and position", "Icons", "Background and border", "Ticks and labels", "Visibility" },
    { key = "hud", name = "DPS HUD",
      "Behavior", "Layout", "Clock and figures", "Damage chart", "Spell rows", "Window" },
    { key = "sequence", name = "Combat Sequence",
      "General", "Docked drawer", "Detached window", "Order and display", "What to show", "Storage", "Results window" },
    { key = "history", name = "History", "Recording filters", "History", "Results window", "New-best toast" },
    { key = "race", name = "Race mode", "General", "End of the race", "Scoring rules", "Race window" },
}

local LABEL_MAX = 40

local function absent(page) return page.key == "race" and T.load().NS.Compat.IsForever() end

local function characters(s) return select(2, s:gsub("[^\128-\191]", "")) end

local function plain(n) return (("%.2f"):format(n):gsub("0+$", ""):gsub("%.$", "")) end

local UNITS = { px = "px", ms = "ms", seconds = "seconds", days = "days" }

-- The text the row's own list shows for `v`, or nil: a value-to-text map, or a list of choices.
local function choiceText(row, v)
    local values = type(row.values) == "function" and row.values() or row.values
    if type(values) ~= "table" then return nil end
    if type(values[v]) == "string" then return values[v] end
    for _, item in ipairs(values) do
        if type(item) == "table" and item.value == v then return item.text end
    end
    return nil
end

local function numberText(row, v)
    if row.isPercent then return plain(v * 100) .. "%" end
    local unit = UNITS[row.label:match("%((%a+)[^()]*%)") or ""]
    if row.path:find("%.seconds$") then unit = "seconds" end   -- *Seconds shown* names its unit itself
    if unit == "seconds" and v == 1 then unit = "second" end
    return plain(v) .. (unit and (" " .. unit) or "")
end

-- The default of `row` as the player reads it on the control: on or off, the choice's text, a percentage,
-- or the number with the unit its label names.
local function defaultText(row)
    local v = row.default
    if type(v) == "boolean" then return v and "on" or "off" end
    local text = choiceText(row, v)
    if text then return text end
    if type(v) == "number" then return numberText(row, v) end
    return v == "" and "empty" or tostring(v)
end

-- What may follow the default sentence: *Needs ...*, then *Multiplied by ...*, and nothing else.
local function tailsHold(rest)
    rest = rest:gsub("^ Needs [^\n]-%.", "", 1)
    rest = rest:gsub("^ Multiplied by Master %a+ on the General page > Master controls%.", "", 1)
    return rest == ""
end

local function checkRow(row)
    local where = row.path .. ": "
    assertTrue(characters(row.label) <= LABEL_MAX, where .. "the label is " .. characters(row.label) .. " characters")
    local tip = row.tooltip
    assertEqual(type(tip), "string", where .. "a tooltip")
    local said = "Default: " .. defaultText(row) .. "."
    local from, to = tip:find(said, 1, true)
    assertTrue(from ~= nil, where .. "says '" .. said .. "': " .. tip)
    assertTrue(tailsHold(tip:sub(to + 1)), where .. "only the fixed tails after the default: " .. tip)
    if tip:find(" Needs ", to, true) then
        assertTrue(row.disabledIf ~= nil or row.shownWhen ~= nil, where .. "needs a row, so it is grayed or hidden without it")
    end
end

-- red under: a tooltip with no default, or one the profile's defaults moved away from; a label over the
-- budget; a Needs tail on a row that stays live; words after the last tail
for _, page in ipairs(PAGES) do
    for _, tab in ipairs(page) do
        test(("settings words: %s > %s: every row says its default and fits its label"):format(page.name, tab), function()
            if absent(page) then return end
            local NS, read = T.load().NS, 0
            for _, row in ipairs(NS.SchemaForPage(page.key)) do
                if row.group == tab and not row.composed and not row.skipRender then
                    checkRow(row)
                    read = read + 1
                end
            end
            assertTrue(read > 0, "the tab has rows of its own")
        end)
    end
end

-- The rows that do nothing without another (options-ui-§32): `gray` writes that gray the row, `live`
-- writes that leave it live. red under: a dependent row live while what it needs is off
local GRAY = {
    lanes = {
        { "lanes.player.glowMinCD", "lanes.player.glowLongCD", false, true },
        { "lanes.player.glowSize", "lanes.player.glowLongCD", false, true },
        { "lanes.player.bgTexture", "lanes.player.background", false, true },
        { "lanes.player.bgTexture", "lanes.player.bgTextureFromSkin", true, false },
        { "lanes.player.bgTextureFromSkin", "lanes.player.background", false, true },
        { "lanes.player.tickSpacing", "lanes.player.ticks", false, true },
        { "lanes.player.tickWidth", "lanes.player.ticks", false, true },
        { "lanes.player.nowWidth", "lanes.player.now", false, true },
        { "lanes.player.labelPosition", "lanes.player.label", false, true },
        { "lanes.player.labelText", "lanes.player.label", false, true },
        { "lanes.player.visibility.hideAfter", "lanes.player.visibility.show", "always", "combat" },
        { "lanes.player.visibility.hideAfter", "lanes.player.visibility.show", "never", "combatOrTarget" },
    },
    hud = {
        { "general.hudInCombat", "hud.show", "always", "auto" },
        { "general.hudInCombat", "hud.show", "toggle", "auto" },
        { "hud.openOnPull", "hud.show", "toggle", "always" },
        { "hud.instancesOnly", "hud.show", "always", "auto" },
        { "hud.fadeAfter", "hud.show", "always", "toggle" },
        { "hud.paceRange", "hud.paceAgainst", "none", "last" },
        { "hud.showSkipReason", "hud.overCard", false, true },
        { "hud.bars", "hud.layout.spells", false, true },
        { "hud.chart.cooldownMin", "hud.chart.cooldowns", false, true },
    },
    sequence = {
        { "sequence.drawer.shown", "sequence.enabled", false, true },
        { "sequence.home", "sequence.enabled", false, true },
        { "sequence.window.rows", "sequence.window.fill", true, false },
        { "sequence.view.throttleMs", "sequence.view.throttle", "instant", "batch" },
        { "sequence.store.enabled", "sequence.enabled", false, true },
        { "sequence.store.lines", "sequence.store.enabled", false, true },
        { "sequence.store.categories.casts", "sequence.store.enabled", false, true },
        { "sequence.store.categories.petCasts", "sequence.store.enabled", false, true },
        { "sequence.store.categories.playerBuffs", "sequence.store.enabled", false, true },
        { "sequence.store.categories.playerDebuffs", "sequence.store.enabled", false, true },
        { "sequence.store.categories.targetDebuffs", "sequence.store.enabled", false, true },
        { "sequence.store.categories.deaths", "sequence.store.enabled", false, true },
        { "sequence.store.lines", "sequence.enabled", false, true },
    },
    history = {
        { "toast.soundKey", "toast.sound", false, true },
    },
    race = {
        { "race.finalCountdown", "race.centerCountdown", false, true },
        { "raceWindow.side", "raceWindow.attached", false, true },
        { "raceWindow.matchHud", "raceWindow.attached", false, true },
    },
}
for _, page in ipairs(PAGES) do
    test(("settings words: %s: a row that needs another is gray without it"):format(page.name), function()
        if absent(page) then return end
        local NS = T.load().NS
        for _, case in ipairs(GRAY[page.key]) do
            local row = NS.FindSchemaRow(case[1])
            assertTrue(row ~= nil and row.disabledIf ~= nil, case[1] .. " has a gray-out")
            local parent, off, on = case[2], case[3], case[4]
            assertTrue(NS.SetByPath(parent, on), parent .. " takes " .. tostring(on))
            assertFalse(row.disabledIf(row), case[1] .. " is live while " .. parent .. " is " .. tostring(on))
            assertTrue(NS.SetByPath(parent, off), parent .. " takes " .. tostring(off))
            assertTrue(row.disabledIf(row), case[1] .. " is gray while " .. parent .. " is " .. tostring(off))
            NS.SetByPath(parent, on)
        end
    end)
end

-- Rows WoW Forever has no feature for, so no row (clients-§4).
local RETAIL_ONLY = { ["lanes.player.visibility.hideVehicle"] = true, ["lanes.player.visibility.hidePetBattle"] = true }

-- The names the review gave. red under: an old label back, or one a glossary rules out
local NAMES = {
    lanes = {
        ["lanes.player.direction"] = "Growth direction",
        ["lanes.player.scale"] = "Lane scale",
        ["lanes.player.anchor.point"] = "Anchor point",
        ["lanes.player.anchor.gap"] = "Spacing (px)",
        ["lanes.player.glowMinCD"] = "Long cooldown threshold (seconds)",
        ["lanes.player.visibility.hideMounted"] = "Hide while mounted",
        ["lanes.player.visibility.hideVehicle"] = "Hide in a vehicle",
        ["lanes.player.visibility.hidePetBattle"] = "Hide in a pet battle",
        ["lanes.player.visibility.hideResting"] = "Hide while resting",
    },
    hud = {
        ["hud.fadeAfter"] = "Fade after a fight (seconds, 0 = never)",
        ["hud.paceRange"] = "Pace bar range (times the pace)",
        ["hud.refreshRate"] = "HUD refresh interval",
        ["hud.bars"] = "Spell rows shown",
        ["hud.chart.cooldownMin"] = "Long cooldown threshold (seconds)",
        ["hud.position.point"] = "Anchor point",
    },
    sequence = {
        ["sequence.home"] = "Combat Sequence location",
        ["sequence.window.locked"] = "Lock this window",
        ["sequence.view.throttleMs"] = "New row interval (ms)",
        ["sequence.view.fontSize"] = "Font size",
        ["sequence.view.timeFormat"] = "Time format",
        ["sequence.view.washes"] = "Tint rows",
        ["sequence.show.playerBuffs"] = "Buffs on you",
        ["sequence.show.deaths"] = "Your death",
        ["sequence.show.autoAttacks"] = "Auto attacks",
        ["sequence.store.lines"] = "Maximum lines per fight",
        ["sequence.store.fights"] = "Maximum saved sequences (0 = no limit)",
        ["sequence.store.categories.playerBuffs"] = "Buffs on you",
        ["sequence.store.categories.deaths"] = "Your death",
        ["sequence.results.jumpToCast"] = "Open the Timeline on clicking a cast",
    },
    history = {
        ["toast.soundKey"] = "Sound",
    },
    race = {
        ["race.enabled"] = "Enable Race mode",
        ["race.autoShow"] = "Show the Race window near a dummy",
        ["race.autoShowHud"] = "Show the DPS HUD near a dummy",
        ["race.buzzer"] = "Say STOP at the end",
        ["race.hintDelay"] = "Combat hint delay (seconds)",
    },
}
for _, page in ipairs(PAGES) do
    test(("settings words: %s: the names the review gave"):format(page.name), function()
        if absent(page) then return end
        local NS = T.load().NS
        for path, label in pairs(NAMES[page.key]) do
            local row = NS.FindSchemaRow(path)
            if row ~= nil then
                assertEqual(row.label, label, path)
            else
                assertTrue(RETAIL_ONLY[path] and NS.Compat.IsForever(), path .. " has a row")
            end
        end
    end)
end
