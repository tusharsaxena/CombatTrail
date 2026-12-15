-- tests/test_grip_lock.lua — a locked window hides its resize grip (the owner's ruling of 2026-12-16,
-- Ka0sAddonsCommonTasks docs/2026-12-15-OWNER_FEEDBACK_ROUND8/plan-data/grip-brief.md, item R8B-GRIP;
-- standalone-windows *Locking*, frame-layering-§1/§2, anti-pattern #135; LibKa0s v1.135.0's Core 22
-- `MakeResizable` `isLocked`, `grip:Sync()`, WidgetsHeader 7's Fold and Widgets 33's Footer).
--
-- Combat Trail's three lockable resizable windows (the DPS HUD, the detached Combat Sequence and the
-- Race window, all locked by General > Lock frame, `general.locked`; the Combat Sequence also by its
-- own `sequence.window.locked`) hid their grip by hand before this: a grip SetShown in each window's
-- applyGrip, a `gripShown` on each fold that mirrored the lock, and a `foot:SetGrip` that moved the
-- footer's right line. They now hand the lock to the library (`isLocked` through
-- modules/Sizing.lua) and the library hides the grip, refuses its press, keeps it hidden on a fold's
-- expand and re-reads it on the window's show. The Results window and the Fight Timeline have no
-- lock, and their grips stay as they were.
--
-- Per window the four behaviors the brief names: locked -> the grip hidden and a press refused;
-- unlocked -> shown; fold and expand while locked -> hidden; locked while hidden, then shown ->
-- hidden. The behavior held before the change (by hand); what each case adds is the library route:
-- `grip:IsLocked()` answers the lock and `grip:Sync()` re-hides a grip something showed, both false
-- or a no-op on a grip built with no `isLocked`.
--   -- red under: the pre-change windows (no `isLocked` passed): grip:IsLocked() answers false while
--   locked, and grip:Sync() leaves a shown grip shown.

local T = _G.CT_TEST
local test, assertEqual, assertTrue, assertFalse = T.test, T.assertEqual, T.assertTrue, T.assertFalse

local function retail() return not T.NS.Compat.IsForever() end

local function fresh()
    local inst = T.load{ mutate = function(m)
        m.__unitExists.target = true
        m.__unitNames.target = "Angry Boar"
        m.UnitCanAttack = function() return true end
    end }
    inst.mocks.__now = 100
    local NS = inst.NS
    if retail() then
        NS.SetByPath("race.autoShow", false)
        NS.SetByPath("race.autoShowHud", false)
    end
    return inst, NS
end

local function click(b) b:GetScript("OnClick")(b, "LeftButton") end

-- The Combat Sequence detached by the drawer's own mark (the log open, the HUD up).
local function detachLog(NS)
    NS.Hud.Show()
    NS.HudLog.SetShown(true)
    click(NS.HudLog.__ui().detach)
    return NS.LogWindow.__ui()
end

-- The three windows, each opened, answering its ui and how to fold it.
local WINDOWS = {
    { name = "the DPS HUD",
      open = function(NS) NS.Hud.Show(); return NS.Hud.__ui() end,
      fold = function(NS, on) NS.Hud.SetFolded(on) end,
      hide = function(NS) NS.Hud.Hide() end,
      show = function(NS) NS.Hud.Show() end },
    { name = "the detached Combat Sequence",
      open = function(NS) return detachLog(NS) end,
      fold = function(NS, on) NS.LogWindow.SetFolded(on) end,
      hide = function(NS) NS.SetByPath("sequence.drawer.shown", false) end,
      show = function(NS) NS.SetByPath("sequence.drawer.shown", true) end },
    { name = "the detached Race window", retail = true,
      open = function(NS)
          NS.Hud.Show()
          NS.SetRaceWindowShown("show")
          NS.RaceWindow.Detach()
          return NS.RaceWindow.__ui()
      end,
      fold = function(NS, on) NS.RaceWindow.SetFolded(on) end,
      hide = function(NS) NS.RaceWindow.Hide() end,
      show = function(NS) NS.RaceWindow.Show() end },
}

local function each(fn)
    for _, w in ipairs(WINDOWS) do
        if not w.retail or retail() then
            local inst, NS = fresh()
            local ui = w.open(NS)
            fn(w, inst, NS, ui, ui.frame.resizeGrip)
        end
    end
end

-- ── characterization (held before the change, by hand) ──────────────────────────────────────────

test("grip lock characterization: each lockable window's grip hides while locked and refuses a press", function()
    each(function(w, _, NS, ui, grip)
        assertTrue(grip ~= nil and grip:IsShown(), w.name .. ": unlocked, the grip")
        assertTrue(NS.SetByPath("general.locked", true))
        assertFalse(grip:IsShown(), w.name .. ": locked, no grip")
        grip:__fire("OnMouseDown", "LeftButton")
        assertFalse(NS.Sizing.IsSizing(ui.frame), w.name .. ": a locked press starts no drag")
        grip:__fire("OnMouseUp")
        assertTrue(NS.SetByPath("general.locked", false))
        assertTrue(grip:IsShown(), w.name .. ": unlocked, the grip back")
    end)
end)

test("grip lock characterization: a fold and expand while locked keeps each grip hidden", function()
    each(function(w, _, NS, _, grip)
        assertTrue(NS.SetByPath("general.locked", true))
        w.fold(NS, true)
        assertFalse(grip:IsShown(), w.name .. ": folded")
        w.fold(NS, false)
        assertFalse(grip:IsShown(), w.name .. ": expanded, still locked")
        assertTrue(NS.SetByPath("general.locked", false))
        assertTrue(grip:IsShown(), w.name .. ": unlocked, the grip back")
    end)
end)

test("grip lock characterization: locked while hidden, each window shows with no grip", function()
    each(function(w, _, NS, _, grip)
        w.hide(NS)
        assertTrue(NS.SetByPath("general.locked", true))
        w.show(NS)
        assertFalse(grip:IsShown(), w.name .. ": shown locked, no grip")
    end)
end)

-- ── through the library (Core 22) ───────────────────────────────────────────────────────────────

test("grip lock: each lockable window's grip answers the lock itself (isLocked), and Sync re-hides it", function()
    -- red under: the pre-change windows, whose grips were built with no `isLocked`.
    each(function(w, _, NS, _, grip)
        assertTrue(type(grip.IsLocked) == "function", w.name .. ": a Core 22 grip")
        assertFalse(grip:IsLocked(), w.name .. ": unlocked")
        assertTrue(NS.SetByPath("general.locked", true))
        assertTrue(grip:IsLocked(), w.name .. ": the grip reads the lock")
        grip:Show()
        grip:Sync()
        assertFalse(grip:IsShown(), w.name .. ": the library hides a locked grip")
        assertTrue(NS.SetByPath("general.locked", false))
        assertFalse(grip:IsLocked(), w.name .. ": unlocked again")
    end)
end)

test("grip lock: the Combat Sequence's own lock hides its grip through the library too", function()
    -- red under: the pre-change window (grip:IsLocked() false under `sequence.window.locked`).
    local _, NS = fresh()
    local grip = detachLog(NS).frame.resizeGrip
    assertTrue(NS.SetByPath("sequence.window.locked", true))
    assertFalse(grip:IsShown(), "its own lock: no grip")
    assertTrue(grip:IsLocked(), "the grip reads its own lock")
    assertTrue(NS.SetByPath("sequence.window.locked", false))
    assertTrue(grip:IsShown() and not grip:IsLocked(), "back")
end)

test("grip lock: no window writes its footer's grip inset by hand; each footer follows its grip", function()
    -- red under: the pre-change windows, whose applyGrip called foot:SetGrip on every lock change and
    -- whose footers held no grip.
    each(function(w, _, NS, ui, grip)
        assertTrue(ui.foot.grip == grip, w.name .. ": the footer holds the window's grip")
        local calls = 0
        local set = ui.foot.SetGrip
        rawset(ui.foot, "SetGrip", function(...) calls = calls + 1; return set(...) end)
        assertTrue(NS.SetByPath("general.locked", true))
        assertTrue(NS.SetByPath("general.locked", false))
        assertEqual(calls, 0, w.name .. ": no SetGrip on a lock change")
    end)
end)

test("grip lock: the Results window has no lock, and its grip ignores it", function()
    local _, NS = fresh()
    NS.Results.Show()
    local grip = NS.Results.__ui().frame.resizeGrip
    assertTrue(NS.SetByPath("general.locked", true))
    assertTrue(grip:IsShown(), "the Results grip stays")
    assertFalse(grip:IsLocked(), "built with no isLocked")
end)

-- ── the Sizing wrapper (modules/Sizing.lua) ─────────────────────────────────────────────────────

test("grip lock: Sizing hands isLocked to the library; a locked press starts no drag and the grip hides", function()
    -- red under: the pre-change wrapper, which dropped `isLocked` (the press started a drag).
    local i = T.load{}
    local f = i.mocks.CreateFrame("Frame", nil, i.mocks.UIParent)
    f:SetSize(400, 300)
    local lock = true
    i.NS.Sizing.MakeResizable(f, {
        minWidth = 200, minHeight = 100, isLocked = function() return lock end,
        size = function() end, layout = function() end, redraw = function() end,
    })
    local grip = f.resizeGrip
    assertFalse(grip:IsShown(), "built locked: hidden")
    grip:__fire("OnMouseDown", "LeftButton")
    assertFalse(i.NS.Sizing.IsSizing(f), "refused")
    lock = false
    i.NS.Sizing.SyncGrip(f)
    assertTrue(grip:IsShown(), "SyncGrip shows it unlocked")
    grip:__fire("OnMouseDown", "LeftButton")
    assertTrue(i.NS.Sizing.IsSizing(f), "unlocked: the drag starts")
    grip:__fire("OnMouseUp")
end)
