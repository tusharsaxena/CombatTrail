-- tests/test_real_name.lua — test mode and the sim never draw the player's real name or realm
-- (LibKa0s#138; LibKa0s v1.132.0, Sim minor 9 and test kit revision 75; RV-CT of
-- Ka0sAddonsCommonTasks docs/2026-12-13-ISSUE_BATCH/).
--
-- WHY. A capture of test mode or the sim is a screenshot the owner shares, so the character on it is
-- a sample one. Combat Trail's sample history and its sim are fought by the library's protagonist
-- (modules/MockFights.lua, Sim.Sample()[1]) on the sample realm, so nothing in either draws the
-- player; the live HUD's footer, outside both, does, and the first case proves the check sees it.
--
-- HOW. The kit's real-name guard is installed BEFORE the addon loads (Kit.guardRealName in `mutate`),
-- so every frame the addon builds records its text, then each fixture runs inside
-- T.assertNoRealName as well. The outer guard is read only for what the span added.

local T = _G.CT_TEST
local test, assertEqual, assertTrue = T.test, T.assertEqual, T.assertTrue

local installPaint = dofile(T.root .. "/tests/_kit/mock_paint.lua")

-- A fresh instance whose frames record from the first one built.
local function fresh()
    local guard
    local inst = T.load{ mutate = function(m)
        installPaint(m)
        guard = T.guardRealName(m)
    end }
    inst.mocks.__now = 1000
    return inst.NS, inst.mocks, guard
end

-- Let `secs` pass a beat at a time, running the timers due.
local function play(M, secs)
    for _ = 1, math.floor(secs / 0.25 + 0.5) do
        M.__now = M.__now + 0.25
        M.__fireTimers()
    end
end

-- The leaks `guard` recorded after the first `from`, as one line.
local function since(guard, from)
    local out, leaks = {}, guard:leaks()
    for i = from + 1, #leaks do
        out[#out + 1] = ("%s: %s"):format(tostring(leaks[i].where), tostring(leaks[i].text))
    end
    return table.concat(out, " | ")
end

-- Run `fn` with the kit's own check around it, and hold the outer guard to the same span.
local function clean(NS, M, guard, label, fn)
    local from = #guard:leaks()
    T.assertNoRealName(M, fn)
    assertEqual(since(guard, from), "", label .. ": no real name on a frame built before the span")
    NS.Preview.Stop()
end

-- Both profiles: on WoW Forever the mock reads no talent tree, so the footer is the name alone
-- (Identity.WhoLine draws each part on its own since CT-REV).
test("real name: the check sees the live DPS HUD's footer, which names the player", function()
    local NS, M, guard = fresh()
    NS.Hud.Show()
    play(M, 1)
    assertTrue(since(guard, 0):find(T.REAL_NAME.name, 1, true) ~= nil,
        "the idle HUD (live, not test mode) draws the player, so a leak in test mode would be seen")
    guard:restore()
end)

test("real name: test mode draws no real name in any view, the Test toast included", function()
    local NS, M, guard = fresh()
    clean(NS, M, guard, "test mode", function()
        assertTrue(NS.Preview.Start({ mode = "test" }), "test mode on")
        NS.Hud.Show()
        NS.Results.Show()
        for _, tab in ipairs({ "fights", "races", "insights" }) do pcall(NS.Results.ShowTab, tab) end
        play(M, 3)
        assertTrue(NS.BestToast.Test(), "the Test toast's sample")
        play(M, 1)
    end)
    guard:restore()
end)

-- The notree state (test-sim 2026-12-14 TS-3, WoW Forever): the footer then names the sample hunter
-- alone, so the person must still be the library's.
test("real name: test mode's notree state draws no real name (WoW Forever)", function()
    if not T.NS.Compat.IsForever() then return end   -- the word is WoW Forever's
    local NS, M, guard = fresh()
    clean(NS, M, guard, "test notree", function()
        NS.Hud.Show()
        assertTrue(NS.Preview.TestNoTree(), "the fight with no talent tree is held")
        assertEqual(NS.Preview.Diagnose().phase, "notree")
        play(M, 2)
    end)
    guard:restore()
end)

test("real name: test mode's sample race draws no real name in any state (Retail)", function()
    if T.NS.Compat.IsForever() then return end   -- Race mode is Retail's (clients-§4)
    local NS, M, guard = fresh()
    assert(NS.SetByPath("race.enabled", true))
    clean(NS, M, guard, "test race", function()
        assertTrue(NS.Preview.TestRace("idle"), "the sample race is held")
        for _, word in ipairs(NS.Preview.RACE_STATES) do
            assertTrue(NS.Preview.SetRace(word), word)
            play(M, 2)
        end
    end)
    guard:restore()
end)

test("real name: every sim scenario draws no real name, through its card and the Results window", function()
    local NS, M, guard = fresh()
    if not T.NS.Compat.IsForever() then assert(NS.SetByPath("race.enabled", true)) end
    local hold = 60   -- past the longest scenario's card and its Results window (a race's included)
    for _, key in ipairs(NS.Sim.Names()) do
        clean(NS, M, guard, "sim " .. key, function()
            assertTrue(NS.Preview.Start({ mode = "sim", scenario = key }), key .. " started")
            NS.Sim.Unpark()
            play(M, hold)
        end)
        play(M, 1)
    end
    guard:restore()
end)
