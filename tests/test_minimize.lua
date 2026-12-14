-- tests/test_minimize.lua — the minimize mark and the fold (WowAddonStandards#31, Ka0sAddonsCommonTasks
-- docs/2026-12-13-ISSUE_BATCH/M6_MINIMIZE_ROLLOUT.md, item MIN-CT; LibKa0s v1.132.0's WidgetsHeader 5
-- `spec.minimize` and W.Fold). The adopting windows: the DPS HUD (ruling D4: it folds to its title band,
-- the docked Combat Sequence drawer hides with the body, an attached Race window folds beside it), the
-- Race window (Retail; ruling D2: its own mark only while detached), the Results window and the detached
-- Combat Sequence window. The Fight Timeline companion and the cast-lane HUDs carry none (D7).
--
-- The characterization cases come first and held before the fold existed: each window's body, footer
-- and grip shown, its frame at its saved size, its saved geometry what the settings say. The fold
-- cases follow: the mark folds and expands, the state is the profile's (like the lock), the saved
-- width, height and place are never written by a fold, the grip hides while folded, and no window
-- here hosts a secure child, so each folds in combat (no refusal). Every size read is one the code
-- set (a recorder over the named frames' setters), never a measurement.

local T = _G.CT_TEST
local test, assertEqual, assertTrue, assertFalse = T.test, T.assertEqual, T.assertTrue, T.assertFalse
local installPaint = dofile(T.root .. "/tests/_kit/mock_paint.lua")

local function retail() return not T.NS.Compat.IsForever() end

-- A fresh instance whose named frames record the size the code sets (the kit's frames answer no
-- geometry unless armed), the player targeting a boar.
local function fresh(opts)
    opts = opts or {}
    local geom = {}
    local inst = T.load{ mutate = function(m)
        installPaint(m)
        m.__unitExists.target = true
        m.__unitNames.target = "Angry Boar"
        m.UnitCanAttack = function() return true end
        local create = m.CreateFrame
        m.CreateFrame = function(kind, name, ...)
            local f = create(kind, name, ...)
            if type(name) ~= "string" then return f end
            local g = {}
            geom[name] = g
            rawset(f, "SetSize", function(_, w, h) g.w, g.h = w, h end)
            rawset(f, "SetWidth", function(_, w) g.w = w end)
            rawset(f, "SetHeight", function(_, h) g.h = h end)
            return f
        end
        if opts.mutate then opts.mutate(m) end
    end }
    inst.mocks.__now = 100
    inst.geom = geom
    local NS = inst.NS
    -- Auto-show off: each case opens the windows itself.
    if retail() then
        NS.SetByPath("race.autoShow", false)
        NS.SetByPath("race.autoShowHud", false)
    end
    return inst, NS
end

local function click(b) b:GetScript("OnClick")(b, "LeftButton") end

-- A deep copy of a stored table, to compare after a fold.
local function copy(t)
    if type(t) ~= "table" then return t end
    local out = {}
    for k, v in pairs(t) do out[k] = copy(v) end
    return out
end

local function same(a, b, what)
    for k, v in pairs(a) do assertEqual(b[k], v, what .. "." .. tostring(k)) end
    for k, v in pairs(b) do assertEqual(a[k], v, what .. "." .. tostring(k)) end
end

-- The Combat Sequence detached by the drawer's own mark (the log open, the HUD up).
local function detachLog(NS)
    NS.Hud.Show()
    NS.HudLog.SetShown(true)
    click(NS.HudLog.__ui().detach)
    return NS.LogWindow.__ui()
end

-- ── characterization (before the fold) ──────────────────────────────────────────────────────────

test("minimize characterization: the DPS HUD shows its body, footer and grip at its one static height", function()
    local inst, NS = fresh()
    NS.Hud.Show()
    local ui = NS.Hud.__ui()
    assertTrue(ui.content:IsShown(), "the body")
    assertTrue(ui.foot:IsShown(), "the footer")
    assertTrue(ui.frame.resizeGrip:IsShown(), "the grip, unlocked")
    assertEqual(inst.geom.CombatTrailHud.h, NS.Hud.FixedHeight(), "its one static height")
    assertEqual(inst.geom.CombatTrailHud.w, NS.GetSetting("hud.width"), "its width")
end)

test("minimize characterization: the Results window shows its tabs, body, footer and grip at its saved size", function()
    local inst, NS = fresh()
    NS.Results.Show()
    local ui = NS.Results.__ui()
    assertTrue(ui.body:IsShown() and ui.foot:IsShown(), "the body and the footer")
    assertTrue(ui.tabs.fights:IsShown() and ui.tabRule:IsShown(), "the tabs and their rule")
    assertTrue(ui.frame.resizeGrip:IsShown(), "the grip")
    assertEqual(inst.geom.CombatTrailResults.h, NS.db.profile.results.window.height, "the saved height")
end)

test("minimize characterization: the detached Combat Sequence shows its body, footer and grip, its timer running", function()
    local inst, NS = fresh()
    local ui = detachLog(NS)
    assertTrue(NS.LogWindow.Visible(), "up")
    assertTrue(ui.content:IsShown() and ui.foot:IsShown(), "the body and the footer")
    assertTrue(ui.frame.resizeGrip:IsShown(), "the grip")
    assertTrue(NS.LogWindow.Ticking(), "its repaint timer")
    assertEqual(inst.geom.CombatTrailLogWindow.h, NS.LogWindow.WindowHeight(), "its height")
end)

test("minimize characterization: the Race window, attached, shows its body at the DPS HUD's height (Retail)", function()
    if not retail() then return end
    local inst, NS = fresh()
    NS.Hud.Show()
    NS.SetRaceWindowShown("show")
    local ui = NS.RaceWindow.__ui()
    assertTrue(NS.RaceWindow.IsAttached(), "attached by default")
    assertTrue(ui.content:IsShown() and ui.foot:IsShown(), "the body and the footer")
    assertEqual(inst.geom.CombatTrailRaceWindow.h, NS.RaceWindow.WindowHeight(), "matched to the HUD")
end)
