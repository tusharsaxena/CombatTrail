-- tests/test_lane_render.lua — the lanes' pooled renderer (plan Task 1.2, spec §4): icons from
-- LANE_PUSH, the pool's reuse, OnUpdate armed only while a lane holds icons, the restyle on Apply, the
-- ✕ mark, the long-cooldown glow and its cache, the ticks, the label, and THE LAYERING: every level
-- relative to the lane, icons in a bounded band (CastTrail's climbing `level % 200` is the regression
-- these pin), the lane on its configured strata.

local T = _G.CT_TEST
local test, assertEqual, assertTrue, assertFalse = T.test, T.assertEqual, T.assertTrue, T.assertFalse

local installPaint = dofile(T.root .. "/tests/_kit/mock_paint.lua")

-- A fresh instance whose frames record their paint (distinct textures and font strings).
local function setup(mutate)
    local inst = T.load({ mutate = function(m)
        installPaint(m)
        if mutate then mutate(m) end
    end })
    return inst, inst.NS.LaneRender
end

local function item(spellID, t, over)
    local it = { texture = 136000 + (spellID or 0), spellID = spellID, t = t or 0, interrupted = false }
    for k, v in pairs(over or {}) do it[k] = v end
    return it
end

-- Advance the clock to `now` and run one OnUpdate frame on the lane.
local function tick(inst, laneKey, now)
    inst.mocks.__now = now
    local lane = inst.NS.LaneRender.Get(laneKey)
    local fn = lane:GetScript("OnUpdate")
    if fn then fn(lane, 0.016) end
end

local function cfgOf(inst, laneKey) return inst.NS.db.profile.lanes[laneKey] end

local function set(inst, laneKey, key, value)
    cfgOf(inst, laneKey)[key] = value
    inst.NS.AnnounceSettingsChanged("lanes." .. laneKey .. "." .. key, value)
end

local function lvl(inst, f) return inst.mocks.__layers(f).level end

-- The color a lane's background draws: its tint over a texture (the skin's bar texture, or a pick),
-- else its flat color.
local function bgColor(inst, bg)
    local p = inst.mocks.__paint(bg)
    if p.texture then return p.vertex end
    return p.color
end

-- ── the pool and OnUpdate ──────────────────────────────────────────────────────────────────────

test("lane render: a push shows one icon with the cast's texture", function()
    local _, R = setup()
    R.Push("player", item(133, 0))
    local icons = R.__icons("player")
    assertEqual(#icons, 1)
    assertEqual(icons[1].tex:GetTexture(), 136133)
    assertTrue(icons[1]:IsShown(), "shown")
end)

test("lane render: the pool reuses frames after expiry", function()
    local inst, R = setup()
    for i = 1, 3 do R.Push("player", item(100 + i, 0)) end
    local first = {}
    for _, f in ipairs(R.__icons("player")) do first[f] = true end
    tick(inst, "player", 13)
    assertEqual(#R.__icons("player"), 0, "all three expired")
    local free, active = inst.NS.Pool.Counts(R.__pool("player"))
    assertEqual(free, 3)
    assertEqual(active, 0)
    for i = 1, 3 do R.Push("player", item(200 + i, 13)) end
    for _, f in ipairs(R.__icons("player")) do assertTrue(first[f], "a reused frame") end
    free = inst.NS.Pool.Counts(R.__pool("player"))
    assertEqual(free, 0)
end)

test("lane render: OnUpdate is armed while icons show and nil once the lane is empty", function()
    local inst, R = setup()
    local lane = R.Get("player")
    assertEqual(lane:GetScript("OnUpdate"), nil, "idle: nothing polls")
    R.Push("player", item(133, 0))
    assertTrue(lane:GetScript("OnUpdate") ~= nil, "armed")
    tick(inst, "player", 6)
    assertTrue(lane:GetScript("OnUpdate") ~= nil, "still one icon")
    tick(inst, "player", 12.5)
    assertEqual(lane:GetScript("OnUpdate"), nil, "empty again")
end)

test("lane render: OnUpdate moves the icon and fades it", function()
    local inst, R = setup()
    R.Push("player", item(133, 0))
    local icon = R.__icons("player")[1]
    local at
    rawset(icon, "SetPoint", function(_, ...) at = { ... } end)
    tick(inst, "player", 6)
    assertEqual(at[1], "TOPLEFT")
    assertTrue(at[2] == R.Get("player"), "inside its lane")
    assertEqual(at[4], 212)
    assertEqual(at[5], 0)
    tick(inst, "player", 10.8)
    assertTrue(math.abs(icon:GetAlpha() - 0.5) < 1e-6, "halfway through the fade")
end)

test("lane render: Clear empties the lane and disarms OnUpdate", function()
    local _, R = setup()
    R.Push("player", item(133, 0))
    R.Push("player", item(134, 0))
    R.Clear("player")
    assertEqual(#R.__icons("player"), 0)
    assertEqual(R.Get("player"):GetScript("OnUpdate"), nil)
end)

test("lane render: the icons a lane holds stay bounded however fast casts arrive", function()
    local _, R = setup()
    for i = 1, 300 do R.Push("player", item(i, 0)) end
    assertTrue(#R.__icons("player") <= R.MAX_ICONS, "capped at MAX_ICONS")
end)

-- ── the bus and the switches ───────────────────────────────────────────────────────────────────

test("lane render: a cast LaneCasts hears reaches the lane over the bus", function()
    local inst, R = setup()
    inst.mocks.__fire("UNIT_SPELLCAST_SUCCEEDED", "player", "Cast-1", 133)
    assertEqual(#R.__icons("player"), 1)
    inst.mocks.__unitExists.pet = true
    inst.mocks.__fire("UNIT_SPELLCAST_SUCCEEDED", "pet", "Cast-2", 17253)
    assertEqual(#R.__icons("pet"), 1)
end)

test("lane render: a lane switched off hides and takes no push", function()
    local inst, R = setup()
    R.Push("pet", item(17253, 0))
    set(inst, "pet", "enabled", false)
    assertFalse(R.Get("pet"):IsShown(), "hidden")
    assertEqual(#R.__icons("pet"), 0, "cleared")
    R.Push("pet", item(17253, 0))
    assertEqual(#R.__icons("pet"), 0, "no push while off")
    set(inst, "pet", "enabled", true)
    assertTrue(R.Get("pet"):IsShown(), "back")
end)

test("lane render: stand-down clears and hides every lane; stand-up shows them again", function()
    local inst, R = setup()
    R.Push("player", item(133, 0))
    inst.NS.SetByPath("general.enabled", false)
    assertEqual(#R.__icons("player"), 0)
    assertFalse(R.Get("player"):IsShown(), "player lane hidden")
    assertFalse(R.Get("pet"):IsShown(), "pet lane hidden")
    assertEqual(R.Get("player"):GetScript("OnUpdate"), nil)
    R.Push("player", item(133, 0))
    assertEqual(#R.__icons("player"), 0, "nothing while stood down")
    inst.NS.SetByPath("general.enabled", true)
    assertTrue(R.Get("player"):IsShown(), "player lane back")
end)

-- ── style ──────────────────────────────────────────────────────────────────────────────────────

test("lane render: Apply restyles the border color on live icons", function()
    local inst, R = setup()
    set(inst, "player", "borderColorFromSkin", false)
    set(inst, "player", "borderTextureFromSkin", false)
    R.Push("player", item(133, 0))
    local icon = R.__icons("player")[1]
    local c = inst.mocks.__paint(icon.border[1]).color
    assertEqual(c[1], 1)
    assertEqual(c[2], 0.82)
    set(inst, "player", "borderColor", { r = 0.2, g = 0.4, b = 0.6, a = 1 })
    c = inst.mocks.__paint(icon.border[1]).color
    assertEqual(c[1], 0.2)
    assertEqual(c[2], 0.4)
    assertEqual(c[3], 0.6)
    set(inst, "player", "border", false)
    assertFalse(icon.border[1]:IsShown(), "border off hides it")
end)

test("lane render: icon size and zoom follow Apply", function()
    local inst, R = setup()
    R.Push("player", item(133, 0))
    local icon = R.__icons("player")[1]
    local size
    rawset(icon, "SetSize", function(_, w, h) size = { w, h } end)
    set(inst, "player", "iconSize", 40)
    assertEqual(size[1], 40)
    assertEqual(size[2], 40)
    local p = inst.mocks.__paint(icon.tex)
    assertEqual(p.texCoord[1], 0.08, "zoom 0.08")
end)

test("lane render: an interrupted item shows the ✕ mark, a clean one does not", function()
    local _, R = setup()
    R.Push("player", item(116, 0, { interrupted = true }))
    local icon = R.__icons("player")[1]
    assertTrue(icon.mark:IsShown(), "✕ on the interrupted cast")
    R.Push("player", item(133, 0))
    assertFalse(R.__icons("player")[1].mark:IsShown(), "no ✕ on a clean cast")
end)

test("lane render: a long base cooldown glows, cached per spellID", function()
    local inst, R = setup(function(m) m.__baseCooldowns[12472] = 120000 end)
    R.Push("player", item(12472, 0))
    assertTrue(R.__icons("player")[1].glow[1]:IsShown(), "≥ 29 s glows")
    R.Push("player", item(133, 0))
    assertFalse(R.__icons("player")[1].glow[1]:IsShown(), "a short cooldown does not")
    R.Push("player", item(12472, 0))
    R.Push("player", item(133, 0))
    assertEqual(inst.mocks.__baseCooldownCalls[12472], 1, "asked once for 12472")
    assertEqual(inst.mocks.__baseCooldownCalls[133], 1, "asked once for 133")
end)

test("lane render: a secret base cooldown is never compared or cached, and nothing raises", function()
    local restore = T.installSecretValue()
    local ok, err = pcall(function()
        local calls = 0
        local _, R = setup(function(m)
            m.GetSpellBaseCooldown = function() calls = calls + 1; return T.secret(120000), 0 end
        end)
        R.Push("player", item(12472, 0))
        assertFalse(R.__icons("player")[1].glow[1]:IsShown(), "a secret cooldown draws no glow")
        R.Push("player", item(12472, 0))
        assertEqual(calls, 2, "a secret answer is not cached: the next cast asks again")
    end)
    restore()
    assertTrue(ok, tostring(err))
end)

test("lane render: glowMinCD sets the bar and glowLongCD off never glows", function()
    local inst, R = setup(function(m) m.__baseCooldowns[1] = 20000 end)
    set(inst, "player", "glowMinCD", 15)
    R.Push("player", item(1, 0))
    assertTrue(R.__icons("player")[1].glow[1]:IsShown(), "20 s ≥ 15 s")
    set(inst, "player", "glowLongCD", false)
    assertFalse(R.__icons("player")[1].glow[1]:IsShown(), "Apply turns the live glow off")
end)

test("lane render: a secret texture goes to SetTexture untouched, and nothing raises", function()
    local restore = T.installSecretValue()
    local ok, err = pcall(function()
        local _, R = setup()
        local s = T.secret(136133)
        R.Push("player", { texture = s, spellID = nil, t = 0, interrupted = false })
        local icon = R.__icons("player")[1]
        assertTrue(icon.tex:GetTexture() == s, "the secret itself reached SetTexture")
        assertFalse(icon.glow[1]:IsShown(), "no spell ID, no glow")
    end)
    restore()
    assertTrue(ok, tostring(err))
end)

test("lane render: the tooltip is wired only while `tooltip` is on", function()
    local inst, R = setup()
    R.Push("player", item(133, 0))
    local icon = R.__icons("player")[1]
    assertTrue(icon:GetScript("OnEnter") ~= nil, "on by default")
    icon:GetScript("OnEnter")(icon)
    assertTrue(inst.mocks.GameTooltip:IsShown(), "the tooltip opened")
    icon:GetScript("OnLeave")(icon)
    assertFalse(inst.mocks.GameTooltip:IsShown(), "and closed")
    set(inst, "player", "tooltip", false)
    assertEqual(icon:GetScript("OnEnter"), nil, "off: no hover")
end)

test("lane render: stack folds a repeat of the newest cast into one icon with a count", function()
    local inst, R = setup()
    set(inst, "player", "stack", true)
    R.Push("player", item(133, 0))
    R.Push("player", item(133, 1))
    local icons = R.__icons("player")
    assertEqual(#icons, 1)
    assertEqual(icons[1].count:GetText(), "2")
    R.Push("player", item(134, 2))
    assertEqual(#R.__icons("player"), 2, "a different spell is its own icon")
end)

test("lane render: showName writes the spell's name under the icon", function()
    local inst, R = setup()
    set(inst, "player", "showName", true)
    R.Push("player", item(133, 0))
    local icon = R.__icons("player")[1]
    assertTrue(icon.name:IsShown(), "shown")
    assertEqual(icon.name:GetText(), "Spell 133")
end)

-- ── the lane's own surfaces ────────────────────────────────────────────────────────────────────

test("lane render: ticks follow the spacing setting and switch off", function()
    local inst, R = setup()
    assertEqual(#R.__ticks("player"), 8, "1.5 s over 12 s")
    set(inst, "player", "tickSpacing", "1s")
    assertEqual(#R.__ticks("player"), 12)
    set(inst, "player", "ticks", false)
    assertEqual(#R.__ticks("player"), 0)
end)

test("lane render: haste-adjusted ticks read UnitSpellHaste out of combat", function()
    local inst, R = setup(function(m) m.__haste = 50 end)
    set(inst, "player", "tickSpacing", "haste")
    assertEqual(#R.__ticks("player"), 12, "1.0 s GCD over 12 s")
end)

test("lane render: the size follows width, icon size, padding and direction", function()
    local inst, R = setup()
    local lane = R.Get("player")
    local size
    rawset(lane, "SetSize", function(_, w, h) size = { w, h } end)
    R.Apply("player")
    assertEqual(size[1], 480)
    assertEqual(size[2], 28)
    set(inst, "player", "direction", "up")
    assertEqual(size[1], 28)
    assertEqual(size[2], 480)
end)

test("lane render: the label reads You, and the pet's name or a dimmed Pet", function()
    local inst, R = setup()
    assertEqual(R.__label("player"):GetText(), "You")
    assertEqual(R.__label("pet"):GetText(), "Pet")
    assertTrue(R.__label("pet"):GetAlpha() < 1, "dimmed with no pet")
    inst.mocks.__unitExists.pet = true
    inst.mocks.__unitNames.pet = "Wolfie"
    R.Apply("pet")
    assertEqual(R.__label("pet"):GetText(), "Wolfie")
    assertEqual(R.__label("pet"):GetAlpha(), 1)
    set(inst, "player", "label", false)
    assertFalse(R.__label("player"):IsShown(), "label off")
end)

test("lane render: background and now line follow their switches", function()
    local inst, R = setup()
    set(inst, "player", "bgColorFromSkin", false)
    local bg = R.__bg("player")
    assertTrue(bg:IsShown())
    assertEqual(bgColor(inst, bg)[4], 0.35)
    set(inst, "player", "background", false)
    assertFalse(bg:IsShown())
    assertTrue(R.__now("player"):IsShown())
    set(inst, "player", "now", false)
    assertFalse(R.__now("player"):IsShown())
end)

-- red under: the now line's width a literal again, or its default anything but the 2 px it drew before
test("lane render: Now line width defaults to 2 px and widens the line whichever way the lane runs", function()
    local inst, R = setup()
    assertEqual(inst.NS.FindSchemaRow("lanes.player.nowWidth").default, 2)
    for _, dir in ipairs({ "left", "right", "up", "down" }) do
        set(inst, "player", "direction", dir)
        local thick = (dir == "left" or dir == "right") and "GetWidth" or "GetHeight"
        set(inst, "player", "nowWidth", 2)
        assertEqual(R.__now("player")[thick](R.__now("player")), 2, dir .. ": today's line")
        assertTrue(inst.NS.SetByPath("lanes.player.nowWidth", 6))
        assertEqual(R.__now("player")[thick](R.__now("player")), 6, dir .. ": widened at once")
    end
end)

-- red under: the glow's reach a literal again, or its default anything but the 2 px it drew before
test("lane render: Glow thickness defaults to 2 px and moves a live icon's ring out by what it is set to", function()
    local inst, R = setup(function(m) m.__baseCooldowns[12472] = 120000 end)
    assertEqual(inst.NS.FindSchemaRow("lanes.player.glowSize").default, 2)
    R.Push("player", item(12472, 0))
    local top = R.__icons("player")[1].glow[1]
    local function reach() return select(5, top:GetPoint(1)) end
    assertEqual(top:GetHeight(), 2, "today's ring")
    assertEqual(reach(), 2, "just outside the icon")
    assertTrue(inst.NS.SetByPath("lanes.player.glowSize", 4))
    assertEqual(top:GetHeight(), 4)
    assertEqual(reach(), 4)
end)

-- ── the layering (spec §4, Layering) ───────────────────────────────────────────────────────────

test("lane render: icon levels stay within laneLevel+1..laneLevel+8 after 500 pushes", function()
    local inst, R = setup()
    local band = inst.NS.Constants.LAYERS.LEVEL.ICON_BAND
    assertEqual(band, 8)
    for i = 1, 500 do
        inst.mocks.__now = i * 0.4
        R.Push("player", item(1000 + i, i * 0.4))
        tick(inst, "player", i * 0.4)
    end
    local laneLevel = lvl(inst, R.Get("player"))
    local icons = R.__icons("player")
    assertTrue(#icons > band, "more icons alive than the band is tall (" .. #icons .. ")")
    for _, icon in ipairs(icons) do
        local d = lvl(inst, icon) - laneLevel
        assertTrue(d >= 1 and d <= band, "icon level offset " .. d .. " inside the band")
    end
end)

test("lane render: the newest icon has the highest level in the band", function()
    local inst, R = setup()
    local band = inst.NS.Constants.LAYERS.LEVEL.ICON_BAND
    for i = 1, 5 do R.Push("player", item(i, 0)) end
    local laneLevel = lvl(inst, R.Get("player"))
    local icons = R.__icons("player")
    assertEqual(lvl(inst, icons[1]), laneLevel + band, "newest on top")
    for i = 2, #icons do
        assertTrue(lvl(inst, icons[i]) < lvl(inst, icons[i - 1]), "older sits lower")
    end
end)

test("lane render: lane uses its configured strata (default LOW) and Apply moves live icons with it", function()
    local inst, R = setup()
    local lane = R.Get("player")
    assertEqual(inst.mocks.__layers(lane).strata, "LOW")
    R.Push("player", item(133, 0))
    local icon = R.__icons("player")[1]
    assertEqual(inst.mocks.__layers(icon).strata, "LOW")
    set(inst, "player", "strata", "HIGH")
    assertEqual(inst.mocks.__layers(lane).strata, "HIGH")
    assertEqual(inst.mocks.__layers(icon).strata, "HIGH", "the icon follows its lane")
    set(inst, "player", "strata", "nonsense")
    assertEqual(inst.mocks.__layers(lane).strata, "LOW", "an unknown strata reads as the default")
end)

test("lane render: no absolute SetFrameLevel call (every level is the lane's plus a LAYERS offset)", function()
    local inst, R = setup()
    local LEVEL = inst.NS.Constants.LAYERS.LEVEL
    local lane = R.Get("player")
    -- A parent above level 0, so an absolute level (LEVEL.LANE alone) cannot pass for a relative one.
    lane:GetParent():SetFrameLevel(5)
    R.Apply("player")
    local parentLevel = lvl(inst, lane:GetParent())
    assertEqual(parentLevel, 5)
    assertEqual(lvl(inst, lane), parentLevel + LEVEL.LANE, "the lane: parent + LANE")
    set(inst, "player", "levelOffset", 10)
    assertEqual(lvl(inst, lane), parentLevel + LEVEL.LANE + 10, "plus the level offset")
    for i = 1, 3 do R.Push("player", item(i, 0)) end
    local laneLevel = lvl(inst, lane)
    for i, icon in ipairs(R.__icons("player")) do
        assertEqual(lvl(inst, icon), laneLevel + LEVEL.ICON_BAND - (i - 1), "icon " .. i)
    end
    set(inst, "player", "levelOffset", 0)
    assertEqual(lvl(inst, R.__icons("player")[1]), lvl(inst, lane) + LEVEL.ICON_BAND,
        "a level change carries the live icons with the lane")
end)

-- ── the skin (skinning-§6, plan Task 5.2) ───────────────────────────────────────────────────────

-- The owner's resolved color for token `name` (Ka0s Default, or the skin in force).
local function skinColor(inst, name)
    local r, g, b, a = inst.NS.Skin.Color(name)
    return { r, g, b, a or 1 }
end

local function near(a, b, msg)
    for i = 1, 4 do
        assertTrue(math.abs((a[i] or 1) - (b[i] or 1)) < 0.001, (msg or "") .. " channel " .. i .. ": "
            .. tostring(a[i]) .. " vs " .. tostring(b[i]))
    end
end

test("lane render: the skin draws each color while its companion is on, the swatch once it is off", function()
    local inst, R = setup()
    R.Push("player", item(133, 0))
    local icon = R.__icons("player")[1]
    near(inst.mocks.__paint(icon.border[1]).color, skinColor(inst, "icon.border"), "icon border")
    near(bgColor(inst, R.__bg("player")), skinColor(inst, "bar.bg"), "background")
    set(inst, "player", "borderColorFromSkin", false)
    set(inst, "player", "bgColorFromSkin", false)
    near(inst.mocks.__paint(icon.border[1]).color, { 1, 0.82, 0, 0.9 }, "the stored border")
    near(bgColor(inst, R.__bg("player")), { 0, 0, 0, 0.35 }, "the stored background")
end)

test("lane render: a class color comes before the skin's", function()
    local inst, R = setup()
    inst.NS.ClassColor = function() return 0.1, 0.2, 0.3 end
    set(inst, "player", "bgClassColor", true)
    near(bgColor(inst, R.__bg("player")), { 0.1, 0.2, 0.3, 0.35 }, "the class color, the swatch's alpha")
end)

test("lane render: the label's From skin flags resolve through the skin's outline", function()
    local inst, R = setup()
    assertEqual(cfgOf(inst, "player").labelOutline, "@skin", "From skin is the default")
    R.Apply("player")
    local _, _, flags = R.__label("player"):GetFont()
    assertEqual(flags, inst.NS.Skin.FontFlags("@skin"))
    set(inst, "player", "labelOutline", "THICKOUTLINE")
    _, _, flags = R.__label("player"):GetFont()
    assertEqual(flags, "THICKOUTLINE", "a picked flag wins")
end)

test("lane render: the label draws the skin's label color while its companion is on", function()
    local inst, R = setup()
    R.Apply("player")
    near({ R.__label("player"):GetTextColor() }, skinColor(inst, "hud.label"), "the skin's label color")
    set(inst, "player", "labelColorFromSkin", false)
    near({ R.__label("player"):GetTextColor() }, { 1, 1, 1, 1 }, "the stored label color")
end)

test("lane render: a skin switch repaints a live lane", function()
    local inst, R = setup()
    R.Push("player", item(133, 0))
    local bg = R.__bg("player")
    local Skin = inst.mocks.LibStub("LibKa0s-Skin-1.0")
    local before = bgColor(inst, bg)
    local source, skin = Skin:GetChoice("CombatTrail")
    Skin:RegisterSkin({ key = "__laneProbe", label = "Probe", tokens = { ["bar.bg"] = { 0.9, 0.1, 0.1, 0.7 } } })
    Skin:SetChoice("CombatTrail", "ka0s", "__laneProbe")
    near(bgColor(inst, bg), { 0.9, 0.1, 0.1, 0.7 }, "the background follows the new skin")
    Skin:SetChoice("CombatTrail", source, skin)
    near(bgColor(inst, bg), before, "and comes back")
end)

-- ── the skin-defaults audit (LibKa0s#97, R-2 of 2026-11-20) ───────────────────────────────────────

-- Run `fn` under a probe skin of `tokens`, the owner's choice put back after.
local function underProbe(inst, tokens, fn)
    local Skin = inst.mocks.LibStub("LibKa0s-Skin-1.0")
    local source, skin = Skin:GetChoice("CombatTrail")
    Skin:RegisterSkin({ key = "__auditProbe", label = "Probe", tokens = tokens })
    Skin:SetChoice("CombatTrail", "ka0s", "__auditProbe")
    local ok, err = pcall(fn)
    Skin:SetChoice("CombatTrail", source, skin)
    if not ok then error(err, 0) end
end

test("lane render: the background draws the skin's bar texture while its companion is on (SD-SK-CT.5)", function()
    local inst, R = setup()
    assertEqual(cfgOf(inst, "player").bgTextureFromSkin, false, "off by default (owner 2026-11-23)")
    set(inst, "player", "bgTextureFromSkin", true)
    R.Apply("player")
    local LSM = inst.mocks.LibStub("LibSharedMedia-3.0")
    local want = LSM:Fetch("statusbar", inst.NS.Skin.Token("bar.texture"), true)
    assertTrue(want ~= nil, "the skin's bar texture resolves")
    assertEqual(inst.mocks.__paint(R.__bg("player")).texture, want, "the skin's bar texture, tinted")
    set(inst, "player", "bgTextureFromSkin", false)
    local p = inst.mocks.__paint(R.__bg("player"))
    assertTrue(p.texture == nil and p.color ~= nil, "off, the stored pick: \"\" fills it flat")
end)

test("lane render: the tick and now line colors follow the skin while their companions are on (SD-SK-CT.6)", function()
    local inst, R = setup()
    local function tickColor() return inst.mocks.__paint(R.__ticks("player")[1]).color end
    local function nowColor() return inst.mocks.__paint(R.__now("player")).color end
    set(inst, "player", "tickColorFromSkin", true)
    set(inst, "player", "nowColorFromSkin", true)
    R.Apply("player")
    near(tickColor(), skinColor(inst, "ct.lane.tick"), "the owner token (on Ka0s Default, the lanes' own default)")
    near(nowColor(), skinColor(inst, "ct.lane.now"), "the now line's owner token")
    underProbe(inst, { ["chart.grid"] = { 0.2, 0.3, 0.4, 0.5 }, ["chart.marker"] = { 0.6, 0.5, 0.4, 0.9 } }, function()
        near(tickColor(), { 0.2, 0.3, 0.4, 0.5 }, "another skin: its chart grid")
        near(nowColor(), { 0.6, 0.5, 0.4, 0.9 }, "and its chart marker")
        set(inst, "player", "tickColorFromSkin", false)
        set(inst, "player", "nowColorFromSkin", false)
        set(inst, "player", "tickColor", { r = 1, g = 0, b = 0, a = 1 })
        near(tickColor(), { 1, 0, 0, 1 }, "off: the stored tick color")
        near(nowColor(), { 1, 1, 1, 0.6 }, "off: the stored now line color")
    end)
end)

test("lane render: an icon's count and name are HUD text: the skin's outline and text color (SD-SK-CT.7)", function()
    local inst, R = setup()
    R.Push("player", item(133, 0))
    local icon = R.__icons("player")[1]
    local S = inst.NS.Skin
    local hr, hg, hb, ha = S.HudTextColor()
    for _, fs in ipairs({ icon.count, icon.name }) do
        local _, _, flags = fs:GetFont()
        assertEqual(flags, S.FontFlags("@skin"), "the skin's Font outline, not a literal")
        near({ fs:GetTextColor() }, { hr, hg, hb, ha or 1 }, "the skin's HUD text color")
    end
    underProbe(inst, { ["hud.text"] = { 0.3, 0.6, 0.9, 1 }, ["hud.outline"] = "THICKOUTLINE" }, function()
        near({ icon.count:GetTextColor() }, { 0.3, 0.6, 0.9, 1 }, "a switch recolors a live icon's count")
        local _, _, flags = icon.name:GetFont()
        assertEqual(flags, "THICKOUTLINE", "and redraws its name in the new skin's outline")
    end)
end)

test("lane render: a skin's border styles draw the edges while their companions are on", function()
    local inst, R = setup()
    R.Push("player", item(133, 0))
    local icon = R.__icons("player")[1]
    local edge = R.__edges("player")[1]
    assertFalse(edge:IsShown(), "the lane border is off by default")
    assertTrue(icon.border[1]:IsShown(), "the icon border is on by default")
    local Skin = inst.mocks.LibStub("LibKa0s-Skin-1.0")
    local source, skin = Skin:GetChoice("CombatTrail")
    Skin:RegisterSkin({ key = "__edgeProbe", label = "Edge probe", tokens = {
        ["bar.borderStyle"] = "Solid", ["bar.borderSize"] = 3, ["icon.borderStyle"] = "None" } })
    Skin:SetChoice("CombatTrail", "ka0s", "__edgeProbe")
    assertTrue(edge:IsShown(), "a skin's real bar border style shows the lane border")
    assertFalse(icon.border[1]:IsShown(), "the skin's None hides the icon border")
    set(inst, "player", "laneBorderTextureFromSkin", false)
    set(inst, "player", "borderTextureFromSkin", false)
    assertFalse(edge:IsShown(), "companion off: the stored Show border")
    assertTrue(icon.border[1]:IsShown(), "companion off: the stored icon border")
    Skin:SetChoice("CombatTrail", source, skin)
end)

-- ── deferred review items (plan Task 5.2b) ──────────────────────────────────────────────────────

test("lane render: a skin switch repaints the interrupt mark on a live icon", function()
    local inst, R = setup()
    R.Push("player", item(116, 0, { interrupted = true }))
    local mark = R.__icons("player")[1].mark
    local Skin = inst.mocks.LibStub("LibKa0s-Skin-1.0")
    local source, skin = Skin:GetChoice("CombatTrail")
    local before = inst.mocks.__paint(mark).vertex
    Skin:RegisterSkin({ key = "__crossProbe", label = "Probe", tokens = { ["sem.statusBad"] = { 0.2, 0.9, 0.3, 1 } } })
    Skin:SetChoice("CombatTrail", "ka0s", "__crossProbe")
    near(inst.mocks.__paint(mark).vertex, { 0.2, 0.9, 0.3, 1 }, "the mark follows the new skin")
    Skin:SetChoice("CombatTrail", source, skin)
    near(inst.mocks.__paint(mark).vertex, before, "and comes back")
end)

test("lane render: haste ticks keep the last plain haste in combat and never read it there", function()
    local inst, R = setup(function(m) m.__haste = 50 end)
    set(inst, "player", "tickSpacing", "haste")
    assertEqual(#R.__ticks("player"), 12, "1.0 s GCD over 12 s, read out of combat")
    local reads = 0
    inst.mocks.UnitSpellHaste = function() reads = reads + 1; return 0 end
    inst.mocks.InCombatLockdown = function() return true end
    set(inst, "player", "tickWidth", 2)
    R.Push("player", item(133, 0))
    assertEqual(reads, 0, "no haste read in combat")
    assertEqual(#R.__ticks("player"), 12, "the cached haste still spaces the ticks")
    inst.mocks.InCombatLockdown = function() return false end
    inst.mocks.UnitSpellHaste = function() return T.secret(10) end
    set(inst, "player", "tickWidth", 1)
    assertEqual(#R.__ticks("player"), 12, "a secret haste is never taken over the cached one")
end)

test("lane render: the spell names under the icons use the label's face, the skin's while it is on", function()
    local inst, R = setup()
    set(inst, "player", "showName", true)
    -- A stored face that is not the skin's: the names must still take the skin's while it is on.
    local LSM = inst.mocks.LibStub("LibSharedMedia-3.0")
    local skinFace = inst.NS.Skin.GetFont()
    for key, path in pairs(LSM:HashTable("font")) do
        if path ~= skinFace then
            set(inst, "player", "labelFont", key)
            break
        end
    end
    R.Push("player", item(133, 0))
    local icon = R.__icons("player")[1]
    local labelFace = R.__label("player"):GetFont()
    assertEqual((icon.name:GetFont()), labelFace, "the name follows the label's face")
    set(inst, "player", "labelFontFromSkin", false)
    assertEqual((icon.name:GetFont()), (R.__label("player"):GetFont()), "and the stored face once it is off")
end)

test("lane render: Count answers a lane's live icons without building it", function()
    local _, R = setup()
    assertEqual(R.Count("player"), 0)
    R.Push("player", item(133, 0))
    R.Push("player", item(116, 0))
    assertEqual(R.Count("player"), 2)
    assertEqual(R.Count("nope"), 0, "an unknown lane holds none")
end)
