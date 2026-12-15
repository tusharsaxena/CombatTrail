local _, NS = ...
-- modules/Hud_Chrome.lua — the DPS HUD's title bar and footer (peeled from modules/Hud.lua, CT-16): the
-- band's marks and the drag region built and laid out, the library's footer built, and the footer's two
-- lines written for the view on screen. The shell (modules/Hud.lua) owns the window, its state and
-- when each part shows; it hands this file its `ui` table and what the lines say.

local L = NS.L

local Chrome = {}
NS.HudChrome = Chrome

-- The controls on the band, outermost first: Close, Settings, the minimize mark (with a library), Lock, the
-- Race control and the Combat Sequence control while each shows, Results (W.HeaderButtons' order, extras .
-- minimize . settings . close). Laid again when either comes or goes, so the strip closes up.
--- @param ui table  the HUD's built window parts
--- @param withRace boolean|nil
--- @param withLog boolean|nil
function Chrome.LayoutHeader(ui, withRace, withLog)
    local right = { ui.close, ui.settings }
    if ui.minimize then right[#right + 1] = ui.minimize end
    right[#right + 1] = ui.lock
    if withRace then right[#right + 1] = ui.race end
    if withLog then right[#right + 1] = ui.log end
    right[#right + 1] = ui.results
    ui.header = { right = right, withRace = withRace == true, withLog = withLog == true }
    NS.Style.Header(ui.frame, { title = ui.frame.title, align = "LEFT", drag = ui.drag, right = right, n = #right })
end

-- The title band: the title LEFT, the marks on the right through W.HeaderButtons (NS.MakeHeader; LibKa0s#86),
-- left to right Results, Race (Retail only), Lock, the stock minimize mark (WowAddonStandards#31, ruling D4:
-- Hud.SetFolded), then Settings (the launcher's registered opener) and the Close in the corner. The HUD sits in the MEDIUM tier, under the settings panel, so it stays up.
-- Each mark calls the shell's title-bar act (Hud.Act) at click time; the drag moves the window while it is
-- unlocked (Hud.IsLocked) and hands the drop to `dropped`.
--- @param ui table
--- @param f table  the HUD's frame
--- @param dropped function  the drag's release
function Chrome.BuildHeader(ui, f, dropped)
    local Style = NS.Style
    local function act(name) return function() NS.Hud.Act[name]() end end
    f.title = f:CreateFontString(nil, "OVERLAY", Style.FONT.TITLE)
    f.title:SetText(L["Combat Trail"])
    local extras = { { key = "results", icon = "chart", glyph = "R", tip = L["Results"], onClick = act("results") },
                     { key = "log", icon = "ph:list-bullets", glyph = "L", tip = L["Combat Sequence"], onClick = act("log") } }
    if NS.Compat.ForClient({ "retail" }) then
        extras[#extras + 1] = { key = "race", icon = "flag", glyph = "F", tip = L["Race window"], onClick = act("race") }
    end
    extras[#extras + 1] = { key = "lock", icon = "unlock", glyph = "U", tip = L["Lock or unlock the HUD"], onClick = act("lock") }
    local hb = NS.MakeHeader(f, { close = act("close"), settingsTip = L["Settings"], extras = extras,
        minimize = { get = function() return NS.Hud.IsFolded() end,
                     onClick = function() NS.Hud.SetFolded(not NS.Hud.IsFolded()) end } })
    ui.close, ui.settings, ui.minimize = hb.close, hb.settings, hb.minimize
    ui.results, ui.race, ui.lock, ui.log = hb.extras.results, hb.extras.race, hb.extras.lock, hb.extras.log
    local drag = CreateFrame("Frame", nil, f)
    drag:EnableMouse(true)
    drag:RegisterForDrag("LeftButton")
    drag:SetScript("OnDragStart", function() if not NS.Hud.IsLocked() then f:StartMoving() end end)
    drag:SetScript("OnDragStop", function()
        f:StopMovingOrSizing()
        dropped()
    end)
    ui.drag = drag
    Chrome.LayoutHeader(ui, false, NS.HudLog.ControlShown())
end

-- THE FOLD (WowAddonStandards#31, ruling D4): one W.Fold over the HUD (NS.MakeFold), its state
-- `hud.window.folded` (get and set; the write's SETTINGS_CHANGED redraws the HUD, and the Race window
-- and the detached Combat Sequence with it). Folded, the content (the bodies) and the grip hide; the
-- shell hides the footer, the docked Combat Sequence drawer and the strip with them and draws the
-- window at NS.FoldHeight (`resize = false`: the shell keeps its own geometry, so `hud.width`,
-- `hud.bars` and the drawer's rows, the grip's split, are never written and come back on expand). The
-- mark's face turns only when the state changed (a profile change too), never on a lay that moved
-- nothing (Multi Meters' lesson: no repaint per pass). Folded in test mode or a sim, the fold's marker
-- writes TEST or SIM after the title (NS.FoldMarker, LibKa0s WidgetsHeader 6), the mode the shell's
-- strip logic last chose (`ui.stripMode`).
-- No `gripShown`: the grip carries the lock itself (`isLocked`, LibKa0s Core 22), so the fold keeps
-- it hidden on expand while locked (WidgetsHeader 7).
--- @param ui table
--- @param f table
function Chrome.BuildFold(ui, f)
    ui.fold = NS.MakeFold(f, {
        host = ui, body = ui.content, grip = f.resizeGrip, resize = false,
        get = function() return NS.GetSetting("hud.window.folded") == true end,
        set = function(_, down) NS.SetByPath("hud.window.folded", down and true or false) end,
        onFold = function(_, down, changed)
            if changed and ui.minimize and ui.minimize.SetMinimized then ui.minimize:SetMinimized(down) end
        end,
        marker = NS.FoldMarker(function() return ui.stripMode end),
    })
end

-- The footer is the library's (NS.MakeFooter: W.Footer, its hairline and its two muted lines); the
-- shell writes the lines (Chrome.WriteFooter) and shows or hides it whole.
--- @param ui table
--- @param f table
function Chrome.BuildFooter(ui, f)
    ui.foot = NS.MakeFooter(f)
    ui.footLeft, ui.footRight = ui.foot.left, ui.foot.right
end

--- The footer's two lines: on the left who fought the fight on screen (you now while idle), on the
--- right "live" or "waiting for a fight" live, and on the card that it is pinned or when it fades.
--- @param v table  the view (`key`, `idle`)
--- @param s table  { fight, pinned, fading, fadeAfter }: the fight on screen, Hud.Pin, a fade armed and
---                 not held by the pointer, `hud.fadeAfter`
--- @return string left, string right
function Chrome.FooterLines(v, s)
    local snap = s.fight and s.fight.snapshot
    local who = type(snap) == "table" and snap.who or v.idle and NS.Identity.Who() or {}
    local right = ""
    if v.key == "live" then right = s.fight and L["live"] or L["waiting for a fight"] end
    if v.key == "over" then
        if s.pinned then right = L["Pinned open"]
        elseif s.fading then right = L["Fades %d s after the fight"]:format(tonumber(s.fadeAfter) or 0) end
    end
    return NS.Identity.WhoLine(who), right
end

--- Write the footer's lines for `v` (Chrome.FooterLines).
--- @param ui table
--- @param v table
--- @param s table
function Chrome.WriteFooter(ui, v, s)
    local left, right = Chrome.FooterLines(v, s)
    ui.footLeft:SetText(left)
    ui.footRight:SetText(right)
end
