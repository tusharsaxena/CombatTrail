-- tests/test_skin_escape.lua — NS.SkinEscape on the library's Skin.Escape (LibKa0s Skin minor 19,
-- LIB-TC-35, re-vendor RV-CombatTrail): with the library the host helper is the facade's S.Escape,
-- `text` wrapped in the token's "|cffrrggbb...|r"; without it core/SkinSetup.lua's stub writes the
-- same bytes. The two call sites (the row menu's Delete, a fight group header's count) pass their
-- text through it instead of building prefix .. text .. "|r" by hand.

local T = _G.CT_TEST
local test, assertEqual, assertTrue = T.test, T.assertEqual, T.assertTrue

local installPaint = dofile(T.root .. "/tests/_kit/mock_paint.lua")

-- `fn` with NS.Skin.Escape replaced by a recorder that forwards to the real one; answers the calls.
local function spyEscape(NS, fn)
    local calls, real = {}, NS.Skin.Escape
    assertTrue(type(real) == "function", "the live facade carries Escape (Skin minor 19)")
    NS.Skin.Escape = function(token, text)
        calls[#calls + 1] = { token = token, text = text }
        return real(token, text)
    end
    local ok, err = pcall(fn)
    NS.Skin.Escape = real
    assert(ok, err)
    return calls
end

test("skin escape: with the library, NS.SkinEscape is the facade's Skin.Escape", function()
    local NS = T.NS
    local out
    local calls = spyEscape(NS, function() out = NS.SkinEscape("text.disabled", "(3)") end)
    assertEqual(#calls, 1, "one Skin.Escape call")
    assertEqual(calls[1].token, "text.disabled")
    assertEqual(calls[1].text, "(3)")
    assertTrue(out:match("^|cff%x%x%x%x%x%x%(3%)|r$") ~= nil, "the wrapped text: " .. tostring(out))
end)

-- The library's rule (Skin.lua, lib.Escape): each channel clamped to [0, 1] and rounded to the byte.
local function byte(v) return math.floor(math.max(0, math.min(1, v)) * 255 + 0.5) end

test("skin escape: the library-absent stub writes the library's wrapped shape", function()
    local bare = T.load({ libFiles = {} }).NS
    assertTrue(bare.Skin.Escape == nil, "the degraded facade has no Escape")
    for _, token in ipairs({ "sem.danger", "text.disabled", "text.accent" }) do
        local r, g, b = bare.Skin.Color(token)
        assertTrue(type(r) == "number", token .. " is in the host fallback")
        local want = ("|cff%02x%02x%02xDelete|r"):format(byte(r), byte(g), byte(b))
        assertEqual(bare.SkinEscape(token, "Delete"), want, token .. " without the library")
    end
end)

test("skin escape: a token the skin leaves alone answers the bare text on both loads", function()
    local bare = T.load({ libFiles = {} }).NS
    for _, NS in ipairs({ T.NS, bare }) do
        assertEqual(NS.SkinEscape("ct.no.such.token", "Delete"), "Delete")
        assertEqual(NS.SkinEscape("ct.no.such.token", 7), "7", "the text through tostring")
    end
end)

test("skin escape: the row menu's Delete is Skin.Escape of sem.danger", function()
    local inst = T.load{ mutate = installPaint }
    local NS = inst.NS
    local me = NS.Identity.Who()
    local ident = { content = "world", targetName = "Angry Boar", targetCreatureID = 1985, difficultyID = 0,
                    isBoss = false }
    local record = {
        schema = 1, id = "esc-1", t = os.time(), duration = 60, status = "final",
        who = { name = me.name, realm = me.realm, client = me.client, class = me.class or "MAGE",
                specID = me.specID, specName = me.specName, ilvl = 640.5 },
        identity = ident, boardKey = NS.Identity.BoardKey(ident),
        damage = { merged = 60000, player = 60000 }, dps = 1000,
    }
    assertTrue(NS.Recorder.Save(record), "saved")
    local labels = {}
    local saved = NS.OpenMenu
    NS.OpenMenu = function(_, fill)
        local root = {}
        function root.CreateTitle() end
        function root.CreateButton(_, text)
            labels[#labels + 1] = text
            local item = {}
            function item.SetEnabled() end
            function item.CreateButton() return { SetEnabled = function() end } end
            return item
        end
        fill(root)
    end
    local calls = spyEscape(NS, function() NS.Results.RowMenu(NS.Recorder.Get("esc-1")) end)
    NS.OpenMenu = saved
    local hit
    for _, c in ipairs(calls) do if c.token == "sem.danger" then hit = c end end
    assertTrue(hit ~= nil, "the menu asked Skin.Escape for sem.danger")
    assertEqual(hit.text, "Delete")
    assertEqual(labels[#labels], NS.Skin.Escape("sem.danger", "Delete"), "the Delete item's label")
end)

test("skin escape: a fight group header's count is Skin.Escape of text.disabled", function()
    local inst = T.load{ mutate = installPaint }
    local NS = inst.NS
    local me = NS.Identity.Who()
    local ident = { content = "world", targetName = "Angry Boar", targetCreatureID = 1985, difficultyID = 0,
                    isBoss = false }
    assertTrue(NS.Recorder.Save({
        schema = 1, id = "esc-2", t = os.time(), duration = 60, status = "final",
        who = { name = me.name, realm = me.realm, client = me.client, class = me.class or "MAGE",
                specID = me.specID, specName = me.specName, ilvl = 640.5 },
        identity = ident, boardKey = NS.Identity.BoardKey(ident),
        damage = { merged = 60000, player = 60000 }, dps = 1000,
    }), "saved")
    local header
    local calls = spyEscape(NS, function()
        NS.Results.Show()
        for _, row in ipairs(NS.Results.__ui().list.list:Visible()) do
            if row.group then header = row; break end
        end
    end)
    assertTrue(header ~= nil, "the shipped view draws a group header")
    local hit
    for _, c in ipairs(calls) do if c.token == "text.disabled" then hit = c end end
    assertTrue(hit ~= nil, "the header asked Skin.Escape for text.disabled")
    assertEqual(hit.text, "(1)")
    local text = header.groupLabel:GetText()
    local tail = NS.Skin.Escape("text.disabled", "(1)")
    assertEqual(text:sub(-#tail), tail, "the label ends in the wrapped count: " .. text)
end)
