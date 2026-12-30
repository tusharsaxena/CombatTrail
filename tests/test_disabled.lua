-- tests/test_disabled.lua — the whole-addon disabled state (slash-commands-§7): the ten steps of
-- "The conformance test every addon ships", driven through the kit's recording mocks against the real
-- write seam (NS.SetByPath("general.enabled", ...), the route the checkbox and /ct disable take), then
-- the cases for what a stand-down leaves armed and what a callback that outlives it may still write.

local T = _G.CT_TEST
local test, assertEqual, assertTrue, assertFalse = T.test, T.assertEqual, T.assertTrue, T.assertFalse

-- slash-commands-§2's reserved verbs and the schema CLI: they answer normally while disabled.
local RESERVED = {
    help = true, config = true, version = true, enable = true, disable = true, debug = true,
    diagnostics = true, perf = true, get = true, set = true, list = true, reset = true, resetall = true,
}
-- The host verbs that decline the feature-verb refusal (settings/Slash.lua, HOST_LIVE_VERBS): they read
-- and write settings, so they act while disabled. `race` (Retail) is live for its `ignore` word alone,
-- and bare `race` refuses itself while stood down (ruling X10).
local HOST_LIVE = { lane = true, ignore = true, dummy = true }

local PERF_LINE = "Not available during a performance capture."

local function regKey(r)
    return ("%s|%s|%s|%s"):format(tostring(r.target or r.owner), tostring(r.kind), tostring(r.event), tostring(r.unit))
end

local function regKeys(inst)
    local out = {}
    for _, r in ipairs(inst.mocks.__registrations()) do out[#out + 1] = regKey(r) end
    table.sort(out)
    return out
end

--- The game events registered, each with every target that held it (bus messages left out: they are
--- not game events to fire, and steps 2+3 read them in the registration set).
local function eventTargets(inst)
    local names, holders = {}, {}
    for _, r in ipairs(inst.mocks.__registrations()) do
        if r.event and r.kind ~= "message" and r.target then
            if not holders[r.event] then
                holders[r.event] = {}
                names[#names + 1] = r.event
            end
            local list = holders[r.event]
            if list[#list] ~= r.target then list[#list + 1] = r.target end
        end
    end
    table.sort(names)
    return names, holders
end

local function click(b) b:GetScript("OnClick")(b, "LeftButton") end

--- The baseline: enabled, every window on screen (the HUD, the detached Combat Sequence, the Results
--- window and, on Retail, the Race window), both lanes drawing a cast, the lanes' combat rule and the
--- probe armed (so their events are live), a fight open, and the SavedVariables trees watched.
local function scene()
    local inst = T.load()
    local NS, M = inst.NS, inst.mocks
    NS.SetByPath("lanes.player.visibility.show", "combat")
    NS.Probe.Arm(true)
    M.InCombatLockdown = function() return true end
    M.__fire("PLAYER_REGEN_DISABLED")
    NS.Hud.Show()
    NS.HudLog.SetShown(true)
    click(NS.HudLog.__ui().detach)
    NS.Results.Show()
    if not NS.Compat.IsForever() then NS.RaceWindow.Show() end
    for _, lane in ipairs({ "player", "pet" }) do
        NS.LaneRender.Push(lane, { texture = 133, spellID = 133, t = M.GetTime(), interrupted = false })
    end
    M.__watchSv("CombatTrailDB")
    M.__watchSv("CombatTrailPerfDB")
    M.__resetSvWrites()
    M.__resetPrinted()
    return inst, NS, M
end

--- The named frames of the baseline: { { name, frame }, ... }, in a fixed order.
local function baselineFrames(NS)
    local out = {
        { "the DPS HUD", NS.Hud.__ui().frame },
        { "the Combat Sequence window", NS.LogWindow.__ui().frame },
        { "the Results window", NS.Results.__ui().frame },
        { "the Player lane", NS.LaneRender.Get("player") },
        { "the Pet lane", NS.LaneRender.Get("pet") },
    }
    if not NS.Compat.IsForever() then out[#out + 1] = { "the Race window", NS.RaceWindow.__ui().frame } end
    return out
end

--- Of `frames`, the names of those shown.
local function shownNames(frames)
    local out = {}
    for _, e in ipairs(frames) do
        if e[2]:IsShown() then out[#out + 1] = e[1] end
    end
    return table.concat(out, ", ")
end

--- Every shown frame of this build that holds an OnUpdate script, by name or creation number.
local function onUpdates(M)
    local out = {}
    for _, f in ipairs(M.__shownFrames()) do
        if f:GetScript("OnUpdate") then out[#out + 1] = tostring(f.__name or f.__seq) end
    end
    return out
end

local function disable(NS) assertTrue(NS.SetByPath("general.enabled", false) ~= false, "the write seam refused") end
local function enable(NS) assertTrue(NS.SetByPath("general.enabled", true) ~= false, "the write seam refused") end

--- The printed lines, the chat tag stripped.
local function printedBare(M)
    local out = {}
    for i, l in ipairs(M.__printed()) do out[i] = (l:gsub("^|cff00ffff%[Combat Trail%]|r ", "")) end
    return out
end

test("disabled 1: enabled, the addon registers something and shows something", function()
    local inst, NS, M = scene()
    assertTrue(#regKeys(inst) > 0, "the baseline registration set is empty; nothing below can fail")
    assertTrue(#M.__timers() > 0, "the baseline has no armed timer; step 4 could not fail")
    assertTrue(#onUpdates(M) > 0, "the baseline has no OnUpdate; step 4 could not fail")
    for _, e in ipairs(baselineFrames(NS)) do
        assertTrue(e[2]:IsShown(), e[1] .. " is not on screen to be hidden")
    end
end)

test("disabled 2+3: disabling through the write seam leaves NO registration behind", function()
    -- red under: drop `addon:UnregisterAllEvents()` from standDown in core/LifecycleSetup.lua, or drop
    -- one name from its MODULES list
    local inst, NS = scene()
    assertTrue(#regKeys(inst) > 0)
    disable(NS)
    assertTrue(NS.IsDisabled() and NS.IsStoodDown(), "the seam took the disabled hold")
    local after = regKeys(inst)
    assertEqual(#after, 0, "still registered: " .. table.concat(after, ", "))
end)

test("disabled 2+3: /ct disable takes the same route and leaves nothing registered", function()
    local inst, NS = scene()
    NS.Slash:OnSlash("disable")
    assertTrue(NS.IsDisabled())
    assertEqual(NS.GetSetting("general.enabled"), false, "the verb wrote the stored switch")
    assertEqual(#regKeys(inst), 0, "still registered: " .. table.concat(regKeys(inst), ", "))
end)

test("disabled 4: no timer, ticker or OnUpdate is left armed, and none re-arms", function()
    -- red under: drop `addon:CancelAllTimers()` or NS.CancelNextFrames() from standDown, or drop the
    -- SetScript("OnUpdate", nil) from LaneRender.Clear (a lane's icons keep moving)
    local _, NS, M = scene()
    NS.addon:ScheduleTimer(function() NS.Print("timer fired") end, 5)
    NS.NextFrame(function() NS.Print("settle ran") end)
    assertTrue(#M.__timers() >= 2, "the fixture needs armed timers")
    assertTrue(#onUpdates(M) >= 2, "the fixture needs both lanes moving")
    disable(NS)
    assertEqual(#M.__timers(), 0, "still armed after the stand-down")
    assertEqual(table.concat(onUpdates(M), ", "), "", "an OnUpdate still runs after the stand-down")
    for _ = 1, 3 do M.__fireTimers() end
    assertEqual(table.concat(onUpdates(M), ", "), "", "an OnUpdate came back while disabled")
    assertEqual(#M.__timers(), 0, "something re-armed itself while disabled")
    assertEqual(#M.__printed(), 0, "a timer ran while disabled")
end)

test("disabled 5: every window and lane that was shown is hidden, refused at the source", function()
    -- red under: drop "Results" or "LaneRender" from standDown's MODULES list, drop the isDown() rung
    -- of Hud.IsShown, or drop the FadeHide from the hideWindow of LogWindow or RaceWindow (those two
    -- follow the HUD down as well, so dropping only their Suspend leaves nothing on screen)
    local _, NS = scene()
    local frames = baselineFrames(NS)
    disable(NS)
    assertEqual(shownNames(frames), "", "still on screen after the stand-down")
    assertFalse(NS.Hud.IsShown(), "the HUD still decides to show")
    assertFalse(NS.Results.IsShown(), "the Results window still decides to show")
    assertFalse(NS.LogWindow.Visible(), "the Combat Sequence window still decides to show")
    if not NS.Compat.IsForever() then
        assertFalse(NS.RaceWindow.Visible(), "the Race window still decides to show")
    end
end)

test("disabled 6: every event fired anyway writes nothing, prints nothing, shows nothing", function()
    -- red under: drop the IsStoodDown() rung from LaneVisibility's onEvent AND from LaneRender's
    -- enabledNow (a stood-down combat edge then shows the lanes)
    local inst, NS, M = scene()
    local events, holders = eventTargets(inst)
    assertTrue(#events > 0)
    assertTrue(holders.PLAYER_REGEN_DISABLED ~= nil, "the combat-entry event is in the baseline set")
    disable(NS)
    M.__resetSvWrites()
    M.__resetPrinted()
    collectgarbage("collect")
    local shownBefore = #M.__shownFrames()
    for _, event in ipairs(events) do
        M.__fire(event)
        local reached = 0
        for _, target in ipairs(holders[event]) do
            reached = reached + M.__fireUnconditional(target, event, "player")
        end
        assertTrue(reached >= 1, event .. " reached no handler, so its silence proves nothing")
    end
    assertEqual(#M.__svWrites(), 0, "a game event wrote SavedVariables while disabled")
    assertEqual(#M.__printed(), 0, "a game event printed while disabled: " .. tostring(M.__printed()[1]))
    assertEqual(#M.__shownFrames(), shownBefore, "a game event showed a frame while disabled")
end)

test("disabled 7: every verb answers while disabled; a feature verb answers exactly one refusal line", function()
    local inst, NS, M = scene()
    local opened = 0
    NS.OpenOptionsPanel = function() opened = opened + 1 end
    disable(NS)
    local refusal = NS.Slash:DisabledLine()
    NS.Slash:OnSlash("")
    assertEqual(opened, 1, "bare /ct opens the panel while disabled")
    local features = 0
    for _, row in ipairs(NS.COMMANDS) do
        local verb = row[1]
        if row.clients == nil or inst.NS.Compat.ForClient(row.clients) then
            M.__resetPrinted()
            M.__resetSvWrites()
            NS.Slash:OnSlash(verb)
            local out = printedBare(M)
            if RESERVED[verb] or HOST_LIVE[verb] then
                assertFalse(#out == 1 and out[1] == refusal, verb .. " was refused while disabled")
            else
                features = features + 1
                assertEqual(#out, 1, verb .. ": exactly one line: " .. table.concat(out, " / "))
                assertEqual(out[1], refusal, verb)
                assertEqual(#M.__svWrites(), 0, verb .. " reached a write seam")
            end
            if verb == "enable" then
                assertFalse(NS.IsDisabled(), "`enable` switched the addon back on")
                disable(NS)
            end
        end
    end
    assertTrue(features >= 10, "the feature verbs were exercised: " .. features)
    assertTrue(opened >= 2, "`config` opened the panel")

    -- The perf hold alone: the capture line, never the disabled one.
    enable(NS)
    NS.lifecycle:Hold(NS.HOLD_PERF)
    for _, row in ipairs(NS.COMMANDS) do
        local verb = row[1]
        if not (RESERVED[verb] or HOST_LIVE[verb] or verb == "race") then
            M.__resetPrinted()
            NS.Slash:OnSlash(verb)
            local out = printedBare(M)
            assertEqual(#out, 1, verb .. " under the perf hold: " .. table.concat(out, " / "))
            assertEqual(out[1], PERF_LINE, verb)
        end
    end
    NS.lifecycle:Release(NS.HOLD_PERF)
end)

test("disabled 8: launcher clicks and the key bindings write nothing and show nothing", function()
    local _, NS, M = scene()
    disable(NS)
    local opened = 0
    NS.OpenOptionsPanel = function() opened = opened + 1 end
    -- A headless MenuUtil: records each row and whether it was grayed.
    local rows = {}
    local function element(label)
        local e = { label = label, enabled = true }
        function e:SetEnabled(on) self.enabled = on and true or false end
        rows[#rows + 1] = e
        return e
    end
    local root = {
        CreateTitle = function() end,
        CreateCheckbox = function(_, label) return element(label) end,
        CreateButton = function(_, label) return element(label) end,
    }
    M.MenuUtil = { CreateContextMenu = function(owner, gen) gen(owner, root) end }
    M.__resetSvWrites()
    collectgarbage("collect")
    local shownBefore = #M.__shownFrames()
    local obj = assert(M.LibStub("LibDataBroker-1.1"):GetDataObjectByName("CombatTrail"), "no broker object")
    obj.OnClick(M.UIParent, "LeftButton")
    assertEqual(opened, 1, "left-click opens the panel while disabled")
    obj.OnClick(M.UIParent, "RightButton")
    assertTrue(#rows > 2, "right-click built the options menu")
    local live = 0
    for _, e in ipairs(rows) do
        local label = tostring(e.label)
        local mustLive = label:find("Enabled", 1, true) == 1 or label:find("Open settings", 1, true) == 1
        if mustLive then live = live + 1 end
        assertEqual(e.enabled, mustLive and true or false, label .. (mustLive and " must stay live" or " must be grayed"))
    end
    assertEqual(live, 2, "Enabled and Open settings are the live rows")
    assertEqual(#M.__svWrites(), 0, "a launcher click wrote SavedVariables")
    assertEqual(#M.__shownFrames(), shownBefore, "a launcher click showed a frame")

    -- The key bindings: one refusal line each, no toggle.
    local refusal = NS.Slash:DisabledLine()
    local keys = { "CombatTrailToggleHud", "CombatTrailToggleResults", "CombatTrailToggleLanes" }
    if not NS.Compat.IsForever() then keys[#keys + 1] = "CombatTrailToggleRace" end
    for _, name in ipairs(keys) do
        M.__resetPrinted()
        M.__frameByName[name]:__fire("OnClick", "LeftButton")
        local out = printedBare(M)
        assertEqual(#out, 1, name)
        assertEqual(out[1], refusal, name)
    end
    assertFalse(NS.IsHudShown(), "a key showed the HUD while disabled")
    assertEqual(#M.__svWrites(), 0, "a key wrote SavedVariables while disabled")

    -- Enabled again, the perf hold alone: the capture line, never the disabled one, and no toggle.
    enable(NS)
    NS.lifecycle:Hold(NS.HOLD_PERF)
    M.__resetPrinted()
    M.__frameByName.CombatTrailToggleHud:__fire("OnClick", "LeftButton")
    local out = printedBare(M)
    assertEqual(#out, 1)
    assertEqual(out[1], PERF_LINE)
    assertFalse(NS.IsHudShown(), "the HUD key toggled under the perf hold")
    NS.lifecycle:Release(NS.HOLD_PERF)
end)

test("disabled 9: re-enabling restores the set FROM CURRENT STATE, not a snapshot", function()
    local inst = T.load()
    local NS = inst.NS
    local on = table.concat(regKeys(inst), ",")
    disable(NS)
    enable(NS)
    assertEqual(table.concat(regKeys(inst), ","), on, "the set came back as it was")
    -- A setting changed while disabled: the lanes' combat rule adds the combat edges at the stand-up.
    local function visEvents()
        local target, out = NS.LaneVisibility.EventTarget(), {}
        for _, r in ipairs(inst.mocks.__registrations()) do
            if target and r.target == target then out[#out + 1] = r.event end
        end
        table.sort(out)
        return table.concat(out, ",")
    end
    assertTrue(visEvents():find("PLAYER_REGEN_DISABLED", 1, true) == nil, "the default rule (always) hears no combat edge")
    disable(NS)
    NS.SetByPath("lanes.player.visibility.show", "combat")
    assertEqual(#regKeys(inst), 0, "a write while disabled registered something")
    enable(NS)
    assertTrue(visEvents():find("PLAYER_REGEN_DISABLED", 1, true) ~= nil, "the rebuilt set missed the new rule: " .. visEvents())
end)

test("disabled 10: releasing ONE hold does not resurrect an addon the other holds down", function()
    -- red under: make NS.ApplyEnabled call NS.StandUp() directly on enable instead of releasing the
    -- `disabled` hold (order B then stands up while the `perf` hold is still taken)
    -- Out of a fight: a fight open at the stand-down is closed by it, never resumed, so R_on would differ.
    local inst = T.load()
    local NS = inst.NS
    T.assertLatchHoldOrder{
        lifecycle  = NS.lifecycle,
        perfHold   = NS.HOLD_PERF,
        setEnabled = function(on) NS.SetByPath("general.enabled", on) end,
        regSet     = function() return inst.mocks.__registrations() end,
        label      = "CombatTrail",
    }
end)

-- ── what outlives a stand-down ──────────────────────────────────────────────────────────────────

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

-- The retry asks again once combat ends: the notice is claimed and recorded, and nothing re-arms.
test("disabled: the skin notice's combat retry claims the notice once combat ends", function()
    local inst = T.load()
    local NS, M = inst.NS, inst.mocks
    local O = M.LibStub("LibKa0s-Options-1.0")
    NS.db.global.skinNotice = nil
    O.__noticeClaimed = nil
    M.__fireTimers()
    M.InCombatLockdown = function() return true end
    local _, why = NS.MaybeShowSkinNotice()
    assertEqual(why, "combat")
    M.__fireTimers()                                  -- still in combat: asks again
    assertEqual(NS.db.global.skinNotice, nil, "recorded while still in combat")
    M.InCombatLockdown = function() return false end
    M.__fireTimers()
    assertEqual(NS.db.global.skinNotice, O.SKIN_NOTICE_VERSION, "the retry never recorded the notice")
end)

-- The retry is LibKa0s-Options-1.0's O.SkinNoticeArm (OptionsSkinPickerQueue minor 2, LIB-PCS-25),
-- scheduled on the addon object's AceTimer, not a hand-rolled NOTICE_RETRY block. The arm is built at
-- the first ask, which the load itself may make, so the case reads the source and then the behavior.
-- red under: the hand-rolled retry in core/SkinSetup.lua
test("disabled: the skin notice's retry is the library's SkinNoticeArm on an AceTimer", function()
    local f = io.open(T.root .. "/core/SkinSetup.lua", "rb")
    local src = f:read("*a"); f:close()
    assertTrue(not src:find("NOTICE_RETRY", 1, true), "core/SkinSetup.lua still carries NOTICE_RETRY")
    assertTrue(src:find("O.SkinNoticeArm(NS.SkinPickerSpec, noticeStore", 1, true) ~= nil,
        "core/SkinSetup.lua does not build O.SkinNoticeArm")
    assertTrue(src:find("addon:ScheduleTimer(fn, delay)", 1, true) ~= nil,
        "the arm's retry is not scheduled on the addon's AceTimer")
    local inst = T.load()
    local NS, M = inst.NS, inst.mocks
    assertEqual(type(NS.Helpers.SkinNoticeArm), "function", "the vendored Options has no SkinNoticeArm")
    NS.db.global.skinNotice = nil
    M.LibStub("LibKa0s-Options-1.0").__noticeClaimed = nil
    M.__fireTimers()
    M.InCombatLockdown = function() return true end
    local before = #M.__timers()
    local _, why = NS.MaybeShowSkinNotice()
    assertEqual(why, "combat")
    assertEqual(#M.__timers(), before + 1, "the combat ask armed no retry")
    NS.MaybeShowSkinNotice()
    assertEqual(#M.__timers(), before + 1, "a second ask in combat armed a second retry")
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
