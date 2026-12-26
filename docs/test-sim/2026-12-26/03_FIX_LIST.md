# Test and sim mode re-look 2026-12-26 — 03 Fix list (Ka0s Combat Trail)

Phase 2a of `/dev-copilot:wow-test-sim-mode-data`. These are the gaps from 02, ranked. No addon code
changed in this stage. Phase 2b runs only on the owner's approval of these rows and writes `04_PLAN.md`
beside this file.

**Summary: 3 fixes** (no P1, one P2, two P3), plus one carry-over still deferred. The release's data
paths are faithful: F2's session build and the Results caches draw the samples correctly, and every
scenario plays to its end. What is owed is the season (the Retail sample gear has been last
expansion's since 2026-12-09 and was deferred to exactly this release) and a pin on test mode's swap
of an already-open Results window, which the caches now sit in front of.

| ID | Priority | What | Files | Effort | Clients |
|---|---|---|---|---|---|
| TS-1 | P2 | Retail sample gear, trinket, potion and item levels moved to the 12.1.7 season | `modules/MockFights.lua:60-70`, `:117-118`; `modules/MockRotations.lua:51-52`; `docs/smoke-tests.md` (SM-CT-M16 wording) | M | Retail |
| TS-2 | P3 | Case: test mode on and off over a Results window already open on the live store, both tabs | `tests/test_results_table.lua` (or `tests/test_preview.lua`) | S | Both |
| TS-3 | P3 | Smoke row SM-CT-M26: the swap in place, and a sample edit gone at the next start | `docs/smoke-tests.md` section 8 | S | Both |

## P2 — a player-visible gap

### TS-1 — The Retail sample loadout is The War Within Season 1's

- **Closes:** CU-a, CU-b, CU-d (02); preview-mode, *Kept current at every release*, Currency.
- **Kind:** data.
- **Evidence:** `modules/MockFights.lua:65` (`gear = { [1] = "212000", [5] = "212002", [7] = "212004",
  [13] = "212454", [16] = "212395" }`), `modules/MockRotations.lua:51` (trinket 212454, on-use spell
  443124, Mad Queen's Mandate) and `:52` (potion 212265, spell 431932, Tempered Potion). SM-CT-M16
  already tells the player they are The War Within Season 1's. The boards beside them are Midnight's
  (2026-12-09 TS-6), so a sample fight in The Voidspire wears last expansion's gear. The ids resolve
  (no *Unknown item*), so this is P2, not P1.
- **Fix:** pick, per slot, a 12.1.7 Retail item a Beast Mastery hunter wears (head, chest, legs, a
  trinket with an on-use effect and its spell, a ranged weapon) and the season's main DPS potion and
  its buff spell. Check each item id in wago.tools' Retail `ItemSparse` and each spell in `SpellName`
  at the build the TOC names (clients, validating seed data against the client's own DB2); record the
  build checked in the file's comment beside the 2026-12-09 TS-6 note. Re-set `CHARS.me.ilvl` and
  `CHARS.alt.ilvl` (`:117-118`) and the stats block (`:62-64`) to the season's Heroic-raid range. The
  rotation's trinket row keeps its cadence (120 s); a potion with another cooldown moves `every`/`cd`.
- **Test:** `tests/test_showcase.lua`, "showcase: every Retail sample gear, trinket and potion id is
  the release season's", reading a table of the checked ids (with the build) kept beside the case and
  asserting `MockFights`' gear and `NS.MOCK_ROTATION`'s `item`/`id` equal it. `-- red under:` the old
  212000-series ids. It is a characterization pin of the chosen data, so it is seen red by running it
  before the data edit.
- **Test churn:** no case names the 212000-series ids. `721.4` appears in nine suites' own fixtures
  (`tests/test_compare.lua:38`, `test_gear.lua:36`, `test_results_detail.lua:36`, `:72` and others),
  which build their records by hand and do not read `MockFights`, so they move only if Phase 2 chooses
  to keep them in step; `tests/test_showcase.lua:110`'s sums are level-free.
- **Smoke:** SM-CT-M16's expectation reworded from "note whether they are the current season's" to
  "each is a 12.1.7 item", its Results cleared (its steps change).
- **Effort:** M (the research is most of it; one file of data).

## P3 — depth

### TS-2 — No case swaps an already-open Results window into and out of test mode

- **Closes:** RC-a, RC-b, RC-c in the Suite column (02).
- **Kind:** suite-only.
- **Evidence:** the caches F3 to F9 key on `ResultsSource.Seq()`, and the shell's dirty flag
  (`modules/Results.lua:599-616`) skips a Refresh when the key has not moved. Test mode's swap reaches
  the window through `Source.Use` → `changed(true)` (`modules/Results_Source.lua:42`) →
  `Results.OnSourceChanged` (`modules/Results.lua:1148`) and a quiet `SampleView` (`:1154-1155`). Every
  case that shows the window in test mode opens it from closed (`tests/test_preview.lua:61`); the one
  that starts test mode with it open (`tests/test_results_table.lua:885`) reads the source, not the
  rows. A cache change that keyed on something a swap does not move would leave the player's own fights
  drawn under the TEST strip, with the suite green.
- **Test:** "results: test mode over an open window swaps the list and Insights to the samples in place,
  and back". Save two live fights, open the window on Fights and let it paint; `/ct test` → the drawn
  rows are the sample ids (`drawn(view)` keys), the strip shows; switch to Insights → its count is the
  sample's; back to Fights, `/ct test` off → the drawn rows are the two live fights and the selection is
  the one held before; switch to Insights → the live count. `-- red under:` `changed` not moving `seq`
  on a swap, or `OnSourceChanged` skipping the redraw of the shown tab (the rows stay the live ones).
- **Test churn:** none. `docs/test-cases.md`, `docs/testing.md`'s counts and the README badge move by
  one case per profile.
- **Smoke:** TS-3.
- **Effort:** S.

### TS-3 — No smoke row swaps an open Results window, or checks a sample edit is gone next time

- **Closes:** RC-a to RC-c and SB-c in the Smoke column (02).
- **Kind:** smoke.
- **Row** (section 8, after SM-CT-M25, Results blank):
  **SM-CT-M26, Both.** With a few stored fights, `/ct results` on the Fights tab, then `/ct test`;
  switch to Insights and back; right-click a sample fight and give it a note; `/ct test` off; `/ct test`
  on again. Expected: the list changes to the sample fights in place under the TEST strip, Insights
  shows the sample's cards, test mode off brings back your fights with your selection, and the second
  start shows the sample fight without the note you gave it. No Lua error.
- **Effort:** S.

## Not taken (Claude's call)

- **SB-e as a smoke row** (a Training dummies or late-cast list edit between two test starts changes a
  sample race's flags). The rebuild is pinned (`tests/test_preview.lua:253`) and the flag is pinned
  (`tests/test_sim_race.lua:281`); a smoke row would check two pinned halves.
- **A step for F6** (02, *Event-driven features with no scenario step*): a perf mechanism the player
  cannot see; SM-CT-PL5 covers it live.

## Trade-offs

- **Data over a state word for TS-1.** The loadout is part of every sample fight, so the default data
  moves rather than a new word.
- **One case for the swap (TS-2)** walks both tabs and both directions, so it pins the route without a
  case per cache.
- **Determinism:** TS-1 changes fixed ids; nothing new draws at random.
- **Test churn:** TS-1 may move a Retail DPS figure in a case that pins it; TS-2 and TS-3 move none.

## Side findings (reported, left alone)

- **The baseline's one red row** is the release run's untracked `docs/pre-release-checklist/2026-12-26/`
  not being in the Documentation map (01, 1.7). Not this command's to fix.
- **2026-12-16's README note** (the HUD "fades a few seconds after" a fight, the older auto-hide, beside
  the window fade) is still the owner's call or the next sync-docs.

## Upstream items

None. The session build, the caches and the crop are the addon's or already the library's, and nothing
here is a library defect.

## Deferred carry-overs

- **2026-12-09 TS-10: the call-out's CANCELED and TIME_UP, and a race restart, have no step
  (Retail).** Deferred three times for the same reason (two scenarios and a smoke row for rare states;
  TIME_UP needs a race that never reads); `docs/slash-dispatch.md` records the *why not*. Unchanged
  since. **DEFERRED** unless the owner takes it.
- **2026-12-09 TS-15** is no longer carried: it is TS-1 above.
