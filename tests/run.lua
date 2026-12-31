-- tests/run.lua — this addon's load list, lifecycle kick and suite list, on the vendored kit
-- (testing-§1). Run from the repo root: `lua tests/run.lua` (`--list` writes docs/test-cases.md),
-- and `KA0S_KIT_CLIENT=forever lua tests/run.lua` for the WoW Forever profile (clients-§6).

local root = (arg and arg[0] and arg[0]:match("^(.*)/tests/run%.lua$")) or "."
package.path = root .. "/tests/?.lua;" .. package.path

local Kit     = dofile(root .. "/tests/_kit/framework.lua")
local Loader  = dofile(root .. "/tests/_kit/loader.lua")
local mockmod = assert(loadfile(root .. "/tests/wow_mock.lua"))(root)
-- The scripted C_DamageMeter, built on the kit's secret wrappers (`/ct probe` and the meter adapter).
local MockMeter = dofile(root .. "/tests/mock_meter.lua")(Kit)

Loader.addonName = "CombatTrail"

-- The vendored library's files, read out of LibKa0s.xml in its own order rather than remembered:
-- omit one and its module refuses to register, the host takes its stub, and the suite measures the
-- stub -- green, and testing nothing (testing-§9). The floor list below fails loudly if the .xml
-- ever stops naming a module this addon consumes.
local LIB_FILES = Loader.xmlFiles(root .. "/libs/LibKa0s/LibKa0s.xml")
do
    local EXPECTED = {
        "Core.lua", "CorePixel.lua", "Compat.lua", "Env.lua", "Lifecycle.lua", "Bus.lua", "Schema.lua",
        "Pool.lua", "Media.lua", "Widgets.lua", "WidgetsDropdown.lua", "DebugLog.lua",
        "DebugLogDiagnostics.lua", "DebugLogGates.lua", "Slash.lua", "SlashParse.lua", "Launcher.lua",
        "Options.lua", "OptionsRegistry.lua", "OptionsWidgets.lua", "OptionsFlow.lua", "OptionsTabs.lua",
        "OptionsTabbed.lua", "OptionsCombat.lua", "OptionsCompose.lua", "OptionsComposeMaster.lua",
        "OptionsScroll.lua",
        "OptionsKeybinds.lua", "Perf.lua", "PerfSampler.lua", "PerfCommands.lua", "PerfPanel.lua",
        "Sim.lua", "OptionsAppearance.lua", "OptionsSkinPicker.lua", "OptionsSkinPickerRows.lua",
        "OptionsSwitch.lua", "OptionsMedia.lua",
        -- The skin engine core/SkinSetup.lua registers the owner with (skinning-§1).
        "Skin.lua", "SkinOwnerTokens.lua", "SkinDefs.lua", "SkinDefsOthers.lua", "SkinPaint.lua",
        "SkinPaintExtras.lua", "SkinPaintHud.lua", "SkinAceConfirm.lua", "SkinPaintControls.lua",
        "SkinPaintNav.lua",
        "SkinEUI.lua", "SkinAce.lua",
        -- The Insights charts (core/ChartsSetup.lua, Race mode plan Task D2).
        "Charts.lua", "ChartsRender.lua",
        -- The race call-out (core/CalloutSetup.lua, callout plan row C2).
        "Callout.lua", "CalloutRoute.lua", "CalloutSound.lua", "CalloutSettings.lua",
    }
    local present = {}
    for _, path in ipairs(LIB_FILES) do present[path:match("([^/]+)$")] = true end
    local missing = {}
    for _, name in ipairs(EXPECTED) do
        if not present[name] then missing[#missing + 1] = name end
    end
    assert(#missing == 0, "libs/LibKa0s/LibKa0s.xml is missing " .. table.concat(missing, ", "))
end

-- The addon's own files come from the TOC, so this runner cannot drift from what the client loads.
local ADDON_FILES = Loader.tocFiles(root .. "/CombatTrail.toc")

local function rooted(list)
    local out = {}
    for i, rel in ipairs(list) do out[i] = root .. "/" .. rel end
    return out
end

-- THE SKIN LIBRARY'S LOGIN RETRY, SETTLED AS THE CLIENT SETTLES IT. The first RegisterOwner
-- (core/SkinSetup.lua) makes LibKa0s-Skin-1.0's EllesmereUI retry frame, registered for ADDON_LOADED
-- and PLAYER_LOGIN; the client fires PLAYER_LOGIN once, beside OnEnable, and the frame unregisters
-- both. Delivering it there puts the frame where every real session has it.
local function settleSkinLogin(mocks)
    local skinLib = mocks.LibStub("LibKa0s-Skin-1.0", true)
    local retry = skinLib and skinLib.__euiEventFrame
    if retry and retry.__fire then retry:__fire("OnEvent", "PLAYER_LOGIN") end
end

--- The library's shared idle frames (LibKa0s v1.137.0): LibKa0s-Stepper-1.0's idle queue
--- (`__idleFrame`, made on the first WhenIdle job, Options' font preload) and LibKa0s-ForeverDB-1.0's
--- load scheduler (`__loadFrame`, made at file load) hear PLAYER_ENTERING_WORLD until it first fires,
--- then let go of it. Every real session has fired it long before a suite's first action, so it is
--- delivered here to those frames alone (the addon's own PLAYER_ENTERING_WORLD handlers are not
--- run). The idle moment it arms is seconds away and no suite reaches it, so that timer is dropped:
--- the suites see the timer queue they saw before the re-vendor.
local function settleLibraryWorld(mocks)
    local queued = #mocks.__timers
    for major, field in pairs({ ["LibKa0s-Stepper-1.0"] = "__idleFrame", ["LibKa0s-ForeverDB-1.0"] = "__loadFrame" }) do
        local lib = mocks.LibStub(major, true)
        local frame = lib and lib[field]
        if frame and frame.__fire then frame:__fire("OnEvent", "PLAYER_ENTERING_WORLD") end
    end
    for i = #mocks.__timers, queued + 1, -1 do mocks.__timers[i] = nil end
end

--- Mark the skin notice and this profile's first-run picker seen, before the login fuse asks.
local function seenPicker(NS, mocks)
    local O = mocks.LibStub("LibKa0s-Options-1.0", true)
    if not (NS.db and O) then return end
    NS.db.global.skinNotice = O.SKIN_NOTICE_VERSION
    NS.db.profile.skin.pickerSeen = true
end

--- One isolated instance: a fresh mock, a fresh NS, the client's lifecycle.
---   opts.libFiles  the LibKa0s files to load ({} = the library-absent load)
---   opts.mutate    function(mocks) run before anything loads
---   opts.init      false = load the files only (no OnInitialize)
---   opts.enable    false = initialize but do not enable
---   opts.loginPicker  true = the profile has not seen the skin picker, so the login fuse shows it
---   opts.logDrawer    true = the Combat Log drawer opens at each fight's start (the shipped default)
local function loadInstance(opts)
    opts = opts or {}
    local mocks = mockmod.build()
    if opts.mutate then opts.mutate(mocks) end
    -- `_G` inside a loaded chunk is the mocked environment, as in the client it is the one global table.
    mocks._G = Loader.makeEnv(mocks)
    _G.CombatTrailDB, _G.CombatTrailPerfDB = nil, nil
    local NS = {}
    Loader.loadAll(opts.libFiles or LIB_FILES, NS, mocks)
    Loader.loadAll(rooted(ADDON_FILES), NS, mocks)
    if opts.init ~= false then
        local AceAddon = mocks.LibStub("AceAddon-3.0")
        AceAddon:InitializeAddon(NS)                 -- OnInitialize: DB, migrations, latch
        -- The suites start from a player who closed the Combat Sequence drawer and turned the HUD's Open
        -- when a fight starts off (both on by default, owner feedback item 1 and SM-CT-LG22), so a fight
        -- leaves the DPS HUD at the height its own suites pin and opens it at the first hit (modules/Hud.lua);
        -- `logDrawer` keeps the shipped defaults for the drawer's suites.
        if not opts.logDrawer and NS.db then
            NS.db.profile.hud.openOnPull = false
            NS.db.profile.sequence.drawer.shown = false
        end
        if opts.enable ~= false then
            -- The login fuse shows the skin picker (the account's one-time skin notice, else the
            -- first-run picker on an unseen profile), and the picker shown with the HUD hidden turns
            -- test mode on (core/SkinSetup.lua's spec.preview). The suites start from a player who
            -- has seen both on this profile; `loginPicker` keeps them unseen.
            if not opts.loginPicker then seenPicker(NS, mocks) end
            settleSkinLogin(mocks)                   -- PLAYER_LOGIN, to the skin's retry frame
            AceAddon:EnableAddon(NS)                 -- OnEnable: the game events
            settleLibraryWorld(mocks)                -- PLAYER_ENTERING_WORLD, to the library's idle frames
            if mocks.__fireTimers then mocks.__fireTimers() end
        end
    end
    return { NS = NS, mocks = mocks }
end

local shared = loadInstance()

local SUITES = {
    "test_load",
    "test_loadorder",
    "test_locale",
    "test_vendor_sync",
    "test_settings",
    "test_flow_report",
    "test_confirm_combat",
    "test_disabled",
    "test_surface_parity",
    "test_slash",
    "test_lane_casts",
    "test_lane_layout",
    "test_lane_render",
    "test_icon_crop",
    "test_lane_anchor",
    "test_lane_visibility",
    "test_lanes_page",
    "test_probe",
    "test_meter",
    "test_format",
    "test_fight",
    "test_identity",
    "test_dummies",
    "test_cast_codec",
    "test_casts",
    "test_combat_log",
    "test_usage",
    "test_stats",
    "test_loadouts",
    "test_filters",
    "test_bests",
    "test_retention",
    "test_record",
    "test_race_record",
    "test_race_scoring",
    "test_late_ignore",
    "test_buff_seeds",
    "test_race",
    "test_race_resume",
    "test_race_settings",
    "test_report_verbs",
    "test_autoarm",
    "test_race_window",
    "test_race_window_board",
    "test_race_clock",
    "test_perf_nesting",
    "test_countdown",
    "test_callout_settings",
    "test_toast",
    "test_slices",
    "test_hud_states",
    "test_hud_pace",
    "test_hud_chart",
    "test_hud_breakdown",
    "test_hud_appearance",
    "test_figure_boxes",
    "test_hud_page",
    "test_hud_layout",
    "test_hud_sizing",
    "test_hud_static",
    "test_hud_idle_layout",
    "test_hud_race_button",
    "test_log_table",
    "test_log_window",
    "test_log_page",
    "test_sizing",
    "test_results_table",
    "test_results_detail",
    "test_results_log",
    "test_target_level",
    "test_results_sections",
    "test_results_races",
    "test_insights_data",
    "test_insights",
    "test_share",
    "test_timeline",
    "test_timeline_marks",
    "test_compare",
    "test_gear",
    "test_bar_textures",
    "test_title_bar",
    "test_tooltip_place",
    "test_window_chrome",
    -- The minimize mark and the fold (WowAddonStandards#31, MIN-CT).
    "test_minimize",
    "test_grip_lock",
    -- The fade (LibKa0s#98, FF-2): General > Window and every window and lane through the fader.
    "test_fade",
    "test_master",
    "test_usage_edit",
    "test_usage_buffs",
    "test_history_page",
    "test_flush_notes",
    -- How the settings pages read (settings review 2026-12-30).
    "test_settings_words",
    "test_preview",
    "test_sim",
    "test_race_preview",
    "test_sim_race",
    "test_showcase",
    -- One source of sample names: no Sample*/Mock* name outside tests/ (FB2-CTR-01, LibKa0s#104).
    "test_sample_names",
    -- Test mode and the sim draw no real name (LibKa0s#138, kit revision 75).
    "test_real_name",
    "test_bindings",
    "test_diagnostics",
    -- What the log says, and that it builds nothing while off (docs/debug-coverage/).
    "test_debug_coverage",
    "test_skin_surfaces",
    "test_skin_escape",
    "test_docs",
    { name = "test_eol", dir = "tests/_kit/" },
    { name = "test_prose", dir = "tests/_kit/" },
    { name = "test_layout_cap", dir = "tests/_kit/" },
    { name = "test_lizard_sighted", dir = "tests/_kit/" },
    { name = "test_client_globals", dir = "tests/_kit/" },
    { name = "test_toc_paths", dir = "tests/_kit/" },
    -- The diagnostics contract, against this addon's dispatcher (Kit.diagnostics below), and the skin
    -- switch over this addon's painted surfaces (Kit.skinSwitch below, tests/skin_surfaces.lua).
    { name = "test_diagnostics_contract", dir = "tests/_kit/" },
    { name = "test_skin_switch", dir = "tests/_kit/" },
    { name = "test_skin_values", dir = "tests/_kit/" },
    -- No ForeverDB load outside the library's scheduler (LibKa0s#150, kit revision 78).
    { name = "test_foreverdb_loads", dir = "tests/_kit/" },
}

_G.CT_TEST = Kit.expose{
    root             = root,
    NS               = shared.NS,
    mocks            = shared.mocks,
    load             = loadInstance,
    libFiles         = LIB_FILES,
    loadedAddonFiles = ADDON_FILES,
    Loader           = Loader,
    -- T.secret, T.isSecret, T.reveal and T.installSecretValue are Kit.expose's own from kit revision 73
    -- (LibKa0s v1.130.0), so the runner threads none of the simulator through by hand.
    mockMeter        = MockMeter,
}

-- The diagnostics contract runs against THIS addon's dispatcher (debug-logging-§14).
local contractInst
local function contract()
    contractInst = contractInst or loadInstance()
    return contractInst
end
Kit.diagnostics = {
    brand       = "Ka0s Combat Trail",
    dispatch    = function(line) contract().NS.Slash:OnSlash(line) end,
    console     = function() return contract().NS.DebugLog end,
    setDebug    = function(on) contract().NS.State.debug = on and true or false end,
    setDisabled = function(off) contract().NS.SetByPath("general.enabled", not off) end,
}

-- The typed-value gate (skinning-§1): every color, face and texture in the tracked source is one a
-- kit category takes, but for the rows below (each its reason and cause id, or a kit row category).
-- Test kit revision 58 (LibKa0s v1.108.0) reads three- and four-number tables too, which is where this
-- addon keeps its data hues: each named table below is a meaning color (cause MC, skinning-§9's
-- Meaning colors, the owner's ruling of 2026-11-01; the audit's OVERRIDE rows in Ka0sAddonsCommonTasks
-- docs/2026-11-20-SKIN_DEFAULTS_AUDIT/tables/CombatTrail.md), or the bars' Leave (A9).
local DATA_HUE = "a data hue in a named table: the color is the information, the same under every skin"
local VALUE_ROWS = {
    { file = "modules/Results_Timeline.lua", substring = "local DISC =",
      why = "a white disc shape tinted through Style.Vertex, the legend's swatch: a shape, not skin data", cause = "L10" },
    { file = "core/CalloutSetup.lua", substring = "return 1, 1, 1 end", category = "unreachable default",
      why = "the degradation stub's answer: with no Callout library there is no call-out to draw" },
    { file = "core/Constants.lua", substring = "BAR = { 0.36", cause = "A9",
      why = "the spell rows' and the chart's bar fill: skinning-§9 leaves Combat Trail's bar colors" },
    { file = "core/Constants.lua", substring = "PET = { 0.24", cause = "A9",
      why = "the pet's rows' bar fill: Combat Trail's bar colors, and pet spells in green (spec §6)" },
    { file = "core/Constants.lua", substring = "PLAYER_LINE = {", cause = "MC",
      why = "the caster colors, player and pet, on icon edges and timeline ticks (the owner's v0.2 feedback)" },
    { file = "core/Constants.lua", substring = "THIS_BAR = {", cause = "MC",
      why = "this fight gold and the other side blue on the compare's bars (the owner's v0.2 feedback)" },
    { file = "core/Constants.lua", substring = "THIS_TEXT = {", cause = "MC",
      why = "this fight gold and the best blue as text (the owner's v0.2 feedback)" },
    { file = "core/Constants.lua", substring = "PACE = {", cause = "SD-SK-CT",
      why = "the Pace line swatch's default, drawn only while hud.chart.bestColorFromSkin is off (R-2)" },
    { file = "modules/Hud_Appearance.lua", substring = "local NONE =", category = "unreachable default",
      why = "a swatch with no shipped default, which every schema row has (defaults/Profile.lua)" },
    { file = "modules/Hud_Chart.lua", substring = "Chart.BUZZER =", cause = "MC", why = DATA_HUE },
    { file = "modules/ProbeCurve.lua", substring = "local PLAYER = {", cause = "SD-AUDIT",
      why = "/ct probe's trial colors, handed to a hidden StatusBar no player sees" },
    { file = "modules/ProbeCurve.lua", substring = "local PET = {", cause = "SD-AUDIT",
      why = "/ct probe's trial colors, handed to a hidden StatusBar no player sees" },
    { file = "modules/Results_Loadout.lua", substring = "Loadout.LINK_COLOR =", cause = "MC",
      why = "the client's talent link color, what another player's chat draws the link in" },
    { file = "modules/Results_Timeline.lua", substring = "Timeline.CORRIDOR =", cause = "MC", why = DATA_HUE },
    { file = "modules/Style.lua", substring = "Style.TINT_FILL_A, Style.CHIP_EDGE_A", category = "not a color",
      why = "three alphas a chip's tint is drawn at, not a color" },
}
for _, sub in ipairs({ "RD.CYAN =", "RD.VIOLET =", "RD.IGNORED =" }) do
    VALUE_ROWS[#VALUE_ROWS + 1] = { file = "modules/Results_RaceDetail.lua", substring = sub, cause = "MC", why = DATA_HUE }
end
for _, sub in ipairs({ "[30]  =", "[60]  =", "[120] =", "[180] =", "[300] =", "Races.LENGTH_NEUTRAL =",
    "single     =", "cleave     =", "dungeoneer =", "boss       =", "pvp        =", "other      =",
    "incomplete = {", "died       = {" }) do
    VALUE_ROWS[#VALUE_ROWS + 1] = { file = "modules/Results_Races.lua", substring = sub, cause = "MC", why = DATA_HUE }
end
for _, kind in ipairs({ "raid", "dungeon", "mplus", "delve", "bg", "arena", "world", "dummy", "scenario" }) do
    VALUE_ROWS[#VALUE_ROWS + 1] = { file = "modules/Results_Table.lua", substring = ("    %-8s = {"):format(kind),
                                    cause = "MC", why = DATA_HUE }
end
VALUE_ROWS[#VALUE_ROWS + 1] = { file = "modules/Results_Table.lua", substring = "Tbl.CONTENT_NEUTRAL =", cause = "MC",
                                why = DATA_HUE }
Kit.skinValues = { root = root, rows = VALUE_ROWS }

-- The skin-switch test's painted surfaces (skinning-§1): one per window, tests/test_skin_surfaces.lua
-- holds the coverage.
Kit.skinSwitch = dofile(root .. "/tests/skin_surfaces.lua")(_G.CT_TEST)

Kit.run{ dir = root .. "/tests/", suites = SUITES }
