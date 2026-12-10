# Capture — 20261210-115902

What the client printed, copied out of the debug console after `/ct perf finish`. The report, the
run log and the dump line are unedited. The JSON record the summary was built from is beside it in
[`dump.json`](dump.json).

The report has no `(buckets nest: …)` footer: `core/PerfSetup.lua` declares no `within` for any
bucket and no call site passes a parent, so the library printed every bucket flat. Several of them do
run inside others; [`ANALYSIS.md`](ANALYSIS.md) says which.

## The report

```
11:59:02 | [Perf] capture: 2026-12-10 11:56  (CombatTrail, schema 2, v0.1.0)
11:59:02 | [Perf] who:       Traxex-, level 48 Hunter Hunter
11:59:02 | [Perf] where:     Desolace
11:59:02 | [Perf] group:     solo
11:59:02 | [Perf] active:       33.0s    5113 frames   155.1 fps    6.45 ms/frame
11:59:02 | [Perf] suspended:    35.2s    4814 frames   136.7 fps    7.31 ms/frame
11:59:02 | [Perf] delta:                                                   -0.87 ms/frame
11:59:02 | [Perf]
11:59:02 | [Perf] bucket            calls   total ms       ms/s    max ms
11:59:02 | [Perf] laneCast             41       3.29      0.100     0.454
11:59:02 | [Perf] laneRender         5121     137.78      4.180     0.368
11:59:02 | [Perf] meter                16       1.59      0.048     0.186
11:59:02 | [Perf] fight               175       1.78      0.054     0.063
11:59:02 | [Perf] casts                 8       0.08      0.002     0.012
11:59:02 | [Perf] combatLog            16       0.56      0.017     0.046
11:59:02 | [Perf] slices               16       1.78      0.054     0.197
```

## The run log

The capture's provenance (`performance-§7`): both arms combat-gated, arm B genuinely suspended, no
`/reload` between them. Kept with the client's own `HH:MM:SS | [Tag]` prefixes.

```
11:56:59 | [Perf] run started — 2026-12-10 11:56
11:56:59 | [Perf] who:       Traxex-, level 48 Hunter Hunter
11:56:59 | [Perf] where:     Desolace
11:56:59 | [Perf] group:     solo
11:56:59 | [Perf] perf run STARTED — 2026-12-10 11:56
11:57:06 | [Perf] experiment A armed (addon active) — waiting for combat
11:57:10 | [Perf] Experiment A RECORDING — combat started
11:57:43 | [Perf] Experiment A ENDED — 33.0s, 5113 frames, 155.1 fps
11:58:07 | [Perf] addon SUSPENDED — inert
11:58:07 | [Perf] experiment B armed (addon SUSPENDED) — waiting for combat
11:58:23 | [Perf] Experiment B RECORDING — combat started
11:58:58 | [Perf] Experiment B ENDED — 35.2s, 4814 frames, 136.7 fps
11:59:01 | [Perf] run finished — A 33.0s / 5113 frames, B 35.2s / 4814 frames
11:59:01 | [Perf] addon RESUMED — events and frames restored
11:59:01 | [Perf] perf run FINISHED — saved; `Report` or `Dump` in the panel to read it, `/reload` to flush it to SavedVariables
```

## The dump line

```
11:59:02 | [Perf] {"addon":"CombatTrail","buckets":{"casts":{"calls":8,"maxMs":0.0123,"totalMs":0.0751},"combatLog":{"calls":16,"maxMs":0.0465,"totalMs":0.5639},"fight":{"calls":175,"maxMs":0.0626,"totalMs":1.7828},"laneCast":{"calls":41,"maxMs":0.4545,"totalMs":3.2940},"laneRender":{"calls":5121,"maxMs":0.3678,"totalMs":137.7844},"meter":{"calls":16,"maxMs":0.1859,"totalMs":1.5910},"slices":{"calls":16,"maxMs":0.1975,"totalMs":1.7780}},"context":{"character":"Traxex","class":"Hunter","group":"solo","level":48,"realm":"","spec":"Hunter","subZone":"","zone":"Desolace"},"fps":{"active":{"avgFps":155.1321,"frames":5113,"msPerFrame":6.4461,"seconds":32.9590},"deltaMsPerFrame":-0.8671,"suspended":{"avgFps":136.7381,"frames":4814,"msPerFrame":7.3133,"seconds":35.2060}},"interface":16001,"label":"2026-12-10 11:56","schema":2,"source":"ingame","timestamp":1796884142,"version":"0.1.0"}
```
