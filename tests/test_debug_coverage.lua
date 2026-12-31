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
