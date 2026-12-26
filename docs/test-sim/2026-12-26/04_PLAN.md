# Test and sim mode re-look 2026-12-26 — 04 Plan and ledger (Ka0s Combat Trail)

Phase 2b of `/dev-copilot:wow-test-sim-mode-data`. Files 01 to 03 are frozen from approval on; only the
ledger below moves.

## Approval

The owner asked for every roster addon's test and sim data to be regenerated and said "use your best
judgement for this, dont wait for my approval". The run lead recorded the rulings in
Ka0sAddonsCommonTasks `docs/2026-12-26-RELEASE/TEST_SIM_RULINGS.md`: for Combat Trail, TS-1 (the 12.1.7
season gear), TS-2 and TS-3 taken, nothing else. Branch: the release run's `feat/2026-12-26-release`.

## Rulings

| ID | Ruling | Note |
|---|---|---|
| TS-1 | Taken, done in part | Gear, trinket, potion and item levels moved to 12.1.7, each id checked in the `wow` DB2 at 12.1.7.71586 (`evidence/retail-12.1.7.71586.md`). The **stats block** (`modules/MockFights.lua`'s Retail `stats`) is **Deferred**: no DB2 table states a Heroic-geared hunter's ratings, and a figure that cannot be checked is not set. |
| TS-2 | Taken, done | One case over both tabs and both directions. |
| TS-3 | Taken, done | SM-CT-M26, Results blank. |
| TS-10 (2026-12-09) | Deferred, carried | Unchanged; `docs/slash-dispatch.md` records why. |

## Claude's calls

- **The trinket.** Ranger-Captain's Iridescent Insignia (249345, agility, Crown of the Cosmos) over Light
  Company Guidon (249344, strength or agility): the agility-only one a hunter wears. Its on-use spell
  1260266 has a 180 s recovery, so the rotation's row moves from 120 s to 180 s.
- **The potion.** Light's Potential (241308, the higher of its two crafting qualities, 14 against 241309's
  13), the season's primary-stat potion (spell 1236616: "increase your primary stat"), on the potion
  category's 300 s. The old Tempered Potion was the top quality too.
- **The gear.** One Mail piece per slot from the raids the sample boards fight in: head Frenzy's Rebuke
  (Vorasius), chest Robes of the Voidbound (Imperator Averzian), legs Eternal Flame Scaleguards
  (Belo'ren), and the bow Ranger-Captain's Lethal Recurve (Crown of the Cosmos).
- **Item levels.** 271.4 and 266.0, inside the Heroic track's 259 to 285 (ItemScalingConfig at the build).
- **The hand-built fixtures** that type `ilvl = 721.4` (nine suites) do not read `MockFights` and are left
  as they are; so are the format examples in `modules/Share.lua` and `modules/Results_Detail.lua`'s
  comments.
- **TS-2's selection.** 03 expected test mode off to bring back the selection held before. The code drops
  it on every swap (`Results.OnSourceChanged`: neither source holds the other's fights), so the case
  asserts no selection after the swap back, and SM-CT-M26 says so. Not a defect: the documented contract.
- **TS-2's red.** Seen red in a scratch copy of the repo (never the working tree) under both mutations its
  comment names: `OnSourceChanged` not rendering, and `changed()` not moving the change sequence on a
  swap. Only the new case catches the second.

## Smoke rows

- **New:** SM-CT-M26 (Both), Results blank.
- **Cleared:** SM-CT-M16 (Retail): its expectation now names the 12.1.7 items and item level 271.4, so its
  2026-12-10 pass no longer holds and it owes a new sign-off.

## Ledger

| ID | Status | Commit |
|---|---|---|
| TS-1 | done (stats block deferred) | the TS3-1 + TS3-2 + TS3-3 commit |
| TS-2 | done | the TS3-1 + TS3-2 + TS3-3 commit |
| TS-3 | done | the TS3-1 + TS3-2 + TS3-3 commit |
