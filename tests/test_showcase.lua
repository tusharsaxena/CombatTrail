-- tests/test_showcase.lua — the one showcase sample set and the samples' alerts (callout plan row C6,
-- owner 2026-11-14). The set (modules/MockFights.lua, modules/MockRaces.lua) is fixed, the same for
-- every character, and every view of it agrees: a record's damage is its player plus its pet and its
-- spell rows add up to it, its DPS is that damage over its length, the HUD's live DPS is its damage over
-- the HUD's clock, the pet's live rows carry the pet's name, the chart carries its cooldown marks
-- against a best's pace, and the Race window's checkpoints stand on the best's straight line. The
-- alerts: `/ct test race result` and the sim's scenarios show the new-best toast and the call-out's
-- words they earn (NEW_BEST, FAILED; the sim's countdown and STOP are tests/test_sim_race.lua's), never
-- write a record or a best, and come down when the preview stops. WoW Forever has no call-out and no
-- race: its cases check the fights alone.

local T = _G.CT_TEST
local test, assertEqual, assertTrue, assertFalse, assertNil =
    T.test, T.assertEqual, T.assertTrue, T.assertFalse, T.assertNil
local F = dofile(T.root .. "/tests/race_fixture.lua")(T)
local installPaint = dofile(T.root .. "/tests/_kit/mock_paint.lua")

local function forever() return T.NS.Compat.IsForever() end

local function fresh()
    local S = F.fresh({ mutate = function(m) installPaint(m) end })
    local NS = S.NS
    if NS.RaceWindow then
        assert(NS.SetByPath("race.autoShow", false))
        assert(NS.SetByPath("race.autoShowHud", false))
        NS.RaceWindow.HideAwayFromDummy()
        NS.Hud.HideAwayFromDummy()
    end
    S.M.__now = 1000
    return S
end

local function near(got, want, slack, msg)
    assertTrue(type(got) == "number" and math.abs(got - want) <= slack,
        (msg or "value") .. ": expected " .. tostring(want) .. ", got " .. tostring(got))
end

-- Nothing a sample drew reached SavedVariables, and the store's bests are still empty.
local function untouched(S)
    local NS, g = S.NS, S.NS.db.global
    assertEqual(next(g.fights or {}), nil, "a sample reached the store")
    assertEqual(next(g.pendingRaces or {}), nil, "a sample race reached the pending slots")
    assertEqual(next(NS.Bests.Compute(NS.Recorder.List())), nil, "a sample made a best")
end

local function toastKey(NS)
    local _, key = NS.BestToast.Instance():Current()
    return key
end

-- The shown toast's title line, as drawn on the shell's frame (modules/BestToast.lua's build).
local function toastTitle(NS)
    local w = NS.BestToast.Instance():Frame().combatTrail
    return w and w.title:GetText() or ""
end

local function has(text, word)
    return type(text) == "string" and text:find(word, 1, true) ~= nil
end

local function said(NS)
    local st = NS.Callout:Stats()
    return st.shown and st.key or nil
end

-- The mode tag the call-out draws under its word (LibKa0s Callout minor 8): a sample's call-out says
-- TEST or SIM in its own text (preview-mode, the toast and call-out bullet; test-sim C5).
local function tag(NS)
    local st = NS.Callout:Stats()
    return st.shown and st.tag or nil
end

-- One client frame: every armed OnUpdate runs (the call-out's frame clock).
local function frame(S)
    for _, h in ipairs(S.M.__timers()) do
        if type(h) == "table" and h.__scripts and h.__scripts.OnUpdate then h:__fire("OnUpdate", 0) end
    end
end

local function play(S, secs, tick)
    tick = tick or 0.1
    local stop = S.M.__now + secs
    while S.M.__now < stop - 1e-9 do
        S.M.__now = math.min(stop, S.M.__now + tick)
        S.M.__fireTimers()
        frame(S)
    end
end

-- Play a beat at a time until `done()` holds (at most `secs`): the kit services every queued timer at
-- once, whatever its delay, so a toast's own countdown runs out on the beat after it shows.
local function playUntil(S, done, secs, tick)
    tick = tick or 0.1
    local stop = S.M.__now + secs
    while not done() and S.M.__now < stop - 1e-9 do
        S.M.__now = math.min(stop, S.M.__now + tick)
        S.M.__fireTimers()
        frame(S)
    end
    assertTrue(done(), "reached in time")
end

local function sim(S, key)
    assertTrue(S.NS.Preview.Start({ mode = "sim", scenario = key }), key .. " started")
    assertTrue(S.NS.Sim.Unpark())
end

-- ── the data ────────────────────────────────────────────────────────────────────────────────────

test("showcase: every sample record adds up: rows to the damage, player plus pet, DPS over its length", function()
    local NS = fresh().NS
    local data = NS.MockFights.Dataset()
    for _, r in ipairs(data.fights) do
        local sum, pets = 0, 0
        for _, sp in ipairs(NS.Recorder.Spells(r)) do
            sum = sum + sp.total
            if sp.isPet then pets = pets + sp.total end
        end
        assertEqual(sum, r.damage.merged, r.id .. ": the spell rows add up to the damage")
        assertEqual(r.damage.merged, r.damage.player + (r.damage.pet or 0), r.id .. ": player plus pet")
        assertEqual(pets, r.damage.pet or 0, r.id .. ": the pet's rows add up to the pet's damage")
        near(r.dps, r.damage.merged / r.duration, 0.05, r.id .. ": DPS is the damage over the length")
        if NS.RaceRecord.IsRace(r) then
            local secs = r.race.status == "incomplete" and r.race.endedAt or r.race.length
            near(r.race.dps, r.race.score / secs, 0.05, r.id .. ": race DPS is the score over its time")
            assertEqual(r.race.score, r.damage.merged, r.id .. ": the score is the race's damage")
        end
        local chart = data.slices[r.id]
        if chart then
            assertTrue(chart.values[chart.count] <= r.damage.player, r.id .. ": the chart climbs to the damage")
            assertTrue(chart.pet[chart.count] <= (r.damage.pet or 0), r.id .. ": the pet's line too")
        end
    end
end)

-- The WoW Forever rotation's spells the owner saw the client name in /ct test and /ct sim (1.60.1 build
-- 70938, 2026-11-14). Multi-Shot rank 5 (25294) drew "Unknown spell" with no icon there; rank 1 (2643,
-- the base ID, in the Retail rotation too) replaces it (callout plan row C12).
local FOREVER_SEEN = { [19574] = true, [3045] = true, [25295] = true, [20904] = true, [14287] = true,
                       [75] = true, [3009] = true, [17253] = true, [6603] = true }

test("showcase: every WoW Forever sample spell row is one the client names; Multi-Shot is rank 1", function()
    local rows, multi = T.NS.MockRotations.Forever, nil
    for _, row in ipairs(rows) do
        assertTrue(row.id ~= 25294, "Multi-Shot rank 5 is unknown to the Forever client")
        if row.id == 2643 then multi = row end
        -- A made-up aura on the player is a sequence line, not a spell row (TS-7; SM-CT-M14 reads it).
        if not row.use and not row.onPlayer and row.id ~= 2643 then
            assertTrue(FOREVER_SEEN[row.id] == true, "a spell seen drawing a name in game: " .. tostring(row.id))
        end
    end
    assertTrue(multi ~= nil, "Multi-Shot rank 1 (2643)")
    assertEqual(multi.hit, 1.8, "its timing and size kept")
    assertEqual(multi.from, 3.0)
    assertEqual(multi.every, 10)
    assertEqual(multi.cd, 10000)
end)

test("showcase: one fixed set, the same for every character (the sample realm, not the player's)", function()
    local S = fresh()
    local NS = S.NS
    local a = NS.MockFights.Dataset()
    NS.Identity.Who = function() return { name = "Other", realm = "Elsewhere", class = "MAGE" } end
    local b = NS.MockFights.Dataset()
    assertEqual(#a.fights, #b.fights)
    for i, r in ipairs(a.fights) do
        assertEqual(r.who.realm, NS.MockFights.REALM, r.id .. ": on the sample realm")
        assertEqual(b.fights[i].who.realm, NS.MockFights.REALM)
        assertEqual(b.fights[i].who.name, r.who.name, r.id .. ": the same hunter")
        assertEqual(b.fights[i].damage.merged, r.damage.merged, r.id .. ": the same damage")
        assertEqual(b.fights[i].spells, r.spells, r.id .. ": the same rows")
    end
end)

-- The sample characters (LibKa0s#87, preview-mode *Sample characters*): the main hunter is the
-- library's protagonist for the running client, Sim.Sample()[1], and every name the showcase ships
-- follows the convention: one capitalized word starting Sample or Mock, on a fixed sample realm.
local function conventionalWord(name)
    return type(name) == "string" and #name >= 2 and #name <= 12 and name:match("^%u%l+$") ~= nil
        and (name:find("^Sample") ~= nil or name:find("^Mock") ~= nil)
end

-- A pet is one word on both clients; a character on WoW Forever is two, "First Surname" (TS-4).
local function conventional(name, person)
    if person and forever() and type(name) == "string" then
        local first, surname = name:match("^(%S+) (%S+)$")
        return conventionalWord(first) and conventionalWord(surname)
    end
    return conventionalWord(name)
end

test("showcase: the main hunter is the library's sample protagonist, Sim.Sample()[1]", function()
    local S = fresh()
    local NS = S.NS
    local row = NS.SimLib.Sample()[1]
    assertEqual(row.classFile, "HUNTER", "the shared protagonist is a hunter")
    local me = NS.MockFights.Character("me")
    -- WoW Forever names a character by "First Surname" (TS-4, the case below).
    assertEqual(me.name, forever() and row.fullName or row.name, "the name is the shared set's")
    assertEqual(me.realm, row.realm, "the realm is the shared set's")
    assertEqual(me.petName, row.pet, "the pet is the shared set's")
    assertEqual(me.petName, "Mockfang")
    assertEqual(NS.MockFights.REALM, row.realm)
end)

test("showcase: every sample name follows the convention (Sample or Mock, a fixed sample realm)", function()
    local S = fresh()
    local NS = S.NS
    for _, key in ipairs({ "me", "alt" }) do
        local who = NS.MockFights.Character(key)
        assertTrue(conventional(who.name, true), key .. "'s name: " .. tostring(who.name))
        assertTrue(conventional(who.petName), key .. "'s pet: " .. tostring(who.petName))
        assertTrue(who.realm == "Samplerealm" or who.realm == "Mockrealm", key .. "'s realm: " .. tostring(who.realm))
    end
    for _, r in ipairs(NS.MockFights.Dataset().fights) do
        assertTrue(conventional(r.who.name, true), r.id .. ": " .. tostring(r.who.name))
        assertTrue(conventional(r.who.petName), r.id .. "'s pet: " .. tostring(r.who.petName))
    end
end)

-- Everyone beyond the protagonist is the library's shared crowd (FB2-CTR-01, LibKa0s#104; standard
-- v2.120.0 preview-mode, *Every name comes from the library*): the alt hunter and its pet, the
-- battleground's shaman and the arena's rogue are the first of their class in Sim.SampleCrowd(client,
-- CROWD_SIZE, CROWD_SEED), seeded so the showcase is the same on every load and on both clients.
local function firstOf(rows, classFile)
    for _, row in ipairs(rows) do
        if row.classFile == classFile then return row end
    end
    return nil
end

test("showcase: the alt hunter and the player targets are the library's seeded crowd", function()
    local S = fresh()
    local NS, MF = S.NS, S.NS.MockFights
    assertEqual(type(MF.CROWD_SEED), "number", "the crowd's seed")
    local crowd = NS.SimLib.SampleCrowd(NS.Compat.ClientKey(), MF.CROWD_SIZE, MF.CROWD_SEED)
    local hunter = firstOf(crowd, "HUNTER")
    local alt = MF.Character("alt")
    local named = forever() and "fullName" or "name"   -- TS-4: "First Surname" on WoW Forever
    assertEqual(alt.name, hunter[named], "the alt is the crowd's first hunter")
    assertEqual(alt.petName, hunter.pet, "with its pet")
    assertTrue(alt.name ~= MF.Character("me").name, "two characters")
    assertEqual(MF.Board("bg").target.name, firstOf(crowd, "SHAMAN")[named], "the battleground's shaman")
    if NS.Compat.IsForever() then
        assertEqual(MF.Board("arena"), nil, "no arena on WoW Forever")
    else
        assertEqual(MF.Board("arena").target.name, firstOf(crowd, "ROGUE").name, "the arena's rogue")
    end
    local again = NS.SimLib.SampleCrowd(NS.Compat.ClientKey(), MF.CROWD_SIZE, MF.CROWD_SEED)
    assertEqual(firstOf(again, "HUNTER").name, hunter.name, "seeded: the same crowd every time")
end)


-- The identity's shape is the client's (test-sim 2026-12-09 TS-4; preview-mode, *Sample characters*,
-- rule 3; forever-quirks-§4): on Retail a one-word name on a realm, on WoW Forever the whole "First
-- Surname" a Forever client names a character by (the library's `fullName`), its realm a key the views
-- never draw. That holds for the protagonist, the alt and the player targets alike.
-- red under: the one-word name on WoW Forever.
test("showcase: on WoW Forever every sample person is First Surname, as the client names one", function()
    local S = fresh()
    local NS, MF = S.NS, S.NS.MockFights
    local client = NS.Compat.ClientKey()
    local crowd = NS.SimLib.SampleCrowd(client, MF.CROWD_SIZE, MF.CROWD_SEED)
    local want = forever() and "fullName" or "name"
    assertEqual(MF.Character("me").name, NS.SimLib.Sample(client)[1][want], "the protagonist")
    assertEqual(MF.Character("alt").name, firstOf(crowd, "HUNTER")[want], "the alt")
    assertEqual(MF.Board("bg").target.name, firstOf(crowd, "SHAMAN")[want], "the battleground's player target")
    for _, r in ipairs(MF.Dataset().fights) do
        local spaced = r.who.name:find(" ", 1, true) ~= nil
        assertEqual(spaced, forever(), r.id .. ": " .. r.who.name)
    end
end)

-- The WoW Forever history fights Forever's own content (test-sim 2026-12-09 TS-6; preview-mode, *Kept
-- current at every release*, currency): a 40-player raid, a 5-player dungeon, a battleground and a
-- world zone the client has, each map and encounter ID checked in the `wowf` DB2 (Map,
-- DungeonEncounter, 1.60.1.71346) and each creature in ForeverDB. Retail keeps its Midnight boards.
-- red under: the shared Retail boards (The Voidspire, Murder Row, Eversong Woods) on WoW Forever.
local FOREVER_CONTENT = {
    ["Molten Core"] = 409, ["Stratholme"] = 329, ["Warsong Gulch"] = 489, ["Winterspring"] = false,
}
test("showcase: on WoW Forever every sample board is Forever content", function()
    local S = fresh()
    local MF = S.NS.MockFights
    if not forever() then
        assertEqual(MF.Board("vorasius").where.instanceName, "The Voidspire", "Retail keeps its raid")
        return
    end
    local bosses = {}
    for _, key in ipairs({ "vorasius", "averzian", "salhadaar", "dungeon", "bg", "world" }) do
        local b = MF.Board(key)
        local id = FOREVER_CONTENT[b.where.instanceName]
        assertTrue(id ~= nil, key .. ": Forever content, not " .. tostring(b.where.instanceName))
        if id then assertEqual(b.where.instanceID, id, key .. ": the client's map ID") end
        if b.encounter then bosses[#bosses + 1] = b.encounter.name end
    end
    assertEqual(table.concat(bosses, ", "), "Lucifron, Magmadar, Ragnaros, Baron Rivendare", "the Forever bosses")
    -- The sim's `first` board stays without a history row.
    for _, h in ipairs(MF.HISTORY) do assertTrue(h[2] ~= "salhadaar", "no history row names the first board") end
end)

-- The lanes' interrupted mark is on screen in test mode and in a sim (test-sim 2026-12-09 TS-14): the
-- plan's 2 percent chance per cast is seeded, so whether test mode's first fill (the LANE_BACK seconds
-- up to the held moment) or a 15 s scenario shows one is a fact of the seed, pinned here on each
-- client rather than trusted.
-- red under: a seed that gives the window no interrupted cast and no rule that marks one.
test("showcase: test mode's held lane window and each 15 s scenario show an interrupted cast", function()
    local S = fresh()
    local NS, P = S.NS, S.NS.Preview
    local function cutIn(plan, from, to)
        for _, c in ipairs(plan.casts) do
            if c.interrupted and c.t > from and c.t <= to then return true end
        end
        return false
    end
    assertTrue(NS.Preview.Start(), "test mode")
    local held = P.STILL_AT + NS.MockFights.FIRST_HIT
    local plan = NS.Hud.View().fight.plan
    assertTrue(cutIn(plan, held - P.LANE_BACK, held), "the held window shows an interrupted cast")
    NS.Preview.Stop()
    for _, key in ipairs({ "newbest", "behind", "first" }) do
        sim(S, key)
        assertTrue(cutIn(NS.Sim.Sample().plan, 0, NS.Sim.LENGTH), key .. ": its 15 s show an interrupted cast")
        NS.Preview.Stop()
    end
end)
test("showcase: library absent, no sample person is named, and nothing raises", function()
    -- No name list of the addon's own, not even as a fallback (anti-pattern #128): with no
    -- LibKa0s-Sim-1.0 the hunters and the targets carry the unknown name the Results window shows.
    local inst = T.load({ libFiles = {} })
    local MF = inst.NS.MockFights
    local me, alt = MF.Character("me"), MF.Character("alt")
    assertEqual(me.name, "?")
    assertEqual(alt.name, "?")
    assertEqual(me.petName, nil, "no pet name")
    assertEqual(MF.Board("bg").target.name, "?")
    assertTrue(#MF.Dataset().fights > 0, "the sample history still builds")
end)

test("showcase: test mode's HUD agrees with itself: live DPS over the clock, the pet named, cooldown marks, the pace", function()
    local S = fresh()
    local NS = S.NS
    assertTrue(NS.Preview.Start())
    local v = NS.Hud.View()
    assertEqual(v.clock, NS.Preview.STILL_AT, "held at its moment")
    local live = v.live
    near(live.player.dps, live.player.total / v.clock, 1e-6, "the player's DPS is the damage over the clock")
    assertTrue(live.pet ~= nil and live.pet.total > 0, "the pet's own figure under Damage and DPS")
    near(live.pet.dps, live.pet.total / v.clock, 1e-6, "the pet's DPS over the same clock")
    assertTrue(v.hasPet, "the boxes draw the Pet figure")
    local sum = 0
    for _, sp in ipairs(live.player.spells) do sum = sum + sp.total end
    assertEqual(sum, live.player.total, "the player's rows add up to the player's damage")
    assertTrue(live.petOut, "the pet is out")
    local pet = NS.MockFights.Character("me").petName
    for _, sp in ipairs(live.pet.spells) do assertEqual(sp.creatureName, pet, "a pet row names the pet") end
    for _, sp in ipairs(live.player.spells) do assertEqual(sp.creatureName, "", "an owner row names nobody") end
    local rows = NS.Hud.__ui().body.live.parts.spells.list:Rows()
    local petRows = 0
    for _, row in ipairs(rows) do
        if row.isPet then
            petRows = petRows + 1
            assertTrue(row.paw:IsShown(), "a pet row wears the paw")
            assertEqual(row.pct:GetText(), pet, "and the pet's name")
        end
    end
    assertTrue(petRows > 0 or #rows < #live.player.spells + 1, "pet rows drawn where room allows")
    assertTrue(v.pace ~= nil and v.pace.id == "sample-01", "paced against the board's best")
    assertTrue(v.chartView ~= nil and #v.chartView.cooldowns > 0, "the chart carries cooldown marks")
    assertTrue(v.paceView ~= nil and v.paceView.total > v.paceView.ref, "3% ahead of the best's pace")
    NS.Preview.Stop()
    untouched(S)
end)

test("showcase: /ct test stays the HUD's alone: no toast, no call-out", function()
    local S = fresh()
    local NS = S.NS
    assertTrue(NS.Preview.Start())
    assertNil(toastKey(NS), "no toast")
    if NS.Callout then assertNil(said(NS), "no call-out") end
    NS.Preview.Stop()
end)

-- ── the race's showcase (Retail) ────────────────────────────────────────────────────────────────

test("showcase: test race running: two checkpoints passed, the third next, on the best's line", function()
    if forever() then return end
    local S = fresh()
    local NS = S.NS
    assertTrue(NS.Preview.TestRace("running"))
    local v = NS.RaceWindow.View()
    local best = v.bestView.record
    local passed, nextAt = 0, nil
    for i, cp in ipairs(v.checkpoints) do
        if cp.passed then passed = passed + 1 end
        if cp.next then nextAt = i end
        near(cp.damage, best.race.score * cp.t / best.race.length, 1e-6, "checkpoint " .. i .. " on the best's line")
    end
    assertEqual(passed, 2, "0:07.5 and 0:15.0 passed (green)")
    assertEqual(nextAt, 3, "0:22.5 is next (amber)")
    assertEqual(NS.Hud.View().clock, NS.Preview.RACE_STILL_AT, "the HUD at the race's moment")
    assertNil(NS.RaceSample.EndsAt(), "a held race clock has no endsAt")
    assertNil(said(NS), "so no countdown")
    NS.Preview.Stop()
    untouched(S)
end)

test("showcase: test race result: the new-best toast and NEW_BEST; both go when test mode stops", function()
    if forever() then return end
    local S = fresh()
    local NS = S.NS
    assertTrue(NS.Preview.TestRace("result"))
    assertEqual(toastKey(NS), NS.TOAST_PREVIEW, "the toast's preview")
    -- red under: BestToast.ShowPreview's payload with no tag on its title line
    assertTrue(has(toastTitle(NS), NS.L["TEST"]), "the toast's title says TEST: " .. toastTitle(NS))
    assertEqual(said(NS), "NEW_BEST", "the call-out says NEW_BEST")
    -- red under: Countdown.SampleSay showing the stock word with no tag
    assertEqual(tag(NS), NS.L["TEST"], "under it, test mode's tag")
    assertTrue(NS.Preview.SetRace("armed"))
    assertNil(toastKey(NS), "a switch takes the toast down")
    assertNil(said(NS), "and the call-out")
    assertTrue(NS.Preview.SetRace("result"))
    assertEqual(said(NS), "NEW_BEST")
    NS.Preview.Stop()
    assertNil(toastKey(NS), "the stop takes the toast down")
    assertNil(said(NS), "and the call-out")
    untouched(S)
end)

test("showcase: sim race-newbest: countdown to the sample's endsAt, STOP, then NEW_BEST and the toast", function()
    if forever() then return end
    local S = fresh()
    local NS = S.NS
    sim(S, "race-newbest")
    play(S, NS.MockFights.FIRST_HIT + 25.5)
    assertEqual(NS.Callout:Stats().endsAt, NS.RaceSample.EndsAt(), "counted to the sample's endsAt")
    -- red under: the sample race's countdown, STOP and NEW_BEST handed to the call-out with no tag
    assertEqual(tag(NS), NS.L["SIM"], "the sample's numbers carry the sim's tag")
    play(S, 4.8)
    assertEqual(said(NS), "STOP", "STOP at the buzzer")
    assertEqual(tag(NS), NS.L["SIM"], "and so does its STOP")
    playUntil(S, function() return NS.RaceWindow.View().key == "result" end, 12)
    assertEqual(toastKey(NS), "sim-race-newbest", "the new-best toast")
    assertTrue(has(toastTitle(NS), NS.L["SIM"]), "the toast's title says SIM: " .. toastTitle(NS))
    assertEqual(said(NS), "NEW_BEST", "and NEW_BEST")
    assertEqual(tag(NS), NS.L["SIM"], "and its NEW_BEST")
    untouched(S)
    NS.Preview.Stop()
    assertNil(toastKey(NS), "the stop takes the sim's toast down")
    assertNil(said(NS), "and the call-out")
    untouched(S)
end)

test("showcase: sim race-incomplete and race-died say FAILED as they end; race-behind earns nothing", function()
    if forever() then return end
    for _, key in ipairs({ "race-incomplete", "race-died" }) do
        local S = fresh()
        local NS = S.NS
        sim(S, key)
        play(S, NS.MockFights.FIRST_HIT + (key == "race-died" and 6 or 9) + 0.2)
        assertEqual(said(NS), "FAILED", key .. ": FAILED as it ends")
        assertEqual(tag(NS), NS.L["SIM"], key .. ": with the sim's tag")
        play(S, 10)
        assertNil(toastKey(NS), key .. ": no toast")
        NS.Preview.Stop()
        assertNil(said(NS), key .. ": the stop takes it down")
        untouched(S)
    end
    local S = fresh()
    local NS = S.NS
    sim(S, "race-behind")
    play(S, NS.MockFights.FIRST_HIT + 45)
    assertEqual(NS.RaceWindow.View().key, "result")
    assertNil(toastKey(NS), "behind the best: no toast")
    assertTrue(said(NS) ~= "NEW_BEST", "and no NEW_BEST")
    NS.Preview.Stop()
end)

test("showcase: Race mode off keeps the samples' words off", function()
    if forever() then return end
    local NS = fresh().NS
    assertTrue(NS.Countdown.SampleSay("NEW_BEST"))
    NS.Countdown.EndSample()
    assertNil(said(NS))
    assertTrue(NS.SetByPath("race.enabled", false))
    assertFalse(NS.Countdown.SampleSay("NEW_BEST"), "Race mode off")
    assertTrue(NS.SetByPath("race.enabled", true))
    assertFalse(NS.Countdown.SampleSay("STOP"), "only the samples' words")
    assertFalse(NS.Countdown.SampleSay("TIME_UP"))
end)

-- ── the sim's fights (both clients) ─────────────────────────────────────────────────────────────

test("showcase: sim newbest toasts the fight (toast.fights) and says NEW_BEST on Retail; stop clears both", function()
    local S = fresh()
    local NS = S.NS
    assertTrue(NS.SetByPath("toast.fights", true))
    sim(S, "newbest")
    playUntil(S, function() return NS.Hud.State() == "over" end, NS.Sim.LENGTH + NS.Sim.SETTLE + 0.5, 0.25)
    assertEqual(toastKey(NS), "sim-newbest", "the new-best toast")
    -- red under: a sample record's toast offered with no tag (both clients)
    assertTrue(has(toastTitle(NS), NS.L["SIM"]), "the toast's title says SIM: " .. toastTitle(NS))
    assertTrue(not has(toastTitle(NS), NS.L["TEST"]), "and not TEST")
    if NS.Callout then
        assertEqual(said(NS), "NEW_BEST", "the call-out says NEW_BEST")
        assertEqual(tag(NS), NS.L["SIM"], "with the sim's tag")
    end
    untouched(S)
    NS.Preview.Stop()
    assertNil(toastKey(NS), "the stop takes the toast down")
    if NS.Callout then assertNil(said(NS), "and the call-out") end
    untouched(S)
    -- Behind the best: nothing.
    sim(S, "behind")
    play(S, NS.Sim.LENGTH + NS.Sim.SETTLE + 0.5, 0.25)
    assertNil(toastKey(NS), "behind: no toast")
    if NS.Callout then assertNil(said(NS), "behind: no call-out") end
    NS.Preview.Stop()
    untouched(S)
end)

test("showcase: a real toast outlives the samples' cleanup", function()
    local NS = fresh().NS
    assertTrue(NS.BestToast.Test())
    assertEqual(toastKey(NS), NS.BestToast.SAMPLE)
    NS.BestToast.EndSample()
    assertEqual(toastKey(NS), NS.BestToast.SAMPLE, "Test toast's sample is not the preview's")
end)

-- test-sim 2026-12-26 TS-1: the Retail sample loadout is the 12.1.7 season's, Midnight's raids (The
-- Voidspire's Vorasius, Imperator Averzian and Crown of the Cosmos; March on Quel'Danas's Belo'ren),
-- each id checked in wago.tools' `wow` DB2 at the build below (ItemSparse, Item, JournalEncounterItem,
-- ItemXItemEffect, ItemEffect, SpellName, SpellCooldowns, ItemScalingConfig):
-- docs/test-sim/2026-12-26/evidence/. The item levels sit on the Heroic track (259 to 285 there).
-- red under: the old The War Within Season 1 ids (212000 to 212454, 443124, 212265, 431932) or 721.4.
local SEASON = {
    build = "12.1.7.71586",
    gear = { [1] = "249317", [5] = "249310", [7] = "249324", [13] = "249345", [16] = "249288" },
    trinket = { item = 249345, id = 1260266, every = 180, cd = 180000, slot = 13 },
    potion = { item = 241308, id = 1236616, every = 300, cd = 300000 },
    ilvl = { me = 271.4, alt = 266.0 }, heroic = { 259, 285 },
}

test("showcase: every Retail sample gear, trinket and potion id is the release season's", function()
    local trinket, potion
    for _, row in ipairs(T.NS.MockRotations.Retail) do
        if row.use == "gear" then trinket = row elseif row.use == "potion" then potion = row end
    end
    assertTrue(trinket ~= nil and potion ~= nil, "the rotation has its trinket and its potion")
    for key, want in pairs(SEASON.trinket) do assertEqual(trinket[key], want, "trinket " .. key) end
    for key, want in pairs(SEASON.potion) do assertEqual(potion[key], want, "potion " .. key) end
    if forever() then return end   -- the gear and the item levels below are the running client's
    local S = fresh()
    local MF = S.NS.MockFights
    local rec = MF.Dataset().fights[1]
    local slots = 0
    for slot, id in pairs(rec.gear) do
        slots = slots + 1
        assertEqual(id, SEASON.gear[slot], "gear slot " .. tostring(slot))
    end
    assertEqual(slots, 5, "head, chest, legs, the trinket and the bow")
    assertEqual(rec.gear[SEASON.trinket.slot], tostring(SEASON.trinket.item), "the worn trinket is the one used")
    for key, want in pairs(SEASON.ilvl) do
        local got = MF.Character(key).ilvl
        assertEqual(got, want, key .. "'s item level")
        assertTrue(got >= SEASON.heroic[1] and got <= SEASON.heroic[2], key .. " on the Heroic track")
    end
end)

-- test-sim 2026-12-31 TS-5: the Retail boards' maps and encounters are the ones the client's own tables
-- name (Map and DungeonEncounter, `wow` 12.1.7.71586; docs/test-sim/2026-12-31/evidence/), so a sample
-- fight's name and its encounter ID are the same boss's. The keys are the boards'.
-- red under: Vorasius on Imperator Averzian's 3176, "Gutterlord Vex" on 3101, "Restless Gale" on 3056,
-- the delve on 2689 (Tak-Rethan Abyss), Warsong Gulch on 489 (Classic Warsong Gulch).
local RETAIL_BOARDS = {
    vorasius = { "The Voidspire", 2912, 3177, "Vorasius" },
    vorasiusM = { "The Voidspire", 2912, 3177, "Vorasius" },
    averzian = { "The Voidspire", 2912, 3176, "Imperator Averzian" },
    salhadaar = { "The Voidspire", 2912, 3179, "Fallen-King Salhadaar" },
    dungeon = { "Murder Row", 2813, 3101, "Kystia Manaheart" },
    gale = { "Windrunner Spire", 2805, 3056, "Emberdawn" },
    ravager = { "Windrunner Spire", 2805 },
    delve = { "Twilight Crypts", 2961 },
    bg = { "Warsong Gulch", 2106 },
    arena = { "Nagrand Arena", 1505 },
}
test("showcase: every Retail sample board names the map and the encounter its IDs are", function()
    if forever() then return end   -- WoW Forever's boards have their own case above
    local MF = fresh().NS.MockFights
    for key, want in pairs(RETAIL_BOARDS) do
        local b = MF.Board(key)
        assertEqual(b.where.instanceName, want[1], key .. ": the map's name")
        assertEqual(b.where.instanceID, want[2], key .. ": the map's ID")
        assertEqual(b.encounter and b.encounter.id, want[3], key .. ": the encounter's ID")
        assertEqual(b.encounter and b.encounter.name, want[4], key .. ": the encounter's name")
        if want[4] then assertEqual(b.target.name, want[4], key .. ": the target is the boss") end
    end
end)

-- test-sim 2026-12-31 TS-1: the Insights heatmap (CT-169) shades a cell by its count, and a history of
-- one busy week drew its lowest two or three shades alone; the store keeps 90 days by default (CT-01),
-- and no sample was older than a week.
-- red under: a sample history whose oldest fight is under seven days, or with no hour fought in weekly.
test("showcase: the sample history reaches back through the 90 days kept, and its heatmap has a busy hour", function()
    local S = fresh()
    local data = S.NS.MockFights.Dataset()
    local now, oldest, months = S.M.time(), 0, { 0, 0, 0 }
    for _, r in ipairs(data.fights) do
        local days = (now - r.t) / 86400
        oldest = math.max(oldest, days)
        local m = math.min(3, math.floor(days / 30) + 1)
        months[m] = months[m] + 1
    end
    assertTrue(oldest > 60 and oldest < 90, "the oldest is inside the days kept: " .. oldest)
    for m = 1, 3 do assertTrue(months[m] >= 2, "fights in month " .. m .. ": " .. months[m]) end
    local heat = S.NS.InsightsData.Compute(data.fights).heat
    local counts = {}
    for row = 1, 7 do
        for col = 0, 23 do counts[heat.cells[row][col]] = true end
    end
    local shades = 0
    for n in pairs(counts) do if n > 0 then shades = shades + 1 end end
    assertTrue(heat.max >= 6, "a busy hour: " .. heat.max)
    assertTrue(shades >= 4, "from a single fight up to it, in steps: " .. shades)
end)

-- test-sim 2026-12-31 TS-3: a cast's glow (its color, its new Glow thickness) needs a long cooldown on
-- the lane, and test mode's were all cast in the opener, off the lane until its loop came round.
-- red under: the held plan's second long cooldown at 0.9 s.
test("showcase: test mode's lane shows a long-cooldown cast from the start", function()
    local NS = fresh().NS
    assertTrue(NS.Preview.Start(), "test mode")
    local cfg = NS.db.profile.lanes.player
    local held = NS.Preview.STILL_AT + NS.MockFights.FIRST_HIT
    local plan, seen = NS.Hud.View().fight.plan, 0
    for _, c in ipairs(plan.casts) do
        local cd = plan.cooldowns[c.spellID] or 0
        if c.unit == "player" and not c.interrupted and cd >= cfg.glowMinCD * 1000
            and c.t > held - cfg.seconds + 1 and c.t < held - 1 then
            seen = seen + 1
        end
    end
    assertTrue(seen >= 1, "a glowed icon on the lane as test mode opens")
    NS.Preview.Stop()
end)
