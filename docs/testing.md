# Testing — Ka0s Combat Trail

How to verify the addon (documentation-§3; testing). What to install first is the root
[`DEPENDENCIES.md`](../DEPENDENCIES.md); this page assumes it is done. Every command runs from the
**repo root**.

## Commands

| Command | What it does |
|---|---|
| `lua tests/run.lua` | The headless suite under the Retail kit profile. Exits non-zero on any failure |
| `KA0S_KIT_CLIENT=forever lua tests/run.lua` | The same suite under the WoW Forever profile (clients-§6) |
| `lua tests/run.lua -j auto` | The same, split across one worker per CPU, capped by available memory (testing-§14; `-j` is `--jobs`'s short form) |
| `lua tests/run.lua --list > docs/test-cases.md` | Regenerates the case inventory without running anything |
| `~/.claude/dev-copilot/bin/ka0s-bounded luacheck .` | Lint, configured by `.luacheckrc`; must report 0 warnings and 0 errors. `luacheck` loads no kit, so it runs through the bounded runner (testing-§15) |
| `luac -p path/to/file.lua` | Syntax-check one file |
| `bash tests/_kit/run-automated-tests.sh` | All four out-of-game suites, written to a dated bundle ([automated-tests/README.md](automated-tests/README.md)) |

Every suite run is bounded by the vendored kit as it loads (memory, time, process depth; testing-§15).

## The commit gate

Before **every** commit, all five must hold (testing-§4: lint and the harness, plus the seed tool's tests):

- `lua tests/run.lua` green;
- `KA0S_KIT_CLIENT=forever lua tests/run.lua` green (the addon serves both clients, so the suite runs
  under both kit profiles);
- `lua tests/run.lua --jobs auto` and `KA0S_KIT_CLIENT=forever lua tests/run.lua --jobs auto` green (every
  suite stands on its own; see [Suite order and `--jobs`](#suite-order-and---jobs));
- bounded `luacheck .` at 0/0;
- `python3 -m pytest -q -p no:cacheprovider tools/seeds` green (the seed tool's tests; without pytest,
  `python3 -m unittest discover -s tools/seeds`). The seed contract is
  [`validate-seeds.md`](validate-seeds.md).

Work is test-first: a failing case that pins the behavior, then the code. The working tree is CRLF
(line-endings-§2); a file written with LF fails `test_eol` until it is converted.

## The four out-of-game suites

| Suite | Command | Gates the commit? | Gates the release (tag)? |
|---|---|---|---|
| `lint` | `~/.claude/dev-copilot/bin/ka0s-bounded luacheck .` | yes | yes |
| `tests` | `lua tests/run.lua` (both profiles) | yes | yes |
| `perf` | `lua tests/perf.lua` (both profiles; the frame-budget checks for every window, transition, settings page and report verb, then the Combat Sequence's capture and paint scenarios, [`performance.md`](performance.md), *Offline* and *Frame budgets*) | no, recorded only | yes, at `pass`; a skip is not evaluated |
| `complexity` | `bash tests/_kit/run-automated-tests.sh --suite complexity` | no, recorded only (complexity is never a commit gate, testing-§4) | yes, at `pass` with zero functions above CCN 15 (`suites.complexity.warnings == 0`, automated-tests-§3) |

## How the harness works

- `tests/run.lua` builds one isolated instance per `loadInstance(opts)`: a fresh client mock
  (`tests/wow_mock.lua` on the kit's `mock_*` files), the vendored LibKa0s files read out of
  `LibKa0s.xml` in its own order, the addon's files read out of `CombatTrail.toc`, then
  `OnInitialize` and `OnEnable`. The runner cannot drift from what the client loads.
- `_G.CT_TEST` is the suite's handle: `T.NS`, `T.mocks`, `T.load(opts)`, the secret helpers
  (`T.secret`, `T.isSecret`, `T.reveal`, `T.installSecretValue`, which `Kit.expose` publishes from kit
  revision 73) and `T.mockMeter`, the scripted `C_DamageMeter`
  (`tests/mock_meter.lua`). `tests/mock_formatter.lua` scripts the client's number formatters (a
  truncating one, and one that passes a fraction through raw) and `AbbreviateNumbers`.
- The suites start from a player who has seen the skin picker; `T.load({ loginPicker = true })`
  keeps it unseen. They also start with the Combat Sequence closed and its auto-open off (the shipped
  defaults are open and on, owner feedback item 1; the fixture writes `sequence.drawer.*`), so the HUD
  suites keep their pinned heights; `T.load({ logDrawer = true })` keeps the shipped Combat Sequence
  (the drawer's suites).
- `KA0S_KIT_CLIENT=forever` loads the kit's WoW Forever client globals, so `NS.Compat.IsForever()`
  answers true and every Retail-only feature must be absent. Each per-client feature has a present
  test and an absent test.
- The kit's own gates run as suites too: line endings, the US-English prose gate, the 1500-line cap,
  lizard's sighted parity, client globals, the TOC-comment paths (`test_toc_paths`, kit revision 68:
  every `core\`, `modules\` or `settings\` path a comment line of `CombatTrail.toc` names resolves to a
  tracked file), the diagnostics contract, the skin switch and the skin values. `tests/test_docs.lua` holds the doc set to the code.
- `tests/test_disabled.lua` is the whole-addon disabled-state conformance suite (slash-commands-§7,
  *The conformance test every addon ships*): the ten steps against the real write seam
  (`general.enabled` and `/ct disable`), over a baseline with every window and both cast lanes on
  screen (steps 4 and 5 hold each of them down, OnUpdate scripts included), with `-- red under:`
  comments on steps 3 to 6 and 10, plus the
  cases for what outlives a stand-down (the skin notice's retry, the next-frame settles, no bare
  `C_Timer.After`, no non-unit event on a private frame).
- `tests/test_surface_parity.lua` is the stub-surface parity suite (testing-§8): per adopted LibKa0s
  module, the members this addon reaches (each list named by the grep that produced it) present with
  the same type on the live load and on the library-absent load (`T.load({ libFiles = {} })`). The
  Skin case also holds the hand-copied stub list to the library's `VOCAB`. Charts, Stepper and Tooltip
  have no stub table, so their cases hold each caller's own fallback instead.
- `tests/test_locale.lua` reads the enUS files the TOC names as one table (localization-§6): it fails on a
  key written twice, a key the code reads that no file defines, a key nothing reads, a character some
  shipped face cannot draw, and a topic file's TOC line with no `LOAD-BEARING` note.
- The test and sim mode cases (`tests/test_preview.lua`, `test_sim.lua`, `test_race_preview.lua`,
  `test_sim_race.lua`, `test_real_name.lua`, and the strip and fold cases in `test_window_chrome.lua`
  and `test_minimize.lua`) feed the samples through the views' own render paths. Each re-look under
  [`test-sim/`](test-sim/) records which case pins which gap; the 2026-12-14 one pins the folded
  windows' mode tag (TEST or SIM, with *Show title* off too; the fold's own marker since FF-3), `/ct test notree` on WoW Forever, and
  a sim played under folded windows, and the 2026-12-31 one pins `/ct test merged`, the sample
  history's reach through the 90 days kept, and each Retail board's map and encounter IDs.
- `tests/test_grip_lock.lua` holds a locked window's resize grip (R8B-GRIP; LibKa0s Core 22's
  `isLocked`): on the DPS HUD, the detached Combat Sequence (its own `sequence.window.locked` too) and
  the Race window, the grip hides and refuses a press while locked, stays hidden through a fold's
  expand and on a show while locked, and each footer follows its grip with no inset set by hand; the
  Results window has no lock and its grip ignores it.
- `tests/test_fade.lua` is the fade's suite (LibKa0s#98, FF-2): the Window tab's three rows, the Tool window
  scale beside them (its row, its write and an open console resized, LibKa0s#167; the windows its tooltip names, LibKa0s#179), the default a composed
  row's tooltip says once (LibKa0s#168) and the config the fader reads, then one case per routed family (the DPS HUD, the Results window, the
  detached Combat Sequence, the Race window on Retail, the compare, gear view and timeline, a cast
  lane) with the fade switched to `live` and stepped (`W.FadeStep`, `W.FadeFinish`): shown at its
  resting alpha, hidden only once the fade-out ends, and a show during a fade-out turning it back.
  Its named frames fire OnHide on a Hide, as the client does (the kit's do not), so the cases that
  tell the fade's own Hide from Escape's run as they would in game. Every other suite runs the fade
  instant (kit revision 76) and asserts end states unchanged. Its last section (test-sim 2026-12-16)
  watches test mode's route through the fader: `/ct test` fading the HUD, the Results window and a
  lane in (the Race window too on Retail), its stop fading them out, a second press inside the
  fade-out turning them back, and no fade's own Hide counted as a close; then a sim's: `newbest`
  fading the lane in as it starts, the HUD on the fight's first hit and the Results window at its
  step, the stop fading each out, and Escape inside the Results window's fade-in still the player's
  close (`race-newbest`'s Race window too on Retail).
- `tests/test_flow_report.lua` opens every tab of every settings page with a recording
  `geterrorhandler` installed. It fails if the flow engine reports a row with no subgroup that draws
  under the previous subsection's heading (LibKa0s OptionsFlow minor 4, options-ui-§7). The kit's
  mocks install no handler, so without this suite that report would be silent headless.

## Suite order and `--jobs`

`lua tests/run.lua --jobs N` (or `--jobs auto`) fans the suites out to N child runs, each with
`--shard I/N` (testing-§14). Every shard loads every suite file, so what a suite publishes at load
time is there, but runs only its own contiguous slice of `SUITES` in `tests/run.lua`. `auto` picks N
from the machine, so the slice boundaries move from one machine to the next, and **every suite stands
on its own**: it never leans on state an earlier suite left behind, and it leaves nothing behind that a
later suite would trip on. A suite that needs a setting sets it and puts it back; the only hook between
suites is the kit's `afterSuite`, and there is none before a suite. The 2026-12-16 sweep found every
suite already self-sufficient on both profiles, so the runner carries no stand-up helper.

To check one suite alone, run it as its own shard: `lua tests/run.lua --shard I/N` (and the same under
`KA0S_KIT_CLIENT=forever`), where N is the number of entries in `SUITES` and I the suite's place in
it. The commit gate's `--jobs auto` runs are what catch a new order dependency.

## Where the counts live

- [`test-cases.md`](test-cases.md) is the generated inventory and the authoritative pass count. The
  README's Tests badge carries its Total, and `tests/test_docs.lua` fails when they differ. It is
  listed under the Retail profile: 2182 cases as measured on 2026-12-31, plus
  one declared skip. `KA0S_KIT_CLIENT=forever lua
  tests/run.lua` runs 2171, without the Retail-only cases. In a
  checkout with no sibling `../LibKa0s`, the two vendor-sync cases skip at run time, so the run reports
  two fewer passes.
- [`smoke-tests.md`](smoke-tests.md) is the in-game suite the owner runs; an agent never marks a row
  passed.
- [`automated-tests/README.md`](automated-tests/README.md) is the record of the four suites over time.
