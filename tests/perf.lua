-- tests/perf.lua — the offline scenario runner (performance-§9).
--
--   lua tests/perf.lua [--out <path>] [--label <text>]
--
-- OUTSIDE THE GREEN GATE: `lua tests/run.lua` never runs it, and no commit depends on it. It has two
-- halves. FIRST the frame budgets (performance-§13): every window open, transition, settings page and
-- report verb through the kit's tests/_kit/perf_budget.lua, one `budget:` line each, wall clock held
-- to the owner's budgets times the kit's machine factor and the deterministic figures to BUDGET_CEIL
-- (the section below says what each one counts). THEN the capture scenarios, which assert only
-- deterministic quantities, bytes allocated per iteration and bracket notes per iteration, each
-- measured loop isolated by a full collect on either side with the collector stopped inside it; their
-- timings are printed for orientation only: compare scenarios within a run, never across machines.
--
-- WHY THESE SCENARIOS. The Combat Sequence (CombatTrail #11, modules/CombatLog.lua) is the path that
-- runs on the most events in a busy fight: every aura gained or lost on the player and every debuff of
-- yours on the target, and every cast (no UNIT_COMBAT since CSEQ-1: no hits or heals). Its contract
-- (spec #11, *Performance*) is constant work per event, one ring line each and no allocation beyond the
-- line's table, which the ring reuses once it is full. Each scenario runs inside an open fight, the
-- frame's handler called as the client calls it (its OnEvent script, with the event's own arguments):
--   logAura      one UNIT_AURA gain and the matching loss on the target (two lines)
--   logAuraDiff  (CSEQ-1) one UNIT_AURA on the player with no update info (WoW Forever's shape), the
--                unit's aura list alternating between holding one buff and not, so each pair of
--                iterations is one gain and one loss from the diff (a walk into the scratch map, the
--                compare, the swap): the maps and the order and loss arrays are reused
--   logCast      one cast handed in by the lanes' listener (inside laneCast, so no bracket of its own)
--   busyFight    a busy fight's beat: two casts, a buff on you gained and lost (update info) and a debuff
--                of yours on the target gained and lost
--   logPaint      (CL-11b) the DPS HUD's docked Combat Log drawer open: a busy beat, then one repaint
--                 tick (modules/Hud_Log.lua's HudLog.Paint), five rows painted (the default
--                 drawer.rows since R4-CT-07) and the scroll indicator's count moved on by the new lines
--   logPaintIdle  one repaint tick with nothing new: no paint at all
--   logPlaceIdle  (CL-REV) the drawer's place at a HUD beat that moved nothing (HudLog.Place, which
--                 the HUD's render calls on every live beat): compared field by field, no allocation
-- logAura and logAuraDiff are each measured with capture OFF and ON: the pair is the zero-overhead
-- evidence performance-§2 asks for (capture off may allocate nothing over capture on, and capture on
-- no more than one note's PAIR_SLACK over off).
--
-- CEILINGS. Measured 2026-11-25 on Lua 5.1.5 (CL-11a): every scenario 0 bytes per iteration once the
-- ring is full, its lines' tables reused. A ceiling sits a little above the measured figure; raise
-- one only by re-measuring and saying why: a rise is the finding.
-- logPaint, measured 2026-11-25 (CL-11b): 9,520 bytes per iteration, all of it the kit's widget
-- recorder (48 bytes for each SetText and SetVertexColor a row's paint makes, measured on its own);
-- the cells, the time and amount strings and the labels' paint allocate 0 once warm. logPaintIdle: 0.
-- Re-measured 2026-11-25 (CLF-2): 6,992 bytes with ten rows (5,696 with eight, at adbef0d): the two
-- rows' recorder bytes; the scroll indicator's count (LogTable.Count) allocates nothing once its slots
-- are reused, and an indicator that did not move places nothing. The ceiling holds.
-- CSEQ-1 (2026-11-25): logHit gone with UNIT_COMBAT; logAuraDiff added under the capture scenarios' 8-byte
-- ceiling; busyFight's beat is two casts and two auras each gained and lost (its ceiling stays 16); no
-- ceiling raised. Measured on both kit profiles: logAuraDiff 0.2 bytes per iteration off and on (1 note on),
-- busyFight 0.2. logPaint keeps its 10,240 ceiling and fell from 6,992 to 5,376 bytes, each row painting
-- one label fewer (no Amount).
-- CT-19 (2026-12-08): logPaint 3,928 bytes at the default five rows (2,736 at R4-CT-07), the rise at
-- 19b4d17 (R5-CT-04): a pet's row draws the paw and moves its name, so the busy beat's mix of the pet's
-- casts and yours re-anchors the name and shows or hides the paw in the recorder. The ceiling holds.

local root = (arg and arg[0] and arg[0]:match("^(.*)/tests/perf%.lua$")) or "."
package.path = root .. "/tests/?.lua;" .. package.path

local Kit     = dofile(root .. "/tests/_kit/framework.lua")
local Loader  = dofile(root .. "/tests/_kit/loader.lua")
local mockmod = assert(loadfile(root .. "/tests/wow_mock.lua"))(root)
local MockMeter = dofile(root .. "/tests/mock_meter.lua")(Kit)
Loader.addonName = "CombatTrail"

local N = 4000
local USAGE = "usage: lua tests/perf.lua [--out <path>] [--label <text>]\n"

local BYTE_CEILING = {
    logAuraCaptureOff = 8, logAuraCaptureOn = 8,
    logAuraDiffCaptureOff = 8, logAuraDiffCaptureOn = 8,
    logCast = 8,
    busyFight = 16,
    logPaint = 10240, logPaintIdle = 8, logPlaceIdle = 8,
}
local NOTES_PER_ITER = {
    logAuraCaptureOff = 0, logAuraCaptureOn = 2,
    logAuraDiffCaptureOff = 0, logAuraDiffCaptureOn = 1,
    logCast = 0,
    busyFight = 0,
    logPaint = 0, logPaintIdle = 0, logPlaceIdle = 0,
}
local PAIRS = { logAuraCaptureOff = "logAuraCaptureOn", logAuraDiffCaptureOff = "logAuraDiffCaptureOn" }
local PAIR_SLACK = 64
local PAIR_NOISE = 1

local opts = { out = nil, label = "offline" }
do
    local i = 1
    while arg and arg[i] do
        local a = arg[i]
        if a == "--out" and arg[i + 1] then opts.out = arg[i + 1]; i = i + 2
        elseif a == "--label" and arg[i + 1] then opts.label = arg[i + 1]; i = i + 2
        else
            io.stderr:write("unknown argument: " .. tostring(a) .. "\n")
            io.stderr:write(USAGE)
            os.exit(2)
        end
    end
end

-- ── environment ─────────────────────────────────────────────────────────────────────────────────
-- Both load lists are DERIVED (testing-§9): the library's from LibKa0s.xml, the addon's from the TOC,
-- so this runner measures what the client loads and never a hand-kept list.

local LIB_FILES = Loader.xmlFiles(root .. "/libs/LibKa0s/LibKa0s.xml")
local ADDON_FILES = {}
for i, rel in ipairs(Loader.tocFiles(root .. "/CombatTrail.toc")) do ADDON_FILES[i] = root .. "/" .. rel end

local meter
local mocks = mockmod.build()
meter = MockMeter.install(mocks)
mocks._G = Loader.makeEnv(mocks)
-- Frames created (the budget checks' `frames` figure): CreateFrame wrapped before the files load, so
-- a file that captures it at load time captures the counting one. The wrapper allocates nothing.
local framesMade = 0
do
    local real = mocks.CreateFrame
    mocks.CreateFrame = function(...) framesMade = framesMade + 1; return real(...) end
end
local NS = {}
Loader.loadAll(LIB_FILES, NS, mocks)
Loader.loadAll(ADDON_FILES, NS, mocks)
do
    local AceAddon = mocks.LibStub("AceAddon-3.0")
    AceAddon:InitializeAddon(NS)
    -- As tests/run.lua starts every suite: the skin notice and this profile's first-run picker seen
    -- (so the login fuse turns no test mode on), then the library's shared idle frames handed
    -- PLAYER_ENTERING_WORLD after OnEnable, as every real session does, the idle moment they arm dropped.
    local O = mocks.LibStub("LibKa0s-Options-1.0", true)
    if NS.db and O then
        NS.db.global.skinNotice = O.SKIN_NOTICE_VERSION
        NS.db.profile.skin.pickerSeen = true
    end
    AceAddon:EnableAddon(NS)
    local queued = #mocks.__timers
    for major, field in pairs({ ["LibKa0s-Stepper-1.0"] = "__idleFrame", ["LibKa0s-ForeverDB-1.0"] = "__loadFrame" }) do
        local lib = mocks.LibStub(major, true)
        local frame = lib and lib[field]
        if frame and frame.__fire then frame:__fire("OnEvent", "PLAYER_ENTERING_WORLD") end
    end
    for i = #mocks.__timers, queued + 1, -1 do mocks.__timers[i] = nil end
    if mocks.__fireTimers then mocks.__fireTimers() end
end
local M = mocks

local failures = {}
local function check(ok, msg) if not ok then failures[#failures + 1] = msg end end

check(NS.Perf.BuildRecord ~= nil, "NS.Perf is the degradation stub: every scenario would measure a stub")

-- Count the bracket's notes without allocating: a counter, not a list.
local notes = 0
local realNote = NS.Perf.Note
NS.Perf.Note = function(key, ms, parent)
    notes = notes + 1
    return realNote(key, ms, parent)
end

local results = {}

-- The warm-up and the measured loop run through this one function, at the same stack depth.
local function loop(n, fn)
    for _ = 1, n do fn() end
end

local REHASH_KB = 64

--- Run `fn` n times after a warm-up of the same length, the collector stopped inside the loop. The
--- warm-up fills the ring (N lines or more), so the measured loop reuses its lines' tables as the
--- client's steady state does; `prime` runs the same stopped-collector loop once first, so neither
--- half of a pair is billed for a rehash the other escaped.
local function measure(name, n, fn)
    loop(n, fn)
    collectgarbage("collect"); collectgarbage("stop")
    loop(n, fn)
    collectgarbage("restart")
    notes = 0
    collectgarbage("collect"); collectgarbage("collect")
    collectgarbage("stop")
    local grown, last = 0, collectgarbage("count")
    local t0 = os.clock()
    for _ = 1, n do
        fn()
        local now = collectgarbage("count")
        local step = now - last
        if step > 0 and step < REHASH_KB then grown = grown + step end
        last = now
    end
    local t1 = os.clock()
    collectgarbage("restart")
    results[#results + 1] = {
        name = name, iterations = n, totalMs = (t1 - t0) * 1000, msPerIter = (t1 - t0) * 1000 / n,
        notesPerIter = notes / n, bytesPerIter = grown * 1024 / n,
    }
end

local function pair(base, fn)
    for _, on in ipairs({ false, true }) do
        NS.Perf.on = on
        collectgarbage("collect"); collectgarbage("stop")
        loop(N, fn)
        collectgarbage("restart")
    end
    NS.Perf.on = false
    measure(base .. "CaptureOff", N, fn)
    NS.Perf.on = true
    measure(base .. "CaptureOn", N, fn)
    NS.Perf.on = false
end

-- ── frame budgets (performance-§13, PL-R-CombatTrail) ─────────────────────────────────────────────
-- Every window, transition, settings page and report verb a player opens, through the kit's
-- tests/_kit/perf_budget.lua: one `budget:` line each, wall clock held to the owner's budgets times the
-- kit's machine factor, the deterministic figures held strictly to BUDGET_CEIL (the figures measured
-- when the scenario was added, the larger of the two kit profiles, plus about 2%, rounded up):
--   bytes    allocated by the one iteration (gross, the collector stopped)
--   api      client API calls (PB.countCalls; frame methods are not counted)
--   frames   frames created (CreateFrame, wrapped before the files load)
--   rows     Results list rows bound (Table:bindRow), where the scenario binds any
--   widgets  AceGUI widgets acquired (the settings pages)
--   lines    report lines written (the report verbs)
-- The mock's frames and AceGUI are inert recorders, so ms is the Lua logic alone; the counts carry the
-- in-client cost, and a count that grows is the regression these checks exist to catch.
--
-- THE HISTORY. The Results scenarios run over a sample history of BUDGET_FIGHTS fights (the
-- `history.maxFights` default): MockFights.Dataset()'s invented fights cloned with fresh ids and
-- times, put in place through NS.ResultsSource.Use, the way the audit below measured (never game DB
-- data). Building it is setup, untimed.
--
-- THE AUDIT'S ROWS. The rows the collection's 2026-12-19 perf audit measured over budget
-- (Ka0sAddonsCommonTasks, docs/2026-12-19-PERF_LOADS_WINDOWS/01_AUDIT.md, CombatTrail) joined in the
-- commit that fixed each one, since the kit has no expected-OVER mark. Each fix commit
-- (PL-R-CombatTrail F1 to F9) names the checks it added; the History page's History tab and `/ct diag`
-- (F1: Retention.EstimateBytes, 155 to 720 ms here at 500 stored fights) are historyTabHistory,
-- storeBytesCount (the stepped count's largest step; its step count follows the machine's clock, so it
-- carries no ceiling), reportDiag and reportDiagCold.

local PB = dofile(root .. "/tests/_kit/perf_budget.lua")
local BUDGET_FIGHTS = 500
local IS_RETAIL = NS.RaceWindow ~= nil and NS.MockRaces ~= nil

-- Measured 2026-12-20 (Lua 5.1.5, both kit profiles, three runs each, the larger figure) plus about
-- 2%: bytes rounded up to the next 100, counts up to the next whole one. A small byte figure gets at
-- least 1 KB over its largest measure instead (the five rows under 10 KB): the console's buffer and a
-- table's rehash move a few hundred bytes from run to run (`/ct dummy show` 4,729 to 4,993). A count
-- that has to grow moves its row in the same commit, and the commit says why. reportDiagCold (F1) moved
-- 116,521 to 122,463 bytes between runs (the console buffer's rehash), so it sits over the larger.
-- The open timer (item 10) adds two calls (the clock and the heap read) and about 2.5 KB to each timed
-- open or transition, and `/ct diagnostics` a timing section: resultsTabInsights, resultsTabBack,
-- reportDiag and reportDiagCold moved with it.
local BUDGET_CEIL = {
    -- resultsSort fell at the group-key memo (PL-R-CombatTrail F4): 498,274 bytes and 1,249 calls to
    -- 116,605 and 181, the date() reads of each fight's day group gone.
    -- and rose to 137,358 at the kept sorted list (F5): each sort's value map, read once a record.
    resultsSort               = { bytes = 140200, api = 185, frames = 0, rows = 20 },
    resultsFilter             = { bytes = 369200, api = 473, frames = 0, rows = 20 },
    resultsGroup              = { bytes = 145700, api = 276, frames = 0, rows = 20 },
    resultsSort1000           = { bytes = 228300, api = 185, frames = 0, rows = 20 },
    resultsOpen               = { bytes = 7780100, api = 5812, frames = 312, rows = 1 },
    resultsReopen             = { bytes = 176700, api = 229, frames = 0, rows = 20 },
    -- resultsTabInsights and resultsFold re-pinned at the LibKa0s v1.138.0 re-vendor (IR-RV-CombatTrail):
    -- the library now bounds a header title to its bar and re-lays it when the bar is resized
    -- (SkinPaintTitle minor 1, LibKa0s#140), so the fold's resize re-lays the title. Measured on both
    -- profiles, two runs each: resultsTabInsights 6,242 -> 6,466 bytes (api 58); resultsFold 2,832 -> 5,544
    -- bytes and 20 -> 26 calls. Small figures keep their 1 KB headroom.
    resultsTabInsights        = { bytes = 7500, api = 59, frames = 0, rows = 0 },
    resultsTabBack            = { bytes = 180100, api = 245, frames = 0, rows = 20 },
    -- insightsFilter fell at the stepped pass (CT-25, 2026-12-31): 1,339,404 bytes and 3,126 calls in the
    -- click's frame are now that frame (16,782 and 30), the pass in steps and the frame it lands in.
    -- Measured three runs on each kit profile, Retail the larger: the passes 977,448 bytes and 1,414 calls,
    -- 1,845,821 and 2,808 at 1000 fights; the landings 355,754 and 1,734, 390,526 and 2,336.
    insightsFilter            = { bytes = 17900, api = 31, frames = 0, rows = 0 },
    insightsPass              = { bytes = 997000, api = 1443, frames = 0, rows = 0 },
    insightsLanding           = { bytes = 362900, api = 1769, frames = 0, rows = 0 },
    insightsFilter1000        = { bytes = 25600, api = 31, frames = 0, rows = 0 },
    insightsPass1000          = { bytes = 1882800, api = 2865, frames = 0, rows = 0 },
    insightsLanding1000       = { bytes = 398400, api = 2383, frames = 0, rows = 0 },
    -- testModeStart, testRaceSwitch, timelineOpen and logWindowOpen re-pinned at the icon crop
    -- (IR-R-CombatTrail, skinning-§11): every icon crop now goes through LibKa0s Core.CropIcon, which
    -- asks issecretvalue of its inset once a crop (five times for a class piece's coords). Retail
    -- only (Forever has no issecretvalue), three runs each, deterministic: testModeStart 2,133 ->
    -- 2,175 calls, testRaceSwitch 2,421 -> 2,463 (bytes to 1,462,709 at most), timelineOpen 3,411 ->
    -- 4,811 (one a cast mark), logWindowOpen's larger outcome 216 -> 231.
    -- testModeStart, testRaceSwitch and simStart (below) re-pinned at the longer sample history (test-sim
    -- 2026-12-31 TS-1): eleven more sample fights are copied and listed at each start. Retail, three runs
    -- each: 941,414 -> 1,019,351 bytes and 2,176 -> 2,227 calls; 1,444,948 -> 1,518,565 and 2,464 ->
    -- 2,515; simStart 633,801 -> 655,886, its calls unchanged.
    testModeStart             = { bytes = 1039800, api = 2272, frames = 0, rows = 39 },
    testRaceSwitch            = { bytes = 1549000, api = 2566, frames = 40, rows = 59 },
    timelineReopen            = { bytes = 100200, api = 12, frames = 0, rows = 0 },
    resultsSelect             = { bytes = 387800, api = 507, frames = 8, rows = 0 },
    resultsShowFight          = { bytes = 396400, api = 933, frames = 0, rows = 39 },
    resultsViewArrow          = { bytes = 325800, api = 559, frames = 1, rows = 20 },
    resultsReopen1000         = { bytes = 178300, api = 232, frames = 0, rows = 20 },
    resultsFilter1000         = { bytes = 652400, api = 761, frames = 0, rows = 20 },
    resultsGroup1000          = { bytes = 131000, api = 234, frames = 0, rows = 20 },
    resultsSelect1000         = { bytes = 389200, api = 510, frames = 8, rows = 0 },
    resultsShowFight1000      = { bytes = 306000, api = 908, frames = 0, rows = 39 },
    resultsTabInsights1000    = { bytes = 7300, api = 59, frames = 0, rows = 0 },
    resultsScroll             = { bytes = 88800, api = 305, frames = 0, rows = 20 },
    resultsScroll1000         = { bytes = 79900, api = 273, frames = 0, rows = 20 },
    resultsFold               = { bytes = 6600, api = 27, frames = 0, rows = 0 },
    resultsUnfold             = { bytes = 222200, api = 384, frames = 0, rows = 20 },
    timelineOpen              = { bytes = 20007900, api = 4908, frames = 1504, rows = 0 },
    -- compareOpen and historyTabUsage re-pinned at F7 (deterministic per profile, api unchanged): the
    -- tab switches and the Insights filter checks now run ahead of them (Retail compareOpen 975,077 ->
    -- 1,112,768 bytes; Forever historyTabUsage 183,749 -> 346,181), the heap they leave rehashing.
    compareOpen               = { bytes = 1135100, api = 1164, frames = 39, rows = 0 },
    compareReopen             = { bytes = 44100, api = 115, frames = 0, rows = 0 },
    gearOpen                  = { bytes = 907000, api = 1077, frames = 26, rows = 0 },
    gearReopen                = { bytes = 81900, api = 66, frames = 0, rows = 0 },
    hudShow                   = { bytes = 718700, api = 244, frames = 51 },
    -- logWindowOpen has two outcomes: the detach's SETTINGS_CHANGED reaches its receivers in the bus's
    -- table order, and when the HUD's runs first it repaints the drawer once more (one GetTime, 36
    -- issecretvalue). The row holds the larger: 216 calls and 646,940 bytes measured (179 and 630,164
    -- in the other order). 231 calls at the icon crop (IR-R-CombatTrail; see testModeStart above).
    logWindowOpen             = { bytes = 659900, api = 236, frames = 40 },
    logWindowRefresh          = { bytes = 3500, api = 36, frames = 0 },
    raceWindowOpen            = { bytes = 542100, api = 343, frames = 40 },
    raceWindowRefresh         = { bytes = 8600, api = 94, frames = 0 },
    generalPageFirstDraw      = { bytes = 343500, api = 4, frames = 7, widgets = 26 },
    generalTabAppearance      = { bytes = 589100, api = 3, frames = 0, widgets = 49 },
    generalTabKeybindings     = { bytes = 273300, api = 13, frames = 0, widgets = 21 },
    lanesPageFirstDraw        = { bytes = 347400, api = 3, frames = 9, widgets = 23 },
    lanesTabIgnoredspells     = { bytes = 216900, api = 3, frames = 0, widgets = 19 },
    -- lanesBannerSwitch re-pinned at item 10 (Retail 236,507 -> 400,301 bytes, api unchanged): the
    -- 1000-fight checks run ahead of it and leave the heap a rehash away; resultsShowFight likewise
    -- (its fights are the filtered list those checks leave, 331,653 -> 388,603 bytes, 836 -> 914 calls).
    lanesBannerSwitch         = { bytes = 408400, api = 2, frames = 0, widgets = 22 },
    historyPageFirstDraw      = { bytes = 463900, api = 3, frames = 8, widgets = 34 },
    historyTabUsage           = { bytes = 353200, api = 3, frames = 0, widgets = 17 },
    historyTabTrainingdummies = { bytes = 638700, api = 131, frames = 0, widgets = 60 },
    historyTabNewbesttoast    = { bytes = 192800, api = 3, frames = 0, widgets = 18 },
    racePageFirstDraw         = { bytes = 384300, api = 3, frames = 7, widgets = 26 },
    raceTabScoringrules       = { bytes = 558200, api = 3, frames = 0, widgets = 39 },
    reportIgnoreList          = { bytes = 199200, api = 70, frames = 18, lines = 5 },
    reportDummyShow           = { bytes = 6100, api = 4, frames = 0, lines = 3 },
    reportRaceIgnore          = { bytes = 10100, api = 15, frames = 0, lines = 8 },
    historyTabHistory         = { bytes = 155700, api = 514, frames = 0, widgets = 13 },
    -- storeBytesCount, reportDiag and reportDiagCold re-pinned at the 90-day retention (CT-01, 2026-12-30). The
    -- same code over more fights: settleCount fires the daily purge, and at 7 days it took 306 of the 500
    -- sample fights before these three ran; at 90 days all 500 stay. Retail, the larger profile: 219,514 ->
    -- 245,336 bytes; 357,134 -> 403,806 and 781 -> 1,657 calls; 141,023 -> 152,508 and 337 -> 643.
    -- storeBytesCount again at the longer sample history (test-sim 2026-12-31 TS-1), which the 500 fights are
    -- cloned from: a different mix of fights in the largest step, 245,336 -> 254,631 bytes.
    storeBytesCount           = { bytes = 259800, api = 0, frames = 0 },
    reportDiag                = { bytes = 411900, api = 1691, frames = 18 },
    reportDiagCold            = { bytes = 162000, api = 656, frames = 0 },
    -- simStart fell at F6 (936,840 bytes and 1,098 calls to 836,259 and 617): the hidden list no longer
    -- redraws for the sample view a start applies under it.
    -- and again at F7 (to 629,236 and 265): the source swap applies the sample views quietly.
    -- RV-CT (LibKa0s v1.148.0): the sim's step window takes the Tool window scale as it opens (274 calls
    -- on Retail, 271 before).
    simStart                  = { bytes = 669100, api = 280, frames = 38, rows = 20 },
    -- The transitions the first list left out (CT-22), measured 2026-12-31, three runs on each kit
    -- profile, the larger figure plus 2%: a zoom step (its largest, of the steps up to 8x and back), the
    -- other windows' folds, and leaving test mode and a sim. All inside 16 ms.
    timelineZoom              = { bytes = 1232700, api = 1559, frames = 0, rows = 0 },
    hudFold                   = { bytes = 41000, api = 149, frames = 0, rows = 0 },
    hudUnfold                 = { bytes = 43100, api = 162, frames = 0, rows = 0 },
    logWindowFold             = { bytes = 47000, api = 165, frames = 0, rows = 0 },
    logWindowUnfold           = { bytes = 48000, api = 153, frames = 0, rows = 0 },
    raceWindowFold            = { bytes = 11100, api = 105, frames = 0, rows = 0 },
    raceWindowUnfold          = { bytes = 11400, api = 98, frames = 0, rows = 0 },
    testModeStop              = { bytes = 38200, api = 151, frames = 0, rows = 0 },
    simStop                   = { bytes = 44900, api = 50, frames = 0, rows = 0 },
}

-- The kit's paint recorder (tests/_kit/mock_paint.lua) for the windows these checks open: each font
-- string and texture a distinct region, as in the client, so a window's layout runs as it does
-- there (the base mock answers CreateFontString with the frame itself). Installed after the load and
-- restored after the checks, so the capture scene's frames built at enable stay as they were.
local restorePaint = dofile(root .. "/tests/_kit/mock_paint.lua")(M)
local AceGUI = M.LibStub("AceGUI-3.0", true)
local api = PB.countCalls(M)
local rowsBound = 0
local reportLines = 0
local B = PB.new{ counters = {
    api     = api.count,
    frames  = function() return framesMade end,
    rows    = function() return rowsBound end,
    widgets = function() return AceGUI and #AceGUI.__created or 0 end,
} }

-- Report lines: every line a `D:Report` body writes, counted on the way to the real writer.
do
    local D = NS.DebugLog
    local real = D.Report
    D.Report = function(self, cat, title, fn, ...)
        return real(self, cat, title, function(out, ...)
            return fn(function(...) reportLines = reportLines + 1; return out(...) end, ...)
        end, ...)
    end
end

local function ceil(name)
    check(BUDGET_CEIL[name] ~= nil, name .. " has no row in BUDGET_CEIL: a check with no ceilings judges nothing")
    return BUDGET_CEIL[name]
end

local function deepCopy(v)
    if type(v) ~= "table" then return v end
    local out = {}
    for k, x in pairs(v) do out[k] = deepCopy(x) end
    return out
end

--- BUDGET_FIGHTS sample fights: Dataset()'s fights, cloned with fresh ids, an hour apart.
local function bigHistory(n)
    local base = NS.MockFights.Dataset()
    local data, now = { fights = {}, slices = {} }, M.time()
    for i = 1, n do
        local src = base.fights[(i - 1) % #base.fights + 1]
        local r = deepCopy(src)
        r.id = ("perf-%04d"):format(i)
        r.t = now - i * 3600
        data.fights[i] = r
        local sl = base.slices[src.id]
        if sl then data.slices[r.id] = sl end
    end
    return data
end

-- The clock pinned for the checks (2026-12-01 12:00 UTC), so the dates, the "days ago" words and
-- the day groups each fight draws are the same on every run; a time() asked of a table still converts.
local realTime = M.time
M.time = function(t) if t ~= nil then return realTime(t) end return 1796126400 end
NS.ResultsSource.Use(bigHistory(BUDGET_FIGHTS))

-- ── the Results window ──────────────────────────────────────────────────────────────────────────
-- Its first open (over the 500-fight history) and a re-open with nothing moved (PL-R-CombatTrail F6,
-- the shell's dirty flag: the audit's rows 4 and 5). The tab switches join with F7 (a built Insights
-- tab redrew while hidden on every setting and source change until then).
local R = NS.Results
B:open("resultsOpen", function() R.Show() end, { ceilings = ceil("resultsOpen") })
local ui = R.__ui()
check(ui ~= nil and ui.list ~= nil, "the Results window did not open: its scenarios would measure nothing")
local list = ui.list.list
do
    -- Rows bound: Table:bindRow, counted on the class every list shares.
    local cls = getmetatable(list).__index
    local real = cls.bindRow
    cls.bindRow = function(...) rowsBound = rowsBound + 1; return real(...) end
end
check(ui.list:Count() > 100, "the sample history is not in the list: the scenarios would measure an empty window")

B:transition("resultsReopen", function() R.Show() end, {
    iters = 10, setup = function() R.Hide() end, ceilings = ceil("resultsReopen") })
-- The tab switches (F7: the Insights stats and layout kept; the audit's row 7) and an Insights filter
-- change (row 8). The first switch to Insights builds the tab and works its figures out: setup, untimed.
local function insightsPane() return R.__ui().insights end
-- Run a stepped Insights pass out (CT-25), untimed.
local function settleInsights()
    for _ = 1, 1000 do
        if not insightsPane():Counting() then return end
        M.__fireTimers()
    end
    check(false, "the Insights pass did not land")
end
R.ShowTab("insights"); settleInsights(); R.ShowTab("fights"); R.ShowTab("insights"); R.ShowTab("fights")
B:transition("resultsTabInsights", function() R.ShowTab("insights") end, {
    iters = 10, setup = function() R.ShowTab("fights") end, ceilings = ceil("resultsTabInsights") })
B:transition("resultsTabBack", function() R.ShowTab("fights") end, {
    iters = 10, setup = function() R.ShowTab("insights") end, ceilings = ceil("resultsTabBack") })
R.ShowTab("insights")
-- An Insights filter change in its three parts (CT-25): the click's own frame (the pick on its control,
-- the loading sign, the pass armed), the pass itself, its step driven a "frame" at a time as the stepper
-- drives it (the step's clock reads debugprofilestop, pointed at os.clock for this check, so its
-- budget binds; its step count follows the machine's clock, so it carries no ceiling), and the frame the
-- figures land and are laid out in.
local function insightsChecks(tail)
    local ipane, flip = insightsPane(), false
    local function change()
        flip = not flip
        ipane:SetFilter("days", flip and 30 or 0)
    end
    B:repaint("insightsFilter" .. tail, change, {
        iters = 10, setup = settleInsights, ceilings = ceil("insightsFilter" .. tail) })
    check(ipane:Counting(), "insightsFilter" .. tail .. " ran its pass in the click's frame")
    settleInsights()
    flip = true     -- the wider view: every fight passes
    local realProfile = M.debugprofilestop
    M.debugprofilestop = function() return os.clock() * 1000 end
    B:stepped("insightsPass" .. tail, function(budget) return ipane.job.step(budget) end, {
        start = change, ceilings = ceil("insightsPass" .. tail) })
    M.debugprofilestop = realProfile
    ipane.job.done = true
    settleInsights()
    B:repaint("insightsLanding" .. tail, function() M.__fireTimers() end, {
        iters = 10, ceilings = ceil("insightsLanding" .. tail), setup = function()
            change()
            for _ = 1, 1000 do
                if ipane.job.done then return end
                M.__fireTimers()
            end
        end })
    check(not ipane:Counting(), "insightsLanding" .. tail .. " did not land")
end
insightsChecks("")
R.ShowTab("fights")
local flip = false
B:repaint("resultsSort", function()
    flip = not flip
    list:SetSort(flip and "dps" or "date", true)
end, { iters = 10, ceilings = ceil("resultsSort") })
list:SetSort("date", true)

-- A Fights filter change and a Group by change (the audit's rows 3 and 9): the options in one pass,
-- kept with the filtered list until the cache key moves (a Group by change reuses both), and each
-- fight's group key kept (Fights.GroupSpec's memo).
local fview = ui.list
local fflip = false
B:repaint("resultsFilter", function()
    fflip = not fflip
    fview:SetFilter("days", fflip and 30 or 0)
end, { iters = 10, ceilings = ceil("resultsFilter") })
fview:SetFilter("days", 7)
local gflip = false
B:repaint("resultsGroup", function()
    gflip = not gflip
    fview:SetFilter("group", gflip and "character" or "datechar")
end, { iters = 10, ceilings = ceil("resultsGroup") })
fview:SetFilter("group", "datechar")

local down = false
B:transition("resultsScroll", function()
    down = not down
    list:Scroll(down and -3 or 3)
end, { iters = 20, ceilings = ceil("resultsScroll") })

-- The scroll at the settings maximum (`history.maxFights` 1000, settings/History.lua). The swap's
-- redraw is setup, untimed.
NS.ResultsSource.Use(bigHistory(2 * BUDGET_FIGHTS))
B:transition("resultsScroll1000", function()
    down = not down
    list:Scroll(down and -3 or 3)
end, { iters = 20, ceilings = ceil("resultsScroll1000") })
-- A sort at the settings maximum (the audit's row 12): each record's sort value read once a sort, and
-- the kept group keys (PL-R-CombatTrail F4, F5).
B:repaint("resultsSort1000", function()
    flip = not flip
    list:SetSort(flip and "dps" or "date", true)
end, { iters = 10, ceilings = ceil("resultsSort1000") })
list:SetSort("date", true)
-- The rest of the audit's rows at the settings maximum (item 10, MEASURE): the re-open, a filter and a
-- Group by change, a select and ShowFight, the Insights tab and its filter. The Combat Sequence and
-- Race windows read the fight being fought, never the store, so their opens (below) are the same at
-- any history size.
B:transition("resultsReopen1000", function() R.Show() end, {
    iters = 10, setup = function() R.Hide() end, ceilings = ceil("resultsReopen1000") })
B:repaint("resultsFilter1000", function()
    fflip = not fflip
    fview:SetFilter("days", fflip and 30 or 0)
end, { iters = 10, ceilings = ceil("resultsFilter1000") })
fview:SetFilter("days", 7)
B:repaint("resultsGroup1000", function()
    gflip = not gflip
    fview:SetFilter("group", gflip and "character" or "datechar")
end, { iters = 10, ceilings = ceil("resultsGroup1000") })
fview:SetFilter("group", "datechar")
do
    local k = 0
    local function another() k = k % #fview.filtered + 1; return fview.filtered[k].id end
    R.Select(another())
    B:transition("resultsSelect1000", function() R.Select(another()) end, {
        iters = 10, ceilings = ceil("resultsSelect1000") })
    B:transition("resultsShowFight1000", function() R.ShowFight(another()) end, {
        iters = 10, ceilings = ceil("resultsShowFight1000") })
end
R.ShowTab("insights"); settleInsights(); R.ShowTab("fights")
B:transition("resultsTabInsights1000", function() R.ShowTab("insights") end, {
    iters = 10, setup = function() R.ShowTab("fights") end, ceilings = ceil("resultsTabInsights1000") })
R.ShowTab("insights")
insightsChecks("1000")
R.ShowTab("fights")
NS.ResultsSource.Use(bigHistory(BUDGET_FIGHTS))

-- Two fights selected in turn, so the detail pane and the followers below have a fight.
local ids = { ui.list.filtered[1].id, ui.list.filtered[2].id }
R.Select(ids[1]); R.Select(ids[2])
-- A fight select, ShowFight and the view arrow (F9: the detail's compare target and Delta read the
-- cached board and the board index, not two Bests.Compute and a walk of every fight per draw; the
-- audit's rows 9 and 11). Each draws a fight's detail; the first selects above were setup.
local selI = 0
local function nextId() selI = selI % #ui.list.filtered + 1; return ui.list.filtered[selI].id end
B:transition("resultsSelect", function() R.Select(nextId()) end, {
    iters = 10, ceilings = ceil("resultsSelect") })
B:transition("resultsShowFight", function() R.ShowFight(nextId()) end, {
    iters = 10, ceilings = ceil("resultsShowFight") })
B:transition("resultsViewArrow", function() R.ToggleView() end, {
    iters = 10, ceilings = ceil("resultsViewArrow") })
if R.View() ~= "expanded" then R.ToggleView() end

B:transition("resultsFold", function() R.SetFolded(true) end,
    { iters = 10, setup = function() R.SetFolded(false) end, ceilings = ceil("resultsFold") })
B:transition("resultsUnfold", function() R.SetFolded(false) end,
    { iters = 10, setup = function() R.SetFolded(true) end, ceilings = ceil("resultsUnfold") })
R.SetFolded(false)

-- The three followers over the selected fight's detail pane.
R.Select(ids[1])
local pane = R.__ui().detail
B:open("timelineOpen", function() NS.ResultsTimeline.Open(pane) end, { ceilings = ceil("timelineOpen") })
-- A re-open on the same pair (F8: the build kept, nothing laid out; the audit's row 10).
B:transition("timelineReopen", function() NS.ResultsTimeline.Open(pane) end, {
    iters = 10, setup = function() NS.ResultsTimeline.Hide() end, ceilings = ceil("timelineReopen") })
-- A zoom step (CT-22): the whole layout again, every step up to 8x and back, so the largest is held.
do
    local steps = #NS.ResultsTimelineData.ZOOMS - 1
    local i = 0
    B:transition("timelineZoom", function()
        i = i + 1
        NS.ResultsTimeline.ZoomBy((i - 1) % (2 * steps) < steps and 1 or -1)
    end, { iters = 2 * steps, ceilings = ceil("timelineZoom") })
    check(i > 0 and NS.ResultsTimeline.Zoom() == 1, "the zoom did not come back to 1x")
end
NS.ResultsTimeline.Hide()
B:open("compareOpen", function() NS.ResultsCompare.Open(pane) end, { ceilings = ceil("compareOpen") })
check(NS.ResultsCompare.IsShown(), "the compare did not open")
B:transition("compareReopen", function() NS.ResultsCompare.Open(pane) end, {
    iters = 10, setup = function() NS.ResultsCompare.Hide() end, ceilings = ceil("compareReopen") })
NS.ResultsCompare.Hide()
B:open("gearOpen", function() NS.ResultsGear.Open(pane) end, { ceilings = ceil("gearOpen") })
check(NS.ResultsGear.IsShown(), "the gear view did not open")
B:transition("gearReopen", function() NS.ResultsGear.Open(pane) end, {
    iters = 10, setup = function() NS.ResultsGear.Hide() end, ceilings = ceil("gearReopen") })
NS.ResultsGear.Hide()
R.Hide()

-- The paint recorder goes before the HUD: its frames and the Combat Sequence drawer serve the capture
-- scene below, whose figures are pinned on the base mock.
restorePaint()

-- ── the DPS HUD, the Combat Sequence window and the Race window ──────────────────────────────────
B:open("hudShow", function() NS.Hud.Show() end, { ceilings = ceil("hudShow") })
check(NS.Hud.IsShown == nil or NS.Hud.IsShown(), "the HUD did not show")
-- Each window's fold and unfold (CT-22), as resultsFold above.
B:transition("hudFold", function() NS.Hud.SetFolded(true) end,
    { iters = 10, setup = function() NS.Hud.SetFolded(false) end, ceilings = ceil("hudFold") })
check(NS.Hud.IsFolded(), "the HUD did not fold")
B:transition("hudUnfold", function() NS.Hud.SetFolded(false) end,
    { iters = 10, setup = function() NS.Hud.SetFolded(true) end, ceilings = ceil("hudUnfold") })

-- The Combat Sequence window: the drawer open, then detached by its own mark (its first open), a
-- repaint, and docked back by the window's mark for the scene below.
NS.HudLog.SetShown(true)
local function click(b) b:GetScript("OnClick")(b, "LeftButton") end
B:open("logWindowOpen", function() click(NS.HudLog.__ui().detach) end, { ceilings = ceil("logWindowOpen") })
check(NS.LogWindow.Visible(), "the Combat Sequence window did not open")
B:repaint("logWindowRefresh", function() NS.LogWindow.Refresh() end,
    { iters = 20, ceilings = ceil("logWindowRefresh") })
B:transition("logWindowFold", function() NS.LogWindow.SetFolded(true) end,
    { iters = 10, setup = function() NS.LogWindow.SetFolded(false) end, ceilings = ceil("logWindowFold") })
check(NS.LogWindow.IsFolded(), "the Combat Sequence window did not fold")
B:transition("logWindowUnfold", function() NS.LogWindow.SetFolded(false) end,
    { iters = 10, setup = function() NS.LogWindow.SetFolded(true) end, ceilings = ceil("logWindowUnfold") })
click(NS.LogWindow.__ui().dock)
NS.HudLog.SetShown(false)
NS.Hud.Hide()

if IS_RETAIL then
    B:open("raceWindowOpen", function() NS.RaceWindow.Show() end, { ceilings = ceil("raceWindowOpen") })
    check(NS.RaceWindow.Visible(), "the Race window did not open")
    B:repaint("raceWindowRefresh", function() NS.RaceWindow.Refresh() end,
        { iters = 20, ceilings = ceil("raceWindowRefresh") })
    -- Its own fold needs it detached: attached, it follows the HUD's.
    NS.RaceWindow.Detach()
    B:transition("raceWindowFold", function() NS.RaceWindow.SetFolded(true) end,
        { iters = 10, setup = function() NS.RaceWindow.SetFolded(false) end, ceilings = ceil("raceWindowFold") })
    check(NS.RaceWindow.IsFolded(), "the Race window did not fold")
    B:transition("raceWindowUnfold", function() NS.RaceWindow.SetFolded(false) end,
        { iters = 10, setup = function() NS.RaceWindow.SetFolded(true) end, ceilings = ceil("raceWindowUnfold") })
    NS.SetByPath("raceWindow.attached", true)
    NS.RaceWindow.Hide()
    NS.Hud.Hide()
end

-- ── the settings pages the addon builds its own content on ───────────────────────────────────────
-- General (the Skin tab's appearance rows, Keybindings), Lanes (the lane banner, the Ignored spells
-- ID list), History (the hidden-items and dummies ID lists, the built-in dummy boxes, the toast test)
-- and Race (Retail: the late-cast tail): the first draw, then each host-built tab reached from the
-- first. The Hud, Combat Sequence and Profiles pages are schema-composed by the library alone.
local H = NS.Helpers
local L = NS.L
local PAGES = {
    { key = "general", title = L["General"], tabs = { NS.SKIN_TAB_KEY, "Keybindings" } },
    { key = "lanes", title = L["Lanes"], tabs = { NS.LANES_TABS.ignore } },
    { key = "history", title = L["History"],
      tabs = { NS.HISTORY_TABS.usage, NS.HISTORY_TABS.dummies, NS.HISTORY_TABS.toast } },
}
if IS_RETAIL then PAGES[#PAGES + 1] = { key = "race", title = L["Race mode"], tabs = { NS.RACE_TABS.late } } end

local function pageCtx(key) return H.__panelFor and H.__panelFor(key) or NS.pageCtx[key] end

for _, page in ipairs(PAGES) do
    local panel = M.__subcategories[page.title]
    check(panel ~= nil, "no settings page " .. tostring(page.title))
    if panel then
        local name = page.key .. "PageFirstDraw"
        B:open(name, function() panel:Show(); panel:__fire("OnShow") end, { ceilings = ceil(name) })
        local ctx = pageCtx(page.key)
        if ctx then ctx.panel:Show() end
        check(ctx ~= nil, "the " .. page.key .. " page did not build")
        local first = ctx and ctx.activeTab
        for _, tab in ipairs(page.tabs) do
            local tname = page.key .. "Tab" .. tostring(tab):gsub("%W", "")
            B:transition(tname, function() H.SelectTab(page.key, tab) end, {
                iters = 10, setup = function() H.SelectTab(page.key, first) end, ceilings = ceil(tname) })
            check(ctx == nil or ctx.activeTab == tab, ("the %s tab %s was not selected"):format(page.key, tostring(tab)))
        end
        if page.key == "lanes" then
            local lane = "player"
            B:transition("lanesBannerSwitch", function()
                lane = lane == "player" and "pet" or "player"
                NS.LanesPage.Select(lane)
            end, { iters = 10, setup = function() H.SelectTab("lanes", first) end, ceilings = ceil("lanesBannerSwitch") })
            NS.LanesPage.Select("player")
        end
        H.SelectTab(page.key, first)
    end
end

-- ── the store's size (PL-R-CombatTrail F1: the audit's row 1) ────────────────────────────────────
-- The History page's History tab and `/ct diag` read the store's size. Sized whole, a 500-fight store
-- cost 130 to 150 ms in the asker's frame; now each record is counted once (Retention.StoreBytes) and
-- a cold store is counted in steps. The store holds the sample history's records for these checks
-- (written straight into db.global, untimed, put back after), and each iteration of the tab check
-- starts cold (the counts forgotten, as FIGHTS_CHANGED does), its worst case.
local G = NS.db.global
local savedFights, savedOrder = G.fights, G.fightOrder
do
    local fights, order = {}, {}
    for i, r in ipairs(bigHistory(BUDGET_FIGHTS).fights) do fights[r.id] = r; order[i] = r.id end
    G.fights, G.fightOrder = fights, order
end
local Ret = NS.Retention
local function settleCount()
    -- Run the stepped count out (untimed): a later check starts from a warm or cold cache on purpose.
    for _ = 1, 1000 do
        if not Ret.Counting() then break end
        M.__now = (M.__now or 0) + 0.02
        M.__fireTimers()
    end
end
B:transition("historyTabHistory", function() H.SelectTab("history", NS.HISTORY_TABS.retention) end, {
    iters = 5, ceilings = ceil("historyTabHistory"),
    setup = function()
        settleCount()
        H.SelectTab("history", NS.HISTORY_TABS.usage)
        Ret.ForgetSizes()
    end })
settleCount()
-- The count itself, its step driven a "frame" at a time as the stepper drives it: the largest step
-- against the 5 ms step budget (the step's clock reads debugprofilestop, pointed at os.clock for this
-- check, so its budget binds).
do
    local realProfile = M.debugprofilestop
    M.debugprofilestop = function() return os.clock() * 1000 end
    B:stepped("storeBytesCount", function(budget) return Ret.__countStep(budget) end,
        { start = function() Ret.ForgetSizes() end, ceilings = ceil("storeBytesCount") })
    M.debugprofilestop = realProfile
end
check(Ret.StoreBytes() ~= nil, "the stepped count did not land")
-- `/ct diag` over the same store, warm (the page above counted it) and cold.
B:frame("reportDiag", function() NS.Slash:OnSlash("diagnostics") end, {
    iters = 3, ceilings = ceil("reportDiag") })
B:frame("reportDiagCold", function() NS.Slash:OnSlash("diagnostics") end, {
    iters = 3, setup = function() settleCount(); Ret.ForgetSizes() end,
    ceilings = ceil("reportDiagCold") })
settleCount()
H.SelectTab("history", NS.HISTORY_TABS.retention)
G.fights, G.fightOrder = savedFights, savedOrder
Ret.ForgetSizes()

-- ── the report verbs (the console, ungated) ───────────────────────────────────────────────────────
-- `/ct ignore list` (both lanes' seeded lists), `/ct dummy show` (the built-in and own dummies) and,
-- on Retail, `/ct race ignore show`. `/ct diag` is measured above, over a stored history (F1).
local VERBS = { { "reportIgnoreList", "ignore list" }, { "reportDummyShow", "dummy show" } }
if IS_RETAIL then VERBS[#VERBS + 1] = { "reportRaceIgnore", "race ignore show" } end
for _, v in ipairs(VERBS) do
    B:frame(v[1], function() NS.Slash:OnSlash(v[2]) end, {
        iters = 5, counters = { lines = function() return reportLines end }, ceilings = ceil(v[1]) })
end
-- The report turned logging on for the session: off again, as a player has it, or every scenario below also
-- pays for its debug lines and, now and then, for the log growing under it.
if NS.DebugLog:IsShown() then NS.DebugLog:Hide() end
NS.State.debug = false

-- ── test mode and the sim (PL-R-CombatTrail F2: the audit's row 2) ───────────────────────────────
-- A start puts the sample history in place: built once a session now (MockFights.Dataset copies it),
-- 73 to 103 ms each time before. Each iteration starts from off; the session's first build is setup
-- (the first start below, untimed). The test mode start and a held race's state word redrew the hidden
-- list and Insights tab for the sample view a start applies (F6, F7 took that out).
local P = NS.Preview
P.Start({ mode = "test" }); P.Stop()
B:transition("testModeStart", function() P.Start({ mode = "test" }) end, {
    iters = 5, setup = function() P.Stop() end, ceilings = ceil("testModeStart") })
check(P.active == true, "test mode did not start")
-- Leaving a mode (CT-22): the sample let go, the windows it opened hidden, the store's view back.
B:transition("testModeStop", function() P.Stop() end, {
    iters = 5, setup = function() P.Start({ mode = "test" }) end, ceilings = ceil("testModeStop") })
check(not P.active, "test mode did not stop")
P.Start({ mode = "test" })
if IS_RETAIL then
    local words, wi = { "armed", "running" }, 0
    B:transition("testRaceSwitch", function() wi = wi % #words + 1; P.SetRace(words[wi]) end, {
        iters = 6, setup = function() if not P.RaceState() then P.TestRace("idle") end end,
        ceilings = ceil("testRaceSwitch") })
end
P.Stop()
B:transition("simStart", function() NS.Sim.Start("newbest") end, {
    iters = 5, setup = function() P.Stop() end, ceilings = ceil("simStart") })
check(NS.Sim.Running(), "the sim did not start")
B:transition("simStop", function() P.Stop() end, {
    iters = 5, setup = function() NS.Sim.Start("newbest") end, ceilings = ceil("simStop") })
check(not NS.Sim.Running(), "the sim did not stop")
P.Stop()
NS.Hud.Hide()

-- Back to the store and the client's own functions for the capture scene below.
NS.ResultsSource.Restore()
api.restore()
M.time = realTime
B:finish(true)
for _, rec in ipairs(B:results()) do
    if not rec.ok then
        failures[#failures + 1] = ("%s (%s) over its budget: %s"):format(rec.name, rec.kind, table.concat(rec.over, ", "))
    end
end

-- ── the scene: a fight open on session 1, the Combat Sequence capturing ─────────────────────────

M.__now = 100
meter.SetSession(1, { damage = 1000, dps = 100, duration = 10, spells = { { id = 133, dmg = 1000, dps = 100 } } })
M.InCombatLockdown = function() return true end
M.__inCombat = true
M.__fire("PLAYER_REGEN_DISABLED")
local CL = NS.CombatLog
local frame = CL.EventFrame()
check(CL.LiveStart() ~= nil, "no fight is open: every scenario would measure nothing")
check(frame ~= nil and frame.__scripts and frame.__scripts.OnEvent ~= nil,
    "the Combat Log holds no event frame in the fight: every scenario would measure nothing")
local onEvent = frame and frame.__scripts and frame.__scripts.OnEvent or function() end

-- The events' arguments, built once: the client hands fresh tables, which are the client's to pay for.
local GAIN = { addedAuras = { { auraInstanceID = 501, spellId = 12654, isHarmful = true,
                                isFromPlayerOrPlayerPet = true } } }
local LOSS = { removedAuraInstanceIDs = { 501 } }
local BUFF_GAIN = { addedAuras = { { auraInstanceID = 502, spellId = 1459, isHelpful = true } } }
local BUFF_LOSS = { removedAuraInstanceIDs = { 502 } }

-- The player's aura list for the diff: one buff, or none, by `diffHeld` (the table built once).
local DIFF_BUFF = { auraInstanceID = 601, spellId = 2825, isHelpful = true }
local diffHeld = false
local readAura = M.C_UnitAuras.GetAuraDataByIndex
M.C_UnitAuras.GetAuraDataByIndex = function(unit, i, filter)
    if unit == "player" and filter == "HELPFUL" and i == 1 and diffHeld then return DIFF_BUFF end
    if unit == "player" then return nil end
    return readAura(unit, i, filter)
end

local function logAuraDiff()
    diffHeld = not diffHeld
    onEvent(frame, "UNIT_AURA", "player", nil)
end
local function logAura()
    onEvent(frame, "UNIT_AURA", "target", GAIN)
    onEvent(frame, "UNIT_AURA", "target", LOSS)
end
local function logCast() CL.OnCast("player", 133, M.__now, false) end
local function busyFight()
    CL.OnCast("player", 133, M.__now, false)
    CL.OnCast("pet", 17253, M.__now, false)
    onEvent(frame, "UNIT_AURA", "player", BUFF_GAIN)
    onEvent(frame, "UNIT_AURA", "player", BUFF_LOSS)
    onEvent(frame, "UNIT_AURA", "target", GAIN)
    onEvent(frame, "UNIT_AURA", "target", LOSS)
end

local before = CL.Seq()
pair("logAura", logAura)
do
    local s0 = CL.Seq()
    for _ = 1, 10 do logAuraDiff() end
    check(CL.Seq() - s0 == 10, "the diff scenario drew no line each event: it would measure a silent walk")
end
pair("logAuraDiff", logAuraDiff)
NS.Perf.on = false
measure("logCast", N, logCast)
measure("busyFight", N, busyFight)
-- The DPS HUD's docked drawer open (CL-11b, modules/Hud_Log.lua): one repaint tick after a busy beat
-- (six new lines, five rows painted), and one with nothing new, which repaints nothing at all.
NS.Hud.Show()
NS.HudLog.SetShown(true)
local drawer = NS.HudLog.__ui()
check(drawer ~= nil and drawer.frame:IsShown(), "the drawer is not up: the paint scenarios would measure nothing")
measure("logPaint", N, function()
    busyFight()
    NS.HudLog.Paint()
end)
measure("logPaintIdle", N, function() NS.HudLog.Paint() end)
-- The HUD's every live beat places the drawer (Hud.lua's render): a place that moved nothing.
local hudFrame, logW = NS.Hud.Frame(), NS.Hud.LogWidth()
NS.HudLog.Place(hudFrame, 12, 0, logW)
measure("logPlaceIdle", N, function() NS.HudLog.Place(hudFrame, 12, 0, logW) end)
check(CL.Seq() > before, "no line was appended: the scenarios measured nothing")
check(CL.__ringCount() == NS.Constants.LOG.RING, "the ring is not full: the steady state was never reached")
NS.Perf.Note = realNote

for _, r in ipairs(results) do
    local ceiling = BYTE_CEILING[r.name]
    check(ceiling ~= nil and r.bytesPerIter <= ceiling,
        ("%s allocated %.1f bytes/iter, over its %s-byte ceiling"):format(r.name, r.bytesPerIter, tostring(ceiling)))
    local want = NOTES_PER_ITER[r.name]
    check(want ~= nil and math.abs(r.notesPerIter - want) < 1e-9,
        ("%s noted %.2f times/iter, pinned at %s"):format(r.name, r.notesPerIter, tostring(want)))
end

local byName = {}
for _, r in ipairs(results) do byName[r.name] = r end
for offName, onName in pairs(PAIRS) do
    local off, on = byName[offName], byName[onName]
    check(off ~= nil and on ~= nil, ("the pair %s / %s was not measured"):format(offName, onName))
    if off and on then
        check(off.bytesPerIter <= on.bytesPerIter + PAIR_NOISE,
            ("%s allocated %.1f bytes/iter, more than %s's %.1f: the off bracket is not free"):format(
                offName, off.bytesPerIter, onName, on.bytesPerIter))
        check(on.bytesPerIter <= off.bytesPerIter + PAIR_SLACK,
            ("%s allocated %.1f bytes/iter, over %s's %.1f by more than %d"):format(
                onName, on.bytesPerIter, offName, off.bytesPerIter, PAIR_SLACK))
    end
end

-- ── report ──────────────────────────────────────────────────────────────────────────────────────

print(("Ka0s Combat Trail \226\128\148 offline perf  (v%s, label '%s')"):format(tostring(NS.Version()), opts.label))
print()
-- Five columns, exactly: tests/_kit/run-automated-tests.sh counts scenarios structurally as the
-- five-field rows under this header.
print(("%-24s %8s %11s %10s %11s"):format("scenario", "iters", "ms/iter", "notes/iter", "bytes/iter"))
for _, r in ipairs(results) do
    print(("%-24s %8d %11.5f %10.2f %11.1f"):format(r.name, r.iterations, r.msPerIter, r.notesPerIter, r.bytesPerIter))
end
print()
print("timings are for orientation only \226\128\148 compare scenarios within a run, never across machines")
if #failures > 0 then
    print()
    print(("%d assertion%s FAILED:"):format(#failures, #failures == 1 and "" or "s"))
    for _, msg in ipairs(failures) do print("  - " .. msg) end
end

-- ── the record ──────────────────────────────────────────────────────────────────────────────────

local function writeRecord(path)
    local buckets = {}
    for _, r in ipairs(results) do
        buckets[r.name] = { calls = r.iterations, totalMs = r.totalMs, maxMs = r.msPerIter,
                            notesPerIter = r.notesPerIter, bytesPerIter = r.bytesPerIter }
    end
    local fh, err = io.open(path, "w")
    if not fh then
        io.stderr:write("cannot write " .. path .. ": " .. tostring(err) .. "\n")
        os.exit(2)
    end
    fh:write(NS.Perf.EncodeJSON({
        schema = 1, addon = "CombatTrail", source = "offline",
        version = tostring(NS.Version()), interface = 0, timestamp = os.time(),
        label = opts.label, buckets = buckets, failures = failures,
    }), "\n")
    fh:close()
    print("wrote " .. path)
end

if opts.out then writeRecord(opts.out) end

os.exit(#failures == 0 and 0 or 1)
