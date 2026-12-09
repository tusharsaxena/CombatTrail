-- tests/test_flow_report.lua — every tab of every settings page renders with no report from the flow
-- engine. From LibKa0s v1.130.0 (OptionsFlow minor 4) the flow reports, through geterrorhandler, a
-- drawn row with no `subgroup` that follows a subsection in the same group: such a row draws under
-- that subsection's heading (options-ui-§7). The kit's mocks define no geterrorhandler, so the report
-- is silent headless unless a suite installs one. This one does, then opens every tab a player can
-- open (docs/revendor/2026-12-09-v1.130.0/01_DELTA.md, 3g).

local T = _G.CT_TEST
local test, assertEqual, assertTrue = T.test, T.assertEqual, T.assertTrue

--- Load with a recording error handler, show every page and select each of its tabs in turn.
--- @return table reports  every message the handler was handed
--- @return number tabs    how many tabs were selected
local function openEveryTab()
    local reports = {}
    local inst = T.load({ mutate = function(M)
        M.geterrorhandler = function()
            return function(msg) reports[#reports + 1] = tostring(msg) end
        end
    end })
    local NS, M = inst.NS, inst.mocks
    for _, panel in pairs(M.__subcategories) do panel:__fire("OnShow") end
    local tabs = 0
    for _, ctx in ipairs(NS.Helpers.__pages()) do
        local key = ctx.pageKey or ctx.key
        local _, keys = NS.Helpers.RenderTabbedSchema(ctx, key)
        for _, tab in ipairs(keys or {}) do
            NS.Helpers.SelectTab(key, tab)
            tabs = tabs + 1
        end
    end
    return reports, tabs
end

-- red under: a row with no subgroup declared after History > Recording filters > Content to store
-- (checked 2026-12-09: the flow names the row and the subsection it draws under)
test("flow report: every tab of every settings page renders with no options-ui-§7 report", function()
    local reports, tabs = openEveryTab()
    assertTrue(tabs >= 20, "tabs selected: " .. tabs)
    assertEqual(#reports, 0, "the flow reported: " .. tostring(reports[1]))
end)
