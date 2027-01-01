# Combat Trail: debug coverage, fix list (2026-12-31)

19 rows, 7 of them blocking. Each is for both clients unless it says Retail. None is in the newest audit
(`docs/audits/2026-12-30/`).

## Blocks a release

| Row | Stable id | Flow | Where | Rule |
|---|---|---|---|---|
| DC-1 | `DEBUG:unsafe:modules/Fight.lua:begin` | F2 to F14 | `modules/Fight.lua:358` | debug-logging-§4 |
| DC-2 | `DEBUG:missing:core/Database.lua:RunMigrations` | F1 | `core/Database.lua:380` | debug-logging-§8 |
| DC-3 | `DEBUG:missing:core/Database.lua:InitDB:OnProfileDeleted` | F17 | `core/Database.lua:376` | debug-logging-§8 |
| DC-4 | `DEBUG:missing:modules/Retention.lua:Sync` | F9 | `modules/Retention.lua:202` | debug-logging-§8 |
| DC-5 | `DEBUG:missing:modules/Recorder.lua:Delete` | F10 | `modules/Recorder.lua:169` | debug-logging-§8 |
| DC-6 | `DEBUG:missing:modules/LaneVisibility.lua:Decide` | F5 | `modules/LaneVisibility.lua:161` | debug-logging-§8 |
| DC-7 | `DEBUG:missing:modules/Hud.lua:goLive` | F4 | `modules/Hud.lua:1152` | debug-logging-§8 |

| Row | Before | After, with an example | Fires | Test |
|---|---|---|---|---|
| DC-1 | About 30 places in 17 files build text (`tostring(...)`, or two texts joined) before the log checks whether it is on. A played session with logging off built 55 such texts on Retail and 31 on WoW Forever. Two of them, `modules/Identity.lua:95` and `modules/Share.lua:241`, also hand a client error to `tostring` without asking first whether it is secret. | Each place passes the value itself, and the console turns it into text only while logging is on. The lines read as they do today, and a secret error shows as `<secret>`. | as today | logging off, the played session builds none; a secret error from the client logs `<secret>` |
| DC-2 | Nothing. Fourteen upgrade steps can change or drop saved settings at login, and none writes a line. | `[Migrate] v12 -> v14`, held from login and shown when logging starts. | once per login that upgrades | an old store upgraded with logging off, then on: the line is there once; a current store holds none |
| DC-3 | Nothing. Switching, copying and resetting a profile each write a line; deleting one does not. | `[Set] OnProfileDeleted 'Alt'` | per deletion | a profile deleted through the database gives one line |
| DC-4 | The purge that runs at every login can delete stored fights, but logging is always off then, so its line never lands. A purge that waits for combat or a sim is silent, and `/ct purge` that finds nothing or is refused answers in chat only. | `[Retention] purged 12 fight(s): 12 by age, 0 over the cap`, held from login and shown when logging starts; `[Retention] purge held: a fight is open`; `[Retention] purge: nothing to remove` | once per login that removes something; once per wait; per command | a login that purges, logging turned on after: the line is there once; 100 retries in one fight give one line |
| DC-5 | Nothing, for all three (`modules/Recorder.lua:169`, `modules/Recorder.lua:203`, `modules/Usage.lua:529`). | `[Recorder] fight 1798678910-8561 deleted`, `[Recorder] fight 1798678910-8561 note saved (6 characters)`, `[Recorder] fight 1798678910-8561 used items edited: 4 ticked`. The note's words are never logged. | per act | each act gives one line; the note text is not in it |
| DC-6 | Nothing. The report says only `decides=false`, not which rule hid the lane. | `[Lanes] player lane hidden: only in combat`, `[Lanes] player lane shown`, and the same reason in the report: `lane player shown=false decides=false why=only in combat` | on change | each rule played gives its reason; 100 unchanged passes give none |
| DC-7 | `[Hud] fight 1798678910-4 live (pace none)`, the same line whether the HUD is on screen or not. With the HUD set to open by hand it stays closed and the log still says the fight is live. Opening at the pull and closing it yourself write nothing. | `[Hud] fight 1798678910-4 live, HUD closed: opens by hand only (pace none)`, `[Hud] opened at the pull`, `[Hud] closed by the player` | once per fight; per open and close | each guard played (open by hand, in-combat switch, instances only, closed on this fight, General visibility) gives its reason |

The other places of DC-1: `modules/Fight.lua:260`, `:486`, `:566`; `modules/Hud.lua:284`, `:1164`, `:1344`;
`modules/Recorder.lua:383`; `modules/Race.lua:388`, `:430`, `:436`, `:469`, `:503`, `:631`, `:801`;
`modules/RaceWindow.lua:1044`, `:1186`, `:1203`; `modules/AutoArm.lua:226`; `modules/BestToast.lua:376`, `:398`;
`modules/Preview.lua:448`, `:555`; `modules/SimRace.lua:198`; `modules/Results_Timeline.lua:1064`;
`modules/Meter.lua:102`; `modules/LaneCasts.lua:203`, `:210`, `:282`; `modules/Format.lua:124`, `:186`, `:193`;
`modules/Identity.lua:95`; `modules/Share.lua:241`; `core/CalloutSetup.lua:93`. Most fire once per fight or per
event, so the cost is small. An unsafe line blocks whatever it costs.

## Does not block

| Row | Stable id | Flow | Where | Rule |
|---|---|---|---|---|
| DC-8 | `DEBUG:missing:modules/Filters.lua:Passes` | F7 | `modules/Filters.lua:25` | debug-logging-§8 |
| DC-9 | `DEBUG:missing:modules/Fight.lua:OnCombatEnd` | F2, F3 | `modules/Fight.lua:426` | debug-logging-§8 |
| DC-10 | `DEBUG:missing:modules/Meter.lua:ReadFinal` | F6 | `modules/Meter.lua:435` | debug-logging-§8 |
| DC-11 | `DEBUG:missing:modules/Recorder.lua:enemiesOf` | F6 | `modules/Recorder.lua:237` | debug-logging-§8 |
| DC-12 | `DEBUG:missing:modules/BestToast.lua:offer` | F8 | `modules/BestToast.lua:395` | debug-logging-§8 |
| DC-13 | `DEBUG:missing:modules/Race.lua:Finalize` | F11 | `modules/Race.lua:784` | debug-logging-§8 |
| DC-14 | `DEBUG:missing:modules/LaneIgnore.lua:Add` | F16 | `modules/LaneIgnore.lua:57` | debug-logging-§8 |
| DC-15 | `DEBUG:missing:modules/Preview.lua:Start` | F14, F15 | `modules/Preview.lua:437` | debug-logging-§8 |
| DC-16 | `DEBUG:missing:core/SkinSetup.lua:MaybeShowSkinPicker` | F18 | `core/SkinSetup.lua:517` | debug-logging-§8 |
| DC-17 | `DEBUG:missing:diagnostics:windows` | F4, F12, F13 | `modules/Diagnostics.lua:107` | debug-logging-§14 |
| DC-18 | `DEBUG:noise:modules/Meter.lua:Call` | F3 | `modules/Meter.lua:102` | debug-logging-§8 |
| DC-19 | `DEBUG:noise:modules/LaneRender.lua:Sync` | F17, F18 | `modules/LaneRender.lua:712` | debug-logging-§8 |

| Row | Before | After, with an example | Fires | Test |
|---|---|---|---|---|
| DC-8 | `[Recorder] fight 1798679016-4 not stored: filtered`, or `not stored: short` | `[Recorder] fight 1798679016-4 not stored: bosses only`, `not stored: dungeon is switched off`, `not stored: 12.0 s is under 30 s` | per fight, as today | each filter played gives its own words |
| DC-9 | Nothing. The log goes from the fight's start to its stored line, with no sign of when combat ended or whether the boss died. | `[Fight] fight 1798678910-1: combat ended after 40.0 s, waiting for the read`, `[Fight] encounter 2001 ended: killed`, `[Fight] fight 1798678910-1 parked: a new pull began` | per edge | one line per edge; a fight that carries on within the grace gives none beyond today's |
| DC-10 | When the pet has its own entry in the damage meter, as on Retail, nothing is logged. Open issue #14 (a Beast Mastery hunter's damage goes to the wrong pet) cannot be settled from a log. | `[Meter] pet part: own source, creature 165189, 12 345 damage, 4 spells`. The creature number, never the pet's name. | once per fight read | a pet with its own source gives one line with its creature number; a secret pet ID says `creature unknown` |
| DC-11 | The reason is dropped, and the fight can be stored as "Unknown target" with no word on why. | `[Recorder] enemies of session 26 not read: sealed` | once per failed session read | a sealed and a raising read each give one line; a good read gives none |
| DC-12 | Only a new best writes a line. | `[Toast] no toast for 1798678910-8561: first on its board`, `no toast ...: 2.1% behind the best`, `no toast ...: fight toasts are off` | once per stored fight or race | each reason played |
| DC-13 | A pull that never hits goes back to waiting in silence. A death reads as `combat ended before the buzzer`. A meter reset while armed writes nothing. `arm refused: meter_unavailable` drops the client's own reason. | `[Race] fight 1798678910-5 ended with no hit: still armed`, `[Race] you died at +12.40: incomplete`, `[Race] the meter was reset while armed`, `[Race] arm refused: meter_unavailable (<the client's words>)` | per event | each of the four played |
| DC-14 | Nothing. These lists do not go through the settings writer, so adding, removing or resetting a spell writes no line. | `[Set] lanes.player.ignore + 2649`, `[Set] lanes.player.ignore - 2649`, `[Set] lanes.player.ignore reset: 3 spells` | per change | add, remove and reset give one line each, from the command and from the page |
| DC-15 | Chat only (`modules/Preview.lua:437`, `modules/Preview.lua:502`, `modules/Share.lua:203`, `modules/Share.lua:209`). The stand-down also ends test mode without a line (`modules/Preview.lua:562`). | `[Test] sim refused: a fight is being read`, `[Share] refused: in combat`, `[Test] test off (stood down)` | per refusal | each refusal played |
| DC-16 | Nothing, though the picker can also turn test mode on. | `[Skin] picker held: in combat`, `[Skin] picker shown`, `[Skin] picker closed` | once per hold; per show and close | the picker asked for in combat, then shown and closed |
| DC-17 | `results shown=true rows=4 selected=none detail=false`. It leaves out the tab, the view and the filters, so "my fights are missing from the list" cannot be answered. `meter=false` gives no reason, the HUD line does not say what keeps it closed, and the auto-arm state that `modules/AutoArm.lua:360` already collects is never printed. | `results ... tab=fights view=<sort and filters> source=store`, `hud ... opened by=player closed because=<reason>`, `meter=false (<the client's words>)`, and on Retail `auto-arm events=true plates=1 session=true armed=false` | in the report only | each field read back from a set state; the report stays far under its cap |
| DC-18 | One `[Meter] <call> raised: <error>` line per read: 100 lines in 100 HUD updates, played with a meter whose reads raise. `modules/Identity.lua:95` has the same shape. | The same line, once per call and error. | once per distinct error | 100 raising reads give one line; a second, different error gives one more |
| DC-19 | `[Lanes] lanes synced`, which says nothing about the lanes, and twice for one stand-up. | `[Lanes] lanes synced: player on, pet off`, when that changes. | on change | a stand-up gives one line; a profile with another lane set gives one |

DC-1 also rests on `events-frames-taint-§8`. DC-8 is on a main flow, but the log already gives a reason, so it is not counted as blocking. DC-10 does not fix issue #14.

**Better left untraced** (to go in `docs/debug.md` under a `## Not traced on purpose` heading, with the ruling): each cast
drawn on a lane, each read and redraw while a fight is live, and a window being dragged before it is dropped.

## For LibKa0s

Nothing new. What this addon meets in the vendored copy is already open there, so it is not asked again:

- LibKa0s#184: the open timer builds its text while logging is off (`libs/LibKa0s/DebugLogTiming.lua`).
- LibKa0s#185: a drag in a color picker writes one line per step.
- LibKa0s#186: a list or a color prints as `<secret>` in a `[Set]` line. Here that hides `dummies.custom` and the late-cast
  ignore list.

## Side findings

- `modules/RaceWindow.lua:454` asks for the text "Combat Trail · Race · %s", and `locales/enUS_Race.lua:450` defines
  "Combat Trail Race · %s". English reads the same either way; a translation of the second would never be used.
- `modules/Retention.lua:289` and `:338` name `/ct diag`, which is `/ct diagnostics` now. Comments only.
- `docs/debug.md` says the `Share` tag covers "a share refused". It does not until DC-15 is built.
