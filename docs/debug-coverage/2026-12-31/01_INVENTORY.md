# Combat Trail: debug coverage, inventory (2026-12-31)

- **Standard:** v2.153.1
- **Evaluated:** f00d70161d978eed7fef3d1c69db89c70f6e0d95
- **Clients:** Retail and WoW Forever (roster). One codebase; race mode, its window and auto-arm are Retail only.
- **LibKa0s:** v1.151.0, read from the vendored files.
- **Earlier bundles:** none. The newest audit (`docs/audits/2026-12-30/`) files no debug-logging deviation.
- **Read in the standard:** `debug-logging` whole; `releasing-§2` B18 and W7; `events-frames-taint-§8`;
  anti-patterns #90 and #91. In the other sections the check names, only the passages on debug output were looked up.
- **Commit gate:** Retail 2138 passed, 0 failed, 1 skipped; WoW Forever 2128 passed, 0 failed, 1 skipped, each in order and
  with four jobs; luacheck 0 warnings, 0 errors in 238 files; the seed tool's 37 tests pass.

Debug logging is off at every login and lasts one session (`NS.State.debug`).

## Flows and decision points

| Flow | Class | Where | Trace today |
|---|---|---|---|
| F1 login, saved settings upgraded | main | `core/Database.lua:380` | none (DC-2) |
| F2 combat starts, a fight begins | main | `modules/Fight.lua:349`, `modules/Fight.lua:408` | `[Fight] started`, bound, carried on, split |
| F3 fight ends and settles; encounter ends | main | `modules/Fight.lua:426`, `modules/Fight.lua:498` | a retry or a loss; the edges have none (DC-9) |
| F4 the HUD opens, goes live, fades, closes | main | `modules/Hud.lua:1152`, `modules/Hud.lua:257` | `[Hud] live`, `faded`; not whether it shows (DC-7) |
| F5 a cast on a lane; a lane shown or hidden | main | `modules/LaneCasts.lua:203`, `modules/LaneVisibility.lua:161` | `[Lanes]` for a guard on casts; none for the lane (DC-6) |
| F6 the meter read, the pet's part, the enemies | main | `modules/Meter.lua:423`, `modules/Recorder.lua:237` | `[Meter]` when it raises or folds (DC-10, DC-11) |
| F7 fight stored or skipped | main | `modules/Recorder.lua:383`, `modules/Recorder.lua:428` | `[Recorder]`, with a broad reason (DC-8) |
| F8 new-best toast | minor | `modules/BestToast.lua:395` | `[Toast]` for a new best only (DC-12) |
| F9 purge | main | `modules/Retention.lua:141` | `[Retention]`, never at login (DC-4) |
| F10 a stored fight deleted, noted, edited | main | `modules/Recorder.lua:169`, `modules/Recorder.lua:203`, `modules/Usage.lua:529` | none (DC-5) |
| F11 a race, from arm to result (Retail) | main | `modules/Race.lua:374`, `modules/Race.lua:784` | `[Race]`, `[Countdown]`, `[Callout]` (DC-13) |
| F12 a training dummy near, auto-arm (Retail) | minor | `modules/AutoArm.lua:211`, `modules/AutoArm.lua:226` | `[AutoArm]` |
| F13 Results, timeline, compare, gear | main | `modules/Results.lua:361` | `[Results]`, `[Timeline]`, `[Compare]`, `[Gear]`, `[TIMING]` |
| F14 a fight shared | minor | `modules/Share.lua:229` | `[Share]` when the send fails (DC-15) |
| F15 test mode and the sim | minor | `modules/Preview.lua:448`, `modules/Preview.lua:555` | `[Test]`; a refusal has none (DC-15) |
| F16 a setting written, refused, reset | main | `settings/Schema.lua:159`, `modules/LaneIgnore.lua:57` | `[Set]`, `[Cmd]`; the lane ignore lists have none (DC-14) |
| F17 profile switched, copied, reset, deleted | main | `core/Database.lua:346`, `core/Database.lua:376` | `[Set]`; none for a deletion (DC-3) |
| F18 turned off and on; skin picker | main; minor | `core/LifecycleSetup.lua:87`, `core/SkinSetup.lua:517` | `[Lifecycle]`, `[Lanes]`; none for the picker (DC-16) |

## The addon's own lines

About 100 sites, all through `NS.Debug`, `NS.DebugChanged`, `NS.DebugOnce` or the held login line.

| Tag | Files | Fires |
|---|---|---|
| `[Lanes]` | `modules/LaneCasts.lua`, `modules/LaneRender.lua`, `modules/LaneAnchor.lua` | on change, per event |
| `[Casts]`, `[CombatLog]`, `[Recorder]` | the module of each name | once per fight |
| `[Fight]`, `[Identity]` | `modules/Fight.lua`, `modules/Identity.lua` | per edge, per caught error |
| `[Meter]` | `modules/Meter.lua` | once per fight; per read when a call raises (DC-18) |
| `[Hud]`, `[Format]` | `modules/Hud.lua`, `modules/Format.lua` | per edge; on change |
| `[Race]`, `[Countdown]`, `[AutoArm]`, `[Callout]` | `modules/Race.lua`, `modules/RaceWindow.lua`, `modules/RaceClock.lua`, `modules/SimRace.lua`, `modules/Countdown.lua`, `modules/AutoArm.lua`, `core/CalloutSetup.lua` | per edge |
| `[Results]`, `[Timeline]`, `[Compare]`, `[Gear]`, `[Share]` | `modules/Results.lua`, `modules/Results_Source.lua` and the module of each view | per act |
| `[Retention]`, `[Loadouts]`, `[Toast]` | the module of each name | when something was done |
| `[Test]`, `[Probe]` | `modules/Preview.lua`, `modules/Probe.lua` | per act |
| `[Set]`, `[Skin]` | `core/Database.lua`, `core/SkinSetup.lua` | per act |

The library writes `[Debug]`, `[Init]`, `[Set]`, `[Cmd]`, `[Cfg]`, `[Launcher]`, `[Lifecycle]`, `[TIMING]`, `[Perf]` and
`[Diag]` through the sinks the addon passes it. Every descriptor with a `debug` field is given one.

## The report's sections (`modules/Diagnostics.lua`)

| Section | What it prints |
|---|---|
| identity | stored and code schema, fight format, profile, enabled, holds |
| settings | what differs from the defaults |
| store | fights, loadouts, gear sets, size |
| lanes | per lane: on, shown, decision (not its reason), icons, anchor mode |
| fight | state, session, meter, probe, the Combat Sequence's capture and aura tally |
| race (Retail) | state, mode, pending races, boards, the window, the beat, the countdown, the sample |
| windows | HUD, Combat Sequence, Results, timeline, compare, gear, toast (DC-17) |
| preview | test mode and the sim |
| timing | how long each window took to open |
| rejected | events the client refused |
