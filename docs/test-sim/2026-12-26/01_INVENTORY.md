# Test and sim mode re-look 2026-12-26 — 01 Inventory (Ka0s Combat Trail)

Phase 1 of `/dev-copilot:wow-test-sim-mode-data` (dev-copilot 2.37.0). It is read-only on addon code
and was run on branch `feat/2026-12-26-release` at `a5e66b5`, with the release's uncommitted quirks
restamps and the untracked `docs/pre-release-checklist/2026-12-26/` left as they were.

**Why now.** The owner asked on 2026-12-26 to "regenerate test/sim mode data for all addons in the
roster", ahead of a release of every addon. The last deep re-look was `docs/test-sim/2026-12-16/`
(TS2, landed and released in `2.1.0-release` on 2026-12-17). This bundle re-reads what landed since
that tag (`git log 2.1.0-release..HEAD` over `core/ modules/ settings/ locales/` and the TOC), the
surfaces those changes reach, and what the earlier bundles left open. The 2026-12-09 bundle remains
the last whole-addon inventory. Groups A to H below record only what changed; everything else stands
as the 2026-12-09, 2026-12-14 and 2026-12-16 inventories recorded it.

| Commit(s) | What the player meets | Reaches test or sim data? |
|---|---|---|
| `1e1a084` (PL-R F2) | The sample history is built once a session, and every ask (test mode, each state word, the sim) gets a copy dated from the ask | **Yes**: `MockFights.Dataset` (this bundle) |
| `35c0a3a` (F1) | Settings › History's *Stored now* line reads *counting…* until a cold store is measured | No: a settings-panel line, not a display |
| `c7e1927`, `841e248`, `bd348cf`, `394b038`, `c3aef23`, `b9cd393`, `e53812f` (F3 to F9) | The Results window keeps its filtered list, group keys, sort, Insights stats, Timeline build and compare target per change sequence; a shell dirty flag skips a redraw when nothing moved; a saved fight redraws a frame later | **Yes**: the test-mode swap of the Results window's source (this bundle) |
| `00e43a9` (F10) | `[TIMING]` lines on every window open and heavy transition, *test mode start* among them | No new visible state; `Preview.Start` is wrapped (`modules/Preview.lua:603`) |
| `10b3f82` (IR-R) | Every game icon cropped 0.08 through the library; a lane's *Icon zoom* floors at 8% | Drawn by the existing samples (the lanes, the HUD, the Results rows) |
| `a7033b6` (IR-R #161) | The Results table's column drag reads the library's `IsDragging` | No data change |
| `ef702b7` (WT-CT) | The debug console and perf panel titles read "Combat Trail" | No: library windows, no sample data |
| `d8ebe00`, `fb3086b`, `35cb74b` | Re-vendors to LibKa0s v1.137.0, v1.138.0, v1.142.0 | Checked against the Sim document below |
| `5cf9f83`, `b2fa923`, `c7354f7` | Dead exports dropped, docs | No |

## Sources

- **Standard:** v2.142.0 (2026-12-26). Read from the sibling `../WowAddonStandards` checkout, which is
  clean and whose HEAD `10ff37b` equals `git ls-remote origin master`, so it stands in for the raw
  fetch. Section files were found by following the Sections list in `standards/STANDARDS.md`.
  `preview-mode` was read whole. Neighbors were read for the rules the rows touch: `options-ui` (§15),
  `slash-commands` (§7), `standalone-windows`, `frame-layering` (§2), `compat`, `clients`,
  `client-quirks`, `forever-quirks`, `events-frames-taint` (§11), `localization`, `savedvariables`,
  `library-stack` (§7), `testing` (§12, §13), `automated-tests` (§5), `documentation` and
  `anti-patterns` (#80, #97, #112, #118, #126, #128, #134).
- **Library:** LibKa0s v1.142.0 (root `CLAUDE.md` provenance line). The vendored Sim files are
  `Sim.lua` minor 9, `SimTimeline.lua` 3, `SimPanel.lua` 13 and `SimPanelRender.lua` 8, so the Sim
  document read is `git -C ../LibKa0s show v1.142.0:docs/api/Sim/version-9.3.13.8-docs.md`: the same
  document as the 2026-12-16 re-look (v1.135.0). None of the three re-vendors since moved a Sim minor,
  so no host-contract obligation is new. The parts used are *The host contract (H1–H10)* (H4, H5, H8),
  *What the library enforces, and what it only documents* and *Sample characters*.
- **Clients:** `retail+forever` (`scripts/roster_clients.py CombatTrail`). Every matrix carries a
  Retail and a WoW Forever column. TOC `## Interface: 120107, 16001` (Retail 12.1.7, WoW Forever
  1.60.1).
- **Documented deviations** (`docs/ARCHITECTURE.md`, `## Documented deviations`): the same three rows
  (the `/ct` slash, the Retail-only `Bindings_Mainline.xml`, the owner-look option defaults). None
  touches test mode or the sim. The only edit to `docs/ARCHITECTURE.md` since the tag is the
  `performance.md` map row.
- **Earlier answers:** `docs/automated-tests/20261217-224114/ANALYSIS.md` (the 2.1.0 release) answers
  *Refreshed*, citing the TS2 commits. The 2026-12-16 bundle carried 2026-12-09 **TS-10** and
  **TS-15** as Deferred, TS-15 explicitly to this release's Step 1b; both are carried in 03.
- **Fresh audit:** none newer than the changes.

## 1.1 What the changes draw

### The session's sample build (F2)

`MockFights.Build` (`modules/MockFights.lua:695`) is the former `Dataset`: the sample history, the
Retail sample races among it (`NS.MockRaces.AddTo`). `MockFights.Dataset` (`:746`) now builds once a
session and hands each caller a copy (`copyRecord`, `:725`): a fresh fights array of fresh records,
each record's `usage` lists copied, each `t` moved on by the time since the build. The plan's casts,
the log and the slices are shared read-only between copies. `MockFights.Forget` (`:757`) drops the
build on every `SETTINGS_CHANGED` (`:763`): the Training dummies and late-cast lists, and the profile,
decide what a sample race reads as.

The callers are test mode's start (`modules/Preview.lua:443`) and the sim's queue (`:475`).

**States:** the first ask (a build), a later ask (a copy), a copy dated hours after the build, a note,
a usage edit or a delete on one copy (it stays there), a settings change between asks (a new build).

### The Results window under its caches (F3 to F9)

Every cache keys on `ResultsSource.Seq()` (`modules/Results_Source.lua:65`). The sequence moves on a
source swap or a sample change (`changed`, `:42`), on `Source.Invalidate` (`:186`), and on
`FIGHT_SAVED`, `FIGHTS_CHANGED` and `SETTINGS_CHANGED`. The shell's dirty flag (`paintKey`,
`modules/Results.lua:599`; `Results.MarkPainted`, `:606`) skips the list's Refresh and the detail's
render when the key has not moved. On a source swap `Results.OnSourceChanged` (`:1148`) tells both
views `SampleView(..., true)` (`:1154-1155`), the quiet form: the shell redraws the shown tab once, and
a hidden Insights tab redraws on its next show (F7).

**States reached by test mode:** test mode turned on over a Results window **already open and painted
on the live store** (Fights tab, then Insights), turned off again (the live list back), and turned on
once more (a fresh sample copy). Test mode started with the window closed is the route every existing
case takes (it opens the window on the sample).

### The icon crop (IR-R)

`NS.CropIcon`, `NS.IconFloor` (`core/CoreSetup.lua`) and `NS.IconText` (`core/WidgetsSetup.lua`) crop
every game icon 0.08. The lane's *Icon zoom* slider now starts at `NS.ICON_CROP`
(`settings/Lanes.lua:253`), and a stored value under it draws at the floor
(`modules/LaneRender.lua`). Test mode's lanes, HUD and Results rows draw the sample spells, trinket
and potion through these paths.

### Event-driven, in the player's words

1. *I turn test mode on with the Results window open on my own fights: it switches to the sample
   fights in place, on both tabs; off, my fights come back.*
2. *I edit a sample fight's note, turn test mode off and on: the note is gone (a new copy), and the
   start is quick.*
3. *A saved fight shows up in an open Results window one frame after combat ends* (F6, live only:
   the sim saves into its own store and opens the window at its last step).

## 1.2 The inventory of test and sim data

Both discovery commands were re-run. The name list is unchanged since 2026-12-16 (`modules/Preview.lua`,
`modules/MockFights.lua`, `modules/MockRaces.lua`, `modules/MockRotations.lua`, `modules/Sim.lua`,
`modules/SimRace.lua`, `core/SimSetup.lua`, plus the suites). The switch grep adds no new file.

### A. Test mode

- **Switch and handler:** unchanged (`NS.ToggleTestMode`; the `test` verb, the Master-controls row,
  the launcher entry, the skin picker's eye).
- **State words:** Retail `race [idle|armed|running|result]` (`modules/Preview.lua:76`, `:494`);
  WoW Forever `notree`. Unchanged.
- **Data sets:** the held fight (`MockFights.Sample`, `:787`), the sample history (`MockFights.Dataset`,
  now a copy of the session's build, 1.1), the sample rotation on the lanes, the sample race (Retail).
  All seeded, session-only. The build is a file-local (`built`, `builtAt`), never SavedVariables.
- **What turns it off:** unchanged (combat, a real race's arm, its own switch, Reset all settings,
  the stand-down).

### B. The unlock preview

None. Combat Trail has an explicit test mode.

### C. The simulator

Unchanged: `core/SimSetup.lua:25` (`NewSeam`), the descriptor in `modules/Sim.lua` (`name =
"CombatTrail"`, `:332`; `scenarios`, `:337`), five fight scenarios (`:54-60`, each five steps,
`:234-238`) and Retail's eight race scenarios (`modules/SimRace.lua`). The sim's history now comes from
the session's build (`modules/Preview.lua:475`), so a scenario after test mode, or a second scenario,
reuses the build rather than paying 73 to 103 ms for it.

### D. One-shot previews and showcases

Unchanged (the Test toast, the new-best toast's preview, the call-out sample).

### E. Sample people

Unchanged. Every person comes from `Sim.Sample` and `Sim.SampleCrowd` (`modules/MockFights.lua:83-105`,
`CROWD_SEED` 13307). The copy shares each record's `who` and `identity` tables read-only, so the names
are the build's. `tests/test_showcase.lua:192`, `:206`, `:232`, `:259` and `tests/test_real_name.lua`
still hold them.

### F. Suites

- **The session build:** `tests/test_preview.lua:253`, "the sample history is built once a session,
  and each ask gets its own copy" (one build for two asks; fresh arrays and records; a note and a usage
  edit stay on their copy; a copy two hours later is dated two hours later; a `SETTINGS_CHANGED` builds
  again). Red if `Dataset` builds on every ask or shares records.
- **The dirty flag:** `tests/test_results_table.lua`, "a saved fight redraws a shown list, one frame
  later" and "a re-open and a tab switch back with nothing moved repaint nothing" (both on the live
  store). F7's quiet `SampleView`: `tests/test_insights.lua:363`, which swaps the source by
  `ResultsSource.Use` directly.
- **No case turns test mode on over a Results window already open on the live store.** The cases that
  reach the Results window in test mode open it from closed (`tests/test_preview.lua:61`), and the one
  that starts test mode with the window open (`tests/test_results_table.lua:885`) reads the source,
  not the drawn rows. The swap's route through `Preview.Start` → `Source.Use` → `changed(true)` →
  `OnSourceChanged` → a quiet `SampleView` → the shell's render with a moved key is unpinned end to
  end: a source swap that forgot to move the sequence would leave the live rows drawn under the TEST
  strip and keep every suite green.
- **The crop:** `tests/test_icon_crop.lua` holds every file but `core/CoreSetup.lua` to no hand crop.
- **The earlier rows:** the 2026-12-16 cases (TS-1, TS-2 in `tests/test_fade.lua`) are present and
  green in today's baseline.

### G. Smoke rows

| Row | Client | Covers | Signed off |
|---|---|---|---|
| SM-CT-PL3 | Both | `/ct test` off and on, the race words, `/ct sim newbest`: quick starts, the samples read as before (F2, F7) | owner reported pass (2026-12-25) |
| SM-CT-PL4, PL6 | Both | the Results window's re-open, tab switches, filters and a skin switch, live (F3 to F7) | owner reported pass (2026-12-25) |
| SM-CT-PL5 | Both | a saved fight appears in an open Results window (F6), live | owner reported pass (2026-12-25) |
| SM-CT-M16 | Retail | the sample gear, trinket and potion draw a name and icon; notes they are The War Within Season 1's | see `docs/smoke-tests.md` section 8 |
| SM-CT-M24, M25 | Both, Retail | the fade under test mode and the sim (2026-12-16 TS-3) | per the sign-off table |

**No row turns test mode on over a Results window already open on the player's own fights**, and none
edits a sample fight and checks that the next test mode starts without the edit.

### H. Docs

- `docs/slash-dispatch.md` (the `test` and `sim` rows, the refusals, *What the sim does not play*):
  unchanged since 2026-12-16 and still true.
- `docs/performance.md:287` records F2 (the sample history built once a session, copied per use).
- `README.md` test mode and sim lines: unchanged.
- `docs/ARCHITECTURE.md` registers `docs/test-sim/` as a repo-own frozen store.

## 1.4 The client split

- **The session build:** both clients. Retail's build carries the sample races; WoW Forever's has none
  (`modules/MockRaces.lua` loads on Retail only).
- **The Results caches:** both clients.
- **The crop:** both clients.
- **Currency, Retail.** The boards are Midnight's (The Voidspire's Vorasius 3176, Imperator Averzian
  3177, Fallen-King Salhadaar 3179; Murder Row; Windrunner Spire at +12; The Sinkhole delve, tier 8;
  Eversong Woods), as the 2026-12-09 TS-6 refresh set them. **The sample gear is not:**
  `modules/MockFights.lua:65` names items 212000, 212002, 212004, 212454 (trinket) and 212395, and
  `modules/MockRotations.lua:51-52` the trinket 212454 (on-use spell 443124) and the potion 212265
  (spell 431932): The War Within Season 1's (Mad Queen's Mandate, Tempered Potion), per SM-CT-M16 and
  the 2026-12-09 TS-15. The character level (90) and item levels (721.4 and 716.0, `:117-118`) were
  set against those items. The release targets 12.1.7. The ids still resolve on Retail (items stay in
  the client), so this is a stale season, not an *Unknown* item: a currency count, not a fidelity
  break. Which 12.1.7 items replace them cannot be checked offline here; Phase 2 checks each against
  wago.tools' Retail `ItemSparse`/`SpellName` at the build the TOC names and keeps SM-CT-M16 as the
  in-game read.
- **Currency, WoW Forever.** Molten Core, Stratholme and Winterspring, each id checked in the `wowf`
  DB2 at 1.60.1.71346 (2026-12-09 TS-6); the gear 16939, 16942, 16938, 19991, 18855, the trinket 19991
  and the potion 13444. The TOC's 16001 is still 1.60.1. Current.

## 1.5 Secret values and combat

Unchanged since 2026-12-16. The session build and the caches run out of combat (test mode ends on
combat; the sim refuses it), read no secret value, and the copy carries plain numbers the build made.
A saved fight's one-frame-later redraw (F6) reads the stored record, whose numbers the recorder
already made plain. No new combat path.

## 1.7 The baseline

Run from the repo root on 2026-12-26 at `a5e66b5`, output in the session scratchpad.

| Gate | Result |
|---|---|
| `~/.claude/dev-copilot/bin/ka0s-bounded luacheck .` | 0 warnings / 0 errors in 235 files |
| `~/.claude/dev-copilot/bin/ka0s-bounded lua tests/run.lua` (Retail) | 2059 passed, **1 failed**, 1 skipped (2061) |
| `KA0S_KIT_CLIENT=forever ~/.claude/dev-copilot/bin/ka0s-bounded lua tests/run.lua` | 2049 passed, **1 failed**, 1 skipped (2051) |

The one failure on both profiles is `docs: the Documentation map registers every doc under docs/, each
once, each on disk`: `docs/pre-release-checklist/2026-12-26/00_SUMMARY.md is not in the Documentation
map`. That file is the release run's untracked pre-release record, not this bundle and not addon code.
It goes green once the release run registers `docs/pre-release-checklist/` in the Documentation map
(or commits it where the map already names it). No test-mode, preview or sim case fails. Phase 2 waits
on that one row only in the sense that its gate must read 0 failed before a ledger row closes.
