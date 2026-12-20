# 02 Candidates

Sources: the tag's `CHANGELOG.md` blocks for v1.136.0 and v1.137.0 (`git -C ../LibKa0s log --oneline
v1.135.0..v1.137.0`) and the `Since` markers in `docs/api/` for the majors that moved.

## Class A: reached the addon on the copy

- `Skin:Repaint` paints only shown frames (Skin 20); hidden frames paint on show. Faster skin switches.
- Options 42: a `ClearScroll` asks a kept tabbed page first; without `keep` nothing changes.
- OptionsScroll 14: the settings panel's font preload moves to the idle queue (`Stepper.WhenIdle`), so no
  settings tab's first frame pays for it; the first show's `RunIdle` fallback covers an early open.
- OptionsSkinPicker 15 / Queue 4: the picker's face warm on the idle queue.
- DebugLogDiagnostics 18: the report's identity header names Stepper; `LoadLine()` only when a host asked.
- Widgets 34: `W.SearchBox` moved to its own file with the clear mark and the typing debounce (this addon
  builds no search box, so nothing it shows moves).

## Class B: host change required (all adopt: PL-R-CombatTrail)

| Candidate | Evidence | Recommendation |
|---|---|---|
| `D:OpenTimer` / `D:WatchLongFrames` / `D.TimingSection` (DebugLogTiming 1) | CHANGELOG v1.137.0 *The frame stepper, the loading state and the open timer*; `docs/api/DebugLog/version-26.18.2.6.1-docs.md` | adopt: PL-R-CombatTrail (budgets per window open and transition) |
| `LibKa0s-Stepper-1.0` (`New`, `WhenIdle`, `RunIdle`) for builds past 5 ms | `docs/api/Stepper/version-1-docs.md` *Adopting it* | adopt: PL-R-CombatTrail, where the audit (01_AUDIT.md section 5) names a long build |
| `W.LoadingState` (WidgetsLoading 1) | `docs/api/Widgets/version-34.4.7.19.3.8.8.9.7.2.3.1.1.1.1-docs.md` | adopt: PL-R-CombatTrail where a view waits |
| `W.VirtualList` (WidgetsVirtualList 1) | same document | adopt: PL-R-CombatTrail where the audit names a long list |
| `opts.keep` / `O.ViewSwitch` / `O.ForgetTabs` (OptionsTabbed 4, Options 42) | `docs/api/Options/version-42.5.48.4.7.2.9.19.4.2.4.22.4.14.7.5.8.9.15.4.1.2.6.2-docs.md` | adopt: PL-R-CombatTrail if the settings budgets need it |
| kit `perf_budget.lua` budget scenarios | kit revision 78, `docs/api/testkit/version-78-docs.md` | adopt: PL-R-CombatTrail (a scenario per window) |

Blast radius: all additive except a Stepper or VirtualList that replaces an own loop or row pool.

## Class C: whole modules not consumed

- `LibKa0s-ForeverDB-1.0` scheduler (`ScheduleLoad`, `RequestLoad`): this addon reads no ForeverDB at run
  time (its creature ids are frozen into `modules/MockFights.lua` and the seeds). Not a candidate.
- Verdict, Feed, IconBrowser: not consumed, outside this addon's surfaces. Deferred, out of scope for this run.
