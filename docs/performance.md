# Performance — Ka0s Combat Trail

How much the addon costs, and how to measure it (documentation-§3; performance). The harness is
wired: `core/PerfSetup.lua` builds `NS.Perf` from LibKa0s-Perf-1.0, the reserved `perf` verb drives
it, and captures land in `CombatTrailPerfDB`. The capture protocol and the record contract are the
library's; this page says what this addon brackets and why.

## The buckets

Declared in report order in `core/PerfSetup.lua`; each is a `Perf.Note(key, ms, parent)` around the hot
path, taken only while `Perf.on` is set, so an idle harness costs one boolean test.

| Bucket | Brackets | Why it is hot |
|---|---|---|
| `laneCast` | every `UNIT_SPELLCAST_*` a lane hears (modules/LaneCasts.lua) | runs on every cast and pet cast, in combat |
| `laneRender` | each lane's `OnUpdate` and push (modules/LaneRender.lua) | runs every frame while icons are visible |
| `probe` | the armed probe's cast and combat events (modules/Probe.lua) | only while `/ct probe` is armed |
| `meter` | the live read of the player's and the pet's sources (modules/Meter.lua) | every HUD tick in combat |
| `fight` | every combat, encounter and meter event (modules/Watchers.lua) | the meter's session events fire often in combat |
| `fightStart` | `FIGHT_STARTED`'s receivers, said from modules/Fight.lua (the pull and a meter split): the HUD's open at the pull, the loadout snapshot, the Combat Sequence's, the casts', the usage's and the chart's starts, the race's bind (PF-CT-02) | once a pull, and once per meter split |
| `loadout` | modules/Loadouts.lua's pull snapshot: the talents (with `C_Traits.GenerateImportString`) and the current gear set, or a pending recon run at once (PF-CT-02) | once a pull |
| `firstHit` | `FIGHT_FIRST_HIT`'s receivers, said from modules/Fight.lua: a race's clock starting (Race's `begin`: the pending slot's `persist`, then `RACE_STATE_CHANGED` and `RACE_STARTED` with their receivers) (PF-CT-02) | once a fight |
| `race` | every race event: both regen edges, `PLAYER_DEAD`, the meter's session updates and the player's casts (modules/RaceWatchers.lua) | only while a race runs or waits for its read (Retail) |
| `autoArm` | auto-show's and auto-arm's target, nameplate and `PLAYER_ENTERING_WORLD` events (modules/AutoArm.lua) | only while either rule is on, Race mode on (Retail); nameplates churn in a city |
| `casts` | each cast the fight record keeps (modules/Casts.lua), inside `laneCast` | every cast, in combat |
| `combatLog` | every aura and death the Combat Sequence hears, and its aura diff on a full update or a `UNIT_AURA` with no update info (no hit or heal since CSEQ-1: `UNIT_COMBAT` is never registered; no combat-end line since owner feedback item 10) (modules/CombatLog.lua's frame; the bracket keeps its name, so older perf-analysis bundles still compare); its casts come in through `laneCast` and are not bracketed again | every `UNIT_AURA` on the player and the target, only while a fight is open; on WoW Forever without update info every one on the player is a diff, up to 80 reads (two filters, `AURA_LIMIT` each) |
| `slices` | the damage chart's once-a-step read (modules/Slices.lua), holding `meter` | every 2 s in combat |
| `hud` | the HUD's read and redraw on each beat (modules/Hud.lua: its own beat, or the race beat's call), holding `meter` | `hud.refreshRate` times a second (4, 5, 10 or 20, default 10) while the HUD is up on a live fight; no read in the settle |
| `hudRender` | the redraw alone (`render()`) inside each `hud` beat, so the read and the redraw split without subtracting `meter` (PF-CT-01) | as `hud` |
| `hudCasts` | the beat's cast read for the chart's icons (`Casts.Live`, every `Hud.CAST_READ` s) inside `hudRender` (PF-CT-02) | once a second while the HUD is up on a live fight |
| `raceWindow` | the Race window's redraw on each race beat and its idle events (modules/RaceWindow.lua); it reads no meter | `hud.refreshRate` times a second (default 10), only while the window is shown and a race runs or waits for its read (Retail) |
| `raceClock` | each race beat (modules/RaceClock.lua): the HUD's read and redraw, then the one `RACE_CLOCK` send, holding `hud` and the Race window's redraw | `hud.refreshRate` times a second (default 10), only while a race (real or sample) runs or waits for its read (Retail) |

Nested buckets are reported as their own lines; the outer bucket's figure includes the inner one, so
never sum the report's column. The descriptor declares the parent each nested bucket usually runs inside
(`within`, performance-§3), and every bracket passes the parent it actually ran inside, or `false` at top
level, so the report prints the nesting it observed (PF-CT-03, the 2026-12-10 captures' Action 1):

| Bucket | Declared `within` | What its call sites pass |
|---|---|---|
| `casts` | `laneCast` | `"laneCast"`: it is a `LaneCasts` listener |
| `meter` | `slices` | `"slices"` from the chart's step, `"hud"` from the HUD's beat, nothing from the first-hit read and the probe's samples (unstated) |
| `hud` | `raceClock` | `"raceClock"` on the race beat, `false` on its own beat and `FIGHT_TICK` |
| `hudRender` | `hud` | `"hud"`: it brackets the redraw inside each beat |
| `hudCasts` | `hudRender` | `"hudRender"`: it is taken only inside a beat's redraw (a redraw outside a beat is not bracketed) |
| `fightStart` | `fight` | `"fight"` from the watchers, `false` from Fight's tick (a split found by the unbound scan) |
| `loadout` | `fightStart` | `"fightStart"`: Loadouts hears `FIGHT_STARTED` |
| `firstHit` | `fight` | `"fight"`: the first hit is a meter event the watchers bracket |
| `raceWindow` | `raceClock` | `"raceClock"` on `RACE_CLOCK`, `false` on its idle events |
| `laneRender` | none | `"laneCast"` at the push (`LANE_PUSH` is sent inside `laneCast`), `false` in the lane's `OnUpdate` |

A bucket with two homes reads `observedMixed` in the record. Every other bucket is a root.

## The budget

- The lanes animate in `OnUpdate` only while an icon is visible, and nothing polls while idle (spec
  §2's anti-goal).
- The HUD reads and redraws on ONE beat at a time at `hud.refreshRate` (default 10 a second, owner
  2026-11-13), not per frame; its rows and the Results window's rows come from pools. Outside a race
  that is the HUD's own AceTimer (`Hud.SyncBeat`), running only while the HUD is up on a live fight
  that moves; in a race it is the race beat. Each beat is one `Meter.ReadLive` (the player's source
  and the pet's) and the whole redraw, so the HUD's meter cost scales with the rate: 10 a second is
  2.5 times the old 4 Hz, 20 is 5 times. No read in the settle (Fight out of combat): the beat then
  redraws from the last read. Hidden, nothing reads.
- The redraw places only what changed (PF-CT-01, the owner's choice of 2026-12-10 over lowering the
  10 a second default): the Retail capture 20261210-125819 put at least 0.91 ms of each 1.09 ms HUD
  beat in the redraw, run in full ten times a second. A spell row stays bound to its slot from one
  beat to the next and is anchored, striped, colored and shown again only when its slot changed (its
  index, its rank, the player's or the pet's, the name column, the pixel size or the Appearance
  stamp); its name and icon are looked up again only when a plain spell ID changed. The chart and the
  pace bar are placed again only when the figures they are placed from (the anchor, the offset, the
  width, the plot's height) or the Appearance stamp change, and the chart's columns are laid again
  only when their count, the width or the height change (each `Place` used to lay all of them again).
  What cannot be compared is still drawn every beat: the live figures are secret in combat, so each
  row's bar and amount, each column's value and the pace bar's total go to their setters on every
  beat, and so does a secret spell ID's name and icon lookup. `hudRender` measures the redraw apart
  from the read.
- On WoW Forever, with no pet source, the live read also splits the pet's figure out of the player's rows
  (callout plan row C7): two passes over the rows it already copied, each value proved plain first,
  and one small table for the pet's part. It builds no row array (the pet's rows stay in the player's
  list, marked), keeps its sums in one file-scope table, asks the cast set through
  `Casts.IsPetSpell` (no copy of the set), and stops at the first secret value, so a sealed fight
  costs one pass to its first row.
- `FIGHT_TICK` stays 0.25 s for its other receivers (the chart's slices, the unbound scan): raising it
  to the HUD's rate would multiply their work for nothing, and the slices' 2 s steps need no finer tick.
- The race beat is one AceTimer at 1 / `hud.refreshRate`, running only while a race runs or waits for
  its read, and never outside a race. Each fire has the HUD read and redraw (`Hud.OnRaceClock`), then
  sends one `RACE_CLOCK`, on which the Race window redraws its body from stored records, `GetTime()`
  and that same read, so a race costs no read beyond the HUD's. The Race window has no timer and no
  read of its own; its two mini pace bars (over Best by now and in each Checkpoint) are set from that
  same handed-in figure. The player's
  damage it draws beside the best's is the HUD's last read, taken as a field lookup
  (`Hud.LiveDamage`), not a read. The clock's color costs one blend (`RaceWindowBoard.ClockColor`), two
  `SetTextColor` calls and one `SetColorTexture` per beat.
- The center call-out (LibKa0s-Callout-1.0, Retail) runs an OnUpdate only while it counts or holds a
  call-out: modules/Countdown.lua keeps one AceTimer waiting through the race and hands the call-out
  the countdown a second before its window, so its frame clock runs for at most the window plus that
  second (11 s at the default 10) and STOP's hold, and sleeps the moment neither is up. Its animations
  are AnimationGroups the client runs, with no OnUpdate of their own. Each new number costs one race
  beat off the timer (`RaceClock.Kick`): one per number of `race.finalCountdown`'s window, ten at the
  default and at most twenty.
- The equipment recon walks the gear once per burst of `PLAYER_EQUIPMENT_CHANGED` /
  `UNIT_INVENTORY_CHANGED` (one coalesced 0.5 s timer), never per event and never per fight: the pull
  takes the current set's key.
- The Combat Sequence (#11, CSEQ-1) does constant work per event: one line into its ring, whose slots
  are reused once it is full (`NS.Constants.LOG.RING`, 2000 lines), so a busy fight allocates nothing
  per line after the first 2000 of the session (`tests/perf.lua` pins 0 bytes per event). Its events
  are registered only while a fight is open. With update info, a loss is a lookup in the unit's
  aura-instance map. On a full update, or with no usable update info, the unit is walked once (at most
  `AURA_LIMIT` reads per filter; the target walk reads HARMFUL alone) into a scratch map, which is
  diffed against the current map in one pass each way and then swapped with it. The scratch map, the
  walk-order array and the fade array are reused, so a warm diff allocates nothing, and only plain
  numbers are compared or used as keys. The map is walked silently at the fight's start and at a
  target change. The fight's saved lines are built once, out of combat, when the record is.
- The Combat Sequence's live views (the DPS HUD's drawer, the detached window) repaint on one AceTimer each
  at `NS.Constants.LOG.REPAINT` (0.1 s), only while shown, and a tick with nothing new paints nothing
  (`logPaintIdle`, 0 bytes). The Combat Sequence page's *Show new rows* throttle (`sequence.view.throttle`) only
  spaces out what those ticks reveal; the capture and the store never wait on it. The rows' text size
  and height (`sequence.view.fontSize`, `sequence.view.rowHeight`) are read at layout, which runs only when the
  width, the rows, the columns or one of those two change, never on a paint: a new text size sets each
  pooled label's face once (a named font object per size, made once and kept).
- The live views' scroll bar (owner feedback item 6, Spell breakdown's indicator) needs the count of
  lines the view accepts, and walking the 2000-line ring on every paint cost 2.2 ms a paint against
  0.16, so the feed keeps the count instead (`LogTable.Count`): it adds the lines that arrive, takes
  off the lines the ring drops (a mark per slot), and counts again only when the floor, the top or the
  filter changes (`LogTable.Refilter`, from each home's seed and chip click). An indicator that did not
  move is not placed again. With the chips shown by default (item 9) the drawer's height reads the
  HUD's width on every beat, so the HUD's `width()` reads through `NS.GetSetting` rather than the
  local path walker, whose iterator cost 88 bytes a call (`logPlaceIdle` back to 0.2 bytes a beat).
  `logPaint` is 3,928 bytes a repaint at the default five rows (re-measured 2026-12-08, CT-19, on Lua
  5.1.5 with `tests/perf.lua`): up from 2,736 (R4-CT-07, 2026-11-26) at 19b4d17 (R5-CT-04), where a
  pet's cast row gained the paw and its name moves to make room for it, so a beat that mixes the pet's
  lines and yours re-anchors the name and shows or hides the paw (the kit's widget recorder, 48 bytes a
  call). Earlier: 5,376 at the old default of ten, CSEQ-1 (each row paints one label fewer with Amount
  gone); 6,992 at CLF-2, 5,696 at eight rows. Its ceiling is still 10,240.
- The settle read, the record build and the purge run out of combat. A purge that falls due in
  combat, while a fight is open or while a sim runs, the daily one or the login and stand-up one (`Retention.Sync`: a
  `/reload` in combat, a mid-pull `/ct enable`), waits (`Retention.RETRY`, 60 s) and is asked again.
- When the HUD's beat and a slices boundary tick land in one frame they share one `Meter.ReadLive` of
  the session: both bracket their read with `Meter.ShareLive`, whichever runs first asks the client
  and the other is served it within that frame (`GetTime()`), so the client is asked once a frame.
- The chart's cooldown icons are laid again only when the casts, the span or the geometry change,
  compared by value, since the HUD builds a fresh list every tick.

## The worst calls of the 2026-12-10 Retail capture

[20261210-125819](perf-analysis/20261210-125819/ANALYSIS.md) (Action 3) found two single-frame hitches
and could not say what caused either, because a bucket records its worst call's length and not its
event. What the code says (PF-CT-02):

- **`fight`, worst 5.08 ms** (mean 0.011 ms). The watchers' handler is cheap in itself; what runs inside
  its bracket on an edge is every receiver of the message Fight sends there, synchronously. Two edges
  carry real work. At the pull, `FIGHT_STARTED`: Loadouts snapshots the talents, which builds the
  loadout's import string with `C_Traits.GenerateImportString` at every pull, and takes the gear set;
  the HUD may open (`hud.openOnPull`) and draw for the first time; the Combat Sequence, the casts, the
  usage and the chart open their capture; the race binds the fight. At the first hit,
  `FIGHT_FIRST_HIT`: a race's clock starts (Race's `begin`: the pending slot's `persist`, then
  `RACE_STATE_CHANGED`, on which the race beat is armed and the Race window, the HUD, the countdown and
  auto-arm take the running state, and `RACE_STARTED`). The import string is the likeliest
  single cost, but no capture has measured it, and caching it across pulls would risk storing a stale
  loadout, so it is not changed blind. **What isolates it next capture:** `fightStart` and `firstHit`
  bracket the two edges' receivers inside `fight`, and `loadout` brackets the snapshot inside
  `fightStart`; whichever carries the 5 ms as its worst call names the edge, and `loadout`'s worst
  says whether it is the import string.
- **`raceClock`, worst 3.11 ms** (mean 1.52 ms). Its `hud` share's worst is 2.57 ms (mean 1.09). Found
  in the beat's redraw, and fixed: the chart's cooldowns were picked out of the fight's casts and sorted
  on every beat, ten times a second, though the casts are read only once a second; they are now picked
  once per cast read (or look change) and kept on the view. The redraw also laid every chart column
  again on every beat (fixed by PF-CT-01). Still a spike by design, and now measured on its own: the
  once-a-second cast read (`Casts.Live`, the fight's whole cast list built again), which `hudCasts`
  brackets. The other spikes a beat can carry are first-time builds: a spell row's frame the first
  time a fight draws that many rows (pooled after), and a new chart column every 2 s step (one frame,
  once per column). `hudRender` against `hud` says whether the worst beat was the read or the redraw.

## Taking a capture

`/ct perf help` prints the library's grammar. The usual run: `/ct perf start`, fight the pull you
want measured, `/ct perf finish`, then copy the report and the JSON dump from the console. The
in-game captures and their write-ups live in [`perf-analysis/README.md`](perf-analysis/README.md).

## Stored size

A fight's saved Combat Sequence (the record's `log`, CT_SCHEMA 6) is the one part of a record whose
size grows with the fight. Measured with `Retention.SizeOf` (the client's SavedVariables layout) on
2026-11-26 (CSEQ-3): a sequence at the default cap of 400 lines, a busy fight's mix of casts, an
interrupted cast with its mark, and auras on you and the target, takes 37,062 bytes, about 93 bytes a
line. No line carries an amount or a school now; the figure was 38.4 KB at CL-REV, when a quarter of
the lines were hits with an amount, a school and a mark. `tests/test_combat_log.lua` holds it under
39,500 bytes. A fight shorter than the cap takes less in
proportion (an in-game figure for a typical pull is still owed), and the lines kept per fight (100 to
1000) and the categories saved are the player's to lower.

**The total is bounded by `sequence.store.fights`** (100 by default, 0 to 500; modules/Retention.lua). Age
(`history.days`) and the cap (`history.maxFights`, 500) alone did not bound it: a best-holding fight
is kept for ever with its sequence (and since 2026-12-30 beside the cap, not in it), so 500 fights would have been about 19 MB of SavedVariables,
a real cost at load, logout and `/reload`. Each purge run (login, daily, `/ct purge`) now strips the
saved sequence from every stored fight but the newest 100 carrying one, so the worst case at the
defaults is 100 sequences at the cap, about 3.7 MB, plus the fights a session stores before the next
run (each up to about 37 KB). A player who wants every sequence back sets it to 0. The History tab's
size (`Retention.EstimateBytes`) counts the saved sequences.

## Offline

`tests/perf.lua` (performance-§9) is outside the green gate: `lua tests/perf.lua`, and the vendored
runner's `perf` suite. It drives the Combat Sequence's handlers inside an open fight, as the client
calls them: an aura gained and lost on the target (`logAura`), a `UNIT_AURA` on the player with no
update info whose aura list alternates between holding one buff and not, so each pair of events is one
diff gain and one diff fade (`logAuraDiff`, CSEQ-1; one note per event, so a silent walk cannot pass), a
cast from the lanes' listener (`logCast`) and a busy fight's beat (`busyFight`: two casts, a buff on you
gained and lost, a debuff on the target gained and lost), the first two with capture off and on, then the drawer's repaint after a busy beat (`logPaint`) and with nothing new (`logPaintIdle`),
and the drawer's place at a HUD beat that moved nothing (`logPlaceIdle`: `HudLog.Place`, which the HUD's
render calls on every live beat, compares its last place field by field and allocates nothing; CL-REV,
0.2 bytes per iteration, under an 8-byte ceiling).
Every capture scenario measured 0 bytes per iteration once the ring is full (2026-11-25, Lua 5.1.5),
and its ceilings sit just above that; `logPaint` measured 9,520 bytes per iteration, all of it the kit's
widget mock, under a 10,240 ceiling (re-run 2026-11-25 after CL-11c2's sizes: unchanged). At CSEQ-1
(2026-11-25), on both kit profiles: `logHit` went with `UNIT_COMBAT`; `logAura` and `logAuraDiff` 0.2
bytes off and on, `busyFight` 0.2, `logPaint` 5,376 (from 6,992), `logPaintIdle` 0, `logPlaceIdle` 0.2;
no ceiling was raised. The recorded runs live in
[`automated-tests/README.md`](automated-tests/README.md)'s bundles.

## Frame budgets

The owner's budgets (performance-§13, 2026-12-19): a window's first open 50 ms, any transition or
repaint 16 ms, any other frame the addon causes after the first open 16 ms, a step of stepped work 5 ms.
`tests/perf.lua` checks them first, before the capture scenarios, through the kit's
`tests/_kit/perf_budget.lua`: one `budget:` line a check, the largest iteration's wall clock against the
budget times the kit's machine factor (2), and the deterministic figures strictly against the
`BUDGET_CEIL` row of each check (measured plus about 2%): bytes, client API calls, frames created, and
per check Results rows bound, AceGUI widgets acquired or report lines written. A breach fails the run.

The Results scenarios run over 500 sample fights (the `history.maxFights` default), and the audit's rows
again over 1000 (the settings maximum, the `...1000` checks): `MockFights.Dataset()`'s invented fights cloned with fresh ids, the clock
pinned so every run draws the same dates. The Results window and its followers run on the kit's paint
recorder (`tests/_kit/mock_paint.lua`), so each font string and texture is a region of its own as in
the client; the HUD, its drawer and the capture scenes stay on the base mock their figures were pinned on.

| Check | Kind | What it measures |
|---|---|---|
| `resultsOpen`, `resultsReopen`, `resultsReopen1000` | open, transition | the Results window's first open, then a re-open with nothing moved |
| `resultsTabInsights`, `resultsTabBack`, `resultsTabInsights1000` | transition | the switch to the Insights tab and back to Fights |
| `insightsFilter`, `insightsFilter1000` | repaint | an Insights filter change (the date range): the click's own frame |
| `insightsPass`, `insightsPass1000` | step | the largest step of the pass that change starts, every fight passing |
| `insightsLanding`, `insightsLanding1000` | repaint | the frame the new figures land and are laid out in |
| `resultsFilter`, `resultsFilter1000` | repaint | a Fights filter change (the date range) |
| `resultsGroup`, `resultsGroup1000` | repaint | a Group by change |
| `resultsSort`, `resultsSort1000` | repaint | a sort header click (date and DPS in turn) |
| `resultsScroll`, `resultsScroll1000` | transition | three rows of scroll, 500 and 1000 fights |
| `resultsSelect`, `resultsSelect1000`, `resultsShowFight`, `resultsShowFight1000`, `resultsViewArrow` | transition | a fight select, `ShowFight` and the title bar's view arrow (each draws a detail) |
| `timelineReopen` | transition | the Timeline re-opened on the same pair |
| `historyTabHistory` | transition | the History page's History tab (the store's size, a cold count each time) |
| `storeBytesCount` | step | the largest step of the stepped count of a cold 500-fight store |
| `reportDiag`, `reportDiagCold` | frame | `/ct diagnostics`, with the size counted and cold |
| `timelineZoom` | transition | a zoom step in the Timeline, the largest of the steps up to 8x and back |
| `testModeStart`, `testRaceSwitch`, `simStart` | transition | a test mode start, a held race's state word (Retail) and a sim start |
| `testModeStop`, `simStop` | transition | test mode and a sim turned off: the sample let go, the windows they opened hidden |
| `resultsFold`, `resultsUnfold` | transition | the window folded to its title band and back |
| `hudFold`, `hudUnfold`, `logWindowFold`, `logWindowUnfold`, `raceWindowFold`, `raceWindowUnfold` | transition | the same for the DPS HUD, the Combat Sequence window and the detached Race window (Retail) |
| `timelineOpen` | open | the ability timeline's first open on a fight |
| `compareOpen`, `compareReopen` | open, transition | the compare's first open, then a re-open |
| `gearOpen`, `gearReopen` | open, transition | the gear view's first open, then a re-open |
| `hudShow` | open | the DPS HUD shown |
| `logWindowOpen`, `logWindowRefresh` | open, repaint | the Combat Sequence detached into its window, then a refresh |
| `raceWindowOpen`, `raceWindowRefresh` | open, repaint | the Race window (Retail) |
| `<page>PageFirstDraw` | open | the General, Lanes, History and Race mode (Retail) pages' first draw |
| `<page>Tab<tab>` | transition | each host-built tab: General Appearance and Keybindings, Lanes Ignored spells, History Usage, Training dummies and New-best toast, Race mode Scoring rules |
| `lanesBannerSwitch` | transition | the Lanes page's lane picker |
| `reportIgnoreList`, `reportDummyShow`, `reportRaceIgnore` | frame | `/ct ignore list`, `/ct dummy show`, `/ct race ignore show` (Retail) |

**Ceilings moved at the icon crop (IR-R-CombatTrail, 2026-12-22).** Every icon crop now goes through
LibKa0s Core's `CropIcon`, which asks `issecretvalue` of its inset once a crop (five times for a class
piece's coords). On Retail (WoW Forever has no `issecretvalue`) that moved four checks' API calls, the
same figure in three runs each: `testModeStart` 2,133 to 2,175, `testRaceSwitch` 2,421 to 2,463 (its
bytes to 1,462,709 at most), `timelineOpen` 3,411 to 4,811 (one a cast mark) and `logWindowOpen`'s
larger outcome to 231. Their `BUDGET_CEIL` rows moved with it (`tests/perf.lua` says why beside them).
No wall-clock figure moved; `insightsFilter`'s occasional run over 32 ms showed on the commit before this
change as well, and ended with the stepped pass (CT-25, below).

### The 2026-12-19 perf run (PL-R-CombatTrail)

The rows the collection's 2026-12-19 perf audit (Ka0sAddonsCommonTasks,
`docs/2026-12-19-PERF_LOADS_WINDOWS/01_AUDIT.md`, CombatTrail section 5) measured over budget each
joined `tests/perf.lua` with the commit that fixed it (the kit has no expected-OVER mark). The commit
tags F1 to F10 follow that list's item numbers. Figures are the largest iteration's wall clock, Lua 5.1.5,
both kit profiles, several runs ("before" is the same check without the fix, or the audit's figure).

| Item | Fix | Check | Before | After |
|---|---|---|---|---|
| F1 | each record's size counted once; a cold store in 5 ms steps | `historyTabHistory` | 720 ms | 3.7 to 5.2 ms |
| | | `reportDiag`, `reportDiagCold` | 160 ms, 155 ms | 2.5 to 7.0 ms |
| | | `storeBytesCount` | 159.5 ms in one frame | largest step 4 to 5.7 ms |
| F2 | the sample history built once a session, copied per use | `simStart` | 114 ms, 21.9 MB | 2.5 to 17 ms, 0.63 to 0.84 MB |
| F3 | one-pass faceted options, kept with the filtered list | `resultsFilter` | 56 ms | 35 ms (then F4, F5) |
| F4 | each fight's group key kept per grouping | `resultsGroup`, `resultsSort` | 21 ms; 14.7 to 16.9 ms, 498 KB | 4.4 to 6.3 ms; 3.4 to 5.5 ms, 137 KB |
| F5 | the sorted list and each group's measure kept | `resultsFilter`, `resultsSort1000` | 11 to 15 ms; 17.9 ms | 9 to 16.6 ms; 4.6 to 7.5 ms |
| F6 | the shell's paint key; a saved fight redraws a frame later | `resultsReopen` | 31 to 33 ms (audit) | 2.5 to 7.0 ms |
| F7 | the Insights stats and layout kept; hidden tabs never redraw | `resultsTabInsights` | 35.9 ms, 2.3 MB | 0.3 to 2.1 ms |
| | | `insightsFilter` | 34.5 ms | 16.2 to 28.8 ms (then CT-25, below) |
| | | `testModeStart`, `testRaceSwitch` | 119.9 ms; 131.8 ms | 13.4 to 23.1 ms; 19.6 to 27.8 ms |
| F8 | the Timeline's build kept per pair | `timelineReopen` | 24.2 ms, 2.2 MB | 1.5 to 7.6 ms, 98 to 139 KB |
| F9 | the compare's boards and the Delta's board index kept | `resultsSelect`, `resultsShowFight`, `resultsViewArrow` | 7.3 to 11.6; 10.1 to 20.8; 10.6 to 13.1 ms | 3.5 to 6.8; 5.8 to 14.7; 4.1 to 10.9 ms |
| F10 | open timers ([TIMING] lines); the rows at 1000 fights | `...1000` checks | (new) | reopen 3.6 to 4.8, filter 17.2 to 24.9, group 4.0 to 6.8, select 3.5 to 5.6, ShowFight 6.0 to 10.7 ms |

The Combat Sequence and Race windows read the fight being fought, never the store, so their opens
(`logWindowOpen`, `raceWindowOpen`) are one figure at any history size. The login purge
(`Retention.Sync`, at `PLAYER_LOGIN` and each stand-up, waiting out combat and an open fight) measured
1.5 to 2.4 ms over 500 and 1000 stored fights with nothing to remove, and 6.4 to 14.4 ms on a first run
that removed 300 to 800 aged fights.

At the 90-day retention (2026-12-30) the whole 500-fight sample history survives that purge, where 7 days kept 194 of
it, so `storeBytesCount`, `reportDiag` and `reportDiagCold` now measure all 500 and their ceilings moved: 245,336 bytes;
403,806 bytes and 1,657 calls; 152,508 bytes and 643 calls. Their times did not leave the budget.

At the longer sample history (2026-12-31, test-sim TS-1: eleven fights reaching back 84 days) four byte
ceilings and two call ceilings moved, Retail being the larger profile: `testModeStart` 1,019,351 bytes and
2,227 calls, `testRaceSwitch` 1,518,565 and 2,515, `simStart` 655,886 bytes, `storeBytesCount` 254,631
bytes. No time budget moved.

**In game.** Every own window's open (Results, Timeline, Compare, Gear, the Combat Sequence and Race
windows) and the heavy transitions (show fight, select, tab, view arrow, a Fights filter or Group by
change, a sort, an Insights filter change and its figures landing, a test mode start) run under the library's open timer:
with `/ct debug` on, each writes a `[TIMING]` line with its ms, its heap delta and a mark when it ran
past its budget, and `/ct diagnostics` lists each label's counts in its `timing` section. These lines
settle the offline figures; record them in the smoke rows SM-CT-PL1 to SM-CT-PL12.

### How the budgets are held

The owner's budgets (an open 50 ms, a transition or any later frame 16 ms, a step 5 ms) are held by
keeping what the Results window and its followers worked out until what it was worked out from moves
(PL-R-CombatTrail F1 to F10; the figures are in the table above):

- **The change sequence.** `ResultsSource.Seq()` moves on `FIGHT_SAVED`, `FIGHTS_CHANGED`,
  `SETTINGS_CHANGED`, a source swap and a look change (`Style.OnLooks`). Every cache below keys on it,
  so none can outlive the fights it read.
- **The Fights tab.** The faceted options and the filtered list come from one pass
  (`Fights.Facets`) and are kept under `Fights.CacheKey` (the sequence, the filters, the clock to the
  minute, the current character); each fight's group key is kept per grouping; the sorted list and
  each group's measure are kept between redraws, so a sort click only sorts.
- **The shell.** A paint key (`render` compares it; `Results.MarkPainted` takes a select as painted):
  a re-open or a tab back with nothing moved repaints nothing. A hidden tab applies a view without
  redrawing (it redraws on its next show), and a fight saved while the window shows redraws one frame
  later (`NS.NextFrame`), out of `PLAYER_REGEN_ENABLED`'s frame.
- **The Insights tab.** Its stats under `View:statsKey`, its layout under that key, the board tab and
  the size; the Overall board tab reuses the tab's stats. From `Insights.STEP_FROM` (100) fights on, the
  figures are worked out by LibKa0s-Stepper-1.0 a few milliseconds a frame, in combat too (a player asked
  for them): `InsightsData.Stepped` runs the same options and stats passes as a coroutine whose loops
  yield when the step's time is spent, so one pass and many steps answer the same figures. The controls
  show the pick at once, the last figures stay, dimmed, under the library's loading sign, and the new ones
  are laid out once, in a frame of their own. A picked board tab's own stats go the same way. A new
  view, a moved source, the tab hidden and the stand-down cancel the pass (CT-25).
- **The detail and its followers.** The compare's default other fight reads the best and runner-up
  boards kept per sequence; the Delta box reads a per-sequence board index; the Timeline keeps its build
  per (fight, compare target, pet toggle, sequence) and lays nothing out when nothing it drew moved.
- **The store's size** (`Retention.StoreBytes`): each record counted once (a weak cache, forgotten on
  `FIGHTS_CHANGED`); a cold store is counted by LibKa0s-Stepper-1.0 in 5 ms steps, the History tab and
  `/ct diagnostics` saying "counting" meanwhile. The sample history (`MockFights.Dataset`) is built
  once a session and copied per use.
- **[TIMING] lines.** Every own window's open and each heavy transition runs under the library's open
  timer (`NS.TimedFn`, `NS.OpenTimer`): `/ct debug` prints a line for each, and `/ct diagnostics` lists
  each label's counts in its `timing` section.

**The heatmap (CT-169, 2026-12-28).** When You Fight adds 168 cells to every Insights layout:
`insightsFilter` goes from 2,688 to 3,126 API calls and from 1,273,759 to 1,339,404 bytes on Retail, and
from 2,141 to 2,579 calls on WoW Forever, with no new frame. Its byte and call ceilings moved with it, from
1,286,400 and 2,729 to 1,366,200 and 3,189 (the Retail figures plus 2%); the 32 ms ceiling did not. The stepped pass below
replaced those figures. The stats pass reads the
calendar once per quarter hour the history touches, for the day and the hour together.

**The stepped Insights pass (CT-25, 2026-12-31).** An Insights filter change worked its figures out in the
click's frame: 26.6 to 56.7 ms offline at 1000 fights (41 to 84 ms on a loaded machine) and 16.2 to 28.8 ms
at 500, against a 16 ms budget. In steps, three runs on each kit profile on a loaded machine:

| Part | 500 fights | 1000 fights |
|---|---|---|
| The click's frame | 0.8 to 1.7 ms | 2.9 to 9.8 ms |
| The largest step (5 ms budget) | 3.0 to 3.5 ms | 3.0 to 4.6 ms |
| Steps, one a frame | 18 to 21 | 39 to 43 |
| The landing's frame | 9.4 to 15.7 ms | 16.5 to 20.2 ms |

The limits are the budgets times the kit's machine factor (2). The byte and call ceilings fell with it
(`insightsFilter` from 1,366,200 to 17,900 bytes and from 3,189 to 31 calls); the pass and the landing
carry their own rows in `BUDGET_CEIL`. The landing at 1000 fights is the layout
alone, the same work at any filter; the [TIMING] line *Insights figures* gives its real figure.

### Open items

- **The Timeline lays out every icon of the zoomed span**, not only the visible part (the audit's
  F8 VIRT half). The first open stays inside its 50 ms open budget offline (20.9 to 46.6 ms, 19.6 MB with
  the mock's frames) and a re-open on the same pair lays nothing out (F8), so it was left; a long fight at
  high zoom is the case to watch (SM-CT-PL8).
- **Wall-clock spikes.** `testModeStart`, `testRaceSwitch` and `storeBytesCount` each went over their
  wall-clock limit once in about a dozen runs on a loaded machine (47, 39 and 14 ms against 32, 32 and
  10), with their deterministic figures unchanged; a slow machine may run the suite with
  `KA0S_PERF_FACTOR=3`.
