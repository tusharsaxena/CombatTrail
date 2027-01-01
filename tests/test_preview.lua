-- tests/test_preview.lua — modules/Preview.lua, test mode (spec §7 "Test mode", preview-mode, plan
-- Task 5.1): sample data in every view. The lanes play the sample rotation, the HUD holds a sample
-- fight's live view still through its own render path, the Results window reads the sample history
-- (modules/MockFights.lua) through its source seam, each window says so with its strip, nothing
-- reaches SavedVariables, and the store comes back when it ends: combat, its own switch, Reset all
-- settings and the stand-down. The sample history's content kinds follow the client (clients-§4).
-- The sim is tests/test_sim.lua.

local T = _G.CT_TEST
local test, assertEqual, assertTrue, assertFalse = T.test, T.assertEqual, T.assertTrue, T.assertFalse

local installPaint = dofile(T.root .. "/tests/_kit/mock_paint.lua")

local function fresh(mutate)
    local inst = T.load{ mutate = function(m)
        installPaint(m)
        if mutate then mutate(m) end
    end }
    inst.mocks.__now = 1000
    return inst.NS, inst.mocks
end

local function snapshot(t)
    local out = {}
    for k, v in pairs(t or {}) do out[k] = type(v) == "table" and snapshot(v) or v end
    return out
end

local function same(a, b, path)
    for k, v in pairs(a) do
        if type(v) == "table" then same(v, b[k] or {}, path .. "." .. tostring(k))
        else assertEqual(b[k], v, path .. "." .. tostring(k)) end
    end
end

-- Nothing the preview drew reached SavedVariables: no fight, no loadout, no saved view.
local function untouched(NS, view)
    local g = NS.db.global
    assertEqual(next(g.fights or {}), nil, "a sample fight reached the store")
    assertEqual(#(g.fightOrder or {}), 0, "a sample fight reached the store's order")
    assertEqual(next(g.loadouts or {}), nil, "a sample loadout was stored")
    if view then same(view, NS.db.profile.results.view, "results.view") end
end

local function printed(M, line)
    for _, l in ipairs(M.__printed()) do
        if l:find(line, 1, true) then return true end
    end
    return false
end

local function enterCombat(M)
    M.__now = M.__now + 1
    M.InCombatLockdown = function() return true end
    M.__inCombat = true
    M.__fire("PLAYER_REGEN_DISABLED")
end

-- ── the views ───────────────────────────────────────────────────────────────────────────────────

test("preview: test mode fills lanes, HUD and Results with sample strip, nothing written to db", function()
    local NS, M = fresh()
    local view = snapshot(NS.db.profile.results.view)
    NS.ToggleTestMode()
    assertEqual(NS.Preview.Mode(), "test")
    assertTrue(NS.IsTestMode(), "the Master controls' row reads it")
    -- The lanes: the rotation's casts, the player's and the pet's.
    assertTrue(#NS.LaneRender.__icons("player") > 0, "the Player lane plays the sample casts")
    assertTrue(#NS.LaneRender.__icons("pet") > 0, "the Pet lane plays the pet's")
    -- The HUD: the held live view, paced against the sample history's best, with its strip.
    assertTrue(NS.Hud.IsShown(), "test mode shows the HUD")
    assertEqual(NS.Hud.State(), "live", "the held live view, paced")
    local hui = NS.Hud.__ui()
    assertTrue(hui.testStrip ~= nil and hui.testStrip:IsShown(), "the HUD wears the test strip")
    local v = NS.Hud.View()
    assertEqual(v.clock, NS.Preview.STILL_AT, "the clock holds still")
    assertTrue(v.pace ~= nil and v.pace.sample == true, "paced against a sample fight")
    assertTrue(v.chartView ~= nil, "the chart draws")
    assertTrue(v.live and v.live.player and v.live.pet, "the live read has the player and the pet")
    -- The Results window: the sample history, behind its strip.
    assertTrue(NS.Results.IsShown(), "test mode opens the Results window")
    assertTrue(NS.ResultsSource.IsMock())
    local all = NS.ResultsSource.All()
    assertTrue(#all >= (NS.Compat.IsForever() and 15 or 35), "about forty sample fights: " .. #all)
    for _, r in ipairs(all) do assertTrue(r.sample == true, "a sample record") end
    local rui = NS.Results.__ui()
    assertTrue(rui.testStrip ~= nil and rui.testStrip:IsShown(), "the Results window wears the test strip")
    -- Time passes: the lanes keep playing, the HUD stays still and up.
    for _ = 1, 40 do
        M.__now = M.__now + 0.25
        M.__fireTimers()
    end
    assertEqual(NS.Hud.View().clock, NS.Preview.STILL_AT)
    assertTrue(NS.Hud.IsShown(), "a held sample never fades")
    assertTrue(#NS.LaneRender.__icons("player") > 0)
    untouched(NS, view)
    -- Off: every window gives its sample back.
    NS.ToggleTestMode()
    assertEqual(NS.Preview.Mode(), nil)
    assertFalse(NS.ResultsSource.IsMock(), "the store is back")
    assertFalse(NS.Results.IsShown(), "the window test mode opened closes")
    assertFalse(NS.Hud.IsShown(), "the HUD test mode opened closes")
    assertEqual(#NS.LaneRender.__icons("player"), 0, "the sample casts leave the lanes")
    assertEqual(NS.Preview.Diagnose().ticking, false, "no beat left running")
    untouched(NS, view)
end)

test("preview: entering combat ends test mode", function()
    local NS, M = fresh()
    assertTrue(NS.Preview.Start())
    assertTrue(NS.Preview.IsActive())
    M.__resetPrinted()
    enterCombat(M)
    assertFalse(NS.Preview.IsActive(), "combat ends test mode")
    assertTrue(printed(M, "Test mode ended: you entered combat."), "said once")
    assertFalse(NS.ResultsSource.IsMock())
    assertTrue(NS.Hud.View().fight == nil or not NS.Hud.View().fight.sample, "no sample fight on the HUD")
    untouched(NS)
end)

test("preview: refused in combat; a window the player opened stays", function()
    local NS, M = fresh()
    M.__inCombat = true
    M.__resetPrinted()
    assertFalse(NS.Preview.Start())
    assertTrue(printed(M, "Test mode is not available in combat."))
    assertFalse(NS.IsTestMode())
    M.__inCombat = false
    NS.Hud.Show()
    NS.Results.Show()
    assertTrue(NS.Preview.Start())
    NS.Preview.Stop()
    assertTrue(NS.Hud.IsShown(), "the player's HUD stays")
    assertTrue(NS.Results.IsShown(), "the player's Results window stays")
end)

test("preview: Reset all settings and the stand-down end test mode", function()
    local NS = fresh()
    assertTrue(NS.Preview.Start())
    NS.Helpers.RestoreAllDefaults()
    -- The reset profile shows the first-run skin picker again, whose own preview is test mode: the
    -- player's test mode ended (the row's default) before it, so the picker's close ends the picker's.
    NS.HideSkinPicker()
    assertFalse(NS.Preview.IsActive(), "Reset all settings ends it (the row's default)")
    assertTrue(NS.Preview.Start())
    NS.SetByPath("general.enabled", false)
    assertFalse(NS.Preview.IsActive(), "the stand-down ends it")
    assertFalse(NS.ResultsSource.IsMock())
    assertFalse(NS.Hud.IsShown())
    NS.SetByPath("general.enabled", true)
    assertFalse(NS.Preview.IsActive(), "the stand-up does not bring it back")
    assertFalse(NS.Results.IsShown(), "nor the Results window it opened")
end)

-- The composed Test mode row declares default = false from LibKa0s OptionsComposeMaster minor 2, so the
-- reset itself writes false through the row's set (options-ui-§15, G-11): the case above can pass on
-- the skin picker's close alone, so this one watches the row's own set.
-- red under: LibKa0s v1.129.0 (no default on the row, so the reset never reaches its set)
test("preview: Reset all settings ends test mode through the Test mode row's own set", function()
    local NS, M = fresh(function(m) m.StaticPopup_Show = function() end end)
    assertTrue(NS.Preview.Start())
    local real, writes = NS.SetTestMode, {}
    NS.SetTestMode = function(on)
        real(on)
        writes[#writes + 1] = { on = on, after = NS.IsTestMode() }
    end
    M.StaticPopupDialogs["COMBATTRAIL_RESET_ALL"].OnAccept()
    NS.SetTestMode = real
    -- The reset profile's first-run skin picker may then turn its own preview on (a second write, true).
    assertTrue(#writes >= 1, "the reset never reached the Test mode row")
    assertEqual(writes[1].on, false, "its first write is the row's default")
    assertFalse(writes[1].after, "and test mode was off once it had")
end)

-- The row's set takes a value (G-11): false ends test mode and nothing else. A sim is not test mode,
-- so writing false to the Test mode row while a sim runs leaves the sim running.
-- red under: NS.SetTestMode(false) calling Preview.Stop() whatever is running
test("preview: the Test mode row set to false leaves a running sim alone and says nothing while off", function()
    local NS, M = fresh()
    M.__resetPrinted()
    assertTrue(NS.SetByPath("general.testMode", false))
    assertEqual(#M.__printed(), 0, "set(false) while off printed: " .. tostring(M.__printed()[1]))
    assertTrue(NS.Sim.Start("newbest"))
    assertFalse(NS.IsTestMode())
    NS.SetByPath("general.testMode", false)
    assertTrue(NS.Sim.IsOn(), "writing false to Test mode ended the sim")
    assertEqual(NS.Preview.Mode(), "sim")
end)

-- ── the sample data ─────────────────────────────────────────────────────────────────────────────


-- One sample note is at the note limit (test-sim 2026-12-09 TS-17): every other sample note is under 50
-- characters, so the Results window's wrapping and truncation of a full note were never drawn. The
-- newest open-world fight (both clients have it; the dummy board is Retail's) carries one of exactly
-- Recorder.NOTE_MAX characters, which ClampNote leaves whole.
-- red under: no sample note at NOTE_MAX.
test("preview: one sample note is at the note limit", function()
    local NS = fresh()
    local at = {}
    for _, r in ipairs(NS.MockFights.Dataset().fights) do
        if type(r.note) == "string" and #r.note == NS.Recorder.NOTE_MAX then at[#at + 1] = r end
    end
    assertEqual(#at, 1, "one note at the limit")
    assertEqual(at[1].identity.content, "world", "on the open-world fight both clients draw")
    assertEqual(NS.Recorder.ClampNote(at[1].note), at[1].note, "the clamp leaves it whole")
end)
test("preview: the sample history spans the client's content kinds (clients-§4)", function()
    local NS = fresh()
    local data = NS.MockFights.Dataset()
    local kinds = {}
    for _, r in ipairs(data.fights) do
        kinds[r.identity.content] = true
        assertTrue(type(r.boardKey) == "string", r.id .. " has a board")
        assertTrue(NS.Recorder.Known(r), r.id .. " is a record this version reads")
    end
    for _, k in ipairs({ "raid", "dungeon", "bg", "world" }) do assertTrue(kinds[k], "content " .. k) end
    for _, k in ipairs({ "mplus", "delve", "arena", "dummy" }) do
        if NS.Compat.IsForever() then
            assertFalse(kinds[k] == true, k .. " is absent on WoW Forever")
        else
            assertTrue(kinds[k], k .. " is present on Retail")
        end
    end
    local chars = {}
    for _, r in ipairs(data.fights) do chars[r.who.name] = true end
    local MF = NS.MockFights
    assertTrue(chars[MF.Character("me").name] and chars[MF.Character("alt").name], "two characters")
    assertTrue(MF.Character("me").name ~= MF.Character("alt").name, "two, not one")
    assertTrue(next(data.slices) ~= nil, "some fights carry a chart")
end)

test("preview: a sample fight is the same each time, and its parts agree", function()
    local NS = fresh()
    local a, b = NS.MockFights.Dataset(), NS.MockFights.Dataset()
    assertEqual(a.fights[1].spells, b.fights[1].spells, "seeded: the same spells")
    assertEqual(a.fights[1].casts, b.fights[1].casts, "seeded: the same casts")
    local r = a.fights[1]
    assertEqual(r.damage.merged, r.damage.player + (r.damage.pet or 0), "player plus pet")
    local sum = 0
    for _, sp in ipairs(NS.Recorder.Spells(r)) do sum = sum + sp.total end
    assertEqual(sum, r.damage.merged, "the spells add up to the damage")
    local pets = 0
    for _, c in ipairs(NS.CastCodec.Decode(r.casts)) do if c.unit == "pet" then pets = pets + 1 end end
    assertTrue(pets > 0, "the pet casts too")
    assertTrue(#r.usage.used >= 2, "the trinket or the potion, and the food")
end)

-- PL-R-CombatTrail F2 (the 2026-12-19 perf audit's row 2: test mode, the sim and every state word
-- built the sample history afresh, 73 to 103 ms and 20 MB in one frame). It is built once a session
-- and each ask gets its own copy: a note, a usage edit or a delete on one copy never reaches the next.
-- red under: Dataset building on every ask (Build counted more than once).
test("preview: the sample history is built once a session, and each ask gets its own copy", function()
    local NS, M = fresh()
    local MF = NS.MockFights
    local builds, realBuild = 0, MF.Build
    MF.Build = function(...) builds = builds + 1; return realBuild(...) end
    local realTime, clock = M.time, 2000000000
    M.time = function(t) if t ~= nil then return realTime(t) end return clock end
    MF.Forget()
    local a = MF.Dataset()
    local b = MF.Dataset()
    assertEqual(builds, 1, "one build for two asks")
    assertTrue(a.fights ~= b.fights and a.fights[1] ~= b.fights[1], "fresh arrays of fresh records")
    assertEqual(#a.fights, #b.fights)
    a.fights[1].note = "changed"
    assertTrue(b.fights[1].note ~= "changed", "a note on one copy stays there")
    local before = #b.fights[1].usage.used
    assertTrue(NS.Usage.SetUsed(a.fights[1], {}))
    assertEqual(#b.fights[1].usage.used, before, "a usage edit on one copy stays there")
    assertEqual(#MF.Dataset().fights[1].usage.used, before, "and never reaches the next copy")
    -- Dated from the ask, as a fresh build would be.
    local t0 = b.fights[1].t
    clock = clock + 7200
    assertEqual(MF.Dataset().fights[1].t, t0 + 7200, "a copy two hours later is dated two hours later")
    assertEqual(builds, 1, "still the one build")
    -- A settings change (the dummies, the late-cast list, the profile) drops the build.
    NS.SendBus(NS.MSG.SETTINGS_CHANGED, "profile")
    MF.Dataset()
    assertEqual(builds, 2, "built again after a settings change")
    MF.Build, M.time = realBuild, realTime
end)

-- `/ct test notree` (test-sim 2026-12-14 TS-3; CT-REV, Identity.WhoLine): on WoW Forever test mode's
-- held fight read with no talent tree, as a low-level character's is, so the HUD's footer names the
-- sample hunter alone; the person is still the library's (Sim.Sample, First Surname). On Retail the
-- word is absent and `test` ignores it, as it ignores `test race` on WoW Forever.
-- red under: no notree word, so the WoW Forever footer reads "Beast Mastery · <name>".
test("preview: on WoW Forever, /ct test notree holds a fight read with no talent tree, and the footer names the hunter alone", function()
    local NS = fresh()
    local name = NS.MockFights.Character("me").name
    local function foot()
        NS.Hud.Refresh()
        return NS.Hud.__ui().footLeft:GetText()
    end
    NS.Slash:OnSlash("test notree")
    assertEqual(NS.Preview.Mode(), "test", "test mode on")
    assertTrue(NS.IsTestMode(), "through the Test mode row, so the box follows")
    if not NS.Compat.IsForever() then
        assertEqual(foot(), "Beast Mastery \194\183 " .. name, "Retail: the word is ignored, plain test mode")
        assertEqual(NS.Preview.Diagnose().phase, "held")
        NS.Preview.Stop()
        return
    end
    assertEqual(foot(), name, "the hunter's name alone, no tree and no middle dot")
    assertTrue(name:find(" ", 1, true) ~= nil and not name:find("-", 1, true), "First Surname, no realm")
    assertEqual(NS.Preview.Diagnose().phase, "notree", "the held state")
    -- The board key moves with the spec (Bests.Key reads who.specID), so the sample history holds no best
    -- for a fight with no tree: the pace bar reads as on a first fight on that board.
    assertEqual(NS.Hud.State(), "noBest", "nothing on the tree-less board to pace against")
    NS.Slash:OnSlash("test")
    assertFalse(NS.Preview.IsActive(), "a bare /ct test turns it off as before")
    NS.Slash:OnSlash("test")
    assertEqual(foot(), "Beast Mastery \194\183 " .. name, "plain test mode: the tree and the name")
    NS.Slash:OnSlash("test notree")
    assertEqual(NS.Preview.Mode(), "test", "in test mode the word switches the held fight in place")
    assertEqual(foot(), name, "switched: the name alone")
    untouched(NS)
    NS.Preview.Stop()
end)

-- `/ct test merged` (test-sim 2026-12-31 TS-2; CT-CHART): what a pet class sees in combat, where the
-- pet's damage is folded in the player's own figures: no Pet figure (Retail) or a dash (WoW Forever), and
-- the chart and the pace on the merged damage. Bare `/ct test` keeps the fuller view, the pet beside it.
-- red under: no merged word, so the held read carries a pet part and the chart the player's damage alone.
test("preview: /ct test merged holds a fight with the pet's damage folded in, its chart and pace on the merged scale", function()
    local NS = fresh()
    local function read()
        NS.Hud.Refresh()
        local v = NS.Hud.View()
        return v, NS.Slices.Get(v.fight.id)
    end
    NS.Slash:OnSlash("test")
    local plain, rec = read()
    assertTrue(plain.live.pet ~= nil and NS.Slices.PlayerOnly(rec), "plain test mode: the pet beside the player")
    local playerDamage, petDamage, playerMax = plain.live.player.total, plain.live.pet.total, plain.chartView.max
    NS.Slash:OnSlash("test merged")
    assertEqual(NS.Preview.Mode(), "test", "switched in place")
    assertEqual(NS.Preview.Diagnose().phase, "merged", "the held state")
    local v, merged = read()
    assertEqual(v.live.pet, nil, "no pet part")
    assertEqual(v.live.petDash, NS.Compat.IsForever(), "the Pet row's dash is the folding client's")
    assertEqual(v.live.player.total, playerDamage + petDamage, "the pet's damage in the player's total")
    assertFalse(NS.Slices.PlayerOnly(merged), "the chart's steps hold the pet's damage too")
    assertTrue(v.chartView.max > playerMax, "the chart on the merged scale")
    local named = false
    for _, s in ipairs(v.live.player.spells) do named = named or s.creatureName == NS.MockFights.Character("me").petName end
    assertTrue(named, "the pet's own rows are in the list, named")
    NS.Slash:OnSlash("test")
    assertFalse(NS.Preview.IsActive(), "a bare /ct test turns it off")
    NS.Slash:OnSlash("test merged")
    assertTrue(NS.IsTestMode(), "from off, through the Test mode row, so the box follows")
    assertEqual(NS.Preview.Diagnose().phase, "merged")
    untouched(NS)
    NS.Preview.Stop()
    NS.Slash:OnSlash("test")
    assertTrue(NS.Hud.View().live.pet ~= nil, "the next plain test mode has the pet beside again")
    NS.Preview.Stop()
end)

test("preview: the first-run skin picker shows the HUD's sample in the skin, and its close puts it back", function()
    local inst = T.load{ loginPicker = true, mutate = function(m) installPaint(m) end }
    local NS = inst.NS
    assertEqual(NS.Preview.Mode(), "test", "the picker shown with the HUD hidden turns test mode on")
    assertTrue(NS.Hud.IsShown())
    NS.HideSkinPicker()
    assertFalse(NS.Preview.IsActive(), "the picker's close ends what it turned on")
    assertFalse(NS.ResultsSource.IsMock())
end)

-- The owner's first-run ruling (PF-LK-04 of Ka0sAddonsCommonTasks docs/2026-12-10-PERF_FINDINGS_
-- REMEDIATION): a new profile whose player just closes the skin picker wears the client's default,
-- WoW Forever on Forever and Ka0s Default on Retail. This host's profile default is already
-- Skin:DefaultSkin() (defaults/Profile.lua), so the library's settle (OptionsSkinPickerQueue minor 3)
-- finds a skin stored and the close keeps it; the case pins that the close leaves it applied.
test("preview: the first-run skin picker closed with no choice leaves the client's default skin", function()
    local inst = T.load{ loginPicker = true, mutate = function(m) installPaint(m) end }
    local NS, M = inst.NS, inst.mocks
    local Skin = M.LibStub("LibKa0s-Skin-1.0")
    local want = (os.getenv("KA0S_KIT_CLIENT") == "forever") and "forever" or "ka0s"
    assertEqual(Skin:DefaultSkin(), want, "the client's default skin")
    local f = NS.Helpers.SkinPicker(NS.SkinPickerSpec())
    assertTrue(f ~= nil and f.close ~= nil, "the first-run picker is up, with its close control")
    f.close:__fire("OnClick")
    assertTrue(NS.db.profile.skin.pickerSeen, "the player's close marks the picker seen")
    local _, stored = NS.SkinChoice()
    assertEqual(stored, want, "the stored skin is the client's default")
    local _, worn = Skin:GetChoice("CombatTrail")
    assertEqual(worn, want, "the worn skin is the client's default")
end)

-- ── the sample Combat Sequence (owner feedback round 4, R4-CT-01) ───────────────────────────────

-- The shown rows' Event cells of a table view, top down.
local function events(view)
    local out = {}
    for _, r in ipairs(view:Rows()) do
        if r:IsShown() then out[#out + 1] = r.text.event:GetText() end
    end
    return out
end

local function kinds(log)
    local n = {}
    for _, e in ipairs(log) do n[e.k] = (n[e.k] or 0) + 1 end
    return n
end

-- The made-up debuff on the player (test-sim 2026-12-09 TS-7): Recently Bandaged on both clients,
-- checked in each client's SpellName (wow 12.1.7.71368, wowf 1.60.1.71346).
local PLAYER_DEBUFF = 11196

-- One sequence line's aura owner: the made-up debuff on the player is the player's, any other debuff
-- the sequence's one target's, a buff the player's; a cast is not checked here.
local function assertAuraOwner(e, K, U)
    local debuff = e.k == K.DEBUFF_ON or e.k == K.DEBUFF_OFF
    if debuff and e.id == PLAYER_DEBUFF then
        assertEqual(e.u, U.player, "the made-up debuff on the player is the player's (TS-7)")
    elseif debuff then
        assertEqual(e.u, U.target, "a debuff is the target's")
        assertEqual(e.g, 1, "on the sequence's one target")
    elseif e.k == K.BUFF_ON or e.k == K.BUFF_OFF then
        assertEqual(e.u, U.player, "a buff is the player's")
    end
end

-- The aura spell ids of the client's sample rotation, the made-up player debuff included.
local function clientAuras(NS)
    if NS.Compat.IsForever() then return { [3045] = true, [25295] = true, [PLAYER_DEBUFF] = true } end
    return { [19574] = true, [359844] = true, [217200] = true, [466930] = true, [PLAYER_DEBUFF] = true }
end

test("preview: a sample record carries a Combat Sequence: every plan cast, and made-up buffs and debuffs", function()
    local NS = fresh()
    local K, U = NS.CombatLog.KIND, NS.CombatLog.UNIT
    local record, plan = NS.MockFights.Record({ id = "seq", length = 60, dps = 1000, board = "vorasius",
                                                who = NS.MockFights.Character("me") })
    local log, dropped, targets = NS.CombatLog.Of(record)
    assertTrue(log ~= nil, "Results finds a saved sequence on the sample record")
    assertEqual(dropped, 0)
    local n = kinds(log)
    assertEqual(n[K.CAST], #plan.casts, "one CAST line per plan cast")
    assertTrue((n[K.BUFF_ON] or 0) > 0 and (n[K.DEBUFF_ON] or 0) > 0, "buffs and debuffs gained")
    assertTrue((n[K.DEBUFF_OFF] or 0) > 0, "and a debuff lost")
    assertEqual(targets[1].name, NS.MockFights.Board("vorasius").target.name, "the board's target is the sequence's target")
    local last = -math.huge
    for _, e in ipairs(log) do
        assertTrue(e.t >= last, "oldest first")
        assertTrue(e.t <= plan.length, "nothing past the fight")
        last = e.t
        assertAuraOwner(e, K, U)
    end
    -- The auras are the client's own spells.
    local want = clientAuras(NS)
    for _, e in ipairs(log) do
        if e.k ~= K.CAST then assertTrue(want[e.id], "an aura of the client's rotation: " .. tostring(e.id)) end
    end
    assertEqual(NS.MockFights.SequenceOf(plan), NS.MockFights.SequenceOf(plan), "pure: the same plan, the same lines")
end)

-- The Combat Sequence's *Debuffs on you* rows had nothing to draw in test mode (TS-7): each client's
-- rotation now carries a made-up debuff on the player, which feeds the sequence only (no cast, no
-- damage, no lane icon), gained and, inside a long enough fight, lost.
-- red under: no player-debuff row in the rotation.
test("preview: a sample sequence carries a debuff on the player, gained and lost", function()
    local NS = fresh()
    local K, U = NS.CombatLog.KIND, NS.CombatLog.UNIT
    local _, plan = NS.MockFights.Record({ id = "onme", length = 200, dps = 1000, board = "vorasius",
                                           who = NS.MockFights.Character("me") })
    local on, off = 0, 0
    for _, e in ipairs(NS.MockFights.SequenceOf(plan)) do
        if e.u == U.player and e.id == PLAYER_DEBUFF then
            if e.k == K.DEBUFF_ON then on = on + 1 elseif e.k == K.DEBUFF_OFF then off = off + 1 end
            assertEqual(NS.CombatLog.CategoryOf(e.k, e.u, e.id), "playerDebuffs", "drawn under Debuffs on you")
        end
    end
    assertTrue(on > 0, "gained")
    assertTrue(off > 0, "and lost")
    for _, c in ipairs(plan.casts) do assertTrue(c.spellID ~= PLAYER_DEBUFF, "never a cast, so never a lane icon") end
    for _, h in ipairs(plan.hits) do assertTrue(h.id ~= PLAYER_DEBUFF, "never damage") end
    -- Test mode's held fight shows it gained in the drawer's sequence.
    NS.ToggleTestMode()
    local CL, seen = NS.CombatLog, false
    for n = CL.First(), CL.Seq() do
        local e = CL.Line(n)
        if e and e.k == K.DEBUFF_ON and e.u == U.player and e.id == PLAYER_DEBUFF then seen = true end
    end
    assertTrue(seen, "test mode's held sequence carries it")
    NS.ToggleTestMode()
end)

test("preview: a long sample fight keeps the newest lines a saved fight keeps, and counts the rest", function()
    local NS = fresh()
    local record = NS.MockFights.Record({ id = "long", length = 600, dps = 1000, board = "vorasius",
                                          who = NS.MockFights.Character("me") })
    local log, dropped = NS.CombatLog.Of(record)
    assertEqual(#log, NS.Constants.LOG.MAX_PER_FIGHT, "the default lines kept")
    assertTrue(dropped > 0, "the rest counted")
end)

test("preview: test mode's history has a sequence on every fight", function()
    local NS = fresh()
    for _, r in ipairs(NS.MockFights.Dataset().fights) do
        assertTrue(NS.CombatLog.Of(r) ~= nil, "a sample fight with no sequence: " .. tostring(r.id))
    end
end)

test("preview: test mode shows the sample sequence in the HUD drawer, and none of it reaches the real ring", function()
    local NS, M = fresh()
    local CL = NS.CombatLog
    local seq0, ring0 = CL.Seq(), CL.__ringCount()
    NS.SetByPath("sequence.drawer.shown", true)
    NS.ToggleTestMode()
    M.__fireTimers()
    assertTrue(CL.SampleActive(), "the sample sequence is up")
    local startT, from = CL.Window()
    assertTrue(startT ~= nil and from ~= nil, "the views have a window")
    assertTrue(CL.Seq() > 0, "sample lines up to the held moment")
    local ui = NS.HudLog.__ui()
    assertTrue(ui ~= nil and ui.frame:IsShown(), "the drawer is open")
    local shown = events(ui.table)
    assertTrue(#shown > 0, "the drawer draws the sample's rows")
    assertFalse(ui.table.empty:IsShown(), "no empty text")
    assertEqual(CL.__ringCount(), ring0, "no sample line in the real ring")
    -- Time passes: the held moment stays still.
    local held = CL.Seq()
    for _ = 1, 8 do
        M.__now = M.__now + 0.25
        M.__fireTimers()
    end
    assertEqual(CL.Seq(), held, "test mode holds the sequence still")
    NS.ToggleTestMode()
    assertFalse(CL.SampleActive(), "test mode's end drops the sample")
    assertEqual(CL.Seq(), seq0, "the real ring is as it was")
    assertEqual(CL.Window(), nil, "no window after it: no fight was seen")
    assertEqual(CL.__ringCount(), ring0)
end)

test("preview: test mode shows the sample sequence in the detached window too", function()
    local NS, M = fresh()
    NS.SetByPath("sequence.home", "detached")
    NS.SetByPath("sequence.drawer.shown", true)
    NS.ToggleTestMode()
    M.__fireTimers()
    local ui = NS.LogWindow.__ui()
    assertTrue(ui ~= nil and ui.frame:IsShown(), "the detached window is up")
    assertTrue(#events(ui.table) > 0, "it draws the sample's rows")
    NS.ToggleTestMode()
end)

test("preview: a real fight's capture never takes a sample line", function()
    local NS = fresh()
    local CL = NS.CombatLog
    CL.UseSample(990)
    CL.SampleAppend(995, CL.KIND.CAST, CL.UNIT.player, 133)
    CL.Begin("real", 1000)
    CL.EndSample()
    local log = CL.Finish("real")
    assertEqual(#(log or {}), 0, "the capture's pre-pull is read from the real ring")
end)

test("preview: the Results window's Combat Sequence section draws a sample fight's sequence", function()
    local NS = fresh()
    NS.ToggleTestMode()
    local id = NS.ResultsSource.All()[1].id
    assertTrue(NS.Results.ShowFight(id))
    local g = NS.Results.__ui().detail.log
    assertTrue(#events(g.table) > 0, "rows, not 'No combat sequence was saved for this fight'")
    NS.ToggleTestMode()
end)

-- ── the lanes' marker (test-sim 2026-12-09 TS-1; preview-mode, *A test mode MUST say so on the
-- display*, *Where the strip sits*; anti-pattern #97) ─────────────────────────────────────────────
-- Each lane the player positions on its own (free, or on its unit frame) wears the library's strip on
-- its top edge while test mode or a sim feeds it; a lane docked to the other lane rides under that
-- lane's strip and wears none.
-- red under: the lanes building no strip (LaneAnchor.Strip answers nil in test mode).

test("preview: test mode puts a strip on each free lane, and the sim its cyan one; a docked lane carries none", function()
    local NS, M = fresh()
    local A = NS.LaneAnchor
    assertEqual(NS.db.profile.lanes.pet.anchor.mode, "dock", "the Pet lane is docked by default")
    assertTrue(NS.Preview.Start())
    local strip = A.Strip("player", "test")
    assertTrue(strip ~= nil and strip:IsShown(), "the Player lane wears the test strip")
    assertEqual(strip:GetParent(), NS.LaneRender.Get("player"), "parented to the lane, so it moves and hides with it")
    assertEqual(A.Strip("pet", "test"), nil, "the docked Pet lane wears none")
    -- The Pet lane set free wears its own.
    NS.SetByPath("lanes.pet.anchor.mode", "free")
    local pet = A.Strip("pet", "test")
    assertTrue(pet ~= nil and pet:IsShown(), "a free Pet lane wears its own strip")
    NS.Preview.Stop()
    assertFalse(strip:IsShown(), "test mode's end hides the Player lane's strip")
    assertFalse(pet:IsShown(), "and the Pet lane's")
    -- The sim wears the cyan one, never the test one.
    assertTrue(NS.Sim.Start("newbest"))
    M.__fireTimers()
    local sim = A.Strip("player", "sim")
    assertTrue(sim ~= nil and sim:IsShown(), "a sim puts its own strip on the lane")
    assertFalse(strip:IsShown(), "and never the test strip")
    NS.Preview.Stop()
    assertFalse(sim:IsShown(), "the sim's stop hides it")
    -- Docked again, the Pet lane's strip goes.
    NS.SetByPath("lanes.pet.anchor.mode", "dock")
    assertTrue(NS.Preview.Start())
    assertFalse(pet:IsShown(), "a docked lane's strip stays hidden")
    NS.Preview.Stop()
end)

-- The detached Combat Sequence window draws the sample sequence too, so it says so under its title bar
-- (test-sim 2026-12-09 TS-2; preview-mode, *Where the strip sits*, the window bullet).
-- red under: the window building no strip (its testStrip and simStrip never made).

test("preview: the detached Combat Sequence window carries the test strip, and the sim's in a sim", function()
    local NS, M = fresh()
    NS.SetByPath("sequence.home", "detached")
    NS.SetByPath("sequence.drawer.shown", true)
    local ui = NS.LogWindow.__ui()
    assertTrue(ui == nil or ui.testStrip == nil or not ui.testStrip:IsShown(), "no strip on the player's own log")
    NS.ToggleTestMode()
    M.__fireTimers()
    ui = NS.LogWindow.__ui()
    assertTrue(ui ~= nil and ui.frame:IsShown(), "the detached window is up")
    assertTrue(ui.testStrip ~= nil and ui.testStrip:IsShown(), "it wears the test strip")
    assertTrue(ui.simStrip == nil or not ui.simStrip:IsShown(), "and not the sim's")
    NS.ToggleTestMode()
    assertFalse(ui.testStrip:IsShown(), "test mode's end takes it down")
    assertTrue(NS.Sim.Start("newbest"))
    for _ = 1, 12 do
        M.__now = M.__now + 0.5
        M.__fireTimers()
    end
    assertTrue(NS.CombatLog.SampleActive(), "the sim's sequence is up")
    assertTrue(ui.simStrip ~= nil and ui.simStrip:IsShown(), "a sim wears the cyan strip")
    assertFalse(ui.testStrip:IsShown(), "never the test one")
    NS.Preview.Stop()
    assertFalse(ui.simStrip:IsShown(), "the sim's stop takes it down")
end)
