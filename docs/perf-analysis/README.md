# Perf analysis — Ka0s Combat Trail

The standing store of **in-game** performance captures (documentation-§3, Tier 2: the harness is
wired; performance-§8). Cumulative across versions, so captures compare from one release to the
next. Offline runs live in [`../automated-tests/README.md`](../automated-tests/README.md), not here.

## Bundles

One frozen, dated bundle per capture at `docs/perf-analysis/<YYYYMMDD-HHMMSS>/`, stamped in local
time from the record's own timestamp. Each carries three files:

- `report.md`, what the console printed: the `/ct perf report` summary, the run's lifecycle log and the dump line;
- `dump.json`, the verbatim one-line JSON dump;
- `ANALYSIS.md`, the write-up.

The record's field-by-field contract is LibKa0s-Perf-1.0's, documented with the library; this file
does not copy it. In short, a record names the addon, version and client interface, the window it
covered (two combat-gated arms, the addon active and then suspended, each with its seconds, frames
and frame time), the run's context (character, level, spec, zone, group), and per bucket the call
count, total and peak milliseconds.

## Taking one

- `/ct perf start`, out of combat.
- `/ct perf measure a`, then pull: arm A records the addon active, from combat start to combat end.
- `/ct perf measure b`, then pull again: arm B records the addon suspended (done for you).
- `/ct perf finish`, then `/ct perf report` and `/ct perf dump`, and press **Copy** in the debug
  console for the report, the dump and the run's lifecycle lines.
- Hand both to `/dev-copilot:wow-perf-analysis`, which writes the bundle and its analysis.

The buckets and what each brackets are in [`../performance.md`](../performance.md).

Until PF-CT-03 (2026-12-10) the descriptor in `core/PerfSetup.lua` declared no `within`, so the two
2026-12-10 captures print every bucket flat even where one runs inside another. Captures after it carry
the nesting (`casts` inside `laneCast`; `meter` inside `slices` and `hud`; `hud` and `raceWindow` inside
`raceClock`; `laneRender`'s push inside `laneCast`), as [`../performance.md`](../performance.md) lists.
Never sum the report's column; each bundle's `ANALYSIS.md` states the cost from the root buckets.

## Index

| Stamp | Version | Label | Client | What was measured | Bundle |
|---|---|---|---|---|---|
| `20261210-115902` | 0.1.0 | `2026-12-10 11:56` | WoW Forever (16001) | First capture. Solo level-48 hunter, Desolace, 33.0 s active arm: **4.31–4.41 ms/s** of accounted addon cost, 95% of it `laneRender` (one lane laid out every frame). HUD not shown and Race mode Retail-only, so `hud`, `race`, `raceClock`, `raceWindow`, `autoArm` and `probe` never fired. Delta −0.87 ms/frame, **backwards** and not attributable. No bucket nesting is declared. | [20261210-115902](20261210-115902/ANALYSIS.md) |
| `20261210-125819` | 0.1.0 | `2026-12-10 12:54` | Retail (120107) | First Retail capture, first with the HUD and Race mode. Solo level-90 Beast Mastery hunter on Silvermoon City dummies, 68.3 s active arm: **28.61–29.06 ms/s**, led by the race beat (`raceClock` 15.32 ms/s, holding `hud` 10.94 and `raceWindow` 4.14) and `laneRender` (12.53 ms/s, both lanes every frame). Arm B lasted 0.566 s, so the delta (+0.24) is **meaningless**. Worst call 5.08 ms (`fight`). `probe` never fired. | [20261210-125819](20261210-125819/ANALYSIS.md) |

This file is the one in the store that is rewritten; the bundles are frozen.
