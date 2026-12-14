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

-- ── the fold ────────────────────────────────────────────────────────────────────────────────────

local function inCombat(inst, on)
    inst.mocks.InCombatLockdown = function() return on end
end

test("minimize: the DPS HUD's mark sits inward of Settings, the stock face, and folds the HUD to its title band", function()
    local inst, NS = fresh()
    NS.Hud.Show()
    local ui = NS.Hud.__ui()
    local mark = ui.minimize
    assertTrue(mark ~= nil and ui.frame.headerButtons.minimize == mark, "the library's stock mark")
    assertFalse(mark:GetMinimized(), "expanded: the minimize face")
    assertEqual(mark.__tip, "Minimize window")
    local saved = { width = NS.GetSetting("hud.width"), bars = NS.GetSetting("hud.bars"),
                    rows = NS.GetSetting("sequence.drawer.rows"), position = copy(NS.db.profile.hud.position) }
    click(mark)
    assertTrue(NS.Hud.IsFolded(), "folded")
    assertEqual(NS.GetSetting("hud.window.folded"), true, "stored in the profile, like the lock")
    assertFalse(ui.content:IsShown(), "the body hides")
    assertFalse(ui.foot:IsShown(), "the footer hides")
    assertFalse(ui.frame.resizeGrip:IsShown(), "the grip hides")
    assertTrue(ui.close:IsShown() and ui.frame:IsShown(), "the title bar and the window stay")
    assertEqual(inst.geom.CombatTrailHud.h, NS.FoldHeight(), "the title band's height")
    assertTrue(mark:GetMinimized(), "folded: the expand face")
    assertEqual(mark.__tip, "Expand window")
    assertEqual(NS.GetSetting("hud.width"), saved.width, "the width is not written")
    assertEqual(NS.GetSetting("hud.bars"), saved.bars, "the spell rows are not written")
    assertEqual(NS.GetSetting("sequence.drawer.rows"), saved.rows, "the drawer's rows are not written")
    same(saved.position, NS.db.profile.hud.position, "hud.position")
    click(mark)
    assertFalse(NS.Hud.IsFolded(), "expanded")
    assertTrue(ui.content:IsShown() and ui.foot:IsShown(), "the body and the footer back")
    assertTrue(ui.frame.resizeGrip:IsShown(), "the grip back, unlocked")
    assertEqual(inst.geom.CombatTrailHud.h, NS.Hud.FixedHeight(), "its one static height back (the split kept)")
end)

test("minimize: the DPS HUD keeps the grip hidden expanded while locked", function()
    local _, NS = fresh()
    NS.Hud.Show()
    local ui = NS.Hud.__ui()
    NS.Hud.SetFolded(true)
    assertTrue(NS.SetByPath("general.locked", true))
    NS.Hud.SetFolded(false)
    assertFalse(ui.frame.resizeGrip:IsShown(), "the lock is the grip's other author")
end)

test("minimize: the docked Combat Sequence drawer hides with the HUD's body and its repaint stops", function()
    local _, NS = fresh()
    NS.Hud.Show()
    NS.HudLog.SetShown(true)
    local d = NS.HudLog.__ui()
    assertTrue(d.frame:IsShown(), "the drawer docked open")
    assertTrue(NS.HudLog.Ticking(), "its repaint timer")
    NS.Hud.SetFolded(true)
    assertFalse(d.frame:IsShown(), "folded away with the body")
    assertFalse(NS.HudLog.Ticking(), "nothing to repaint")
    assertTrue(NS.HudLog.Open(), "the log stays open: the mark is not its close")
    NS.Hud.SetFolded(false)
    assertTrue(d.frame:IsShown() and NS.HudLog.Ticking(), "back with the body")
end)

test("minimize: a profile stored folded opens folded; one with no key opens expanded", function()
    local _, NS = fresh()
    assertEqual(NS.defaults.profile.hud.window.folded, false, "the default: expanded")
    local row = NS.FindSchemaRow("hud.window.folded")
    assertTrue(row ~= nil and row.skipRender == true, "a row the mark is the control of")
    NS.db.profile.hud.window.folded = nil
    NS.Hud.Show()
    assertFalse(NS.Hud.IsFolded(), "no key: expanded")
    NS.Hud.Hide()
    assertTrue(NS.SetByPath("hud.window.folded", true))
    NS.Hud.Show()
    assertTrue(NS.Hud.IsFolded(), "stored folded: comes back folded")
    assertFalse(NS.Hud.__ui().content:IsShown())
    assertTrue(NS.Hud.__ui().minimize:GetMinimized(), "the expand face")
end)

test("minimize: no adopting window hosts a secure child, so each folds in combat", function()
    local inst, NS = fresh()
    NS.Hud.Show()
    NS.Results.Show()
    inCombat(inst, true)
    assertTrue(NS.Hud.SetFolded(true), "the HUD folds in combat")
    assertTrue(NS.Results.SetFolded(true), "the Results window folds in combat")
    inCombat(inst, false)
end)

test("minimize: the Race window follows the DPS HUD while attached; its own mark hides (Retail)", function()
    if not retail() then return end
    local inst, NS = fresh()
    NS.Hud.Show()
    NS.SetRaceWindowShown("show")
    local RW = NS.RaceWindow
    local ui = RW.__ui()
    assertFalse(ui.minimize:IsShown(), "attached: no mark of its own (ruling D2)")
    assertFalse(RW.SetFolded(true), "attached: its own fold is refused")
    NS.Hud.SetFolded(true)
    assertTrue(RW.IsFolded(), "folded with the HUD (ruling D4)")
    assertFalse(ui.content:IsShown() or ui.foot:IsShown(), "its body and footer hide")
    assertEqual(inst.geom.CombatTrailRaceWindow.h, NS.FoldHeight(), "its band beside the HUD's")
    assertEqual(NS.GetSetting("raceWindow.folded"), false, "its own state untouched")
    NS.Hud.SetFolded(false)
    assertFalse(RW.IsFolded())
    assertTrue(ui.content:IsShown())
    assertEqual(inst.geom.CombatTrailRaceWindow.h, RW.WindowHeight(), "the HUD's height matched again")
end)

test("minimize: the detached Race window folds on its own, its size and place never written (Retail)", function()
    if not retail() then return end
    local inst, NS = fresh()
    NS.Hud.Show()
    NS.SetRaceWindowShown("show")
    local RW = NS.RaceWindow
    RW.Detach()
    local ui = RW.__ui()
    assertTrue(ui.minimize:IsShown(), "detached: the mark")
    local p = NS.db.profile.raceWindow
    p.position = { point = "TOPLEFT", relPoint = "BOTTOMLEFT", x = 300, y = 700 }
    RW.Refresh()
    local saved = { width = p.width, height = p.height, position = copy(p.position) }
    click(ui.minimize)
    assertTrue(RW.IsFolded() and NS.GetSetting("raceWindow.folded") == true, "folded, stored")
    assertFalse(NS.Hud.IsFolded(), "the HUD stays as it was")
    assertFalse(ui.content:IsShown() or ui.frame.resizeGrip:IsShown(), "the body and the grip hide")
    assertEqual(inst.geom.CombatTrailRaceWindow.h, NS.FoldHeight())
    assertEqual(p.width, saved.width)
    assertEqual(p.height, saved.height)
    same(saved.position, p.position, "raceWindow.position")
    click(ui.minimize)
    assertFalse(RW.IsFolded())
    assertEqual(inst.geom.CombatTrailRaceWindow.h, RW.WindowHeight(), "its own height back")
end)

test("minimize: the Results window folds to its band; its saved size, place and view stay", function()
    local inst, NS = fresh()
    NS.Results.Show()
    local ui = NS.Results.__ui()
    local w = NS.db.profile.results.window
    w.point, w.relPoint, w.x, w.y = "TOPLEFT", "BOTTOMLEFT", 200, 800
    local saved = copy(w)
    click(ui.minimize)
    assertTrue(NS.Results.IsFolded() and w.folded == true, "folded, stored in results.window")
    assertFalse(ui.body:IsShown() or ui.foot:IsShown(), "the body and the footer hide")
    assertFalse(ui.tabs.fights:IsShown() or ui.tabRule:IsShown(), "the tabs and their rule hide")
    assertFalse(ui.frame.resizeGrip:IsShown(), "the grip hides")
    assertEqual(inst.geom.CombatTrailResults.h, NS.FoldHeight())
    for _, k in ipairs({ "point", "relPoint", "x", "y", "height", "width", "view" }) do
        assertEqual(w[k], saved[k], "results.window." .. k)
    end
    NS.Results.ResetPosition()
    assertTrue(NS.Results.IsFolded(), "Reset position keeps the fold")
    assertEqual(inst.geom.CombatTrailResults.h, NS.FoldHeight(), "and the band's height")
    click(ui.minimize)
    assertFalse(NS.Results.IsFolded())
    assertTrue(ui.body:IsShown() and ui.tabs.fights:IsShown() and ui.frame.resizeGrip:IsShown(), "all back")
    assertEqual(inst.geom.CombatTrailResults.h, w.height, "the saved height back")
end)

test("minimize: the Results view arrow's tooltips say Hide and Show the detail, never fold", function()
    local _, NS = fresh()
    NS.Results.Show()
    local b = NS.Results.__ui().viewToggle
    for _ = 1, 2 do
        assertFalse(tostring(b.__tip):lower():find("fold", 1, true) ~= nil, "no fold in: " .. tostring(b.__tip))
        assertFalse(tostring(b.__tip):lower():find("minimi", 1, true) ~= nil, "no minimize in: " .. tostring(b.__tip))
        NS.Results.ToggleView()
    end
end)

test("minimize: the detached Combat Sequence folds; its timer stops, the log stays open and its size is kept", function()
    local inst, NS = fresh()
    local ui = detachLog(NS)
    local w = NS.db.profile.sequence.window
    w.position = { point = "TOPLEFT", relPoint = "BOTTOMLEFT", x = 100, y = 600 }
    local saved = copy(w)
    click(ui.minimize)
    assertTrue(NS.LogWindow.IsFolded() and NS.GetSetting("sequence.window.folded") == true, "folded, stored")
    assertTrue(NS.LogWindow.Visible() and NS.HudLog.Open(), "still up, the log still open")
    assertFalse(ui.content:IsShown() or ui.foot:IsShown() or ui.frame.resizeGrip:IsShown(), "body, footer, grip hide")
    assertFalse(NS.LogWindow.Ticking(), "nothing to repaint")
    assertEqual(inst.geom.CombatTrailLogWindow.h, NS.FoldHeight())
    for _, k in ipairs({ "width", "height", "rows" }) do assertEqual(w[k], saved[k], "sequence.window." .. k) end
    same(saved.position, w.position, "sequence.window.position")
    click(ui.minimize)
    assertTrue(ui.content:IsShown() and NS.LogWindow.Ticking(), "back, painting")
    assertEqual(inst.geom.CombatTrailLogWindow.h, NS.LogWindow.WindowHeight())
end)

test("minimize: a folded window in test mode hides its strip and names the mode in its title", function()
    local _, NS = fresh()
    NS.Hud.Show()
    NS.Hud.SetFolded(true)
    NS.ToggleTestMode()
    local ui = NS.Hud.__ui()
    assertTrue(ui.testStrip == nil or not ui.testStrip:IsShown(), "no strip under a folded band")
    assertEqual(ui.frame.title:GetText(), "Combat Trail \194\183 TEST", "the title carries the mode's tag")
    NS.Hud.SetFolded(false)
    assertTrue(ui.testStrip ~= nil and ui.testStrip:IsShown(), "the strip back on expand")
    assertEqual(ui.frame.title:GetText(), "Combat Trail", "and the title its own words")
    NS.ToggleTestMode()
end)

-- ── the folded mode word (docs/test-sim/2026-12-14 TS-1; preview-mode, *A minimized window keeps a
-- marker*) ─────────────────────────────────────────────────────────────────────────────────────────
-- Folded, each window hides its strip and its title carries the mode's tag (Preview.ModeTag, the word
-- the toast and the call-out carry): TEST in test mode, SIM in a sim, never the same word for both.
-- red under: the fixed "(sample)" and "· Test" title words, which read no SIM in a sim.

-- Each folded window's title now: the HUD, the Results window, the detached Combat Sequence and, on
-- Retail, the detached Race window.
local function titles(NS)
    local out = {
        hud = NS.Hud.__ui().frame.title:GetText(),
        results = NS.Results.__ui().frame.title:GetText(),
        sequence = NS.LogWindow.__ui().frame.title:GetText(),
    }
    if NS.RaceWindow and NS.RaceWindow.IsShown() then out.race = NS.RaceWindow.__ui().frame.title:GetText() end
    return out
end

local TAGGED = {
    hud = "Combat Trail \194\183 %s",
    results = "Combat Trail \226\128\148 Results \194\183 %s",
    sequence = "Combat Trail \194\183 Combat Sequence \194\183 %s",
    race = "Race \194\183 %s",
}

local function assertTagged(NS, tag, what)
    local got = titles(NS)
    for _, k in ipairs({ "hud", "results", "sequence", "race" }) do
        if k ~= "race" or retail() then
            assertEqual(got[k], TAGGED[k]:format(tag), what .. ": the " .. k .. " title")
        end
    end
end

test("minimize: folded, each window names its mode, TEST in test mode and SIM in a sim", function()
    local inst, NS = fresh()
    detachLog(NS)
    NS.Results.Show()
    if retail() then
        NS.SetRaceWindowShown("show")
        NS.RaceWindow.Detach()
        assertTrue(NS.RaceWindow.SetFolded(true), "the detached Race window folds")
    end
    assertTrue(NS.Hud.SetFolded(true) and NS.Results.SetFolded(true) and NS.LogWindow.SetFolded(true))
    if retail() then
        NS.Slash:OnSlash("test race")
        assertEqual(NS.Preview.RaceState(), "running")
    else
        NS.ToggleTestMode()
    end
    assertEqual(NS.Preview.Mode(), "test")
    assertTagged(NS, "TEST", "test mode")
    NS.Preview.Stop()
    assertTrue(NS.Preview.Start({ mode = "sim", scenario = retail() and "race-newbest" or "newbest" }), "the sim")
    assertTrue(NS.Sim.Unpark())
    inst.mocks.__now = inst.mocks.__now + 1
    inst.mocks.__fireTimers()
    NS.Hud.Refresh()
    NS.Results.Show()
    assertTagged(NS, "SIM", "a sim")
    NS.Preview.Stop()
    local got = titles(NS)
    assertEqual(got.hud, "Combat Trail", "off: the HUD's own words")
    assertEqual(got.sequence, "Combat Trail \194\183 Combat Sequence", "off: the Combat Sequence's own words")
end)

-- With *Show title* off (TS-2; anti-pattern #97, a marker a layout hides): folded, the strip is gone,
-- so the title shows anyway and reads the tag alone; expanded, the strip says it and the title hides
-- again. The Results window has no Show title option.
-- red under: applyWindow's plain SetShown(A.On("hud.window.title")), which hides the folded word.
test("minimize: folded with Show title off, the title still carries the mode's tag", function()
    local inst, NS = fresh()
    assertTrue(NS.SetByPath("hud.window.title", false))
    detachLog(NS)
    local bands = { hud = NS.Hud.__ui().frame.title, sequence = NS.LogWindow.__ui().frame.title }
    if retail() then
        NS.SetRaceWindowShown("show")
        NS.RaceWindow.Detach()
        assertTrue(NS.RaceWindow.SetFolded(true))
        bands.race = NS.RaceWindow.__ui().frame.title
    end
    assertTrue(NS.Hud.SetFolded(true) and NS.LogWindow.SetFolded(true))
    for k, title in pairs(bands) do assertFalse(title:IsShown(), k .. ": no mode, Show title off: hidden") end
    if retail() then NS.Slash:OnSlash("test race") else NS.ToggleTestMode() end
    for k, title in pairs(bands) do
        assertTrue(title:IsShown(), k .. ": folded in test mode, the title shows")
        assertEqual(title:GetText(), "TEST", k .. ": the tag alone")
    end
    NS.Preview.Stop()
    assertTrue(NS.Preview.Start({ mode = "sim", scenario = retail() and "race-newbest" or "newbest" }))
    assertTrue(NS.Sim.Unpark())
    inst.mocks.__now = inst.mocks.__now + 1
    inst.mocks.__fireTimers()
    NS.Hud.Refresh()
    for k, title in pairs(bands) do
        assertTrue(title:IsShown(), k .. ": folded in a sim, the title shows")
        assertEqual(title:GetText(), "SIM", k .. ": the tag alone")
    end
    NS.Hud.SetFolded(false)
    NS.LogWindow.SetFolded(false)
    if retail() then NS.RaceWindow.SetFolded(false) end
    for k, title in pairs(bands) do assertFalse(title:IsShown(), k .. ": expanded, the strip says it") end
    NS.Preview.Stop()
end)

test("minimize: the Fight Timeline companion carries no minimize mark (ruling D7)", function()
    local _, NS = fresh()
    for _, name in ipairs({ "ResultsTimeline", "ResultsCompare", "ResultsGear" }) do
        local mod = NS[name]
        assertTrue(mod ~= nil, name)
    end
    -- Their headers are companions (tests/test_title_bar.lua: the close alone): no minimize key there.
    local src = assert(io.open(T.root .. "/modules/Results_Timeline.lua", "rb")):read("*a")
    assertFalse(src:find("minimize", 1, true) ~= nil, "the timeline builds no minimize mark")
end)
