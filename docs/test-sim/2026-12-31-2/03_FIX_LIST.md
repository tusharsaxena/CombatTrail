# Test and sim mode re-look 2026-12-31, second run: 03 Fix list (Ka0s Combat Trail)

Nothing to fix.

No open P1. No commit since `docs/test-sim/2026-12-31/` adds or changes anything a display draws.

## Deferred carry-overs

The owner answered both on 2026-12-31 with "leave", and their evidence has not changed, so neither is asked again.

- **2026-12-09 TS-10 (P3, Retail), `SIM:2026-12-09:TS-10`.** No scenario for a canceled race, a race that runs
  out of time or a restarted race. `docs/slash-dispatch.md` says why.
- **2026-12-26 TS-1, the rest of it (P3, Retail), `SIM:2026-12-26:TS-1`.** The sample hunter's stats block is
  on last season's scale. No client table gives a true figure.

## Side findings

None new. `docs/debug-coverage/2026-12-31-2/03_FIX_LIST.md` holds the one about the DPS HUD: closed by the
player before the first hit, it opens again at that hit. The sim cannot show it, since a sample fight opens
the HUD itself.

## Upstream items

None.
