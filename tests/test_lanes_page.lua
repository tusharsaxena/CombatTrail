-- tests/test_lanes_page.lua — the Lanes settings page (plan Task 1.4, spec §4): the band's lane
-- picker rebinding every control, the seven tabs, Copy settings from and Reset lane, the Retail-only Where
-- rows, the Layer rows, the ignore list (tab and verb), the `lane` verb, the page's Defaults, the
-- preview and the class-color companions the lanes now draw.

local T = _G.CT_TEST
local test, assertEqual, assertTrue, assertFalse = T.test, T.assertEqual, T.assertTrue, T.assertFalse

local installPaint = dofile(T.root .. "/tests/_kit/mock_paint.lua")
local installIds = dofile(T.root .. "/tests/_kit/mock_ids.lua")

local function anyLine(M, needle)
    for _, l in ipairs(M.__printed()) do
        if l:find(needle, 1, true) then return true end
    end
    return false
end

--- The Lanes page, built and on screen.
local function shownPage(opts)
    local inst = T.load(opts)
    inst.mocks.__subcategories["Lanes"]:__fire("OnShow")
    local ctx = inst.NS.pageCtx.lanes
    ctx.panel:Show()
    return inst, ctx
end

--- Every widget under `w`, depth first.
local function walk(w, out)
    for _, child in ipairs(w.children or {}) do
        out[#out + 1] = child
        walk(child, out)
    end
    return out
end

local function widget(inst, ctx, label)
    for _, w in ipairs(walk(ctx.scroll, {})) do
        if w.labelText == inst.NS.L[label] or w.text == inst.NS.L[label] then return w end
    end
end

local function lane(inst, key) return inst.NS.db.profile.lanes[key] end

-- Every leaf of a lane's defaults that a row should hold: all but the ignore set and the dock target.
local function leaves(t, prefix, out)
    for k, v in pairs(t) do
        local path = prefix == "" and k or (prefix .. "." .. k)
        if path ~= "ignore" and path ~= "anchor.target" then
            if type(v) == "table" and v.r == nil then leaves(v, path, out) else out[#out + 1] = path end
        end
    end
    return out
end

test("lanes page: all seven tabs exist, General first and Ignored spells last", function()
    local inst, ctx = shownPage()
    local NS = inst.NS
    local want = {}
    for i, key in ipairs(NS.LANES_TAB_ORDER) do want[i] = NS.LANES_TABS[key] end
    assertEqual(#want, 7)
    local _, keys = NS.Helpers.RenderTabbedSchema(ctx, "lanes", nil, nil, { tabs = NS.LanesPage.HOST_TABS })
    assertEqual(table.concat(keys or {}, ","), table.concat(want, ","))
end)

test("lanes page: every lane setting has a row for each lane", function()
    local NS = T.load().NS
    for _, key in ipairs({ "player", "pet" }) do
        for _, rel in ipairs(leaves(NS.defaults.profile.lanes[key], "", {})) do
            local row = NS.FindSchemaRow("lanes." .. key .. "." .. rel)
            assertTrue(row ~= nil, "no row for lanes." .. key .. "." .. rel)
            assertEqual(row.lane, key)
            assertEqual(row.page, "lanes")
        end
    end
    local errors, _, missing = NS.ValidateSchema()
    assertEqual(errors, 0)
    assertEqual(missing, 0)
end)

test("lanes page: switching dropdown rebinds every control to lanes.pet.*", function()
    local inst, ctx = shownPage()
    local NS = inst.NS
    assertEqual(NS.LanesPage.Selected(), "player")
    assertEqual(ctx.unit, "player")
    -- Every row but Lock the lanes, the one row both lanes share (no `lane` stamp), is the Pet lane's.
    for _, row in ipairs(NS.SchemaForPage("lanes", "pet")) do
        if row.path and row.path ~= "general.lanesLocked" then
            assertTrue(row.path:find("^lanes%.pet%.") ~= nil, row.path)
        end
    end
    -- The band's picker, as a player picks from it.
    local dd = ctx.__bannerDropdown
    assertTrue(dd ~= nil, "the band draws the lane picker")
    dd:__fire("OnValueChanged", "pet")
    assertEqual(NS.LanesPage.Selected(), "pet")
    NS.Helpers.RefreshPanel(ctx, true)
    assertEqual(ctx.unit, "pet")
    -- The General tab's Enable box now writes the Pet lane.
    local box = widget(inst, ctx, "Enable this lane")
    assertTrue(box ~= nil, "the Enable box is drawn")
    box:__fire("OnValueChanged", false)
    assertEqual(lane(inst, "pet").enabled, false)
    assertEqual(lane(inst, "player").enabled, true, "the Player lane is untouched")
end)

-- The General tab's order (settings rework 2026-12-09, amendment 1): Both lanes (Lock the lanes) first,
-- then Lane (Enable this lane, Link to Player lane), then the acts; the session Unlock the lanes box is
-- gone, so the stored Lock the lanes is the one control. red under: Both lanes declared after Lane (an
-- order past the lane rows'), or the session Unlock the lanes row drawn again
test("lanes page: the General tab draws Both lanes first, then Lane, then the acts, and one lock", function()
    local inst, ctx = shownPage()
    local NS, L = inst.NS, inst.NS.L
    NS.LanesPage.Select("pet")
    NS.Helpers.SelectTab("lanes", NS.LANES_TABS.general)
    NS.Helpers.RefreshPanel(ctx, true)
    local seq = {}
    for _, w in ipairs(walk(ctx.scroll, {})) do
        local text = w.type == "Heading" and ("# " .. tostring(w.text)) or w.labelText or w.text
        if text then seq[#seq + 1] = text end
    end
    local function at(text)
        for i, t in ipairs(seq) do if t == text then return i end end
        return nil
    end
    local order = { "# " .. L["Both lanes"], L["Lock the lanes"], "# " .. L["Lane"], L["Enable this lane"],
                    L["Link to Player lane"], L["Copy settings from %s"]:format(L["Player lane"]), L["Reset lane…"],
                    L["Preview lane"] }
    local last = 0
    for _, text in ipairs(order) do
        local i = at(text)
        assertTrue(i ~= nil, text .. " is drawn: " .. table.concat(seq, " | "))
        assertTrue(i > last, text .. " in its place: " .. table.concat(seq, " | "))
        last = i
    end
    assertEqual(at(L["Unlock the lanes"]), nil, "no session lock beside the stored one")
    -- Unticking it shows the move boxes at once, as /ct lanes unlock does.
    widget(inst, ctx, "Lock the lanes"):__fire("OnValueChanged", true)
    assertEqual(NS.GetSetting("general.lanesLocked"), true)
    widget(inst, ctx, "Lock the lanes"):__fire("OnValueChanged", false)
    assertEqual(NS.GetSetting("general.lanesLocked"), false)
    assertTrue(NS.LaneAnchor.IsUnlocked(), "the move boxes show at once")
end)

test("lanes page: a pick keeps the open tab", function()
    local inst, ctx = shownPage()
    local NS = inst.NS
    NS.Helpers.SelectTab("lanes", NS.LANES_TABS.icons)
    NS.LanesPage.Select("pet")
    assertEqual(ctx.activeTab, NS.LANES_TABS.icons)
    assertTrue(widget(inst, ctx, "Mark interrupted casts") ~= nil)
end)

test("lanes page: copy from player copies everything but anchor and label", function()
    local inst = T.load()
    local NS = inst.NS
    NS.SetByPath("lanes.player.tooltip", false)
    NS.SetByPath("lanes.player.iconSize", 40)
    NS.SetByPath("lanes.player.borderColor", { r = 0.1, g = 0.2, b = 0.3, a = 1 })
    NS.SetByPath("lanes.player.visibility.show", "combat")
    NS.SetByPath("lanes.player.anchor.x", 99)
    NS.SetByPath("lanes.player.labelText", "Me")
    NS.SetByPath("lanes.player.enabled", false)
    assertTrue(NS.LanesPage.CopyFrom("player", "pet"))
    local pet = lane(inst, "pet")
    assertEqual(pet.tooltip, false)
    assertEqual(pet.iconSize, 40)
    assertEqual(pet.borderColor.b, 0.3)
    assertEqual(pet.visibility.show, "combat")
    assertEqual(pet.anchor.x, 0, "the anchor stays the lane's own")
    assertEqual(pet.anchor.mode, "dock")
    assertEqual(pet.labelText, "", "the label text stays the lane's own")
    assertEqual(pet.enabled, true, "the switch stays the lane's own")
    -- A copied color is the lane's own table, not the source's.
    NS.SetByPath("lanes.player.borderColor", { r = 1, g = 1, b = 1, a = 1 })
    assertEqual(pet.borderColor.b, 0.3)
end)

test("lanes page: reset lane restores defaults for that lane only", function()
    local inst = T.load()
    local NS = inst.NS
    NS.SetByPath("lanes.pet.width", 300)
    NS.SetByPath("lanes.pet.anchor.mode", "free")
    NS.SetByPath("lanes.player.width", 600)
    NS.LaneIgnore.Add("pet", 2649)
    NS.LaneIgnore.Remove("pet", 6603)
    assertTrue(NS.LanesPage.AcceptReset("pet"))
    local pet, D = lane(inst, "pet"), NS.defaults.profile.lanes.pet
    assertEqual(pet.width, D.width)
    assertEqual(pet.anchor.mode, "dock")
    assertEqual(pet.anchor.point, "TOP")
    assertEqual(pet.strata, "LOW")
    assertEqual(pet.ignore[2649], nil, "the ignore list is back to its seed")
    assertEqual(pet.ignore[6603], true)
    assertEqual(lane(inst, "player").width, 600, "the Player lane is untouched")
end)

test("lanes page: forever profile: no delve or arena rows on the Visibility tab", function()
    local NS = T.load().NS
    local delve = NS.FindSchemaRow("lanes.player.visibility.where.delve")
    local arena = NS.FindSchemaRow("lanes.pet.visibility.where.arena")
    assertTrue(NS.FindSchemaRow("lanes.player.visibility.where.raid") ~= nil)
    if NS.Compat.IsForever() then
        assertEqual(delve, nil)
        assertEqual(arena, nil)
    else
        assertTrue(delve ~= nil and arena ~= nil)
        assertEqual(table.concat(delve.clients, ","), "retail")
        assertEqual(table.concat(arena.clients, ","), "retail")
    end
end)

test("lanes page: vehicle and pet battle hides are Retail-only rows", function()
    local NS = T.load().NS
    local veh = NS.FindSchemaRow("lanes.player.visibility.hideVehicle")
    local pb = NS.FindSchemaRow("lanes.pet.visibility.hidePetBattle")
    assertTrue(NS.FindSchemaRow("lanes.player.visibility.hideMounted") ~= nil)
    if NS.Compat.IsForever() then
        assertEqual(veh, nil)
        assertEqual(pb, nil)
    else
        assertEqual(table.concat(veh.clients, ","), "retail")
        assertEqual(table.concat(pb.clients, ","), "retail")
    end
end)

test("lanes page: Size and position has Frame strata (BACKGROUND to HIGH, + Match host in unit-frame mode) and Frame level 0-50", function()
    local NS = T.load().NS
    local strata = NS.FindSchemaRow("lanes.player.strata")
    assertEqual(strata.group, NS.LANES_TABS.size)
    local function offered()
        local out = {}
        for _, v in ipairs(strata.values()) do out[#out + 1] = v.value end
        return table.concat(out, ",")
    end
    assertEqual(offered(), "BACKGROUND,LOW,MEDIUM,HIGH")
    NS.SetByPath("lanes.player.anchor.mode", "unit")
    assertEqual(offered(), "BACKGROUND,LOW,MEDIUM,HIGH,HOST")
    assertEqual(NS.GetSetting("lanes.player.strata"), "HOST", "unit mode takes Match host by default")
    assertFalse(NS.SetByPath("lanes.player.strata", "DIALOG"), "DIALOG is not a player strata (frame-layering-§1)")
    assertTrue(NS.SetByPath("lanes.player.strata", "MEDIUM"))
    local level = NS.FindSchemaRow("lanes.pet.levelOffset")
    assertEqual(level.group, NS.LANES_TABS.size)
    assertEqual(level.min, 0)
    assertEqual(level.max, 50)
end)

test("lanes page: the dock gap and the frame name show only in the modes that use them", function()
    local inst, ctx = shownPage()
    local NS = inst.NS
    NS.Helpers.SelectTab("lanes", NS.LANES_TABS.size)
    assertFalse(widget(inst, ctx, "Spacing (px)") ~= nil, "a free lane has no gap")
    NS.SetByPath("lanes.player.anchor.mode", "unit")
    NS.Helpers.RefreshPanel(ctx, true)
    assertTrue(widget(inst, ctx, "Spacing (px)") ~= nil)
    assertTrue(widget(inst, ctx, "Frame by name") ~= nil)
    NS.LanesPage.Select("pet")
    assertTrue(widget(inst, ctx, "Spacing (px)") ~= nil, "the Pet lane docks")
    assertFalse(widget(inst, ctx, "Frame by name") ~= nil)
end)

test("lanes page: ignore tab add by ID, by name, remove, reset to seed", function()
    local inst, ctx = shownPage({ mutate = installIds })
    local NS, M = inst.NS, inst.mocks
    M.addIdRecord("spell", 2649, "Growl", 132270)
    NS.LanesPage.Select("pet")
    NS.Helpers.SelectTab("lanes", NS.LANES_TABS.ignore)
    local LI = NS.LaneIgnore
    assertEqual(table.concat(LI.Entries("pet"), ","), "6603")
    assertEqual(LI.Resolve("2649"), 2649)
    assertEqual(LI.Resolve("Growl"), 2649, "by name")
    assertTrue(LI.Add("pet", 2649))
    assertTrue(NS.LaneCasts.IsIgnored("pet", 2649))
    assertFalse(NS.LaneCasts.IsIgnored("player", 2649), "per lane")
    assertTrue(LI.Remove("pet", 6603))
    assertEqual(lane(inst, "pet").ignore[6603], false, "a removed seed is stored false")
    assertTrue(LI.Remove("pet", 2649))
    assertEqual(lane(inst, "pet").ignore[2649], nil)
    LI.ResetToSeed("pet")
    assertEqual(table.concat(LI.Entries("pet"), ","), "6603")
    -- The tab draws the list's add box.
    assertTrue(widget(inst, ctx, "Add a spell") ~= nil, "the add box is drawn")
end)

test("lanes page: slash: /ct lane pet off disables the pet lane", function()
    local inst = T.load()
    local NS, M = inst.NS, inst.mocks
    NS.Slash:OnSlash("lane pet off")
    assertEqual(lane(inst, "pet").enabled, false)
    assertTrue(anyLine(M, "Pet lane"))
    NS.Slash:OnSlash("lane pet on")
    assertEqual(lane(inst, "pet").enabled, true)
    NS.Slash:OnSlash("lane player")
    assertEqual(lane(inst, "player").enabled, false, "no on or off flips it")
    M.__resetPrinted()
    NS.Slash:OnSlash("lane cat off")
    assertTrue(anyLine(M, "Usage"))
end)

test("lanes page: slash: /ct ignore add 2649 pet", function()
    local inst = T.load()
    local NS, M = inst.NS, inst.mocks
    NS.Slash:OnSlash("ignore add 2649 pet")
    assertEqual(lane(inst, "pet").ignore[2649], true)
    assertEqual(lane(inst, "player").ignore[2649], nil)
    NS.Slash:OnSlash("ignore add 2649")
    assertEqual(lane(inst, "player").ignore[2649], true, "the Player lane by default")
    NS.Slash:OnSlash("ignore remove 2649 pet")
    assertEqual(lane(inst, "pet").ignore[2649], nil)
    M.__resetPrinted()
    NS.Slash:OnSlash("ignore list player")
    -- A report (LibKa0s#79): re-pinned from the chat line to the console, chat the one pointer.
    assertTrue(NS.DebugLog:FindLine("2649") ~= nil, "the list is in the console")
    assertTrue(anyLine(M, "ignore list player: "), "the report's pointer")
    NS.Slash:OnSlash("ignore reset player")
    assertEqual(lane(inst, "player").ignore[2649], nil)
    M.__resetPrinted()
    NS.Slash:OnSlash("ignore add")
    assertTrue(anyLine(M, "Usage"))
end)

test("lanes page: the lane and ignore verbs answer while the addon is disabled", function()
    local inst = T.load()
    local NS = inst.NS
    NS.SetByPath("general.enabled", false)
    NS.Slash:OnSlash("lane pet off")
    NS.Slash:OnSlash("ignore add 2649 pet")
    assertEqual(lane(inst, "pet").enabled, false)
    assertEqual(lane(inst, "pet").ignore[2649], true)
end)

test("lanes page: the page's Defaults resets both lanes and their ignore lists", function()
    local inst, ctx = shownPage()
    local NS = inst.NS
    NS.SetByPath("lanes.player.seconds", 20)
    NS.SetByPath("lanes.pet.seconds", 8)
    NS.LaneIgnore.Add("player", 2649)
    ctx.panel.defaultsOnClick()
    assertEqual(lane(inst, "player").seconds, 12)
    assertEqual(lane(inst, "pet").seconds, 12)
    assertEqual(lane(inst, "player").ignore[2649], nil)
end)

test("lanes page: preview fills the picked lane with sample casts", function()
    local inst = T.load({ mutate = installPaint })
    local NS = inst.NS
    local n = NS.LanesPage.Preview("player")
    assertTrue(n > 0, "icons pushed")
    assertEqual(#NS.LaneRender.__icons("player"), n)
    local marked = 0
    for _, f in ipairs(NS.LaneRender.__icons("player")) do if f.interrupted then marked = marked + 1 end end
    assertEqual(marked, 1, "one sample shows the interrupted mark")
    NS.SetByPath("lanes.pet.enabled", false)
    assertEqual(NS.LanesPage.Preview("pet"), 0)
end)

test("lanes page: a Use class color companion draws the player's class color", function()
    local inst = T.load({ mutate = function(m)
        installPaint(m)
        m.RAID_CLASS_COLORS = { MAGE = { r = 0.25, g = 0.78, b = 0.92 } }
    end })
    local NS = inst.NS
    -- The swatch, not the skin's label color, is what the companion falls back to here.
    NS.SetByPath("lanes.player.labelColorFromSkin", false)
    NS.SetByPath("lanes.player.labelClassColor", true)
    local fs = NS.LaneRender.__label("player")
    local r, g, b = fs:GetTextColor()
    assertEqual(r, 0.25)
    assertEqual(g, 0.78)
    assertEqual(b, 0.92)
    NS.SetByPath("lanes.player.labelClassColor", false)
    r = fs:GetTextColor()
    assertEqual(r, 1, "off, the swatch again")
end)

test("lanes page: the words follow options-ui-§16/§21 and frame-layering-§1", function()
    local inst, ctx = shownPage()
    local NS, L = inst.NS, inst.NS.L
    -- A button that opens a confirmation ends in an ellipsis.
    assertTrue(widget(inst, ctx, "Reset lane…") ~= nil, "Reset lane… is drawn")
    -- No label writes seconds as (s).
    for _, row in ipairs(NS.SchemaForPage("lanes")) do
        assertFalse((row.label or ""):find("(s)", 1, true) ~= nil, row.label)
    end
    -- A composed border style keeps its own tooltip only through `tooltips` (anti-pattern #106).
    local style = NS.FindSchemaRow("lanes.player.borderTexture")
    assertEqual(style.dialogControl, "Ka0sMedia_Statusbar")
    assertTrue(style.tooltip:find(L["The texture each icon's border is drawn with. Flat is a plain line."], 1, true) == 1)
    -- The row's own sentence comes before the library's tiers, never after.
    local strata = NS.FindSchemaRow("lanes.pet.strata")
    local own = L["Match host draws the lane on its unit frame's strata, and is offered while the lane is on one."]
    assertEqual(strata.tooltip, own .. " " .. NS.Helpers.StrataTooltip({ "BACKGROUND", "LOW", "MEDIUM", "HIGH" })
        .. " " .. L["Default: Low."])
end)

-- red under: either row without its bounds or its gray-out, or a linked or copied lane left behind
test("lanes page: Now line width and Glow thickness run 1 to 6 and gray out with their switch", function()
    local NS = T.load().NS
    for rel, parent in pairs({ nowWidth = "now", glowSize = "glowLongCD" }) do
        local path = "lanes.pet." .. rel
        local row = NS.FindSchemaRow(path)
        assertEqual(row.min, 1, rel)
        assertEqual(row.max, 6, rel)
        assertEqual(row.step, 1, rel)
        assertFalse(row.disabledIf(row), rel .. " is live while its switch is on")
        NS.SetByPath("lanes.pet." .. parent, false)
        assertTrue(row.disabledIf(row), rel .. " is gray while its switch is off")
        NS.SetByPath("lanes.player." .. rel, 5)
        NS.SetByPath("lanes.pet.link", true)
        assertEqual(NS.LaneRender.Config("pet")[rel], 5, rel .. ": a linked Pet lane follows")
        NS.SetByPath("lanes.pet.link", false)
        NS.LanesPage.CopyFrom("player", "pet")
        assertEqual(NS.GetSetting(path), 5, rel .. ": copied")
        NS.LanesPage.AcceptReset("pet")
        assertEqual(NS.GetSetting(path), 2, rel .. ": reset")
    end
end)

-- The lanes' two text rows (settings review 2026-12-31-2, D-1; options-ui-§36). red under: either row
-- without `dialogControl = "EditBox"`, which draws an empty dropdown and prints a line in chat
test("lanes page: Label text and Frame by name are text boxes, and Enter saves what was typed", function()
    local inst, ctx = shownPage()
    local NS = inst.NS
    for _, key in ipairs({ "player", "pet" }) do
        NS.LanesPage.Select(key)
        NS.SetByPath("lanes." .. key .. ".anchor.mode", "unit")
        for _, case in ipairs({
            { "ticks", "Label text", "labelText", "Main" },
            { "size", "Frame by name", "anchor.frameName", "ElvUF_Player" },
        }) do
            NS.Helpers.SelectTab("lanes", NS.LANES_TABS[case[1]])
            NS.Helpers.RefreshPanel(ctx, true)
            local path = "lanes." .. key .. "." .. case[3]
            local box = widget(inst, ctx, case[2])
            assertTrue(box ~= nil, path .. " is drawn")
            assertEqual(box.type, "EditBox", path)
            box:__fire("OnEnterPressed", case[4])
            assertEqual(NS.GetSetting(path), case[4], path)
            box:__fire("OnEnterPressed", "")
            assertEqual(NS.GetSetting(path), "", path .. " can be emptied")
        end
    end
    assertFalse(anyLine(inst.mocks, "empty dropdown"), "no line for the author in chat")
end)

-- red under: a drawn text row on any page with neither a list of choices nor a control named
test("settings pages: every drawn text row names its choices or its control (options-ui-§36)", function()
    local NS = T.load().NS
    local n = 0
    for _, row in ipairs(NS.Schema) do
        if row.type == "string" and not row.skipRender then
            n = n + 1
            assertTrue(row.values ~= nil or row.dialogControl ~= nil, tostring(row.path))
        end
    end
    assertTrue(n > 10, "the text rows were read")
end)

-- ── deferred review items (plan Task 5.2b) ──────────────────────────────────────────────────────

test("lanes page: every pixel row says (px) (options-ui-§21 Units)", function()
    local NS = T.load().NS
    for _, key in ipairs({ "width", "iconSize", "spacing", "anchor.gap", "padding", "tickWidth",
                             "nowWidth", "glowSize" }) do
        local row = NS.FindSchemaRow("lanes.player." .. key)
        assertTrue(row.label:sub(-5) == " (px)", key .. ": " .. tostring(row.label))
    end
end)

test("lanes page: the three texture pickers offer Flat, so the flat default stays pickable", function()
    local NS = T.load().NS
    for _, key in ipairs({ "bgTexture", "borderTexture", "laneBorderTexture" }) do
        local row = NS.FindSchemaRow("lanes.player." .. key)
        local values = type(row.values) == "function" and row.values() or row.values
        assertEqual(values[""], NS.L["Flat"], key .. " lists Flat as \"\"")
        assertTrue(NS.SetByPath("lanes.player." .. key, ""), key .. " takes \"\"")
    end
end)

test("lanes page: the Frame level tooltip says lanes at one level mix their icons (frame-layering-§3)", function()
    local NS = T.load().NS
    local tip = NS.FindSchemaRow("lanes.pet.levelOffset").tooltip
    assertTrue(tip:find("Two lanes that overlap at the same level mix their icons, so give one a higher level.", 1, true) ~= nil, tip)
end)

-- ── the Pet lane's link (owner, 2026-11-11, after KickCD's Focus-mirrors-Target) ───────────────

test("lanes link: off by default; on, the Pet lane reads the Player lane's look but keeps its own place", function()
    local inst = T.load({ mutate = installPaint })
    local NS, R = inst.NS, inst.NS.LaneRender
    assertEqual(lane(inst, "pet").link, false, "off out of the box: the Pet lane keeps its own look")
    assertFalse(R.IsLinked("pet"))
    assertFalse(R.IsLinked("player"), "only the Pet lane links")
    assertEqual(R.Config("pet").iconSize, 24, "unlinked: its own")
    NS.SetByPath("lanes.player.iconSize", 40)
    NS.SetByPath("lanes.pet.link", true)
    assertTrue(R.IsLinked("pet"))
    local cfg = R.Config("pet")
    assertEqual(cfg.iconSize, 40, "the Player lane's size")
    assertEqual(cfg.borderColor.g, lane(inst, "player").borderColor.g, "the Player lane's border color")
    assertEqual(cfg.anchor.mode, "dock", "its own place")
    assertEqual(cfg.labelText, "", "its own label text")
    assertEqual(cfg.enabled, true, "its own switch")
    assertTrue(not pcall(function() cfg.iconSize = 10 end), "the linked view is read-only")
    assertEqual(lane(inst, "pet").iconSize, 24, "nothing is copied into the Pet lane's table")
    -- A later change to the Player lane reaches the Pet lane's frame.
    NS.SetByPath("lanes.player.iconSize", 50)
    assertEqual(R.__cfg("pet").iconSize, 50, "the Pet lane applied the Player lane's new size")
    NS.SetByPath("lanes.pet.link", false)
    assertEqual(R.Config("pet").iconSize, 24, "unlinked again: its own look back, untouched")
end)

test("lanes link: a linked Pet lane follows the Player lane's Visibility", function()
    local inst = T.load({ mutate = installPaint })
    local NS = inst.NS
    NS.SetByPath("lanes.pet.link", true)
    NS.SetByPath("lanes.player.visibility.show", "never")
    assertEqual(NS.LaneRender.Config("pet").visibility.show, "never")
    assertEqual(lane(inst, "pet").visibility.show, "always", "the Pet lane's own setting is kept")
end)

test("lanes link: the Pet lane's tabs show only the rows it keeps while linked, with a note", function()
    local inst, ctx = shownPage()
    local NS = inst.NS
    NS.LanesPage.Select("pet")
    NS.Helpers.RefreshPanel(ctx, true)
    assertTrue(widget(inst, ctx, "Link to Player lane") ~= nil, "the Pet lane's General tab has the link")
    NS.SetByPath("lanes.pet.link", true)
    local shown = NS.LanesPage.ShownRows("lanes", "pet", NS.SchemaForPage("lanes", "pet"))
    local roots, lock = {}, false
    for _, row in ipairs(shown) do
        local root = row.path:match("^lanes%.pet%.([^.]+)")
        if root then roots[root] = true end
        if row.path == "general.lanesLocked" then lock = true end
    end
    assertTrue(roots.enabled and roots.link and roots.anchor and roots.labelText and roots.strata, "its own rows")
    assertTrue(lock, "Lock the lanes stays while linked: it is both lanes' row")
    assertTrue(not roots.iconSize and not roots.visibility and not roots.borderColor, "no mirrored row")
    local _, keys = NS.Helpers.RenderTabbedSchema(ctx, "lanes", nil, nil, { tabs = NS.LanesPage.HOST_TABS })
    local list = table.concat(keys or {}, ",")
    assertTrue(list:find(NS.LANES_TABS.icons, 1, true) == nil, "Icons drops off the strip: " .. list)
    assertTrue(list:find(NS.LANES_TABS.size, 1, true) ~= nil, "Size and position stays for the place rows")
    NS.Helpers.SelectTab("lanes", NS.LANES_TABS.general)
    NS.Helpers.RefreshPanel(ctx, true)
    local note = NS.L["Linked to the Player lane. Only where this lane sits and its label text are set here; untick Link to Player lane to give it its own look."]
    assertTrue(widget(inst, ctx, note) ~= nil, "the note says why")
    -- The schema keeps every row: the CLI and the resets reach them.
    assertTrue(NS.FindSchemaRow("lanes.pet.iconSize") ~= nil)
    assertTrue(#NS.LanesPage.Rows("pet") > #shown, "Reset lane still covers every row")
    -- The Player lane's page is untouched and has no link row.
    NS.LanesPage.Select("player")
    NS.Helpers.RefreshPanel(ctx, true)
    assertTrue(widget(inst, ctx, "Link to Player lane") == nil)
    assertEqual(NS.FindSchemaRow("lanes.player.link"), nil)
end)

test("lanes link: Copy settings from Player lane gives the Pet lane its own copy and unlinks it", function()
    local inst = T.load()
    local NS = inst.NS
    NS.SetByPath("lanes.player.iconSize", 44)
    NS.SetByPath("lanes.pet.link", true)
    assertTrue(NS.LanesPage.CopyFrom("player", "pet"))
    assertEqual(lane(inst, "pet").link, false, "unlinked")
    assertEqual(lane(inst, "pet").iconSize, 44, "its own copy of the look")
    NS.SetByPath("lanes.player.iconSize", 30)
    assertEqual(NS.LaneRender.Config("pet").iconSize, 44, "drifts apart from here")
end)
