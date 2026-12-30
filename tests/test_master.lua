-- tests/test_master.lua — Master controls' three addon-wide display rows (options-ui-§15, CT-7):
-- General visibility (`general.visibility`: always, inCombat, outOfCombat, never), Master scale
-- (`general.scale`) and Master opacity (`general.alpha`). Each is written through NS.SetByPath and
-- reaches every window: the scale and the opacity multiply each window's own, and the visibility gates
-- the displays (the lanes, the DPS HUD with what follows it, the detached Combat Sequence window).

local T = _G.CT_TEST
local test, assertEqual, assertTrue, assertFalse =
    T.test, T.assertEqual, T.assertTrue, T.assertFalse

local installPaint = dofile(T.root .. "/tests/_kit/mock_paint.lua")

-- A fresh instance whose frames remember the scale the code sets (the kit's answer no geometry).
local function fresh()
    local inst = T.load{ mutate = function(m)
        installPaint(m)
        local create = m.CreateFrame
        m.CreateFrame = function(...)
            local f = create(...)
            rawset(f, "SetScale", function(self, v) rawset(self, "__scale", v) end)
            rawset(f, "GetScale", function(self) return rawget(self, "__scale") or 1 end)
            return f
        end
    end }
    return inst, inst.NS, inst.mocks
end

local function near(a, b, what)
    assertTrue(type(a) == "number" and math.abs(a - b) < 1e-9, (what or "") .. ": " .. tostring(a) .. " ~= " .. tostring(b))
end

local function click(b) b:GetScript("OnClick")(b, "LeftButton") end

-- The HUD up, the Combat Sequence detached into its own window, the Results window open.
local function everyWindow(NS)
    NS.Hud.Show()
    NS.HudLog.SetShown(true)
    click(NS.HudLog.__ui().detach)
    NS.Results.Show()
    local w = {
        hud = NS.Hud.Frame(), log = NS.LogWindow.__ui().frame, results = NS.Results.__ui().frame,
        lane = NS.LaneRender.Get("player"),
    }
    -- The Race window too, on Retail (it is absent on WoW Forever).
    if not NS.Compat.IsForever() then
        NS.RaceWindow.Show()
        w.race = NS.RaceWindow.Frame()
        assertTrue(w.race ~= nil and w.race:IsShown(), "the Race window up")
    end
    return w
end

test("master: Master controls carries General visibility, Master scale and Master opacity", function()
    local _, NS = fresh()
    for path, default in pairs({ ["general.visibility"] = "always", ["general.scale"] = 1, ["general.alpha"] = 1 }) do
        local row = NS.FindSchemaRow(path)
        assertTrue(row ~= nil, "no schema row " .. path)
        assertEqual(row.group, NS.Helpers.MASTER_GROUP, path .. " on Master controls")
        assertFalse(row.skipRender == true, path .. " drawn")
        assertEqual(NS.GetSetting(path), default, path .. " default")
    end
end)

-- red under: the omit (no general.scale row, so the write is refused and no window moves)
test("master: Master scale multiplies every window's own scale", function()
    local _, NS = fresh()
    local w = everyWindow(NS)
    local own = {}
    for name, f in pairs(w) do own[name] = f:GetScale() end
    assertTrue(NS.SetByPath("general.scale", 1.5))
    for name, f in pairs(w) do near(f:GetScale(), own[name] * 1.5, name) end
    assertTrue(NS.SetByPath("general.scale", 1))
    for name, f in pairs(w) do near(f:GetScale(), own[name], name .. " back") end
end)

test("master: Master opacity multiplies every window's own opacity", function()
    local _, NS = fresh()
    local w = everyWindow(NS)
    local own = {}
    for name, f in pairs(w) do own[name] = f:GetAlpha() end
    assertTrue(NS.SetByPath("general.alpha", 0.5))
    for name, f in pairs(w) do near(f:GetAlpha(), own[name] * 0.5, name) end
end)

test("master: General visibility Never hides the displays and Always brings them back", function()
    local _, NS = fresh()
    local w = everyWindow(NS)
    assertTrue(NS.SetByPath("general.visibility", "never"))
    assertFalse(w.hud:IsShown(), "the HUD")
    assertFalse(w.log:IsShown(), "the Combat Sequence window")
    assertFalse(w.lane:IsShown(), "the lane")
    assertTrue(NS.SetByPath("general.visibility", "always"))
    assertTrue(w.hud:IsShown(), "the HUD back, still wanted")
    assertTrue(w.log:IsShown(), "the Combat Sequence window back")
    assertTrue(w.lane:IsShown(), "the lane back")
    assertEqual(NS.Hud.Closes(), 0, "the gate's hide is not the player's close")
end)

test("master: Only in combat and Only out of combat follow PLAYER_REGEN_*", function()
    local _, NS, M = fresh()
    local w = everyWindow(NS)
    assertTrue(NS.SetByPath("general.visibility", "inCombat"))
    assertFalse(w.hud:IsShown(), "out of combat: hidden")
    assertFalse(w.lane:IsShown())
    M.__inCombat = true
    M.__fire("PLAYER_REGEN_DISABLED")
    assertTrue(w.hud:IsShown(), "in combat: shown")
    assertTrue(w.lane:IsShown())
    assertTrue(NS.SetByPath("general.visibility", "outOfCombat"))
    assertFalse(w.hud:IsShown(), "in combat: hidden")
    M.__inCombat = false
    M.__fire("PLAYER_REGEN_ENABLED")
    assertTrue(w.hud:IsShown(), "out of combat: shown")
    assertTrue(w.lane:IsShown())
end)

test("master: the combat events are registered only for a combat mode, and never while stood down", function()
    local _, NS, M = fresh()
    local function heard()
        local n = 0
        for _, ev in ipairs({ "PLAYER_REGEN_DISABLED", "PLAYER_REGEN_ENABLED" }) do
            if NS.Master.__registered(ev) then n = n + 1 end
        end
        return n
    end
    assertEqual(heard(), 0, "always: nothing")
    assertTrue(NS.SetByPath("general.visibility", "inCombat"))
    assertEqual(heard(), 2, "a combat mode hears both edges")
    NS.SetByPath("general.enabled", false)
    assertEqual(heard(), 0, "stood down: nothing")
    M.__fireTimers()
    NS.SetByPath("general.enabled", true)
    assertEqual(heard(), 2, "stood up: rebuilt from the current setting")
    assertTrue(NS.SetByPath("general.visibility", "never"))
    assertEqual(heard(), 0, "never: nothing")
end)

test("master: test mode shows the displays whatever General visibility says", function()
    local _, NS = fresh()
    assertTrue(NS.SetByPath("general.visibility", "never"))
    NS.SetTestMode(true)
    assertTrue(NS.Master.Shows(), "the samples have to be seen")
    NS.SetTestMode(false)
    assertFalse(NS.Master.Shows())
end)

-- red under: NS.OnProfileChanged not calling NS.Master.Changed (the edges stay unregistered, the
-- gate stays shut in combat and the windows keep the old profile's scale until a reload)
test("master: a profile switch re-syncs the combat edges and re-applies the new profile's scale", function()
    local _, NS, M = fresh()
    local w = everyWindow(NS)
    local own = {}
    for name, f in pairs(w) do own[name] = f:GetScale() end
    -- A copy of Default (the same windows wanted), then its own visibility and scale.
    NS.db:SetProfile("Fight")
    NS.db:CopyProfile("Default")
    assertTrue(NS.SetByPath("general.visibility", "inCombat"))
    assertTrue(NS.SetByPath("general.scale", 1.5))
    NS.db:SetProfile("Default")
    assertFalse(NS.Master.__registered("PLAYER_REGEN_DISABLED"), "always: nothing heard")
    for name, f in pairs(w) do near(f:GetScale(), own[name], name .. " at the Default scale") end
    NS.db:SetProfile("Fight")
    assertTrue(NS.Master.__registered("PLAYER_REGEN_DISABLED"), "the new profile's combat mode")
    assertTrue(NS.Master.__registered("PLAYER_REGEN_ENABLED"))
    M.__inCombat = true
    M.__fire("PLAYER_REGEN_DISABLED")
    assertTrue(NS.Master.Shows(), "in combat: the gate opens")
    assertTrue(w.hud:IsShown(), "in combat: the HUD shown")
    assertTrue(w.lane:IsShown(), "in combat: the lane shown")
    -- A window the gate held down takes its scale as it shows; the Results window is never gated.
    for name, f in pairs(w) do near(f:GetScale(), own[name] * 1.5, name .. " at the new scale") end
end)

-- red under: NS.OnProfileChanged not calling NS.Helpers.DropSaveDrafts (text typed for one profile
-- and not saved could come back on another; LibKa0s v1.151.0's save box)
test("master: a profile switch, copy and reset each forget unsaved settings text, once and first", function()
    local _, NS = fresh()
    local calls, skinned = 0, nil
    local drop, skin = NS.Helpers.DropSaveDrafts, NS.ApplySkinChoice
    assertEqual(type(drop), "function", "the vendored Options has no DropSaveDrafts")
    NS.Helpers.DropSaveDrafts = function(rows)
        assertEqual(rows, nil, "all of it, not some rows'")
        calls = calls + 1
        return drop(rows)
    end
    NS.ApplySkinChoice = function(...)
        skinned = calls
        return skin(...)
    end
    NS.db:SetProfile("Fight")
    assertEqual(calls, 1, "a switch")
    assertEqual(skinned, 1, "before anything redraws")
    NS.db:CopyProfile("Default")
    assertEqual(calls, 2, "a copy")
    NS.db:ResetProfile()
    assertEqual(calls, 3, "a reset")
end)
