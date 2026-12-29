local addonName, NS = ...
-- settings/General.lua — the General page: `Master controls` first (options-ui-§15), then `Window`
-- (the fade, LibKa0s#98), then `Skin` (the
-- library's tab, key `Appearance`, with the global font scale under it, skinning-§3), and `Keybindings`
-- last (options-ui-§20, its rows NS.BINDINGS, core/LauncherSetup.lua's); and the landing page's
-- spec, NS.LANDING (options-ui-§5).

local L = NS.L
local H = NS.Helpers
local D = NS.defaults.profile
local PAGE = "general"

-- ── The landing page ────────────────────────────────────────────────────────────────────────────
-- Logo, tagline and the command list; the library draws all three pool-safely (options-ui-§19).
NS.LANDING = {
    logo     = NS.Constants.LOGO,
    notes    = function() return NS.Meta("Notes") or "" end,
    sections = { {
        heading = L["Slash Commands"],
        rows    = function() return NS.Slash:LandingRows() end,   -- from NS.COMMANDS
    } },
}

-- ── The global reset ────────────────────────────────────────────────────────────────────────────
-- options-ui-§12's one wording, verbatim. The fight history is account-wide (db.global), so a profile
-- reset never reaches it; the profile is all the popup speaks of.
-- Opened from the settings page, it refuses in combat on the press and again on the accept, through the
-- library's refusal (options-ui-§2, LibKa0s Options minor 41): the popup sits above the page's combat
-- cover and can be accepted mid-pull. `/ct resetall` opens the same popup and keeps the slash verb's
-- own rule, so the popup carries where it was opened.
local FROM_PANEL = "panel"

StaticPopupDialogs["COMBATTRAIL_RESET_ALL"] = {
    text         = L["Reset this profile to the addon's defaults? Everything you have configured or added in it is discarded — your other profiles are not affected."],
    button1      = L["Yes"],
    button2      = L["No"],
    timeout      = 0,
    whileDead    = true,
    hideOnEscape = true,
    OnAccept     = function(_, data)
        if data == FROM_PANEL and NS.Helpers.RefuseInCombat("reset", "all") then return end
        NS.Helpers.RestoreAllDefaults()
        NS.Print(L["All settings reset to defaults."])
    end,
}

--- `Reset all settings` and `/ct resetall` both ask first, through this one popup. `fromPanel` is the
--- settings page's button, refused in combat; the slash verb passes nothing.
--- @param fromPanel boolean|nil
function NS.ShowResetAll(fromPanel)
    if fromPanel and NS.Helpers.RefuseInCombat("reset", "all") then return nil end
    return StaticPopup_Show("COMBATTRAIL_RESET_ALL", nil, nil, fromPanel and FROM_PANEL or nil)
end

-- ── Master controls ─────────────────────────────────────────────────────────────────────────────
-- Composed from ONE declaration, the canonical rows in canonical order (options-ui-§15), under the
-- `general.` prefix. General visibility, Master scale and Master opacity are the addon-wide rows
-- (core/CombatTrail.lua NS.Master): the scale and opacity multiply each window's own, which stay on
-- their pages (the lanes', the HUD's, the Combat Sequence window's, the Results window's scale). The
-- session rows (debug console, test mode, sim mode) take their
-- paths verbatim under `general.` too, so `/ct list` shows Master controls as one group.
local G = D.general
local DEBUG_CONSOLE_PATH = "general.debugConsole"
local TEST_MODE_PATH = "general.testMode"
local SIM_MODE_PATH = "general.simMode"

local masterRows, masterTail = H.MasterControls({
    page             = PAGE,
    prefix           = "general.",
    addonName        = NS.BRAND,          -- the Enable row reads "Enable Ka0s Combat Trail"
    debugConsolePath = DEBUG_CONSOLE_PATH,
    minimapPath      = NS.MINIMAP_PATH,
    testModePath     = TEST_MODE_PATH,
    -- Sim mode beside Test mode (LibKa0s compose minor 19): the launcher's own pair, so the box, the
    -- launcher's Sim mode entry and `/ct sim` are one act. The row's get / set are its own.
    simPath          = SIM_MODE_PATH,
    isSimMode        = function() return NS.IsSimMode() end,
    toggleSim        = function() return NS.ToggleSim() end,
    defaults         = { enabled = G.enabled, visibility = G.visibility, scale = G.scale, alpha = G.alpha,
                         locked = G.locked },
    notes            = {
        visibility = L["It covers the lanes, the DPS HUD and the Combat Sequence window; the Results window shows when you open it, and test mode shows everything."],
        scale = L["It multiplies each window's own scale."],
        alpha = L["It multiplies each window's own opacity."],
        testMode = L["It fills the lanes, the HUD and the Results window with sample data."],
        locked = L["It leaves the lanes alone: Lock the lanes, on Lanes > General > Both lanes, locks them."],
    },
    resetPositionTooltip = NS.Compat.ForClient({ "retail" })
        and L["Move the lanes, the DPS HUD, the Race window, the Results window and the new-best toast back to where they started."]
        or L["Move the lanes, the DPS HUD, the Results window and the new-best toast back to where they started."],
    onResetPosition  = function() NS.ResetPositions() end,
    onResetAll       = function() NS.ShowResetAll(true) end,
    -- No `extra` rows (options-ui-§15: an extra is addon-wide). The lanes' own lock is the Lanes page's
    -- (settings/Lanes.lua, General > Both lanes) and Show DPS HUD in combat the DPS HUD page's
    -- (settings/Hud.lua, Behavior > When it shows): settings rework 2026-12-09, paths unchanged.
})

-- Debug logging is a developer knob, so it is never an extra (options-ui-§15): its switch is the
-- debug surface's (`/ct debug on|off`, docs/debug.md). The row stays in the schema, drawn on no tab,
-- so `/ct set general.debug` and `/ct list` still reach it and Reset all settings turns it off.
masterRows[#masterRows + 1] = {
    path = "general.debug", page = PAGE, group = H.MASTER_GROUP, type = "bool", sessionOnly = true,
    default = false, skipRender = true, label = L["Debug logging"],
    tooltip = L["Write this session's developer log to the debug console. A reload turns it off."],
}

-- Rows whose storage is not a profile path: the console (session), test mode and debug logging
-- (session), and the minimap button (LibDBIcon's own `hide`, inverted -- launcher-§3).
local ownStorage = {
    [NS.MINIMAP_PATH] = {
        get = function() return NS.Launcher:IsShown() end,
        set = function(shown) NS.Launcher:SetShown(shown and true or false) end,
    },
    [TEST_MODE_PATH] = {
        get = function() return NS.IsTestMode() end,
        set = function(on) NS.SetTestMode(on) end,
    },
    ["general.debug"] = {
        get = function() return NS.DebugLog:IsEnabled() == true end,
        set = function(on)
            if (on and true or false) ~= (NS.DebugLog:IsEnabled() == true) then NS.DebugLog:SetEnabled(on and true or false) end
        end,
    },
}
do
    local console = NS.DebugLog:ConsoleCheckbox()
    ownStorage[DEBUG_CONSOLE_PATH] = { get = console.get, set = console.set }
end

-- Each composed row's reaction, attached here because the composer cannot know them.
local reactions = {
    ["general.enabled"] = function(v) NS.ApplyEnabled(v) end,
    ["general.locked"]  = function(v) NS.ApplyLocked(v) end,
    ["general.visibility"] = function() NS.Master.Changed() end,
    ["general.scale"]      = function() NS.Master.Changed() end,
    ["general.alpha"]      = function() NS.Master.Changed() end,
}

for _, row in ipairs(masterRows) do
    row.onChange = reactions[row.path] or row.onChange
    local own = ownStorage[row.path]
    if own then row.get, row.set = own.get, own.set end
    -- options-ui-§15: Test mode "is ended by Reset all settings (the row declares default = false)".
    -- The composer emits the row without one, so the reset's session-row walk would skip it; the
    -- host stamps it here.
    if row.path == TEST_MODE_PATH and row.default == nil then row.default = false end
end
NS.RegisterSchemaRows(masterRows)

-- ── Window ── (LibKa0s#98, options-ui: the Window tab after Master controls, before Skin) the fade:
-- every window this addon builds and the two cast lanes fade in on show and out on hide, as do the
-- library's own windows (core/WidgetsSetup.lua registers `general` with the fader). The library's
-- three rows (Options FadeRows) under `general.`, in this addon's words; registered here, so the tab
-- takes its place between Master controls and the Skin tab. The fader reads them at every show and
-- hide, so no row needs a reaction. The fourth, Tool window scale (LibKa0s#167), sizes the library's own
-- windows and carries the library's own reaction, which resizes the open ones. Its tooltip is the library's,
-- composed from TOOL_SCALE (LibKa0s#179): the library windows this addon opens and no others, so an export
-- window or an icon browser added here one day joins the list. masterScale because Master controls hold a
-- Master scale row.
local TOOL_SCALE = {
    windows = { "debugConsole", "copy", "simulator", "performance", "skinPicker" },
    masterScale = true,
}
NS.WINDOW_GROUP = L["Window"]
NS.RegisterSchemaRows(H.FadeRows and H.FadeRows({
    base = "general", page = PAGE, group = NS.WINDOW_GROUP, toolScale = TOOL_SCALE,
    strings = {
        TAB = NS.WINDOW_GROUP,
        FADE = L["Fade windows and displays"],
        FADE_TIP = NS.Compat.ForClient({ "retail" })
            and L["Fade the DPS HUD, the Race window, the Results window, the Combat Sequence window and the cast lanes in when they open and out when they close, instead of showing and hiding them at once."]
            or L["Fade the DPS HUD, the Results window, the Combat Sequence window and the cast lanes in when they open and out when they close, instead of showing and hiding them at once."],
        FADE_IN = L["Fade-in duration (s)"],
        FADE_IN_TIP = L["How long a window or a lane takes to fade in, in seconds. 0 shows it at once."],
        FADE_OUT = L["Fade-out duration (s)"],
        FADE_OUT_TIP = L["How long a window or a lane takes to fade out, in seconds. 0 hides it at once."],
        TOOL_SCALE = L["Tool window scale"],
    },
}) or {})

-- ── Skin ── (skinning-§2/§3, core/SkinSetup.lua) the skin this addon wears, per profile. The tab is
-- the library's O.AppearanceTab, under its own label and key, which draws every `skin.*` row below
-- itself (its choice grids, the Scope's check boxes, the Font and texture dropdowns), so each carries
-- `skipRender`; they stay schema rows so the defaults resolve, every reset reaches them, and
-- `/ct get|set skin.skin` validates against `values`. The global font is the tab's Font dropdown
-- (`skin.font`). The global font scale is this addon's own row, drawn under the library's controls.
--
-- Each onChange applies ONLY its own half (core/SkinSetup.lua says why): the tab and another addon's
-- "Copy to every Ka0s addon" call Skin:SetChoice before they write, so the write is a no-op, and a
-- bare `/ct set` still repaints.
local SKIN = NS.SKIN_TAB_KEY
local SKIN_SPEC = {
    owner = addonName, get = NS.SkinChoice, set = NS.WriteSkinChoice, key = SKIN,
}
local SKIN_TAB = H.AppearanceTab(SKIN_SPEC)
local SD = D.skin

--- A validator for a row whose value is one of `options`' values.
local function oneOf(options)
    return function(v)
        for _, o in ipairs(options) do if o.value == v then return true end end
        return false
    end
end

NS.RegisterSchemaRows({
    { path = "skin.source", page = PAGE, group = SKIN, type = "string", skipRender = true,
      label = L["Skin source"], default = SD.source, values = NS.SKIN_SOURCE_OPTIONS,
      validate = oneOf(NS.SKIN_SOURCE_OPTIONS),
      tooltip = L["Where this addon's look comes from: the Ka0s skin chosen below, or EllesmereUI."],
      onChange = function(v) NS.ApplySkinChoice(v, nil) end },
    { path = "skin.skin", page = PAGE, group = SKIN, type = "string", skipRender = true,
      label = L["Skin"], default = SD.skin, values = NS.SKIN_OPTIONS, validate = oneOf(NS.SKIN_OPTIONS),
      tooltip = L["The Ka0s skin this addon wears. Changes every window and panel right away."],
      onChange = function(v) NS.ApplySkinChoice(nil, v) end },
    -- The Scope's two exceptions (LibKa0s-Skin-1.0 minor 5).
    { path = "skin.ignorePanel", page = PAGE, group = SKIN, type = "bool", skipRender = true,
      label = L["Ignore settings panel"], default = SD.ignorePanel,
      tooltip = L["Keep this addon's settings panel in the game's own look. Its windows still wear the skin."],
      onChange = function(v) NS.ApplySkinIgnore(v, nil) end },
    { path = "skin.ignoreFonts", page = PAGE, group = SKIN, type = "bool", skipRender = true,
      label = L["Ignore fonts"], default = SD.ignoreFonts,
      tooltip = L["Keep every font in this addon as the game draws it. The skin still colors the text."],
      onChange = function(v) NS.ApplySkinIgnore(nil, v) end },
    -- The Font and texture overrides (LibKa0s-Skin-1.0 minor 6): free text, not a list of `values`,
    -- because a media pack may register its keys after this file loads and `/ct set` takes any key;
    -- "" is the skin's own.
    { path = "skin.font", page = PAGE, group = SKIN, type = "string", skipRender = true,
      label = L["Font"], default = SD.font,
      tooltip = L["The font this addon's text uses, over the skin's own. Empty keeps the skin's."],
      onChange = function(v) NS.ApplySkinOverride(v, nil) end },
    { path = "skin.texture", page = PAGE, group = SKIN, type = "string", skipRender = true,
      label = L["Texture"], default = SD.texture,
      tooltip = L["The texture this addon's bars use, over the skin's own. Empty keeps the skin's."],
      onChange = function(v) NS.ApplySkinOverride(nil, v) end },
    -- The Font outline (LibKa0s-Skin-1.0 minor 9, ruling D-06), drawn by the tab as its "Font outline"
    -- dropdown. The library's three modes, in its order, so `/ct set skin.outline` validates them.
    { path = "skin.outline", page = PAGE, group = SKIN, type = "string", skipRender = true,
      label = L["Font outline"], default = SD.outline, values = NS.SKIN_OUTLINE_OPTIONS,
      validate = oneOf(NS.SKIN_OUTLINE_OPTIONS),
      tooltip = L["Where the skin outlines this addon's text: all of it, its HUD text only, or nowhere."],
      onChange = function(v) NS.ApplySkinOutline(v) end },
    -- The first-run skin picker's memory: set when the picker closes, so it shows once per profile.
    -- Drawn by nothing; a reset puts it back to false.
    { path = "skin.pickerSeen", page = PAGE, group = SKIN, type = "bool", skipRender = true,
      label = L["Skin picker seen"], default = SD.pickerSeen,
      tooltip = L["Whether the first-run skin picker was closed on this profile."] },
})

-- The tab keyed by the skin rows' group takes that group's place in the strip and is handed its rows
-- (RenderTabbedSchema's host tab): the library's controls first, then the drawable rows the library
-- does not draw. There are none since *Global font scale* was retired (schema step 13), so the tab is
-- the library's controls alone until a host row joins them.
local LOOK_TAB = {
    key = SKIN, label = SKIN_TAB.label, tooltip = SKIN_TAB.tooltip,
    render = function(ctx, rows)
        H.AppearanceRows(ctx, SKIN_SPEC)
        local own = {}
        for _, r in ipairs(rows or {}) do
            if not r.skipRender then own[#own + 1] = r end
        end
        if #own > 0 then H.RenderRows(ctx, own, nil, nil, { noHeadings = true }) end
    end,
}

-- The page's host tabs, in strip order: Skin in its group's place, Keybindings last
-- (options-ui-§20), drawn from NS.BINDINGS (core/LauncherSetup.lua, Bindings.xml's order).
NS.GENERAL_TABS = { LOOK_TAB, H.KeybindingsTab({ bindings = NS.BINDINGS }) }

-- ── The page ────────────────────────────────────────────────────────────────────────────────────
local function build(mainCategory)
    if not (Settings and Settings.RegisterCanvasLayoutSubcategory) then return nil end
    local ctx = H.CreatePanel("CombatTrailGeneralPanel", L["General"], {
        pageKey         = PAGE,
        defaultsButton  = true,
        -- A page reset (options-ui-§13). Defaults never reaches a key: the game keeps them, not the
        -- profile (options-ui-§20).
        defaultsTooltip = L["Restore every General setting on this profile to its addon default: Master controls, the window fade and the skin."]
            .. " " .. H.KEYBINDS_UNCHANGED,
    })
    ctx.panel.defaultsOnClick = function() H.RestoreDefaults(PAGE, ctx) end
    -- Every page renders through the tabbed renderer, a one-tab page included (options-ui-§13).
    H.SetRenderer(ctx, function(c)
        H.ClearScroll(c)
        H.RenderTabbedSchema(c, PAGE, { [H.MASTER_GROUP] = masterTail }, nil, { tabs = NS.GENERAL_TABS })
    end)
    return Settings.RegisterCanvasLayoutSubcategory(mainCategory, ctx.panel, L["General"])
end

NS.RegisterOptionsPage(PAGE, L["General"], build)
