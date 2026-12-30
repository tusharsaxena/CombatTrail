-- tests/test_confirm_combat.lua — the settings pages' own confirmations refuse in combat (options-ui-§2,
-- *A host confirmation is refused in combat too*; anti-pattern #132; LibKa0s Options minor 41). A
-- StaticPopup sits at DIALOG above the page's combat cover, so it can be accepted mid-pull, past the
-- library's write seam. Each of the three (Reset all settings, Purge history…, Reset lane…) asks
-- O.RefuseInCombat on the press, before StaticPopup_Show, and again at the top of OnAccept, and a
-- refused act writes nothing. The library prints its one gray notice per combat; the host adds no
-- sentence of its own. `/ct resetall` opens the same popup and keeps the slash verb's own rule.

local T = _G.CT_TEST
local test, assertEqual, assertTrue, assertNil = T.test, T.assertEqual, T.assertTrue, T.assertNil

local DAY = 86400

--- Popups recorded, not shown, and the combat lock read off a flag the case flips.
local function load()
    local state = { combat = false }
    local inst = T.load({ mutate = function(m)
        m.__popups = {}
        m.StaticPopup_Show = function(name, _, _, data) m.__popups[#m.__popups + 1] = { name = name, data = data } end
        m.InCombatLockdown = function() return state.combat end
    end })
    local O = inst.mocks.LibStub("LibKa0s-Options-1.0")
    return inst, state, O.STRINGS.COMBAT_LOCKED_NOTICE
end

local n = 0
local function fight(t)
    n = n + 1
    return {
        schema = 1, id = "cc-" .. n, t = t, duration = 60, status = "final",
        who = { name = "Mockflame", realm = "Mockrealm", client = "retail", specID = 63 },
        identity = { content = "world", targetName = "Boar" }, dps = 100,
    }
end

--- True when the chat holds exactly one line, and it is the library's notice (behind the addon's tag).
local function onlyNotice(M, NOTICE)
    local lines = M.__printed()
    return #lines == 1 and lines[1]:find(NOTICE, 1, true) ~= nil, table.concat(lines, " | ")
end

-- red under: any of the three presses calling StaticPopup_Show without asking O.RefuseInCombat first
test("confirm combat: in combat each press opens no popup, and the library's notice prints once", function()
    local inst, state, NOTICE = load()
    local NS, M = inst.NS, inst.mocks
    state.combat = true
    M.__resetPrinted()
    NS.ShowResetAll(true)
    NS.HistoryPage.ConfirmPurge()
    NS.LanesPage.ConfirmReset("player")
    assertEqual(#M.__popups, 0, "a popup opened in combat")
    local ok, chat = onlyNotice(M, NOTICE)
    assertTrue(ok, "one gray notice, the library's, and nothing of the host's: " .. chat)
end)

-- red under: an OnAccept that does not ask O.RefuseInCombat (the popup was opened before the pull)
test("confirm combat: an accept that arrives in combat writes nothing", function()
    local inst, state, NOTICE = load()
    local NS, M = inst.NS, inst.mocks
    local old = fight(os.time() - 100 * DAY)
    NS.Recorder.Save(old)
    assertTrue(NS.SetByPath("lanes.player.width", 600))
    assertTrue(NS.SetByPath("lanes.pet.width", 300))
    NS.ShowResetAll(true)
    NS.HistoryPage.ConfirmPurge()
    NS.LanesPage.ConfirmReset("pet")
    assertEqual(#M.__popups, 3, "out of combat, each press asks")
    state.combat = true
    M.__resetPrinted()
    for _, p in ipairs(M.__popups) do M.StaticPopupDialogs[p.name].OnAccept(nil, p.data) end
    assertEqual(NS.db.profile.lanes.player.width, 600, "Reset all settings wrote")
    assertEqual(NS.db.profile.lanes.pet.width, 300, "Reset lane wrote")
    assertTrue(NS.db.global.fights[old.id] ~= nil, "Purge history removed a fight")
    local ok, chat = onlyNotice(M, NOTICE)
    assertTrue(ok, "one gray notice over three refusals: " .. chat)
end)

test("confirm combat: out of combat each accept runs as before", function()
    local inst = load()
    local NS, M = inst.NS, inst.mocks
    local old = fight(os.time() - 100 * DAY)
    NS.Recorder.Save(old)
    assertTrue(NS.SetByPath("lanes.player.width", 600))
    assertTrue(NS.SetByPath("lanes.pet.width", 300))
    NS.HistoryPage.ConfirmPurge()
    NS.LanesPage.ConfirmReset("pet")
    for _, p in ipairs(M.__popups) do M.StaticPopupDialogs[p.name].OnAccept(nil, p.data) end
    assertEqual(NS.db.profile.lanes.pet.width, NS.defaults.profile.lanes.pet.width, "Reset lane ran")
    assertNil(NS.db.global.fights[old.id], "Purge history ran")
    NS.ShowResetAll(true)
    local p = M.__popups[#M.__popups]
    M.StaticPopupDialogs[p.name].OnAccept(nil, p.data)
    assertEqual(NS.db.profile.lanes.player.width, NS.defaults.profile.lanes.player.width, "Reset all settings ran")
end)

-- The slash verb is not the options surface (options-ui-§2): its popup's accept keeps the verb's rule.
-- red under: the accept refusing whatever opened the popup
test("confirm combat: a /ct resetall popup accepted in combat still resets", function()
    local inst, state = load()
    local NS, M = inst.NS, inst.mocks
    assertTrue(NS.SetByPath("lanes.player.width", 600))
    NS.Slash:OnSlash("resetall")
    local p = M.__popups[#M.__popups]
    assertEqual(p.name, "COMBATTRAIL_RESET_ALL")
    state.combat = true
    M.StaticPopupDialogs[p.name].OnAccept(nil, p.data)
    assertEqual(NS.db.profile.lanes.player.width, NS.defaults.profile.lanes.player.width)
end)
