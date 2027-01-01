local addonName, NS = ...
-- core/CombatTrail.lua — AceAddon registration, the lifecycle kick, and the host handlers the
-- launcher, the key bindings and the slash verbs share.

local L = NS.L

local addon = LibStub("AceAddon-3.0"):NewAddon(NS, addonName, "AceEvent-3.0", "AceTimer-3.0", "AceConsole-3.0")
NS.addon = addon

-- AceConsole's embed stamped its own :Print over NS.Print; reclaim the tagged printer every settings
-- file captured (architecture-§2: the SAME function object as NS.Util.print).
NS.Print = NS.Util.print

function NS:OnInitialize()
    self:InitDB()
    -- Before anything reads NS.db.profile (savedvariables-§1).
    self:RunMigrations()
    -- The skin the active profile names (core/SkinSetup.lua), right after the store exists: the owner
    -- registered at file load, before AceDB, and has worn the client's default skin since. Before any
    -- page or window is built, so the first paint is already the profile's skin.
    NS.ApplySkinChoice()
    -- The stored switch takes its hold before OnEnable runs, so a disabled login registers nothing.
    NS.SyncEnabledHold()
    NS.Launcher:Register()
    -- EAGER category registration; the page bodies stay lazy (options-ui-§1/§5).
    NS.CreateOptionsPanel()
    NS.Slash:Register()
end

function NS:OnEnable()
    if NS.IsStoodDown() then return end
    NS.RegisterGameEvents()
    -- A race a /reload cut off, carried on once the meter is primed (modules/Race.lua, Task B2).
    if NS.Race then NS.Race.Resume() end
    -- The first-run skin picker (core/SkinSetup.lua), once per session on a profile that has not
    -- closed it: two seconds in, off the login spike, on an AceTimer the stand-down cancels. The
    -- stored skin was applied in OnInitialize; in combat the show holds for PLAYER_REGEN_ENABLED.
    addon:ScheduleTimer(function() NS.MaybeShowSkinPicker() end, 2)
end

-- ── Game events ─────────────────────────────────────────────────────────────────────────────────
-- Built from CURRENT settings every time, which is what lets a stand-up after a setting changed while
-- disabled come back with the right set (slash-commands-§7 step 9). The scaffold watches nothing yet:
-- the lanes, the fight watchers and the HUD each register their own events for the state they are in
-- (plan milestones 1 to 3), and add here only what the addon object itself must hear.
function NS.RegisterGameEvents()
    -- The lanes' cast events, for the lanes switched on (modules/LaneCasts.lua).
    if NS.LaneCasts then NS.LaneCasts.Sync() end
    -- The lanes' Edit Mode callbacks and their visibility rules' events (modules/LaneAnchor.lua,
    -- modules/LaneVisibility.lua), before the frames that read both.
    if NS.LaneAnchor then NS.LaneAnchor.Sync() end
    if NS.LaneVisibility then NS.LaneVisibility.Sync() end
    -- General visibility's combat edges, for a combat mode (NS.Master, below).
    NS.Master.Sync()
    -- The lanes' frames, built and styled from the current settings (modules/LaneRender.lua).
    if NS.LaneRender then NS.LaneRender.Sync() end
    -- The meter's session list, read once as the baseline a new fight's session is told apart from
    -- (modules/Meter.lua). It registers nothing.
    if NS.Meter then NS.Meter.Prime() end
    -- WoW Forever's talent trees, read once out of combat as the last plain read a sealed in-combat
    -- snapshot keeps (modules/Identity.lua). It registers nothing.
    if NS.Identity then NS.Identity.Prime() end
    -- The fight watchers' events for the fight state machine's current state (modules/Watchers.lua).
    if NS.Watchers then NS.Watchers.Sync() end
    -- The race's events for the race's current state, Retail only (modules/RaceWatchers.lua).
    if NS.RaceWatchers then NS.RaceWatchers.Sync() end
    -- Auto-show and auto-arm near a training dummy: their target and nameplate events, for the rules
    -- on, with Race mode on, on Retail (modules/AutoArm.lua).
    if NS.AutoArm then NS.AutoArm.Sync() end
    -- The equipment recon's events, and one recon now: at login and every stand-up, whatever the gear
    -- became while the addon was not watching is interned as the current set (modules/Loadouts.lua).
    if NS.Loadouts then NS.Loadouts.Sync() end
    -- The stored fights' purge, at login and every stand-up, and its daily timer (modules/Retention.lua).
    if NS.Retention then NS.Retention.Sync() end
    -- The DPS HUD registers nothing with the client; "always" opens it at login and every stand-up
    -- (modules/Hud.lua).
    if NS.Hud then NS.Hud.Sync() end
end

-- ── Host handlers ───────────────────────────────────────────────────────────────────────────────
-- ONE handler per act, shared by every surface that performs it: the launcher menu, the key binding
-- and the slash verb. Each refuses through the one hold-aware helper while stood down.

local function refused()
    local line = NS.StoodDownRefusal()
    if line then NS.Print(line) return true end
    return false
end

local function notBuilt()
    NS.Print(L["That part of Combat Trail is not built yet."])
    return false
end

-- The modules with a frame the player places: each is reached at CALL time and joins in the task
-- that builds it (the lanes, the DPS HUD and the Results window, plan milestones 1, 3 and 4; the
-- Race window, race plan Task C1, Retail only; the new-best toast, Task C2, whose Reset position clears
-- the place its sample was dragged to; the detached Combat Sequence window, whose lock already reads
-- `general.locked` in its own Refresh, so it carries ResetPosition alone). A module carries
-- `SetLocked(locked)` and `ResetPosition()`; eachPlaced skips a method a module does not carry.
-- The lanes lock apart (owner feedback item 15): `general.locked` skips them, and their own
-- `general.lanesLocked` reaches them alone (NS.ApplyLanesLocked). Reset position still moves them.
local PLACED = { "Lanes", "Hud", "RaceWindow", "BestToast", "Results", "LogWindow" }
local OWN_LOCK = { Lanes = true }

local function eachPlaced(method, ...)
    for _, name in ipairs(PLACED) do
        local m = NS[name]
        if m and m[method] and not (method == "SetLocked" and OWN_LOCK[name]) then m[method](...) end
    end
end

--- Left-click on the launcher and the `config` verb: the settings panel (launcher-§2).
function NS.OpenSettings()
    return NS.OpenOptionsPanel()
end

--- The `general.locked` row's reaction: every placed frame but the lanes locks or unlocks with it.
function NS.ApplyLocked(locked)
    eachPlaced("SetLocked", locked == true)
end

--- The `general.lanesLocked` row's reaction (`/ct lanes lock|unlock|toggle`): the lanes alone.
function NS.ApplyLanesLocked(locked)
    if NS.Lanes and NS.Lanes.SetLocked then NS.Lanes.SetLocked(locked == true) end
end

--- The launcher's Locked entry: flip the row through the seam, so its reaction runs.
function NS.ToggleLock()
    if refused() then return false end
    return NS.SetByPath("general.locked", NS.GetSetting("general.locked") ~= true)
end

--- Master controls' Reset position: every placed frame back to where it started.
function NS.ResetPositions()
    eachPlaced("ResetPosition")
end

--- The `general.hudInCombat` row's reaction: the HUD re-decides whether combat opens it.
function NS.OnHudInCombatChanged()
    if NS.Hud and NS.Hud.Refresh then NS.Hud.Refresh() end
end

--- The launcher's Show window entry and the HUD key: show or hide the DPS HUD (Hud.Toggle: a close
--- takes an open Race window with it; an open is the HUD's alone, but near a training dummy with
--- auto-show on it opens the Race window too).
function NS.ToggleHud()
    if refused() then return false end
    if not (NS.Hud and NS.Hud.Toggle) then return notBuilt() end
    NS.Hud.Toggle()
    return true
end

function NS.IsHudShown()
    return NS.Hud ~= nil and NS.Hud.IsShown ~= nil and NS.Hud.IsShown() == true
end

--- The Race window's words, by the act each one asks of it.
local RACE_WINDOW_ACT = { show = "Show", hide = "Hide", toggle = "Toggle" }

--- `/ct race show|hide|toggle` (Race mode, Retail): show, hide or toggle the Race window (Task C1's
--- NS.RaceWindow). With Race mode off it does nothing and says why in one line (spec §8).
--- @param how string  "show" | "hide" | "toggle"
function NS.SetRaceWindowShown(how)
    if refused() then return false end
    if not NS.RaceMode.On() then
        NS.Print(L["Race mode is off. Turn it on at the top of the Race mode settings page."])
        return false
    end
    local W = NS.RaceWindow
    local act = W and W[RACE_WINDOW_ACT[how] or "Toggle"]
    if not act then return notBuilt() end
    act()
    return true
end

--- `/ct race toggle`: show or hide the Race window.
function NS.ToggleRaceWindow()
    return NS.SetRaceWindowShown("toggle")
end

--- The Results window key and `/ct results`: show or hide the Results window.
function NS.ToggleResults()
    if refused() then return false end
    if not (NS.Results and NS.Results.Toggle) then return notBuilt() end
    NS.Results.Toggle()
    return true
end

-- ── the lanes key ───────────────────────────────────────────────────────────────────────────────
-- The Toggle lanes key writes each lane's Enable row through the seam, so the Lanes page, `/ct lane`
-- and the CLI read what the key did. Off remembers which lanes were on, for this session only, so the
-- key brings back exactly those; with no memory (both were off), it turns both on.

local LANE_KEYS = { "player", "pet" }
local lanesWereOn   -- { [laneKey] = true } while the key holds the lanes off, else nil

local function laneOn(key)
    return NS.GetSetting("lanes." .. key .. ".enabled") ~= false
end

--- The Toggle lanes key: every lane that is on goes off, or the lanes the key turned off come back.
function NS.ToggleLanes()
    if refused() then return false end
    local on = {}
    for _, key in ipairs(LANE_KEYS) do
        if laneOn(key) then on[key] = true end
    end
    if next(on) then
        lanesWereOn = on
        for key in pairs(on) do NS.SetByPath("lanes." .. key .. ".enabled", false) end
        NS.Print(L["The lanes are off. Press the key again to bring them back."])
    else
        local back = lanesWereOn or { player = true, pet = true }
        lanesWereOn = nil
        for _, key in ipairs(LANE_KEYS) do
            if back[key] then NS.SetByPath("lanes." .. key .. ".enabled", true) end
        end
        NS.Print(L["The lanes are on."])
    end
    return true
end

-- ── Test mode and Sim mode ──────────────────────────────────────────────────────────────────────
-- Session state, never stored (preview-mode): modules/Preview.lua owns the switch and its end
-- conditions, modules/Sim.lua the sim's grammar and its step window. The Master controls' boxes, the
-- launcher's entries and the verbs all read and write through these names, so the three agree.

function NS.IsTestMode()
    return NS.Preview.Mode() == "test"
end

--- The Test mode row's own set: start or stop test mode (a start takes the options queued for it:
--- `/ct test race`'s, modules/Preview.lua TestRace). It takes a value: false ends test mode and nothing
--- else, so Reset all settings (the row's default, LibKa0s OptionsComposeMaster minor 2) or a
--- `/ct set general.testMode false` leaves a running sim alone, and says nothing while test mode is off.
function NS.SetTestMode(on)
    if on then NS.Preview.Start() elseif NS.IsTestMode() then NS.Preview.Stop() end
end

--- `/ct test` and the launcher's Test mode entry: through the row's write seam, so the box follows.
function NS.ToggleTestMode()
    if refused() then return false end
    return NS.SetByPath("general.testMode", not NS.IsTestMode())
end

--- `/ct test race [idle|armed|running|result]` (Race mode, Retail): test mode holding a sample race.
function NS.TestRace(word)
    if refused() then return false end
    return NS.Preview.TestRace(word)
end

--- `/ct test notree` (WoW Forever, test-sim 2026-12-14 TS-3): test mode's fight read with no talent tree.
function NS.TestNoTree()
    if refused() then return false end
    return NS.Preview.TestNoTree()
end

--- `/ct test merged` (test-sim 2026-12-31 TS-2): test mode's fight with the pet's damage folded in.
function NS.TestMerged()
    if refused() then return false end
    return NS.Preview.TestMerged()
end

--- Whether Sim mode reads on: the sim's step window shown or a sim running (modules/Sim.lua).
function NS.IsSimMode()
    return NS.Sim.IsOn()
end

--- The launcher's Sim mode entry and the Master controls' Sim mode box: the one act.
function NS.ToggleSim()
    if refused() then return false end
    return NS.Sim.Toggle()
end

--- `/ct sim [line]`: the library's sim grammar (modules/Sim.lua Sim.RunVerb).
function NS.RunSimVerb(line)
    if refused() then return false end
    return NS.Sim.RunVerb(line)
end

-- ── Master controls' display rows ───────────────────────────────────────────────────────────────
-- General visibility, Master scale and Master opacity (options-ui-§15, CT-7): addon-wide, stored at
-- `general.visibility`, `general.scale` and `general.alpha`, written through NS.SetByPath like every
-- row. The scale and the opacity MULTIPLY each window's own (the lanes', the DPS HUD's and what docks
-- to it, the Combat Sequence window's, the Results window's and its followers'): the per-instance
-- settings stay on their pages and are not conflated with these. The visibility GATES the displays
-- (the lanes, the DPS HUD and the Race window that follows it, the detached Combat Sequence window):
-- each one's own show decision asks NS.Master.Shows(), so a window the gate hides is still wanted and
-- comes back when the gate opens. The Results window and what opens over it are opened by the player
-- and are not gated. Test mode and the sim show the displays whatever the gate says (preview-mode).
--
-- PLAYER_REGEN_DISABLED / _ENABLED are heard on an AceEvent target only while the visibility is a
-- combat mode and the addon stands (events-frames-taint-§1, performance); the stand-down drops them
-- and the stand-up rebuilds them from the current setting.

local Master = {}
NS.Master = Master

local COMBAT_MODES = { inCombat = true, outOfCombat = true }
local masterEvents          -- the AceEvent target, built on first use
local masterHeard = {}      -- event -> true while registered
local masterCombat = false  -- between PLAYER_REGEN_DISABLED and PLAYER_REGEN_ENABLED

local function masterNumber(path, lo, hi)
    local v = NS.Secrets.PlainNumber(NS.GetSetting(path)) or 1
    return math.min(hi, math.max(lo, v))
end

--- Master scale, 0.5 to 2: every window multiplies its own scale by it.
function Master.Scale() return masterNumber("general.scale", 0.5, 2) end

--- Master opacity, 0 to 1: every window multiplies its own opacity by it.
function Master.Alpha() return masterNumber("general.alpha", 0, 1) end

--- Whether General visibility lets the displays show now.
function Master.Shows()
    if NS.Preview and NS.Preview.IsActive() then return true end
    local mode = NS.GetSetting("general.visibility")
    if mode == "never" then return false end
    if mode == "inCombat" then return masterCombat end
    if mode == "outOfCombat" then return not masterCombat end
    return true
end

-- The displays re-decide whether they show (a combat edge, the visibility row).
local function refreshShown()
    if NS.Hud and NS.Hud.Refresh then NS.Hud.Refresh() end
    if NS.LogWindow and NS.LogWindow.Refresh then NS.LogWindow.Refresh() end
    if NS.LaneVisibility and NS.LaneVisibility.Refresh then NS.LaneVisibility.Refresh() end
end

--- Whether the player is in combat now, read off the client (each answer taken only as plain).
function Master.InCombatNow()
    if type(InCombatLockdown) == "function" and InCombatLockdown() == true then return true end
    if type(UnitAffectingCombat) ~= "function" then return false end
    return NS.Secrets.PlainTruth(UnitAffectingCombat("player"))
end

local function onCombat(event)
    masterCombat = event == "PLAYER_REGEN_DISABLED"
    refreshShown()
end

--- Register the combat edges for a combat mode while the addon stands; nothing otherwise.
function Master.Sync()
    local want = COMBAT_MODES[NS.GetSetting("general.visibility")] == true and not NS.IsStoodDown()
    if want == (next(masterHeard) ~= nil) then return end
    -- Starting to listen: where combat stands now, read once (the edges keep it from here).
    if want then masterCombat = NS.Master.InCombatNow() end
    masterEvents = masterEvents or LibStub("AceEvent-3.0"):Embed({})
    for _, event in ipairs({ "PLAYER_REGEN_DISABLED", "PLAYER_REGEN_ENABLED" }) do
        if want then
            -- Through the per-name refusal record like every non-unit name (events-frames-taint-§1).
            masterHeard[event] = NS.SafeRegisterEvent(masterEvents, event, onCombat, NS.rejectedEvents) or nil
        else
            masterEvents:UnregisterEvent(event)
            masterHeard[event] = nil
        end
    end
end

--- The stand-down: every registration goes.
function Master.Suspend()
    if masterEvents then masterEvents:UnregisterAllEvents() end
    masterHeard = {}
end

--- The stand-up: rebuilt from the current setting.
Master.Resume = Master.Sync

--- The three rows' reaction, and a profile switch, copy or reset's (NS.OnProfileChanged): the events follow the visibility, every window
--- re-applies its scale and opacity, and the displays re-decide.
function Master.Changed()
    Master.Sync()
    if NS.IsStoodDown() then return end
    if NS.HudAppearance and NS.HudAppearance.Changed then NS.HudAppearance.Changed() end
    if NS.Results and NS.Results.ApplyScale then NS.Results.ApplyScale() end
    if NS.LaneRender and NS.LaneRender.Apply then
        for _, key in ipairs(LANE_KEYS) do NS.LaneRender.Apply(key) end
    end
    refreshShown()
end

--- Whether `event` is registered now (the suite's seam).
function Master.__registered(event) return masterHeard[event] == true end
