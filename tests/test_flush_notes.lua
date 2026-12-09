-- tests/test_flush_notes.lua — no note on a settings page sits flush on the control under it
-- (LibKa0s#127, LibKa0s-Options-1.0 OptionsWidgets minor 47). A note the page draws with H.TextRow
-- got no gap of its own, so where the next thing was a control the page drew itself (a button pair,
-- an ID list, a checkbox, the Race tab's rows) the text sat on it with 0 px between them. Each note
-- now passes `gapBelow = true`, the schema row gap (O.ROW_VSPACER). The kit's T.flushNotes is the
-- check: it walks every container of the page, tab by tab, and reports a text line whose next sibling
-- is neither text, a heading nor a library spacer.
-- red under: H.TextRow without gapBelow at the nine sites issue-LK-127 lists for this addon.

local T = _G.CT_TEST
local test, assertEqual = T.test, T.assertEqual

--- The page under `subcategory`, built and on screen.
local function shownPage(subcategory, key, opts)
    local inst = T.load(opts)
    inst.mocks.__subcategories[subcategory]:__fire("OnShow")
    local ctx = inst.NS.pageCtx[key]
    ctx.panel:Show()
    return inst, ctx
end

--- Every flush note among the scroll's own children (where the page's notes are drawn; a library
--- widget's insides, such as an ID list's empty line, are the library's), as "text -> next type" lines.
local function flushIn(w, out, allow, isSpacer)
    for _, f in ipairs(T.flushNotes(w, allow, isSpacer)) do
        out[#out + 1] = tostring(f.text) .. " -> " .. tostring(f.next)
    end
    return out
end

-- The ID list's own empty line is the library's (O.IdList draws it and what follows it), not a note
-- this addon draws, so it is left to LibKa0s.
local function libraryLines(NS)
    local L = NS.L
    local out = {}
    for _, key in ipairs({ "No item is hidden.", "No buff is hidden.", "No training dummies of your own yet.",
            "This lane ignores no spells.", "No spell is ignored: every late cast flags its race." }) do
        out[L[key]] = true
    end
    return out
end

--- Select each tab of `page` in turn and gather its flush notes, as "<tab>: text -> next" lines.
local function flushByTab(NS, ctx, page, labels)
    -- This instance's own spacer record: the kit's default reads whichever LibStub it was last handed.
    local out, allow, isSpacer = {}, libraryLines(NS), NS.Helpers.__isSpacer
    assertEqual(type(isSpacer), "function", "the vendored Options records no spacers (OptionsWidgets 47)")
    for _, label in ipairs(labels) do
        NS.Helpers.SelectTab(page, label)
        for _, line in ipairs(flushIn(ctx.scroll, {}, allow, isSpacer)) do out[#out + 1] = label .. ": " .. line end
    end
    return table.concat(out, "\n")
end

local function labelsOf(order, tabs)
    local out = {}
    for i, key in ipairs(order) do out[i] = tabs[key] end
    return out
end

test("flush notes: the History page's notes keep the row gap above the controls under them", function()
    local inst, ctx = shownPage("History", "history")
    local NS = inst.NS
    assertEqual(flushByTab(NS, ctx, "history", labelsOf(NS.HISTORY_TAB_ORDER, NS.HISTORY_TABS)), "")
end)

test("flush notes: the Lanes page's notes keep the row gap, the linked Pet lane's note included", function()
    local inst, ctx = shownPage("Lanes", "lanes")
    local NS = inst.NS
    NS.db.profile.lanes.pet.link = true
    NS.LanesPage.Select("pet")
    assertEqual(flushByTab(NS, ctx, "lanes", labelsOf(NS.LANES_TAB_ORDER, NS.LANES_TABS)), "")
end)

test("flush notes: the Race mode page's notes keep the row gap (Retail)", function()
    if T.NS.Compat.IsForever() then return end
    local inst, ctx = shownPage("Race mode", "race")
    local NS = inst.NS
    assertEqual(flushByTab(NS, ctx, "race", { NS.RACE_TABS.race, NS.RACE_TABS.finish, NS.RACE_TABS.late, NS.RACE_TABS.window }), "")
end)
