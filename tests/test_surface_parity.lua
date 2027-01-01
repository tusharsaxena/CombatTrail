-- tests/test_surface_parity.lua — every degradation stub carries the surface of what it stands in for
-- (testing-§8, "Stub-surface parity"). Each case reads the addon loaded twice -- whole, and with the
-- LibKa0s file list EMPTY (the deliberately partial list, never a hand-written stub) -- and asserts
-- the members this addon reaches on each adopted module present, with the same type, on both arms.
-- Each case's comment names the grep its member list came from.

local T = _G.CT_TEST
local test, assertEqual, assertTrue = T.test, T.assertEqual, T.assertTrue

local installPaint = dofile(T.root .. "/tests/_kit/mock_paint.lua")

local live, degraded
local function pair()
    live = live or T.load()
    degraded = degraded or T.load({ libFiles = {} })
    return live, degraded
end

--- Each named member has the same type on the live and the library-absent load. Every divergence is
--- gathered into one message (testing-§8: a stub missing four members costs one round, not four).
local function bothArms(label, get, members)
    local l, d = pair()
    local problems = {}
    local names = {}
    for name in pairs(members) do names[#names + 1] = name end
    table.sort(names)
    for _, name in ipairs(names) do
        local want = members[name]
        local lt, dt = type((get(l.NS) or {})[name]), type((get(d.NS) or {})[name])
        if lt ~= want then problems[#problems + 1] = "live " .. name .. " is " .. lt end
        if dt ~= want then problems[#problems + 1] = "stub " .. name .. " is " .. dt end
    end
    assertEqual(table.concat(problems, "; "), "", label)
end

--- The member names a grep hit list carries, as { [name] = "function" }.
local function fns(list)
    local out = {}
    for _, name in ipairs(list) do out[name] = "function" end
    return out
end

test("parity: the degraded load is the library-absent load, and it initializes and answers /ct", function()
    local _, d = pair()
    assertEqual(d.mocks.LibStub("LibKa0s-Core-1.0", true), nil, "the library is not absent")
    assertTrue(d.NS.db ~= nil, "InitDB ran")
    d.mocks.__resetPrinted()
    d.NS.Slash:OnSlash("version")
    assertTrue(#d.mocks.__printed() > 0, "/ct version answered")
end)

test("parity: the DebugLog stub carries every member this addon calls", function()
    -- members from: grep -rhoE "NS\.DebugLog[.:][A-Za-z]+" core/ modules/ settings/ | sort -u
    bothArms("NS.DebugLog", function(NS) return NS.DebugLog end, fns({
        "Add", "Debug", "DebugAtEnable", "DebugChanged", "DebugOnce", "Show", "ConsoleCheckbox",
        "DebugVerb", "IsEnabled", "IsShown", "Report", "RunDiagnostics", "SetEnabled", "Toggle",
    }))
end)

test("parity: the Perf stub carries every member this addon reads", function()
    -- members from: grep -rhoE "NS\.Perf[.:][A-Za-z]+|Perf\.(on|Note)\b" core/ modules/ settings/ | sort -u
    bothArms("NS.Perf", function(NS) return NS.Perf end,
        { OnCommand = "function", Note = "function", on = "boolean" })
end)

test("parity: the Pool stub carries every member this addon calls", function()
    -- members from: grep -rhoE "NS\.Pool[.:][A-Za-z]+" core/ modules/ settings/ | sort -u
    bothArms("NS.Pool", function(NS) return NS.Pool end, fns({ "Acquire", "New", "ReleaseAll" }))
end)

test("parity: the Launcher stub carries every member this addon calls", function()
    -- members from: grep -rhoE "NS\.Launcher[.:][A-Za-z]+" core/ modules/ settings/ | sort -u
    bothArms("NS.Launcher", function(NS) return NS.Launcher end, fns({ "IsShown", "Register", "SetShown" }))
end)

test("parity: the Lifecycle stub carries the live latch's surface", function()
    -- members from: grep -rhoE "NS\.lifecycle[.:][A-Za-z]+" core/ modules/ settings/ tests/ | sort -u
    local l, d = pair()
    T.assertSurfaceParity(l.NS.lifecycle, d.NS.lifecycle, "NS.lifecycle")
    bothArms("NS.lifecycle", function(NS) return NS.lifecycle end,
        fns({ "IsDown", "IsHeld", "Set", "Hold", "Release" }))
end)

test("parity: the Slash stub carries every member this addon calls", function()
    -- members from: grep -rhoE "NS\.Slash[.:][A-Za-z]+|Sl[.:](DisabledLine|OnSlash)" core/ modules/ settings/ | sort -u
    bothArms("NS.Slash", function(NS) return NS.Slash end,
        fns({ "LandingRows", "Register", "OnSlash", "DisabledLine" }))
end)

test("parity: the Bus stub carries the record's surface", function()
    -- members from: grep -rhoE "NS\.busRecord[.:][A-Za-z]+|NS\.(SendBus|NewBusTarget|BusStandDown|BusStandUp)\b" core/ modules/ settings/ | sort -u
    local l, d = pair()
    T.assertSurfaceParity(l.NS.busRecord, d.NS.busRecord, "NS.busRecord")
    bothArms("NS", function(NS) return NS end,
        fns({ "NewBusTarget", "BusStandDown", "BusStandUp" }))
end)

test("parity: the Sim stub carries the seam's surface", function()
    -- members from: grep -rhoE "NS\.SimSeam[.:][A-Za-z]+" core/ modules/ settings/ | sort -u, and the
    -- seam stub's own four (core/SimSetup.lua newSeamStub)
    bothArms("NS.SimSeam", function(NS) return NS.SimSeam end,
        fns({ "SetProvider", "Live", "Keys", "Unwrapped" }))
end)

test("parity: the Core seam carries every member this addon reads", function()
    -- members from: grep -rhoE "NS\.(Print|SafeToString|IsConcatSafe|SafeRegister[A-Za-z]*|ApplySkin|SKIN|MakeCloseButton|MakeResizable|RaiseStaticPopups|ClassColor|CropIcon|IconFloor|ICON_CROP)\b" core/ modules/ settings/ | sort -u
    local members = fns({
        "Print", "SafeToString", "IsConcatSafe", "SafeRegisterEvent", "SafeRegisterUnitEvent",
        "SafeRegisterEvents", "ApplySkin", "MakeCloseButton", "MakeResizable", "RaiseStaticPopups",
        "ClassColor", "CropIcon", "IconFloor",
    })
    members.SKIN = "table"
    members.ICON_CROP = "number"
    bothArms("NS", function(NS) return NS end, members)
end)

test("parity: the Widgets seam carries every member this addon calls", function()
    -- members from: grep -rhoE "NS\.(MakeDropdown|MakeTestStrip|MakeSimStrip|MakeFooter|MakeHeader|OpenMenu|CloseMenu|CanOpenMenu|IconText)\b" core/ modules/ settings/ | sort -u
    bothArms("NS", function(NS) return NS end, fns({
        "MakeDropdown", "MakeTestStrip", "MakeSimStrip", "MakeFooter", "MakeHeader", "OpenMenu",
        "CloseMenu", "CanOpenMenu", "IconText", "MakeLoading",
    }))
end)

test("parity: the Media and Env seams carry every member this addon calls", function()
    -- members from: grep -rhoE "NS\.(Icon|MediaFont|Meta|Version)\b" core/ modules/ settings/ | sort -u
    bothArms("NS", function(NS) return NS end, fns({ "Icon", "MediaFont", "Meta", "Version" }))
end)

test("parity: the Toast stub carries the live instance's surface", function()
    -- members from: the live instance's public methods (modules/BestToast.lua's toast, NS.NewToast),
    -- which NS.ToastStub mirrors (core/ToastSetup.lua); the degraded NewToast answers the stub
    local l, d = pair()
    local liveToast, stub = l.NS.BestToast.Instance(), d.NS.BestToast.Instance()
    assertTrue(stub == d.NS.ToastStub, "the degraded NewToast answers the stub")
    local members = {}
    for name, fn in pairs(getmetatable(liveToast) and getmetatable(liveToast).__index or liveToast) do
        if type(fn) == "function" and name:match("^%u") then members[name] = "function" end
    end
    assertTrue(next(members) ~= nil, "the live toast has no public method")
    bothArms("Toast instance", function(NS) return NS.BestToast.Instance() end, members)
end)

test("parity: the Callout stub answers every member a live call-out has (Retail)", function()
    -- members from: grep -rhoE "NS\.Callout[.:][A-Za-z]+" core/ modules/ settings/ | sort -u, held
    -- whole: the stub mirrors the library's docs/api/Callout instance surface (core/CalloutSetup.lua)
    if T.NS.Compat.IsForever() then return end
    local l, d = pair()
    assertTrue(d.NS.Callout == nil or d.NS.Callout == d.NS.CalloutStub, "the degraded seam is the stub")
    T.assertSurfaceParity(l.NS.Callout, d.NS.CalloutStub, "Callout instance")
    bothArms("NS.Callout", function(NS) return NS.Callout or NS.CalloutStub end,
        fns({ "SetLocked", "Get", "SchemaRows", "Set", "SettingsTab", "Suspend" }))
end)

test("parity: the Options stub carries every Helpers member this addon calls", function()
    -- members from: grep -rhoE "\b(O|H|Helpers|NS\.Helpers)\.[A-Z][A-Za-z]+" core/ modules/ settings/ | sort -u
    -- (the options-ui-§1 load-completing stub narrows what a member does, never which exist)
    local l = pair()
    local used = {}
    local p = io.popen('cd "' .. T.root .. '" && grep -rhoE "\\bNS\\.Helpers[.:][A-Z][A-Za-z]+" core/ modules/ settings/ | sort -u')
    for line in p:lines() do used[#used + 1] = line:match("[.:]([A-Za-z]+)$") end
    p:close()
    assertTrue(#used > 0, "the grep found no NS.Helpers member")
    local members = {}
    for _, name in ipairs(used) do
        local t = type(l.NS.Helpers[name])
        if t ~= "nil" then members[name] = t end
    end
    bothArms("NS.Helpers", function(NS) return NS.Helpers end, members)
end)

--- The matches of the extended regex `re` in the addon's own code, sorted, unique (`grep -rhoE`), over
--- `where` (default the three code folders).
local function grepped(re, where)
    local out = {}
    local p = io.popen(('cd "%s" && grep -rhoE "%s" %s | sort -u'):format(T.root, re, where or "core/ modules/ settings/"))
    for line in p:lines() do out[#out + 1] = (line:gsub("\r$", "")) end
    p:close()
    assertTrue(#out > 0, "the grep found nothing: " .. re)
    return out
end

test("parity: the Skin stub carries the library's whole vocabulary and every member this addon calls", function()
    -- members from: grep -rhoE "\bNS\.Skin\.[A-Z][A-Za-z]+" core/ modules/ settings/ | sort -u, the
    -- same for `S.` in the files that take `local S = NS.Skin`, and LibKa0s-Skin-1.0's VOCAB
    -- red under: drop a name ("HoverArt") from the list in core/SkinSetup.lua's degraded arm
    local l, d = pair()
    local members = {}
    for _, hit in ipairs(grepped("\\bNS\\.Skin\\.[A-Z][A-Za-z]+")) do members[hit:match("([A-Za-z]+)$")] = "function" end
    local users = {}
    for _, hit in ipairs(grepped("^ +local S = NS\\.Skin\\b", "-H core/ modules/ settings/")) do
        users[hit:match("^([^:]+):")] = true
    end
    for file in pairs(users) do
        for _, hit in ipairs(grepped("\\bS\\.[A-Z][A-Za-z_]+", file)) do
            local name = hit:match("([A-Z][A-Za-z_]+)$")
            local t = type(l.NS.Skin[name])
            if t ~= "nil" then members[name] = t end
        end
    end
    -- The one member the stub leaves out on purpose: NS.SkinEscape asks for it and carries the
    -- library-absent body itself (tests/test_skin_escape.lua).
    members.Escape = nil
    local lib = l.mocks.LibStub("LibKa0s-Skin-1.0")
    assertTrue(#lib.VOCAB > 0, "the library's vocabulary is empty")
    for _, name in ipairs(lib.VOCAB) do members[name] = "function" end
    bothArms("NS.Skin", function(NS) return NS.Skin end, members)
    assertEqual(d.NS.Skin.FROM_SKIN, l.NS.Skin.FROM_SKIN, "the From skin mark is the same string")
end)

test("parity: the Schema stub carries every member this addon calls", function()
    -- members from: grep -rhoE "\b(SchemaLib|__schemaLib)\.[A-Z][A-Za-z]+|\bS\.[A-Z][A-Za-z]+" settings/Schema.lua
    -- and grep -rhoE "NS\.__schemaLib\.[A-Z][A-Za-z]+" core/ modules/ settings/ | sort -u
    -- red under: drop S.BulkRun or Stub.Write from settings/Schema.lua
    local runtime, major = {}, { New = "function" }
    for _, hit in ipairs(grepped("\\bS\\.[A-Z][A-Za-z]+", "settings/Schema.lua")) do
        runtime[hit:match("([A-Za-z]+)$")] = "function"
    end
    for _, hit in ipairs(grepped("\\b(SchemaLib|__schemaLib)\\.[A-Z][A-Za-z]+")) do
        major[hit:match("([A-Za-z]+)$")] = "function"
    end
    bothArms("NS.SchemaRuntime", function(NS) return NS.SchemaRuntime end, runtime)
    bothArms("NS.__schemaLib", function(NS) return NS.__schemaLib end, major)
    bothArms("NS", function(NS) return NS end, fns({
        "RegisterSchemaRows", "FindSchemaRow", "SetByPath", "ApplyDefault", "GetSetting", "ValidateSchema",
    }))
    local l, d = pair()
    assertEqual(#d.NS.Schema > 0, true, "the library-absent load registered its rows")
    assertEqual(d.NS.GetSetting("general.enabled"), l.NS.GetSetting("general.enabled"), "both arms read a setting")
end)

test("parity: NS.Compat answers the same surface with and without the library", function()
    -- members from: grep -rhoE "\bNS\.Compat[.:][A-Za-z]+" core/ modules/ settings/ | sort -u
    -- red under: drop the stub arm of one routed member (IsSafeKey) from core/Compat.lua
    local l, d = pair()
    T.assertSurfaceParity(l.NS.Compat, d.NS.Compat, "NS.Compat")
    local members = {}
    for _, hit in ipairs(grepped("\\bNS\\.Compat[.:][A-Za-z]+")) do
        members[hit:match("([A-Za-z]+)$")] = "function"
    end
    bothArms("NS.Compat", function(NS) return NS.Compat end, members)
end)

-- Charts, Stepper and Tooltip have no stub table: each caller guards the missing major and carries its
-- own fallback. Their cases hold the members the addon calls present on the live major, and the
-- caller's fallback answering with the library absent.

test("parity: with no Charts major the Insights tab keeps its filters and says so", function()
    -- members from: grep -rhoE "\bNS\.Charts[.:][A-Za-z]+" core/ modules/ settings/ | sort -u
    -- red under: drop the `if not NS.Charts then return end` guard from modules/Results_Insights.lua
    local l = pair()
    for _, hit in ipairs(grepped("\\bNS\\.Charts[.:][A-Za-z]+")) do
        local name = hit:match("([A-Za-z]+)$")
        assertTrue(l.NS.Charts[name] ~= nil, "the live Charts major has no " .. name)
    end
    local NS = T.load({ libFiles = {}, mutate = function(m) installPaint(m) end }).NS
    assertEqual(NS.Charts, nil, "the major is not absent")
    NS.Results.ShowTab("insights")
    local pane = assert(NS.Results.__ui().insights, "the tab was not built")
    assertEqual(pane.ctx, nil, "a chart context with no library")
    assertTrue(pane.empty:IsShown(), "the tab says nothing")
    assertTrue(pane.empty:GetText():find("charts are unavailable", 1, true) ~= nil, "the tab does not say why")
end)

test("parity: with no Stepper major the store's size is counted in the asker's frame", function()
    -- members from: grep -nE "Stepper[.:]New|\b(counter|st):[A-Z][A-Za-z]+" modules/Retention.lua
    -- red under: drop the `Stepper and` guard from stepper() in modules/Retention.lua
    local function ask(inst)
        local g = inst.NS.db.global
        g.fights = {}
        for i = 1, inst.NS.Retention.WARM_MAX + 4 do g.fights["f" .. i] = { id = "f" .. i, dmg = i } end
        return inst.NS.Retention.StoreBytes(), inst.NS.Retention.Counting()
    end
    local whole = T.load()
    local Stepper = whole.mocks.LibStub("LibKa0s-Stepper-1.0")
    local one = Stepper:New({ name = "parity", step = function() return true end })
    for _, hit in ipairs(grepped("\\b(counter|st):[A-Z][A-Za-z]+", "modules/Retention.lua")) do
        local name = hit:match("([A-Za-z]+)$")
        assertEqual(type(one[name]), "function", "the live stepper has no " .. name)
    end
    -- The Insights pass's own (its library-absent half is in tests/test_insights.lua, in steps).
    for _, hit in ipairs(grepped("\\bself\\.stepper:[A-Z][A-Za-z]+", "modules/Results_Insights.lua")) do
        local name = hit:match("([A-Za-z]+)$")
        assertEqual(type(one[name]), "function", "the live stepper has no " .. name)
    end
    local bytes, counting = ask(whole)
    assertEqual(bytes, nil, "the live load did not count in steps")
    assertTrue(counting, "the live load is not counting")
    whole.NS.Retention.Suspend()
    local bare = T.load({ libFiles = {} })
    bytes, counting = ask(bare)
    assertEqual(type(bytes), "number", "no figure without the stepper")
    assertEqual(bytes, bare.NS.Retention.EstimateBytes(), "the figure is the whole count")
    assertEqual(counting, false, "a count is under way with no stepper")
end)

test("parity: with no Tooltip major every placer attaches the tooltip above its element", function()
    -- members from: grep -rhoE "\bTip\.[A-Z][A-Za-z_]+" modules/Style.lua | sort -u
    -- red under: drop the attachAbove fallback from Style.PlaceBody or Style.PlaceChrome
    local l = pair()
    local Tip = l.mocks.LibStub("LibKa0s-Tooltip-1.0")
    for _, hit in ipairs(grepped("\\bTip\\.[A-Z][A-Za-z_]+", "modules/Style.lua")) do
        local name = hit:match("([A-Za-z_]+)$")
        assertTrue(Tip[name] ~= nil, "the live Tooltip major has no " .. name)
    end
    local inst = T.load({ libFiles = {} })
    local NS, M = inst.NS, inst.mocks
    assertEqual(M.LibStub("LibKa0s-Tooltip-1.0", true), nil, "the major is not absent")
    local tip = M.GameTooltip
    local owner, point
    rawset(tip, "SetOwner", function(_, frame, anchor) owner = { frame, anchor } end)
    rawset(tip, "SetPoint", function(_, ...) point = { ... } end)
    local row = M.CreateFrame("Frame", nil, M.UIParent)
    NS.Style.OwnTip(tip, row)
    assertTrue(owner[1] == row and owner[2] == "ANCHOR_NONE", "owned at ANCHOR_NONE by the element")
    local function above(what)
        assertTrue(point ~= nil, what .. ": the tooltip was never placed")
        assertEqual(point[1], "BOTTOM", what)
        assertTrue(point[2] == row, what .. ": not on its element")
        assertEqual(point[3], "TOP", what)
        assertEqual(point[5], NS.Style.TIP_GAP, what)
        point = nil
    end
    assertEqual(NS.Style.PlaceBody(tip, row), "attached"); above("PlaceBody")
    assertEqual(NS.Style.PlaceChrome(tip, row), "attached"); above("PlaceChrome")
    assertEqual(NS.Style.FollowTip(tip, row), false, "nothing follows without the library")
    -- A title-bar control's own hover, which the live load hands to AttachTitleTip.
    local b = NS.Style.ControlButton(M.UIParent, "close", "x", "Close", function() end)
    row = b
    b:GetScript("OnEnter")(b); above("ControlButton")
end)
