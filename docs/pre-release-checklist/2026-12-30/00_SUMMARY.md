# CombatTrail: release checklist, 2026-12-30

Moment: `check`, run by `/dev-copilot:wow-pre-release`. Standard v2.153.1. HEAD 978379a on `feat/2026-12-30-pre-release`. Last tag 2.2.0-release (2026-12-26), 27 commits since (39 with merges).

The folder carries the day the run started. The gate finished and these files were written shortly after midnight, on 2026-12-31.

Verdict: blocked

- B7, B8: a load on each client and 11 smoke checks, the owner's to run.
- B4, B15: no test battery or test and sim re-look for 2.3.0. The chain stopped at the seeds step before reaching them.
- B13: one stale count and 6 dead exports.
- B18: no debug coverage bundle yet, so not evaluated.
- 96 questions that change files are open: 8 `CT-*`, 29 `SETTINGS:*` and 59 `SEED:retail:*` (`02_OWED.md`).

Proposed version: 2.3.0 (minor), the owner confirms it.

Next: releasing-§4 step 1, `/dev-copilot:wow-pre-release CombatTrail`, once dev-copilot's `scripts/foreverdb.py` can read ForeverDB v2026.12.30.371 (it stops at an `if` statement in `ForeverDB_API.lua`).

Blockers: 8 passed / 5 blocking / 2 owed / 2 n/a / 1 not evaluated. Warnings raised: 5 (W1, W2, W3, W5, W6); W7 not evaluated.
