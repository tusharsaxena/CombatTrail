local addonName, NS = ...
-- core/ChartsSetup.lua — NS.Charts from LibKa0s-Charts-1.0, and NS.ChartsHost(), the Results window's
-- look as that major's host table (Race mode plan Task D2, from DPS Race @f8078c7's own).
-- modules/Results_Insights.lua draws through both.
--
-- FILE SCOPE resolves the major only; NS.Style, NS.ResultsTable and NS.Skin are read when the host is
-- asked for (the Insights tab's first show), so this file loads among core/ before any module.

--- The major, or nil without the library: there is no drawing stub (anti-pattern #73), so the Insights
--- tab keeps its filters and its count and says the charts are unavailable.
NS.Charts = LibStub and LibStub("LibKa0s-Charts-1.0", true)

-- A gold title over the lines, bulleted from two (Style.AddTipLines), owned at ANCHOR_NONE and
-- placed beside the window group, level with the mark (LibKa0s#92, AD-92-CT): through the context's
-- PlaceTip (LibKa0s-Charts-1.0 Since 2: the library's PlaceBeside on `host.group`), else the addon's
-- own body placer. The legacy `anchor` (a cursor or ANCHOR_TOP one) is not read: no tooltip here is
-- placed by the cursor or by a corner.
local function placedTip(owner, lines, _, ctx)
    local tip = GameTooltip
    if not (tip and type(lines) == "table" and lines[1]) then return end
    local Style = NS.Style
    local r, g, b = Style.Rgb("gtip.title")
    Style.OwnTip(tip, owner)
    tip:SetText(lines[1], r, g, b, 1, true)
    Style.AddTipLines(tip, lines, 2)
    tip:Show()
    if type(ctx) == "table" and type(ctx.PlaceTip) == "function" then
        ctx:PlaceTip(tip, owner)
    else
        Style.PlaceBody(tip, owner)
    end
end

-- The window's flat panel for the list panels and the cards: the skin's Panel over the fight
-- detail's pane wash, so a skin switch repaints it.
local function panel(parent)
    local f = CreateFrame("Frame", nil, parent, "BackdropTemplate")
    NS.Skin.Panel(f, { tokens = { bg = "ct.pane.bg", border = "divider" } })
    return f
end

--- The host table for the Results window: NS.Pool, the window's flat panel, its tooltip (placedTip;
--- no `group`, so the library's GroupOf answers the Results window the mark sits in), its colors
--- (modules/Results_Table.lua's COLORS and the skin's chart tokens, every one a live skin color) and
--- font objects (modules/Style.lua's FONT), its labels painted through the skin (Style.Paint: the
--- skin's faces) and its textures through Style.Fill. The ranked palette is the skin's `chart.series`,
--- read at every draw. The meaning colors (class, content, dummy kind, length) are the rows' own,
--- chosen by the caller. Every bar of data (a bar, a stacked segment, a range bar, a strip column) is
--- drawn through `barFill`, Style.Bar: the skin's statusbar texture, tinted, recorded so a skin switch
--- repaints it (SD-SK-CT.1 of the skin-defaults audit, LibKa0s#97); `fill` keeps the flat textures (a
--- track, a rule, a legend swatch). `owner` is this addon, so the context is a skin owner's: what the
--- host leaves out comes from Combat Trail's skin, and the context repaints its chrome on a switch.
--- @return table
function NS.ChartsHost()
    local Style, Tbl = NS.Style, NS.ResultsTable
    local C, F = Tbl.COLORS, Style.FONT
    return {
        owner = addonName,
        pool = NS.Pool,
        panel = panel,
        tip = placedTip,
        hideTip = Tbl.HideTip,
        text = Style.PlainText,
        paint = function(fs, c) Style.Paint(fs, c, nil, true) end,
        fill = Style.Fill,
        barFill = function(tex, c, a) Style.Bar(tex, c, a) end,
        palette = function() return NS.Skin.Token("chart.series") end,
        colors = {
            body = C.text, value = C.text, muted = C.dim, heading = C.gold,
            caption = Style.BOX_LABEL,   -- a stat card's label (skinning-§12)
            rule = Style.Tok("section.rule"), bar = Style.Tok("ct.chart.bar"),
            track = Style.Tok("chart.track"), axis = Style.Tok("chart.axis"),
        },
        fonts = {
            label = F.TEXT, axis = F.CAPTION, heading = F.CHART, divider = F.SECTION,
            panelTitle = F.CHART, caption = F.CAPTION, figure = F.FIGURE,
        },
    }
end
