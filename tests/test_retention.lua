-- tests/test_retention.lua — modules/Retention.lua (plan Task 2.5, spec §5): the purge drops fights
-- older than `history.days` (0 keeps them for ever) except those holding a best (`history.keepBests`),
-- then keeps the newest `history.maxFights` of those holding none (CT-02), then strips the Combat Log
-- from every fight but the newest `log.store.fights` carrying one; it runs at login, on a daily timer
-- while logged in and from `/ct purge`, and fires FIGHTS_CHANGED once. EstimateBytes sizes the store
-- as SavedVariables writes it.

local T = _G.CT_TEST
local test, assertEqual, assertTrue, assertFalse, assertNil =
    T.test, T.assertEqual, T.assertTrue, T.assertFalse, T.assertNil

local DAY = 86400
local NOW = 2000000000

local function fresh(mutate)
    local inst = T.load{ mutate = mutate }
    return inst.NS, inst.mocks, inst
end

-- An instance that logs in over `seeded` SavedVariables (the client's login: the store is read, then
-- OnInitialize and OnEnable run).
local function boot(seeded)
    local inst = T.load{ init = false }
    _G.CombatTrailDB = seeded
    local AceAddon = inst.mocks.LibStub("AceAddon-3.0")
    AceAddon:InitializeAddon(inst.NS)
    AceAddon:EnableAddon(inst.NS)
    return inst.NS, inst.mocks, inst
end

local n = 0
local function rec(o)
    n = n + 1
    return {
        schema = 1, id = o.id or ("f-" .. n), t = o.t, duration = 60, status = "final",
        who = { name = "Mockflame", realm = "Mockrealm", client = "retail", specID = 63 },
        identity = { content = "world", targetName = "Boar" },
        boardKey = o.boardKey, dps = o.dps or 100, loadout = o.loadout,
    }
end

local function store(NS) return NS.db.global.fights, NS.db.global.fightOrder end

local function count(NS)
    local c = 0
    for _ in pairs(NS.db.global.fights) do c = c + 1 end
    return c
end

local function heardChanged(NS)
    local heard = { n = 0 }
    NS.NewBusTarget():RegisterMessage(NS.MSG.FIGHTS_CHANGED, function() heard.n = heard.n + 1 end)
    return heard
end

test("retention: only the newest log.store.fights fights keep their log, bests included", function()
    local NS = fresh()
    local R = NS.Recorder
    assertEqual(NS.GetSetting("sequence.store.fights"), NS.Constants.LOG.FIGHTS, "100 by default")
    local function logged(o)
        local r = rec(o)
        r.log, r.logDropped, r.logTargets = { { t = 0, k = 9 }, { t = 1, k = 6, u = 1, a = 5 } }, 3, { { name = "Boar" } }
        return r
    end
    local oldBest = logged({ t = NOW - 3 * DAY, boardKey = "c:9:0", dps = 999 })
    local older = logged({ t = NOW - 2 * DAY, boardKey = "c:9:0", dps = 10 })
    local bare = rec({ t = NOW - 1.5 * DAY })
    local newer = logged({ t = NOW - 1 * DAY })
    local newest = logged({ t = NOW - 0.5 * DAY })
    for _, r in ipairs({ oldBest, older, bare, newer, newest }) do R.Save(r) end
    NS.SetByPath("sequence.store.fights", 2)
    local heard = heardChanged(NS)
    assertEqual(NS.Retention.Purge(NOW), 0, "no fight removed: only logs")
    assertEqual(heard.n, 1, "FIGHTS_CHANGED once: the stored size moved")
    local fights = store(NS)
    assertTrue(fights[newest.id].log ~= nil and fights[newer.id].log ~= nil, "the newest two with a log keep it")
    assertEqual(fights[newer.id].logDropped, 3)
    assertTrue(fights[bare.id] ~= nil, "a fight with no log is not counted")
    for _, r in ipairs({ older, oldBest }) do
        local kept = fights[r.id]
        assertTrue(kept ~= nil, "the fight itself stays")
        assertNil(kept.log)
        assertNil(kept.logDropped)
        assertNil(kept.logTargets)
    end
    assertNil(NS.CombatLog.Of(fights[oldBest.id]), "a best-holding fight's log goes too")
    assertEqual(NS.Retention.Purge(NOW), 0)
    assertEqual(heard.n, 1, "nothing more to strip: no message")
    NS.SetByPath("sequence.store.fights", 0)
    local again = logged({ t = NOW - 4 * DAY, boardKey = "c:8:0" })
    R.Save(again)
    NS.Retention.Purge(NOW)
    assertTrue(store(NS)[again.id].log ~= nil, "0 keeps every log")
end)

-- CT-01 (2026-12-30): 90 days by default, 7 until then. No schema step: a stored value is the player's own.
test("retention: fights are kept for 90 days where nothing was chosen, and a stored choice stays", function()
    local function keptFor(days, stamp)
        local NS = boot({ global = { schemaVersion = stamp or T.NS.SCHEMA_VERSION },
            profileKeys = {}, profiles = { Default = { history = { days = days } } } })
        return NS.GetSetting("history.days"), NS
    end
    -- red under: a default still at 7
    local days, NS = keptFor(nil)
    assertEqual(days, 90)
    local old, edge = rec({ t = NOW - 91 * DAY }), rec({ t = NOW - 90 * DAY })
    NS.Recorder.Save(old)
    NS.Recorder.Save(edge)
    assertEqual(NS.Retention.Purge(NOW), 1)
    assertNil(NS.db.global.fights[old.id], "older than 90 days")
    assertTrue(NS.db.global.fights[edge.id] ~= nil, "exactly 90 days old is not older")
    -- red under: a step that moves a stored 30, as the other addons' does; here it was never the default
    for _, chosen in ipairs({ 7, 14, 30, 0 }) do
        assertEqual((keptFor(chosen)), chosen)
        assertEqual((keptFor(chosen, T.NS.SCHEMA_VERSION - 1)), chosen, "from the build before")
    end
end)

test("retention: purge removes >7 days except bests", function()
    local NS = fresh()
    NS.db.profile.history.days = 7
    local R = NS.Recorder
    -- Each on its own board, so each is its board's best; then a second, weaker one on a shared board.
    local oldBest = rec({ t = NOW - 10 * DAY, boardKey = "c:1:0", dps = 900 })
    local oldPlain = rec({ t = NOW - 9 * DAY, boardKey = "c:1:0", dps = 100 })
    local oldUnknown = rec({ t = NOW - 8 * DAY })
    local fresh1 = rec({ t = NOW - 1 * DAY, boardKey = "c:2:0" })
    local edge = rec({ t = NOW - 7 * DAY, boardKey = "c:3:0", dps = 1 })
    for _, r in ipairs({ oldBest, oldPlain, oldUnknown, fresh1, edge }) do R.Save(r) end
    local heard = heardChanged(NS)
    local removed = NS.Retention.Purge(NOW)
    assertEqual(removed, 2)
    local fights, order = store(NS)
    assertTrue(fights[oldBest.id] ~= nil, "a best is kept however old")
    assertNil(fights[oldPlain.id], "older than 7 days and no best")
    assertNil(fights[oldUnknown.id], "an unknown target holds no best")
    assertTrue(fights[fresh1.id] ~= nil)
    assertTrue(fights[edge.id] ~= nil, "exactly 7 days old is not older")
    assertEqual(#order, 3, "the order follows the store")
    assertEqual(order[1], fresh1.id, "newest first")
    assertEqual(heard.n, 1, "FIGHTS_CHANGED once")
    assertEqual(NS.Retention.Purge(NOW), 0, "nothing left to remove")
    assertEqual(heard.n, 1, "no message when nothing was removed")
end)

test("retention: a race holding a best survives the purge", function()
    local NS = fresh()
    NS.db.profile.history.days = 7
    local R = NS.Recorder
    -- Three old races on one race board: the fastest holds it, a flagged one is beaten by it, and the
    -- clean board's holder is the fastest clean one. A slower clean race holds neither and goes.
    local function race(o)
        local r = rec({ t = o.t, boardKey = "t:31146:80:Training Dummy:0", dps = 50 })
        r.identity.content = "dummy"
        r.identity.targetCreatureID = 31146
        r.race = { length = 60, kind = "single", status = o.status or "complete", flags = o.flags or {},
                   score = o.dps * 60, dps = o.dps }
        return r
    end
    local best = race({ t = NOW - 20 * DAY, dps = 3000, flags = { died = true } })
    local cleanBest = race({ t = NOW - 19 * DAY, dps = 2000 })
    local slower = race({ t = NOW - 18 * DAY, dps = 1000 })
    local incomplete = race({ t = NOW - 17 * DAY, dps = 9000, status = "incomplete" })
    for _, r in ipairs({ best, cleanBest, slower, incomplete }) do R.Save(r) end
    assertEqual(NS.Retention.Purge(NOW), 2)
    local fights = store(NS)
    assertTrue(fights[best.id] ~= nil, "the race board's best is kept")
    assertTrue(fights[cleanBest.id] ~= nil, "the clean board's best is kept")
    assertNil(fights[slower.id], "a race holding no best ages out")
    assertNil(fights[incomplete.id], "an incomplete race never holds a best")
end)

test("retention: keepBests off lets an old best go", function()
    local NS = fresh()
    NS.db.profile.history.keepBests = false
    local old = rec({ t = NOW - 100 * DAY, boardKey = "c:1:0" })
    NS.Recorder.Save(old)
    assertEqual(NS.Retention.Purge(NOW), 1)
    assertNil(NS.db.global.fights[old.id])
end)

test("retention: days=0 keeps forever", function()
    local NS = fresh()
    NS.db.profile.history.days = 0
    for i = 1, 5 do NS.Recorder.Save(rec({ t = NOW - (100 + i) * DAY })) end
    assertEqual(NS.Retention.Purge(NOW), 0)
    assertEqual(count(NS), 5)
end)

test("retention: purge of 600 fights keeps the bests and the newest 500 beside them", function()
    local NS = fresh()
    NS.db.profile.history.days = 0     -- the cap alone
    local bests = {}
    for i = 1, 600 do
        -- The 20 oldest each hold a board of their own; the rest share one board, where the newest
        -- of them (the highest DPS) is the best.
        local r
        if i <= 20 then
            r = rec({ t = NOW - (1000 - i) * 60, boardKey = "c:" .. (5000 + i) .. ":0" })
            bests[#bests + 1] = r.id
        else
            r = rec({ t = NOW - (1000 - i) * 60, boardKey = "c:1:0", dps = i })
        end
        NS.Recorder.Save(r)
    end
    local sharedBest = NS.db.global.fightOrder[1]
    local removed = NS.Retention.Purge(NOW)
    -- 21 bests and 579 others: the cap counts the others alone (CT-02).
    assertEqual(removed, 79)
    assertEqual(count(NS), 521)
    assertEqual(#NS.db.global.fightOrder, 521)
    for _, id in ipairs(bests) do assertTrue(NS.db.global.fights[id] ~= nil, "best " .. id .. " kept") end
    assertTrue(NS.db.global.fights[sharedBest] ~= nil)
    -- The oldest non-bests went: the 79 after the 20 bests.
    local fights = NS.db.global.fights
    local oldestLeft = math.huge
    for _, r in pairs(fights) do
        if r.boardKey == "c:1:0" and r.t < oldestLeft then oldestLeft = r.t end
    end
    assertEqual(oldestLeft, NOW - (1000 - 100) * 60)
end)

-- `bests` fights each holding a board of its own, then `others` (newer, or older with `older`) holding none.
local function capStore(cap, bests, others, older)
    local NS = fresh()
    NS.db.profile.history.days, NS.db.profile.history.maxFights = 0, cap
    local ids = { best = {}, other = {} }
    for i = 1, bests do
        local r = rec({ t = NOW - 1000 - i, boardKey = "c:" .. (7000 + i) .. ":0" })
        NS.Recorder.Save(r)
        ids.best[i] = r.id
    end
    for i = 1, others do   -- newest first
        local r = rec({ t = NOW - (older and 5000 or 0) - i })
        NS.Recorder.Save(r)
        ids.other[i] = r.id
    end
    return NS, ids
end

local function stored(NS, list)
    local c = 0
    for _, id in ipairs(list) do if NS.db.global.fights[id] then c = c + 1 end end
    return c
end

-- The owner's ruling of 2026-12-30 (CT-02): his store held more bests than the cap, so every purge took
-- nearly every other fight, whatever the days said.
test("retention: the cap counts only the fights holding no best", function()
    -- red under: a cap counting the bests (40 over 10 took all 8 others, the newest among them)
    for _, older in ipairs({ false, true }) do
        local NS, ids = capStore(10, 40, 8, older)
        assertEqual(NS.Retention.Purge(NOW), 0, "8 others under a cap of 10")
        assertEqual(stored(NS, ids.best) .. "/" .. stored(NS, ids.other), "40/8")
    end
end)

test("retention: past the cap only the oldest fights holding no best go", function()
    local NS, ids = capStore(10, 40, 14)
    assertEqual(NS.Retention.Purge(NOW), 4)
    assertEqual(stored(NS, ids.best), 40)
    for i, id in ipairs(ids.other) do
        assertEqual(NS.db.global.fights[id] ~= nil, i <= 10, "the newest 10 stay: " .. i)
    end
    assertEqual(#NS.db.global.fightOrder, 50, "the order follows the store")
    assertEqual(NS.Retention.Purge(NOW), 0, "a second run removes nothing")
end)

test("retention: with keepBests off the cap counts every fight", function()
    local NS, ids = capStore(10, 40, 8)
    NS.db.profile.history.keepBests = false
    assertEqual(NS.Retention.Purge(NOW), 38)
    assertEqual(stored(NS, ids.other), 8, "the newest")
    assertEqual(stored(NS, ids.best), 2, "a best is not exempt")
end)

test("retention: a cap of 0 keeps any number, bests or not", function()
    local NS = capStore(0, 40, 30)
    assertEqual(NS.Retention.Purge(NOW), 0)
    NS.db.profile.history.keepBests = false
    assertEqual(NS.Retention.Purge(NOW), 0)
    assertEqual(count(NS), 70)
end)

test("retention: maxFights 0 is no cap", function()
    local NS = fresh()
    NS.db.profile.history.days, NS.db.profile.history.maxFights = 0, 0
    for i = 1, 30 do NS.Recorder.Save(rec({ t = NOW - i })) end
    assertEqual(NS.Retention.Purge(NOW), 0)
    assertEqual(count(NS), 30)
end)

test("retention: a purge sweeps the loadouts no fight holds any more", function()
    local NS = fresh()
    local keyOld = NS.Loadouts.Store("OLDSTRING")
    local keyNew = NS.Loadouts.Store("NEWSTRING")
    NS.Recorder.Save(rec({ t = NOW - 100 * DAY, loadout = keyOld }))
    NS.Recorder.Save(rec({ t = NOW, loadout = keyNew }))
    assertEqual(NS.Loadouts.Count(), 2)
    NS.Retention.Purge(NOW)
    assertEqual(NS.Loadouts.Count(), 1)
    assertNil(NS.Loadouts.Get(keyOld))
    assertTrue(NS.Loadouts.Get(keyNew) ~= nil)
end)

test("retention: the purge repairs an order that lost step with the store", function()
    local NS = fresh()
    local a, b = rec({ t = NOW - 10 }), rec({ t = NOW - 5 })
    NS.db.global.fights[a.id], NS.db.global.fights[b.id] = a, b
    NS.db.global.fightOrder = { "ghost", a.id }
    assertEqual(NS.Retention.Purge(NOW), 0, "a dangling id is not a removed fight")
    local order = NS.db.global.fightOrder
    assertEqual(#order, 2)
    assertEqual(order[1], b.id)
    assertEqual(order[2], a.id)
end)

test("retention: a record from a later version is left alone", function()
    local NS = fresh()
    local future = rec({ t = NOW - 400 * DAY })
    future.schema = 99
    NS.db.global.fights[future.id] = future
    assertEqual(NS.Retention.Purge(NOW), 0)
    assertTrue(NS.db.global.fights[future.id] ~= nil)
    assertNil(NS.Recorder.Get(future.id), "never listed")
end)

test("retention: the purge runs at login and on a daily timer", function()
    -- At the current stamp, so the schema 2 wipe (core/Database.lua) does not empty it first.
    local seeded = {
        global = { schemaVersion = T.NS.SCHEMA_VERSION, fights = {}, fightOrder = {} },
    }
    local old = rec({ t = 1000 })          -- 1970: far older than 90 days
    seeded.global.fights[old.id] = old
    seeded.global.fightOrder = { old.id }
    local NS, M = boot(seeded)
    assertNil(NS.db.global.fights[old.id], "purged at login")
    local timer = NS.Retention.Timer()
    assertTrue(timer ~= nil, "a timer is armed")
    assertEqual(timer.delay, DAY)
    -- The timer purges again and arms the next day's.
    local again = rec({ t = 1000 })
    NS.Recorder.Save(again)
    M.__fireTimers()
    assertNil(NS.db.global.fights[again.id], "the daily run purged it")
    assertTrue(NS.Retention.Timer() ~= nil)
    assertTrue(NS.Retention.Timer() ~= timer, "re-armed")
end)

test("retention: the daily run waits out combat and a fight in progress", function()
    local seeded = { global = { schemaVersion = T.NS.SCHEMA_VERSION, fights = {}, fightOrder = {} } }
    local NS, M = boot(seeded)
    local again = rec({ t = 1000 })
    NS.Recorder.Save(again)
    M.InCombatLockdown = function() return true end
    M.__fireTimers()
    assertTrue(NS.db.global.fights[again.id] ~= nil, "no purge in combat")
    assertEqual(NS.Retention.Timer().delay, NS.Retention.RETRY, "asked again shortly")
    M.InCombatLockdown = function() return false end
    M.__fireTimers()
    assertNil(NS.db.global.fights[again.id], "purged once combat is over")
    assertEqual(NS.Retention.Timer().delay, DAY, "and the daily timer is armed again")
end)

-- docs/performance.md: the purge runs out of combat, so the login and stand-up run (a /reload in combat,
-- a mid-pull /ct enable) waits like the daily one. red under: Retention.Sync purging with no busy() check
test("retention: the login and stand-up run waits out combat, then the retry purges", function()
    local seeded = { global = { schemaVersion = T.NS.SCHEMA_VERSION, fights = {}, fightOrder = {} } }
    local NS, M = boot(seeded)
    local old = rec({ t = 1000 })
    NS.Recorder.Save(old)
    M.InCombatLockdown = function() return true end
    NS.Retention.Sync()
    assertTrue(NS.db.global.fights[old.id] ~= nil, "no purge in combat")
    assertEqual(NS.Retention.Timer().delay, NS.Retention.RETRY, "asked again shortly")
    M.InCombatLockdown = function() return false end
    M.__fireTimers()
    assertNil(NS.db.global.fights[old.id], "purged once combat is over")
    assertEqual(NS.Retention.Timer().delay, DAY, "and the daily timer is armed")
end)

test("retention: the stand-down cancels the daily timer, the stand-up arms it again", function()
    local NS = fresh()
    assertTrue(NS.Retention.Timer() ~= nil)
    NS.SetByPath("general.enabled", false)
    assertNil(NS.Retention.Timer())
    NS.SetByPath("general.enabled", true)
    assertTrue(NS.Retention.Timer() ~= nil)
end)

test("retention: /ct purge purges now and says how many went", function()
    local NS, M = fresh()
    NS.Recorder.Save(rec({ t = 1000 }))
    NS.Recorder.Save(rec({ t = 1001 }))
    M.__resetPrinted()
    NS.Slash:OnSlash("purge")
    assertEqual(count(NS), 0)
    local lines = M.__printed()
    assertEqual(#lines, 1)
    assertTrue(tostring(lines[1]):find("2", 1, true) ~= nil, tostring(lines[1]))
    M.__resetPrinted()
    NS.Slash:OnSlash("purge")
    assertEqual(#M.__printed(), 1, "one line when nothing went")
end)

test("retention: EstimateBytes sizes the store as SavedVariables writes it", function()
    local NS = fresh()
    local R = NS.Retention
    assertEqual(R.SizeOf(nil), 3, "nil")
    assertEqual(R.SizeOf(5), 1)
    assertEqual(R.SizeOf("ab"), 4, "quoted")
    assertTrue(R.SizeOf({ a = 1 }) > R.SizeOf({}), "an entry costs its key, value and punctuation")
    local before = R.EstimateBytes()
    NS.Recorder.Save(rec({ t = NOW }))
    local after = R.EstimateBytes()
    assertTrue(after > before)
    assertFalse(after - before > 2048, "a bare record is small: " .. (after - before))
end)

-- A purge while a sim runs (test-sim 2026-12-09 TS-13; the Sim document's H5, destructive commands):
-- `/ct purge` refuses with one line and removes nothing, and the daily run waits for the session to
-- end, asked again shortly, as it waits out combat.
-- red under: Retention.OnVerb and the daily run purging with no sim check.
test("retention: the purge refuses while a sim session runs; the daily run waits for it", function()
    local NS, M = fresh()
    NS.Recorder.Save(rec({ t = 1000 }))
    assertTrue(NS.Sim.Start("newbest"))
    assertTrue(NS.Sim.Running(), "a sim runs")
    M.__resetPrinted()
    NS.Slash:OnSlash("purge")
    assertEqual(count(NS), 1, "nothing removed")
    local lines = M.__printed()
    assertEqual(#lines, 1, "one line")
    assertTrue(tostring(lines[1]):find("Purge is not available while a sim runs.", 1, true) ~= nil, tostring(lines[1]))
    NS.Retention.OnTimer()
    assertEqual(count(NS), 1, "the daily run waits too")
    assertEqual(NS.Retention.Timer().delay, NS.Retention.RETRY, "asked again shortly")
    NS.Preview.Stop()
    assertFalse(NS.Sim.Running())
    NS.Retention.OnTimer()
    assertEqual(count(NS), 0, "purged once the sim is over")
end)

-- THE SIZE CACHE (PL-R-CombatTrail F1; the 2026-12-19 perf audit's row 1: the History page sized the
-- whole store in its own frame, 130 to 150 ms at 500 to 1000 fights). Each record is counted once;
-- a cold store is counted in steps and the readout answers nil meanwhile.
-- red under: EstimateBytes re-serializing every record on every ask, and no StoreBytes.

-- The uncached figure: the formula the cache must keep answering.
local function sizedFresh(NS)
    local g, R = NS.db.global, NS.Retention
    return R.SizeOf(g.fights or {}) + R.SizeOf(g.fightOrder or {}) + R.SizeOf(g.loadouts or {})
        + R.SizeOf(g.gearSets or {})
end

local function fill(NS, k)
    for i = 1, k do NS.Recorder.Save(rec({ t = NOW - i * 60, dps = 100 + i })) end
end

local function frames(M, k)
    for _ = 1, k do
        M.__now = (M.__now or 0) + 0.02
        M.__fireTimers()
    end
end

test("retention: the size cache answers the uncached figure, and FIGHTS_CHANGED forgets the counts", function()
    local NS = fresh()
    local R = NS.Retention
    fill(NS, 5)
    assertEqual(R.EstimateBytes(), sizedFresh(NS), "cold")
    assertEqual(R.__sizesHeld(), 5, "each record counted once")
    assertEqual(R.EstimateBytes(), sizedFresh(NS), "warm")
    NS.Recorder.Save(rec({ t = NOW, dps = 999 }))
    assertEqual(R.__sizesHeld(), 5, "a save moves no other record: the counts stay")
    assertEqual(R.EstimateBytes(), sizedFresh(NS), "the new record counted on the ask")
    local id = NS.db.global.fightOrder[1]
    assertTrue(NS.Recorder.SetNote(id, ("a long note "):rep(20)))
    assertEqual(R.__sizesHeld(), 0, "FIGHTS_CHANGED (a record changed in place) forgets every count")
    assertEqual(R.EstimateBytes(), sizedFresh(NS), "the note is in the figure")
end)

test("retention: StoreBytes counts a cold store in steps, never in the asker's frame", function()
    local NS, M = fresh()
    local R = NS.Retention
    fill(NS, 3 * R.COUNT_PER_STEP)
    R.ForgetSizes()
    local ready = 0
    assertNil(R.StoreBytes(function() ready = ready + 1 end), "cold: no figure in this frame")
    assertEqual(R.__sizesHeld(), 0, "nothing counted in the asker's frame")
    assertTrue(R.Counting(), "a stepped count is under way")
    assertNil(R.StoreBytes(), "a second ask joins the count")
    frames(M, 1)
    assertTrue(R.__sizesHeld() <= R.COUNT_PER_STEP, "one step counts at most COUNT_PER_STEP records")
    frames(M, 5)
    assertFalse(R.Counting(), "the count landed")
    assertEqual(ready, 1, "onReady ran once")
    assertEqual(R.StoreBytes(), sizedFresh(NS), "the figure is the uncached one")
    -- A store a few records short of its counts answers at once.
    fill(NS, R.WARM_MAX)
    assertEqual(R.StoreBytes(), sizedFresh(NS), "a few missing counts are counted in the ask")
end)

test("retention: a stepped count waits out combat and stops at the stand-down", function()
    local NS, M = fresh()
    local R = NS.Retention
    fill(NS, 2 * R.COUNT_PER_STEP)
    R.ForgetSizes()
    M.InCombatLockdown = function() return true end
    assertNil(R.StoreBytes())
    frames(M, 3)
    assertEqual(R.__sizesHeld(), 0, "no step in combat")
    M.InCombatLockdown = function() return false end
    R.Suspend()
    assertFalse(R.Counting(), "the stand-down cancels the count")
    frames(M, 3)
    assertEqual(R.__sizesHeld(), 0, "nothing counted after the stand-down")
end)
