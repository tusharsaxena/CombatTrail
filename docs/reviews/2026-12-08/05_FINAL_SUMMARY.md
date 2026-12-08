# 05 — Final summary (written as if every check in `03_SMOKE_TESTS.md` passed)

## Headline

This cycle made Combat Trail's evidence match its code. The addon's disabled state is now proven as a
whole: one suite turns the addon off through its real switch and checks that nothing it registered is
still listening. Before, each module checked only its own part. Ten functions that had drifted past the
complexity threshold since the last recorded run were simplified, so the next release can tag. The
1499-line HUD file was split along its footer before a feature forced the split. Two small behavior fixes
also landed: a login after a reload in combat no longer prunes the fight store mid-fight, and a shared
line that is too long is cut between characters rather than through one.

## Counts

`Critical fixed: 0, High fixed: 0, Medium fixed: 3, Low fixed: 4`.

- **Deferred:** F-008, the cross-addon minor split. It is the collection sweep's re-vendor (C-07, its own
  commit) and was not done in this cycle's code changes.

## Changes by theme

### T1. The stand-down, pinned as a whole

- **What changed:** new `tests/test_disabled.lua`, which walks slash-commands-§7's ten steps against the
  recording mocks.
- **Why it mattered:** the 26-module stand-down list grows with every feature. A module that forgot to join
  it, or to unregister one event, would have kept watching while the addon was off, with every existing
  case still green.
- **Findings / changes:** F-001 / C-01.
- **Files:** `tests/test_disabled.lua`, `tests/run.lua`, `docs/test-cases.md`, `README.md`, `docs/testing.md`.

### T2. Complexity back under the release gate

- **What changed:** ten functions were brought under CCN 16 by naming their decisions. The HUD footer moved
  to its own file.
- **Why it mattered:** the tag is gated on zero functions above CCN 15. `modules/Hud.lua` could not take one
  more line under layout-§1's cap.
- **Findings / changes:** F-002, F-003 / C-02, C-03.
- **Files:** `modules/Meter.lua`, `modules/Hud.lua`, `modules/Hud_Footer.lua`, `modules/Hud_Chart.lua`,
  `modules/Hud_States.lua`, `modules/Style.lua`, `modules/Format.lua`, `modules/RaceWindow.lua`,
  `modules/CombatLog.lua`, `tests/test_hud_idle_layout.lua`, `CombatTrail.toc`, `docs/module-map.md`.

### T3. The purge runs out of combat

- **What changed:** the login and stand-up purge waits for combat to end, as the daily purge already did.
- **Why it mattered:** `docs/performance.md` promised it, and an in-combat `/reload` broke the promise.
- **Findings / changes:** F-004 / C-04.
- **Files:** `modules/Retention.lua`, `tests/test_retention.lua`.

### T4. A character-safe share cut

- **What changed:** an over-long share line is cut at a character boundary.
- **Findings / changes:** F-005 / C-05.
- **Files:** `modules/Share.lua`, `modules/Format.lua`, `tests/test_share.lua`.

### T5. Documentation

- **What changed:** the `logPaint` figure was refreshed, the perf runner's row-count comments fixed, and
  `CLAUDE.md`'s topic-doc list completed.
- **Findings / changes:** F-006, F-007 / C-06.
- **Files:** `docs/performance.md`, `tests/perf.lua`, `CLAUDE.md`.

## API / behavior changes

- After a `/reload` in combat, stored fights past their age or cap are removed up to about 60 s after
  combat ends, instead of at once.
- A share line over 255 bytes may end up to 3 bytes shorter than before.
- No slash verb, setting, SavedVariables key, locale key or binding changed.

## Saved-variable / migration notes

None. `NS.SCHEMA_VERSION` stays 12 and `Recorder.CT_SCHEMA` stays 6.

## Deprecated-API migrations

None. None were found.

## Performance impact

This needs the measured numbers from the fresh `tests/perf.lua` run and the `docs/perf-analysis/` capture
named in `03_SMOKE_TESTS.md`. Until both exist, no figure is stated here. Baseline today
(`tests/perf.lua`, 2026-12-08): `logAura*` 0.2 bytes per iteration, `busyFight` 0.2, `logPaint` 3928.2.

## Test and complexity movement

- **Before:** Retail 1871 passed and 1 skipped. Forever 1861 passed and 1 skipped.
- **After:** the new totals from the regenerated `docs/test-cases.md`. The README badge and
  `docs/testing.md` moved in the same commits.
- **For the next release run to confirm:** the watch list goes from 10 warned functions to 0. This is
  confirmed by the release run's regeneration, not regenerated here.

## Known follow-ups

- F-008: re-vendor to the sweep's tag (C-07).
- The `logPaint` figure should be re-read after any kit revision that changes the widget recorder's bytes.

## Verification evidence

`03_SMOKE_TESTS.md` with its sign-off table filled in, and the commit range on
`feat/2026-12-08-collection-sweep` that implements M1 to M4.

## Suggested PR description

```
Combat Trail: review 2026-12-08 follow-ups

- tests: disabled-state conformance suite, slash-commands-§7's ten steps (F-001)
- refactor: ten functions under CCN 16, HUD footer peeled (F-002, F-003)
- fix(retention): the login/stand-up purge waits for combat (F-004)
- fix(share): over-long line cut on a character boundary (F-005)
- docs: logPaint figure, perf runner comments, CLAUDE.md doc list (F-006, F-007)

Gate: both kit profiles green, luacheck 0/0, seed tests green.
Review bundle: docs/reviews/2026-12-08/
```
