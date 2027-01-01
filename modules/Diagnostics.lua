local _, NS = ...
-- modules/Diagnostics.lua — this addon's sections of `/ct diagnostics` (debug-logging-§14, plan Task
-- 5.2), ported from DPS Race @045f479 and cut to Combat Trail's state. The library writes the markers,
-- the identity header (brand, version, client build, locale, the running LibKa0s minors, the state
-- flags), the per-section pcall and the cap; core/DebugLogSetup.lua hands it these sections at RUN
-- time, so this file loads with the modules.
--
-- READ STATE, NEVER ACT: no hold, no event, no timer, no write, safe in combat. Each section reads
-- through the modules' own query and Diagnose functions. `out:add` formats %s-only and runs every
-- argument through safeToString, so the values go in RAW. While stood down a runtime section says so
-- in one line and reads nothing; the stored settings and the store's counts still print.
--
-- RACE MODE (Retail, race plan Task E1): a `race` section after the fight's, absent on WoW Forever
-- (clients-§4): the race state, its fight and session, the pending races (db.global.pendingRaces), the
-- race boards held, the Race window, the countdown and the sample race. The toast's line is in the
-- windows section, on both clients.

NS.Diagnostics = NS.Diagnostics or {}
local Diag = NS.Diagnostics

local function stoodDown()
    local LC = NS.lifecycle
    return LC ~= nil and LC:IsDown()
end

-- One line for a runtime section while stood down; true when it wrote it.
local function down(out)
    if not stoodDown() then return false end
    out:add("Diag", "stood down: runtime state released")
    return true
end

local function onOff(v) return v and "on" or "off" end

local function identity(out)
    local db, LC = NS.db, NS.lifecycle
    local g = db and db.global
    out:add("Diag", "schema stored=%s code=%s fightFormat=%s", g and g.schemaVersion, NS.SCHEMA_VERSION,
        NS.Recorder.CT_SCHEMA)
    out:add("Diag", "profile=%s", db and db:GetCurrentProfile())
    out:add("Diag", "enabled=%s stoodDown=%s", NS.GetSetting("general.enabled"), LC and LC:IsDown())
    out:joined("Diag", "holds", LC and LC:Holds() or {})
end

local function settings(out)
    out:nonDefaults(NS.Schema, function(row) return NS.GetSetting(row.path) end, nil, nil,
        { always = { "general.enabled" } })
end

-- The store: stored configuration, so it prints stood down too.
local function store(out)
    -- The size from the cache (Retention.StoreBytes): a cold store is counted in steps, never in the
    -- report's frame, and the line says so; the next report reads the figure.
    local bytes = NS.Retention.StoreBytes()
    out:add("Diag", "fights stored=%s loadouts=%s gearSets=%s bytes~%s", NS.Recorder.Count(),
        NS.Loadouts.Count(), NS.Loadouts.GearCount(), bytes or "counting (ask again)")
end

local function lanes(out)
    out:add("Diag", "lanes player=%s pet=%s", onOff(NS.GetSetting("lanes.player.enabled") ~= false),
        onOff(NS.GetSetting("lanes.pet.enabled") ~= false))
    if down(out) then return end
    local casts = NS.LaneCasts.Diagnose()
    out:add("Diag", "cast events=%s listeners=%s", casts.registered, casts.listeners)
    for _, key in ipairs(NS.LaneCasts.LANES) do
        local frame = NS.LaneRender.Frame(key)
        local shown, _, why = NS.LaneVisibility.Decide(key)
        out:add("Diag", "lane %s shown=%s decides=%s why=%s icons=%s mode=%s unlocked=%s", key,
            frame ~= nil and frame:IsShown(), shown, why or "none", NS.LaneRender.Count(key),
            NS.GetSetting("lanes." .. key .. ".anchor.mode"), NS.LaneAnchor.IsUnlocked())
    end
end

local function fight(out)
    if down(out) then return end
    local cur = NS.Fight.Current()
    -- The meter's own words when it is off: "false (<why>)".
    local meter, why = NS.Meter.IsAvailable()
    if why ~= nil then meter = ("%s (%s)"):format(tostring(meter), NS.SafeToString(why)) end
    out:add("Diag", "fight state=%s id=%s session=%s meter=%s chart fights=%s", NS.Fight.State(),
        cur and cur.id, cur and cur.sessionID, meter, NS.Slices.Held())
    out:add("Diag", "probe armed=%s", NS.Probe.IsArmed())
    -- The Combat Sequence's capture (#11, CSEQ-1): whether its events are registered now (only while a
    -- fight is open), the events the client refused this session (UNIT_AURA, PLAYER_DEAD and
    -- PLAYER_TARGET_CHANGED; never UNIT_COMBAT; docs/midnight-quirks.md and docs/forever-quirks.md) and
    -- the lines heard this session.
    local log = NS.CombatLog.Diagnose()
    out:add("Diag", "combat sequence registered=%s refused=%s lines=%s", log.registered,
        #log.refused > 0 and table.concat(log.refused, ",") or "none", log.lines)
    -- Its aura tally since the last fight's capture began (R5-CT-03, CombatLog's THE AURA TALLY): what
    -- UNIT_AURA brought and why each aura drew no line. Run after a fight, before the next pull.
    -- sealedUnit: events dropped because their unit could not be read plain; full: isFullUpdate plainly
    -- true; sealedFull: isFullUpdate sealed (R5-CT-05); raised: the filter walks a raising read stopped
    -- (each stops at its first raise), never the reads.
    local a = log.auras
    out:add("Diag", "combat sequence aura events player=%s target=%s sealedUnit=%s info=%s none=%s full=%s"
        .. " sealedFull=%s sealedInfo=%s", a.evPlayer, a.evTarget, a.evSealedUnit, a.info, a.none, a.full,
        a.sealedFull, a.sealedInfo)
    out:add("Diag", "combat sequence aura gains seen=%s lined=%s sealedTable=%s sealedInstance=%s sealedSpell=%s"
        .. " sealedSource=%s notYours=%s targetBuff=%s", a.gainSeen, a.gainLined, a.gainSealedTable,
        a.gainSealedInstance, a.gainSealedSpell, a.gainSealedSource, a.gainNotYours, a.gainTargetBuff)
    out:add("Diag", "combat sequence aura losses seen=%s lined=%s unknown=%s sealed=%s walks complete=%s"
        .. " incomplete=%s raised=%s unreadable=%s", a.lossSeen, a.lossLined, a.lossUnknown, a.lossSealed,
        a.walkComplete, a.walkIncomplete, a.walkRaised, a.walkUnreadable)
end

local function windows(out)
    if down(out) then return end
    local hud = NS.Hud.Diagnose()
    out:add("Diag", "hud state=%s body=%s pinned=%s locked=%s opened by=%s closed because=%s", hud.state, hud.body,
        hud.pinned, hud.locked, hud.openedBy, hud.closedWhy or "not closed")
    local lw = NS.LogWindow.Diagnose()
    out:add("Diag", "log home=%s window shown=%s ticking=%s", NS.HudLog.Home(), lw.shown, lw.ticking)
    local results = NS.Results.Diagnose()
    out:add("Diag", "results shown=%s rows=%s selected=%s detail=%s tab=%s view=%s source=%s", results.shown,
        results.rows, results.selected, results.detailOpen, results.tab, results.look, results.source)
    local tl = NS.ResultsTimeline.Diagnose()
    out:add("Diag", "timeline shown=%s rows=%s zoom=%s", tl.shown, tl.rows, tl.zoom)
    out:add("Diag", "compare shown=%s gear shown=%s", NS.ResultsCompare.IsShown(), NS.ResultsGear.IsShown())
    local toast = NS.BestToast.Diagnose()
    out:add("Diag", "toast shown=%s waiting=%s key=%s", toast.shown, toast.waiting, toast.key)
end

-- The pending races (one slot per character) and the race boards the store's bests hold.
local function pendingCount()
    local g = NS.db and NS.db.global
    local n = 0
    for _ in pairs(g and type(g.pendingRaces) == "table" and g.pendingRaces or {}) do n = n + 1 end
    return n
end

local function raceBoards()
    local n = 0
    for key in pairs(NS.Bests.Board()) do
        if tostring(key):find("|race:", 1, true) then n = n + 1 end
    end
    return n
end

local function race(out)
    if down(out) then return end
    local R = NS.Race
    local f = R.Fight()
    out:add("Diag", "race state=%s mode=%s fight=%s session=%s pending=%s boards=%s", R.State(),
        onOff(NS.RaceMode.On()), f and f.id, f and f.sessionID, pendingCount(), raceBoards())
    local w = NS.RaceWindow.Diagnose()
    out:add("Diag", "race window shown=%s body=%s attached=%s side=%s matched=%s", w.shown, w.body, w.attached,
        w.side, w.matched)
    out:add("Diag", "race beat on=%s", NS.RaceClock.Diagnose().on)
    local c = NS.Countdown.Diagnose()
    out:add("Diag", "countdown shown=%s scheduled=%s owner=%s", c.shown, c.scheduled, c.owner)
    local sample = NS.RaceSample.Diagnose()
    out:add("Diag", "race sample=%s state=%s live=%s", sample.on, sample.state, sample.live)
    local auto = NS.AutoArm.Diagnose()
    out:add("Diag", "auto-arm events=%s plates=%s session=%s armed=%s", auto.events, auto.plates, auto.session,
        auto.armed)
end

local function preview(out)
    if down(out) then return end
    local p = NS.Preview.Diagnose()
    out:add("Diag", "test active=%s mode=%s phase=%s scenario=%s ticking=%s", p.active, p.mode, p.phase,
        p.scenario, p.ticking)
end

local function rejected(out)
    out:list("Diag", "rejected events", NS.rejectedEvents or {})
end

--- The sections, in report order (debug-logging-§14's content order: identity, settings, domain
--- state, rejected events).
function Diag.Sections()
    local out = {
        { "identity", identity },
        { "settings", settings },
        { "store", store },
        { "lanes", lanes },
        { "fight", fight },
        { "windows", windows },
        { "preview", preview },
        { "rejected", rejected },
    }
    -- The open timer's counts per label (PL-R-CombatTrail item 10: LibKa0s DebugLogTiming), before
    -- the rejected events.
    local timing = NS.DebugLog and NS.DebugLog.TimingSection
    if timing then table.insert(out, #out, { "timing", timing }) end
    -- Race mode's section, after the fight's, on Retail only (clients-§4).
    if NS.Compat.ForClient({ "retail" }) then table.insert(out, 6, { "race", race }) end
    return out
end
