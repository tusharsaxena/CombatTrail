# CombatTrail: release checklist, 2027-01-01

Moment: `check`, run by `/dev-copilot:wow-pre-release`. Standard v2.154.0. HEAD 296fb8f on `feat/2026-12-30-pre-release`.
Last tag 2.2.0-release (2026-12-26), 90 commits since, merges left out.

Verdict: blocked by B4

- B4: the commit gate was not run at this HEAD, because this run was told to run no suite. It was green at 87622d9, and only
  `docs/smoke-tests.md` and this record folder changed since. The 2.3.0 battery still holds.
- B11 is waived by the owner (2027-01-01) and does not block.
- B7, B8 and B17, which blocked the first run of the day, now pass.

No question is open in the attempt file.

Proposed version: 2.3.0 (minor), the owner confirms it.

Next: run the commit gate, then `/dev-copilot:wow-release-checklist commit` again; when it reads ready, `/dev-copilot:wow-release`.

Blockers: 13 passed / 1 waived / 1 not evaluated, which blocks / 2 owed / 1 n/a. Warnings raised: 4 (W1, W2, W3, W5).
