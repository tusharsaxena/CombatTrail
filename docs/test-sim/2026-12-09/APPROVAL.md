# Test and sim mode re-look 2026-12-09 — Approval (Ka0s Combat Trail)

**Decision: approved, with the open decisions answered below.** Given by the polish run's lead on the
owner's behalf (`/dev-copilot:wow-test-sim-mode-data`, Phase 2b: "a run lead acting on the owner's
recorded go-ahead counts"), 2026-12-09, against `03_FIX_LIST.md` as committed in `485fe60`.

## The open decisions

| # | Decision | Answer | Why |
|---|---|---|---|
| D1 | TS-3: conform to the sim refusals, or ratify a deviation | **Conform** | The refusals are a MUST in preview-mode and in the Sim document's H5. A deviation row would rest on "the sim reads no world", which is true today and is not what the rule is about: the rule keeps a sim from playing over a group's or an instance's real state. Conforming costs two Compat reads and three lines. |
| D2 | TS-8: take the talents part now, or defer it | **Take it** | It closes a player-visible gap in both clients, and the read path is a mirror of `Loadouts.GearOf`, which already exists. |
| D3 | TS-9: the idle state word's spelling | **`idle`** | It is the Race window's own name for the body (`RaceWindow_States`). |
| D4 | TS-15: refresh Retail's season gear now, or at the release re-look | **Defer to the release re-look, and add SM-CT-M16 now** | Every ID resolves, so nothing draws *Unknown*. The item-level range of the current season cannot be checked offline, so the release re-look owns the refresh and the smoke row reads the gear view in game until then. |
| D5 | Which P3 rows to take now | **TS-11, TS-12, TS-13, TS-14, TS-16, TS-17 and TS-18. Defer TS-10** | TS-10 adds two scenarios and a smoke row for a rare state (a canceled race, a restart), and TIME_UP may not be reachable by a sample at all. The rest are cases, one data row, one smoke row and doc lines. |

## Rows taken

TS-1 to TS-9, TS-11 to TS-14, TS-16 to TS-18, plus the smoke row TS-15 owes (SM-CT-M16).

## Rows left for later

| Row | Why |
|---|---|
| TS-10 | D5: cost against a rare state. Carried forward to the next re-look as Deferred. |
| TS-15 | D4: the release re-look refreshes the season gear; SM-CT-M16 holds the check meanwhile. |

## Side findings and gaps

- SF-1 (the TOC's Retail interface) goes to the polish run's side-findings file, owned by
  `/dev-copilot:wow-bump-interface`. No GitHub write in this run.
- SF-2 and SF-3 are corrected with TS-6, TS-1 and TS-2.
- G-1 (a marker on transient displays) is already in the polish run's gaps file. C5 and B3 stay open
  until P4 rules on it.
