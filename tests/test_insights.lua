-- tests/test_insights.lua — the Results window's Insights tab (modules/Results_Insights.lua, Race mode
-- plan Task D2, spec §7; CT issue #2), ported from DPS Race @f8078c7 (tests/test_insights.lua's tab
-- half and its host cases) onto Combat Trail's fight records: the tab strip and `/ct results insights`,
-- the faceted filter bar with its counts, the cards (the Clean races card under Races and All only,
-- ruling X12), the general sections over every fight and the race-only ones under the Races filter,
-- the board tabs, Recent New Bests opening its fight, Late Casts' right-click, the empty state,
-- Save / Clear / Reset at `results.insights`, the sample history, a resize, the bar's fit, a load with
-- no library, and the chart host (core/ChartsSetup.lua). The library's own chart primitives are
-- LibKa0s's suite's (LibKa0s-Charts-1.0), not re-pinned here. Runs under both kit profiles: on WoW
-- Forever there is no Races filter, no race check and no race-only section.

local T = _G.CT_TEST
local test, assertEqual, assertTrue, assertFalse, assertNil =
    T.test, T.assertEqual, T.assertTrue, T.assertFalse, T.assertNil
local F = dofile(T.root .. "/tests/insights_fixture.lua")(T)
local installPaint = dofile(T.root .. "/tests/_kit/mock_paint.lua")

local function forever() return T.NS.Compat.IsForever() end

--- A fresh instance with `list` stored (the fixture's history by default) and, unless `opts.closed`,
--- the Results window open on Insights.
local function tab(list, opts)
    opts = opts or {}
    local inst = T.load{ libFiles = opts.libFiles, mutate = function(m) installPaint(m) end }
    local NS, M = inst.NS, inst.mocks
    F.store(NS, list or F.history(NS))
    if opts.closed then return NS, M end
    assertTrue(NS.Results.ShowTab("insights"))
    local ui = NS.Results.__ui()
    assertTrue(ui.insights ~= nil, "the tab was built")
    return NS, M, ui, ui.insights
end

local function active(pane, name)
    return pane.ctx:Pool(name).active
end

local function sameRgb(NS, M, fs, token)
    local got = M.__paint(fs).textColor or {}
    local r, g, b = NS.Style.Rgb(token)
    return math.abs((got[1] or -1) - r) < 1e-6 and math.abs((got[2] or -1) - g) < 1e-6 and math.abs((got[3] or -1) - b) < 1e-6
end

local function fireClick(row, button)
    row:GetScript("OnMouseUp")(row, button)
end

-- The skin's dividers placed on the scrolled content itself: only the board tabs drew one there.
local function contentLines(M, pane)
    local n = 0
    for target, rec in pairs(M.LibStub("LibKa0s-Skin-1.0").painted) do
        if rec.owner == "CombatTrail" and rec.calls.Divider then
            local _, rel = target:GetPoint(1)
            if rel == pane.content then n = n + 1 end
        end
    end
    return n
end

-- ── the tab ─────────────────────────────────────────────────────────────────────────────────────

test("insights tab: built on its first show, its label lit while it shows; /ct results insights opens it", function()
    local NS, M = tab(nil, { closed = true })
    NS.Results.Show()
    local ui = NS.Results.__ui()
    assertEqual(NS.Results.Tab(), "fights", "the window opens on Fights")
    assertNil(ui.insights, "not built before it is shown")
    NS.Results.OnVerb("insights")
    assertEqual(NS.Results.Tab(), "insights")
    assertTrue(ui.insights ~= nil and ui.insights.frame:IsShown())
    assertFalse(ui.list.frame:IsShown(), "the list stands aside")
    assertFalse(ui.detail.frame:IsShown())
    assertTrue(sameRgb(NS, M, ui.tabs.insights.label, "tab.onText"), "the shown tab in tab.onText")
    assertTrue(sameRgb(NS, M, ui.tabs.fights.label, "tab.text"), "the other in tab.text")
    assertTrue(ui.tabs.insights.underline:IsShown())
    assertFalse(ui.tabs.fights.underline:IsShown())
    -- A fight opened from anywhere goes back to the Fights tab.
    NS.Results.ShowFight("f1")
    assertEqual(NS.Results.Tab(), "fights")
    assertFalse(ui.insights.frame:IsShown())
    assertEqual(NS.Results.Selected(), "f1")
    ui.tabs.insights:__fire("OnClick")
    assertEqual(NS.Results.Tab(), "insights", "the tab button switches")
    assertEqual(NS.Results.Diagnose().tab, "insights")
end)

test("insights tab: the dropdowns list the stored fights with their counts, led by All", function()
    local NS, _, ui, pane = tab()
    local n = forever() and 7 or 6
    local dd = pane.dropdowns
    assertEqual(F.labels(dd.character._options), ("All characters (%d)|Mockember (2)|Mockflame (%d)"):format(n, n - 2))
    assertEqual(dd.character.text:GetText(), "All characters (2)", "closed, it names its choices")
    assertEqual(dd.days.text:GetText(), "All time")
    assertEqual(dd.character._value, "all", "no Current head: the cross-character view")
    assertEqual(pane:Count(), n)
    assertEqual(ui.footLeft:GetText():match("^(.-) \194\183"), ("%d fights"):format(n), "the footer counts them")
    assertEqual(dd.kind ~= nil, not forever(), "Fights / Races / All on Retail only")
    assertEqual(pane.checks.cleanOnly ~= nil, not forever(), "Clean only on Retail only")
    assertTrue(NS.ResultsInsights ~= nil)
end)

test("insights tab: a filter redraws the cards and narrows the other dropdowns", function()
    local _, _, ui, pane = tab()
    local n = forever() and 7 or 6
    assertEqual(pane.cards.count.value:GetText(), tostring(n))
    assertTrue(pane:SetFilter("spec", 267))
    assertEqual(pane:Count(), 2)
    assertEqual(pane.cards.count.value:GetText(), "2", "the card redrawn")
    assertEqual(ui.footLeft:GetText():match("^(.-) \194\183"), "2 fights", "the footer follows the filter")
    assertEqual(pane.dropdowns.spec.text:GetText(), "Destruction", "a pick by its name alone")
    assertEqual(F.labels(pane.dropdowns.character._options), "All characters (2)|Mockember (2)",
        "the other dropdowns list what this filter leaves")
    assertFalse(pane:SetFilter("group", "none"), "not an Insights filter")
end)

test("insights tab: the cards state their figures, each hover naming its value", function()
    local NS, _, _, pane = tab()
    local c = pane.cards
    local caption = forever() and "Fights" or "Fights and races"
    assertEqual(c.count.label:GetText(), caption)
    assertEqual(c.count.frame._tip[1], caption)
    assertEqual(c.time.value:GetText(), forever() and "13m 41s" or "13m 00s", "fights' lengths and the time raced")
    assertEqual(c.time.label:GetText(), "Time in combat")
    assertEqual(c.newBests.value:GetText(), "2")
    assertEqual(c.chars.value:GetText(), "2")
    assertEqual(c.specs.value:GetText(), "2")
    assertEqual(c.activeDays.value:GetText(), forever() and "4" or "3")
    assertEqual(c.avg.value:GetText(), "96.2%", "each fight's share of its own board's best, averaged")
    local fire = NS.ResultsTable.SpecInfo(63, "Fire")
    assertEqual(c.best.label:GetText(), "Best DPS \194\183 " .. fire .. " \194\183 Cleave \194\183 3:00",
        "the race's board names the peak")
    assertEqual(c.best.value:GetText(), NS.Format.Number(1600), "a race's race DPS")
    -- One board alone: the raw average.
    pane:SetFilter("content", "raid")
    assertEqual(c.avg.label:GetText(), "Avg DPS")
    assertEqual(c.avg.value:GetText(), NS.Format.Number(1100))
end)

test("insights tab: CardGrid packs four a row, and every short row is shared out, none half empty", function()
    local NS = tab(nil, { closed = true })
    local I = NS.ResultsInsights
    local function rowSpans(defs)
        local cells, rows = I.CardGrid(defs, 4)
        local used = {}
        for _, c in ipairs(cells) do used[c.row + 1] = (used[c.row + 1] or 0) + c.span end
        for r = 1, rows do used[r] = tostring(used[r]) end
        return table.concat(used, ","), cells, rows
    end
    -- Every view's cards: ten under All and Races (Retail), nine without the Clean races card (under
    -- Fights, and always on WoW Forever). No row stands with a column empty.
    for _, kind in ipairs({ "all", "races", "fights" }) do
        local defs = I.Cards({ kind = kind })
        assertEqual(rowSpans(defs), "4,4,4", ("%s: %d cards fill three rows"):format(kind, #defs))
    end
    -- Seven units: the last row's three cards share four columns.
    local _, cells, rows = rowSpans({ {}, {}, {}, {}, {}, { wide = true } })
    assertEqual(rows, 2)
    assertEqual(cells[5].span, 4 / 3)
    assertEqual(cells[6].col, 4 / 3)
    assertEqual(cells[6].span, 8 / 3)
    -- A wide card that does not fit moves down whole, and the row it leaves is shared out.
    local spans
    spans, cells = rowSpans({ {}, {}, {}, { wide = true } })
    assertEqual(spans, "4,4")
    assertEqual(cells[4].row, 1)
    assertEqual(cells[3].col + cells[3].span, 4, "the row above ends at the edge")
    assertEqual(#I.CardGrid({}, 4), 0)
end)

test("insights tab: above 60 fights the progression is one column a day, a day keyed with its year", function()
    local inst = T.load()
    local list = {}
    for n = 1, 61 do
        local year = n <= 31 and 2025 or 2026
        list[n] = F.fight(inst.NS, { id = "p" .. n, t = os.time({ year = year, month = 10, day = 25, hour = 12, min = n }) })
    end
    local _, _, _, pane = tab(list)
    local cols = active(pane, "progression")
    assertEqual(#cols, 2, "one column for 25 Oct 2025 and one for 25 Oct 2026")
    assertEqual(cols[1]._tip[2], "31 fights")
    assertEqual(cols[2]._tip[2], "30 fights")
    assertTrue(cols[1]._tip[1]:find("2025", 1, true) ~= nil, "the hover names the year")
end)

test("insights tab: Consistency on a board tab is a worst-to-best range per spec, the average marked", function()
    local inst = T.load()
    local list = {}
    for n, v in ipairs({ 1500, 1600, 1400 }) do
        list[n] = F.fight(inst.NS, { id = "c" .. n, dps = v, t = F.NOW - n * F.HOUR })
    end
    local NS, _, _, pane = tab(list)
    assertFalse(pane.headers.consistency:IsShown(), "Overall: DPS compares only within a board")
    pane:SelectBoard("fight:e:1111:15")
    assertTrue(pane.headers.consistency:IsShown())
    local rows = active(pane, "consistency")
    assertEqual(#rows, 1)
    assertEqual(rows[1].label:GetText(), NS.ResultsTable.SpecInfo(63, "Fire"))
    assertTrue(rows[1].mark:IsShown(), "the average's mark")
    assertEqual(rows[1].value:GetText(), NS.Format.Pct((1500 / 1600 + 1 + 1400 / 1600) / 3 * 100),
        "the average fight's share of the best")
    local tip = rows[1]._tip
    assertEqual(tip[2], "Best " .. NS.Format.Number(1600) .. " DPS")
    assertEqual(tip[4], "Worst " .. NS.Format.Number(1400) .. " DPS")
    assertEqual(tip[#tip], "3 fights")
end)

test("insights tab: the wheel scrolls the content, clamped to it", function()
    local _, _, _, pane = tab()
    pane:Layout(902, 300)
    assertTrue(pane.contentH > pane.viewH, "the sections run past a short window")
    pane:Scroll(-1)
    assertEqual(pane.scroll, 40)
    pane:Scroll(1000)
    assertEqual(pane.scroll, 0)
    pane:Scroll(-1000)
    assertEqual(pane.scroll, pane.contentH - pane.viewH)
end)

test("insights: the Clean races card counts races only, under Races and All, never under Fights", function()
    local _, _, _, pane = tab()
    local clean = pane.cards.clean
    if forever() then
        assertFalse(clean.frame:IsShown(), "no race check on WoW Forever")
        return
    end
    assertTrue(clean.frame:IsShown(), "under All")
    assertEqual(clean.value:GetText(), "66.7%", "the late Incinerate flags one race of three")
    assertEqual(clean.frame._tip[2], "2 of 3 races carry no flag.")
    pane:SetFilter("kind", "races")
    assertTrue(clean.frame:IsShown(), "under Races")
    assertEqual(pane.cards.count.label:GetText(), "Races")
    assertEqual(pane.cards.time.label:GetText(), "Time raced")
    pane:SetFilter("kind", "fights")
    assertFalse(clean.frame:IsShown(), "under Fights: a fight carries no flag")
    assertEqual(pane.cards.count.label:GetText(), "Fights")
end)

test("insights: the race-only sections show under the Races filter only", function()
    local _, _, _, pane = tab()
    local H, P = pane.headers, pane.panels
    assertTrue(H.progression:IsShown(), "DPS Progression runs on all fights")
    assertTrue(H.chars:IsShown(), "and By Character")
    assertTrue(H.charSplit:IsShown())
    assertEqual(H.charSplit:GetText(), "By Character \195\151 Content")
    assertTrue(H.boards:IsShown())
    assertEqual(H.boards:GetText(), "By Board")
    assertTrue(P.bests:IsShown(), "and Recent New Bests")
    for _, key in ipairs({ "charLength", "perDay", "tail" }) do
        assertFalse(H[key]:IsShown(), key .. " is race-only")
    end
    assertFalse(P.late:IsShown(), "Late Casts is race-only")
    if forever() then
        assertFalse(pane:SetFilter("length", 60) and pane.dropdowns.length ~= nil, "no race filter on WoW Forever")
        return
    end
    pane:SetFilter("kind", "races")
    for _, key in ipairs({ "charLength", "perDay", "tail" }) do
        assertTrue(H[key]:IsShown(), key .. " under Races")
    end
    assertTrue(P.late:IsShown())
    assertEqual(H.boards:GetText(), "By Target \195\151 Length")
    assertEqual(H.charSplit:GetText(), "Races By Character \195\151 Target")
    assertTrue(pane.dropdowns.length:IsShown(), "the race length under Races")
    pane:SetFilter("kind", "all")
    assertFalse(H.tail:IsShown())
    assertFalse(pane.dropdowns.length:IsShown(), "and hidden outside it")
end)

-- CT-169 (LibKa0s#169): the heatmap is a general section, on both clients and under every kind filter,
-- and it reads every fight the filters pass, never the board tab's own.
-- red under: no section, one marked `races`, or one handed the stats the board tab scopes.
test("insights tab: When You Fight maps the week by hour under every filter, whatever the board tab", function()
    local _, _, _, pane = tab()
    local H = pane.headers
    local function total()
        local n = 0
        for _, cell in ipairs(active(pane, "heat")) do n = n + tonumber(cell._tip[2]:match("^%d+")) end
        return n
    end
    assertTrue(H.heat:IsShown())
    assertEqual(H.heat:GetText(), "When You Fight")
    local _, _, _, _, y = H.heat:GetPoint(1)
    local _, _, _, _, split = H.charSplit:GetPoint(1)
    assertTrue(y < split, "under By Character x Content")
    assertEqual(#active(pane, "heat"), 168)
    assertEqual(#active(pane, "heatLegend"), 9)
    assertEqual(#active(pane, "heatLabels"), 7 + 4 + 2, "the days, four hours and the legend's two words")
    assertEqual(total(), pane:Count(), "each fight once")
    local n = pane:Count()
    local tabs = active(pane, "boardTabs")
    tabs[2]:GetScript("OnClick")(tabs[2])
    assertEqual(total(), n, "a board tab changes no count")
    if not forever() then
        for _, kind in ipairs({ "fights", "races", "all" }) do
            pane:SetFilter("kind", kind)
            assertTrue(H.heat:IsShown(), "under " .. kind)
            assertEqual(total(), pane:Count(), kind)
        end
    end
    pane:SetFilter("character", F.charKey(_G.CT_TEST.NS, "ember"))
    assertEqual(total(), pane:Count(), "the map follows the filters")
    assertTrue(total() < n)
end)

test("insights tab: When You Fight names its days, hours and counts, a race a fight too", function()
    local thu = os.time({ year = 2026, month = 11, day = 5, hour = 14, min = 30, sec = 0 })
    local _, _, _, pane = tab()
    local NS = T.NS
    pane.stats = NS.InsightsData.Compute({ F.fight(NS, { t = thu }), F.race(NS, { t = thu }),
        F.fight(NS, { t = thu - 2 * 3600 }) })
    pane:LayoutCharts(0, 900, 8)
    local cells = active(pane, "heat")
    local function tip(row, hour) return table.concat(cells[(row - 1) * 24 + hour + 1]._tip, " | ") end
    assertEqual(tip(4, 14), "Thursday 14:00 | 2 fights", "never a race")
    assertEqual(tip(4, 12), "Thursday 12:00 | 1 fight")
    assertEqual(tip(1, 0), "Monday 00:00 | 0 fights")
    local words, hover = {}, {}
    for _, f in ipairs(active(pane, "heatLabels")) do
        local text = f.text:GetText()
        words[#words + 1] = text
        hover[text] = type(f._tip) == "function" and f._tip(f._at) or f._tip
    end
    assertEqual(table.concat(words, ","), "Fewer,More,Mon,Tue,Wed,Thu,Fri,Sat,Sun,00,06,12,18")
    assertEqual(table.concat(hover.Thu, " | "), "Thursday | 3 fights")
    assertEqual(table.concat(hover["12"], " | "), "12:00 | 1 fight")
    assertEqual(table.concat(hover.Fewer, " | "), "Fights in an hour | The busiest hour has 2. An empty hour has no color.")
end)

test("insights tab: no line is drawn under the board tabs", function()
    local _, M, _, pane = tab()
    local tabs = active(pane, "boardTabs")
    assertTrue(#tabs > 1, "the board tabs show")
    assertEqual(contentLines(M, pane), 0, "a line under the board tabs")
    tabs[2]:GetScript("OnClick")(tabs[2])
    assertEqual(contentLines(M, pane), 0, "a line under them with a board picked")
end)

test("insights tab: a tab per board, Overall first, the sections under it read the tab picked", function()
    local NS, _, _, pane = tab()
    local tabs = active(pane, "boardTabs")
    assertEqual(#tabs, 5, "Overall, then one per board")
    assertEqual(tabs[1].label:GetText(), "Overall")
    assertEqual(tabs[2].label:GetText(), "Cleave \194\183 3:00", "the races first, in the catalog's order")
    assertEqual(tabs[3].label:GetText(), "Boss-level \194\183 1:00")
    assertEqual(tabs[4].label:GetText(), "Grobbulus \194\183 Heroic", "then the fight boards by name")
    assertEqual(pane.boardKey, NS.InsightsData.OVERALL)
    assertTrue(tabs[1].underline:IsShown())
    assertEqual(#active(pane, "specs"), 0, "Overall: DPS compares only within a board")
    tabs[2]:GetScript("OnClick")(tabs[2])
    assertEqual(pane.boardKey, "race:cleave|180")
    local specs = active(pane, "specs")
    assertEqual(#specs, 1)
    assertEqual(specs[1].label:GetText(), NS.ResultsTable.SpecInfo(63, "Fire"))
    assertEqual(#active(pane, "chars"), 1, "the sections under the tabs read the tab picked")
    assertEqual(#active(pane, "bests"), 1, "its one new best")
    assertTrue(active(pane, "boardTabs")[2].underline:IsShown(), "the pick redrawn")
    -- Kept for the session in a new tab, nothing saved.
    local again = NS.ResultsInsights.Build(NS.Results.__ui().body, {})
    again:Refresh()
    again:Layout(900, 500)
    assertEqual(again.boardKey, "race:cleave|180")
    -- Back to Overall once the filters leave it out.
    pane:SetFilter("character", F.charKey(NS, "ember"))
    assertEqual(pane.boardKey, NS.InsightsData.OVERALL)
end)

test("insights tab: a Recent New Bests row opens its fight on the Fights tab; a right-click its row menu", function()
    local NS, _, _, pane = tab()
    local rows = active(pane, "bests")
    assertEqual(#rows, 2)
    assertTrue(rows[1].name:GetText():find("Cleave", 1, true) ~= nil, "the newest first: r2")
    local menued
    NS.Results.RowMenu = function(record) menued = record.id end
    fireClick(rows[1], "RightButton")
    assertEqual(menued, "r2")
    assertEqual(NS.Results.Tab(), "insights", "a right-click stays")
    fireClick(rows[1], "LeftButton")
    assertEqual(NS.Results.Tab(), "fights")
    assertEqual(NS.Results.Selected(), "r2")
end)

test("insights tab: Late Casts lists the counted spells, then the ignored ones dimmed; a right-click ignores", function()
    local NS, _, _, pane = tab()
    if forever() then return end
    pane:SetFilter("kind", "races")
    local rows = active(pane, "late")
    assertEqual(#rows, 2)
    assertEqual(rows[1].name:GetText(), NS.HudBreakdown.SpellName(29722))
    assertEqual(rows[2].name:GetText(), NS.HudBreakdown.SpellName(5384) .. " (ignored)")
    local asked
    NS.LateIgnore.Menu = function(x) asked = x.flags.lateCasts[1].spellID end
    fireClick(rows[1], "LeftButton")
    assertNil(asked, "a left click does nothing")
    fireClick(rows[1], "RightButton")
    assertEqual(asked, 29722, "the ignore list's own menu, over that one cast")
end)

test("insights tab: Late Casts keeps room for the ignored spells when the counted ones pass ten", function()
    if forever() then return end
    local inst = T.load()
    local casts = {}
    for n = 1, 12 do casts[n] = { t = 1.5, spellID = 100000 + n } end
    casts[13] = { t = 2, spellID = 5384 }
    local NS, _, _, pane = tab({ F.race(inst.NS, { id = "x", flags = { lateCasts = casts } }) })
    pane:SetFilter("kind", "races")
    local rows = active(pane, "late")
    assertEqual(#rows, 10, "the panel's ten rows")
    assertTrue(rows[10].name:GetText():find("(ignored)", 1, true) ~= nil, "the ignored row kept")
    local asked
    NS.LateIgnore.Menu = function(x) asked = x.flags.lateCasts[1].spellID end
    fireClick(rows[10], "RightButton")
    assertEqual(asked, 5384, "so it can be stopped ignoring from Insights")
end)

test("insights tab: with no fight the empty state shows, and every card and section hides", function()
    local _, _, _, pane = tab({})
    assertTrue(pane.empty:IsShown())
    assertEqual(pane.empty:GetText(), "No fights match these filters.")
    for key, card in pairs(pane.cards) do assertFalse(card.frame:IsShown(), key) end
    for key, h in pairs(pane.headers) do assertFalse(h:IsShown(), key) end
    assertEqual(#active(pane, "heat"), 0, "no map with no fight")
    assertEqual(pane:Count(), 0)
end)

test("insights tab: Save, Clear and Reset keep the view at results.insights", function()
    local NS, _, _, pane = tab()
    local p = NS.db.profile
    pane:SetFilter("spec", 63)
    assertTrue(pane:SaveView())
    assertEqual(p.results.insights.spec, 63, "saved")
    pane:SetFilter("spec", 267)
    pane:ClearView()
    assertEqual(pane.filters.spec, 63, "Clear: back to the saved view")
    assertEqual(p.results.insights.spec, 63, "which stays saved")
    assertTrue(pane:ResetView())
    assertEqual(pane.filters.spec, "all", "Reset: the stock view")
    assertNil(p.results.insights, "the saved view gone")
    assertEqual(NS.ResultsInsights.SavedView().spec, "all", "the shipped one answers")
    -- A fallback never writes the saved view.
    pane:SetFilter("character", F.charKey(NS, "ember"))
    pane:SetFilter("spec", 63)
    assertNil(p.results.insights)
end)

test("insights tab: the sample history fills the tab; Save refuses, and the player's view comes back", function()
    local NS, _, _, pane = tab()
    pane:SetFilter("spec", 267)
    NS.ResultsSource.Use({ fights = { F.fight(NS, { id = "sample", dps = 2000 }) } })
    assertEqual(pane:Count(), 1, "the sample's one fight")
    assertEqual(pane.filters.spec, "all", "the samples open on the stock view")
    assertFalse(pane:SaveView(), "Save refuses over the samples")
    assertFalse(pane:ResetView())
    NS.ResultsSource.Restore()
    assertEqual(pane.filters.spec, 267, "the player's view back")
    assertEqual(pane:Count(), 2)
end)

test("insights tab: Resize re-plans the bar and the scroll frame and rebinds nothing", function()
    local NS, _, _, pane = tab()
    local released = 0
    local release = pane.ctx.ReleaseAll
    pane.ctx.ReleaseAll = function(...) released = released + 1; return release(...) end
    local ui = NS.Results.__ui()
    ui.frame:SetSize(1400, 700)
    pane:Resize(1400, 600)
    assertEqual(released, 0, "nothing redrawn while the grip is held")
    assertEqual(pane.width, 1400)
    pane:Layout(1400, 600)
    assertEqual(released, 1, "the release's layout redraws")
end)

test("insights tab: the bar fits the window's least width, and takes one row in the expanded view", function()
    local NS = tab(nil, { closed = true })
    local I, R = NS.ResultsInsights, NS.Results
    local narrow = R.MinWidth("collapsed") - 2
    for _, kind in ipairs({ "all", "races", "fights" }) do
        local plan = I.BarPlan(narrow, { kind = kind })
        assertTrue(plan.right <= narrow, ("%s: the bar ends at %d of %d"):format(kind, plan.right, narrow))
        local last = 0
        for _, item in ipairs(plan.row2) do last = math.max(last, item.x + item.w) end
        assertTrue(last <= plan.buttons.save - 52, kind .. ": the second group ends before Save")
    end
    assertTrue(I.BarPlan(R.MinWidth("expanded") - 2, { kind = "races" }).oneRow, "the expanded window: one row")
    assertEqual(#I.BarPlan(narrow, { kind = "races" }).row2, forever() and 0 or 4,
        "under Races: the race length, the dummy kind and the two checks (Retail)")
end)

test("insights tab: a load with no library keeps the tab and says why there are no charts", function()
    local NS = tab(nil, { libFiles = {}, closed = true })
    NS.Results.ShowTab("insights")
    local ui = NS.Results.__ui()
    assertTrue(ui ~= nil, "the window builds without the library")
    local pane = ui.insights
    assertTrue(pane ~= nil)
    assertNil(pane.ctx, "no chart context")
    assertTrue(pane.empty:IsShown())
    assertTrue(pane.empty:GetText():find("charts are unavailable", 1, true) ~= nil)
    assertTrue(next(pane.dropdowns) == nil, "no dropdown without the widget library")
    assertEqual(pane:Count(), forever() and 7 or 6, "the filters and the count still work")
end)

test("insights charts: the host pools through NS.Pool and draws in the window's look", function()
    local NS, M = tab(nil, { closed = true })
    local host = NS.ChartsHost()
    local Style, Tbl = NS.Style, NS.ResultsTable
    assertEqual(host.pool, NS.Pool)
    assertEqual(host.fonts.label, Style.FONT.TEXT)
    assertEqual(host.fonts.figure, Style.FONT.FIGURE)
    assertEqual(host.fonts.heading, Style.FONT.CHART)
    assertEqual(host.colors.heading, Tbl.COLORS.gold)
    assertEqual(host.colors.body, Tbl.COLORS.text)
    assertEqual(host.colors.track, Style.Tok("chart.track"))
    assertEqual(host.colors.rule, Style.Tok("section.rule"))
    assertEqual(host.colors.bar, Style.Tok("ct.chart.bar"))
    assertEqual(host.palette(), NS.Skin.Token("chart.series"), "the skin's palette, read when a chart draws")
    assertEqual(host.fill, Style.Fill)
    assertTrue(host.panel(M.UIParent) ~= nil, "the window's flat panel")
end)

-- SD-SK-CT.1 (the skin-defaults audit, LibKa0s#97): the Insights bars of data drew flat through `fill`.
test("insights charts: every bar of data draws the skin's bar texture, under this addon's skin", function()
    local NS, M = tab(nil, { closed = true })
    local host = NS.ChartsHost()
    assertEqual(host.owner, "CombatTrail", "the context is this addon's skin owner's")
    assertTrue(type(host.barFill) == "function", "the bar seam is the host's")
    local seen = {}
    local barTexture = NS.Skin.BarTexture
    NS.Skin.BarTexture = function(tex, ...) seen[#seen + 1] = tex; return barTexture(tex, ...) end
    local tex = M.UIParent:CreateTexture()
    local ok, err = pcall(host.barFill, tex, NS.Style.Tok("ct.chart.bar"), 0.95)
    NS.Skin.BarTexture = barTexture
    if not ok then error(err, 0) end
    assertEqual(seen[1], tex, "a bar of data is drawn through the skin's bar texture (Style.Bar)")
end)

test("insights charts: the damage tail after the buzzer draws in the chart's bar color, not a best's blue", function()
    if forever() then return end
    local NS, _, _, pane = tab()
    pane:SetFilter("kind", "races")
    local rows = active(pane, "tail")
    assertTrue(#rows > 0, "the tail has rows under Races")
    local want = NS.Style.Tok("ct.chart.bar")
    local got = { rows[1].fill:GetVertexColor() }
    assertTrue(math.abs((got[1] or -1) - want[1]) < 1e-6 and math.abs((got[2] or -1) - want[2]) < 1e-6
        and math.abs((got[3] or -1) - want[3]) < 1e-6, "ct.chart.bar, the context's bar color")
end)

-- PL-R-CombatTrail F7 (the 2026-12-19 perf audit's rows 7 and 8): the tab's stats are kept until the
-- source's change sequence or the filters move, its layout until those, the board tab or the size
-- move, and a hidden tab never redraws for a view applied under it.
-- red under: Refresh re-reading the source and recomputing on every render, and Layout redrawing.
test("insights tab: a switch back with nothing moved computes and lays out nothing", function()
    local NS, M, _, pane = tab()
    -- The clock pinned: the key holds the minute (Fights.Now), and a real minute turning mid-test moves it.
    local t0 = os.time()
    M.time = function(d) if d then return os.time(d) end return t0 end
    pane:Redraw()
    local computes, draws = 0, 0
    local D = NS.InsightsData
    local realCompute, realDraw = D.Compute, pane.draw
    D.Compute = function(...) computes = computes + 1; return realCompute(...) end
    pane.draw = function(...) draws = draws + 1; return realDraw(...) end
    NS.Results.ShowTab("fights")
    NS.Results.ShowTab("insights")
    assertEqual(computes, 0, "the kept stats")
    assertEqual(draws, 0, "the kept layout")
    NS.Results.Hide()
    NS.Results.Show()
    assertEqual(computes + draws, 0, "a re-open too")
    pane:SetFilter("days", 30)
    assertEqual(computes, 1, "a filter change computes once")
    assertEqual(draws, 1, "and lays out once")
    NS.Results.ShowTab("fights")
    pane:ApplyView(nil)
    assertEqual(computes, 1, "a view applied under a hidden tab computes nothing")
    NS.Results.ShowTab("insights")
    assertEqual(computes, 2, "its next show does")
    NS.ResultsSource.Bump()
    NS.Results.ShowTab("fights")
    NS.Results.ShowTab("insights")
    assertEqual(computes, 3, "a moved change sequence computes again")
    D.Compute, pane.draw = realCompute, realDraw
end)

-- ── in steps (CT-25, performance-§13) ───────────────────────────────────────────────────────────
-- From Insights.STEP_FROM fights on, a filter change works its figures out a few milliseconds a frame:
-- the controls show the pick at once, the last figures stay under the loading sign, and the new ones
-- are drawn once, when they are all there. The cases bring both limits down to the fixture's history.

local function stepped(NS)
    NS.ResultsInsights.STEP_FROM = 1
    NS.InsightsData.BREATHS_PER_STEP = 5
end

--- Run the pass under way out; answers the frames it took.
local function settle(M, pane)
    local n = 0
    while pane:Counting() do
        n = n + 1
        assertTrue(n < 500, "the pass never ends")
        M.__fireTimers()
    end
    return n
end

local function loading(pane) return pane.loading ~= nil and pane.loading:IsShown() end

-- red under: Insights.STEP_FROM = math.huge (the whole pass in the click's frame, as it was).
test("insights in steps: a filter shows at once, the last figures stay under the loading sign", function()
    local NS, M, ui, pane = tab()
    stepped(NS)
    local n = forever() and 7 or 6
    local draws = 0
    local draw = pane.draw
    pane.draw = function(...) draws = draws + 1; return draw(...) end
    assertTrue(pane:SetFilter("spec", 267))
    assertTrue(pane:Counting(), "a pass is under way")
    assertEqual(pane.dropdowns.spec.text:GetText(), "Destruction", "the pick, at once")
    assertTrue(loading(pane), "the loading sign")
    assertTrue(pane.scrollFrame:GetAlpha() < 1, "over dimmed figures")
    assertEqual(pane.cards.count.value:GetText(), tostring(n), "the last figures stay")
    assertEqual(ui.footLeft:GetText():match("^(.-) \194\183"), ("%d fights"):format(n), "and the footer with them")
    assertTrue(settle(M, pane) > 3, "several frames")
    assertEqual(draws, 1, "drawn once")
    assertFalse(loading(pane), "the sign gone")
    assertEqual(pane.scrollFrame:GetAlpha(), 1)
    assertEqual(pane.cards.count.value:GetText(), "2")
    assertEqual(pane:Count(), 2)
    assertEqual(ui.footLeft:GetText():match("^(.-) \194\183"), "2 fights")
    assertEqual(F.labels(pane.dropdowns.character._options), "All characters (2)|Mockember (2)")
    NS.Results.ShowTab("fights"); NS.Results.ShowTab("insights")
    assertFalse(pane:Counting(), "a switch back with nothing moved owes no pass")
end)

test("insights in steps: the first show waits under the sign, never the empty state", function()
    local NS, M = tab(nil, { closed = true })
    stepped(NS)
    NS.Results.ShowTab("insights")
    local pane = NS.Results.__ui().insights
    assertTrue(pane:Counting() and loading(pane))
    assertFalse(pane.empty:IsShown(), "no fight matches is not known yet")
    assertFalse(pane.cards.count.frame:IsShown())
    settle(M, pane)
    assertTrue(pane.cards.count.frame:IsShown())
    assertEqual(pane:Count(), forever() and 7 or 6)
end)

test("insights in steps: a second filter and a saved fight each start the pass again, one result drawn", function()
    local NS, M, _, pane = tab()
    stepped(NS)
    pane:SetFilter("spec", 267)
    M.__fireTimers()
    pane:SetFilter("spec", 63)
    pane:SetFilter("content", "raid")
    assertEqual(pane.dropdowns.spec.text:GetText(), (NS.ResultsTable.SpecInfo(63, "Fire")))
    M.__fireTimers()
    local more = F.fight(NS, { id = "late", dps = 1300, t = F.NOW })
    assertTrue(NS.Recorder.Save(more))
    M.LibStub("AceEvent-3.0"):SendMessage(NS.MSG.FIGHT_SAVED, more)
    settle(M, pane)
    M.__fireTimers()
    settle(M, pane)
    assertEqual(pane.filters.spec, 63)
    assertEqual(pane:Count(), 3, "both filters, over the history with the new fight")
    assertEqual(pane.cards.count.value:GetText(), "3")
end)

test("insights in steps: hidden, the pass stops; shown again, it runs", function()
    local NS, M, _, pane = tab()
    stepped(NS)
    pane:SetFilter("spec", 267)
    pane.frame:GetScript("OnHide")(pane.frame)
    assertFalse(pane:Counting() or loading(pane), "stopped")
    for _ = 1, 3 do M.__fireTimers() end
    assertEqual(pane:Count(), forever() and 7 or 6, "nothing landed")
    pane.frame:GetScript("OnShow")(pane.frame)
    assertTrue(pane:Counting(), "owed, so it starts again")
    settle(M, pane)
    assertEqual(pane:Count(), 2)
    pane.frame:GetScript("OnHide")(pane.frame)
    pane.frame:GetScript("OnShow")(pane.frame)
    assertFalse(pane:Counting(), "nothing owed, nothing run")
end)

test("insights in steps: the stand-down cancels the pass, and it runs in combat", function()
    local NS, M, _, pane = tab()
    stepped(NS)
    M.InCombatLockdown = function() return true end
    pane:SetFilter("spec", 267)
    M.__fireTimers()
    settle(M, pane)
    assertEqual(pane:Count(), 2, "a player asked, so a fight does not hold it")
    pane:SetFilter("spec", 63)
    assertTrue(pane:Counting())
    NS.SetByPath("general.enabled", false)
    assertFalse(pane:Counting(), "no pass while disabled")
    assertEqual(#M.__timers(), 0, "and no timer left armed")
end)

test("insights in steps: a board tab's own figures are worked out in steps too", function()
    local NS, M, _, pane = tab()
    stepped(NS)
    local computes = 0
    local D = NS.InsightsData
    local compute = D.Compute
    D.Compute = function(...) computes = computes + 1; return compute(...) end
    local tabs = active(pane, "boardTabs")
    tabs[2]:GetScript("OnClick")(tabs[2])
    assertTrue(pane:Counting() and loading(pane))
    assertEqual(pane.boardKey, D.OVERALL, "the board on screen stays")
    settle(M, pane)
    assertEqual(pane.boardKey, "race:cleave|180")
    assertEqual(computes, 1, "that board's stats alone, once")
    assertEqual(#active(pane, "chars"), 1, "the sections read it")
    -- A filter change with the board picked works both out in its steps, and the layout computes nothing.
    computes = 0
    pane:SetFilter("spec", 63)
    settle(M, pane)
    assertEqual(computes, 2)
    assertEqual(pane.boardKey, "race:cleave|180")
    tabs = active(pane, "boardTabs")
    tabs[1]:GetScript("OnClick")(tabs[1])
    assertFalse(pane:Counting(), "Overall reads the tab's own stats, at once")
    assertEqual(pane.boardKey, D.OVERALL)
    D.Compute = compute
end)

test("insights in steps: with no LibKa0s the figures come in the click's frame", function()
    local NS, _, _, pane = tab(nil, { libFiles = {} })
    stepped(NS)
    pane:SetFilter("spec", 267)
    assertFalse(pane:Counting())
    assertEqual(pane:Count(), 2)
end)

-- Test mode swaps the window's fights while a pass over the player's own is under way, and its end
-- owes a pass over them again: neither may land the other's figures (test-sim 2026-12-31-3 TS-1).
-- red under: View:Refresh keeping a pass that is under way whatever its key says.
test("insights in steps: test mode over a pass under way lands the samples alone, and its end the player's own", function()
    local NS, M, ui, pane = tab()
    stepped(NS)
    local n = forever() and 7 or 6
    local function all(sample, what)
        assertTrue(#pane.filtered > 0, what .. ": figures drawn")
        for _, r in ipairs(pane.filtered) do assertEqual(r.sample == true, sample, what) end
    end
    pane:SetFilter("spec", 267)
    assertTrue(pane:Counting(), "a pass over the player's fights")
    NS.ToggleTestMode()
    assertTrue(NS.ResultsSource.IsMock() and ui.testStrip:IsShown(), "the samples, under the TEST strip")
    settle(M, pane)
    all(true, "the samples alone")
    assertTrue(pane:Count() > n, "every sample fight")
    assertFalse(loading(pane), "the sign gone")
    NS.ToggleTestMode()
    assertTrue(pane:Counting() and loading(pane), "the player's own are worked out again")
    settle(M, pane)
    all(false, "the player's own alone")
    assertEqual(pane.filters.spec, 267, "in the view the player held")
    assertEqual(pane.cards.count.value:GetText(), "2")
end)
