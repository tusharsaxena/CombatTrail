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
