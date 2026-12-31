-- tests/test_debug_coverage.lua — what the debug log says and does not say (debug-logging-§4, §8, §9 and §14):
-- the rows of docs/debug-coverage/2026-12-31/ the owner accepted, one or more cases a row, named after it.
-- Each plays a flow to an end with logging on and reads the line back with its reason and its values; a
-- repeating path stays at one line or none; and no debug call builds text while logging is off.

local T = _G.CT_TEST
local test, assertEqual, assertTrue = T.test, T.assertEqual, T.assertTrue
local F = dofile(T.root .. "/tests/race_fixture.lua")(T)

local BOAR = { damage = 40000, dps = 1000, duration = 40, spells = { { id = 133, dmg = 40000, dps = 1000 } },
               enemies = { { name = "Angry Boar", creatureID = 1985, damage = 40000 } } }

--- The console lines `fn` writes with logging on. The flag alone moves, so no gate is re-armed.
local function logged(NS, fn)
    local buf, was = NS.DebugLog.buffer, NS.State.debug
    local from, out = #buf + 1, {}
    NS.State.debug = true
    fn()
    NS.State.debug = was
    for i = from, #buf do out[#out + 1] = buf[i] end
    return out
end

local function count(lines, needle)
    local n = 0
    for _, l in ipairs(lines) do if l:find(needle, 1, true) then n = n + 1 end end
    return n
end

local function one(lines, needle)
    assertEqual(count(lines, needle), 1, "'" .. needle .. "' once in:\n" .. table.concat(lines, "\n"))
end

-- With logging off, `fn` leaves the console as it was.
local function silent(NS, fn)
    local before = #NS.DebugLog.buffer
    NS.State.debug = false
    fn()
    assertEqual(#NS.DebugLog.buffer, before, "a line was written with logging off")
end

-- One fight on the boar from `t`, `len` seconds long, read and settled.
local function fight(S, t, id, session, len)
    S.meter.SetSession(id, session or BOAR)
    F.enter(S, t)
    F.run(S, t + 0.25)
    F.hit(S, t + 1, id)
    F.settle(S, t + (len or 40))
end

local function boar() return F.fresh{ target = F.BOAR_GUID } end

-- ── DC-1: nothing is built while logging is off ─────────────────────────────────────────────────

-- The sinks a debug call goes through, and what builds text inside its arguments.
local SINKS = { "debug", "Debug", "DebugOnce", "DebugChanged", "servedBy", "refused", "logRaised", "purgeLog", "logRefused",
                "opened", "closed", "atLogin" }
local BUILDERS = { "tostring%(", ":format%(", "string%.format%(", "concat%(", "%.%.", "SafeToString%(" }

-- red under: tostring() or two joined texts handed to any debug call
test("debug coverage: DC-1 no debug call builds its text before the console's gate", function()
    local bad = {}
    for _, rel in ipairs(T.loadedAddonFiles) do
        local h = assert(io.open(T.root .. "/" .. rel, "rb"))
        local src = h:read("*a"):gsub("\r", ""):gsub("%-%-[^\n]*", "")
        h:close()
        if rel:find("^core/") or rel:find("^modules/") or rel:find("^settings/") then
            for _, sink in ipairs(SINKS) do
                for args in src:gmatch("%f[%w_]" .. sink .. "(%b())") do
                    local plain = args:gsub('"[^"\n]*"', '""'):gsub("%.%.%.", "")
                    for _, b in ipairs(BUILDERS) do
                        if plain:find(b) then bad[#bad + 1] = rel .. ": " .. sink .. args:gsub("%s+", " "):sub(1, 90) end
                    end
                end
            end
        end
    end
    assertEqual(table.concat(bad, "\n"), "")
end)

-- red under: the error joined into the line at the call, which raises on a secret
test("debug coverage: DC-1 a secret error from the client is logged as <secret>", function()
    local S = boar()
    local NS = S.NS
    S.M.UnitClass = function() error(T.secret("no peeking")) end
    one(logged(NS, function() NS.Identity.Who() end), "[Identity] client call raised: <secret>")
    fight(S, 200, 26)
    local record = NS.Recorder.List()[1]
    assertTrue(record ~= nil, "the fight was stored")
    NS.Compat.ChatSender = function() return function() error(T.secret("no peeking")) end end
    one(logged(NS, function() NS.Share.Send(record, "SAY") end), "[Share] send to SAY failed: <secret>")
    silent(NS, function() NS.Identity.Who() NS.Share.Send(record, "SAY") end)
end)

-- ── DC-18: a call that raises on every read ─────────────────────────────────────────────────────

-- red under: NS.Debug for the raise (a line a read)
test("debug coverage: DC-18 a meter or identity call that raises is one line for each different error", function()
    local S = boar()
    local NS = S.NS
    S.meter.SetSession(26, BOAR)
    local function read() for _ = 1, 100 do NS.Meter.ReadFinal(26) end end
    S.meter.SetRaise("GetCombatSessionFromID", "boom")
    silent(NS, read)
    local lines = logged(NS, read)
    assertEqual(count(lines, "[Meter] GetCombatSessionFromID raised:"), 1, table.concat(lines, "\n"))
    S.meter.SetRaise("GetCombatSessionFromID", "bang")
    lines = logged(NS, read)
    assertEqual(count(lines, "[Meter] GetCombatSessionFromID raised:"), 1, "a different error is one more line")
    S.M.UnitClass = function() error("no class") end
    lines = logged(NS, function() for _ = 1, 100 do NS.Identity.Who() end end)
    assertEqual(count(lines, "[Identity] client call raised:"), 1, table.concat(lines, "\n"))
end)

-- ── DC-2, DC-3: the store at login, and a profile deleted ───────────────────────────────────────

local function none(lines, needle)
    assertEqual(count(lines, needle), 0, "no '" .. needle .. "' in:\n" .. table.concat(lines, "\n"))
end

-- A login over `seeded` SavedVariables, `before` run between the load and OnInitialize.
local function boot(seeded, before, mutate)
    local inst = T.load{ init = false, mutate = mutate }
    _G.CombatTrailDB = seeded
    if before then before(inst) end
    local AceAddon = inst.mocks.LibStub("AceAddon-3.0")
    AceAddon:InitializeAddon(inst.NS)
    AceAddon:EnableAddon(inst.NS)
    return inst.NS, inst.mocks, inst
end

-- Logging turned on by hand after a login, as a reporter does: the lines it brings.
local function turnedOn(NS)
    local from, out = #NS.DebugLog.buffer + 1, {}
    NS.DebugLog:SetEnabled(true)
    for i = from, #NS.DebugLog.buffer do out[#out + 1] = NS.DebugLog.buffer[i] end
    return out
end

-- red under: no line, or NS.Debug (gated off at the login it describes)
test("debug coverage: DC-2 an upgraded store says its versions once logging is on, a current or new one says nothing", function()
    local NS = boot({ global = { schemaVersion = 12 }, profiles = { Default = {} } })
    local lines = turnedOn(NS)
    one(lines, ("[Migrate] v12 -> v%d"):format(NS.SCHEMA_VERSION))
    NS.DebugLog:SetEnabled(false)
    none(turnedOn(NS), "[Migrate]")
    none(turnedOn((boot({ global = { schemaVersion = NS.SCHEMA_VERSION }, profiles = { Default = {} } }))), "[Migrate]")
    none(turnedOn((boot(nil))), "[Migrate]")
end)

-- red under: no OnProfileDeleted callback. The kit's AceDB never fires it, so the case keeps what the
-- addon registered and fires it as AceDB-3.0 does (event, db, profile key).
test("debug coverage: DC-3 a deleted profile is one line", function()
    local heard = {}
    local NS = boot(nil, function(inst)
        local AceDB = inst.mocks.LibStub("AceDB-3.0")
        local new = AceDB.New
        AceDB.New = function(...)
            local db = new(...)
            local register = db.RegisterCallback
            db.RegisterCallback = function(target, event, fn)
                heard[event] = fn
                return register(target, event, fn)
            end
            AceDB.New = new
            return db
        end
    end)
    assertTrue(type(heard.OnProfileDeleted) == "function", "the addon listens")
    local lines = logged(NS, function() heard.OnProfileDeleted("OnProfileDeleted", NS.db, "Alt") end)
    assertEqual(#lines, 1)
    one(lines, "[Set] OnProfileDeleted 'Alt'")
    silent(NS, function() heard.OnProfileDeleted("OnProfileDeleted", NS.db, "Alt") end)
end)

-- ── DC-4: the purge ─────────────────────────────────────────────────────────────────────────────

-- A store of `n` fights, all far older than the cutoff.
local function oldFights(n)
    local fights, order = {}, {}
    for i = 1, n do
        local id = "old-" .. i
        fights[id] = { schema = 1, id = id, t = 1000 + i, duration = 60, status = "final", dps = 100,
                       who = { name = "Mockflame", realm = "Mockrealm", client = "retail", specID = 63 },
                       identity = { content = "world", targetName = "Boar" } }
        order[i] = id
    end
    return { global = { schemaVersion = T.NS.SCHEMA_VERSION, fights = fights, fightOrder = order },
             profiles = { Default = {} } }
end

-- red under: the login's lines through NS.Debug (off at every login)
test("debug coverage: DC-4 the fights a login purges are said once logging is on, once", function()
    local NS = boot(oldFights(12))
    assertEqual(NS.Recorder.Count(), 0, "the login purged them")
    one(turnedOn(NS), "[Retention] purged 12 fight(s): 12 by age, 0 over the cap")
    NS.DebugLog:SetEnabled(false)
    none(turnedOn(NS), "[Retention]")
    none(turnedOn((boot(nil))), "[Retention]")
end)

-- red under: the wait in silence, a line a retry, or the held run's purge lost to the gate
test("debug coverage: DC-4 a login purge that waits says so once, and its lines are held too", function()
    local inCombat = true
    local NS = boot(oldFights(3), nil, function(m) m.InCombatLockdown = function() return inCombat end end)
    assertEqual(NS.Recorder.Count(), 3, "held")
    local lines = logged(NS, function() for _ = 1, 100 do NS.Retention.OnTimer() end end)
    one(lines, "[Retention] purge held: in combat")
    assertEqual(#lines, 1)
    inCombat = false
    silent(NS, NS.Retention.OnTimer)
    one(turnedOn(NS), "[Retention] purged 3 fight(s): 3 by age, 0 over the cap")
    inCombat = true
    one(logged(NS, NS.Retention.OnTimer), "[Retention] purge held: in combat")
end)

-- red under: busy() answering true with no reason
test("debug coverage: DC-4 the purge names a fight, a sim, and what /ct purge found", function()
    local S = boar()
    local NS = S.NS
    F.enter(S, 200)
    S.M.InCombatLockdown = function() return false end
    one(logged(NS, NS.Retention.OnTimer), "[Retention] purge held: a fight is open")
    F.leave(S, 201)
    F.run(S, 300)
    one(logged(NS, NS.Retention.OnVerb), "[Retention] purge: nothing to remove")
    none(logged(NS, NS.Retention.OnTimer), "[Retention]")
    NS.Sim.Running = function() return true end
    one(logged(NS, NS.Retention.OnVerb), "[Retention] purge refused: a sim runs")
    one(logged(NS, NS.Retention.OnTimer), "[Retention] purge held: a sim runs")
    silent(NS, function() NS.Retention.OnVerb() NS.Retention.OnTimer() end)
end)

-- ── DC-5, DC-8, DC-11: a stored fight changed, one not stored, and enemies not read ─────────────

-- red under: any of the three in silence, or the note's words in the line
test("debug coverage: DC-5 a fight deleted, its note and its used items edited are a line each, never the note's words", function()
    local S = boar()
    local NS = S.NS
    fight(S, 200, 26)
    local id = NS.Recorder.List()[1].id
    local lines = logged(NS, function() NS.Recorder.SetNote(id, "h\195\169llo!") end)
    one(lines, ("[Recorder] fight %s note saved (6 characters)"):format(id))
    none(lines, "llo!")
    one(logged(NS, function() NS.Recorder.SetNote(id, "") end), ("[Recorder] fight %s note removed"):format(id))
    local record = NS.Recorder.Get(id)
    record.usage = { v = 2, snapshot = {}, used = {} }
    one(logged(NS, function()
        assertTrue(NS.Usage.SetUsed(record, { { itemID = 211878 }, { itemID = 211879 } }))
    end), ("[Recorder] fight %s used items edited: 2 ticked"):format(id))
    one(logged(NS, function() NS.Recorder.Delete(id) end), ("[Recorder] fight %s deleted"):format(id))
    none(logged(NS, function() NS.Recorder.Delete(id) end), "[Recorder]")
    silent(NS, function() NS.Recorder.SetNote(id, "x") NS.Recorder.Delete(id) end)
end)

-- red under: "not stored: short" and "not stored: filtered", which name no filter
test("debug coverage: DC-8 a fight the filters stop names the filter and its value", function()
    local S = boar()
    local NS = S.NS
    local min = NS.GetSetting("history.minLength")
    local short = { damage = 12000, dps = 1000, duration = 12, spells = { { id = 133, dmg = 12000, dps = 1000 } } }
    one(logged(NS, function() fight(S, 200, 26, short, 12) end), ("not stored: 12.0 s is under %s s"):format(min))
    NS.SetByPath("history.bossesOnly", true)
    one(logged(NS, function() fight(S, 400, 27) end), "not stored: bosses only")
    NS.SetByPath("history.bossesOnly", false)
    NS.SetByPath("history.content.world", false)
    one(logged(NS, function() fight(S, 600, 28) end), "not stored: world is switched off")
    assertEqual(NS.Recorder.Count(), 0)
    silent(NS, function() fight(S, 800, 29) end)
end)

-- red under: ReadEnemies' reason dropped
test("debug coverage: DC-11 enemies that could not be read say why, once a session, and a good read says nothing", function()
    local S = boar()
    local NS = S.NS
    none(logged(NS, function() fight(S, 200, 26) end), "enemies of session")
    local read = NS.Meter.ReadEnemies
    NS.Meter.ReadEnemies = function() return {}, "sealed" end
    one(logged(NS, function() fight(S, 400, 27) end), "[Recorder] enemies of session 27 not read: sealed")
    NS.Meter.ReadEnemies = function() return {}, "error: boom" end
    one(logged(NS, function() fight(S, 600, 28) end), "[Recorder] enemies of session 28 not read: error: boom")
    silent(NS, function() fight(S, 800, 29) end)
    NS.Meter.ReadEnemies = read
end)

-- ── DC-6, DC-19: the lanes ──────────────────────────────────────────────────────────────────────

-- red under: Decide answering false with no reason
test("debug coverage: DC-6 a hidden lane says which rule hid it, on change, and so does the report", function()
    local S = boar()
    local NS = S.NS
    local V, key = NS.LaneVisibility, "lanes.player.visibility."
    local function decided(want)
        local lines = logged(NS, function() for _ = 1, 100 do V.Refresh() end end)
        one(lines, "[Lanes] player lane hidden: " .. want)
        assertTrue(#lines <= 2, "at most one line a lane for 100 passes")
    end
    logged(NS, V.Refresh)
    none(logged(NS, V.Refresh), "[Lanes]")
    NS.db.profile.lanes.player.visibility.show = "combat"
    decided("only in combat")
    NS.db.profile.lanes.player.visibility.show = "combatOrTarget"
    S.M.__unitExists.target = false
    decided("only in combat or with a target")
    NS.db.profile.lanes.player.visibility.show = "never"
    decided("set to never")
    NS.db.profile.lanes.player.visibility.show = "always"
    S.M.IsMounted = function() return true end
    decided("mounted")
    S.M.IsMounted = function() return false end
    NS.db.profile.lanes.player.visibility.where.world = false
    decided("not in the open world")
    local report = table.concat(NS.DebugLog.buffer, "\n")
    NS.DebugLog:RunDiagnostics()
    report = table.concat(NS.DebugLog.buffer, "\n"):sub(#report)
    assertTrue(report:find("lane player shown=false decides=false why=not in the open world", 1, true) ~= nil, report:sub(1, 200))
    NS.State.debug = false
    NS.db.profile.lanes.player.visibility.where.world = true
    logged(NS, V.Refresh)
    NS.db.profile.general.visibility = "never"
    one(logged(NS, V.Refresh), "[Lanes] player lane hidden: General visibility")
    NS.db.profile.general.visibility = "always"
    one(logged(NS, V.Refresh), "[Lanes] player lane shown")
    assertTrue(NS.GetSetting(key .. "show") == "always")
end)

-- red under: NS.Debug("lanes synced") on every sync
test("debug coverage: DC-19 the lanes' sync says which lanes are on, and only when that changes", function()
    local NS = boar().NS
    local lines = logged(NS, function() NS.LaneRender.Sync() NS.LaneRender.Sync() end)
    one(lines, "[Lanes] lanes synced: player on, pet ")
    NS.db.profile.lanes.player.enabled = false
    one(logged(NS, NS.LaneRender.Sync), "[Lanes] lanes synced: player off, pet ")
    one(logged(NS, function()
        NS.ApplyEnabled(false)
        NS.ApplyEnabled(true)
    end), "[Lanes] lanes synced")
end)

-- ── DC-7, DC-17: the HUD's opens and closes, and the report's state ─────────────────────────────

local RETAIL = not T.NS.Compat.IsForever()
local at, session = 1000, 100
-- One more fight on a fresh boar, whatever the HUD did with the last, `mid` run after its first hit.
local function pull(S, mid)
    at, session = at + 200, session + 1
    S.meter.SetSession(session, BOAR)
    F.enter(S, at)
    F.run(S, at + 0.25)
    F.hit(S, at + 1, session)
    F.run(S, at + 2)
    if mid then mid() end
    F.settle(S, at + 40)
end

-- red under: "fight N live" whether the HUD is up or not
test("debug coverage: DC-7 a fight that finds the HUD closed says which rule keeps it so", function()
    local S = boar()
    local NS = S.NS
    local function closedBy(path, value, back, want)
        NS.SetByPath(path, value)
        local lines = logged(NS, function() pull(S) end)
        one(lines, "live, HUD closed: " .. want .. " (pace ")
        NS.SetByPath(path, back)
        NS.Hud.Hide()
    end
    closedBy("hud.show", "toggle", "auto", "opens by hand only")
    closedBy("general.hudInCombat", false, true, "General's in-combat switch is off")
    closedBy("hud.instancesOnly", true, false, "opens in instances only")
    closedBy("general.visibility", "never", "always", "General visibility")
    local lines = logged(NS, function() pull(S) end)
    none(lines, "HUD closed")
    one(lines, " live (pace ")
end)

-- red under: an open or a close in silence, or one said twice
test("debug coverage: DC-7 each open and close of the HUD is one line with its cause", function()
    local S = boar()
    local NS = S.NS
    NS.SetByPath("hud.openOnPull", true)
    local lines = logged(NS, function() pull(S, function() NS.Hud.Hide() NS.Hud.Hide() end) end)
    one(lines, "[Hud] opened at the pull")
    one(lines, "[Hud] closed by the player")
    lines = logged(NS, function() NS.Hud.Show() NS.Hud.Show() end)
    one(lines, "[Hud] opened by the player")
    NS.Hud.Hide()
    NS.SetByPath("hud.openOnPull", false)
    one(logged(NS, function() pull(S) end), "[Hud] opened at the first hit")
    NS.Hud.Hide()
    NS.SetByPath("hud.overCard", false)
    one(logged(NS, function() pull(S) end), "[Hud] closed with its fight")
    silent(NS, function() pull(S) NS.Hud.Show() NS.Hud.Hide() end)
end)

-- The report's lines alone.
local function report(NS)
    local from, out = #NS.DebugLog.buffer + 1, {}
    NS.DebugLog:RunDiagnostics()
    for i = from, #NS.DebugLog.buffer do out[#out + 1] = NS.DebugLog.buffer[i] end
    NS.State.debug = false
    return out
end

-- red under: the four fields left out of the report
test("debug coverage: DC-17 the report says the list's view, what opened and closed the HUD, and why the meter is off", function()
    local S = boar()
    local NS = S.NS
    NS.SetByPath("hud.openOnPull", true)
    one(report(NS), "opened by=nothing yet closed because=no fight has opened it")
    pull(S)
    one(report(NS), "opened by=at the pull closed because=not closed")
    NS.Hud.Hide()
    NS.Results.Show()
    local lines = report(NS)
    one(lines, "closed because=closed on this fight")
    one(lines, "tab=fights view=sort:")
    one(lines, " source=store")
    local list = NS.Results.__ui().list
    list.filters.days, list.list.sortKey, list.list.sortDesc = 3, "date", false
    list.filters.character = "Mockflame|Mockrealm|retail"
    lines = report(NS)
    one(lines, "view=sort:date asc,character:chosen,days:3 source=store")
    none(lines, "Mockflame|")
    S.meter.SetAvailable(false, "The damage meter is off")
    one(report(NS), "meter=false (The damage meter is off)")
    S.meter.SetAvailable(true)
    one(report(NS), "meter=true chart")
    if RETAIL then one(report(NS), "[Diag] auto-arm events=") else none(report(NS), "auto-arm") end
    assertTrue(#report(NS) < 100, "far under the report's cap")
end)

-- ── DC-9, DC-10, DC-13: the fight's edges, the pet's source, the race's ends ─────────────────────

-- red under: any of the edges in silence
test("debug coverage: DC-9 combat's end, an encounter's end and a parked fight are one line each", function()
    local S = boar()
    local NS = S.NS
    local lines = logged(NS, function() fight(S, 200, 26) end)
    one(lines, ": combat ended after 40.0 s, waiting for the read")
    none(lines, "parked")
    lines = logged(NS, function()
        S.M.__fire("ENCOUNTER_START", 2001, "Boss", 16, 20)
        S.M.__fire("ENCOUNTER_END", 2001, "Boss", 16, 20, 1)
        S.M.__fire("ENCOUNTER_START", 2002, "Boss", 16, 20)
        S.M.__fire("ENCOUNTER_END", 2002, "Boss", 16, 20, 0)
        S.M.__fire("ENCOUNTER_START", 2003, "Boss", 16, 20)
        S.M.__fire("ENCOUNTER_END", 2003, "Boss", 16, 20, T.secret(1))
    end)
    one(lines, "[Fight] encounter 2001 ended: killed")
    one(lines, "[Fight] encounter 2002 ended: not killed")
    one(lines, "[Fight] encounter 2003 ended: result not readable")
    -- Combat again within the grace: the fight carries on, not parked; past it, parked.
    local grace = NS.Constants.FIGHT.GRACE
    S.meter.SetSession(27, BOAR)
    F.enter(S, 400)
    F.run(S, 400.25)
    F.hit(S, 401, 27)
    F.leave(S, 410)
    none(logged(NS, function() F.enter(S, 410 + grace / 2) end), "parked")
    F.leave(S, 420)
    one(logged(NS, function() F.enter(S, 420 + grace + 1) end), " parked: a new pull began")
end)

-- red under: a pet with its own source in silence, or its name in the line
test("debug coverage: DC-10 a pet's own source is named by its creature number", function()
    local S = boar()
    local NS = S.NS
    if not NS.Meter.PET_SEPARATE then return end
    local pet = "Pet-0-3131-2552-9-165189-02005CD5A1"
    local own = { damage = 40000, dps = 1000, duration = 40, spells = { { id = 133, dmg = 40000, dps = 1000 } },
                  pet = { damage = 12345, dps = 300, spells = { { id = 16827, dmg = 12000, dps = 290 }, { id = 6603, dmg = 345, dps = 10 } } } }
    S.meter.SetPetGUID(pet)
    S.meter.SetSession(26, own)
    one(logged(NS, function() NS.Meter.ReadFinal(26, pet) end),
        "[Meter] pet part: own source, creature 165189, 12345 damage, 2 spells")
    -- A secret GUID answers the same source; its creature is not read.
    local sealed = T.secret(pet)
    S.meter.SetPetGUID(sealed)
    one(logged(NS, function() NS.Meter.ReadFinal(26, sealed) end), "pet part: own source, creature unknown, ")
    silent(NS, function() NS.Meter.ReadFinal(26, sealed) end)
end)

if RETAIL then
    -- red under: any of the four in silence, or a death read as a combat end
    test("debug coverage: DC-13 a race's quiet ends say what happened", function()
        local S = F.fresh()
        local NS = S.NS
        S.meter.SetAvailable(false, "Off in this zone")
        one(logged(NS, function() NS.Race.Arm(60) end), "[Race] arm refused: meter_unavailable (Off in this zone)")
        S.meter.SetAvailable(true)
        one(logged(NS, function() NS.Race.Arm(1) end), "[Race] arm refused: bad_length")
        assertTrue(NS.Race.Arm(60))
        one(logged(NS, function() S.M.__fire("DAMAGE_METER_RESET") end), "[Race] the meter was reset while armed")
        local lines = logged(NS, function()
            F.enter(S, 200)
            F.settle(S, 210)
        end)
        one(lines, " ended with no hit: still armed")
        assertEqual(NS.Race.State(), "armed")
        S.meter.SetSession(30, F.SESSION)
        F.enter(S, 300)
        F.run(S, 300.25)
        F.hit(S, 301, 30)
        assertEqual(NS.Race.State(), "running")
        lines = logged(NS, function() F.die(S, 313.4) end)
        one(lines, "[Race] you died at +12.40: incomplete")
        none(lines, "combat ended before the buzzer")
    end)
end

-- ── DC-12, DC-14, DC-15, DC-16: no toast, the ignore lists, refusals, the skin picker ───────────

-- red under: a fight with no toast in silence
test("debug coverage: DC-12 a stored fight or race with no toast says why", function()
    local S = boar()
    local NS = S.NS
    local worse = { damage = 39160, dps = 979, duration = 40, spells = { { id = 133, dmg = 39160, dps = 979 } } }
    local better = { damage = 44000, dps = 1100, duration = 40, spells = { { id = 133, dmg = 44000, dps = 1100 } } }
    NS.SetByPath("toast.fights", true)
    -- The store's order follows the epoch, so it moves with the clock.
    S.M.time = function() return 1798000000 + S.M.__now end
    one(logged(NS, function() fight(S, 200, 26) end), ": first on its board")
    one(logged(NS, function() fight(S, 400, 27, worse) end), ": 2.1% behind the best")
    local lines = logged(NS, function() fight(S, 600, 28, better) end)
    one(lines, "[Toast] new best ")
    none(lines, "no toast")
    NS.SetByPath("toast.fights", false)
    one(logged(NS, function() fight(S, 800, 29, worse) end), ": fight toasts are off")
    if RETAIL then
        local record = { id = "r-1", race = { status = "incomplete", length = 60 } }
        one(logged(NS, function() NS.BestToast.OnRace(record) end), "no toast for r-1: the race is not complete")
        NS.SetByPath("toast.races", false)
        one(logged(NS, function() NS.BestToast.OnRace(record) end), "no toast for r-1: race toasts are off")
        none(logged(NS, function() NS.BestToast.OnFight(record) end), "no toast")
    end
end)

-- red under: the lists' own writes in silence
test("debug coverage: DC-14 a lane's ignore list writes a line for each change", function()
    local NS = boar().NS
    local I = NS.LaneIgnore
    one(logged(NS, function() I.Add("player", 133) I.Add("player", 133) end), "[Set] lanes.player.ignore + 133")
    one(logged(NS, function() I.Remove("player", 133) I.Remove("player", 133) end), "[Set] lanes.player.ignore - 133")
    local seeds = 0
    for _ in pairs(NS.IgnoreSeedSet("pet")) do seeds = seeds + 1 end
    one(logged(NS, function() I.OnVerb("reset pet") end), ("[Set] lanes.pet.ignore reset: %d spells"):format(seeds))
    silent(NS, function() I.Add("pet", 133) I.ResetToSeed("pet") end)
end)

-- red under: the refusals in chat alone, or one said twice
test("debug coverage: DC-15 test mode, the sim and a share say what refused them", function()
    local S = boar()
    local NS = S.NS
    local function refused(what, want, fn)
        local lines = logged(NS, fn)
        one(lines, ("[Test] %s refused: %s"):format(what, want))
        assertEqual(count(lines, "refused"), 1)
        T.assertFalse(NS.Preview.IsActive())
    end
    local function test_() NS.Preview.Start({ mode = "test" }) end
    local function sim() NS.Sim.Start() end
    fight(S, 200, 26)
    local record = NS.Recorder.List()[1]
    S.M.UnitAffectingCombat = function() return true end
    refused("test", "in combat", test_)
    refused("sim", "in combat", sim)
    one(logged(NS, function() NS.Share.Send(record, "SAY") end), "[Share] refused: in combat")
    S.M.UnitAffectingCombat = function() return false end
    NS.Compat.InGroup = function() return true end
    refused("sim", "in a group", sim)
    NS.Compat.InGroup = function() return false end
    NS.Compat.InInstance = function() return true end
    refused("sim", "in an instance", sim)
    refused("sim", "in an instance", function() NS.Sim.RunVerb("start " .. NS.Sim.DEFAULT) end)
    NS.Compat.InInstance = function() return false end
    F.enter(S, 400)
    S.M.InCombatLockdown = function() return false end
    refused("test", "a fight is being read", test_)
    F.leave(S, 401)
    F.run(S, 500)
    NS.Compat.ChatLocked = function() return true end
    one(logged(NS, function() NS.Share.Send(record, "SAY") end), "[Share] refused: the client has chat locked")
    NS.Compat.ChatLocked = function() return false end
    if RETAIL then
        NS.SetByPath("race.enabled", false)
        one(logged(NS, function() NS.Preview.TestRace("idle") end), "[Test] test refused: Race mode is off")
        NS.SetByPath("race.enabled", true)
        NS.Race.Arm(60)
        refused("test", "a race is on", test_)
        NS.Race.Cancel()
    end
    test_()
    assertTrue(NS.Preview.IsActive())
    one(logged(NS, sim), "[Test] sim refused: test mode is on")
    one(logged(NS, function() NS.ApplyEnabled(false) end), "[Test] test off (stood down)")
end)

-- red under: the first-run picker in silence
test("debug coverage: DC-16 the skin picker held, shown and closed are one line each", function()
    local inst = T.load{}
    local NS, M = inst.NS, inst.mocks
    NS.HideSkinPicker()
    NS.db.profile.skin.pickerSeen = false
    local inCombat = true
    M.InCombatLockdown = function() return inCombat end
    local lines = logged(NS, function() for _ = 1, 5 do NS.MaybeShowSkinPicker() end end)
    one(lines, "[Skin] picker held: in combat")
    none(lines, "picker shown")
    inCombat = false
    lines = logged(NS, function() M.__fire("PLAYER_REGEN_ENABLED") M.__fireTimers() end)
    one(lines, "[Skin] picker shown")
    lines = logged(NS, function() NS.MaybeShowSkinPicker() NS.HideSkinPicker() end)
    none(lines, "picker shown")
    one(lines, "[Skin] picker closed")
    silent(NS, function() NS.MaybeShowSkinPicker() NS.HideSkinPicker() end)
end)
