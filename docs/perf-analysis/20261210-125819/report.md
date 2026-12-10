# Capture — 20261210-125819

What the client printed, copied out of the debug console after `/ct perf finish`. The report, the
run log and the dump line are unedited. The JSON record the summary was built from is beside it in
[`dump.json`](dump.json).

The report has no `(buckets nest: …)` footer: `core/PerfSetup.lua` declares no `within` for any
bucket and no call site passes a parent, so the library printed every bucket flat. Several of them do
run inside others; [`ANALYSIS.md`](ANALYSIS.md) says which.

## The report

```
12:58:19 | [Perf] capture: 2026-12-10 12:54  (CombatTrail, schema 2, v0.1.0)
12:58:19 | [Perf] who:       Trâxex-Frostmourne, level 90 Beast Mastery Hunter
12:58:19 | [Perf] where:     Silvermoon City — Falconwing Square
12:58:19 | [Perf] group:     solo
12:58:19 | [Perf] active:       68.3s    8424 frames   123.4 fps    8.10 ms/frame
12:58:19 | [Perf] suspended:     0.6s      72 frames   127.2 fps    7.86 ms/frame
12:58:19 | [Perf] delta:                                                   +0.24 ms/frame
12:58:19 | [Perf]
12:58:19 | [Perf] bucket            calls   total ms       ms/s    max ms
12:58:19 | [Perf] laneCast            206      30.78      0.451     0.624
12:58:19 | [Perf] laneRender        16755     855.56     12.532     0.551
12:58:19 | [Perf] meter               712     117.95      1.728     0.889
12:58:19 | [Perf] fight              2401      26.32      0.386     5.079
12:58:19 | [Perf] race               2478      10.22      0.150     0.059
12:58:19 | [Perf] autoArm              20       1.11      0.016     0.075
12:58:19 | [Perf] casts               105       0.66      0.010     0.014
12:58:19 | [Perf] combatLog           252       8.45      0.124     0.116
12:58:19 | [Perf] slices               34       6.00      0.088     0.868
12:58:19 | [Perf] hud                 688     746.95     10.941     2.573
12:58:19 | [Perf] raceWindow          688     282.48      4.138     0.738
12:58:19 | [Perf] raceClock           688    1045.69     15.317     3.113
```

## The run log

The capture's provenance (`performance-§7`): both arms combat-gated, arm B genuinely suspended, no
`/reload` between them. Kept with the client's own `HH:MM:SS | [Tag]` prefixes.

```
12:54:55 | [Perf] run started — 2026-12-10 12:54
12:54:55 | [Perf] who:       Trâxex-Frostmourne, level 90 Beast Mastery Hunter
12:54:55 | [Perf] where:     Silvermoon City — Falconwing Square
12:54:55 | [Perf] group:     solo
12:54:55 | [Perf] perf run STARTED — 2026-12-10 12:54
12:54:56 | [Perf] experiment A armed (addon active) — waiting for combat
12:55:20 | [Perf] Experiment A RECORDING — combat started
12:56:28 | [Perf] Experiment A ENDED — 68.3s, 8424 frames, 123.4 fps
12:56:57 | [Perf] addon SUSPENDED — inert
12:56:57 | [Perf] experiment B armed (addon SUSPENDED) — waiting for combat
12:57:01 | [Perf] Experiment B RECORDING — combat started
12:57:02 | [Perf] Experiment B ENDED — 0.6s, 72 frames, 127.2 fps
12:58:18 | [Perf] run finished — A 68.3s / 8424 frames, B 0.6s / 72 frames
12:58:18 | [Perf] addon RESUMED — events and frames restored
12:58:18 | [Perf] perf run FINISHED — saved; `Report` or `Dump` in the panel to read it, `/reload` to flush it to SavedVariables
```

## The dump line

```
12:58:19 | [Perf] {"addon":"CombatTrail","buckets":{"autoArm":{"calls":20,"maxMs":0.0750,"totalMs":1.1142},"casts":{"calls":105,"maxMs":0.0142,"totalMs":0.6568},"combatLog":{"calls":252,"maxMs":0.1158,"totalMs":8.4508},"fight":{"calls":2401,"maxMs":5.0785,"totalMs":26.3216},"hud":{"calls":688,"maxMs":2.5730,"totalMs":746.9473},"laneCast":{"calls":206,"maxMs":0.6241,"totalMs":30.7752},"laneRender":{"calls":16755,"maxMs":0.5511,"totalMs":855.5629},"meter":{"calls":712,"maxMs":0.8894,"totalMs":117.9460},"race":{"calls":2478,"maxMs":0.0588,"totalMs":10.2250},"raceClock":{"calls":688,"maxMs":3.1132,"totalMs":1045.6916},"raceWindow":{"calls":688,"maxMs":0.7377,"totalMs":282.4782},"slices":{"calls":34,"maxMs":0.8680,"totalMs":6.0036}},"context":{"character":"Trâxex","class":"Hunter","group":"solo","level":90,"realm":"Frostmourne","spec":"Beast Mastery","subZone":"Falconwing Square","zone":"Silvermoon City"},"fps":{"active":{"avgFps":123.3942,"frames":8424,"msPerFrame":8.1041,"seconds":68.2690},"deltaMsPerFrame":0.2430,"suspended":{"avgFps":127.2085,"frames":72,"msPerFrame":7.8611,"seconds":0.5660}},"interface":120107,"label":"2026-12-10 12:54","schema":2,"source":"ingame","timestamp":1796887699,"version":"0.1.0"}
```
