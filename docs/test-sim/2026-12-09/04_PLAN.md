# Test and sim mode re-look 2026-12-09 — 04 Plan (Ka0s Combat Trail)

Phase 2b of `/dev-copilot:wow-test-sim-mode-data`, run from `03_FIX_LIST.md` (committed in `485fe60`)
as `APPROVAL.md` answers it. `01_INVENTORY.md`, `02_COVERAGE.md`, `03_FIX_LIST.md` and `APPROVAL.md`
are frozen from approval on; only the ledger below moves.

**Branch.** The run lead's fence keeps this work on `feat/2026-12-09-addon-polish`, which was already
checked out, instead of the command's own `feat/<date>-test-sim`. No branch was created.

**Gate.** Before every commit: `~/.claude/dev-copilot/bin/ka0s-bounded luacheck .` at 0/0, and
`~/.claude/dev-copilot/bin/ka0s-bounded lua tests/run.lua` green under both kit profiles (the second
with `KA0S_KIT_CLIENT=forever`), every file under the 1500-line cap, `docs/test-cases.md` and the
README badge regenerated when the count moves, and CRLF kept (`git check-attr eol` answers `crlf`
for every tracked text file here).

## The baseline was red, and why

01 recorded a green baseline, but the commit that froze this bundle (`485fe60`) turned the gate red
under both profiles: `tests/test_sample_names.lua` scans every tracked text file outside its skipped
trees, and 01 to 03 quote the library's sample names as evidence. The frozen bundles under `docs/`
are history, which the gate's own header says it skips, so `docs/test-sim/` (and
`docs/settings-rework/`, the other repo-own frozen store the Documentation map registers) joins the
skipped list. That is the first commit, before any fix, so each fix's commit shows only what it
changed.

## The owner's answers (APPROVAL.md, given by the run lead on the owner's behalf)

| # | Answer |
|---|---|
| D1 | Conform: the sim refuses in test mode, in an instance and in a group; test mode refuses during a sim session |
| D2 | Take TS-8 now |
| D3 | `idle` |
| D4 | Defer TS-15 to the release re-look; add SM-CT-M16 now |
| D5 | Take TS-11, TS-12, TS-13, TS-14, TS-16, TS-17 and TS-18; defer TS-10 |

## Claude's calls

- **TS-1, which lanes wear a strip.** A lane whose host resolves to the other lane (`reason == "dock"`)
  wears none; a free lane and a lane on its unit frame each wear their own, docked by the library on
  the lane's top edge (`dock = "hud"`). When the other lane is docked onto this one, it is the strip's
  `clear` frame, so a lane docked above is never covered. `NS.MakeTestStrip` and `NS.MakeSimStrip`
  learn the `hud` dock beside the `title` one.
- **TS-3, the refusals' order.** The sim's refusal reads test mode first, then the instance, then the
  group, after `Preview.Refusal`'s combat, fight and race lines. The instance and group reads are two
  new `NS.Compat` members, `InInstance` and `InGroup`, declared before `core/SimSetup.lua` so the seam
  covers them.
- **TS-6, the Forever boards.** Molten Core (map 409, 40 Player): Lucifron (encounter 663, creature
  12118), Magmadar (664, 11982) and Ragnaros (672, 11502), the last the sim's `first` board with no
  history row. Stratholme (map 329, 5 Player): Baron Rivendare (484, 10440). Winterspring: Winterfall
  Ursa (7438). Maps and encounters checked in `wowf` 1.60.1.71346's `Map` and `DungeonEncounter`;
  creatures in ForeverDB v2026.11.27.57's `npc` table (the `wowf` `Creature` table holds 189 rows and
  none of them). The board keys stay the same, so every case and scenario that names one is
  unchanged.
- **TS-7, the debuff on the player.** Recently Bandaged (11196) on both clients, checked in each
  client's `SpellName` (`wow` 12.1.7.71368, `wowf` 1.60.1.71346): a rotation row of its own kind
  (`onPlayer`), which plays no cast, no damage and no lane icon, only its gain and loss lines. The death
  is a DIES line at `race-died`'s end, fed through the sample seam; the optional history death is not
  taken, because a sample history fight that ends in a death would draw beside the pace of a best
  that did not.
- **TS-8, the talents.** WoW Forever's line already drew in test mode: it reads the points per tree
  from `who.trees`, which the samples carry, so the matrix's Forever cell was a `K` that is in fact
  a `T`, and only Retail needed data. Retail's sample carries `{ specID, name, heroName }` inline (a
  made-up *Single target* loadout on the Dark Ranger tree, whose Black Arrow is in the rotation) and
  no import string: a made-up string could not open a real tree, so *View Talents* stays grayed on a
  sample. `Loadouts.TalentsOf` mirrors `GearOf`.
- **TS-9.** `RaceSample.Hold` takes `idle` as a held state on the sample's dummy board. Arm Race is
  grayed on it with its own line (*This is a sample race: turn test mode off to race.*), since an arm
  from a sample would arm a real race.
- **TS-14.** If the seed gives no interrupted cast inside test mode's held 15 s window, one cast of
  the held fight's plan is marked interrupted by rule, not by chance. As run: the seed gave none on
  Retail's held window nor on Forever's `newbest`, so `MockFights.Plan` takes a `cut` window and
  marks the first damaging player cast inside it, after the seeded roll so nothing else shifts.
- **TS-17.** The 200-character note goes on the newest dummy fight, which the Results list opens on.
  As run: on the newest open-world fight instead, because WoW Forever has no dummy board and the row
  is for both clients.

## Rows left for later

| Row | Why |
|---|---|
| TS-10 | D5: two scenarios and a smoke row for a rare state; TIME_UP may not be reachable by a sample. Deferred to the next re-look. |
| TS-15 | D4: deferred to the release re-look, with SM-CT-M16 holding the in-game check. |

## Ledger

| Row | What | Status | Commit |
|---|---|---|---|
| — | Approval, this plan, and the sample-name gate skips the frozen re-look stores | done | bd3302c |
| TS-1 | The lanes' test and sim strips | done | 6af0e9a |
| TS-2 | The detached Combat Sequence window's strips | done | e01e4f1 |
| TS-3 | The sim's refusals; test mode refuses during a sim | done | b3f7205 |
| TS-4 | The Forever sample identity, First Surname | done | f821121 |
| TS-5 | `seam:Unwrapped()` is empty after load | done | 4c982dd |
| TS-6 | The Forever boards are Forever content | done | 40070cc |
| TS-7 | A debuff on the player; race-died ends with a death | done | 2a20b4f |
| TS-8 | The sample fight's talents draw inline | done | 0dd2597 |
| TS-9 | `/ct test race idle` | done | 2a8895d |
| TS-11 | Byte-identical saved tables; the sample view refusals | done | b6de073 |
| TS-12 | The stand-down stops the session as `standDown` | done | 6c7e3df |
| TS-13 | `/ct purge` refuses during a sim session | done | 280b6a2 |
| TS-14 | The held window shows an interrupted cast | done | f92654b |
| TS-15 | SM-CT-M16 only (the refresh is deferred) | deferred; smoke row SM-CT-M16 added | 40fa989 |
| TS-16 | The Forever gear names' smoke row | done | 40fa989 |
| TS-17 | A note at the 200-character limit | done | 2453633 |
| TS-18 | What the sim does not play, and why | done | f4f1e61 |
| G-1 | C5 and B3, a marker on the call-out and on a sample's toast. Closed by the polish run's GAPS G-16 (preview-mode v2.129.0: a toast or call-out carries the mode's tag in its own text; Callout minor 8's `opts.tag`), adopted at the LibKa0s v1.130.0 re-vendor (B-3, B-4) | done | 63fb791, 3a140a7 |
| G-48 | The late row on the simulator's refusal under the unlock-is-preview exception (preview-mode v2.129.0). Nothing owed: Combat Trail has an explicit test mode (`general.testMode`), so the exception does not apply, and the sim keeps refusing while test mode is on (TS-3) | nothing owed | — |
| G-22, G-23 | Kit 73: `Kit.expose` carries the secret simulator, so the runner's hand-threaded members went (B-5); the prose gate skips `docs/test-sim/` and `docs/settings-rework/`, which the Documentation map already names (`docs/ARCHITECTURE.md:328`) | done | 19e4ba0, 3050751 |
