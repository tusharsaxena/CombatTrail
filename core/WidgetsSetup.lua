local addonName, NS = ...
-- core/WidgetsSetup.lua — NS.MakeDropdown / NS.OpenMenu / NS.CloseMenu / NS.MakeTestStrip /
-- NS.MakeSimStrip / NS.MakeFooter / NS.MakeHeader from LibKa0s-Widgets-1.0: the Results window's
-- filter-bar dropdowns and its row menu, the test-mode and sim strips the library docks under a
-- window's title bar over data that is not the player's, the windows' footers, and every window's
-- title-bar marks (extras, settings, close).
--
-- A seam, nothing else (library-stack-§7): one file leases the major, so the art the dropdown draws
-- is resolved once, here. The library is vendored and cannot know which folder it was copied into,
-- so the chevron and the tick arrive as resolved paths from the addon's own media seam
-- (core/MediaSetup.lua); NS.Icon answering nil is a real answer, and the library falls back to the
-- Blizzard chevron and tick. No option this addon builds carries a glyph, so no glyph face is passed.
--
-- THE POPUP IS A PROCESS-WIDE SINGLETON parented to UIParent, so hiding a window does not reach it.
-- Every non-click close path of a window with a dropdown calls NS.CloseMenu(): the Results window's
-- OnHide (also the Escape path through UISpecialFrames) and its tab switch.
--
-- DEGRADED (the library absent): NS.MakeDropdown answers nil and the filter bar draws no dropdown at
-- all rather than a dead control that opens no menu; the filters stay at "all". NS.MakeTestStrip
-- answers nil; NS.MakeFooter answers a bare frame with the same lines and no hairline; NS.MakeHeader
-- builds the same marks by hand (Style.ControlButton and NS.MakeCloseButton); NS.CloseMenu
-- is a no-op, because there is no menu that could be open.

local W = LibStub and LibStub("LibKa0s-Widgets-1.0", true)

--- Inline `|T` markup for game icon art in a tooltip or chat line, cropped exactly the library's
--- ICON_CROP (8..92 of 100 a side) through W.IconText (Widgets minor 35; skinning-§11). Markup
--- cannot take an edge, so it is cropped only. Without the library the same markup is built here
--- from NS.ICON_CROP.
--- @param icon number|string|nil  a fileID or an `Interface\Icons\` path
--- @param size number  the height; the width is the same
--- @return string
function NS.IconText(icon, size)
    if W and type(W.IconText) == "function" then return W.IconText(icon, size) end
    if icon == nil then return "" end
    size = tonumber(size) or 0
    local lo = math.floor((NS.ICON_CROP or 0.08) * 100 + 0.5)
    return ("|T%s:%d:%d:0:0:100:100:%d:%d:%d:%d|t"):format(tostring(icon), size, size, lo, 100 - lo, lo, 100 - lo)
end

--- One flat-skin dropdown, or nil when the library is absent. Nil is a real answer: the caller
--- draws no control.
--- @param parent table the frame to parent it to
--- @param width number the collapsed button's width
--- @return table|nil
function NS.MakeDropdown(parent, width)
    if not W then return nil end
    return W.Dropdown(parent, width, {
        chevron = NS.Icon("chevron-down"),
        check   = NS.Icon("confirm"),
        owner   = addonName,
    })
end

--- The library's loading sign over `parent`, hidden (W.LoadingState: Show, Hide), or nil when the
--- library is absent, where nothing is worked out in steps and there is nothing to wait for.
--- @param parent table
--- @return table|nil
function NS.MakeLoading(parent)
    return W and W.LoadingState and W.LoadingState(parent, { owner = addonName }) or nil
end

-- ── the context menus (cause A2) ─────────────────────────────────────────────────────────────────
-- A row's right-click wears the skin through W.ContextMenu (Widgets minor 21), the shared Ka0s menu
-- opened at the cursor. A `fill(root)` is written against MenuUtil's own description (CreateTitle,
-- CreateButton, and on a button SetEnabled and a nested CreateButton), recorded here, then turned
-- into rows once and handed to one W.ContextMenu call: a button with a nested level is a `submenu`
-- row (Widgets minor 23, cascading menus), so its rows open beside it, any depth, while the parent
-- stays drawn, and the library draws the client's submenu arrow on it.
-- Without the library the same `fill` goes to the client's menu.

--- A level of a description: the recorder a `fill` writes to, and each button's own nested level.
local function newLevel()
    local level = { items = {} }
    function level:CreateTitle(text)
        self.items[#self.items + 1] = { label = text, title = true }
        return {}
    end
    function level:CreateButton(text, onClick)
        local sub = newLevel()
        sub.label, sub.onClick, sub.enabled = text, onClick, true
        function sub.SetEnabled(_, on) sub.enabled = on and true or false end
        self.items[#self.items + 1] = sub
        return sub
    end
    return level
end

local menuRows

--- One W.ContextMenu row: a title, or a button with its click and its disabled state; a button with
--- a nested level is a submenu row whose child rows are that level's (the library opens them).
local function menuRow(item)
    if item.title then return { label = item.label, title = true } end
    local row = { label = item.label, disabled = item.enabled == false or nil }
    if #item.items > 0 then
        row.submenu = menuRows(item)
    else
        row.onClick = item.onClick
    end
    return row
end

--- A recorded level's rows, its nested levels as `submenu` rows.
menuRows = function(level)
    local rows = {}
    for i, item in ipairs(level.items) do rows[i] = menuRow(item) end
    return rows
end

--- True when a context menu can open: the Ka0s menu, or the client's without the library.
function NS.CanOpenMenu()
    if W then return true end
    return MenuUtil ~= nil and MenuUtil.CreateContextMenu ~= nil
end

--- A context menu at the cursor: `fill(root)` adds its rows as it would to a MenuUtil description.
--- @param owner table  the client menu's owner region
--- @param fill function
function NS.OpenMenu(owner, fill)
    if not W then
        MenuUtil.CreateContextMenu(owner, function(_, root) fill(root) end)
        return
    end
    local level = newLevel()
    fill(level)
    W.ContextMenu(owner, menuRows(level), { owner = addonName, cursor = true })
end

-- THE DOCK (LibKa0s-Widgets-1.0 minor 27; preview-mode, *Where the strip sits*). `dock` is
-- { titleBar, window, onOffset }: the library docks the strip directly under that title bar, full
-- width (dock = "title"), on the window's top edge while the title bar is hidden, and places it again
-- on every show, hide and resize of either. The host never anchors it; everything below the title bar
-- moves down by `strip:BodyOffset()` (the strip's height while it shows, 0 while hidden).
-- `dock` { target, clear?, gap? } is a HUD display's instead (dock = "hud", test-sim 2026-12-09 TS-1):
-- the library docks the strip on that display's top edge, outside it, flipped under it near the
-- screen's top, stacked beyond `clear` while that frame shows; it takes no mouse and no body moves.
local function docked(opts, dock)
    if type(dock) == "table" and dock.titleBar then
        opts.dock, opts.titleBar, opts.window, opts.onOffset = "title", dock.titleBar, dock.window, dock.onOffset
    elseif type(dock) == "table" and dock.target then
        opts.dock, opts.target, opts.clear, opts.gap = "hud", dock.target, dock.clear, dock.gap
    end
    return opts
end

--- Dock `strip` again by `dock` (THE DOCK's shapes), replacing its dock: a HUD display's strip whose
--- `clear` frame changed. A no-op with no library.
function NS.DockStrip(strip, dock)
    if W and type(W.DockTestStrip) == "function" and strip then W.DockTestStrip(strip, docked({}, dock)) end
end

-- Its right-click menu ends the preview (LibKa0s Widgets minor 21, onEnd): the test mode and the sim
-- alike (Preview.Stop stops the sim's script and its stepper too).
local function endMode() if NS.Preview and NS.Preview.IsActive() then NS.Preview.Stop() end end

--- The test-mode strip (the library's W.TestStrip, born hidden, docked by `dock`), or nil when the
--- library is absent. The caller shows it. Its mark is the catalog's info icon.
--- @param parent table the frame to parent it to
--- @param text string the localized line it says
--- @param dock table|nil { titleBar, window, onOffset } (THE DOCK)
--- @return table|nil
function NS.MakeTestStrip(parent, text, dock)
    if not W then return nil end
    return W.TestStrip(parent, docked({ text = text, icon = NS.Icon("info"), owner = addonName, onEnd = endMode }, dock))
end

--- The simulation strip: the same widget in its sim flavor (kind = "sim", the library's cyan wash), born
--- hidden and docked by `dock`, or nil when the library is absent. A running sim shows this one and
--- never the test strip.
--- @param parent table the frame to parent it to
--- @param text string the localized line it says
--- @param dock table|nil { titleBar, window, onOffset } (THE DOCK)
--- @return table|nil
function NS.MakeSimStrip(parent, text, dock)
    if not W then return nil end
    return W.TestStrip(parent, docked({ kind = "sim", text = text, icon = NS.Icon("info"), owner = addonName,
        onEnd = endMode }, dock))
end

-- ── the footer (LibKa0s-Widgets-1.0 minor 27; standalone-windows, *The footer*) ─────────────────

--- A window footer's height, read where the library publishes it (FOOTER.HEIGHT, 24 under every
--- skin); the same figure with no library, so a degraded window lays out the same.
NS.FOOTER_HEIGHT = (W and W.FOOTER and W.FOOTER.HEIGHT) or 24

-- With no library (a degraded install only): a bare frame of the same height across the bottom edge
-- with the same two lines and setters, and no hairline, so the host's writes run unchanged.
local function bareFooter(parent, opts)
    local foot = CreateFrame("Frame", nil, parent)
    foot:SetPoint("BOTTOMLEFT", parent, "BOTTOMLEFT", 0, 0)
    foot:SetPoint("BOTTOMRIGHT", parent, "BOTTOMRIGHT", 0, 0)
    foot:SetHeight(NS.FOOTER_HEIGHT)
    foot.left = foot:CreateFontString(nil, "OVERLAY", "GameFontDisableSmall")
    foot.left:SetPoint("LEFT", foot, "LEFT", 8, 0)
    foot.right = foot:CreateFontString(nil, "OVERLAY", "GameFontDisableSmall")
    foot.right:SetPoint("RIGHT", foot, "RIGHT", opts.grip and -22 or -8, 0)
    foot.left:SetText(opts.left or "")
    foot.SetLeft = function(self, t) self.left:SetText(t or "") end
    foot.SetRight = function(self, t) self.right:SetText(t or "") end
    foot.SetGrip = function(self, on) self.__grip = on and true or nil end
    foot.__grip = opts.grip and true or nil
    return foot
end

--- A window's footer: the library's W.Footer (no fill, a hairline in the skin's `divider` along its
--- top, the left and right lines in `text.muted`, FOOTER.HEIGHT tall across `parent`'s bottom edge,
--- born shown, painted for this addon's skin owner), or the bare stand-in with no library. The host
--- writes its lines (foot.left / foot.right, or SetLeft / SetRight) and shows or hides it whole.
--- `opts.grip` true keeps the right line clear of the window's resize grip (foot:SetGrip moves it).
--- @param parent table the window
--- @param opts table|nil { left = string, grip = boolean }
--- @return table the footer
function NS.MakeFooter(parent, opts)
    local o = {}
    for k, v in pairs(opts or {}) do o[k] = v end
    if not (W and type(W.Footer) == "function") then return bareFooter(parent, o) end
    o.owner = addonName
    return W.Footer(parent, o)
end

-- ── the title-bar marks (LibKa0s-Widgets-1.0 WidgetsHeader 1, LibKa0s#86; standalone-windows,
-- *Title-bar controls*) ─────────────────────────────────────────────────────────────────────────
-- Every window this addon owns builds its marks here, through W.HeaderButtons: right-aligned, left to
-- right the window's extras, then settings, then the close, one 18 px slot, 12 px art, HEADER.PAD in and
-- HEADER.GAP apart. The close is still NS.MakeCloseButton's (the one wrapper, passed as `makeClose`);
-- the settings mark opens this addon's settings through the opener the launcher registered for its
-- folder (Core's OpenSettings(addonName), NS.OpenSettings), unless the window passes its own. The marks
-- are built unplaced (`place = false`): Style.Header lays them on the title band at the same offsets,
-- so the HUD's strip closes up when its Race mark hides. Each mark's art is fitted as every title-bar
-- mark is (Style.FitControlArt), and it keeps `iconName` and `tip` for the window's state changes
-- (Style.SetControlIcon, Style.SetControlTip).

--- The strip's figures, read where the library publishes them (HEADER); the same with no library.
NS.HEADER = (W and W.HEADER) or { SIZE = 18, ART = 12, PAD = 6, GAP = 6 }

-- A mark's own record: its icon name and its tooltip (`tip` for this addon, `__tip` the library's).
local function dress(b, icon, tip)
    if not b then return nil end
    b.iconName, b.tip, b.__tip = icon, tip, tip
    if b.icon and NS.Style then NS.Style.FitControlArt(b.icon, icon) end
    return b
end

-- With no library (a degraded install only): the same marks by hand, the same answer's shape.
local function bareHeader(f, spec)
    local Style = NS.Style
    local hb = { extras = {}, order = {}, right = {} }
    local strip = Style.NewStrip()
    for _, x in ipairs(spec.extras or {}) do
        hb.extras[x.key] = Style.AddToStrip(strip, Style.ControlButton(f, x.icon, x.glyph, x.tip, x.onClick))
        hb.order[#hb.order + 1] = x.key
    end
    -- A companion window carries the close alone (FB-CTR-02, standard v2.119.0).
    if spec.companion then
        hb.companion = true
    else
        hb.settings = Style.AddToStrip(strip, Style.ControlButton(f, "settings", "S", spec.settingsTip, function()
            if spec.hideOnSettings then spec.hideOnSettings:Hide() end
            if type(spec.settings) == "function" then return spec.settings() end
            return NS.OpenSettings()
        end))
        hb.order[#hb.order + 1] = "settings"
    end
    hb.close = NS.MakeCloseButton(f, spec.close)
    hb.order[#hb.order + 1] = "close"
    f.headerButtons = hb
    return hb
end

--- A window's title-bar marks: W.HeaderButtons on `f`, unplaced (Style.Header lays them).
--- @param f table  the window
--- @param spec table  { close = fn, settings = fn|nil (nil: the registered opener), settingsTip = string,
---                      hideOnSettings = frame|nil, companion = true|nil, minimize = table|nil,
---                      extras = { { key, icon, glyph, tip, onClick }, ... } } (extras left to right)
---                      `minimize` (WidgetsHeader minor 5; standalone-windows, *The minimize mark*): the
---                      library's stock minimize mark, inward of settings, `{ get, onClick, shown }`;
---                      no mark without the library (a degraded window never folds).
---                      `companion` (FB-CTR-02; WidgetsHeader minor 2; standalone-windows, *Settings is on
---                      every window but a companion*, v2.119.0): a window that belongs to one other and
---                      exists only for it draws the close alone, no settings mark and no waiver.
--- @return table hb  { close, settings (nil on a companion), companion, minimize (or nil),
---                     extras = { [key] = btn }, order = { keys, left to right } }
function NS.MakeHeader(f, spec)
    if not (W and type(W.HeaderButtons) == "function") then return bareHeader(f, spec) end
    local extras = {}
    for i, x in ipairs(spec.extras or {}) do
        extras[i] = { key = x.key, icon = x.icon, glyph = x.glyph, tip = x.tip, onClick = function() x.onClick() end }
    end
    local hb = W.HeaderButtons(f, {
        owner = addonName, frame = f, place = false, close = spec.close,
        makeClose = function(parent, onClick) return NS.MakeCloseButton(parent, onClick) end,
        settings = spec.settings, settingsTip = spec.settingsTip, hideOnSettings = spec.hideOnSettings,
        companion = spec.companion, extras = extras, minimize = spec.minimize,
    })
    dress(hb.settings, "settings", spec.settingsTip)
    for _, x in ipairs(spec.extras or {}) do dress(hb.extras[x.key], x.icon, x.tip) end
    return hb
end

-- ── the fold (LibKa0s-Widgets-1.0 WidgetsHeader 5, LibKa0s#137; standalone-windows, *The minimize
-- mark*) ─────────────────────────────────────────────────────────────────────────────────────────
-- Every titled window this addon owns folds to its title band through one W.Fold, its minimize mark
-- built by NS.MakeHeader's `minimize`. Each window keeps its own geometry (`resize = false`): it draws
-- at NS.FoldHeight while folded and gives its saved size back on expand, and its folded state is a
-- profile key, like the lock. With no library there is no fold and no mark: the window never folds.

--- The height a folded window takes: its title band and the band's inset above and below it.
--- The band's geometry is the skin's, the same for every window.
--- @return number
function NS.FoldHeight()
    local inset, bandH = NS.Style.BandGeometry()
    return bandH + 2 * inset
end

--- A window's fold: W.Fold(f, spec), or nil with no library.
--- @param f table  the window
--- @param spec table  W.Fold's spec (host, body, grip, gripShown, get, set, resize, onFold)
--- @return table|nil
function NS.MakeFold(f, spec)
    if not (W and type(W.Fold) == "function") then return nil end
    return W.Fold(f, spec)
end

--- A fold's mode marker (WidgetsHeader 6, LK-FOLD; preview-mode, *A minimized window keeps a marker*):
--- the docked test or sim strip hides with a folded window's body, so while it is folded and `mode()`
--- answers "test" or "sim" the fold writes the mode's word after the title, TEST or SIM (the words the
--- toast and the call-out carry, NS.Preview.ModeTag), in the strip's own color from this addon's skin
--- (amber or cyan). Expanded, the word goes and the strip says it. The window's strip logic calls
--- fold:RefreshMarker() when its mode moves; every fold lay-out runs it too.
--- @param mode function  () -> "test" | "sim" | nil: the mode the window's content is in now
--- @return table  W.Fold's `spec.marker`
function NS.FoldMarker(mode)
    return { mode = mode, owner = addonName,
             word = function(_, kind) return kind == "sim" and NS.L["SIM"] or NS.L["TEST"] end }
end

-- ── the fade (LibKa0s-Widgets-1.0 WidgetsFade 1, LibKa0s#98; standalone-windows, the fade) ─────────
-- Every window this addon builds (the DPS HUD, the Race window, the Results window and its three
-- companions, the detached Combat Sequence) and the two cast lanes fade in on show and out on hide,
-- through these four calls. The config is General > Window (`general.fade`, `general.fadeIn`,
-- `general.fadeOut`), registered once here: the library reads it at every show and hide, so a write
-- or a profile switch needs nothing else, and the library's own windows (the debug console, the copy
-- window, the perf panel, the sim step panel) follow it too.
--
-- A fade-out ends in a real Hide some frames later, and each window's OnHide tells the player's close
-- (Escape) from the addon's own hide. NS.FadeHide marks the frame first, and the window's OnHide
-- script asks NS.FadeEnded, which consumes the mark: true is this addon's own hide ending, never the
-- player's. A toggle and each window's "is it up" read NS.FadeShown, the LOGICAL state, false from the
-- start of a fade-out, so a second press during one reverses it. Without the library (or a copy older
-- than v1.134.0) every call is the plain Show, Hide, IsShown and SetAlpha.

if W and type(W.RegisterFade) == "function" then
    W.RegisterFade(addonName, function()
        local db = NS.db
        return db and db.profile and db.profile.general or nil
    end)
end

local function fades() return W ~= nil and type(W.FadeShow) == "function" end

--- Show `f` with a fade-in (a show during its fade-out reverses it).
--- @param f table
function NS.FadeShow(f)
    f.__ctFadeOut = nil
    if fades() then return W.FadeShow(f, addonName) end
    f:Show()
    return true
end

--- Hide `f` with a fade-out (the real Hide after it), marked as this addon's own hide.
--- @param f table
function NS.FadeHide(f)
    if not fades() then
        f:Hide()
        return true
    end
    if f:IsShown() then f.__ctFadeOut = true end
    local done = W.FadeHide(f, addonName)
    if not f:IsShown() then f.__ctFadeOut = nil end   -- ended inside the call (0 s, or instant)
    return done
end

--- Whether `f` is up: logically, so false from the start of a fade-out.
--- @param f table
--- @return boolean
function NS.FadeShown(f)
    if fades() then return W.FadeShown(f) == true end
    return f:IsShown() == true
end

--- In a window's OnHide: whether this hide is this addon's own fade-out ending (consumes the mark).
--- @param f table
--- @return boolean
function NS.FadeEnded(f)
    local own = f.__ctFadeOut == true
    f.__ctFadeOut = nil
    return own
end

--- A window's or a lane's opacity, its resting alpha: the fader's, so the next fade-in ends at it.
--- @param f table
--- @param a number
function NS.FadeAlpha(f, a)
    local fd = fades() and W.Fader(f, { owner = addonName }) or nil
    if fd then return fd:SetRestingAlpha(a) end
    f:SetAlpha(a)
end

--- Close the shared popup menu behind every dropdown in the process, if one is open. Safe when none
--- ever opened, and a no-op on a degraded install.
function NS.CloseMenu()
    if W then W.CloseMenu() end
end
