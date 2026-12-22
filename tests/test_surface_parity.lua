-- tests/test_surface_parity.lua — every degradation stub carries the surface of what it stands in for
-- (testing-§8, "Stub-surface parity"). Each case reads the addon loaded twice -- whole, and with the
-- LibKa0s file list EMPTY (the deliberately partial list, never a hand-written stub) -- and asserts
-- the members this addon reaches on each adopted module present, with the same type, on both arms.
-- Each case's comment names the grep its member list came from.

local T = _G.CT_TEST
local test, assertEqual, assertTrue = T.test, T.assertEqual, T.assertTrue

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
        "CloseMenu", "CanOpenMenu", "IconText",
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
