-- tests/test_fade.lua — the fade (LibKa0s#98; Ka0sAddonsCommonTasks docs/2026-12-15-FADE_AND_FOLDED_MARKER,
-- item FF-2, calls C1 to C5 and C8). General > Window's three rows, the Tool window scale beside them
-- (LibKa0s#167), the default a composed row's tooltip says (LibKa0s#168), the config the fader reads,
-- and every window this addon builds and the two cast lanes routed through the fader
-- (core/WidgetsSetup.lua NS.FadeShow, NS.FadeHide, NS.FadeShown, NS.FadeEnded, NS.FadeAlpha).
--
-- The kit runs every fade instant (LIBKA0S_FADE_MODE, kit revision 76), so the other suites assert end
-- states unchanged. These cases switch the library to "live" and step it (W.FadeStep, W.FadeFinish),
-- then put the mode back. Each family's case asserts the three end states the plan names: shown at its
-- resting alpha after the fade-in, hidden after the fade-out (the real Hide only at its end), and a
-- show during a fade-out turning it back without the frame ever hiding.
--
-- The last section (test-sim 2026-12-16, docs/test-sim/2026-12-16/) watches test mode's and the sim's
-- routes through the fader: the windows and the lane `/ct test` or a scenario opens fade in, the stop
-- fades them out, and the fade's own Hide is no close.

local T = _G.CT_TEST
local test, assertEqual, assertTrue, assertFalse = T.test, T.assertEqual, T.assertTrue, T.assertFalse
local installPaint = dofile(T.root .. "/tests/_kit/mock_paint.lua")

local function retail() return not T.NS.Compat.IsForever() end

-- A fresh instance whose named frames (every window and lane here) fire OnHide when a Hide takes a
-- shown frame down, as the client does (the kit's Hide fires no script): the case the windows' OnHide
-- must tell apart, the fade-out's own Hide from Escape's.
local function fresh()
    local inst = T.load{ mutate = function(m)
        installPaint(m)
        m.StaticPopup_Show = function() end
        m.StaticPopup_Hide = function() end
        local create = m.CreateFrame
        m.CreateFrame = function(kind, name, ...)
            local f = create(kind, name, ...)
            if type(name) ~= "string" then return f end
            local hide = f.Hide
            rawset(f, "Hide", function(self)
                local was = self:IsShown()
                hide(self)
                if was and self.__fire then self:__fire("OnHide") end
            end)
            return f
        end
    end }
    inst.W = inst.mocks.LibStub("LibKa0s-Widgets-1.0")
    if retail() then
        inst.NS.SetByPath("race.autoShow", false)
        inst.NS.SetByPath("race.autoShowHud", false)
    end
    return inst, inst.NS
end

-- Run `body(W)` with the fade live, the mode restored whatever happens.
local function live(inst, body)
    local W = inst.W
    W.FadeMode("live")
    local ok, err = pcall(body, W)
    W.FadeFinish()
    W.FadeMode(nil)
    if not ok then error(err, 0) end
end

local function near(a, b) return math.abs((a or -1) - b) < 1e-6 end

-- The three end states for one family. `open()` and `close()` are the addon's own paths, `frame()`
-- answers the window's frame and `up()` the window's own "is it up".
local function threeStates(inst, what, open, close, frame, up)
    live(inst, function(W)
        open()
        local f = frame()
        assertTrue(f:IsShown(), what .. ": shown at once")
        assertEqual(W.FadeIsFading(f), "in", what .. ": fading in")
        assertTrue(f:GetAlpha() < 0.01, what .. ": from alpha 0")
        local rest = W.FaderOf(f):RestingAlpha()
        W.FadeFinish()
        assertTrue(near(f:GetAlpha(), rest), what .. ": at its resting alpha after the fade-in")
        close()
        assertTrue(f:IsShown(), what .. ": still drawn while it fades out")
        assertFalse(up(), what .. ": logically hidden from the start of the fade-out")
        assertEqual(W.FadeIsFading(f), "out", what .. ": fading out")
        W.FadeStep(0.1)
        assertTrue(f:GetAlpha() < rest and f:GetAlpha() > 0, what .. ": half way down")
        -- A show during the fade-out turns it back: the frame never hides.
        open()
        assertTrue(f:IsShown() and up(), what .. ": reversed, up again")
        assertEqual(W.FadeIsFading(f), "in", what .. ": fading back in from where it stood")
        W.FadeFinish()
        assertTrue(f:IsShown() and near(f:GetAlpha(), rest), what .. ": reversed to its resting alpha")
        close()
        W.FadeFinish()
        assertFalse(f:IsShown(), what .. ": hidden once the fade-out ends")
        assertFalse(up(), what .. ": and down")
        assertTrue(near(f:GetAlpha(), rest), what .. ": its resting alpha back on the hidden frame")
    end)
end

-- ── the Window tab ─────────────────────────────────────────────────────────────────────────────

-- red under: no Window rows (General's three tabs only) or the rows under another path.
test("fade: General > Window carries the library's three rows, on, 0.2 s and 0.2 s, 0 to 1 in 0.05", function()
    local _, NS = fresh()
    local want = { ["general.fade"] = "bool", ["general.fadeIn"] = "number", ["general.fadeOut"] = "number" }
    local got = {}
    for _, row in ipairs(NS.SchemaForPage("general")) do
        if want[row.path] then
            got[#got + 1] = row.path
            assertEqual(row.type, want[row.path], row.path)
            assertEqual(row.group, "Window", row.path .. ": on the Window tab")
        end
    end
    assertEqual(table.concat(got, ","), "general.fade,general.fadeIn,general.fadeOut", "the rows, in order")
    assertEqual(NS.FindSchemaRow("general.fade").label, "Fade windows and displays")
    local fin = NS.FindSchemaRow("general.fadeIn")
    assertEqual(fin.label, "Fade-in duration (s)")
    assertEqual(fin.min, 0)
    assertEqual(fin.max, 1)
    assertEqual(fin.step, 0.05)
    assertEqual(NS.FindSchemaRow("general.fadeOut").label, "Fade-out duration (s)")
    assertEqual(NS.GetSetting("general.fade"), true)
    assertEqual(NS.GetSetting("general.fadeIn"), 0.2)
    assertEqual(NS.GetSetting("general.fadeOut"), 0.2)
end)

-- CT-21 (options-ui-§24, *The words are the library's*): `strings` only translates the library's words, so
-- the drawn labels and tooltips are its own.
-- red under: a FADE_TIP, FADE_IN_TIP or FADE_OUT_TIP of this addon's own in settings/General.lua's `strings`
test("window tab: the fade rows' labels and tooltips are the library's own words", function()
    local inst, NS = fresh()
    local W = inst.mocks.LibStub("LibKa0s-Options-1.0").WINDOW_STRINGS
    for path, key in pairs({ fade = "FADE", fadeIn = "FADE_IN", fadeOut = "FADE_OUT" }) do
        local row = NS.FindSchemaRow("general." .. path)
        assertEqual(row.label, W[key], path .. ": the label")
        assertEqual(row.desc, W[key .. "_TIP"], path .. ": the tooltip")
    end
end)

-- LK-167 (LibKa0s#167, v1.148.0): FadeRows' opt-in fourth row.
-- red under: FadeRows without `toolScale = true` (three rows), or a profile default without the key.
test("window tab: Tool window scale is the fourth row, 0.5 to 2, default 1", function()
    local inst, NS = fresh()
    local rows = {}
    for _, r in ipairs(NS.SchemaForPage("general")) do
        if r.group == "Window" then rows[#rows + 1] = r end
    end
    assertEqual(#rows, 4)
    local row = rows[4]
    assertEqual(row.path, "general.toolScale")
    assertEqual(row.type, "number")
    assertEqual(row.label, "Tool window scale")
    assertEqual(row.default, 1)
    assertEqual(row.min, 0.5)
    assertEqual(row.max, 2)
    assertEqual(row.step, 0.05)
    assertTrue(row.disabledIf == nil, "the fade switch does not dim it")
    assertEqual(NS.GetSetting("general.toolScale"), 1, "the profile default")
    assertEqual(NS.db.profile.general.toolScale, 1, "stored in the profile")
    assertEqual(inst.W.ToolScale("CombatTrail"), 1)
    NS.SetByPath("general.toolScale", 1.5)
    assertEqual(inst.W.ToolScale("CombatTrail"), 1.5, "the fade source answers it")
end)

-- LK-179 (LibKa0s#179, v1.149.0): the tooltip is composed from the windows settings/General.lua names. This addon
-- opens five of the library's seven, and its Master controls hold a Master scale row.
-- red under: a TOOL_SCALE_TIP of this addon's own, `toolScale = true` (no window named), a window this addon
-- cannot open named, one it opens left out, or masterScale left out.
test("window tab: Tool window scale's tooltip names this addon's own tool windows and Master scale", function()
    local _, NS = fresh()
    local tip = NS.FindSchemaRow("general.toolScale").desc
    for word, here in pairs({ ["debug console"] = true, copy = true, simulator = true, performance = true,
        ["skin picker"] = true, export = false, icon = false }) do
        assertEqual(tip:find(word, 1, true) ~= nil, here, word .. ": " .. tip)
    end
    assertEqual(NS.FindSchemaRow("general.scale").label, "Master scale", "the row the last sentence speaks of")
    assertEqual(tip, "Scales this addon's debug console, copy, simulator, performance and skin picker windows. "
        .. "Separate from Master scale.")
end)

-- red under: a host onChange in place of the library's (the console keeps its size until reopened).
test("window tab: a new Tool window scale reaches the open debug console at once", function()
    local _, NS = fresh()
    NS.DebugLog:Show()
    local f = NS.DebugLog._frameForTest
    assertTrue(f ~= nil and f:IsShown(), "the console is open")
    local got = {}
    rawset(f, "SetScale", function(_, s) got[#got + 1] = s end)
    rawset(f, "GetScale", function() return got[#got] or 1 end)
    NS.SetByPath("general.toolScale", 1.5)
    assertEqual(#got, 1, "resized while open")
    assertTrue(near(got[1], 1.5), "the new scale")
    NS.SetByPath("general.toolScale", 1)
    assertEqual(#got, 2, "and back")
    assertTrue(near(got[2], 1), "the default")
end)

-- LibKa0s#168 (v1.148.0): the default is worked out at the hover, and the library adds nothing to words
-- that already hold "Default: ", so this addon's own must not.
-- red under: a "Default: " typed into a composed row's words, or the row's stamp lost on the way in.
test("window tab: a composed row's tooltip says its default once", function()
    local inst, NS = fresh()
    local H, tip = NS.Helpers, inst.mocks.GameTooltip
    inst.mocks.__subcategories["General"]:__fire("OnShow")
    local ctx = H.__panelFor("general")
    local function hover(path)
        local w = H.RenderField(ctx, NS.FindSchemaRow(path), H.EnsureScroll(ctx))
        local body
        local saved = rawget(tip, "AddLine")
        rawset(tip, "AddLine", function(_, text) body = text end)
        w:__fire("OnEnter")
        rawset(tip, "AddLine", saved)
        return body
    end
    for path, want in pairs({
        ["general.scale"] = "Default: 1.", ["general.fadeIn"] = "Default: 0.2 seconds.",
        ["general.fade"] = "Default: on.", ["general.toolScale"] = "Default: 1.",
    }) do
        local body = hover(path)
        local _, n = body:gsub("Default: ", "")
        assertEqual(n, 1, path .. ": " .. body)
        assertTrue(body:find(want, 1, true) ~= nil, path .. ": " .. body)
    end
end)

-- red under: no W.RegisterFade (the library's defaults stand whatever the rows say).
test("fade: the fader reads the profile's Window rows, a write at once", function()
    local inst, NS = fresh()
    local W = inst.W
    local on, fin, fout = W.FadeConfig("CombatTrail")
    assertTrue(on == true and near(fin, 0.2) and near(fout, 0.2), "the defaults")
    NS.SetByPath("general.fadeIn", 0.5)
    NS.SetByPath("general.fadeOut", 0)
    NS.SetByPath("general.fade", false)
    on, fin, fout = W.FadeConfig("CombatTrail")
    assertFalse(on, "off")
    assertTrue(near(fin, 0.5) and near(fout, 0), "the durations written")
end)

-- ── the windows ────────────────────────────────────────────────────────────────────────────────

-- red under: Hud.Refresh's plain ui.frame:Show() and hideWindow's ui.frame:Hide(), which never fade.
test("fade: the DPS HUD fades in, out, and a show during its fade-out turns it back", function()
    local inst, NS = fresh()
    threeStates(inst, "HUD", function() NS.Hud.Show() end, function() NS.Hud.Hide() end,
        function() return NS.Hud.__ui().frame end, function() return NS.Hud.IsShown() and NS.FadeShown(NS.Hud.__ui().frame) end)
end)

-- red under: a toggle reading the frame's own IsShown (true while it fades out), so its second press
-- hides it again instead of turning it back (C5).
test("fade: the HUD's toggle during a fade-out opens it again", function()
    local inst, NS = fresh()
    live(inst, function(W)
        NS.Hud.Show()
        W.FadeFinish()
        local f = NS.Hud.__ui().frame
        NS.Hud.Toggle()
        assertEqual(W.FadeIsFading(f), "out", "the first press fades it out")
        NS.Hud.Toggle()
        assertEqual(W.FadeIsFading(f), "in", "the second turns it back")
        W.FadeFinish()
        assertTrue(f:IsShown() and NS.Hud.IsShown(), "up")
    end)
end)

-- red under: the OnHide that the fade-out's own Hide reaches taken for the player's close (Escape),
-- which drops `wanted`, so the HUD stays closed when General visibility lets it back.
test("fade: the HUD hidden by General visibility comes back once it allows; the fade's Hide is not a close", function()
    local inst, NS = fresh()
    live(inst, function(W)
        NS.Hud.Show()
        W.FadeFinish()
        local f = NS.Hud.__ui().frame
        NS.SetByPath("general.visibility", "never")
        W.FadeFinish()
        assertFalse(f:IsShown(), "hidden by visibility")
        NS.SetByPath("general.visibility", "always")
        W.FadeFinish()
        assertTrue(f:IsShown(), "back: still wanted")
    end)
end)

-- red under: Escape (a plain Hide by the close stack) mid-fade-in not counted as the player's close.
test("fade: Escape during the HUD's fade-in is still the player's close", function()
    local inst, NS = fresh()
    live(inst, function()
        NS.Hud.Show()
        NS.Hud.__ui().frame:Hide()   -- the close stack
        assertFalse(NS.Hud.IsShown(), "closed by the player")
    end)
end)

-- red under: Results.Refresh's plain ui.frame:Show() and hideWindow's ui.frame:Hide().
test("fade: the Results window fades in, out, and turns back", function()
    local inst, NS = fresh()
    threeStates(inst, "Results", function() NS.Results.Show() end, function() NS.Results.Hide() end,
        function() return NS.Results.__ui().frame end, function() return NS.Results.IsShown() and NS.FadeShown(NS.Results.__ui().frame) end)
end)

-- The Combat Sequence detached by the drawer's own mark (the log open, the HUD up).
local function detachLog(NS)
    NS.Hud.Show()
    NS.HudLog.SetShown(true)
    local d = NS.HudLog.__ui().detach
    d:GetScript("OnClick")(d, "LeftButton")
end

-- red under: LW.Refresh's plain Show and hideWindow's plain Hide.
test("fade: the detached Combat Sequence fades in, out, and turns back", function()
    local inst, NS = fresh()
    detachLog(NS)
    NS.HudLog.SetShown(false)
    threeStates(inst, "Combat Sequence", function() NS.HudLog.SetShown(true) end, function() NS.HudLog.SetShown(false) end,
        function() return NS.LogWindow.__ui().frame end, function() return NS.LogWindow.Visible() end)
end)

-- red under: the fade-out's own Hide taken for Escape, which writes sequence.drawer.shown false.
test("fade: the Combat Sequence hidden by General visibility keeps the log open", function()
    local inst, NS = fresh()
    detachLog(NS)
    live(inst, function(W)
        W.FadeFinish()
        NS.SetByPath("general.visibility", "never")
        W.FadeFinish()
        assertFalse(NS.LogWindow.__ui().frame:IsShown(), "hidden by visibility")
        assertTrue(NS.GetSetting("sequence.drawer.shown") == true, "the log still open")
        NS.SetByPath("general.visibility", "always")
        W.FadeFinish()
        assertTrue(NS.LogWindow.__ui().frame:IsShown(), "back")
    end)
end)

-- red under: RW.Refresh's plain Show and hideWindow's plain Hide. Retail: WoW Forever has no Race window.
test("fade: the Race window fades in, out, and turns back (Retail)", function()
    if not retail() then return end
    local inst, NS = fresh()
    NS.Hud.Show()
    threeStates(inst, "Race window", function() NS.RaceWindow.Show() end, function() NS.RaceWindow.Hide() end,
        function() return NS.RaceWindow.__ui().frame end, function() return NS.RaceWindow.Visible() end)
end)

-- ── the Results window's companions ─────────────────────────────────────────────────────────────

local NOW = os.time()
local n = 0
local function rec(NS, id, dps)
    n = n + 1
    local me = NS.Identity.Who()
    local who = { name = me.name, realm = me.realm, client = me.client, class = me.class or "HUNTER",
                  specID = me.specID, specName = me.specName, ilvl = 721.4 }
    local ident = { content = "raid", targetName = "Vorasius", encounterID = 3176, encounterName = "Vorasius",
                    instanceName = "The Voidspire", difficultyID = 15, difficultyName = "Heroic", isBoss = true }
    return {
        schema = 1, id = id, t = NOW - n * 60, duration = 60, status = "final",
        who = who, identity = ident, boardKey = NS.Identity.BoardKey(ident),
        damage = { merged = dps * 60, player = dps * 60 }, dps = dps, meterDps = dps,
        build = "120105", version = "0.1.0", gearSet = NS.Loadouts.StoreGear({ [1] = "212002:7000" }),
        spells = NS.CastCodec.EncodeSpells({ { spellID = 34026, total = dps * 60, isPet = false } }),
    }
end

local function detailOn(NS)
    assertTrue(NS.Recorder.Save(rec(NS, "best", 3000)))
    assertTrue(NS.Recorder.Save(rec(NS, "this", 2000)))
    NS.Results.ShowFight("this")
    return NS.Results.__ui().detail
end

-- red under: each companion's Open with a plain ui.frame:Show() and its Hide with a plain Hide, or
-- its IsShown reading the frame's own IsShown (true while it fades out).
for _, c in ipairs({ { "ResultsCompare", "compare" }, { "ResultsGear", "gear view" }, { "ResultsTimeline", "timeline" } }) do
    test("fade: the " .. c[2] .. " fades in, out, and turns back", function()
        local inst, NS = fresh()
        local pane = detailOn(NS)
        local mod = NS[c[1]]
        threeStates(inst, c[2], function() mod.Open(pane) end, function() mod.Hide() end,
            function() return mod.__ui().frame end, function() return mod.IsShown() end)
        assertFalse(NS.Results.IsCovered(), c[2] .. ": the cover went with it")
    end)
end

-- ── the cast lanes (HUD displays, C8: the icons inside them never fade) ─────────────────────────

local function setVis(NS, key, value)
    NS.db.profile.lanes.player.visibility[key] = value
    NS.AnnounceSettingsChanged("lanes.player.visibility." .. key, value)
end

-- red under: LaneRender.ApplyVisibility's plain Show and Hide.
test("fade: a cast lane fades in, out, and turns back", function()
    local inst, NS = fresh()
    local f = NS.LaneRender.Get("player")
    setVis(NS, "show", "never")   -- the lane starts shown: hidden first, so the case opens it
    threeStates(inst, "Player lane", function() setVis(NS, "show", "always") end, function() setVis(NS, "show", "never") end,
        function() return f end, function() return NS.FadeShown(f) end)
end)

-- red under: ApplyVisibility's bare SetAlpha, which the next fade-in overwrites with the alpha the
-- fader read when it attached (a display's opacity MUST reach the fader).
test("fade: a lane fades in to its own opacity", function()
    local inst, NS = fresh()
    local f = NS.LaneRender.Get("player")
    setVis(NS, "alphaOOC", 0.5)
    live(inst, function(W)
        setVis(NS, "show", "never")
        W.FadeFinish()
        assertFalse(f:IsShown())
        setVis(NS, "show", "always")
        W.FadeFinish()
        assertTrue(near(f:GetAlpha(), 0.5), "out of combat: 0.5, got " .. tostring(f:GetAlpha()))
    end)
end)

-- red under: Push reading the lane frame's own IsShown, which takes a cast onto a lane fading out.
test("fade: a cast on a lane fading out is dropped", function()
    local inst, NS = fresh()
    live(inst, function(W)
        W.FadeFinish()
        setVis(NS, "show", "never")
        assertEqual(W.FadeIsFading(NS.LaneRender.Get("player")), "out")
        NS.LaneRender.Push("player", { texture = 1, spellID = 133, t = 0, interrupted = false })
        assertEqual(#NS.LaneRender.__icons("player"), 0)
    end)
end)

-- A window's opacity set while it is up is the fader's resting alpha: the next fade-in ends at it.
-- red under: Hud_Appearance.ApplyWindow's, Results applyScale's or LogWindow applyPlacement's bare
-- SetAlpha, which the next fade-in overwrites with the alpha the fader read when it attached.
test("fade: the HUD, the Results window and the Combat Sequence fade in to their opacity after a change", function()
    local inst, NS = fresh()
    detachLog(NS)
    NS.Results.Show()
    live(inst, function(W)
        W.FadeFinish()
        local frames = { hud = NS.Hud.__ui().frame, results = NS.Results.__ui().frame,
                         sequence = NS.LogWindow.__ui().frame }
        NS.SetByPath("hud.window.alpha", 0.5)
        NS.SetByPath("sequence.window.alpha", 0.5)
        NS.SetByPath("general.alpha", 0.8)
        local want = { hud = 0.4, results = 0.8, sequence = 0.4 }
        for k, f in pairs(frames) do
            assertTrue(near(W.FaderOf(f):RestingAlpha(), want[k]), k .. ": resting alpha "
                .. tostring(want[k]) .. ", got " .. tostring(W.FaderOf(f):RestingAlpha()))
        end
        NS.Hud.Hide()
        NS.Results.Hide()
        W.FadeFinish()
        NS.Hud.Show()
        NS.Results.Show()
        W.FadeFinish()
        for k, f in pairs(frames) do
            if f:IsShown() then
                assertTrue(near(f:GetAlpha(), want[k]), k .. ": faded in to " .. tostring(want[k])
                    .. ", got " .. tostring(f:GetAlpha()))
            end
        end
    end)
end)

-- ── the settings ───────────────────────────────────────────────────────────────────────────────

-- red under: the fader not reading `general` (a 0 s fade-out or the switch off still fades).
test("fade: 0 s hides at once, and with the fade off windows show and hide at once", function()
    local inst, NS = fresh()
    live(inst, function(W)
        NS.Results.Show()
        W.FadeFinish()
        local f = NS.Results.__ui().frame
        NS.SetByPath("general.fadeOut", 0)
        NS.Results.Hide()
        assertFalse(f:IsShown(), "0 s: hidden in the call")
        NS.SetByPath("general.fadeOut", 0.2)
        NS.SetByPath("general.fade", false)
        NS.Results.Show()
        assertTrue(f:IsShown() and W.FadeIsFading(f) == nil, "off: shown at once")
        NS.Results.Hide()
        assertFalse(f:IsShown(), "off: hidden at once")
    end)
end)

-- ── test mode and the sim (test-sim 2026-12-16 TS-1, TS-2) ──────────────────────────────────────
-- Every other suite runs test mode and the sim under the kit's instant fade, so the route through the
-- fader is only seen here: each window and lane a mode opens fades in, each it lets go fades out, and
-- the fade's own Hide at the end of a fade-out is never the player's close (NS.FadeEnded).

--- The frames test mode (or a sim) opens with every window closed and the Player lane on In combat:
--- the HUD, the Results window and the lane, plus the Race window on Retail when `race` is set.
local function modeFrames(NS, race)
    local list = {
        { "HUD", NS.Hud.__ui().frame }, { "Results", NS.Results.__ui().frame },
        { "Player lane", NS.LaneRender.Get("player") },
    }
    if race then list[#list + 1] = { "Race window", NS.RaceWindow.__ui().frame } end
    return list
end

local function fadingAll(W, frames, dir, what)
    for _, e in ipairs(frames) do
        assertEqual(W.FadeIsFading(e[2]), dir, what .. ": " .. e[1] .. " fading " .. tostring(dir))
    end
end

--- `/ct test` (or `/ct test race running`) from closed, off, on again inside the fade-out, then off to
--- the end: the fade in, out, turned back, and out with no close counted.
local function testModeRun(race)
    local inst, NS = fresh()
    setVis(NS, "show", "combat")
    assertFalse(NS.LaneRender.Get("player"):IsShown(), "the Player lane is down out of combat")
    assertFalse(NS.Hud.IsShown() or NS.Results.IsShown(), "the HUD and the Results window start closed")
    local on = race and "test race running" or "test"
    local hudCloses = NS.Hud.Closes()
    local rwCloses = retail() and NS.RaceWindow.Closes() or 0
    live(inst, function(W)
        NS.Slash:OnSlash(on)
        assertEqual(NS.Preview.Mode(), "test", "test mode on")
        local frames = modeFrames(NS, race)
        fadingAll(W, frames, "in", "on")
        W.FadeFinish()
        for _, e in ipairs(frames) do
            local f = e[2]
            assertTrue(f:IsShown() and near(f:GetAlpha(), W.FaderOf(f):RestingAlpha()),
                e[1] .. ": at its own resting alpha")
        end
        NS.Slash:OnSlash("test")
        assertFalse(NS.Preview.IsActive(), "off")
        fadingAll(W, frames, "out", "off")
        for _, e in ipairs(frames) do
            assertTrue(e[2]:IsShown(), e[1] .. ": still drawn while it fades out")
            assertFalse(NS.FadeShown(e[2]), e[1] .. ": logically hidden from the start of the fade-out")
        end
        W.FadeStep(0.1)
        NS.Slash:OnSlash(on)
        assertEqual(NS.Preview.Mode(), "test", "on again inside the fade-out")
        fadingAll(W, frames, "in", "turned back")
        W.FadeFinish()
        for _, e in ipairs(frames) do assertTrue(e[2]:IsShown(), e[1] .. ": up again, never hidden") end
        for _, ui in ipairs({ NS.Hud.__ui(), NS.Results.__ui() }) do
            assertTrue(ui.testStrip ~= nil and ui.testStrip:IsShown(), "each window wears its test strip")
        end
        NS.Slash:OnSlash("test")
        W.FadeFinish()
        for _, e in ipairs(frames) do assertFalse(e[2]:IsShown(), e[1] .. ": hidden once the fade-out ends") end
        assertFalse(NS.Hud.IsShown(), "the HUD test mode opened is let go: the third press kept it test mode's")
        assertFalse(NS.Results.IsShown(), "and the Results window")
    end)
    assertEqual(NS.Hud.Closes(), hudCloses, "the fades' own Hides are no close of the HUD")
    if retail() then assertEqual(NS.RaceWindow.Closes(), rwCloses, "nor of the Race window") end
end

-- red under: a preview route that shows or hides the HUD, the Results window or a lane with a bare
-- Show/Hide (no fade observed), or an `opened` read from frame:IsShown() rather than the logical state
-- (the third press then takes the HUD, still drawn, for the player's, and the stop leaves it up).
test("fade: test mode fades its windows and lanes in and out, and a second /ct test inside the fade-out turns them back", function()
    testModeRun(false)
    if retail() then testModeRun(true) end
end)

-- Let `secs` of the sim's clock pass a beat at a time, running the timers due (tests/test_sim.lua's play).
local function playFor(M, secs)
    for _ = 1, math.floor(secs / 0.25 + 0.5) do
        M.__now = M.__now + 0.25
        M.__fireTimers()
    end
end

--- `newbest` from every window closed, the Player lane on In combat: stepped to Combat starts, played
--- to the first hit, then to the Results window; `escape` presses Escape on it inside its fade-in.
--- Answers the Results window's closes before the stop (Preview.ResultsClosed calls), its closes while
--- the stop's fade-out ends (the stop's own Results.Hide aside), and the HUD's.
local function simRun(escape)
    local inst, NS = fresh()
    local M = inst.mocks
    M.__now = 1000
    setVis(NS, "show", "combat")
    local closed, before, byFade = 0, 0, 0
    local resultsClosed = NS.Preview.ResultsClosed
    NS.Preview.ResultsClosed = function() closed = closed + 1; return resultsClosed() end
    local hudCloses = NS.Hud.Closes()
    local lane = NS.LaneRender.Get("player")
    live(inst, function(W)
        assertTrue(NS.Preview.Start({ mode = "sim", scenario = "newbest" }), "newbest started")
        assertEqual(NS.Sim.Diagnose().phase, "parked")
        -- The lanes show while the preview is on (LaneVisibility.Decide), so the lane fades in at the start.
        assertEqual(W.FadeIsFading(lane), "in", "the Player lane fades in as the sim starts")
        assertFalse(NS.Hud.IsShown(), "the HUD waits for the fight")
        local step = NS.Sim.session.Step()
        assertEqual(step and step.kind, "combat", "the Combat starts step")
        playFor(M, NS.MockFights.FIRST_HIT + 0.5)
        local hud = NS.Hud.__ui().frame
        assertEqual(W.FadeIsFading(hud), "in", "the HUD fades in on the fight's first hit")
        W.FadeFinish()
        assertFalse(NS.Results.IsShown(), "no Results window before its step")
        playFor(M, NS.Sim.LENGTH + NS.Sim.SETTLE + NS.Sim.RESULT_HOLD + 1)
        assertEqual(NS.Sim.Diagnose().phase, "results", "the Results window step")
        local results = NS.Results.__ui().frame
        assertEqual(W.FadeIsFading(results), "in", "the Results window fades in at its step")
        if escape then
            results:Hide()   -- the close stack, mid-fade-in
            assertFalse(results:IsShown(), "Escape hides it at once")
            assertFalse(NS.Results.IsShown(), "the player's close")
        else
            W.FadeFinish()
        end
        before = closed
        NS.Preview.Stop()
        local stopped = closed
        for _, e in ipairs({ { "HUD", hud }, { "Player lane", lane } }) do
            assertEqual(W.FadeIsFading(e[2]), "out", e[1] .. ": the stop fades it out")
        end
        if not escape then assertEqual(W.FadeIsFading(results), "out", "Results: the stop fades it out") end
        W.FadeFinish()
        byFade = closed - stopped
        assertFalse(hud:IsShown() or lane:IsShown() or results:IsShown(), "each down once its fade-out ends")
        assertFalse(NS.Results.IsShown(), "the Results window stays closed")
    end)
    NS.Preview.ResultsClosed = resultsClosed
    return before, byFade, NS.Hud.Closes() - hudCloses
end

-- red under: Preview.OpenResults (or the HUD's auto open, or a lane's) showing its frame with a bare
-- Show, so no fade-in is seen; or a Results OnHide that takes the fade's own Hide for a close
-- (Preview.ResultsClosed then runs on the stop's fade-out, and the window's next open is the player's).
test("fade: a sim's windows fade in at their steps and out when it stops; Escape during the Results window's fade-in is still the player's close", function()
    local closed, byFade, hudClosed = simRun(false)
    assertEqual(closed, 0, "no close of the Results window before the stop")
    assertEqual(byFade, 0, "the fade-out's own Hide is no close of the Results window")
    assertEqual(hudClosed, 0, "nor of the HUD")
    closed, byFade, hudClosed = simRun(true)
    assertEqual(closed, 1, "Escape inside the fade-in is the player's close")
    assertEqual(byFade, 0, "and nothing after it")
    assertEqual(hudClosed, 0, "the HUD's fade-out is no close")
    if not retail() then return end
    -- race-newbest (Retail): the Race window opens on the armed race as the sim starts.
    local inst, NS = fresh()
    inst.mocks.__now = 1000
    live(inst, function(W)
        assertTrue(NS.Preview.Start({ mode = "sim", scenario = "race-newbest" }), "race-newbest started")
        local rw = NS.RaceWindow.__ui().frame
        assertEqual(NS.RaceWindow.__ui().current, "armed", "the Race window's armed body")
        assertEqual(W.FadeIsFading(rw), "in", "the Race window fades in at Armed")
        W.FadeFinish()
        NS.Preview.Stop()
        assertEqual(W.FadeIsFading(rw), "out", "the stop fades it out")
        W.FadeFinish()
        assertFalse(rw:IsShown(), "down once its fade-out ends")
    end)
end)
