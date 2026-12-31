# CombatTrail: release checklist, 2027-01-01

Moment: `check`, run by `/dev-copilot:wow-pre-release`. Standard v2.154.0. HEAD 87622d9 on `feat/2026-12-30-pre-release`.
Last tag 2.2.0-release (2026-12-26), 86 commits since, merges left out.

Verdict: blocked by B7, B8, B11, B17

- B7, B8: a load on each client and 50 smoke checks, the owner's to run or rule.
- B11: an in-game capture, or the owner's waiver.
- B17: CT-26 is fixed in the code, but its fix was committed as SET-5, so no commit closes it.

No question is open in the attempt file.

Proposed version: 2.3.0 (minor), the owner confirms it.

Next: releasing-§4 step 1 for CT-26, then step 2, the owner's list in `02_OWED.md`; then `/dev-copilot:wow-pre-release CombatTrail` again.

Blockers: 11 passed / 4 blocking / 2 owed / 1 n/a / 0 not evaluated. Warnings raised: 4 (W1, W2, W3, W5).
