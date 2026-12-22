-- tests/test_icon_crop.lua — the icon crop (skinning-§11, anti-pattern #140; IR-R-CombatTrail of
-- Ka0sAddonsCommonTasks docs/2026-12-21-IS_REDESIGN_LK140, the owner's R10 and R11): every game icon
-- this addon draws is cropped LibKa0s's ICON_CROP (0.08) a side through the library's calls, reached
-- through the NS seam (core/CoreSetup.lua, core/WidgetsSetup.lua); inline markup is exact 8..92 of
-- 100; a lane's Icon zoom is floored at the crop when it draws and never rewritten; no file of the
-- addon writes a crop by hand.

local T = _G.CT_TEST
local test, assertEqual, assertTrue = T.test, T.assertEqual, T.assertTrue

local installPaint = dofile(T.root .. "/tests/_kit/mock_paint.lua")

local EXACT = ":0:0:100:100:8:92:8:92|t"

local function fresh(opts)
    opts = opts or {}
    local mutate = opts.mutate
    opts.mutate = function(m)
        installPaint(m)
        if mutate then mutate(m) end
    end
    return T.load(opts)
end

local function near(a, b) return math.abs((a or -1) - b) < 1e-9 end

-- The crop a texture draws, as left, right, top, bottom: the client's GetTexCoord answers the four
-- corners UL, LL, UR, LR (mock_paint records them the same way).
local function assertCoords(tex, l, r, t, b, label)
    local ulx, uly, _, lly, urx = tex:GetTexCoord()
    local c = { ulx, urx, uly, lly }
    assertTrue(near(c[1], l) and near(c[2], r) and near(c[3], t) and near(c[4], b),
        label .. ": " .. table.concat({ tostring(c[1]), tostring(c[2]), tostring(c[3]), tostring(c[4]) }, ", "))
end

-- ── the seam ─────────────────────────────────────────────────────────────────────────────────────

test("icon crop: the addon's crop is the library's ICON_CROP, 0.08", function()
    local inst = fresh()
    local Core = inst.mocks.LibStub("LibKa0s-Core-1.0", true)
    assertEqual(Core.ICON_CROP, 0.08, "the library's crop")
    assertEqual(inst.NS.ICON_CROP, Core.ICON_CROP, "NS.ICON_CROP reads the library's")
    assertTrue(inst.NS.CropIcon == Core.CropIcon, "NS.CropIcon is the library's")
    assertTrue(inst.NS.IconFloor == Core.IconFloor, "NS.IconFloor is the library's")
end)

test("icon crop: Style.CropIcon crops 0.08 a side, and a class piece inside its own cell", function()
    local inst = fresh()
    local tex = inst.mocks.UIParent:CreateTexture()
    assertTrue(inst.NS.Style.CropIcon(tex) == tex, "answers the texture")
    assertCoords(tex, 0.08, 0.92, 0.08, 0.92, "whole art")
    local piece = inst.mocks.UIParent:CreateTexture()
    inst.NS.CropIcon(piece, nil, { 0.5, 0.75, 0.25, 0.5 })
    assertCoords(piece, 0.52, 0.73, 0.27, 0.48, "inside the piece")
end)

test("icon crop: the degraded load crops the same 0.08 by hand, and draws the same markup", function()
    local inst = fresh({ libFiles = {} })
    assertEqual(inst.mocks.LibStub("LibKa0s-Core-1.0", true), nil, "the library is absent")
    assertEqual(inst.NS.ICON_CROP, 0.08)
    local tex = inst.mocks.UIParent:CreateTexture()
    inst.NS.CropIcon(tex)
    assertCoords(tex, 0.08, 0.92, 0.08, 0.92, "the fallback crop")
    assertEqual(inst.NS.IconFloor(0.02), 0.08, "a lower zoom floored")
    assertEqual(inst.NS.IconFloor(0.1), 0.1, "a higher zoom stands")
    assertEqual(inst.NS.IconText(136000, 12), "|T136000:12:12" .. EXACT, "the fallback markup")
end)

-- ── inline markup ────────────────────────────────────────────────────────────────────────────────

test("icon crop: a consumable's inline icon is exact 8..92 of 100, through the library", function()
    local inst = fresh({ mutate = function(m)
        m.C_Item.GetItemIconByID = function(id) return 5000 + id end
    end })
    local NS = inst.NS
    assertEqual(NS.ResultsUsage.InlineIcon({ itemID = 7 }), "|T5007:14:14" .. EXACT, "the usage tooltip's")
    -- The race window is Retail's (Race mode); a Forever load carries no RaceWindowBest.
    if NS.RaceWindowBest then
        assertEqual(NS.RaceWindowBest.ConsumableIcon({ itemID = 7 }), "|T5007:12:12" .. EXACT, "the race window's")
    end
end)

-- ── the lanes' Icon zoom (R11) ───────────────────────────────────────────────────────────────────

local function laneIcon(inst)
    inst.NS.LaneRender.Push("player", { texture = 136133, spellID = 133, t = 0, interrupted = false })
    return inst.NS.LaneRender.__icons("player")[1]
end

local function setZoom(inst, z)
    inst.NS.db.profile.lanes.player.zoom = z
    inst.NS.AnnounceSettingsChanged("lanes.player.zoom", z)
end

test("icon crop: a lane's stored zoom under 0.08 draws at 0.08 and is never rewritten", function()
    local inst = fresh()
    local icon = laneIcon(inst)
    setZoom(inst, 0.02)
    assertCoords(icon.tex, 0.08, 0.92, 0.08, 0.92, "floored at draw time")
    assertEqual(inst.NS.db.profile.lanes.player.zoom, 0.02, "the stored value is left as it is")
    setZoom(inst, 0)
    assertCoords(icon.tex, 0.08, 0.92, 0.08, 0.92, "a zero zoom too")
end)

test("icon crop: a lane's zoom over 0.08 stands", function()
    local inst = fresh()
    local icon = laneIcon(inst)
    setZoom(inst, 0.2)
    assertCoords(icon.tex, 0.2, 0.8, 0.2, 0.8, "0.20 stands")
end)

test("icon crop: the Icon zoom slider starts at 8%", function()
    local inst = fresh()
    local found
    for _, row in ipairs(inst.NS.Schema or {}) do
        if row.path == "lanes.player.zoom" then found = row end
    end
    assertTrue(found ~= nil, "the player lane's Icon zoom row")
    assertEqual(found.min, 0.08, "its minimum is the crop")
    assertTrue(found.isPercent == true, "labeled in %")
end)

-- ── no hand-written crop (anti-pattern #140) ─────────────────────────────────────────────────────

-- The only crops left in the addon's own code, each allowed by its exact line: the degraded seams'
-- hand crop and markup (the library absent), and the title-bar marks' ink-box crop (sprite-sheet art,
-- exempt, skinning-§11). Any markup on a 100 grid (the form W.IconText emits) is flagged, literal or
-- formatted, and so is markup cropped on a 64 grid (5:59, 4:60, or a %d); a catalog glyph drawn whole
-- (0:64) is not.
local ALLOWED = {
    ["core/CoreSetup.lua:local ICON_CROP = 0.08"] = true,
    ["core/CoreSetup.lua:tex:SetTexCoord(l + dx, r - dx, t + dy, b - dy)"] = true,
    ["core/WidgetsSetup.lua:return (\"|T%s:%d:%d:0:0:100:100:%d:%d:%d:%d|t\"):format(tostring(icon), size, size, lo, 100 - lo, lo, 100 - lo)"] = true,
    ["modules/Style.lua:tex:SetTexCoord(0, 1, 0, 1)"] = true,
    ["modules/Style.lua:tex:SetTexCoord(box[1] / grid, box[3] / grid, box[2] / grid, box[4] / grid)"] = true,
}

test("icon crop: no file of the addon crops game icon art by hand", function()
    local p = io.popen('cd "' .. T.root .. '" && grep -rnE "SetTexCoord\\(|:64:64:[1-9%]|:100:100:|ICON_CROP *= *[0-9{]"'
        .. " --include='*.lua' core modules settings defaults")
    local bad = {}
    for line in p:lines() do
        local file, code = line:match("^([^:]+):%d+:%s*(.-)%s*$")
        if not (ALLOWED[file] or ALLOWED[(file or "") .. ":" .. (code or "")]) then bad[#bad + 1] = line end
    end
    p:close()
    assertEqual(table.concat(bad, "\n"), "", "hand-written crops")
end)
