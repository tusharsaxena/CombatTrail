local _, NS = ...
-- modules/Retention.lua — how long stored fights are kept (spec §5, plan Task 2.5). The purge removes
-- every fight older than `history.days` days (0 keeps them for ever), except a fight holding a best
-- while `history.keepBests` is on (modules/Bests.lua HoldingIDs: a fight board's, a race board's or
-- its clean view's, so races follow the one rule, Race mode spec §3.5), then keeps the newest `history.maxFights`
-- (0 is no cap) of the fights holding no best, every best beside them and not counted (the owner's ruling of
-- 2026-12-30, CT-02: more bests than the cap took every other fight). With `keepBests` off no fight is a best
-- here, so the cap counts them all. It runs at login (and every stand-up), once a
-- day while logged in (out of combat), and from `/ct purge`. Each run also puts db.global.fightOrder back in step
-- with the store (newest first, no id without its record), and sweeps the talent loadouts and the
-- equipment sets no fight refers to any more (modules/Loadouts.lua). FIGHTS_CHANGED fires once when anything was removed.
--
-- THE LOGS' BOUND (CombatTrail #11). A fight's saved Combat Sequence is the one part of a record that grows
-- with the fight (docs/performance.md, *Stored size*), and a best-holding fight is kept for ever, so
-- after the age and the cap each run strips the log (`log`, `logDropped`, `logTargets`) from every
-- stored fight but the newest `sequence.store.fights` that carry one (100; 0 keeps every log). The fight
-- itself stays: its Combat Sequence section then says no log was saved. Between runs the fights stored this session
-- add theirs, so the bound holds from the next run.
--
-- A record written by a later version (modules/Recorder.lua's Recorder.Known) is never removed and
-- never listed.
--
-- THE DAILY RUN is an AceTimer on the addon object: the stand-down's CancelAllTimers takes it, and
-- Retention.Sync (from NS.RegisterGameEvents) arms it again at the stand-up. It registers no event.
--
-- THE SIZE. Retention.EstimateBytes answers about how many bytes the store takes in SavedVariables,
-- for the History page's count and size (plan Task 4.5). Retention.SizeOf measures one value the way
-- the client writes it: `["key"] = value,` lines, one tab per level, `-- [n]` after an array entry.

local Retention = {}
NS.Retention = Retention

local Secrets = NS.Secrets
local L = NS.L

Retention.DAY = 86400
--- How often the purge runs while logged in (seconds).
Retention.PERIOD = 86400

--- How soon a daily run that landed in a fight is asked again (seconds).
Retention.RETRY = 60

local timer

-- The size cache (THE SIZE CACHE, below).
local recBytes = setmetatable({}, { __mode = "k" })   -- record -> sizeOf(record, 2)
local Stepper = LibStub and LibStub("LibKa0s-Stepper-1.0", true)
local counter                                         -- the stepper, made on first use
local queue, cursor                                   -- the records still to count, and where we are
local dearest = 0                                     -- the dearest record's ms in this count
local waiting = {}                                    -- onReady callbacks for the running count

local function debug(fmt, ...)
    if NS.Debug then NS.Debug("Retention", fmt, ...) end
end
-- Writes a purge's own lines: the gated sink, or atLogin while the login's purge runs (DC-4).
local purgeLog = debug

local function setting(key)
    return NS.GetSetting and NS.GetSetting("history." .. key)
end

local function wholeOr0(v)
    v = Secrets.PlainNumber(v)
    if not v or v < 1 then return 0 end
    return math.floor(v)
end

-- ── the purge ───────────────────────────────────────────────────────────────────────────────────

-- The newest `sequence.store.fights` (0: all) of `records` (newest first) that carry a log keep it; every
-- older one's log goes. Answers how many logs went.
local function byLogs(records)
    local keep = wholeOr0(NS.GetSetting and NS.GetSetting("sequence.store.fights"))
    if keep == 0 then return 0 end
    local seen, stripped = 0, 0
    for _, r in ipairs(records) do
        if type(r.log) == "table" then
            seen = seen + 1
            if seen > keep then
                r.log, r.logDropped, r.logTargets = nil, nil, nil
                stripped = stripped + 1
            end
        end
    end
    return stripped
end

local function newerFirst(a, b)
    local ta, tb = a.t or 0, b.t or 0
    if ta ~= tb then return ta > tb end
    return tostring(a.id) > tostring(b.id)
end

-- The records this version reads, newest first, straight from the store (not the order, which this
-- run repairs).
local function known(fights)
    local out = {}
    for id, r in pairs(fights) do
        if NS.Recorder.Known(r) and r.id == id then out[#out + 1] = r end
    end
    table.sort(out, newerFirst)
    return out
end

-- Remove the records older than the cutoff that hold no best; answers the survivors, newest first.
local function byAge(records, holding, now, fights)
    local days = wholeOr0(setting("days"))
    if days == 0 then return records, 0 end
    local cutoff, kept, removed = now - days * Retention.DAY, {}, 0
    for _, r in ipairs(records) do
        if type(r.t) == "number" and r.t < cutoff and not holding[r.id] then
            fights[r.id] = nil
            removed = removed + 1
        else
            kept[#kept + 1] = r
        end
    end
    return kept, removed
end

-- Keep the newest `maxFights` of `records` (newest first) that hold no best, and every one that does.
local function byCap(records, holding, fights)
    local cap = wholeOr0(setting("maxFights"))
    if cap == 0 then return records, 0 end
    local kept, counted, removed = {}, 0, 0
    for _, r in ipairs(records) do
        local best = holding[r.id]
        if not best then counted = counted + 1 end
        if best or counted <= cap then
            kept[#kept + 1] = r
        else
            fights[r.id] = nil
            removed = removed + 1
        end
    end
    return kept, removed
end

--- Purge the store to the History settings, measured from `now`.
--- @param now number|nil  the epoch ages are measured from (time())
--- @return number removed
--- @return number stripped  the older fights whose log went
function Retention.Purge(now)
    local g = NS.db and NS.db.global
    if type(g) ~= "table" or type(g.fights) ~= "table" then return 0, 0 end
    now = Secrets.PlainNumber(now) or time()
    local fights = g.fights
    local records = known(fights)
    local holding = setting("keepBests") == true and NS.Bests.HoldingIDs(records) or {}
    local aged, cut
    records, aged = byAge(records, holding, now, fights)
    records, cut = byCap(records, holding, fights)
    local stripped = byLogs(records)
    local order = {}
    for i, r in ipairs(records) do order[i] = r.id end
    g.fightOrder = order
    local removed = aged + cut
    if removed > 0 then
        purgeLog("purged %d fight(s): %d by age, %d over the cap", removed, aged, cut)
        if NS.Loadouts and NS.Loadouts.Sweep then NS.Loadouts.Sweep(fights) end
        if NS.Bests then NS.Bests.Invalidate() end
    end
    if stripped > 0 then purgeLog("stripped the log from %d older fight(s)", stripped) end
    if removed > 0 or stripped > 0 then NS.SendBus(NS.MSG.FIGHTS_CHANGED) end
    return removed, stripped
end

-- ── when it runs ────────────────────────────────────────────────────────────────────────────────

local function arm(delay)
    local addon = NS.addon
    if addon and addon.CancelTimer and timer then addon:CancelTimer(timer) end
    timer = nil
    if addon and addon.ScheduleTimer then
        timer = addon:ScheduleTimer(Retention.OnTimer, delay or Retention.PERIOD)
    end
end

-- A sim runs (its session or its fight): a destructive command waits for it or refuses (the Sim
-- document's H5, test-sim 2026-12-09 TS-13). The purge touches only the real store, never the sample,
-- but nothing destructive runs under a session.
local function simRunning()
    return NS.Sim ~= nil and type(NS.Sim.Running) == "function" and NS.Sim.Running() == true
end

-- In combat, while a fight is open or settling, or while a sim runs, the purge waits
-- (docs/performance.md). Answers what it waits for, or nil.
local function busy()
    if InCombatLockdown and InCombatLockdown() then return "in combat" end
    if simRunning() then return "a sim runs" end
    if NS.Fight ~= nil and NS.Fight.Current() ~= nil then return "a fight is open" end
    return nil
end

-- THE LINES (DC-4). Logging is off at every login, so what the login's purge removed is held until it
-- is turned on (DebugAtEnable); `loginRun` says the next purge is still the login's when it had to
-- wait. A wait is one line, however often it is asked again.
local HELD = "retention:held"
local loginRun = false

local function atLogin(fmt, ...)
    NS.DebugAtEnable("Retention", fmt, ...)
end

local function hold(why)
    NS.DebugOnce(HELD, "Retention", "purge held: %s", why)
    arm(Retention.RETRY)
end

local function runNow()
    if loginRun then purgeLog = atLogin end
    loginRun = false
    NS.DebugLog.DebugForget(HELD)
    Retention.Purge(time())
    purgeLog = debug
    arm()
end

--- The daily run: purge, then arm the next one. A run that lands in a fight is asked again shortly.
function Retention.OnTimer()
    timer = nil
    if NS.IsStoodDown and NS.IsStoodDown() then return end
    local why = busy()
    if why then return hold(why) end
    runNow()
end

--- The login (and stand-up) run, from NS.RegisterGameEvents: purge now and arm the daily timer. In
--- combat or a fight (a /reload in combat, a mid-pull /ct enable) it waits like the daily run.
function Retention.Sync()
    loginRun = true
    local why = busy()
    if why then return hold(why) end
    runNow()
end

--- The stand-down: the timer went with CancelAllTimers; forget its handle.
function Retention.Suspend()
    timer = nil
    if counter then counter:Cancel() end
    queue, cursor, waiting = nil, nil, {}
end

--- The daily timer's handle, or nil while none is armed (the suites).
function Retention.Timer()
    return timer
end

--- `/ct purge`: purge now and say how many fights went, in one line; refused, in one line, while a
--- sim runs (TS-13).
function Retention.OnVerb()
    if simRunning() then
        debug("purge refused: a sim runs")
        NS.Print(L["Purge is not available while a sim runs."])
        return 0
    end
    local removed, stripped = Retention.Purge(time())
    if removed == 0 and stripped == 0 then debug("purge: nothing to remove") end
    if removed == 0 then
        NS.Print(L["No stored fight was old enough to remove."])
    elseif removed == 1 then
        NS.Print(L["Removed 1 stored fight."])
    else
        NS.Print(L["Removed %d stored fights."]:format(removed))
    end
    return removed
end

-- ── the size ────────────────────────────────────────────────────────────────────────────────────

local sizeOf

local function keySize(k)
    if type(k) == "number" then return #tostring(k) + 2 end      -- [1]
    return #tostring(k) + 4                                        -- ["k"]
end

local function scalarSize(v)
    local kind = type(v)
    if kind == "string" then return #("%q"):format(v) end
    if kind == "number" then return #("%.14g"):format(v) end
    if kind == "boolean" then return v and 4 or 5 end
    return 3                                                       -- nil
end

local function tableSize(t, depth)
    local bytes, n = 2, #t                    -- "{" and "}" (the newline after "{" is counted below)
    for i = 1, n do
        -- tabs, the value, ", -- [i]" and the newline
        bytes = bytes + depth + sizeOf(t[i], depth + 1) + 8 + #tostring(i) + 1
    end
    for k, v in pairs(t) do
        if not (type(k) == "number" and k >= 1 and k <= n and k == math.floor(k)) then
            -- tabs, the key, " = ", the value, "," and the newline
            bytes = bytes + depth + keySize(k) + 3 + sizeOf(v, depth + 1) + 2
        end
    end
    return bytes + 1 + depth - 1
end

sizeOf = function(v, depth)
    if type(v) == "table" then return tableSize(v, depth) end
    return scalarSize(v)
end

--- About how many bytes `v` takes in a SavedVariables file.
--- @return number bytes
function Retention.SizeOf(v)
    return sizeOf(v, 1)
end

-- THE SIZE CACHE (PL-R-CombatTrail F1, the 2026-12-19 perf audit's row 1). Sizing the whole store
-- costs 130 to 150 ms at 500 to 1000 fights, so each record's size is counted once and kept, weakly
-- keyed by the record: SizeOf(fights) is then a walk of the keys and a sum. FIGHT_SAVED adds a record
-- and moves no other (the cache stays; the new one is counted on the next ask); FIGHTS_CHANGED (a
-- note, a usage edit, a delete, a purge, whose log strip changes records in place) drops every count.
-- The fight order, the loadouts and the equipment sets are small and sized fresh on every ask. A cold
-- store is counted in steps (LibKa0s-Stepper-1.0, at most 5 ms a step, paused in combat, canceled at
-- the stand-down), and Retention.StoreBytes answers nil meanwhile: the History page says
-- "counting…" and repaints when the count lands, and `/ct diag` says so.

-- (The cache's locals are declared beside the daily timer's, above: Retention.Suspend reaches them.)

--- A record misses fewer than this many counts: the ask counts them in its own frame.
Retention.WARM_MAX = 8
--- At most this many records a step, whatever the clock says (a client with no debugprofilestop).
Retention.COUNT_PER_STEP = 16

local function recordSize(v)
    if type(v) ~= "table" then return scalarSize(v) end
    local b = recBytes[v]
    if not b then
        b = sizeOf(v, 2)
        recBytes[v] = b
    end
    return b
end

-- tableSize(fights, 1), every value's size read through the cache.
local function fightsSize(t)
    local bytes, n = 2, #t
    for i = 1, n do bytes = bytes + 1 + recordSize(t[i]) + 8 + #tostring(i) + 1 end
    for k, v in pairs(t) do
        if not (type(k) == "number" and k >= 1 and k <= n and k == math.floor(k)) then
            bytes = bytes + 1 + keySize(k) + 3 + recordSize(v) + 2
        end
    end
    return bytes + 1
end

local function smallParts(g)
    return Retention.SizeOf(g.fightOrder or {}) + Retention.SizeOf(g.loadouts or {})
        + Retention.SizeOf(g.gearSets or {})
end

local function misses(fights, cap)
    local n = 0
    for _, v in pairs(fights) do
        if type(v) == "table" and not recBytes[v] then
            n = n + 1
            if cap and n > cap then return n end
        end
    end
    return n
end

--- About how many bytes the fight store takes in SavedVariables: the fights, their order and the
--- talent loadouts and equipment sets they refer to. Counts every record it has no count for in the
--- caller's frame: the History page and `/ct diag` ask Retention.StoreBytes instead.
--- @return number bytes
function Retention.EstimateBytes()
    local g = NS.db and NS.db.global
    if type(g) ~= "table" then return 0 end
    return fightsSize(g.fights or {}) + smallParts(g)
end

local function finishCount()
    queue, cursor = nil, nil
    local list = waiting
    waiting = {}
    for _, fn in ipairs(list) do fn() end
end

local function clockMs()
    return type(debugprofilestop) == "function" and debugprofilestop() or nil
end

local function countStep(budget)
    local g = NS.db and NS.db.global
    local fights = type(g) == "table" and g.fights or {}
    if not queue then
        queue, cursor, dearest = {}, 1, 0
        for _, v in pairs(fights) do
            if type(v) == "table" and not recBytes[v] then queue[#queue + 1] = v end
        end
    end
    -- A record is not split, so the step stops while the next one would still fit: the clock read
    -- after each, against the budget less the dearest record this count has met.
    local t0, done = clockMs(), 0
    local last = t0
    while cursor <= #queue do
        recordSize(queue[cursor])
        queue[cursor] = false
        cursor, done = cursor + 1, done + 1
        if done >= Retention.COUNT_PER_STEP then break end
        local t1 = clockMs()
        if t0 and t1 then
            if t1 - last > dearest then dearest = t1 - last end
            last = t1
            if t1 - t0 + dearest >= budget then break end
        end
    end
    if cursor <= #queue then return false end
    finishCount()
    return true
end

local function stepper()
    if counter or not (Stepper and Stepper.New) then return counter end
    counter = Stepper:New({
        name      = "storeBytes",
        step      = countStep,
        lifecycle = NS.lifecycle,
        debug     = function(tag, msg) if NS.Debug then NS.Debug(tag, "%s", msg) end end,
    })
    return counter
end

-- Queue `onReady` for the stepped count's landing, once.
local function addWaiter(onReady)
    if type(onReady) ~= "function" then return end
    for _, fn in ipairs(waiting) do if fn == onReady then return end end
    waiting[#waiting + 1] = onReady
end

-- The stepped count under way, or a new one started; nil when none can run.
local function runningCount()
    local st = stepper()
    if st and (st:IsRunning() or st:Start()) then return st end
    return nil
end

--- The store's size for a readout: a number when every record is counted (or few are missing, which
--- are counted now), else nil, and a stepped count starts (or goes on); `onReady` runs once it lands.
--- With no stepper (no LibKa0s, or no C_Timer) it counts in the caller's frame.
--- @param onReady function|nil
--- @return number|nil bytes
function Retention.StoreBytes(onReady)
    local g = NS.db and NS.db.global
    if type(g) ~= "table" then return 0 end
    local fights = g.fights or {}
    local running = counter and counter:IsRunning()
    if not running and misses(fights, Retention.WARM_MAX) <= Retention.WARM_MAX then
        return Retention.EstimateBytes()
    end
    if not runningCount() then return Retention.EstimateBytes() end
    addWaiter(onReady)
    return nil
end

--- Whether a stepped count is under way.
function Retention.Counting()
    return counter ~= nil and counter:IsRunning() == true
end

--- Forget every record's count (FIGHTS_CHANGED: a record may have changed in place). A running
--- count starts its walk again on its next step.
function Retention.ForgetSizes()
    for k in pairs(recBytes) do recBytes[k] = nil end
    queue, cursor = nil, nil
end

--- One step of the count, as the stepper runs it (the offline perf scenario drives it a step a
--- "frame"): answers true when every record is counted.
Retention.__countStep = countStep

--- The counts held (the suites).
function Retention.__sizesHeld()
    local n = 0
    for _ in pairs(recBytes) do n = n + 1 end
    return n
end

do
    local bus = NS.NewBusTarget and NS.NewBusTarget()
    if bus then
        bus:RegisterMessage(NS.MSG.FIGHTS_CHANGED, function() Retention.ForgetSizes() end)
    end
end
