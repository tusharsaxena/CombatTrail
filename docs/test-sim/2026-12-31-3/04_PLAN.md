# Test and sim mode re-look 2026-12-31, third run: 04 Plan and ledger (Ka0s Combat Trail)

## Approval

`release` mode, inside the pre-release run: a row that closes in suites, smoke rows and docs is taken without
asking. Branch `feat/2026-12-30-pre-release`.

## Claude's calls

- **No longer sample history.** It would only show a sign that is gone in under a second.
- **The side finding is not a question.** It lasts under a second, blocks nothing and saves nothing.

## Test first

The code was already right, so the case passed on its first run. It was then run in a scratch copy with
`View:Refresh` keeping a pass under way whatever its key says, and failed on "the samples alone".

## Gate

Retail 2183 passed and WoW Forever 2172 passed, 0 failed and 1 skipped on each, at `--jobs 4` and at `--jobs 1`;
luacheck 0/0 in 240 files; the seed tools' 37 tests pass.

## Smoke rows

New, Result blank: SM-CT-M31 (Both).

## Ledger

| Row | Status | Commit |
|---|---|---|
| TS-1 | done | the commit that adds this bundle |
