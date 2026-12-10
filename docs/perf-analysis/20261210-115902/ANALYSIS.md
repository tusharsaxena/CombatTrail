# Analysis — 20261210-115902

- **Addon:** CombatTrail 0.1.0 (record schema 2, client interface 16001 — WoW Forever)
- **Record validated:** dump `addon` = `CombatTrail`, the repository this bundle sits in; dump
  `version` = `0.1.0`, matching `CombatTrail.toc:5` (`## Version: 0.1.0`); dump `schema` = 2,
  matching the vendored `libs/LibKa0s/Perf.lua:54` (`lib.SCHEMA = 2`); dump `interface` 16001 is the
  Forever half of the TOC's `## Interface: 120105, 16001` (`CombatTrail.toc:1`). Both arms have frames
  (5113 and 4814), so the delta was computed rather than zeroed. Every rounded figure in
  [`report.md`](report.md) reconciles with the four-decimal figure in [`dump.json`](dump.json). Two
  `max ms` cells look one digit off at first glance (`laneCast` 0.4545 printed `0.454`, `slices`
  0.1975 printed `0.197`): the report rounds the unrounded value down and the dump's `%.4f` rounds it
  up, so it is not a mismatch. The report's delta (−0.87) is the dump's −0.8671. The lead session did
  the validation, and it was re-checked here. Nothing failed.
- **Captured:** 2026-12-10 11:59 local (the record's `timestamp`, 1796884142, which is when the run
  finished), label `2026-12-10 11:56`
- **Who / where:** Traxex (realm blank in the record), level 48 Hunter (the record's `spec` reads
  `Hunter`) · Desolace (no subzone) · solo
- **Delta:** −0.87 ms/frame — **backwards**: the suspended arm was the slower one, so this is the
  environment moving, not a speed-up
- **Previous capture:** none — this is the first capture in this store

## Headline

The first CombatTrail capture of any kind, taken on WoW Forever. The addon's bracketed Lua cost
**4.31 to 4.41 ms per second of combat** (0.0278 to 0.0284 ms of a 6.45 ms frame, about 0.44%), and
**95% of it is one bucket, `laneRender`**: the lanes' per-frame icon layout, which ran once for every
frame of arm A. Everything else (casts, the fight watchers, the Combat Sequence, the chart's slices)
adds about 0.2 ms/s. The HUD was not shown and Race mode does not exist on Forever, so six declared
buckets never fired, and the HUD's beat, the costliest path on Retail, is not in this capture. The
frame-time delta is backwards-signed and about 30 times the bucket total, so it says nothing about the
addon. The actionable finding is instrumental: the bucket descriptor declares none of the nesting the
code has.

## The arms

Both figures come from [`dump.json`](dump.json)'s `fps` block; the rounded forms are in
[`report.md`](report.md).

| Arm | Seconds | Frames | Avg fps | ms/frame |
|---|---|---|---|---|
| active (addon running) | 32.9590 | 5113 | 155.1321 | 6.4461 |
| suspended (addon inert) | 35.2060 | 4814 | 136.7381 | 7.3133 |
| **delta** (active − suspended) | −2.247 | +299 | +18.394 | **−0.8671** |

The delta is **backwards**: the arm with the addon inert ran 0.87 ms/frame *slower* than the arm with
it running. That is the tell `performance-§7` names for the environment moving between the arms. It
is not the addon making the game faster. Its size makes the same point: the buckets account for at
most 0.0284 ms/frame in arm A (145.2031 ms over 5113 frames), and the delta is about 30 times that,
with the wrong sign. The ±0.3 ms/frame floor was calibrated on 60–80 s arms. These are 33.0 s and
35.2 s, the longest the owner can get on Forever, so the floor here is wider by an amount no capture
has measured. Even against that uncalibrated line, a backwards delta this far from the bucket total is
**not attributable** to the addon's Lua. The arms differ by 6.8% in length (B longer) and ran 40 s
apart.

## The buckets — what the addon actually cost

Every figure from [`dump.json`](dump.json)'s `buckets`; `ms/s` is `totalMs` over the **active** arm's
32.9590 s, as [`report.md`](report.md) computes it. Buckets nest — **do not sum the column**.

| Bucket | Calls | Total ms | ms/s | Max ms | Parent |
|---|---|---|---|---|---|
| `laneCast` | 41 | 3.2940 | 0.0999 | 0.4545 | none declared, none observed — a root (the `UNIT_SPELLCAST_*` handler, `modules/LaneCasts.lua:233-237`) |
| `laneRender` | 5121 | 137.7844 | 4.1805 | 0.3678 | none declared, none observed — **mixed in the code**: the lane `OnUpdate` (`modules/LaneRender.lua:470-476`) is top level, the push (`modules/LaneRender.lua:739-766`) runs inside `laneCast` |
| `meter` | 16 | 1.5910 | 0.0483 | 0.1859 | none declared, none observed — in the code, inside `slices` in this run (`modules/Slices.lua:391`) |
| `fight` | 175 | 1.7828 | 0.0541 | 0.0626 | none declared — a root (`modules/Watchers.lua:69-74`) |
| `casts` | 8 | 0.0751 | 0.0023 | 0.0123 | none declared, none observed — in the code, **always inside `laneCast`** (`modules/Casts.lua:92-96`, a `LaneCasts.Listen` listener, `modules/Casts.lua:291`) |
| `combatLog` | 16 | 0.5639 | 0.0171 | 0.0465 | none declared — a root (`modules/CombatLog.lua:613-618`) |
| `slices` | 16 | 1.7780 | 0.0539 | 0.1975 | none declared — a root (the `FIGHT_TICK` receiver on Fight's timer, `modules/Slices.lua:401-410`) |
| `probe` | — | — | — | — | declared at `core/PerfSetup.lua:34`, **absent: never fired** |
| `race` | — | — | — | — | declared at `core/PerfSetup.lua:37`, **absent: never fired** |
| `autoArm` | — | — | — | — | declared at `core/PerfSetup.lua:38`, **absent: never fired** |
| `hud` | — | — | — | — | declared at `core/PerfSetup.lua:42`, **absent: never fired** |
| `raceWindow` | — | — | — | — | declared at `core/PerfSetup.lua:43`, **absent: never fired** |
| `raceClock` | — | — | — | — | declared at `core/PerfSetup.lua:44`, **absent: never fired** |

### Nesting: declared against observed

`core/PerfSetup.lua:31-45` declares **no `within` on any bucket**, and no `Perf.Note` call site passes
a parent (every one is the two-argument form, for example `modules/Casts.lua:95`). So the record
carries neither `within` nor `observedWithin`, and the report printed every bucket as a root with no
nesting footer. The code nests anyway, and the descriptor's comments say so in prose ("inside
laneCast", "holds meter", `core/PerfSetup.lua:39-44`). `performance-§3` says `within` exists to
replace exactly that prose:

- **`casts` is always inside `laneCast`.** `LaneCasts` hands every kept cast to its listeners inside
  its own bracketed handler (`modules/LaneCasts.lua:216-237`), and `casts` is one of them.
- **`meter` is inside `slices` in this run.** Its 16 calls match `slices`' 16; the only other callers
  of `Meter.ReadLive` are the HUD (not shown) and the probe (not armed).
- **`laneRender` is mixed.** The `OnUpdate` frame is top level. The push arrives on the synchronous
  `LANE_PUSH` bus message sent from inside `laneCast` (`modules/LaneCasts.lua:141-150`,
  `modules/LaneRender.lua:803`). This is the case the library's `observedMixed` exists for, and it is
  why the total cannot be attributed wholly to either.

**Total accounted cost: between 4.3056 and 4.4056 ms per second of combat.** The upper bound sums the
roots `laneCast`, `laneRender`, `fight`, `combatLog` and `slices` (145.2031 ms over 32.9590 s). It
leaves out `casts` and `meter`, which sit inside `laneCast` and `slices`. It still double-counts the
pushes, which are in both `laneRender` and `laneCast`. That overlap is at most `laneCast`'s whole
3.2940 ms, so the lower bound subtracts it (141.9091 ms). Per frame that is 0.0278 to 0.0284 ms
against a 6.4461 ms frame, about 0.44%.

### Why each bucket costs what it costs

- **`laneRender`: one call per frame.** 5121 calls against 5113 arm-A frames is 1.0016 calls a frame.
  The lane `OnUpdate` runs only while a lane holds an icon, and clears itself when the last one
  expires (`modules/LaneRender.lua:470-476`), so one lane held an icon for the whole arm. The eight
  calls over the frame count match the 8 casts `casts` saw, which fits the pushes, but the record
  cannot split the two call sites. At **0.0269 ms per call** it is cheap per frame and expensive in
  aggregate, because it is the only per-frame work the addon does. The lead's post-run diagnostics
  (debug was turned on at 11:59:04, after the run; these are not capture output) say both lanes were
  on, the player lane free-placed with 1 icon and the pet lane docked.
- **`laneCast`: 41 events, 8 casts.** The handler hears every `UNIT_SPELLCAST_*` for the player and
  the pet, and only completed casts reach the listeners, so 5.1 events per kept cast is the
  start/succeeded/channel fan-out. **0.0803 ms per event**, worst 0.4545 ms (consistent with a push
  building an icon inside it).
- **`slices` and `meter`: one read every 2 s.** 16 `slices` calls in 33.0 s is the chart's 2 s step
  (`docs/performance.md:24`). **0.1111 ms per step**, of which `meter`'s read is 0.0994 ms. On Forever
  that read also splits the pet's figure out of the player's rows (`docs/performance.md:42-48`).
- **`fight`: 175 meter and combat events**, 5.3 a second, **0.0102 ms each**.
- **`combatLog`: 16 aura and death events**, **0.0352 ms each**.
- **Worst single call anywhere: 0.4545 ms** (`laneCast`), 7% of one 6.45 ms frame.

### What the run did not exercise

- **`hud`** never fired. `liveBeat` runs only while the HUD is up on a live fight
  (`modules/Hud.lua:1104-1114`, `Hud.OnFightTick` and `Hud.OnRaceClock` gated by `windowShown()`). The
  post-run diagnostics report `hud.show=toggle`, `hud.openOnPull=false` and the HUD hidden, so it
  never opened. The HUD's beat is the addon's most expensive path on Retail
  ([20261210-125819](../20261210-125819/ANALYSIS.md)); on Forever it is unmeasured.
- **`race`, `raceClock`, `raceWindow` and `autoArm`** never fired, and cannot on this client. Race
  mode is Retail-only, and `RaceWatchers` and `AutoArm` register nothing on Forever
  (`modules/RaceWatchers.lua:16` and `:106`; `modules/AutoArm.lua:310`).
- **`probe`** never fired: it registers nothing until `/ct probe` arms it (`modules/Probe.lua:702-703`).

## What the capture did not hold constant

From the context block and run log in [`report.md`](report.md):

- **Arm length.** A ran 32.959 s, B ran 35.206 s, 6.8% longer. Both are about half of the 60–80 s the
  floor was measured on, and on Forever that is the most the owner can get.
- **The pulls.** Nothing ties the two arms to the same mob. A 40 s gap separates them (`Experiment A
  ENDED` 11:57:43, `Experiment B RECORDING` 11:58:23), with the suspend at 11:58:07.
- **No `/reload` and no zone change.** One `run started` banner and no world transition in the log.
  The `where:` line is taken once, at 11:56:59, so arm B's zone is inferred from the absence of a
  transition.
- **Solo, open world, both arms.** Desolace is the quiet zone `performance-§7` asks for.
- **The suspend is clean in the log.** `addon SUSPENDED — inert` before arm B armed, and `addon
  RESUMED — events and frames restored` after it. `dump.json` carries one aggregate `buckets` object
  for the whole run. That arm B contributed nothing is the stand-down's design (the handlers return
  early while stood down, for example `modules/LaneCasts.lua:219`), not something this record shows.
- **Debug logging was off during the run.** The run's lines are all `[Perf]`; the lead turned debug on
  at 11:59:04, after the report.

## What moved

First capture — nothing to diff against; every figure above is a baseline reading for CombatTrail
0.1.0 on WoW Forever.

## Actions

1. **Declare the nesting the code already has, and pass the parent at the call sites.** In
   `core/PerfSetup.lua:39-44`, give `casts` `within = "laneCast"`, `meter` `within = "slices"` (it
   also runs inside `hud`), and `hud` and `raceWindow` `within = "raceClock"`. Then pass the parent as
   the third argument of `Perf.Note` where it is known: `"laneCast"` at `modules/Casts.lua:95`;
   `false` in the lane `OnUpdate` (`modules/LaneRender.lua:475`) and `"laneCast"` at the push
   (`modules/LaneRender.lua:765`); the caller's bucket for `meter` and `hud`. Until then every report
   prints overlapping totals flat, with no `(buckets nest: …)` footer to warn a reader against summing
   them (`performance-§3`). **New here.**
2. **Take a Forever capture with the HUD shown.** Open it with `/ct` before the pull (or set
   `hud.openOnPull`) so `hud` and `meter` run at the beat rate. That is the costliest path on Retail,
   and it has no Forever reading. Keep the ~30–40 s arms, and judge the delta against a floor wider
   than ±0.3 ms/frame by an unmeasured amount. **New here.**
3. **Watch `laneRender`'s per-frame cost as icons accumulate.** It is 95% of the bill here, with one
   lane and few casts. The per-call figure scales with the icons each frame lays out
   (`modules/LaneRender.lua:455-467`). A capture with both lanes busy shows whether 0.0269 ms per call
   holds. **New here.**

**Baseline for Forever (lanes, fight record, Combat Sequence, slices; no HUD, no race):** 4.31 to 4.41
ms/s accounted cost; `laneRender` 0.0269 ms per call at 1.0016 calls a frame; `laneCast` 0.0803 ms per
event; `slices` 0.1111 ms per step (`meter` 0.0994 ms per read); `fight` 0.0102 ms per event;
`combatLog` 0.0352 ms per event; 0.4545 ms worst call.
