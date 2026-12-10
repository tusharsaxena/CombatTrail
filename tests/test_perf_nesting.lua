-- tests/test_perf_nesting.lua — the perf buckets' nesting (PF-CT-03, the 2026-12-10 captures' Action 1,
-- performance-§3): the descriptor declares the parent each nested bucket usually runs inside, and every
-- bracket passes the parent it actually ran inside (or `false` at top level), so a capture's report
-- prints the nesting instead of flat totals a reader would sum. Each case runs the real path with
-- capture on and records what reached NS.Perf.Note: the lanes (casts and the push inside laneCast, the
-- OnUpdate at top level), the meter's reads (inside slices and inside hud), the HUD's beat (its own at
-- top level, the race beat's inside raceClock, its redraw `hudRender` inside it, PF-CT-01) and the Race
-- window's redraws (inside raceClock on the beat, top level on its events).

local T = _G.CT_TEST
local test, assertEqual, assertTrue = T.test, T.assertEqual, T.assertTrue
local F = dofile(T.root .. "/tests/race_fixture.lua")(T)
local installPaint = dofile(T.root .. "/tests/_kit/mock_paint.lua")

local function forever() return T.NS.Compat.IsForever() end

-- Every Note while `fn` runs with capture on, as { key, parent } in order (parent "nil" when unstated).
local function notes(NS, fn)
    local out, note, on = {}, NS.Perf.Note, NS.Perf.on
    NS.Perf.Note = function(key, ms, parent)
        out[#out + 1] = { key = key, parent = parent == nil and "nil" or parent }
        return note(key, ms, parent)
    end
    NS.Perf.on = true
    local ok, err = pcall(fn)
    NS.Perf.on, NS.Perf.Note = on, note
    assert(ok, err)
    return out
end

-- The parents `key` was noted with, as a sorted "a,b" set (false as "false").
local function parentsOf(list, key)
    local set, out = {}, {}
    for _, n in ipairs(list) do
        if n.key == key then set[tostring(n.parent)] = true end
    end
    for p in pairs(set) do out[#out + 1] = p end
    table.sort(out)
    return table.concat(out, ",")
end

local function fresh()
    local S = F.fresh({ mutate = function(m) installPaint(m) end })
    if not forever() then
        assert(S.NS.SetByPath("race.autoShow", false))
        S.NS.RaceWindow.HideAwayFromDummy()
    end
    return S
end

test("perf nesting: the descriptor declares each nested bucket's usual parent", function()
    local within = T.NS.Perf.BUCKET_WITHIN
    assertEqual(within.casts, "laneCast", "casts runs as a LaneCasts listener")
    assertEqual(within.meter, "slices", "meter's read on the chart's step (the HUD's beat passes hud)")
    assertEqual(within.hud, "raceClock", "the race beat holds the HUD's read and redraw")
    assertEqual(within.raceWindow, "raceClock", "and the Race window's redraw")
    assertEqual(within.hudRender, "hud", "the HUD's redraw, apart from its read (PF-CT-01)")
    assertEqual(within.hudCasts, "hudRender", "the beat's once-a-second cast read (PF-CT-02)")
    assertEqual(within.fightStart, "fight", "FIGHT_STARTED's receivers (PF-CT-02)")
    assertEqual(within.loadout, "fightStart", "the pull's talent and gear snapshot")
    assertEqual(within.firstHit, "fight", "FIGHT_FIRST_HIT's receivers")
    assertEqual(within.laneRender, nil, "laneRender has two homes: its call sites say which")
    for _, root in ipairs({ "laneCast", "fight", "race", "autoArm", "combatLog", "slices", "raceClock", "probe" }) do
        assertEqual(within[root], nil, root .. " is a root")
    end
end)

test("perf nesting: casts and the lane's push note laneCast, the lane's OnUpdate top level", function()
    local S = fresh()
    local NS = S.NS
    local start = F.pull(S)
    local got = notes(NS, function()
        F.cast(S, start + 1, "succeeded", 133)
        local lane = NS.LaneRender.Get("player")
        local fn = lane and lane:GetScript("OnUpdate")
        assertTrue(fn ~= nil, "the push armed the lane's OnUpdate")
        S.M.__now = start + 1.1
        fn(lane, 0.016)
    end)
    assertEqual(parentsOf(got, "laneCast"), "nil", "laneCast is a root")
    assertEqual(parentsOf(got, "casts"), "laneCast")
    assertEqual(parentsOf(got, "laneRender"), "false,laneCast", "the push inside laneCast, the OnUpdate at top level")
end)

test("perf nesting: the HUD's own beat is top level and its read notes hud; the step's read notes slices", function()
    local S = fresh()
    local NS = S.NS
    NS.Hud.Show()
    local start = F.pull(S)
    F.run(S, start + 0.25)
    local got = notes(NS, function()
        F.run(S, start + 2.5)   -- the beats and FIGHT_TICK's step boundary
    end)
    assertTrue(#got > 0, "capture saw the fight")
    assertEqual(parentsOf(got, "hud"), "false", "the HUD's own beat and FIGHT_TICK are unbracketed")
    assertEqual(parentsOf(got, "hudRender"), "hud", "each beat's redraw, inside it")
    local beats, renders = 0, 0
    for _, n in ipairs(got) do
        if n.key == "hud" then beats = beats + 1 elseif n.key == "hudRender" then renders = renders + 1 end
    end
    assertTrue(beats > 0 and renders == beats, "one redraw a beat")
    assertEqual(parentsOf(got, "hudCasts"), "hudRender", "the cast read inside the beat's redraw")
    assertEqual(parentsOf(got, "meter"), "hud", "the beat's read (the step's shares it within the frame)")
    NS.Hud.Hide()
    local step = notes(NS, function() F.run(S, start + 6.5) end)
    assertEqual(parentsOf(step, "slices"), "nil", "slices is a root")
    assertEqual(parentsOf(step, "meter"), "slices", "the HUD closed: the step's own read")
end)

test("perf nesting: the pull's and the first hit's receivers note fight, the loadout snapshot fightStart", function()
    local S = fresh()
    local NS = S.NS
    local got = notes(NS, function() F.pull(S) end)
    assertEqual(parentsOf(got, "fight"), "nil", "fight is a root")
    assertEqual(parentsOf(got, "fightStart"), "fight", "the pull's FIGHT_STARTED, inside the watchers")
    assertEqual(parentsOf(got, "loadout"), "fightStart", "Loadouts hears FIGHT_STARTED")
    assertEqual(parentsOf(got, "firstHit"), "fight", "the first hit's FIGHT_FIRST_HIT")
end)

test("perf nesting: on the race beat the HUD and the Race window note raceClock; the window's events top level", function()
    if forever() then return end
    local S = fresh()
    local NS = S.NS
    NS.Hud.Show()
    NS.RaceWindow.Show()
    assertTrue(F.arm(S, 30))
    local start = F.pull(S)
    F.run(S, start + 0.25)
    assertTrue(NS.RaceClock.On(), "the race beat runs")
    local got = notes(NS, function()
        S.M.__now = start + 3
        NS.RaceClock.__beat()
    end)
    assertEqual(parentsOf(got, "raceClock"), "nil", "raceClock is a root")
    assertEqual(parentsOf(got, "hud"), "raceClock")
    assertEqual(parentsOf(got, "hudRender"), "hud")
    assertEqual(parentsOf(got, "raceWindow"), "raceClock")
    NS.Race.Cancel()
    F.run(S, start + 4)
    local idle = notes(NS, function() S.M.__fire("PLAYER_TARGET_CHANGED") end)
    assertEqual(parentsOf(idle, "raceWindow"), "false", "an idle event's redraw is top level")
end)
