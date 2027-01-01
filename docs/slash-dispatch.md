# Slash dispatch — Ka0s Combat Trail

How `/ct` and `/combattrail` are routed (documentation-§3, Tier 2: `NS.COMMANDS` carries eight or
more commands). The authority is `NS.COMMANDS` in `settings/Slash.lua`; `/ct help` prints it, and
this page must agree with it (`tests/test_docs.lua` checks that every verb is here).

## The dispatcher

- One LibKa0s-Slash-1.0 instance, built at the bottom of `settings/Slash.lua` from a descriptor:
  the slash words (`NS.SLASH_CMD`, `/` .. `NS.SLASH_LONG`), `NS.COMMANDS` passed in, the alias
  `options` → `config`, and the schema CLI's closures (`get`, `set` through `NS.SetByPath`, `findRow`,
  `allRows`, `applyDefault`).
- A bare `/ct` opens the settings panel.
- **The disabled gate.** While the `disabled` hold is taken every verb but the live set answers the one
  refusal line. The live set is the library's thirteen reserved verbs plus this addon's `lane`,
  `ignore` and `dummy` (`HOST_LIVE_VERBS`), which read and write the lanes' own settings and the
  training-dummy list as `get` and `set` do, and on Retail `race`, which answers its `ignore` word (the
  late-cast list's settings) and refuses every other word itself with the hold's one line (race plan
  ruling X10).
- **Per client.** `race` is declared `clients = { "retail" }` on its triple (clients-§4): the library
  leaves it out of the help and the landing page on WoW Forever, where typing it is an unknown verb.
  The degraded stub and `NS.RunVerb` apply the same gate. The schema CLI follows the rows: on Retail
  `list`, `get`, `set` and `reset` reach the Race mode page's rows, the race call-out's `callout.*` rows
  among them (`/ct set callout.size 150`, `/ct reset callout.voice`; the instance's own validation
  refuses what it would refuse, and the row's reaction re-applies the call-out; the glow's rows, such as
  `/ct set callout.glowThickness 5`, among them), and on WoW Forever no such path exists. The stock
  words have no row (`texts = false`, callout plan row C11): `/ct set|get callout.texts.<KEY>` and
  `callout.muted.<KEY>` answer that the setting is not found. `callout.point`, the call-out's
  drag-written place, has no row: the CLI does not list or reset it; Reset position on the Callout
  tab puts it back.
- **The perf hold.** Every feature verb is wrapped in `feature()`, which answers
  `NS.StoodDownRefusal()`'s line while a capture holds the addon down.
- **One handler per act.** A feature verb calls the same handler as the launcher menu and the key
  bindings (`core/CombatTrail.lua`), or hands its words to the owning module's `OnVerb(rest)` through
  `delegate`.
- **Degraded.** Without LibKa0s-Slash the file builds a stub that keeps the host verbs working, routes
  by the same table and applies the same gate; the schema CLI names the missing library.

## The verbs

| Verb | Arguments | Live while disabled | Handler |
|---|---|---|---|
| `help` | none | yes | the dispatcher's `PrintHelp` |
| `config` | none | yes | `NS.OpenOptionsPanel` |
| `skin` | none | no | `NS.RunSkinVerb` (core/SkinSetup.lua): the skin picker |
| `enable` | none | yes | writes `general.enabled` true through the seam |
| `disable` | none | yes | writes `general.enabled` false |
| `list` | none | yes | the schema CLI |
| `get` | `path` | yes | the schema CLI |
| `set` | `path value` | yes | the schema CLI, through `NS.SetByPath` |
| `reset` | `path` | yes | the schema CLI |
| `resetall` | none | yes | `NS.ShowResetAll`, which asks first |
| `debug` | `on`, `off`, `diagnostics`, or nothing (toggles the console) | yes | `NS.DebugLog:DebugVerb` |
| `diagnostics` | none | yes | `NS.DebugLog:RunDiagnostics` (modules/Diagnostics.lua's sections) |
| `perf` | the library's grammar (`/ct perf help`) | yes | `NS.Perf.OnCommand` |
| `version` | none | yes | the dispatcher's `CliVersion` |
| `results` | `show`, `hide`, `toggle`, or nothing; `insights` (the Insights tab, `Results.ShowTab`); `races` on Retail (the list on the Races filter, `Results.ShowRaces`) | no | `Results.OnVerb` |
| `hud` | `show`, `hide`, `toggle`, `pin`, `unpin`. `hide`, and `toggle` when it closes, take an open Race window with the HUD, each counting as the player's close (`Hud.HideWithRace`); `show` and `toggle`'s open open the HUD, and a Race window still wanted with it (one that hid with the HUD, W29); near a dummy `toggle`'s open opens the Race window too | no | `Hud.OnVerb` |
| `sequence` | `show`, `hide`, `toggle` or nothing (toggles), `detach`, `dock`: the Combat Sequence in its home, the DPS HUD's drawer or its own standalone window (`sequence.drawer.shown`, `sequence.home`, each a Combat Sequence page row written through `NS.SetByPath`); `/ct log` reaches it through the descriptor's `aliases` (`log = "sequence"`), and help lists `sequence` alone; opening it docked opens the HUD too; `pin` and `unpin` went with the attached state (owner feedback item 11); any other word prints the usage | no | `HudLog.OnVerb` |
| `lock` | none | no | writes `general.locked` true; `NS.ApplyLocked`: the DPS HUD and the windows, never the lanes (owner feedback item 15) |
| `unlock` | none | no | writes `general.locked` false; the HUD's and the windows' drag. The lanes stay as they are |
| `test` | none; on Retail `race [idle\|armed\|running\|result]` (test mode holding a sample race in that state, running when none; Race mode off refuses it in one line); on WoW Forever `notree` (test mode's sample fight read with no talent tree, so the DPS HUD's footer names the sample hunter alone and the pace bar reads as on a first fight; in test mode it switches the held fight in place; test-sim 2026-12-14 TS-3); on both clients `merged` (the same fight as a pet class reads it in combat: the pet's damage in your own figures and rows, no Pet figure on Retail and a dash on WoW Forever, the chart and the pace on the merged damage; it switches in place too; test-sim 2026-12-31 TS-2). `race` and `notree` are each absent on the other client, where `test` ignores them | no | `NS.ToggleTestMode`; `NS.TestRace`, `NS.TestNoTree`, `NS.TestMerged` (modules/Preview.lua) |
| `sim` | nothing (the step panel), `start scenario`, a scenario, or `stop` | no | `NS.RunSimVerb` (modules/Sim.lua, the library's sim grammar) |
| `purge` | none | no | `Retention.OnVerb` |
| `probe` | nothing, `start`, `stop` | no | `Probe.OnVerb` |
| `lane` | `player` or `pet`, then `on` or `off` | yes | `NS.Lanes.OnVerb` (settings/Lanes.lua) |
| `lanes` | `lock`, `unlock` or `toggle` (unlocks lanes that show no move boxes, locks lanes that do); any other word prints the usage (owner feedback item 15) | no | writes `general.lanesLocked` through the seam and runs `NS.ApplyLanesLocked` even when the value does not move, so an unlock always shows the lanes' edit overlay (settings/Slash.lua `doLanes`) |
| `ignore` | `add` or `remove` a spell, `list` (a report: the debug console, below), `reset`, then an optional `player` or `pet` | yes | `LaneIgnore.OnVerb` |
| `dummy` | nothing or `show` (a report: the debug console, below); `add [category]` (the target; `single` when none is typed), `remove [creature ID or name]` (the target when none), `capture` (the target, not marked), `defaults`. Both clients | yes | `Dummies.OnVerb` (modules/Dummies.lua) |
| `race` | Retail only. `arm [length]` (`90`, `1:30`, `3m`, `1m30s`; 0:10 to 15:00; none: the Race window's pick, else the length the next race arms at; a typed length becomes the window's pick, as in DPS Race), `cancel`, `show`, `hide`, `toggle` (the Race window, through `NS.SetRaceWindowShown`), `ignore [show\|add\|remove\|defaults] <spell>` (the late-cast ignore list; `show` is a report, below). Race mode off refuses the arm and the window in one line | `ignore` only | `RaceVerb.OnVerb` (modules/RaceVerb.lua) |

The sim's scenarios are `Sim.SCENARIOS`: `newbest`, `behind`, `first`, `short` and `lost`, then on Retail
Race mode's eight (modules/SimRace.lua): `race-newbest`, `race-behind`, `race-first`, `race-incomplete`,
`race-died`, `race-flagged`, `race-shared` and `race-sticky`, refused in one line with Race mode off.
A fight scenario plays 15 s in real time (`Sim.LENGTH`; its step window reads *Fighting (15 s)*), under
Retail's 30 s minimum length, so `newbest`, `behind`, `first` and `lost` are exempt from the minimum
and judged by the rest of the recording filters; `short` has its own 10 s and is judged by the
player's own minimum, so its card reads *Not saved: shorter than N s* (callout plan row C10).
The step window docks right of the DPS HUD, or left of it when the right has no room; on Retail,
while the Race window is on screen (a race scenario's *Armed* step on), it docks beside whichever of
the Race window and the HUD reaches further right (the Race window attached RIGHT, the HUD attached
LEFT, the wider one attached TOP or BOTTOM), so it covers neither, and the Race window's show and hide dock a shown step window again
(`Sim.Redock`; a hidden one stays hidden, a point dragged this session holds; callout plan row C12).

**The refusals** (test-sim 2026-12-09 TS-3; preview-mode, *The in-game simulator*). Test mode and the
sim each refuse in one line in combat, while a real fight is still being read and, on Retail, while a
real race is armed or racing (`Preview.Refusal`). The sim also refuses while test mode is on (*Sim mode
is not available in test mode.*), in an instance and in a group (`Preview.SimRefusal`, reading
`NS.Compat.InInstance` and `InGroup` at call time), on every start route: `start <scenario>`, the bare
scenario word, the step window's Start and the preview's own sim start. Test mode refuses while a sim
runs (*Test mode is not available while a sim runs.*), so neither switches to the other in place; a
refused start leaves its Master controls box unticked. A sim already playing is no refusal: a new
scenario switches it in place. While a sim runs `/ct purge` refuses in one line (*Purge is not
available while a sim runs.*) and the daily purge waits for it to end (TS-13).

**What the sim does not play, and why** (test-sim 2026-12-09 TS-18; preview-mode, *Kept current at
every release*: an event the player can meet has a scenario, or this list says why it has none).

- *The HUD opens on the pull and closes N s after.* The sim opens the HUD itself and holds it, so its
  steps stay readable beside it; the fade would start only after the card, the moment the Results
  window opens. Covered by the HUD state cases (`tests/test_hud_states.lua`).
- *Not saved: filtered out* and *Not saved: no readable character*. The first depends on the
  player's own content filters, which the sim never writes; the second is a live-only fault. Covered
  by the recorder cases (`tests/test_record.lua`).
- *The pet is summoned or dismissed mid-fight.* The sample is a hunter whose pet is always out.
  Covered by the lanes and meter cases.
- *A training dummy is targeted: auto-show and auto-arm.* A scenario would have to answer the target
  reads (`UnitGUID("target")`) through the seam, and the seam wraps nothing by design
  (core/SimSetup.lua).
- *A race resumed after `/reload`.* A reload ends every session-only store, the sim's included, so
  it cannot be a scenario.
- *On Retail, the call-out's CANCELED and TIME_UP, and a race restart.* Deferred (TS-10): a
  `race-canceled` and a `race-restart` scenario cost more than the rare state they would show, and
  TIME_UP needs a race that never reads, which a sample may not reach.
- *Folding or expanding a window* (the minimize mark on the DPS HUD, the Race window, the Results
  window and the detached Combat Sequence). The fold is a stored profile key
  (`hud.window.folded`, `raceWindow.folded`, `results.window.folded`, `sequence.window.folded`;
  standalone-windows, *The minimize mark*), and a sim never writes SavedVariables (preview-mode, *The
  in-game simulator*), so folding stays the player's own act during any scenario, never a step
  (test-sim 2026-12-14 TS-4). The scenario plays on under a fold and the step panel stays; a folded
  window's band carries the fold's marker, *SIM* (FF-3); expanding catches up with every line and the card the
  fight reached; and the *Results window* step opens a folded Results window folded. Covered by
  `tests/test_sim.lua`, `tests/test_sim_race.lua` and `tests/test_minimize.lua`, and by SM-CT-M22.
- *Locking a window, or changing General > Window's fade.* Both are stored profile keys
  (`general.locked`, `sequence.window.locked`; `general.fade`, `general.fadeIn`, `general.fadeOut`, `general.toolScale`),
  and a sim never writes SavedVariables (preview-mode, *The in-game simulator*), so each stays the
  player's own act during any scenario, never a step (test-sim 2026-12-16 TS-4). Every window a step
  opens or a stop lets go fades through the fader (standalone-windows, *Fading in and out*), and a
  locked window's grip stays hidden in either mode (standalone-windows, *Locking*). Covered by
  `tests/test_fade.lua` (its test mode and sim cases) and `tests/test_grip_lock.lua`, and by
  SM-CT-M24 and SM-CT-M25.
Both verbs draw one fixed showcase (modules/MockFights.lua, modules/MockRaces.lua), the same on every
character, and the alerts a scenario earns (callout plan row C6). Bare `/ct test` stays the HUD's,
the lanes' and the Results window's alone: no toast, no call-out. `/ct test race result` adds the
new-best toast's preview and the call-out's NEW_BEST; `running` is a still frame (owner, 2026-11-14):
its clock holds at 0:18, so it shows no center countdown and no STOP; only the sim's race scenarios
count down. In `/ct sim`, `newbest` toasts its save (`toast.fights`) and says NEW_BEST on Retail with
Race mode on; a race scenario counts down to the sample's own endsAt (`RaceSample.EndsAt`) and shows
STOP at its buzzer, `race-newbest` then toasts (`toast.races`) and says NEW_BEST, and
`race-incomplete` and `race-died` say FAILED as they end, by the rule a real race's words follow
(callout plan row C9). Every stop and switch of either takes the
toasts and the call-out down (`Countdown.EndSample`, `BestToast.EndSample`), and nothing writes a
record or a best.

The Race window has no launcher entry (race plan ruling X17). On Retail it has a key, *Toggle Race
window* (`Bindings_Mainline.xml`, the owner's decision of 2026-11-13, superseding ruling X18's
deferral; a documented deviation), whose button runs the same handler as `/ct race toggle`
(`NS.ToggleRaceWindow`). `/ct race show`, `toggle` and `arm` work in a macro too. The DPS HUD's
title-bar Race button (race window redesign ruling O6) runs the same `toggle`. Neither the race verb
nor the flag ever touches the DPS HUD.

## Adding a verb

See [`common-tasks.md`](common-tasks.md), *Add a slash verb*.
