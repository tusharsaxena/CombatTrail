-- tests/test_sim.lua — modules/Sim.lua, `/ct sim [scenario]` (spec §8 "Sim mode", plan Task 5.1): a
-- made-up 15 s fight played in real time through the lanes, the HUD's live view and its fight-over
-- card, then the Results window on the sim's fight beside the sample history. Each scenario reaches
-- its card and its chips; nothing reaches the bus's fight messages or SavedVariables; the step
-- session parks the fight until its first step; the preview's end conditions end it. The fight is
-- shorter than Retail's minimum length, so the saved scenarios are exempt from it and `short` alone is
-- judged by it (callout plan row C10).

local T = _G.CT_TEST
local test, assertEqual, assertTrue, assertFalse = T.test, T.assertEqual, T.assertTrue, T.assertFalse

local installPaint = dofile(T.root .. "/tests/_kit/mock_paint.lua")

local function fresh()
    local inst = T.load{ mutate = function(m) installPaint(m) end }
    inst.mocks.__now = 1000
    return inst.NS, inst.mocks
end

-- Start scenario `key` and release the parked fight (the stepper's first step).
local function sim(NS, key)
    assertTrue(NS.Preview.Start({ mode = "sim", scenario = key }), key .. " started")
    assertEqual(NS.Sim.Diagnose().phase, "parked", "the step session parks the fight")
    assertTrue(NS.Sim.Unpark())
end

-- Let `secs` pass a beat at a time, running the timers due.
local function play(M, secs)
    for _ = 1, math.floor(secs / 0.25 + 0.5) do
        M.__now = M.__now + 0.25
        M.__fireTimers()
    end
end

-- Count the fight messages the bus carries meanwhile: a sim sends none.
local function listen(NS)
    local heard = { n = 0 }
    local bus = NS.NewBusTarget()
    for _, name in ipairs({ "FIGHT_STARTED", "FIGHT_TICK", "FIGHT_ENDED", "FIGHT_SAVED", "FIGHT_SKIPPED" }) do
        bus:RegisterMessage(NS.MSG[name], function() heard.n = heard.n + 1 end)
    end
    return heard
end

local function untouched(NS)
    assertEqual(next(NS.db.global.fights or {}), nil, "a sim fight reached the store")
    assertEqual(next(NS.db.global.loadouts or {}), nil, "a sim loadout was stored")
end

test("sim newbest ends with New best chip", function()
    local NS, M = fresh()
    local heard = listen(NS)
    sim(NS, "newbest")
    assertEqual(NS.Preview.Mode(), "sim")
    play(M, 10)
    assertEqual(NS.Hud.State(), "live", "the live view, paced against the board's best")
    assertTrue(NS.Hud.__ui().simStrip ~= nil and NS.Hud.__ui().simStrip:IsShown(), "the HUD wears the sim strip")
    assertTrue(#NS.LaneRender.__icons("player") > 0, "the casts reach the Player lane")
    assertTrue(#NS.LaneRender.__icons("pet") > 0, "and the Pet lane")
    local rec = NS.Slices.Get("sim-newbest")
    assertTrue(rec ~= nil and rec.filled >= 4, "the chart's store fills, a step every 2 s")
    play(M, NS.Sim.LENGTH - 10 + NS.Sim.SETTLE + 0.5)
    assertEqual(NS.Hud.State(), "over", "the fight-over card")
    local chips = NS.Hud.Chips()
    assertTrue(chips[1]:find("New best +", 1, true) == 1, "the New best chip with its gain: " .. tostring(chips[1]))
    assertEqual(chips[2], "Saved")
    assertFalse(NS.Results.IsShown(), "the card holds first")
    play(M, NS.Sim.RESULT_HOLD + 0.5)
    assertTrue(NS.Results.IsShown(), "then the Results window opens")
    assertEqual(NS.Results.Selected(), "sim-newbest", "on the sim's fight")
    assertEqual(NS.ResultsSource.All()[1].id, "sim-newbest", "the newest fight of the sample history")
    assertTrue(NS.ResultsSource.IsBest(NS.ResultsSource.Get("sim-newbest")), "the board's best now")
    assertEqual(NS.Sim.Diagnose().phase, "results")
    assertEqual(NS.Sim.Diagnose().ticking, false, "the beat stops")
    assertEqual(NS.Hud.State(), "over", "the HUD keeps the card")
    assertEqual(heard.n, 0, "no fight message on the bus")
    untouched(NS)
    NS.Preview.Stop()
    assertFalse(NS.ResultsSource.IsMock())
    assertEqual(NS.Slices.Get("sim-newbest"), nil, "the sim's chart goes with it")
    untouched(NS)
end)

test("sim short ends Not saved", function()
    local NS, M = fresh()
    sim(NS, "short")
    play(M, 10 + NS.Sim.SETTLE + 0.5)
    assertEqual(NS.Hud.State(), "over")
    assertEqual(NS.Hud.Chips()[1], ("Not saved: shorter than %d s"):format(NS.defaults.profile.history.minLength))
    play(M, NS.Sim.RESULT_HOLD + 0.5)
    assertTrue(NS.Results.IsShown(), "the Results window opens on the list")
    assertEqual(NS.ResultsSource.Get("sim-short"), nil, "nothing joined the sample history")
    untouched(NS)
end)

test("sim: behind saves under the best; first has no pace; lost is not saved", function()
    local NS, M = fresh()
    sim(NS, "behind")
    play(M, NS.Sim.LENGTH + NS.Sim.SETTLE + 0.5)
    local chips = NS.Hud.Chips()
    assertEqual(chips[1], "Saved", "no New best behind the best")
    assertEqual(#chips, 1)
    NS.Preview.Stop()

    sim(NS, "first")
    play(M, 5)
    assertEqual(NS.Hud.State(), "noBest", "nothing on the board to pace against")
    play(M, NS.Sim.LENGTH - 5 + NS.Sim.SETTLE + 0.5)
    assertEqual(NS.Hud.Chips()[1], "New best", "the first fight on a board is its best, no gain")
    NS.Preview.Stop()

    sim(NS, "lost")
    play(M, NS.Sim.LENGTH + NS.Sim.SETTLE + 0.5)
    assertEqual(NS.Hud.Chips()[1], "Not saved: the meter lost this fight")
    untouched(NS)
end)

test("sim: the fight is 15 s, under Retail's minimum length, and still saves", function()
    local NS, M = fresh()
    assertEqual(NS.Sim.LENGTH, 15)
    NS.db.profile.history.minLength = 30
    sim(NS, "newbest")
    play(M, NS.Sim.LENGTH + NS.Sim.SETTLE + 0.5)
    assertEqual(NS.Hud.Chips()[2], "Saved", "exempt from the minimum length")
    assertEqual(NS.ResultsSource.Get("sim-newbest").duration, 15, "the record is the 15 s fight")
    NS.Preview.Stop()
    NS.db.profile.history.content = {}
    sim(NS, "behind")
    play(M, NS.Sim.LENGTH + NS.Sim.SETTLE + 0.5)
    assertEqual(NS.ResultsSource.Get("sim-behind"), nil, "the rest of the filters still judge it")
    untouched(NS)
end)

test("sim short is judged by the player's own minimum length", function()
    local NS, M = fresh()
    for _, min in ipairs({ 30, 15, 20 }) do
        NS.db.profile.history.minLength = min
        sim(NS, "short")
        play(M, 10 + NS.Sim.SETTLE + 0.5)
        assertEqual(NS.Hud.Chips()[1], ("Not saved: shorter than %d s"):format(min))
        NS.Preview.Stop()
    end
    NS.db.profile.history.minLength = 5
    sim(NS, "short")
    play(M, 10 + NS.Sim.SETTLE + 0.5)
    assertEqual(NS.Hud.Chips()[1], "Saved", "longer than a 5 s minimum: the real filter passes it")
    NS.Preview.Stop()
    untouched(NS)
end)

test("sim: the verb starts it through the step session, and stop ends it", function()
    local NS, M = fresh()
    assertTrue(NS.Sim.session ~= nil, "the library's step session")
    NS.RunSimVerb("newbest")
    assertEqual(NS.Preview.Mode(), "sim")
    assertTrue(NS.IsSimMode(), "Sim mode reads on")
    play(M, 6)
    assertTrue(NS.Sim.Diagnose().phase ~= "parked", "the playing stepper released the fight")
    NS.RunSimVerb("stop")
    assertFalse(NS.Preview.IsActive(), "the stepper's stop ends the preview")
    assertFalse(NS.ResultsSource.IsMock())
    untouched(NS)
end)

test("sim: combat ends it; a refused start leaves nothing on", function()
    local NS, M = fresh()
    sim(NS, "newbest")
    play(M, 5)
    M.__now = M.__now + 1
    M.InCombatLockdown = function() return true end
    M.__inCombat = true
    M.__fire("PLAYER_REGEN_DISABLED")
    assertFalse(NS.Preview.IsActive(), "a real fight ends the sim")
    assertEqual(NS.Sim.Diagnose().phase, "none")
    assertEqual(NS.Sim.Diagnose().ticking, false)
    assertTrue(NS.Hud.View().fight == nil or not NS.Hud.View().fight.sample, "the sample fight left the HUD")
    assertFalse(NS.Preview.Start({ mode = "sim", scenario = "behind" }), "refused in combat")
    assertFalse(NS.Preview.IsActive())
end)

-- ── every start shows the step window (FB2-CTR-01, D2 of Ka0sAddonsCommonTasks
-- docs/2026-11-24-FEEDBACK_BATCH/R2_SMOKE_FEEDBACK.md; LibKa0s v1.113.0 Sim minor 5) ─────────────
-- The owner's words, 2026-11-24: "sim mode whether started from a command like /xx sim start
-- <scenario> or from just plain /xx sim should always show the sim stepper window". One case per
-- start path this addon has; each begins with the window closed.

local PANEL = "CombatTrailSimPanel"

local function closed(NS)
    local session = NS.Sim.session
    assertTrue(session ~= nil, "the library's step session")
    assertFalse(session:IsPanelShown(), "the step window is closed before the start")
    return session
end

local START_PATHS = {
    { "the bare /ct sim (idle, nothing started)", function(NS) NS.RunSimVerb("") end, false },
    { "/ct sim start <scenario>", function(NS) NS.RunSimVerb("start behind") end, true },
    { "the bare scenario word, /ct sim <scenario>", function(NS) NS.RunSimVerb("behind") end, true },
    { "the Master controls Sim mode box and the launcher's entry (NS.ToggleSim)",
      function(NS) NS.ToggleSim() end, false },
    { "the preview's sim start (Preview.Start, mode sim)",
      function(NS) NS.Preview.Start({ mode = "sim", scenario = "behind" }) end, true },
    { "the session's own start (Sim.Open without arm)", function(NS) NS.Sim.Open("behind") end, true },
}

for _, path in ipairs(START_PATHS) do
    local name, start, runs = path[1], path[2], path[3]
    test("sim: " .. name .. " shows the step window", function()
        local NS = fresh()
        local session = closed(NS)
        start(NS)
        assertTrue(session:IsPanelShown(), name .. " opened the step window")
        assertEqual(session:IsActive() == true, runs, "a session runs only where the path starts one")
        NS.Preview.Stop()
    end)
end

test("sim: the window's own Start, a typed start after a close and a restart show the step window", function()
    local NS, M = fresh()
    local session = closed(NS)
    NS.RunSimVerb("")
    local f = M[PANEL]
    assertTrue(type(f) == "table" and f.picker ~= nil and f.picker.start ~= nil, "the window's Start")
    f.picker.start:__fire("OnClick")
    assertTrue(session:IsActive(), "the window's Start started the session")
    assertTrue(session:IsPanelShown(), "with the window up")
    NS.RunSimVerb("stop")
    session:HidePanel()
    NS.RunSimVerb("start newbest")
    assertTrue(session:IsPanelShown(), "a start after the player closed the window shows it again")
    session:HidePanel()
    assertTrue(session:Restart())
    assertTrue(session:IsPanelShown(), "a restart shows it again")
    NS.Preview.Stop()
end)

test("sim: the fight plays a sample Combat Sequence as it goes, and its end leaves the real ring alone", function()
    local NS, M = fresh()
    local CL = NS.CombatLog
    local seq0 = CL.Seq()
    NS.SetByPath("sequence.drawer.shown", true)
    sim(NS, "newbest")
    assertTrue(CL.SampleActive(), "the sample sequence is up from the pull")
    play(M, 2)
    local early = CL.Seq()
    assertTrue(early > 0, "the first casts are lines")
    play(M, 8)
    assertTrue(CL.Seq() > early, "lines keep coming as the fight plays")
    local ui = NS.HudLog.__ui()
    local n = 0
    for _, r in ipairs(ui.table:Rows()) do if r:IsShown() then n = n + 1 end end
    assertTrue(n > 0, "the drawer draws them")
    play(M, NS.Sim.LENGTH - 10 + NS.Sim.SETTLE + NS.Sim.RESULT_HOLD + 1)
    local record = NS.ResultsSource.Get("sim-newbest")
    assertTrue(record ~= nil and CL.Of(record) ~= nil, "the saved sim fight carries its sequence for Results")
    NS.Preview.Stop()
    assertFalse(CL.SampleActive())
    assertEqual(CL.Seq(), seq0, "the real ring is as it was")
    assertEqual(CL.__ringCount(), 0, "no sample line reached it")
end)

-- ── a sim under a fold (test-sim 2026-12-14 TS-5; standalone-windows, *The minimize mark*) ───────
-- Folding is the player's act during any scenario, never a step (docs/slash-dispatch.md). The fight
-- plays on under a folded DPS HUD and a folded Combat Sequence (the HUD's docked drawer, then the
-- detached window): nothing repaints while folded, and expanding catches up with every sample line and
-- the card the fight reached, the same as a run never folded.
-- red under: a fold that dropped the sample seam's lines, or a body left on the live view.

--- `newbest` played to its fight-over card with the Combat Sequence at `home`, folded at Combat starts
--- when `fold`; answers NS and the Combat Sequence's shown count after expanding.
local function cardRun(home, fold)
    local NS, M = fresh()
    NS.SetByPath("sequence.home", home)
    NS.SetByPath("sequence.drawer.shown", true)
    NS.Hud.Show()
    sim(NS, "newbest")
    local detached = home == "detached"
    if fold then
        assertTrue(NS.Hud.SetFolded(true), home .. ": the HUD folds mid-sim")
        if detached then assertTrue(NS.LogWindow.SetFolded(true), "the detached window folds mid-sim") end
    end
    play(M, NS.Sim.LENGTH + NS.Sim.SETTLE + 0.5)
    assertEqual(NS.Hud.State(), "over", home .. ": the fight reached its card")
    assertEqual(NS.Preview.Mode(), "sim", home .. ": the sim plays on")
    if fold then
        assertFalse(NS.Hud.__ui().content:IsShown(), home .. ": the HUD's body stays folded away")
        if detached then
            assertFalse(NS.LogWindow.Ticking(), "the folded window's repaint stopped")
            assertFalse(NS.LogWindow.__ui().content:IsShown(), "its body hidden")
        else
            assertFalse(NS.HudLog.__ui().frame:IsShown(), "the drawer hidden with the HUD's body")
            assertFalse(NS.HudLog.Ticking(), "its repaint stopped")
        end
        NS.Hud.SetFolded(false)
        if detached then NS.LogWindow.SetFolded(false) end
    end
    play(M, 0.5)
    assertEqual(NS.Hud.State(), "over", home .. ": expanded, the body is the over card")
    assertTrue(NS.Hud.__ui().content:IsShown(), home .. ": the body back")
    assertTrue(NS.Hud.Chips()[1]:find("New best", 1, true) == 1, home .. ": the card's New best chip")
    local count = detached and NS.LogWindow.__ui().footLeft:GetText() or NS.HudLog.__ui().count:GetText()
    NS.Preview.Stop()
    return count
end

test("sim: a fight played under a folded HUD and Combat Sequence window catches up on expand", function()
    for _, home in ipairs({ "docked", "detached" }) do
        local plain = cardRun(home, false)
        assertTrue(tostring(plain):match("^%d+") ~= nil and tonumber(plain:match("^%d+")) > 0,
            home .. ": the unfolded run draws its lines: " .. tostring(plain))
        assertEqual(cardRun(home, true), plain, home .. ": expanded, every line the fight played is drawn")
    end
end)

-- ── the step window's show and hide repaint the settings (LIB-ABT-13, Sim minor 7) ─────────────────
-- Master controls' Sim mode box reads "window shown or running", so every change of the window's own
-- shown flag repaints an open settings page once: the bare verb's idle show, HidePanel, the close mark.

--- Count NS.Helpers.RefreshScalars calls from here on.
local function countRepaints(NS)
    local n = { 0 }
    local real = NS.Helpers.RefreshScalars
    NS.Helpers.RefreshScalars = function(...) n[1] = n[1] + 1; return real(...) end
    return n
end

test("sim: the idle window's show and hide each repaint the settings once", function()
    local NS = fresh()
    local session = closed(NS)
    local n = countRepaints(NS)
    NS.RunSimVerb("")
    assertTrue(session:IsPanelShown(), "the bare verb shows the idle window")
    assertEqual(n[1], 1, "one repaint for the show")
    session:ShowPanel()
    assertEqual(n[1], 1, "a show of a shown window repaints nothing")
    session:HidePanel()
    assertFalse(session:IsPanelShown())
    assertEqual(n[1], 2, "one repaint for the hide")
    session:HidePanel()
    assertEqual(n[1], 2, "a hide of a hidden window repaints nothing")
end)

-- red under: the ShowPanel/HidePanel wrappers and the frame hooked by its global name
test("sim: the window's shown edge comes from the descriptor's panel.onShown, not a wrapped ShowPanel", function()
    local NS, M = fresh()
    local session = closed(NS)
    for _, member in ipairs({ "ShowPanel", "HidePanel" }) do
        local src = debug.getinfo(session[member], "S").source
        assertTrue(src:find("libs/LibKa0s/", 1, true) ~= nil, member .. " is wrapped by the host: " .. src)
    end
    local f = io.open(T.root .. "/modules/Sim.lua", "rb")
    local text = f:read("*a"); f:close()
    assertTrue(not text:find("HookScript", 1, true), "modules/Sim.lua still hooks the step window")
    assertTrue(not text:find(PANEL, 1, true), "modules/Sim.lua still finds the window by its global name")
    -- The close mark hides the frame directly, never through HidePanel; the edge still repaints, once.
    NS.RunSimVerb("")
    local n = countRepaints(NS)
    local frame = M[PANEL]
    assertTrue(type(frame) == "table" and frame.closeButton ~= nil, "the window's close mark")
    frame.closeButton:__fire("OnClick")
    frame:__fire("OnHide")   -- the client fires OnHide from inside the frame's own Hide; the mock does not
    assertFalse(session:IsPanelShown(), "the close mark hid the window")
    assertEqual(n[1], 1, "one repaint for the close mark")
end)

-- ── the refusals (test-sim 2026-12-09 TS-3; preview-mode, *The in-game simulator*, MUST refuse to
-- start; LibKa0s-Sim-1.0's host contract H5) ──────────────────────────────────────────────────────
-- Beside the preview's own (combat, a fight being read, a real race), the sim refuses while test mode
-- is on, in an instance and in a group, each through NS.Compat read at call time; and test mode
-- refuses while a sim session runs. Each refusal prints its one line and leaves nothing on.
-- red under: Preview.Refusal alone as the sim's refusal (test mode switched to the sim in place).

local function printedLine(M, line)
    for _, l in ipairs(M.__printed()) do
        if l:find(line, 1, true) then return true end
    end
    return false
end

local SIM_STARTS = {
    { "the verb", function(NS) return NS.RunSimVerb("start newbest") end },
    { "the bare scenario word", function(NS) return NS.RunSimVerb("behind") end },
    { "the preview's sim start", function(NS) return NS.Preview.Start({ mode = "sim", scenario = "behind" }) end },
}

test("sim: refused in test mode, in an instance and in a group; test mode refused during a sim", function()
    local NS, M = fresh()
    -- Test mode on: every start route refuses, and test mode stays as it was.
    assertTrue(NS.Preview.Start())
    for _, s in ipairs(SIM_STARTS) do
        M.__resetPrinted()
        assertFalse(s[2](NS) == true, s[1] .. " refused in test mode")
        assertTrue(printedLine(M, "Sim mode is not available in test mode."), s[1] .. ": its line")
        assertEqual(NS.Preview.Mode(), "test", s[1] .. ": test mode stays")
        assertFalse(NS.Sim.session:IsActive(), s[1] .. ": no session runs")
    end
    NS.Preview.Stop()
    -- In an instance, then in a group.
    for _, case in ipairs({ { "inInstance", "Sim mode is not available in an instance." },
                            { "inGroup", "Sim mode is not available in a group." } }) do
        M.__context[case[1]] = true
        if case[1] == "inInstance" then M.__context.instanceType = "party" end
        for _, s in ipairs(SIM_STARTS) do
            M.__resetPrinted()
            assertFalse(s[2](NS) == true, s[1] .. " refused (" .. case[1] .. ")")
            assertTrue(printedLine(M, case[2]), s[1] .. ": " .. case[2])
            assertFalse(NS.Preview.IsActive(), s[1] .. ": nothing on")
            assertFalse(NS.Sim.session:IsActive(), s[1] .. ": no session runs")
        end
        M.__context[case[1]] = false
        M.__context.instanceType = "none"
    end
    -- A sim running: test mode refuses, from its switch, and the sim plays on.
    sim(NS, "newbest")
    M.__resetPrinted()
    NS.ToggleTestMode()
    assertTrue(printedLine(M, "Test mode is not available while a sim runs."), "test mode's line")
    assertEqual(NS.Preview.Mode(), "sim", "the sim plays on")
    assertFalse(NS.IsTestMode(), "the Test mode row reads off")
    assertFalse(NS.Preview.Start({ mode = "test" }), "the preview's test start refuses too")
    NS.Preview.Stop()
    assertTrue(NS.Preview.Start(), "free again once the sim stops")
    NS.Preview.Stop()
end)

-- ── the seam's reach (test-sim 2026-12-09 TS-5; preview-mode, *The in-game simulator*, the seam's
-- assertion; LibKa0s-Sim-1.0's host contract H2) ─────────────────────────────────────────────────
-- core/SimSetup.lua declares every NS.Compat function pure when it builds the seam, so a member added
-- to NS.Compat after it (a later file's) is neither wrapped nor declared, and the sim would reach the
-- live client through it. After the whole addon loads with the library, the list is empty.
-- red under: a Compat member added after core/SimSetup.lua (planted below, then removed).

test("sim: the seam wraps every Compat member: Unwrapped() is empty after load", function()
    local NS = fresh()
    assertTrue(NS.SimLib ~= nil, "the library is present")
    assertEqual(table.concat(NS.SimSeam.Unwrapped(), ", "), "", "every Compat member is wrapped or pure")
    NS.Compat.PlantedAfterSetup = function() return true end
    assertEqual(table.concat(NS.SimSeam.Unwrapped(), ", "), "PlantedAfterSetup", "a late member is caught")
    NS.Compat.PlantedAfterSetup = nil
    assertEqual(#NS.SimSeam.Unwrapped(), 0, "and the list is empty again")
end)

-- ── nothing written, byte for byte (test-sim 2026-12-09 TS-11; the Sim document's H4) ─────────────
-- A whole scenario, from its start to the Results window and its stop, leaves the saved variables
-- exactly as they were: the whole of CombatTrailDB serialized with its keys sorted, before and after.
-- red under: any write a sim makes (a fight, a note, a view, a best, a stored setting).

local function serialize(v, out)
    out = out or {}
    local t = type(v)
    if t ~= "table" then
        out[#out + 1] = t == "string" and ("%q"):format(v) or tostring(v)
        return out
    end
    local keys = {}
    for k in pairs(v) do keys[#keys + 1] = k end
    table.sort(keys, function(a, b) return tostring(a) < tostring(b) end)
    out[#out + 1] = "{"
    for _, k in ipairs(keys) do
        out[#out + 1] = tostring(k) .. "="
        serialize(v[k], out)
        out[#out + 1] = ","
    end
    out[#out + 1] = "}"
    return out
end

local function savedBytes()
    return table.concat(serialize(_G.CombatTrailDB))
end

test("sim: a whole newbest session leaves CombatTrailDB byte for byte as it was", function()
    local NS, M = fresh()
    assertEqual(type(_G.CombatTrailDB), "table", "the saved variables exist")
    assertTrue(rawequal(NS.db.sv, _G.CombatTrailDB), "the table AceDB writes is the one compared")
    local before = savedBytes()
    assertTrue(NS.Sim.Start("newbest"))
    play(M, NS.Sim.STEP_DELAY * 6 + NS.Sim.LENGTH + NS.Sim.SETTLE + NS.Sim.RESULT_HOLD + 2)
    assertEqual(NS.Sim.Diagnose().phase, "results", "the session played to its end")
    NS.RunSimVerb("stop")
    NS.Preview.Stop()
    assertEqual(savedBytes(), before, "nothing the sim did reached the saved variables")
end)

-- The same with the windows folded (test-sim 2026-12-14 TS-7; the Sim document's H4): the fold is a
-- stored profile key the player set, and no step writes or expands it. The Results window step opens
-- a folded window folded, its fold's marker reading SIM (TS-1; FF-3, LibKa0s WidgetsHeader 6).
-- red under: any step that expands a window or writes a fold key.
test("sim: a whole session with the HUD, the Results window and the Combat Sequence folded leaves CombatTrailDB byte for byte, and the Results step opens the window folded", function()
    local NS, M = fresh()
    NS.SetByPath("sequence.home", "detached")
    NS.SetByPath("sequence.drawer.shown", true)
    NS.Hud.Show()
    NS.Results.Show()
    M.__fireTimers()
    assertTrue(NS.Hud.SetFolded(true) and NS.Results.SetFolded(true) and NS.LogWindow.SetFolded(true),
        "the player folds the three windows")
    NS.Results.Hide()
    local before = savedBytes()
    assertTrue(NS.Sim.Start("newbest"))
    play(M, NS.Sim.STEP_DELAY * 6 + NS.Sim.LENGTH + NS.Sim.SETTLE + NS.Sim.RESULT_HOLD + 2)
    assertEqual(NS.Sim.Diagnose().phase, "results", "the session played to its end")
    assertTrue(NS.Results.IsShown(), "the Results window step opened the window")
    assertTrue(NS.Results.IsFolded(), "folded, as the player left it")
    local fold = NS.Results.__ui().fold
    assertTrue(fold:MarkerShown(), "its band marked")
    assertEqual(fold:Marker():GetText(), "SIM", "the fold's marker reads SIM")
    assertEqual(NS.Results.__ui().frame.title:GetText(), "Combat Trail \226\128\148 Results", "the title its own words")
    assertTrue(NS.Hud.IsFolded() and NS.LogWindow.IsFolded(), "the HUD and the Combat Sequence still folded")
    NS.RunSimVerb("stop")
    NS.Preview.Stop()
    for _, key in ipairs({ "hud.window.folded", "results.window.folded", "sequence.window.folded" }) do
        assertEqual(NS.GetSetting(key), true, key .. " still true")
    end
    assertEqual(savedBytes(), before, "nothing the sim did reached the saved variables, the folds included")
end)

-- The stand-down stops a running session with reason "standDown" (test-sim 2026-12-09 TS-12; the Sim
-- document's H6), so the library's own stand-down path runs and a stop listener can tell it from the
-- player's Stop.
-- red under: the stand-down stopping the session as "stop" (Sim.Cancel with no reason).
test("sim: the stand-down stops a running session with reason standDown", function()
    local NS, M = fresh()
    local session = NS.Sim.session
    local reasons = {}
    local real = session.Stop
    session.Stop = function(self, reason, ...)
        reasons[#reasons + 1] = reason
        return real(self, reason, ...)
    end
    assertTrue(NS.Sim.Start("newbest"))
    play(M, 3)
    assertTrue(session:IsActive(), "the session runs")
    reasons = {}
    NS.SetByPath("general.enabled", false)
    assertFalse(session:IsActive(), "the stand-down stopped it")
    assertFalse(NS.Preview.IsActive(), "and the preview with it")
    assertEqual(reasons[1], "standDown", "with the stand-down's own reason")
    NS.SetByPath("general.enabled", true)
    assertFalse(NS.Preview.IsActive(), "the stand-up brings nothing back")
    session.Stop = real
end)
