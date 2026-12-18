local addonName, NS = ...
-- core/PerfSetup.lua — NS.Perf, the one performance-harness instance from LibKa0s-Perf-1.0
-- (performance-§1); the reserved `perf` verb in settings/Slash.lua drives it.

local lib = LibStub and LibStub("LibKa0s-Perf-1.0", true)

if not lib then
    -- Degrade, never error: the gate, the sink and what the slash layer touches.
    NS.Perf = {
        on        = false,
        suspended = false,
        Note      = function() end,
        Open      = function() end,
        Close     = function() end,
        OnCommand = function()
            return { NS.LIBKA0S_MISSING .. ", so performance measurement is unavailable." }
        end,
    }
    return
end

NS.Perf = lib:New({
    name      = addonName,
    addonName = addonName,
    title     = NS.BRAND_SHORT,  -- the plain name: a title bar reads no "Ka0s" (WT-CT)
    slash     = NS.SLASH_CMD,
    sv        = "CombatTrailPerfDB",  -- declared in the TOC (toc-file-§2)
    version   = NS.Version(),
    -- Declared in report order, each in the task that adds its real bracket: the lanes' cast event
    -- and OnUpdate, the fight watchers and the HUD's live read (plan milestones 1 to 3). `within` is
    -- the parent a bucket usually runs inside (performance-§3), and each call site passes the parent
    -- it actually ran inside, or `false` at top level, so a bucket with two homes reads observedMixed
    -- (PF-CT-03, the 2026-12-10 captures' Action 1). laneRender declares none: its OnUpdate is top
    -- level and its push runs inside laneCast, and both call sites say so.
    buckets = {
        { key = "laneCast" },        -- every UNIT_SPELLCAST_* a lane hears, in modules/LaneCasts.lua
        { key = "laneRender" },      -- each lane's OnUpdate frame and push, in modules/LaneRender.lua
        { key = "probe" },           -- the armed probe's cast and combat events, in modules/Probe.lua
        { key = "meter", within = "slices" },  -- the live read of the player's and the pet's sources, in modules/Meter.lua (inside slices or hud)
        { key = "fight" },           -- every combat, encounter and meter event, in modules/Watchers.lua
        { key = "fightStart", within = "fight" },      -- FIGHT_STARTED's receivers (the pull, a split), in modules/Fight.lua (PF-CT-02)
        { key = "loadout", within = "fightStart" },    -- the pull's talent and gear-set snapshot, in modules/Loadouts.lua (PF-CT-02)
        { key = "firstHit", within = "fight" },        -- FIGHT_FIRST_HIT's receivers (a race's clock starting), in modules/Fight.lua (PF-CT-02)
        { key = "race" },            -- every race event (regen, death, meter update, cast), in modules/RaceWatchers.lua
        { key = "autoArm" },         -- auto-show's and auto-arm's target and nameplate events, in modules/AutoArm.lua
        { key = "casts", within = "laneCast" },  -- each cast the fight record keeps, in modules/Casts.lua
        { key = "combatLog" },       -- every aura (and its diff), death and target change the Combat Sequence hears, in modules/CombatLog.lua
        { key = "slices" },          -- the damage chart's once-a-step live read, in modules/Slices.lua (holds meter)
        { key = "hud", within = "raceClock" },         -- the HUD's live read and redraw on each beat (hud.refreshRate), in modules/Hud.lua (holds meter; its own beat is top level)
        { key = "hudRender", within = "hud" },         -- the redraw alone (render()) inside each HUD beat, in modules/Hud.lua (PF-CT-01)
        { key = "hudCasts", within = "hudRender" },    -- the beat's once-a-second cast read for the chart's icons, in modules/Hud.lua (PF-CT-02)
        { key = "raceWindow", within = "raceClock" },  -- the Race window's redraw on the race beat and its events, in modules/RaceWindow.lua (no meter read; its events are top level)
        { key = "raceClock" },       -- each race beat, in modules/RaceClock.lua (holds the HUD's read and redraw and the Race window's)
    },
    -- The latch the capture's suspended arm takes its `perf` hold on. suspend/resume are NOT passed:
    -- the latch's standDown/standUp (core/LifecycleSetup.lua) are the one teardown.
    lifecycle = NS.lifecycle,
    log = function(line)
        if NS.DebugLog and NS.DebugLog.Add then NS.DebugLog:Add("Perf", line) else NS.Print(line) end
    end,
    print   = function(line) NS.Print(line) end,
    showLog = function()
        if NS.DebugLog and NS.DebugLog.Show and not NS.DebugLog:IsShown() then NS.DebugLog:Show() end
    end,
    -- No `decorate`: the library draws the step panel's close control from addonName itself
    -- (performance-§4, anti-pattern #65).
})
