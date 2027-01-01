-- tests/test_sim_race.lua — the sim's race scenarios (race plan Task E1, R:test-sim#3, #6, #14):
-- DPS Race's sim race cases (@f8078c7 tests/test_sim.lua, test_sample_parity.lua, test_countdown.lua)
-- on Combat Trail's sim (modules/SimRace.lua through modules/Sim.lua). A made-up race arms on the Race
-- window, starts its clock on the first hit, counts down on the real call-out, buzzes, reads after the
-- quiet and holds its card, the HUD's over card and the result line, then opens the Results window on
-- it; nothing reaches the bus or the store and NS.Race never moves. The gate holds each step; Race mode
-- off refuses the eight; WoW Forever has none of them (its last case).

local T = _G.CT_TEST
local test, assertEqual, assertTrue, assertFalse, assertNil =
    T.test, T.assertEqual, T.assertTrue, T.assertFalse, T.assertNil
local F = dofile(T.root .. "/tests/race_fixture.lua")(T)
local installPaint = dofile(T.root .. "/tests/_kit/mock_paint.lua")

local function forever() return T.NS.Compat.IsForever() end

local function fresh()
    local S = F.fresh({ mutate = function(m) installPaint(m) end })
    assert(S.NS.SetByPath("race.autoShow", false))
    S.NS.RaceWindow.HideAwayFromDummy()
    S.M.__now = 1000
    return S
end

local function prints(S)
    local lines = {}
    S.NS.Print = function(line) lines[#lines + 1] = line end
    return lines
end

local function has(list, want)
    for _, s in ipairs(list) do
        if type(s) == "string" and s:find(want, 1, true) then return true end
    end
    return false
end

local function current(S)
    local ui = S.NS.RaceWindow.__ui()
    return S.NS.RaceWindow.IsShown() and ui and ui.current or nil
end

-- Every fight and race message the bus carries meanwhile: a sim sends none.
local function listen(NS)
    local heard = { n = 0 }
    local bus = NS.NewBusTarget()
    for _, name in ipairs({ "FIGHT_STARTED", "FIGHT_TICK", "FIGHT_ENDED", "FIGHT_SAVED", "FIGHT_SKIPPED",
                            "RACE_STATE_CHANGED", "RACE_ARMED", "RACE_STARTED", "RACE_BUZZER", "RACE_RESULT",
                            "RACE_CANCELED" }) do
        bus:RegisterMessage(NS.MSG[name], function() heard.n = heard.n + 1 end)
    end
    return heard
end

-- Start race scenario `key`, parked armed, and release it (the stepper's Race starts). Answers the
-- combat entry's GetTime().
local function sim(S, key)
    assertTrue(S.NS.Preview.Start({ mode = "sim", scenario = key }), key .. " started")
    assertEqual(S.NS.Sim.Diagnose().phase, "parked", "parked until a step plays")
    assertEqual(current(S), "armed", "the Race window's armed body")
    assertTrue(S.NS.Sim.Unpark())
    return S.M.__now
end

-- One client frame: every armed OnUpdate runs (the race call-out's frame clock, modules/Countdown.lua).
local function frame(S)
    for _, h in ipairs(S.M.__timers()) do
        if type(h) == "table" and h.__scripts and h.__scripts.OnUpdate then h:__fire("OnUpdate", 0) end
    end
end

-- Play the race clock (seconds past the first hit) to `rc`, a beat and a frame at a time.
local function playTo(S, t0, rc)
    local stop = t0 + S.NS.MockFights.FIRST_HIT + rc
    while S.M.__now < stop - 1e-9 do
        S.M.__now = math.min(stop, S.M.__now + S.NS.SimRace.TICK)
        S.M.__fireTimers()
        frame(S)
    end
end

local function untouched(S)
    assertEqual(next(S.NS.db.global.fights or {}), nil, "a sim race reached the store")
    assertEqual(next(S.NS.db.global.pendingRaces or {}), nil, "a sim race reached the pending slots")
    assertEqual(S.NS.Race.State(), "idle", "the real race moved")
end

test("sim race: race-newbest arms, races on its clock, buzzes, reads after the quiet; nothing on the bus", function()
    if forever() then return end
    local S = fresh()
    local NS = S.NS
    local heard = listen(NS)
    local lines = prints(S)
    local t0 = sim(S, "race-newbest")
    assertTrue(has(lines, "Armed: 0:30 on "), "the armed line, through the real Share")
    playTo(S, t0, 5)
    assertEqual(current(S), "running", "the first hit starts the race clock")
    local v = NS.RaceWindow.View()
    assertTrue(math.abs(v.elapsed - 5) < 0.11, "the race clock: " .. tostring(v.elapsed))
    assertTrue(v.checkpoints ~= nil and v.bestView.record ~= nil, "its race board's best, from the sample history")
    assertEqual(NS.Hud.State(), "live", "the HUD's live view")
    assertTrue(NS.Hud.View().fight.race ~= nil)
    assertTrue(#NS.LaneRender.__icons("player") > 0, "the lanes play")
    -- The one endsAt (callout plan row C3): the beat and the call-out read the sample's, the real race has none.
    assertTrue(NS.RaceSample.EndsAt() ~= nil, "the live sample has an endsAt")
    assertEqual(NS.RaceClock.EndsAt(), NS.RaceSample.EndsAt(), "the race beat follows the sample's endsAt")
    assertNil(NS.Race.EndsAt(), "the real race, idle, has none")
    playTo(S, t0, 25.5)
    assertEqual(NS.Countdown.Shown(), 5, "the real call-out counts the sim's race down")
    playTo(S, t0, 30.2)
    assertEqual(NS.RaceWindow.View().key, "stop", "the buzzer: Stop!")
    assertNil(NS.Countdown.Shown(), "the buzzer clears the countdown")
    local MR, SR = NS.MockRaces, NS.SimRace
    local readAt = MR.LENGTH + math.max(3.1, 4.2) + NS.RaceScoring.QUIET_BEFORE_READ
    playTo(S, t0, readAt - 0.3)
    assertTrue(NS.RaceWindow.View().key ~= "result", "no read before the quiet")
    playTo(S, t0, readAt + 0.1)
    assertEqual(current(S), "result", "the result card")
    v = NS.RaceWindow.View()
    assertTrue(v.isNew == true and v.delta > 0, "a new best over the sample history's")
    local record = NS.ResultsSource.Get("sim-race-newbest")
    assertTrue(record ~= nil and record.race.status == "complete", "the race joins the sample history")
    assertEqual(NS.Hud.State(), "over", "the HUD's over card")
    assertTrue(has(lines, "new best"), "the result line, through the real Share")
    assertEqual(NS.BestToast.Diagnose().key, "sim-race-newbest", "the new-best toast")
    assertFalse(NS.Results.IsShown(), "the card holds first")
    playTo(S, t0, readAt + SR.RESULT_HOLD + 0.3)
    assertTrue(NS.Results.IsShown(), "then the Results window opens")
    assertEqual(NS.Results.Selected(), "sim-race-newbest", "on the race")
    assertEqual(NS.Sim.Diagnose().phase, "results")
    assertEqual(NS.Sim.Diagnose().ticking, false, "the beat stops")
    assertEqual(heard.n, 0, "no fight or race message on the bus")
    untouched(S)
    NS.Preview.Stop()
    assertFalse(NS.RaceSample.On())
    assertFalse(NS.RaceWindow.IsShown(), "the window the sim opened closes")
end)

test("sim race: the running body's Current and Checkpoints come from the sample's plan, never the meter", function()
    if forever() then return end
    local S = fresh()
    local NS = S.NS
    local reads = 0
    local read = NS.Meter.ReadLive
    NS.Meter.ReadLive = function(...) reads = reads + 1; return read(...) end
    local t0 = sim(S, "race-newbest")
    playTo(S, t0, 5)
    assertEqual(current(S), "running")
    local DASH = "\226\128\148"
    local v = NS.RaceWindow.View()
    assertTrue(v.hasYou, "the HUD's sample read")
    local w = NS.RaceWindow.__ui().body.running.w
    local early = w.now.you:GetText()
    assertTrue(early ~= DASH and early ~= "", "a plausible figure: " .. tostring(early))
    assertEqual(w.now.youLabel:GetText(), "Current")
    assertEqual(w.now.pace.behind:GetValue(), v.you, "Best by now's mini bar: the sample's reading")
    assertEqual(w.cps.cells[1].you:GetText(), DASH, "0:07.5 not reached")
    assertFalse(w.cps.cells[1].pace.bar:IsShown(), "and no bar yet")
    playTo(S, t0, 8)
    local kept = w.cps.cells[1].you:GetText()
    assertTrue(kept ~= DASH, "captured at its crossing")
    assertTrue(w.cps.cells[1].pace.bar:IsShown(), "its mini bar with it")
    playTo(S, t0, 13)
    assertEqual(w.cps.cells[1].you:GetText(), kept, "held")
    assertTrue(w.now.you:GetText() ~= kept, "Current moves on with the plan")
    assertEqual(w.cps.cells[2].you:GetText(), DASH)
    assertEqual(reads, 0, "no meter read for a sample")
    NS.Preview.Stop()
end)

test("sim race: race-behind reads behind the best on its board: no new best, no toast", function()
    if forever() then return end
    local S = fresh()
    local NS = S.NS
    local lines = prints(S)
    local t0 = sim(S, "race-behind")
    playTo(S, t0, 45)
    assertEqual(current(S), "result", "the result card")
    local v = NS.RaceWindow.View()
    assertTrue(v.isNew == false, "not a new best")
    assertTrue(type(v.delta) == "number" and math.abs(v.delta - (0.93 - 1) * 100) < 0.5,
        "its factor behind the best: " .. tostring(v.delta))
    assertTrue(has(lines, "% vs best"), "the result line says how far behind")
    assertNil(NS.BestToast.Diagnose().key, "no new-best toast")
    untouched(S)
    NS.Preview.Stop()
end)

test("sim race: incomplete and died end before the buzzer, with no buzzer, and read out of combat", function()
    if forever() then return end
    for _, key in ipairs({ "race-incomplete", "race-died" }) do
        local S = fresh()
        local NS = S.NS
        local buzzed = 0
        local real = NS.Countdown.Buzzer
        NS.Countdown.Buzzer = function(...) buzzed = buzzed + 1 return real(...) end
        local t0 = sim(S, key)
        local endAt = key == "race-died" and 6 or 9
        playTo(S, t0, endAt + 0.2)
        local v = NS.RaceWindow.View()
        assertEqual(v.key, "waiting", key .. ": combat ended, waiting for the read")
        assertTrue(v.endedEarly, key .. ": before the buzzer")
        playTo(S, t0, endAt + NS.RaceScoring.QUIET_BEFORE_READ + 0.2)
        assertEqual(current(S), "result", key .. ": the card")
        local record = NS.ResultsSource.Get("sim-" .. key)
        assertEqual(record.race.status, "incomplete", key)
        assertEqual(record.race.endedAt, endAt, key)
        assertEqual(record.race.flags.died == true, key == "race-died", key .. ": died")
        assertNil(NS.RaceWindow.View().isNew, key .. ": no delta for an incomplete race")
        assertEqual(buzzed, 0, key .. ": no buzzer")
        untouched(S)
        NS.Preview.Stop()
    end
end)


-- race-died says "you die", so its Combat Sequence ends with the player's death (test-sim 2026-12-09
-- TS-7): a DIES line at the early end, fed through the sample seam like every other sample line, and no
-- cast of the player's after it. race-incomplete ends in no death.
-- red under: no DIES line (the scenario's death never reaches the sequence).
test("sim race: race-died's sequence ends with the player's death", function()
    if forever() then return end
    for _, key in ipairs({ "race-died", "race-incomplete" }) do
        local S = fresh()
        local NS = S.NS
        local CL = NS.CombatLog
        local K, U = CL.KIND, CL.UNIT
        local t0 = sim(S, key)
        playTo(S, t0, 12)
        local deaths, castAfter = 0, false
        for n = CL.First(), CL.Seq() do
            local e = CL.Line(n)
            if e and e.k == K.DIES then
                deaths = deaths + 1
                assertEqual(e.u, U.player, key .. ": the player's death")
            elseif e and deaths > 0 and e.k == K.CAST and e.u == U.player then
                castAfter = true
            end
        end
        assertEqual(deaths, key == "race-died" and 1 or 0, key .. ": its deaths")
        assertFalse(castAfter, key .. ": no cast of the player's after the death")
        NS.Preview.Stop()
        assertFalse(CL.SampleActive(), key .. ": the stop drops the sample")
    end
end)

-- A whole race-newbest session leaves the saved variables byte for byte as they were (test-sim
-- 2026-12-09 TS-11; the Sim document's H4): the whole of CombatTrailDB, keys sorted, before and after.
-- red under: any write a sim race makes (a race, a pending slot, a best, a stored setting).
local function bytes(v, out)
    out = out or {}
    if type(v) ~= "table" then
        out[#out + 1] = type(v) == "string" and ("%q"):format(v) or tostring(v)
        return out
    end
    local keys = {}
    for k in pairs(v) do keys[#keys + 1] = k end
    table.sort(keys, function(a, b) return tostring(a) < tostring(b) end)
    out[#out + 1] = "{"
    for _, k in ipairs(keys) do
        out[#out + 1] = tostring(k) .. "="
        bytes(v[k], out)
        out[#out + 1] = ","
    end
    out[#out + 1] = "}"
    return out
end

test("sim race: a whole race-newbest session leaves CombatTrailDB byte for byte as it was", function()
    if forever() then return end
    local S = fresh()
    local NS = S.NS
    assertTrue(rawequal(NS.db.sv, _G.CombatTrailDB), "the table AceDB writes is the one compared")
    local before = table.concat(bytes(_G.CombatTrailDB))
    local t0 = sim(S, "race-newbest")
    playTo(S, t0, NS.MockRaces.LENGTH + 30)
    assertEqual(current(S), "result", "the race played to its card")
    NS.Preview.Stop()
    assertEqual(table.concat(bytes(_G.CombatTrailDB)), before, "nothing the sim race did reached the saved variables")
end)
test("sim race: race-flagged's late cast flags the card; race-shared has no pace", function()
    if forever() then return end
    local S = fresh()
    local NS = S.NS
    local t0 = sim(S, "race-flagged")
    playTo(S, t0, 40)
    local record = NS.ResultsSource.Get("sim-race-flagged")
    assertEqual(record.race.flags.lateCasts[1].t, 1.4, "the late cast, past the buzzer")
    assertTrue(NS.RaceRecord.Flagged(record), "flagged")
    local want = NS.MockFights.FIRST_HIT + NS.MockRaces.LENGTH + 1.4
    local found = false
    for _, c in ipairs(NS.CastCodec.Decode(record.casts)) do
        if math.abs(c.t - want) < 0.01 then found = true end
    end
    assertTrue(found, "in the race's own cast list")
    NS.Preview.Stop()
    t0 = sim(S, "race-shared")
    playTo(S, t0, 5)
    local v = NS.RaceWindow.View()
    assertNil(v.pace, "no pace bar on the Race window: the DPS HUD's alone")
    assertEqual(v.chips[2] and v.chips[2].text, "Shared session", "the shared session's chip stays")
    assertNil(NS.Hud.View().pace, "nor on the HUD")
    NS.Preview.Stop()
end)

test("sim race: race-sticky's wait says combat holds on, the hint shows after its delay", function()
    if forever() then return end
    local S = fresh()
    local NS = S.NS
    local t0 = sim(S, "race-sticky")
    local delay = NS.GetSetting("race.hintDelay")
    NS.SimRace.Play("raceEnd")
    playTo(S, t0, 30 + delay + 0.5)
    local v = NS.RaceWindow.View()
    assertEqual(v.key, "waiting", "the tail went quiet; combat holds on")
    assertTrue(v.hint ~= nil, "the hint shows past its delay")
    local open, line = NS.Sim.Gate()
    assertFalse(open)
    assertEqual(line, "Waiting for the result (combat holds on).")
    playTo(S, t0, 30 + delay + NS.SimRace.STICKY_EXTRA + 0.2)
    open, line = NS.Sim.Gate()
    assertFalse(open)
    assertEqual(line, "Waiting for the result.", "combat ended; the quiet runs")
    playTo(S, t0, 30 + delay + NS.SimRace.STICKY_EXTRA + NS.RaceScoring.QUIET_BEFORE_READ + 0.2)
    assertEqual(current(S), "result")
    NS.Preview.Stop()
end)

test("sim race: the gate holds the race, the read, then the card; Stop Now reads at the combat end", function()
    if forever() then return end
    local S = fresh()
    local NS = S.NS
    local t0 = sim(S, "race-newbest")
    NS.SimRace.Play("raceRun")
    playTo(S, t0, 5)
    local open, line = NS.Sim.Gate()
    assertFalse(open)
    assertEqual(line, "The race is still running.")
    NS.SimRace.Play("raceEnd")
    playTo(S, t0, 31)
    open, line = NS.Sim.Gate()
    assertFalse(open)
    assertEqual(line, "Waiting for the result.")
    assertTrue(NS.RaceWindow.Act.stopNow(), "Stop Now acts on the sample")
    assertEqual(NS.Race.State(), "idle", "never on a real race")
    playTo(S, t0, 30 + 4.2 + 0.2)
    assertEqual(current(S), "result", "Stop Now skips the quiet once combat is over")
    NS.SimRace.Play("raceCard")
    open, line = NS.Sim.Gate()
    assertFalse(open)
    assertEqual(line, "The result card holds.")
    playTo(S, t0, 30 + 4.2 + NS.SimRace.RESULT_HOLD + 0.4)
    assertTrue((NS.Sim.Gate()), "the hold is over")
    NS.Preview.Stop()
end)

test("sim race: the eight follow the fight scenarios; Race mode off refuses them", function()
    if forever() then return end
    local S = fresh()
    local NS = S.NS
    local names = table.concat(NS.Sim.Names(), ",")
    for _, key in ipairs({ "race-newbest", "race-behind", "race-first", "race-incomplete", "race-died",
                           "race-flagged", "race-shared", "race-sticky" }) do
        assertTrue(NS.Sim.IsScenario(key), key)
    end
    assertTrue(names:find("lost,race-newbest", 1, true) ~= nil, "after the fight scenarios: " .. names)
    -- race-first fights a board with no history: nothing to beat.
    local t0 = sim(S, "race-first")
    playTo(S, t0, 40)
    assertEqual(current(S), "result")
    local v = NS.RaceWindow.View()
    assertTrue(v.isNew == true and v.delta == nil, "a first race is a best with nothing to beat")
    NS.Preview.Stop()
    local lines = prints(S)
    assert(NS.SetByPath("race.enabled", false))
    assertFalse(NS.Sim.Start("race-newbest"))
    assertTrue(has(lines, "Race mode is off"), "one line")
    assertFalse(NS.Preview.IsActive())
    assertTrue(NS.Sim.Start("newbest"), "the fight scenarios still play")
    NS.Preview.Stop()
end)

-- A fresh instance whose sim window (LibKa0s-Sim-1.0's step panel, `CombatTrailSimPanel`, which the
-- library publishes no handle for) is a global, as in the client, and records its points: the kit's
-- base frame keeps none (its SetPoint stores nothing and its GetPoint answers the frame).
local PANEL = "CombatTrailSimPanel"
local function named()
    local S = F.fresh({ mutate = function(m)
        installPaint(m)
        local create = m.CreateFrame
        m.CreateFrame = function(kind, name, ...)
            local f = create(kind, name, ...)
            if name ~= PANEL or type(f) ~= "table" then return f end
            local points = {}
            rawset(f, "SetPoint", function(_, ...) points[#points + 1] = { ... } end)
            rawset(f, "ClearAllPoints", function() points = {} end)
            rawset(f, "GetPoint", function(_, i) return unpack(points[i or 1] or {}) end)
            m[name] = f
            return f
        end
    end })
    assert(S.NS.SetByPath("race.autoShow", false))
    S.NS.RaceWindow.HideAwayFromDummy()
    S.M.__now = 1000
    return S
end

-- The sim window's first point: what it stands on, while shown.
local function panelDock(S)
    local f = S.M[PANEL]
    if type(f) ~= "table" or not S.NS.Sim.session:IsPanelShown() then return nil end
    local point, rel, relPoint = f:GetPoint(1)
    return point, rel, relPoint
end

test("sim race: the sim window docks right of the HUD in a fight scenario (characterization)", function()
    if forever() then return end
    local S = named()
    local NS = S.NS
    assertTrue(NS.Sim.Open("newbest"), "the session starts, its panel shown")
    assertFalse(NS.RaceWindow.Visible(), "no Race window in a fight scenario")
    local point, rel, relPoint = panelDock(S)
    assertEqual(point, "TOPLEFT")
    assertTrue(rel ~= nil and rel == NS.Hud.Frame(), "on the DPS HUD")
    assertEqual(relPoint, "TOPRIGHT")
    NS.Preview.Stop()
end)

test("sim race: with the Race window up the sim window docks beside it, then back beside the HUD", function()
    if forever() then return end
    local S = named()
    local NS = S.NS
    assertTrue(NS.Sim.Open("race-newbest"), "the session starts, its panel shown")
    assertTrue(NS.RaceWindow.Visible(), "the race scenario shows the Race window")
    local rw = NS.RaceWindow.Frame()
    assertTrue(rw ~= nil and rw == NS.RaceWindow.__ui().frame, "the accessor answers the built frame")
    local point, rel, relPoint = panelDock(S)
    assertEqual(point, "TOPLEFT")
    assertTrue(rel == rw, "right of the Race window, not over it")
    assertEqual(relPoint, "TOPRIGHT")
    -- The Race window goes away mid-sim: the shown panel goes back beside the HUD.
    NS.RaceWindow.Hide(true)
    assertFalse(NS.RaceWindow.Visible())
    point, rel = panelDock(S)
    assertEqual(point, "TOPLEFT")
    assertTrue(rel ~= nil and rel == NS.Hud.Frame(), "back on the DPS HUD")
    -- It comes back: beside it again.
    NS.RaceWindow.ShowSample()
    assertTrue(NS.RaceWindow.Visible())
    point, rel = panelDock(S)
    assertEqual(point, "TOPLEFT")
    assertTrue(rel == rw, "beside the Race window again")
    NS.Preview.Stop()
end)

-- Attached on another side the panel docks beside whichever frame reaches further right, never on the HUD.
local function sideCase(side, rwRight, hudRight)
    local S = named()
    local NS = S.NS
    assertTrue(NS.SetByPath("raceWindow.side", side))
    assertTrue(NS.Sim.Open("race-newbest"), "the session starts, its panel shown")
    assertTrue(NS.RaceWindow.Visible(), "the race scenario shows the Race window")
    local rw, hud = NS.RaceWindow.Frame(), NS.Hud.Frame()
    if rwRight then rawset(rw, "GetRight", function() return rwRight end) end
    if hudRight then rawset(hud, "GetRight", function() return hudRight end) end
    NS.Sim.Redock()
    local point, rel, relPoint = panelDock(S)
    NS.Preview.Stop()
    return point, rel, relPoint, rw, hud
end

test("sim race: attached LEFT the Race window is left of the HUD, so the sim window docks beside the HUD", function()
    if forever() then return end
    local point, rel, relPoint, _, hud = sideCase("LEFT")
    assertEqual(point, "TOPLEFT")
    assertTrue(rel ~= nil and rel == hud, "right of the DPS HUD, not over it")
    assertEqual(relPoint, "TOPRIGHT")
end)

test("sim race: attached TOP or BOTTOM the sim window docks beside the frame reaching further right", function()
    if forever() then return end
    local _, rel, _, rw = sideCase("TOP", 900, 700)
    assertTrue(rel ~= nil and rel == rw, "a Race window wider than the HUD: beside it")
    local _, rel2, _, _, hud = sideCase("TOP", 600, 700)
    assertTrue(rel2 ~= nil and rel2 == hud, "a Race window narrower than the HUD: beside the HUD")
    local _, rel3, _, _, hud3 = sideCase("BOTTOM")
    assertTrue(rel3 ~= nil and rel3 == hud3, "edges not known yet: beside the HUD it stands on")
end)

test("sim race: the Race window's show and hide never show a hidden sim window, nor move a dragged one", function()
    if forever() then return end
    local S = named()
    local NS = S.NS
    assertTrue(NS.Sim.Open("race-newbest"))
    local session = NS.Sim.session
    session:HidePanel()
    NS.RaceWindow.Hide(true)
    NS.RaceWindow.ShowSample()
    assertFalse(session:IsPanelShown(), "a hidden sim window stays hidden")
    session:ShowPanel()
    local f = S.M[PANEL]
    f:ClearAllPoints()
    f:SetPoint("CENTER", S.M.UIParent, "CENTER", 40, 25)
    f:__fire("OnDragStop")
    NS.RaceWindow.Hide(true)
    local point, rel, _, x, y = f:GetPoint(1)
    assertEqual(point, "CENTER", "the dragged point holds")
    assertTrue(rel == S.M.UIParent)
    assertEqual(x, 40)
    assertEqual(y, 25)
    session:ResetPanelPosition()
    NS.Preview.Stop()
end)

-- ── the Race window's fold under a race scenario (test-sim 2026-12-14 TS-6; standalone-windows, *The
-- minimize mark*, ruling D2 and D4) ───────────────────────────────────────────────────────────────
-- Attached, the Race window folds with the HUD; detached, with its own mark. Either way the race plays
-- on under the fold to its read, the band carries the sim's tag, and expanding shows the result card.
-- red under: a race beat that stops while folded, or the attached window ignoring the HUD's fold in a
-- sample race.
test("sim race: race-newbest plays to its result card under a folded HUD with the Race window attached, and under a folded detached Race window", function()
    if forever() then return end
    for _, detached in ipairs({ false, true }) do
        local what = detached and "detached" or "attached"
        local S = fresh()
        local NS, RW = S.NS, S.NS.RaceWindow
        local t0 = sim(S, "race-newbest")
        local ui = RW.__ui()
        if detached then
            RW.Detach()
            assertTrue(RW.SetFolded(true), "detached: its own mark folds it")
        else
            assertTrue(RW.IsAttached(), "attached by default")
            assertTrue(NS.Hud.SetFolded(true), "attached: the HUD folds")
        end
        assertTrue(RW.IsFolded(), what .. ": folded")
        assertFalse(ui.content:IsShown(), what .. ": its body hidden")
        assertTrue(ui.fold:MarkerShown(), what .. ": the band carries the fold's marker")
        assertEqual(ui.fold:Marker():GetText(), "SIM", what .. ": the sim's word (FF-3)")
        assertEqual(ui.frame.title:GetText(), "Combat Trail \194\183 Race", what .. ": the title its own words")
        local readAt = NS.MockRaces.LENGTH + math.max(3.1, 4.2) + NS.RaceScoring.QUIET_BEFORE_READ
        playTo(S, t0, readAt + 0.1)
        assertTrue(RW.IsFolded(), what .. ": still folded at the read")
        local record = NS.ResultsSource.Get("sim-race-newbest")
        assertTrue(record ~= nil and record.race.status == "complete", what .. ": the race read under the fold")
        if detached then RW.SetFolded(false) else NS.Hud.SetFolded(false) end
        assertFalse(RW.IsFolded(), what .. ": expanded")
        assertTrue(ui.content:IsShown(), what .. ": the body back")
        assertEqual(current(S), "result", what .. ": the result card")
        assertFalse(ui.fold:MarkerShown(), what .. ": the strip says it, the marker gone")
        assertEqual(ui.frame.title:GetText(), "Combat Trail \194\183 Race", what .. ": the title its own words")
        playTo(S, t0, readAt + NS.SimRace.RESULT_HOLD + 0.3)
        assertEqual(NS.Sim.Diagnose().phase, "results", what .. ": the scenario played to its end")
        untouched(S)
        NS.Preview.Stop()
    end
end)

test("sim race: WoW Forever has no race scenario", function()
    if not forever() then return end
    local NS = T.load().NS
    assertNil(NS.SimRace)
    for _, key in ipairs(NS.Sim.Names()) do assertFalse(key:find("^race%-") ~= nil, key) end
    assertFalse(NS.Sim.IsScenario("race-newbest"))
end)
