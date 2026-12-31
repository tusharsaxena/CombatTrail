# Combat Trail: debug coverage, inventory (2026-12-31, third run)

- **Standard:** v2.154.0
- **Evaluated:** ccc957a11084a3fcd1eda586252180692ffe3775
- **Clients:** Retail and WoW Forever (roster). One codebase; race mode, its window and auto-arm are Retail only.
- **LibKa0s:** v1.152.0, read from the vendored files.
- **Earlier bundles:** `docs/debug-coverage/2026-12-31/`, 19 rows, all built; `docs/debug-coverage/2026-12-31-2/`, nothing to fix.
- **Newest audit:** `docs/audits/2026-12-31-2/`, which files no debug-logging deviation.
- **Changed since the second run:** the Insights figures of a long history are worked out in steps (CT-25), two Lanes rows are
  text boxes (SET-5), nine locale keys nobody read or that were given twice are gone (CT-24), and comments. Only the first is
  a flow. The rest of this inventory was read again only where those changes reach it.
- **Commit gate, with this bundle in place:** Retail 2182 passed, 0 failed, 1 skipped; WoW Forever 2171 passed, 0 failed,
  1 skipped, each in order and with four jobs; luacheck 0 warnings, 0 errors in 240 files; the seed tool's 37 tests pass; no
  function above CCN 15.

Debug logging is off at every login and lasts one session (`NS.State.debug`).

## Flows and decision points

| Flow | Class | Where | Trace |
|---|---|---|---|
| F1 login, saved settings upgraded | main | `core/Database.lua:397` | `[Migrate]`, held until logging is on |
| F2 combat starts, a fight begins | main | `modules/Fight.lua:349`, `modules/Fight.lua:408` | `[Fight]` started, bound, carried on, parked, split |
| F3 fight ends and settles; encounter ends | main | `modules/Fight.lua:427`, `modules/Fight.lua:500` | `[Fight]` combat ended, encounter ended with its result, a retry, a loss |
| F4 the HUD opens, goes live, fades, closes | main | `modules/Hud.lua:1176`, `modules/Hud.lua:279` | `[Hud]` each open and close with its cause; a live fight with the HUD closed, and why |
| F5 a cast on a lane; a lane shown or hidden | main | `modules/LaneCasts.lua:205`, `modules/LaneRender.lua:692` | `[Lanes]` the guard on a cast; the lane shown, or hidden and by which rule |
| F6 the meter read, the pet's part, the enemies | main | `modules/Meter.lua:441`, `modules/Recorder.lua:247` | `[Meter]` folded, own pet source, a raise once; `[Recorder]` enemies not read, and why |
| F7 fight stored or skipped | main | `modules/Recorder.lua:439`, `modules/Recorder.lua:407` | `[Recorder]` stored, or the filter and its values |
| F8 new-best toast | minor | `modules/BestToast.lua:399` | `[Toast]` the gain, or why there is none |
| F9 purge | main | `modules/Retention.lua:144`, `modules/Retention.lua:231` | `[Retention]` what went, a wait, a refusal; the login's is held until logging is on |
| F10 a stored fight deleted, noted, edited | main | `modules/Recorder.lua:169`, `modules/Recorder.lua:212`, `modules/Usage.lua:543` | `[Recorder]` |
| F11 a race, from arm to result (Retail) | main | `modules/Race.lua:374`, `modules/Race.lua:786` | `[Race]`, `[Countdown]`, `[Callout]` |
| F12 a training dummy near, auto-arm (Retail) | minor | `modules/AutoArm.lua:211`, `modules/AutoArm.lua:226` | `[AutoArm]` |
| F13 Results, timeline, compare, gear | main | `modules/Results.lua:361` | `[Results]`, `[Timeline]`, `[Compare]`, `[Gear]`, `[TIMING]` |
| F13a the Insights figures, new since the second run | main | `modules/Results_Insights.lua:1290`, `modules/Results_Insights.lua:1260`, `modules/Results_Insights.lua:1238` | `[TIMING]` the filter changed; the pass finished, with its steps; the figures drawn |
| F14 a fight shared | minor | `modules/Share.lua:235` | `[Share]` a refusal and a failed send |
| F15 test mode and the sim | minor | `modules/Preview.lua:443`, `modules/Sim.lua:265` | `[Test]` on, off, refused |
| F16 a setting written, refused, reset | main | `settings/Schema.lua:159`, `modules/LaneIgnore.lua:64` | `[Set]`, `[Cmd]`, the lane ignore lists included |
| F17 profile switched, copied, reset, deleted | main | `core/Database.lua:345`, `core/Database.lua:374` | `[Set]` |
| F18 turned off and on; skin picker | main; minor | `core/LifecycleSetup.lua:87`, `core/SkinSetup.lua:469` | `[Lifecycle]`, `[Lanes]`, `[Skin]` |

A saved Results or Insights view (`modules/Results_Fights.lua:1069`, `modules/Results_Insights.lua:931`) and a window's place
write no line. They are named non-setting state, which debug-logging-§10 leaves out of the log, and the player is told in chat.

## The addon's own lines

About 175 calls, all through `NS.Debug`, `NS.DebugChanged`, `NS.DebugOnce` or the held login line.

| Tag | Files | Fires |
|---|---|---|
| `[Lanes]` | `modules/LaneCasts.lua`, `modules/LaneRender.lua`, `modules/LaneAnchor.lua` | on change, per event |
| `[Casts]`, `[CombatLog]` | the module of each name | once per fight |
| `[Recorder]` | `modules/Recorder.lua`, `modules/Usage.lua` | once per fight; per act on a stored one |
| `[Fight]`, `[Identity]` | `modules/Fight.lua`, `modules/Identity.lua` | per edge; once per different error |
| `[Meter]` | `modules/Meter.lua` | once per fight; once per different error |
| `[Hud]`, `[Format]` | `modules/Hud.lua`, `modules/Format.lua` | per edge; on change |
| `[Race]`, `[Countdown]`, `[AutoArm]`, `[Callout]` | `modules/Race.lua`, `modules/RaceWindow.lua`, `modules/RaceClock.lua`, `modules/SimRace.lua`, `modules/Countdown.lua`, `modules/AutoArm.lua`, `core/CalloutSetup.lua` | per edge |
| `[Results]`, `[Timeline]`, `[Compare]`, `[Gear]`, `[Share]` | `modules/Results.lua`, `modules/Results_Source.lua` and the module of each view | per act |
| `[Retention]`, `[Loadouts]`, `[Toast]` | the module of each name | when something was done, or was not and why |
| `[Test]`, `[Probe]` | `modules/Preview.lua`, `modules/Sim.lua`, `modules/Probe.lua` | per act |
| `[Set]`, `[Skin]` | `core/Database.lua`, `modules/LaneIgnore.lua`, `core/SkinSetup.lua` | per act |
| `[Migrate]` | `core/Database.lua` | once a login, held |

The library writes `[Debug]`, `[Init]`, `[Set]`, `[Cmd]`, `[Cfg]`, `[Launcher]`, `[Lifecycle]`, `[TIMING]`, `[Perf]` and
`[Diag]` through the sinks the addon passes it. Every descriptor with a `debug` field is given one,
the Insights stepper included (`modules/Results_Insights.lua:1246`).

## The report's sections (`modules/Diagnostics.lua`)

| Section | What it prints |
|---|---|
| identity | stored and code schema, fight format, profile, enabled, holds |
| settings | what differs from the defaults |
| store | fights, loadouts, gear sets, size |
| lanes | per lane: on, shown, the decision and its reason, icons, anchor mode |
| fight | state, session, meter (off: with the client's reason), probe, the Combat Sequence's capture and aura tally |
| race (Retail) | state, mode, pending races, boards, the window, the beat, the countdown, the sample, auto-arm |
| windows | HUD (what opened and closed it last), Combat Sequence, Results (tab, view, source), timeline, compare, gear, toast |
| preview | test mode and the sim |
| timing | how long each window took to open |
| rejected | events the client refused |
