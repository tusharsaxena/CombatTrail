-- tests/test_figure_boxes.lua: every small box that shows a figure has the one look (skinning-§12, the
-- owner's ruling of 2026-12-26): the skin's Card with no slot remapped, the label first in text.muted,
-- the figure under it in text.highlight, a last line in text.muted; a one-line box has its label in
-- text.muted and its value in text.body. A figure keeps a color of its own only where the color means
-- something. Held on the DPS HUD (live and over), the Race window, the fight detail and the compare,
-- and on what the Insights charts are handed; the charts' own card is the library's.

local T = _G.CT_TEST
local test, assertEqual, assertTrue, assertFalse =
    T.test, T.assertEqual, T.assertTrue, T.assertFalse
local H = dofile(T.root .. "/tests/hud_fixture.lua")(T)
local F = dofile(T.root .. "/tests/race_fixture.lua")(T)
local installPaint = dofile(T.root .. "/tests/_kit/mock_paint.lua")

local SKINS = { "ka0s", "obsidian" }
local FIGHT = { damage = 40000, dps = 1000, duration = 40, spells = { { id = 133, dmg = 40000, dps = 1000 } },
                pet = { damage = 8000, dps = 200, spells = { { id = 17253, dmg = 8000, dps = 200 } } },
                enemies = { { name = "Angry Boar", creatureID = 1985, damage = 48000 } } }

local function rgba(...) return ("%.3f %.3f %.3f %.3f"):format((...), select(2, ...), select(3, ...), select(4, ...) or 1) end

-- `fs` is drawn in the live skin's color token `token`.
local function inToken(NS, fs, token, what)
    assertEqual(rgba(fs:GetTextColor()), rgba(NS.Skin.Color(token)), what .. " in " .. token)
end

-- `frame` wears the skin's Card as it is.
local function plainCard(inst, frame, what)
    local rec = inst.mocks.LibStub("LibKa0s-Skin-1.0").painted[frame]
    local call = rec and rec.calls.Card
    assertTrue(call ~= nil, what .. ": painted by S.Card")
    local opts = call[1]
    assertTrue(type(opts) ~= "table" or opts.tokens == nil, what .. ": no slot remapped")
    local S = inst.NS.Skin
    assertEqual(rgba(frame:GetBackdropColor()), rgba(S.Color("card.bg")), what .. ": the fill")
    assertEqual(rgba(frame:GetBackdropBorderColor()), rgba(S.Color("card.border")), what .. ": the edge")
end

-- The label stands on the box's top line, the figure under it.
local function labelFirst(k, what)
    assertEqual(k.label.__points[1][1], "TOPLEFT", what .. ": the label on the top line")
    assertFalse(tostring(k.value.__points[1][1]):find("TOP", 1, true) ~= nil, what .. ": the figure under it")
end

local function box(inst, k, what, figure)
    plainCard(inst, k.frame, what)
    labelFirst(k, what)
    inToken(inst.NS, k.label, "text.muted", what .. "'s label")
    inToken(inst.NS, k.value, figure or "text.highlight", what .. "'s figure")
end

-- Run `fn(key)` under each skin, then put the player's skin back.
local function underSkins(inst, fn)
    local Skin = inst.mocks.LibStub("LibKa0s-Skin-1.0")
    local source, skin = Skin:GetChoice("CombatTrail")
    for _, key in ipairs(SKINS) do
        Skin:SetChoice("CombatTrail", "ka0s", key)
        inst.mocks.__fireTimers()
        fn(key)
    end
    Skin:SetChoice("CombatTrail", source, skin)
end

local function hudBoxes(inst, Hud, state)
    local w = H.body(Hud, state).w
    underSkins(inst, function(key)
        for _, name in ipairs({ "damage", "dps" }) do
            local what = ("%s: the %s HUD's %s box"):format(key, state, name)
            box(inst, w[name], what)
            assertTrue(w[name].petValue:IsShown(), what .. ": the pet's line")
            inToken(inst.NS, w[name].petLabel, "text.muted", what .. "'s Pet")
            inToken(inst.NS, w[name].petValue, "text.muted", what .. "'s pet figure")
        end
    end)
end

test("figure boxes: the HUD's Damage and DPS boxes are the skin's Card, muted label, white figure, live and over", function()
    local inst, meter, Hud = H.fresh({ pet = true })
    H.start(inst, meter, 1, FIGHT, 10)
    H.tick(inst, 11.5, 13)
    hudBoxes(inst, Hud, "live")
    H.finish(inst, 10, 40)
    assertEqual(Hud.State(), "over")
    hudBoxes(inst, Hud, "over")
end)

test("figure boxes: the player's own box and figure colors win, and the skin's is the Card again after", function()
    local inst, meter, Hud = H.fresh({ pet = true })
    H.start(inst, meter, 1, FIGHT, 10)
    local k = H.body(Hud, "live").w.damage
    local red, seeThrough = { r = 1, g = 0, b = 0, a = 1 }, { r = 0, g = 0, b = 1, a = 0.2 }
    H.setHud(inst, "figures.boxBg", seeThrough)
    H.setHud(inst, "figures.boxBorder", red)
    H.setHud(inst, "figures.fontColor", red)
    plainCard(inst, k.frame, "the swatches unread while the skin's color is on")
    for _, key in ipairs({ "boxBgFromSkin", "boxBorderFromSkin", "fontColorFromSkin" }) do
        H.setHud(inst, "figures." .. key, false)
    end
    assertEqual(rgba(k.frame:GetBackdropColor()), rgba(0, 0, 1, 0.2), "your background, its opacity kept")
    assertEqual(rgba(k.frame:GetBackdropBorderColor()), rgba(1, 0, 0, 1), "your border")
    assertEqual(rgba(k.value:GetTextColor()), rgba(1, 0, 0, 1), "your figure color")
    for _, key in ipairs({ "boxBgFromSkin", "boxBorderFromSkin", "fontColorFromSkin" }) do
        H.setHud(inst, "figures." .. key, true)
    end
    box(inst, k, "back on the skin's")
end)

test("figure boxes: the Race window's figures and one-line cards have the look", function()
    if T.NS.Compat.IsForever() then return end
    local inst = T.load{ mutate = installPaint }
    local NS = inst.NS
    local function body(state)
        assertTrue(NS.Preview.TestRace(state), "the sample race held at " .. state)
        local ui = NS.RaceWindow.__ui()
        assertEqual(ui.current, state)
        return ui.body[state].w
    end
    local w = body("result")
    box(inst, w.score, "result: score")
    box(inst, w.dps, "result: race DPS")
    w = body("running")
    plainCard(inst, w.best.card, "Best to beat")
    plainCard(inst, w.now.card, "Best by now")
    for _, fs in ipairs({ w.best.damageLabel, w.best.dpsLabel, w.best.line, w.now.bestLabel, w.now.youLabel }) do
        inToken(NS, fs, "text.muted", "a one-line card's label")
    end
    for _, fs in ipairs({ w.best.damage, w.best.dps, w.now.you }) do inToken(NS, fs, "text.body", "its value") end
    inToken(NS, w.now.value, "ct.info", "the best's figure keeps the best's blue")
end)

test("figure boxes: the Race window's Stop! boxes have a muted last line under the figure", function()
    if T.NS.Compat.IsForever() then return end
    local S = F.fresh({ mutate = installPaint })
    assertTrue(F.arm(S, 30, 100))
    local start = F.pull(S, 101)
    F.damage(S, 25, start + 1, start + 31, 1)
    S.NS.RaceWindow.Show()
    S.NS.RaceWindow.Refresh()
    local ui = S.NS.RaceWindow.__ui()
    assertEqual(ui.current, "stop")
    local inst = { NS = S.NS, mocks = S.M }
    for _, name in ipairs({ "tail", "combat" }) do
        local k = ui.body.stop.w[name]
        box(inst, k, "Stop!: " .. name)
        inToken(S.NS, k.caption, "text.muted", name .. "'s last line")
    end
end)

-- The sample history's first fight, open in the detail.
local function results()
    local inst = T.load{ mutate = installPaint }
    assertTrue(inst.NS.Preview.Start({ mode = "test" }), "test mode")
    local NS = inst.NS
    assertTrue(NS.Results.ShowFight(NS.ResultsSource.All()[1].id))
    return inst, NS, NS.Results.__ui().detail
end

test("figure boxes: the fight detail's four boxes have the look, the Delta's figure its meaning color", function()
    local inst, NS, pane = results()
    underSkins(inst, function(key)
        for _, name in ipairs({ "damage", "dps", "meterDps" }) do box(inst, pane.w[name], key .. ": " .. name) end
        local _, _, color = NS.ResultsDetail.DeltaBox(pane.record, pane.deltaCtx)
        box(inst, pane.w.deltaBox, key .. ": the Delta box", color.token)
    end)
end)

test("figure boxes: the compare's three boxes have the look, the change its meaning color", function()
    local inst, NS, pane = results()
    assertTrue(NS.ResultsCompare.Open(pane), "the compare opens")
    local ui = NS.ResultsCompare.__ui()
    underSkins(inst, function(key)
        for i, k in ipairs(ui.kpis) do box(inst, k, key .. ": box " .. i) end
        inToken(NS, ui.kpis[3].change, "text.muted", key .. ": the length's change, no better or worse")
    end)
end)

test("figure boxes: the Insights charts are handed text.muted for a card's caption", function()
    local inst = T.load{ mutate = installPaint }
    assertEqual(inst.NS.ChartsHost().colors.caption.token, "text.muted")
end)
