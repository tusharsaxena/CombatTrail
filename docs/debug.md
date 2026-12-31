# Debug — Ka0s Combat Trail

The debug surfaces (documentation-§3, Tier 2; debug-logging). The console is LibKa0s-DebugLog-1.0's,
set up in `core/DebugLogSetup.lua`; the library documents the console itself.

## The console and the flag

- `/ct debug` opens and closes the console; `/ct debug on` and `/ct debug off` set the logging
  flag, which is session-only (`NS.State.debug`) and off after every reload. General → Master
  controls carries the console as *Debug console*; the logging flag is a developer knob, drawn on no
  tab (options-ui-§15), and keeps its schema path `general.debug` for `/ct set`.
- Every line goes through the gated sink `NS.Debug(tag, fmt, ...)`, which costs nothing while the flag
  is off: a call hands over its values as they are and never builds text first (`tests/test_debug_coverage.lua`
  reads every call), and the console writes a secret value as `<secret>`. The console's **Copy** lifts the whole buffer out.

## Tags

| Tag | Written by |
|---|---|
| `Lanes` | LaneCasts, LaneRender, LaneAnchor: registration rebuilds, refused events, the stand-down's dropped casts, the guards that keep a cast off a lane, a listener that raised; a lane shown, or hidden and by which rule, and which lanes a sync found on (each written when it changes) |
| `Casts`, `Identity`, `Fight`, `Meter` | The fight pipeline: a cast list, the end of combat and the wait for the read, a fight parked by a new pull, an encounter's result, a pet read from a meter source of its own (by its creature number, never its name), an identity read, the state machine's edges, a meter or identity call that raised (once for each different error) |
| `CombatLog` | The Combat Sequence's capture: an event the client refused, and each fight's lines kept and dropped as it is saved |
| `Race` | Race mode (Retail): the engine's arm and its refusals (with the client's own words when it gave any), a meter reset while armed, a pull that ended with no hit, the clock, the buzzer, an early combat end or a death, a late cast, a restart, a cancel and the read; the race beat on and off (RaceClock); the Race window built, its state changes and a result card's race deleted (RaceWindow); a sim race armed, started and read (SimRace) |
| `AutoArm` | Auto-show and auto-arm (Retail): a dummy session beginning and ending, an auto-arm and its refusal, an auto-arm canceled by a target change |
| `Countdown` | The race's final seconds (Retail): the call-out handed the race's countdown, the buzzer's STOP, and each word a race or a sample says (NEW_BEST, FAILED) |
| `Callout` | LibKa0s-Callout-1.0's own lines (Retail): a voice file the copy does not carry, text to speech unavailable, a host callback that raised |
| `Toast` | The new-best toast: a new best queued with its gain, a stored fight or race with no toast and why (first on its board, how far behind the best, its kind switched off), and the toast shell's own lines |
| `Recorder` | A fight stored, or not and why (the length against the least one, bosses only, the content kind switched off), the enemies that could not be read, a fight deleted, its note saved (its length, never its words) or removed, and its used items edited |
| `Loadouts` | A loadout interned |
| `Retention` | A purge and what it removed (a login's is held until logging is turned on), a purge that waits and for what (once a wait), and what `/ct purge` found or why it was refused. The daily purge that finds nothing is silent |
| `Hud`, `Format` | Every open and close of the HUD with its cause (at the pull, at the first hit, by the player, near a training dummy, for the race; by the player, by its fade, with its fight), and a live fight that finds it closed, with the rule that keeps it so; a formatter constructor passed over and why, and which path served a number (written when it changes) |
| `Results`, `Timeline`, `Compare`, `Gear`, `Share` | The Results window and its modals; a share refused (in combat, the client has chat locked, the line is too long) or failed |
| `Probe` | The probe's arm, samples and disarm |
| `Test` | Test mode and the sim starting, stopping (the stand-down's included) and refused, with what refused them |
| `Migrate` | The saved data upgraded at a login, `v12 -> v14`; held until logging is turned on, since it is off at every login |
| `Skin`, `Set` | A skin applied, the skin picker held by combat, shown and closed; a profile switched, copied, reset or deleted, a setting written, or a lane's ignore list changed |
| `Cmd`, `Perf` | The dispatcher's refusals, the perf harness |

## Not traced on purpose

Flows the owner ruled out of the log (debug-logging-§8), each with its reason:

| Flow | Why | Ruled |
|---|---|---|
| Each cast drawn on a lane | A line a cast would push everything else out of the log; the guards that keep a cast off a lane are traced | 2026-12-31 |
| Each read and redraw while a fight is live | Several a second; the fight's start, end and read are traced, and a call that raises is one line | 2026-12-31 |
| A window while it is being dragged | A line a frame; the place it is dropped at is in its settings | 2026-12-31 |

## The diagnostics report

`/ct diagnostics` writes a plain-text report into the console after the trace (debug-logging-§14),
so one **Copy** carries both; it turns logging on first. The library writes the markers and the
identity header (brand, version, client build, locale, the running LibKa0s minors, the state);
`modules/Diagnostics.lua` adds this addon's sections:

| Section | Says |
|---|---|
| `identity` | The stored and code schema versions and the fight format, the profile, enabled, stood down, the holds |
| `settings` | Every row that differs from its default |
| `store` | The stored fights, the loadouts, the gear sets, the estimated size |
| `lanes` | Each lane on or off, the cast registrations and listeners, and per lane: shown, the visibility decision and the rule that hides it (`why=`), the icons showing, the anchor mode, unlocked |
| `fight` | The fight state machine's state, the current fight's id and session, the meter (off: with the client's own words), the fights the chart holds, the probe armed; the Combat Sequence's capture (`combat sequence registered= refused= lines=`, CombatLog.Diagnose) and its aura tally since the last capture began, three `combat sequence aura …` lines: the UNIT_AURA events and their update info, the gains and why each drew no line, the losses and the walks (R5-CT-03) |
| `race` | Retail only, after `fight`: the race state, Race mode on or off, the race's fight and session, the pending races (`db.global.pendingRaces`), the race boards the bests hold; the Race window (shown, body, attached, side, matched: whether it takes the DPS HUD's height); the race beat (`race beat on=`, RaceClock.Diagnose, whose answer also carries `every`, the beat's interval at `hud.refreshRate`, for the suites; the report prints `on` alone); the countdown (the number the call-out shows, what is scheduled: the lead-in timer and the call-out's countdown, the owner); the sample race (`RaceSample.Diagnose`); auto-show and auto-arm (`auto-arm events= plates= session= armed=`, AutoArm.Diagnose) |
| `windows` | The HUD's state, body, pin and lock, what opened it last and what keeps it closed (`opened by=`, `closed because=`; Hud.Diagnose; its answer also carries `beatEvery`, the HUD's own beat's interval at `hud.refreshRate` while it runs, which the report does not print); the Results window (its tab, its list's sort and the filters that differ from the shipped view, `source=store` or `sample`), the timeline, the compare and the gear view; the new-best toast (shown, waiting, key) |
| `preview` | Test mode and the sim: active, mode, phase (`race <state>` while test mode holds a sample race), scenario (`Preview.Diagnose`, `Sim.Diagnose`) |
| `rejected` | Event names the client refused (`NS.rejectedEvents`) |

While stood down, the runtime sections print "stood down: runtime state released"; the settings and
store still print. The README's *Reporting a bug* tells players how to send it.

## Reports

A report is a multi-line read-out a player asks for by name, to inspect or to share (the owner's
report-routing ruling of 2026-11-08, LibKa0s#79). Each one goes through the library's `D:Report`: it is
written to the console whether or not logging is on, under the `Report` tag after a `/ct <verb>`
header, the console opens if it is hidden, and chat gets exactly one line, `<title>: N lines written
to the debug console. Use Copy to share it.` The report verbs:

| Verb | Writes | Stays in chat instead |
|---|---|---|
| `/ct ignore list [player\|pet]` (`LaneIgnore`) | The lane's ignored spells, one a line | An empty list: "The Pet lane ignores no spells." |
| `/ct dummy` and `/ct dummy show` (`Dummies`) | Your training dummies, the built-in count and the switched-off built-ins; `defaults` acknowledges in chat, then writes it | — |
| `/ct race ignore [show]` (`RaceVerb`, Retail) | The late-cast ignore list | An empty list: "The late-cast ignore list is empty." |
| `/ct probe` (`Probe`) | The probe report, under the `Probe` tag; while the probe still watches the next fight, its last line says so | `start` and `stop` acknowledge in chat and write nothing; an unknown word is the usage line |

A usage line or a refusal inside a report verb is said in chat and writes nothing, and the add,
remove and reset confirmations stay in chat. With the library absent, the stub's `Report` streams
the lines to chat with no pointer. `/ct diagnostics` writes its own report (above); `/ct perf`'s is
the library's.

## The probe

`/ct probe` is a debug surface too: it is one of the reports above. Its steps are in
[`smoke-tests.md`](smoke-tests.md), *The probe*.

With a pet out, each meter sample (5 s into combat and 2 s after it) adds one line on the pet's rows
in the player's source, the folding client's shape (WoW Forever): how many rows, how many carry a
secret creature name, how many plainly name a creature and how many of those have a secret amount,
whether the player's total is secret, and what the HUD's live read made of it: `split` (every value
plain, so the HUD shows the pet's live figure and your own part), `dash` (something secret: the
merged figure and a dashed Pet row), `own source` (the pet answers a meter source of its own, as on
Retail) or `none` (SM-CT-P8). It only counts: no value is printed or compared.
