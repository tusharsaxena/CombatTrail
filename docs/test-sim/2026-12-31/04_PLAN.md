# Test and sim mode re-look 2026-12-31 — 04 Plan and ledger (Ka0s Combat Trail)

Phase 2 of `/dev-copilot:wow-test-sim-mode-data release`. Files 01 to 03 are frozen; only the ledger moves.

## Approval

`release` mode, inside the pre-release run: every row that closes in test data, a state word, a locale line,
suites, smoke rows and docs is taken without asking. Branch `feat/2026-12-30-pre-release`.

## Claude's calls

- **The word `merged`** names what the HUD shows, on both clients, and is held through the same route as
  `notree`. Bare `/ct test` does not change, since it draws the most a live body can.
- **The older fights** sit on two open boards both clients have, the open world and the battleground, so
  one list serves both. Retail holds 67 sample records now and WoW Forever 32.
- **TS-3 moves the second long cooldown** (Call of the Wild, Rapid Fire) and leaves Bestial Wrath in the
  opener, so the damage chart still has a mark at its start.
- **TS-5's creature IDs.** The client's tables name no raid or dungeon boss, so those targets carry no
  creature ID rather than one that cannot be checked. The board's key uses the encounter's ID.
- **Perf ceilings.** Eleven more sample fights cost bytes and calls at each start, so `tests/perf.lua`
  re-pins `testModeStart`, `testRaceSwitch`, `simStart` and `storeBytesCount` at 2 percent over the new
  figure, three runs each. No time budget moved. `docs/performance.md` has the figures.

## Test first

The five changed or new cases were run over `bfa402d`'s code in a scratch copy: five red on Retail and three
on WoW Forever (TS-4 and TS-5 are Retail's), each on the assertion its comment names. Green with the fixes.

## Gate

Retail 2142 passed and WoW Forever 2132 passed, 0 failed and 1 skipped on each, at `--jobs 4` and at
`--jobs 1`; luacheck 0/0 in 238 files; the seed tools' 37 tests pass; `tests/perf.lua` within its budgets
on both clients.

## Smoke rows

- **New, Results blank:** SM-CT-M27, SM-CT-M28 and SM-CT-M29 (Both), SM-CT-M30 (Retail).
- **Cleared:** SM-CT-M23 (Retail), whose expectation now names *Combat Trail · Race*.

## Ledger

| ID | Status | Commit |
|---|---|---|
| TS-1 to TS-6 | done | the commit that adds this file |
| 2026-12-09 TS-10 | deferred, question `SIM:2026-12-09:TS-10` | none |
| 2026-12-26 TS-1, the stats block | deferred, question `SIM:2026-12-26:TS-1` | none |
