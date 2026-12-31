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
