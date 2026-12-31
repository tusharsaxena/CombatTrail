# Combat Trail: debug coverage, coverage and counts (2026-12-31, third run)

## Each flow against the output

| Flow | Trace | Report | Not covered |
|---|---|---|---|
| F1 upgrade | `[Migrate]` | identity | |
| F2 fight begins | `[Fight]` | fight | |
| F3 fight ends | `[Fight]` | fight | |
| F4 HUD | `[Hud]` | windows | |
| F5 lanes | `[Lanes]` | lanes | |
| F6 meter read | `[Meter]`, `[Recorder]` | fight | |
| F7 stored or skipped | `[Recorder]` | store | |
| F8 toast | `[Toast]` | windows | |
| F9 purge | `[Retention]` | store | |
| F10 delete, note, used items | `[Recorder]` | store (the count) | |
| F11 race | `[Race]`, `[Countdown]`, `[Callout]` | race | |
| F12 auto-arm | `[AutoArm]` | race | |
| F13 Results and its views | `[Results]`, `[TIMING]` | windows | |
| F13a Insights figures | `[TIMING]` | timing, windows (the tab) | the filters picked on the Insights tab (see `03_FIX_LIST.md`, *Small leftover*) |
| F14 share | `[Share]` | none needed | |
| F15 test mode, sim | `[Test]` | preview | |
| F16 settings | `[Set]`, `[Cmd]` | settings | |
| F17 profiles | `[Set]` | identity | |
| F18 off and on, picker | `[Lifecycle]`, `[Lanes]`, `[Skin]` | identity | |

Three flows are left untraced on purpose, by the owner's ruling (`docs/debug.md`, *Not traced on purpose*): each cast drawn
on a lane, each read and redraw while a fight is live, and a window being dragged.

## The one new flow

From 100 stored fights on, an Insights filter or board tab is worked out a few milliseconds a frame. Each way it can end was
played with logging on:

| End | What the log says |
|---|---|
| Under 100 fights, drawn at once | `[TIMING] Insights filter: … ms` |
| Worked out in steps and drawn | the same line, then `[TIMING] insights: 5 steps, … ms of steps in all`, then `[TIMING] Insights figures: … ms` |
| Dropped, because the window closed | the filter's line with no `insights: … steps` line after it. Opened again, the pass runs and writes its two lines |
| Dropped by a newer filter | two filter lines, then one finished pass |
| Its work raises | the filter's line with no finished pass after it, and the error goes to the game's own error display. The addon catches nothing and hides nothing |

A tab shown again with nothing moved writes nothing, 100 times over.

## Bug reports tried

The same five as the earlier bundles: the one bug on record, and the four the addon's flows make likely.

| Report | From the log and the report now |
|---|---|
| "My hunter's pet damage goes to the wrong pet" (#14, open) | Yes. `[Meter] pet part: own source, creature <number>, … damage` names the pet that was read. The bug itself is still open. |
| "My casts do not show on the lane" | Yes. The guard on the cast, the rule that hides the lane, and a change to an ignore list are all in the log; the report has the reason too. |
| "The HUD did not open" | Yes. `fight … live, HUD closed: opens by hand only`, or whichever rule holds it. |
| "My fight was not saved" | Yes. `not stored: 12.0 s is under 30 s`, `not stored: bosses only`, or the content kind. |
| "My old fights are gone" | Yes, once logging is turned on in the same session: the login's purge line is held for it. A deletion is a line of its own. |

## Safe values, and nothing built while off

- Every debug call was read again. Each hands its values over as they are. `tests/test_debug_coverage.lua` reads the source of
  all of them on every run and fails on text built before the gate.
- `modules/LaneAnchor.lua:237` builds its text first, because the same text goes to chat. That is not debug work.
- A pet's GUID is taken apart in `modules/Meter.lua:338` only while logging is on, and only when the client lets it be read.
- No line holds a BattleTag, a note's words or a private message.

## The counts

Made headless, with the suite's fakes, by the script below. It is the earlier bundles' script with the Insights steps added
(3e1 to 3e6, S0, and a pass that raises). They are not counts from the game. The fakes run timers due together in no fixed
order, so three runs of each are given. The unchanged script was run too: its counts have not moved.

| | Retail | WoW Forever |
|---|---|---|
| Lines in a normal session, the earlier script | 158, 158, 158 | 123, 123, 123 |
| Lines in a normal session, with the Insights steps | 170, 173, 170 | 132, 138, 138 |
| Lines in the steady state (steps S0 to S6, 100 passes each) | 0 | 0 |
| Lines in the report, running | 61 of 1200 | 55 of 1200 |
| Lines in the report, stood down | 44 | 43 |
| Lines written with logging off | 0 | 0 |
| Texts the addon built for a debug line with logging off | 0 | 0 |
| Lines in one fight whose meter reads raise | 7, none of them in 100 HUD updates | the same |

The Insights steps add 15 lines in every run, and they grow the report by three timing rows (the tab, the filter, the figures).

Not measured: a profile's deletion (step 6g) reads 0 lines because the kit's AceDB never fires `OnProfileDeleted`. The line
is there; the suite plays the handler itself, and SM-CT-DL2 is its check in the game.

One Retail run:

```text
== logging on
    3  1a debug on
    0  1b a loading screen
   15  2a a 40 s fight, stored
   11  2b a 12 s fight
   12  2c a 12 s fight, the least length set to 30
    2  2d bosses only turned on
   10  2e a 40 s fight, filtered out
    2  2f bosses only reset
   11  2g a fight with the HUD set to open by hand
    2  2h HUD set to always
    3  2i the Player lane set to never show
    2  2j the Player lane back
    2  3a Results opened
    1  3b a fight selected
    1  3c a note saved
    1  3d a fight deleted
    1  3e /ct purge, nothing to remove
    3  3e1 Insights shown
    1  3e2 an Insights filter changed, a short history
    3  3e3 an Insights filter changed, worked out in steps
    1  3e4 the window closed while a pass runs
    3  3e5 opened again, the pass run
    4  3e6 the filter put back
    0  S0 100 Insights refreshes, nothing moved
    0  3f Results closed
    2  3g the Combat Sequence shown and hidden
    2  3h unlocked and locked
    3  4a a training dummy targeted
   26  4b a 30 s race, stored
    2  4c its result closed
    6  4d a race armed and canceled
    1  4e the dummy left
    6  5a test mode on
    3  5b test mode off
    4  5c the sim
    2  5d the sim stopped
    1  6a settings opened
    1  6b a setting changed
    1  6c a setting reset
    1  6d unknown verb
    3  6e profile created and switched
    2  6f profile switched back
    0  6g profile deleted
    3  6h stand-down
    1  6i a verb while disabled
    6  6j stand-up
    0  S1 100 beats inside a fight
    0  S2 100 lane visibility passes
    0  S3 100 HUD redraws
    0  S4 100 target events
    0  S5 100 purge timers with nothing to remove
    0  S6 100 casts out of combat
played apart, one fight whose meter reads raise: 7 lines, 0 of them in 100 beats
played apart, an Insights pass that raises: 1 lines, error passed on: boom, sign still up: true
normal session: 170   steady state: 0
report: 61
report, stood down: 44
cap: 1200
== logging off: lines written 0, buffer 0
texts built for a debug line with logging off: 0
```

One WoW Forever run:

```text
== logging on
    3  1a debug on
    0  1b a loading screen
   15  2a a 40 s fight, stored
   11  2b a 12 s fight
   12  2c a 12 s fight, the least length set to 30
    2  2d bosses only turned on
   10  2e a 40 s fight, filtered out
    2  2f bosses only reset
   11  2g a fight with the HUD set to open by hand
    2  2h HUD set to always
    3  2i the Player lane set to never show
    2  2j the Player lane back
    2  3a Results opened
    1  3b a fight selected
    1  3c a note saved
    1  3d a fight deleted
    1  3e /ct purge, nothing to remove
    3  3e1 Insights shown
    1  3e2 an Insights filter changed, a short history
    3  3e3 an Insights filter changed, worked out in steps
    1  3e4 the window closed while a pass runs
    3  3e5 opened again, the pass run
    4  3e6 the filter put back
    0  S0 100 Insights refreshes, nothing moved
    0  3f Results closed
    2  3g the Combat Sequence shown and hidden
    2  3h unlocked and locked
  n/a  4a a race
    6  5a test mode on
    3  5b test mode off
    4  5c the sim
    2  5d the sim stopped
    1  6a settings opened
    1  6b a setting changed
    1  6c a setting reset
    1  6d unknown verb
    3  6e profile created and switched
    2  6f profile switched back
    0  6g profile deleted
    3  6h stand-down
    1  6i a verb while disabled
    6  6j stand-up
    0  S1 100 beats inside a fight
    0  S2 100 lane visibility passes
    0  S3 100 HUD redraws
    0  S4 100 target events
    0  S5 100 purge timers with nothing to remove
    0  S6 100 casts out of combat
played apart, one fight whose meter reads raise: 7 lines, 0 of them in 100 beats
played apart, an Insights pass that raises: 1 lines, error passed on: boom, sign still up: true
normal session: 132   steady state: 0
report: 55
report, stood down: 43
cap: 1200
== logging off: lines written 0, buffer 0
texts built for a debug line with logging off: 0
```

## The measuring script

Run from the addon's root: `ka0s-bounded lua <path>/measure.lua`, with `verbose` to see the lines, and with
`KA0S_KIT_CLIENT=forever` for WoW Forever. It is not kept in the repository as a file.

```lua
-- measure.lua: one normal session of Combat Trail with debug logging on, then off (the suite's fakes throughout).
-- Run from the addon's root: ka0s-bounded lua <this file> [verbose]; KA0S_KIT_CLIENT=forever for WoW Forever.
local VERBOSE = arg and arg[1] == "verbose"
arg = { [0] = "./tests/run.lua" }
-- The suite's own loader, without its suites: tests/run.lua up to its list, then the block that shares it.
local src = assert(io.open("tests/run.lua")):read("*a"):gsub("\r", "")
local a = src:find("local shared = loadInstance()", 1, true)
local b = src:find("_G.CT_TEST = Kit.expose{", 1, true)
local c = select(2, src:find("\n}\n", b, true))
assert(loadstring(src:sub(1, a - 1) .. "local shared = loadInstance()\n" .. src:sub(b, c), "@tests/run.lua"))()
local T = _G.CT_TEST
local F = dofile("tests/race_fixture.lua")(T)
local realPrint = print
local real = { format = string.format, concat = table.concat, tostring = tostring }
local raised
local built                                     -- "file:line" -> calls, while counting
local function hook(tbl, name)
    tbl[name] = function(...)
        if built then
            local i = debug.getinfo(2, "Sl")
            local s = i and i.source or ""
            if s:find("/core/") or s:find("/modules/") or s:find("/settings/") then
                local k = s:gsub("^@", ""):gsub("^%./", "") .. ":" .. i.currentline
                built[k] = (built[k] or 0) + 1
            end
        end
        return real[name](...)
    end
end

local BOAR = { damage = 40000, dps = 1000, duration = 40,
    spells = { { id = 133, dmg = 30000, dps = 750 }, { id = 11366, dmg = 10000, dps = 250 } },
    enemies = { { name = "Angry Boar", creatureID = 1985, damage = 40000 } } }

local SHORT = { damage = 9000, dps = 750, duration = 12, spells = { { id = 133, dmg = 9000, dps = 750 } },
    enemies = { { name = "Angry Boar", creatureID = 1985, damage = 9000 } } }

local function session(on)
    local S = F.fresh{ target = F.BOAR_GUID }
    local NS, M = S.NS, S.M
    M.print = function() end
    NS.Print = function() end
    local forever = NS.Compat.IsForever()
    local buf, steps, last = NS.DebugLog.buffer, {}, 0
    NS.State.debug = false
    last = #buf
    local first = last
    local function step(name)
        steps[#steps + 1] = { name = name, n = #buf - last, from = last + 1, to = #buf }
        last = #buf
    end
    local function skip(name) steps[#steps + 1] = { name = name, n = -1, from = 1, to = 0 } end
    local clock = 100
    local function tick(dt) clock = math.max(clock, M.__now) + (dt or 0.3); F.run(S, clock) end
    local function slash(s) NS.Slash:OnSlash(s); tick() end
    local function set(path, v) NS.SetByPath(path, v); tick() end
    local sid = 25
    -- One fight of `len` seconds with a cast every two seconds; secret readings while it lasts.
    local function fight(len, sess, beats)
        sid = sid + 1
        local s = {}
        for k, v in pairs(sess) do s[k] = v end
        clock = math.max(clock, M.__now) + 10
        F.run(S, clock)
        S.meter.SetSession(sid, s); S.meter.SetSecret(true)
        F.enter(S, clock); F.run(S, clock + 0.25); F.hit(S, clock + 1, sid)
        for t = 2, len - 1 do
            if t % 2 == 0 then F.cast(S, clock + t, "succeeded", 133) end
            F.hit(S, clock + t, sid); F.run(S, clock + t)
        end
        local before = #buf
        for i = 1, beats or 0 do F.run(S, clock + len - 1 + i * 0.005) end
        local during = #buf - before
        S.meter.SetSecret(false)
        F.settle(S, clock + len); clock = clock + len + 12; F.run(S, clock)
        return during
    end
    built = (not on) and {} or nil

    if on then slash("debug on") end; step("1a debug on")
    M.__fire("PLAYER_ENTERING_WORLD", false, false); tick(); step("1b a loading screen")
    fight(40, BOAR); step("2a a 40 s fight, stored")
    fight(12, SHORT); step("2b a 12 s fight")
    set("history.minLength", 30); fight(12, SHORT); step("2c a 12 s fight, the least length set to 30")
    set("history.bossesOnly", true); step("2d bosses only turned on")
    fight(40, BOAR); step("2e a 40 s fight, filtered out")
    slash("reset history.bossesOnly"); step("2f bosses only reset")
    set("hud.show", "toggle"); fight(40, BOAR); step("2g a fight with the HUD set to open by hand")
    set("hud.show", "always"); step("2h HUD set to always")
    set("lanes.player.visibility.show", "never"); step("2i the Player lane set to never show")
    set("lanes.player.visibility.show", "always"); step("2j the Player lane back")
    local id = NS.Recorder.List()[1]; id = id and id.id
    slash("results show"); step("3a Results opened")
    if NS.Results.Select then NS.Results.Select(id); tick() end; step("3b a fight selected")
    NS.Recorder.SetNote(id, "a note"); tick(); step("3c a note saved")
    NS.Recorder.Delete(id); tick(); step("3d a fight deleted")
    slash("purge"); step("3e /ct purge, nothing to remove")
    -- Insights: at once over a short history, then in steps (both limits brought down to the fixture's store).
    slash("results insights"); step("3e1 Insights shown")
    local pane = NS.Results.__ui().insights
    pane:SetFilter("content", "world"); tick(); step("3e2 an Insights filter changed, a short history")
    local D, I = NS.InsightsData, NS.ResultsInsights
    local from, breaths = I.STEP_FROM, D.BREATHS_PER_STEP
    I.STEP_FROM, D.BREATHS_PER_STEP = 1, 5
    local function settle() local n = 0; while pane:Counting() and n < 500 do n = n + 1; tick(0.02) end end
    pane:SetFilter("content", "all"); assert(pane:Counting(), "no pass"); settle()
    step("3e3 an Insights filter changed, worked out in steps")
    pane:SetFilter("content", "world"); assert(pane:Counting(), "no pass"); slash("results hide")
    pane.frame:GetScript("OnHide")(pane.frame)   -- the fakes do not pass a parent's hide on to its children
    assert(not pane:Counting(), "still counting"); step("3e4 the window closed while a pass runs")
    slash("results show"); pane.frame:GetScript("OnShow")(pane.frame); settle(); step("3e5 opened again, the pass run")
    pane:SetFilter("content", "all"); settle(); I.STEP_FROM, D.BREATHS_PER_STEP = from, breaths
    slash("results show"); step("3e6 the filter put back")
    for _ = 1, 100 do pane:Refresh() end; steps[#steps + 1] = { name = "S0 100 Insights refreshes, nothing moved", n = #buf - last, from = last + 1, to = #buf }; last = #buf
    slash("results hide"); step("3f Results closed")
    slash("sequence show"); slash("sequence hide"); step("3g the Combat Sequence shown and hidden")
    slash("unlock"); slash("lock"); step("3h unlocked and locked")
    if forever then skip("4a a race") else
        M.__unitGUIDs.target, M.__unitNames.target = F.DUMMY_GUID, "Raider's Training Dummy"
        M.__fire("PLAYER_TARGET_CHANGED"); tick(); step("4a a training dummy targeted")
        clock = clock + 1; F.arm(S, 30, clock)
        local s0 = F.pull(S, clock + 1, 90); F.damage(S, 90, s0 + 1, s0 + 30, 1); F.settle(S, s0 + 31)
        clock = s0 + 45; F.run(S, clock); step("4b a 30 s race, stored")
        slash("race cancel"); step("4c its result closed")
        slash("race arm 30"); slash("race cancel"); step("4d a race armed and canceled")
        M.__unitGUIDs.target, M.__unitNames.target = F.BOAR_GUID, "Angry Boar"
        M.__fire("PLAYER_TARGET_CHANGED"); tick(5); step("4e the dummy left")
    end
    slash("test"); step("5a test mode on")
    slash("test"); step("5b test mode off")
    slash("sim start newbest"); step("5c the sim"); slash("sim stop"); step("5d the sim stopped")
    NS.OpenOptionsPanel(); tick(); step("6a settings opened")
    slash("set hud.width 320"); step("6b a setting changed")
    slash("reset hud.width"); step("6c a setting reset")
    slash("nosuchverb"); step("6d unknown verb")
    NS.db:SetProfile("Alt"); tick(); step("6e profile created and switched")
    NS.db:SetProfile("Default"); tick(); step("6f profile switched back")
    if NS.db.DeleteProfile then pcall(NS.db.DeleteProfile, NS.db, "Alt"); tick() end; step("6g profile deleted")
    slash("disable"); step("6h stand-down")
    slash("results show"); step("6i a verb while disabled")
    slash("enable"); step("6j stand-up")
    local normal = #buf - first
    NS.db.profile.skin.pickerSeen = true
    local during = fight(40, BOAR, 100)
    steps[#steps + 1] = { name = "S1 100 beats inside a fight", n = during, from = 1, to = 0 }; last = #buf
    S.meter.SetRaise("GetCombatSessionSourceFromID", "boom")
    during = fight(40, BOAR, 100)
    S.meter.SetRaise("GetCombatSessionSourceFromID", nil)
    raised = { n = #buf - last, beats = during }; last = #buf
    -- An Insights pass whose work raises, played apart.
    slash("results insights"); settle(); last = #buf
    I.STEP_FROM = 1
    local compute = D.Compute
    D.Compute = function() error("boom", 0) end
    pane:SetFilter("content", "world")
    local ok, err = pcall(function() for _ = 1, 20 do tick(0.02) end end)
    raised.insights = { n = #buf - last, ok = ok, err = err, counting = pane:Counting(), sign = pane.loading:IsShown() }
    D.Compute = compute; pane:Cancel(); pane.filters = D.Merged(nil); I.STEP_FROM = from; slash("results hide"); last = #buf
    for _ = 1, 100 do NS.LaneVisibility.Refresh() end; step("S2 100 lane visibility passes")
    for _ = 1, 100 do NS.Hud.Refresh() end; step("S3 100 HUD redraws")
    for _ = 1, 100 do M.__fire("PLAYER_TARGET_CHANGED") end; tick(); step("S4 100 target events")
    for _ = 1, 100 do NS.Retention.OnTimer() end; step("S5 100 purge timers with nothing to remove")
    for i = 1, 100 do M.__fire("UNIT_SPELLCAST_SUCCEEDED", "player", "C" .. i, 133) end; tick(); step("S6 100 casts out of combat")
    local eager = built; built = nil
    return NS, steps, buf, normal, eager, S
end

hook(string, "format"); hook(table, "concat"); hook(_G, "tostring")
local NS, steps, buf, normal = session(true)
realPrint("== logging on")
local steady = 0
for _, s in ipairs(steps) do
    realPrint(real.format("%5s  %s", s.n < 0 and "n/a" or s.n, s.name))
    if s.name:sub(1, 1) == "S" then steady = steady + s.n end
    if VERBOSE then for i = s.from, math.min(s.to, s.from + 40) do realPrint("         " .. real.tostring(buf[i])) end end
end
realPrint("played apart, one fight whose meter reads raise: " .. raised.n .. " lines, " .. raised.beats .. " of them in 100 beats")
realPrint("played apart, an Insights pass that raises: " .. raised.insights.n .. " lines, error passed on: " .. real.tostring(raised.insights.err) .. ", sign still up: " .. real.tostring(raised.insights.sign))
realPrint("normal session: " .. normal .. "   steady state: " .. steady)
for _, down in ipairs({ false, true }) do
    if down then NS.SetByPath("general.enabled", false) end
    local r = NS.DebugLog:BuildDiagnostics()
    realPrint((down and "report, stood down: " or "report: ") .. #r.lines)
    if VERBOSE then for _, l in ipairs(r.lines) do
        realPrint("     " .. (type(l) == "table" and (real.tostring(l.tag or l[1]) .. " " .. real.tostring(l.text or l.msg or l[2])) or real.tostring(l))) end end
end
realPrint("cap: " .. real.tostring(T.mocks.LibStub("LibKa0s-DebugLog-1.0").DIAG_MAX_LINES))

local _, _, buf2, n2, eager = session(false)
realPrint("== logging off: lines written " .. n2 .. ", buffer " .. #buf2)
local keys, total = {}, 0
for k in pairs(eager) do keys[#keys + 1] = k end
table.sort(keys)
-- Only calls on a line that hands text to a debug line count.
for _, k in ipairs(keys) do
    local file, line = k:match("^(.-):(%d+)$")
    local i, text = 0, ""
    for l in io.lines(file) do i = i + 1; if i >= tonumber(line) - 1 and i <= tonumber(line) then text = text .. l end end
    if text:find("[dD]ebug") or text:find("say%(") then
        total = total + eager[k]
        realPrint(real.format("%6d  %s", eager[k], k))
    end
end
realPrint("texts built for a debug line with logging off: " .. total)
```
