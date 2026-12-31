# Test and sim mode re-look 2026-12-31, third run: 03 Fix list (Ka0s Combat Trail)

No open P1.

| ID | Priority | Gap | Fix | Test | Smoke | Clients |
|---|---|---|---|---|---|---|
| TS-1 | P3 | IN-c: nothing checks that test mode and the player's fights never land each other's Insights figures when one replaces the other during a stepped pass | Suite case and smoke row; no addon code | `tests/test_insights.lua`, "insights in steps: test mode over a pass under way lands the samples alone, and its end the player's own" | SM-CT-M31 | Both |

## Deferred carry-overs

The owner answered both on 2026-12-31 with "leave", and their evidence has not changed, so neither is asked again.

- **2026-12-09 TS-10 (P3, Retail), `SIM:2026-12-09:TS-10`.** No scenario for a canceled race, a race that runs
  out of time or a restarted race. `docs/slash-dispatch.md` says why.
- **2026-12-26 TS-1, the rest of it (P3, Retail), `SIM:2026-12-26:TS-1`.** The sample hunter's stats block is
  on last season's scale. No client table gives a true figure.

## Side findings

- **The sample's Insights figures outlive test mode for a moment.** Turn test mode or the sim off with more than
  100 stored fights and Insights open, and the TEST strip goes at once. The sample's figures and the footer's
  sample count stay until the player's own are ready: dimmed, under *Loading...*, for about 20 frames at 500
  fights and 40 at 1000 (the step counts in `docs/performance.md`). The same happens on the next look at Insights
  if the samples were the last thing it drew. Nothing is saved from them and the right figures always follow. It is
  a small render defect: `Results.OnSourceChanged` could drop the kept figures at the swap, so the tab waits under
  the sign alone, as its first show does. Reported, not fixed here.
- The one about the DPS HUD in `docs/debug-coverage/2026-12-31-2/03_FIX_LIST.md` still stands.

## Upstream items

None.
