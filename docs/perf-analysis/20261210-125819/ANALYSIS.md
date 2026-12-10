# Analysis — 20261210-125819

- **Addon:** CombatTrail 0.1.0 (record schema 2, client interface 120107 — Retail)
- **Record validated:** dump `addon` = `CombatTrail`, the repository this bundle sits in; dump
  `version` = `0.1.0`, matching `CombatTrail.toc:5` (`## Version: 0.1.0`); dump `schema` = 2,
  matching the vendored `libs/LibKa0s/Perf.lua:54` (`lib.SCHEMA = 2`). Both arms have frames (8424 and
  72), so the delta was computed rather than zeroed. Every rounded figure in [`report.md`](report.md)
  reconciles with the four-decimal figure in [`dump.json`](dump.json), and the report's delta (+0.24)
  is the dump's 0.2430. The lead session did the validation, and it was re-checked here. Nothing
  failed. One thing outside the checklist does not line up: the dump's `interface` is **120107**, and
  the TOC's Retail half reads **120105** (`CombatTrail.toc:1`, `## Interface: 120105, 16001`). The
  client is newer than the TOC says. That is reported, not corrected.
- **Captured:** 2026-12-10 12:58 local (the record's `timestamp`, 1796887699, which is when the run
  finished), label `2026-12-10 12:54`
- **Who / where:** Trâxex-Frostmourne, level 90 Beast Mastery Hunter · Silvermoon City — Falconwing
  Square · solo
- **Delta:** +0.24 ms/frame — **meaningless**: arm B lasted 0.566 s and 72 frames
- **Previous capture:** [20261210-115902](../20261210-115902/ANALYSIS.md) (WoW Forever, so the
  comparison is weak)

## Headline

The first Retail capture, and the first with the DPS HUD and Race mode running. Over a 68.3 s active
arm the addon's bracketed Lua cost **28.61 to 29.06 ms per second of combat**, 0.232 to 0.236 ms of an
8.10 ms frame (about 2.9%). Two paths carry almost all of it. The **race beat** (`raceClock`,
15.32 ms/s) holds the HUD's read and redraw (10.94 ms/s) and the Race window's redraw (4.14 ms/s), at
1.52 ms a beat, ten beats a second. The **lanes' per-frame layout** (`laneRender`, 12.53 ms/s) ran
1.99 times a frame: both lanes, the player's and the pet's, animating nearly every frame. Arm B ended
after 0.566 s, so the frame-time delta is meaningless and is not read at all. Worth acting on: the
HUD's redraw (at least 0.91 ms a beat before its meter read), a 3.1 ms worst beat, and a descriptor
that declares none of the nesting the code has.

## The arms

Both figures come from [`dump.json`](dump.json)'s `fps` block; the rounded forms are in
[`report.md`](report.md).

| Arm | Seconds | Frames | Avg fps | ms/frame |
|---|---|---|---|---|
| active (addon running) | 68.2690 | 8424 | 123.3942 | 8.1041 |
| suspended (addon inert) | 0.5660 | 72 | 127.2085 | 7.8611 |
| **delta** (active − suspended) | +67.703 | +8352 | −3.8143 | **+0.2430** |

**The delta is meaningless.** Arm B recorded for 0.566 s and 72 frames before combat ended
(`Experiment B RECORDING` 12:57:01, `ENDED` 12:57:02), so its 7.8611 ms/frame is the average of about
half a second of play. It cannot stand for anything, and neither can a subtraction against it. The
library computed the delta because both arms had frames, but a 72-frame arm is a non-arm in every way
that matters. The +0.24 happens to sit near the buckets' own 0.2319 to 0.2355 ms/frame; that is a
coincidence and should not be read as confirmation. **Arm A's 68.3 s of bucket data is real and is the
reading this bundle carries.** Its length sits inside the 60–80 s range the floor was calibrated on.

## The buckets — what the addon actually cost

Every figure from [`dump.json`](dump.json)'s `buckets`; `ms/s` is `totalMs` over the **active** arm's
68.2690 s, as [`report.md`](report.md) computes it. Buckets nest — **do not sum the column**.

| Bucket | Calls | Total ms | ms/s | Max ms | Parent |
|---|---|---|---|---|---|
| `laneCast` | 206 | 30.7752 | 0.4508 | 0.6241 | none declared — a root (`modules/LaneCasts.lua:233-237`) |
| `laneRender` | 16755 | 855.5629 | 12.5322 | 0.5511 | none declared, none observed — **mixed in the code**: the lane `OnUpdate` (`modules/LaneRender.lua:470-476`) is top level, the push (`modules/LaneRender.lua:739-766`) runs inside `laneCast` |
| `meter` | 712 | 117.9460 | 1.7277 | 0.8894 | none declared, none observed — in the code, inside `hud` (`modules/Hud.lua:1124`) and `slices` (`modules/Slices.lua:391`): **two parents** |
| `fight` | 2401 | 26.3216 | 0.3856 | 5.0785 | none declared — a root (`modules/Watchers.lua:69-74`) |
| `race` | 2478 | 10.2250 | 0.1498 | 0.0588 | none declared — a root (`modules/RaceWatchers.lua:68-82`) |
| `autoArm` | 20 | 1.1142 | 0.0163 | 0.0750 | none declared — a root (`modules/AutoArm.lua:276-282`) |
| `casts` | 105 | 0.6568 | 0.0096 | 0.0142 | none declared, none observed — in the code, **always inside `laneCast`** (`modules/Casts.lua:92-96`, `:291`) |
| `combatLog` | 252 | 8.4508 | 0.1238 | 0.1158 | none declared — a root (`modules/CombatLog.lua:613-618`) |
| `slices` | 34 | 6.0036 | 0.0879 | 0.8680 | none declared — a root (`modules/Slices.lua:401-410`) |
| `hud` | 688 | 746.9473 | 10.9412 | 2.5730 | none declared, none observed — in the code, inside `raceClock` on the race beat (`modules/RaceClock.lua:81`, `modules/Hud.lua:1189-1192`); its own beat would be top level |
| `raceWindow` | 688 | 282.4782 | 4.1377 | 0.7377 | none declared, none observed — in the code, inside `raceClock` on the beat (`RACE_CLOCK`, `modules/RaceWindow.lua:824-829`); its idle events would be top level |
| `raceClock` | 688 | 1045.6916 | 15.3172 | 3.1132 | none declared — a root (the race beat, `modules/RaceClock.lua:77-84`) |
| `probe` | — | — | — | — | declared at `core/PerfSetup.lua:34`, **absent: never fired** |

### Nesting: declared against observed

As in the previous capture, `core/PerfSetup.lua:31-45` declares **no `within`**, no call site passes a
parent, and the record carries no `within` or `observedWithin` at all. The report therefore printed
twelve flat rows with no nesting footer, and its `ms/s` column sums to 45.88 ms/s, about 1.6 times
what the addon actually spent. What the code does:

- **`hud` and `raceWindow` are inside `raceClock`, and this run shows it.** All three ran exactly 688
  times. Each beat calls `Hud.OnRaceClock` (which runs the HUD's `liveBeat`) and then sends
  `RACE_CLOCK` synchronously, on which the Race window redraws (`modules/RaceClock.lua:77-84`). The
  HUD's own beat stands down while the race beat runs (`modules/Hud.lua:1211-1213`, `not onBeat()`).
  The totals agree: `raceClock`'s 1045.6916 ms is `hud` + `raceWindow` (1029.4255 ms) plus 16.2661 ms
  of its own, 0.0236 ms a beat for the dispatch. The containment is consistent with the code and the
  counts, but it is still **unobserved** in the library's sense, because no call site said so.
- **`meter` has two parents.** The HUD's read (`modules/Hud.lua:1124`) and the slices' read
  (`modules/Slices.lua:391`) both call `Meter.ReadLive`. Its 712 calls are fewer than `hud` + `slices`
  (722), as they should be: a read shared within one frame returns before the bracket
  (`modules/Meter.lua:754-755`), and the HUD skips the read in the post-combat settle
  (`modules/Hud.lua:1106`). A first-hit read from `goLive` (`modules/Hud.lua:1141`) can also land inside
  `fight` or on Fight's unbracketed tick, so a few calls may sit at top level. A single `within` cannot
  describe this; passing the parent at the call site, which yields `observedMixed`, can.
- **`casts` is always inside `laneCast`**, and **`laneRender` is mixed** (the push inside `laneCast`,
  the `OnUpdate` at top level), exactly as in [20261210-115902](../20261210-115902/ANALYSIS.md).

**Total accounted cost: between 28.6128 and 29.0636 ms per second of combat.** The upper bound sums the
roots `laneCast`, `laneRender`, `fight`, `race`, `autoArm`, `combatLog`, `slices` and `raceClock`
(1984.1449 ms over 68.2690 s). It leaves out `casts`, `meter`, `hud` and `raceWindow`, which sit inside
those. It still double-counts the lane pushes, which are in both `laneRender` and `laneCast`, by at
most `laneCast`'s 30.7752 ms, so the lower bound subtracts that (1953.3697 ms). It may undercount by
the few `meter` reads that ran outside any bracket (above). Per frame that is 0.2319 to 0.2355 ms
against an 8.1041 ms frame, about 2.9%.

### Why each bucket costs what it costs

- **The race beat: 10.08 beats a second, 1.5199 ms each.** 688 beats in 68.27 s is the default
  `hud.refreshRate` of 10 (`modules/Hud.lua:1196`), so a race ran or waited for its read for the whole
  arm. The post-run diagnostics, which the lead took after turning debug on at 12:58:21 (they are not
  capture output), report Race mode on with 4 boards. Inside each beat:
  - **`hud`: 1.0857 ms a beat**, worst 2.5730 ms. Each `liveBeat` does one `Meter.ReadLive` and then
    the whole `render()` (`modules/Hud.lua:1104-1114`, `render` at `:796`). The read averages 0.1657 ms
    (`meter`), so **at least 0.9142 ms of every beat is the redraw**, not the read. The bound is
    computed from `hud` minus all of `meter`, some of which ran under `slices`. The diagnostics say
    the HUD was 390 wide with its body set to `over`. It reads hidden there; it had faded by then, but
    it was up during arm A, or `liveBeat` could not have run (`Hud.OnRaceClock` returns unless
    `windowShown()`).
  - **`raceWindow`: 0.4106 ms a beat**, worst 0.7377 ms. It redraws from stored records and the HUD's
    read; it reads no meter (`docs/performance.md:26`).
  - **Worst beat: 3.1132 ms**, 38% of one 8.10 ms frame. That is a visible hitch budget for a 10 Hz
    timer.
- **`laneRender`: 1.989 calls a frame, 0.0511 ms each.** 16755 calls against 8424 arm-A frames means
  both lanes held icons nearly the whole arm, each running its `OnUpdate` every frame. A BM hunter's
  pet casts too, so the pet lane was busy. 0.1016 ms a frame, the second-largest cost.
- **`fight` and `race`: the meter's session events.** `fight` ran 35.2 times a second, `race` 36.3.
  Both hear `DAMAGE_METER_COMBAT_SESSION_UPDATED` while a fight or race is live
  (`modules/Watchers.lua:40-48`; `modules/RaceWatchers.lua:11-15`), and `race` also hears the player's
  casts. Cheap per event (0.0110 and 0.0041 ms), but **`fight`'s worst call is 5.0785 ms**, 63% of a
  frame and the largest single call in the capture. The likeliest source is a combat edge: the handler
  calls into `Fight`, which sends its bus messages synchronously, so every receiver (the HUD opening
  and its first read among them) runs inside the bracket. The record cannot say which edge it was.
- **`laneCast`: 206 events, 105 kept casts**, 0.1494 ms per event, worst 0.6241 ms. It includes each
  push into `laneRender` and the `casts` listener.
- **`combatLog`: 252 events, 0.0335 ms each.** The post-run diagnostics count 142 player and 105 target
  aura events, but over a window the lead could not tie to the arm.
- **`slices`: 34 steps** (one every 2 s, `docs/performance.md:24`), 0.1766 ms each.
- **`autoArm`: 20 target and nameplate events** near the dummies, 0.0557 ms each.

### What the run did not exercise

- **`probe`** never fired: nothing is registered until `/ct probe` arms it (`modules/Probe.lua:702-703`).
- **The HUD's own beat** (`modules/Hud.lua:1215-1218`, the AceTimer at `:1228-1229`) did not run: the
  race beat stood in for it for the whole arm, so `hud` here is entirely the race-beat path. A capture
  with Race mode off would measure the HUD alone, with `hud` at top level.
- **A real pull's start.** The arm opened on training dummies, which the lead's NOTES infer from
  MultiMeters' diagnostics in the same session (Cleave Training Dummy sessions); no group, no
  encounter events.

## What the capture did not hold constant

From the context block and run log in [`report.md`](report.md):

- **Arm B barely existed.** 0.566 s, 72 frames. Nothing in arm A has a counterpart to compare with.
- **The place.** Silvermoon City — Falconwing Square is a city, which `performance-§7` says is not a
  repeatable arm: other players and their effects come and go. It is also where the dummies are.
- **The gap.** Arm A ended at 12:56:28, the suspend landed at 12:56:57, arm B recorded at 12:57:01 and
  ended a second later; the run finished at 12:58:18, 76 s after that.
- **No `/reload` and no zone change.** One `run started` banner and no world transition in the log.
- **The suspend is clean in the log.** `addon SUSPENDED — inert` before arm B armed, `addon RESUMED —
  events and frames restored` after it. The `buckets` object is one aggregate for the run; with arm B
  at 0.566 s its share would be negligible even if the stand-down let anything through.
- **Debug logging was off during the run.** The run's lines are all `[Perf]`; debug went on at
  12:58:21, after the report.

## What moved

Compared against [20261210-115902](../20261210-115902/dump.json) on `ms/s` and per-call ratios. **The
comparison is weak** and should be read that way: different client (Retail 120107 against Forever
16001), level 90 Beast Mastery against level 48 with no spec, city dummies against Desolace mobs, a
68.3 s arm against 33.0 s, and the HUD and Race mode running here and absent there. Same addon
version, 0.1.0.

| Figure | 20261210-115902 (Forever) | 20261210-125819 (Retail) | Movement |
|---|---|---|---|
| Accounted cost | 4.31–4.41 ms/s | 28.61–29.06 ms/s | ×6.5, mostly new paths |
| `raceClock` (holds `hud`, `raceWindow`) | absent | 15.3172 ms/s | did not run on Forever |
| `laneRender` ms per call | 0.0269 | 0.0511 | +90% |
| `laneRender` calls per frame | 1.0016 | 1.9890 | a second lane animating |
| `laneRender` ms per frame | 0.0270 | 0.1016 | ×3.8 |
| `laneCast` ms per event | 0.0803 | 0.1494 | +86% |
| `casts` ms per cast | 0.0094 | 0.0063 | −33% |
| `meter` ms per read | 0.0994 | 0.1657 | +67% |
| `slices` ms per step | 0.1111 | 0.1766 | +59% |
| `fight` ms per event | 0.0102 | 0.0110 | +8% |
| `fight` events per second | 5.31 | 35.17 | ×6.6 |
| `combatLog` ms per event | 0.0352 | 0.0335 | −5% |
| worst single call | 0.4545 ms (`laneCast`) | 5.0785 ms (`fight`) | ×11 |

- **The ×6.5 is not a regression.** About half of the Retail bill is the race beat, which cannot run on
  Forever, and most of the rest is a second lane animating every frame.
- **`laneRender` per call nearly doubled.** More icons per lane each frame (a level-90 rotation and a
  pet that casts) is the likely reason; the record cannot separate icon count from client cost.
- **`meter` per read rose 67%** even though Forever's read does extra work, splitting the pet out of
  the player's rows. Retail's read asks for a separate pet source instead
  (`modules/Meter.lua:759`, `liveSeparatePet` at `:719`), and its sessions carry more rows at level 90. Different data on a
  different client: watch it, do not act on it.
- **`fight` per event held** (0.0102 against 0.0110) while the event rate rose 6.6 times. The handler
  scales with the event stream, not with the fight.
- **`combatLog` per event held** (−5%). So did `casts`, within the noise of a sub-0.01 ms figure.
- **Nothing in the previous bundle's Actions closed.** Its Action 1 (declare the nesting) is still
  open, and this capture shows why it matters: the flat report overstates the cost by about 1.6 times.

## Actions

1. **Declare the nesting and pass the parent at the call sites.** In `core/PerfSetup.lua:39-44`, give
   `casts` `within = "laneCast"`, and `hud` and `raceWindow` `within = "raceClock"`; give `meter` the
   parent it most often has and pass the real one at each call (`"hud"` from `modules/Hud.lua:1124`'s
   path, `"slices"` from `modules/Slices.lua:391`) so the record says `observedMixed`. Pass `false` in
   the lane `OnUpdate` and `"laneCast"` at the push (`modules/LaneRender.lua:475`, `:765`). This
   capture's flat report sums to 45.88 ms/s against 28.6–29.1 ms/s actually spent. **Carried forward
   from 20261210-115902's Action 1, still open.**
2. **Look at the HUD's redraw cost.** At least 0.9142 ms of each 1.0857 ms `hud` beat is `render()`
   (`modules/Hud.lua:796`), run in full ten times a second (`modules/Hud.lua:1104-1114`). Redrawing only
   the rows whose figures changed, or lowering the default `hud.refreshRate`, would cut the largest
   nested cost in the capture. A sub-bucket around `render()` (declared `within = "hud"`) would show the
   split directly instead of by subtraction. **New here.**
3. **Find the 5.08 ms `fight` call and the 3.11 ms beat.** Both are single-frame hitches (63% and 38% of
   a frame). Bracketing `Fight`'s combat-edge receivers, or noting the worst call's event, would say
   which edge it was. **New here.**
4. **Retake the Retail capture with a real arm B.** Same dummies, both arms 60–80 s, back to back, so
   the delta can be read at all. A Retail arm can reach that length on dummies; this one ended in half a
   second. **New here.**
5. **Bump the TOC's Retail interface.** The client reported 120107 and `CombatTrail.toc:1` says
   120105. `/dev-copilot:wow-bump-interface` does it. **New here.**

**Baseline for Retail (lanes, fight record, Combat Sequence, slices, HUD and Race window on the race
beat, auto-show):** 28.61 to 29.06 ms/s accounted cost; `raceClock` 1.5199 ms per beat at 10.08 beats
a second (`hud` 1.0857, `raceWindow` 0.4106, own 0.0236); `laneRender` 0.0511 ms per call at 1.989
calls a frame; `meter` 0.1657 ms per read; `laneCast` 0.1494 ms per event; `fight` 0.0110 ms per
event; 5.0785 ms worst call.
