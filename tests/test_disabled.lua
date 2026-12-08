-- tests/test_disabled.lua — the whole-addon disabled state (slash-commands-§7): what a stand-down
-- leaves armed, and what a callback that outlives it may still write.

local T = _G.CT_TEST
local test, assertEqual, assertTrue = T.test, T.assertEqual, T.assertTrue

-- The skin notice's combat retry (core/SkinSetup.lua) is an AceTimer on the addon object, so the
-- stand-down's CancelAllTimers takes it: a retry that outlived the stand-down re-entered the notice's
-- stood-down arm, which records the notice when another Ka0s addon has claimed it this session.
-- red under: the retry armed on a bare C_Timer.After
test("disabled: the skin notice's combat retry is canceled by the stand-down and writes nothing", function()
    local inst = T.load()
    local NS, M = inst.NS, inst.mocks
    local O = M.LibStub("LibKa0s-Options-1.0")
    NS.db.global.skinNotice = nil
    O.__noticeClaimed = nil
    M.__fireTimers()
    M.InCombatLockdown = function() return true end
    local _, why = NS.MaybeShowSkinNotice()
    assertEqual(why, "combat")
    O.__noticeClaimed = O.SKIN_NOTICE_VERSION        -- another Ka0s addon claims it meanwhile
    NS.ApplyEnabled(false)
    assertTrue(NS.IsStoodDown(), "the disabled hold stands the addon down")
    assertEqual(#M.__timers(), 0, "a timer is still armed after the stand-down")
    for _ = 1, 3 do M.__fireTimers() end
    assertEqual(NS.db.global.skinNotice, nil, "the retry recorded the notice after the stand-down")
end)

-- The retry's latch is dropped with the timer: a stand-up in combat asks again and arms a new one.
test("disabled: after a stand-up the skin notice's combat retry can arm again", function()
    local inst = T.load()
    local NS, M = inst.NS, inst.mocks
    local O = M.LibStub("LibKa0s-Options-1.0")
    NS.db.global.skinNotice = nil
    O.__noticeClaimed = nil
    M.__fireTimers()
    M.InCombatLockdown = function() return true end
    NS.MaybeShowSkinNotice()
    NS.ApplyEnabled(false)
    NS.ApplyEnabled(true)
    M.__fireTimers()
    local before = #M.__timers()
    NS.MaybeShowSkinNotice()
    assertEqual(#M.__timers(), before + 1, "no retry armed after the stand-up")
end)

-- THE NEXT-FRAME SETTLES (NS.NextFrame, core/LifecycleSetup.lua). The Results windows' close-stack
-- settles, the detail's restyle and the grip's next-frame layout wait one frame on a C_Timer.NewTimer
-- handle the stand-down cancels: a settle that ran after it could re-arm the talent-tree ticker.
-- red under: NS.CancelNextFrames missing from the stand-down
test("disabled: a next-frame settle armed before the stand-down is canceled and never runs", function()
    local inst = T.load()
    local NS, M = inst.NS, inst.mocks
    M.__fireTimers()
    local ran = false
    assertTrue(NS.NextFrame(function() ran = true end), "NS.NextFrame armed nothing")
    NS.ApplyEnabled(false)
    assertEqual(#M.__timers(), 0, "the settle is still armed after the stand-down")
    M.__fireTimers()
    assertTrue(not ran, "the settle ran after the stand-down")
end)

test("disabled: a next-frame settle runs once, a frame later, while standing up", function()
    local inst = T.load()
    local NS, M = inst.NS, inst.mocks
    M.__fireTimers()
    local runs = 0
    NS.NextFrame(function() runs = runs + 1 end)
    assertEqual(runs, 0, "the settle ran at once")
    M.__fireTimers()
    M.__fireTimers()
    assertEqual(runs, 1)
end)

-- Every authored deferral is cancelable: no bare C_Timer.After outside the one documented exception,
-- the settings panel's drag throttle (settings/OptionsSetup.lua, which must outlive the stand-down).
-- red under: any of the six zero-delay settles armed on a bare C_Timer.After
test("disabled: no authored file arms a bare C_Timer.After but the panel's drag throttle", function()
    local hits = {}
    for _, rel in ipairs(T.loadedAddonFiles) do
        rel = rel:gsub("\\", "/")
        local f = io.open(T.root .. "/" .. rel, "rb")
        if f then
            local n = 0
            for line in f:lines() do
                n = n + 1
                local code = line:gsub("%-%-.*$", "")
                if code:find("C_Timer%.After%s*%(") and rel ~= "settings/OptionsSetup.lua" then
                    hits[#hits + 1] = rel .. ":" .. n
                end
            end
            f:close()
        end
    end
    assertEqual(table.concat(hits, ", "), "")
end)

-- ORDINARY EVENT TRAFFIC ON ACEEVENT TARGETS (events-frames-taint-§1). A private CreateFrame frame is
-- kept only for its RegisterUnitEvent filtering; every non-unit name a module hears is registered on an
-- AceEvent target (LibStub("AceEvent-3.0"):Embed({}), as modules/Watchers.lua does). Read live: arm
-- every module that registers, then no CreateFrame frame may hold a raw (non-unit) registration.
-- red under: any of LaneVisibility, Loadouts, LaneAnchor, Probe or CombatLog registering a non-unit
-- event on its frame
test("disabled: no authored frame carries a non-unit event registration", function()
    local inst = T.load()
    local NS, M = inst.NS, inst.mocks
    NS.SetByPath("lanes.player.visibility.show", "combat")
    NS.Probe.Arm(true)
    M.__now = (M.__now or 0) + 1
    M.InCombatLockdown = function() return true end
    M.__fire("PLAYER_REGEN_DISABLED")
    local raw = {}
    for _, r in ipairs(M.__registrations()) do
        if r.kind == "frame" then raw[#raw + 1] = r.event end
    end
    table.sort(raw)
    assertEqual(table.concat(raw, ","), "")
end)
