# 02 — Proposed changes (HLD + LLD)

**Standard resolved:** Ka0s WoW Addon Standard **v2.127.0** (2026-12-07), read from the sibling checkout
`../WowAddonStandards` at `969d90b85ff0d81d1f0e1d3cd3eb2d8ef96cd27f`. The tree was clean and `HEAD` equals
`origin/master` per `git ls-remote`. The standards cross-check was done, not skipped.

Finding IDs refer to `01_FINDINGS.md`. No change below targets a path under `libs/` or `tests/_kit/`.

## HLD — themes

### T1. Pin the stand-down as a whole, not module by module (F-001)

The latch is right, and each module's `Suspend` is right as far as it was sampled. What is missing is the
one suite that proves the **sum** is inert. Every new module should be caught automatically if it forgets
to join `MODULES` or misses one registration in its own `Suspend`.

- *Alternative rejected:* a static test that greps every `Register*` call site for a matching unregister.
  It cannot see a registration whose teardown is `UnregisterAllEvents` on a frame, and it proves nothing at
  runtime. slash-commands-§7 asks for the runtime registry assertion.
- *Trade-off:* the case count rises by one suite's worth, and `docs/test-cases.md` and the README badge move
  in the same change.

### T2. Bring complexity back under the release gate before the next tag (F-002, F-003)

Reduce the ten functions above CCN 15, and peel `modules/Hud.lua` before a HUD change forces it. Each reduction
must remove decisions, not relocate them (anti-pattern #52). For the two `Meter` functions the density is
nil and secret defaulting, so the honest reduction is small named predicates over the row (the
`Secrets.Plain*` questions already exist), not a dispatch table built inside the function.

- *Alternative rejected:* recording dispositions for all ten in the watch list and tagging anyway. The gate is
  `warnings == 0`, and a disposition does not open it. A ruling is right only for a function whose CCN is
  irreducible dense defaulting, and that still needs a standard-level decision, not a local one.
- *Alternative rejected:* splitting `modules/Hud.lua` by line count. layout-§1 asks for a seam, and the
  footer builder (`footer`, CCN 16) is a natural one.

### T3. Keep the purge where the doc says it runs (F-004)

At login and stand-up, the purge waits for combat exactly as the daily purge already does. It uses the
existing `busy()` and `RETRY`, with no new mechanism.

- *Alternative rejected:* changing `docs/performance.md` to admit the in-combat purge. The doc states the
  right invariant, and the code should meet it.

### T4. Make the share cut character-safe (F-005)

Reuse the character-boundary walk `Recorder.ClampNote` already does. Do not write a second UTF-8 helper.

### T5. Documentation drift (F-006, F-007)

Refresh the `logPaint` figure from a fresh run, fix the perf runner's row-count comments, and complete
`CLAUDE.md`'s topic-doc list.

### T6. Cross-addon minor split (F-008)

This is the collection sweep's own re-vendor, not a change in this addon's code.

## Upstream change-set

None. No defect was traced into the vendored LibKa0s or the kit.

## LLD — change-set

### C-01 — `tests/test_disabled.lua` (F-001)

- **Target:** new `tests/test_disabled.lua`, plus its entry in `tests/run.lua`'s `SUITES` table
  (`tests/run.lua:122` `local SUITES = {`). Suites are listed there, not discovered.
- **Shape:** slash-commands-§7's ten steps, against the kit's recording mocks:
  1. Load enabled, then snapshot `R_on` (AceEvent targets, unit-filter frames, bus targets, EventRegistry
     callbacks), `T_on` (AceTimers and `OnUpdate` scripts) and `F_on` (shown frames). Assert `R_on` is non-empty.
  2. `NS.SetByPath("general.enabled", false)`, through the seam.
  3. Assert the registration set is empty, by count **and** by name.
     `-- red under: drop NS.Watchers' Suspend from core/LifecycleSetup.lua MODULES`.
  4. Assert no timer or `OnUpdate` is armed.
  5. Assert every frame in `F_on` is hidden.
  6. Fire every event in `R_on`, including `PLAYER_REGEN_DISABLED` by name. Assert each
     `__fireUnconditional` returned at least 1, then assert zero SV writes, prints and shows.
     `-- red under: …`.
  7. Dispatch every `NS.COMMANDS` entry. The live verbs (`lane`, `ignore`, `dummy`, and `race ignore` on
     Retail) act normally, and the rest produce one refusal line. Repeat under the `perf` hold alone and
     expect `Not available during a performance capture.`.
  8. Launcher `LeftButton` opens the panel with zero writes. `RightButton` opens the menu with *Enabled*
     live. The key bindings' handlers refuse with one line.
  9. Re-enable, then assert the set equals `R_on`. Change `lanes.pet.enabled` while disabled, re-enable,
     and assert the lane-cast unit set follows the new value.
  10. Take `perf`, disable, release `perf`, assert still down, enable, assert up. Then repeat in the other
      order. `-- red under: make NS.ApplyEnabled call NS.StandUp() directly`.
- **Risk:** some per-module stand-down cases become partly redundant. Keep them: they localize a failure.
- **Test movement:** the pass count rises on both profiles. `docs/test-cases.md` (regenerated with
  `lua tests/run.lua --list > docs/test-cases.md`), the README `[tests]` badge and `docs/testing.md:74-75`
  move **in the same change** (testing-§7).
- **Standards:** this is exactly slash-commands-§7, *The conformance test every addon ships*, and it introduces
  no deviation.

### C-02 — complexity reductions (F-002)

One commit per function, each with a characterization case first where the function lacks direct coverage.

| Function | Direction |
|---|---|
| `modules/Meter.lua:716` `Meter.ReadLive` (25) | Lift the shared-frame short-circuit and the folding-client branch into named locals (`sharedLive(id, now)`, `foldPet(player, petOut)`). Each one answers a question the doc comment already names. |
| `modules/Meter.lua:671` `liveFolded` (16) | Move the per-row loop's two conditions into a named predicate over the row. Keep `sums` reuse (no allocation). |
| `modules/Hud.lua:837` `footer` (16) | Move with the peel in C-03, splitting the footer's state and its layout. |
| `modules/Hud_Chart.lua:463` `Strip.Draw` (19), `modules/Hud_States.lua:410` `placeProfile` (17), `modules/Style.lua:584` `Style.TipGroup` (18), `modules/RaceWindow.lua:1151` `onSettings` (18), `modules/Format.lua:360` `Format.Trial` (16), `modules/CombatLog.lua:354` `mapped` (16) | Read each one first. Where the CCN is `and`/`or` defaulting, name the defaults once at file scope (never a table built per call). Where it is a ladder, split along the ladder's own cases. |
| `tests/test_hud_idle_layout.lua:48` `geometry` (30) | A test helper. Split it into one assertion helper per region. The tag gate counts tests too. |

- **Risk:** `mapped` and `ReadLive` sit on secret-handling paths. Every predicate keeps the
  `Secrets.IsSealed` test first. `tests/test_meter.lua` and `tests/test_combat_log.lua` must stay green on
  both profiles, and `tests/perf.lua`'s `logAura*` and `busyFight` must stay at 0.2 bytes per iteration.
- **For the next release run to confirm:** the watch list goes from 10 to 0.

### C-03 — peel `modules/Hud.lua` (F-003)

- **Target:** a new `modules/Hud_Footer.lua`, loaded after `modules/Hud.lua` and before
  `modules/Hud_Wiring.lua` in `CombatTrail.toc`, with a LOAD-BEARING note in the TOC's style. `docs/module-map.md`
  moves in the same change.
- **Shape:** the footer's build and layout (`footer` and its helpers) move whole, behind `NS.HudFooter`,
  which is reached at CALL time from `modules/Hud.lua`.
- **Risk:** load order. `tests/test_loadorder.lua` pins the TOC-derived list. Run the HUD suites on both profiles.
- **Standards:** layout-§1 (peel along a seam). The TOC note follows toc-file conventions already used in this TOC.

### C-04 — the login and stand-up purge waits for combat (F-004)

- **Target:** `modules/Retention.lua`, `Retention.Sync`.
- **Before → after:**

  ```lua
  function Retention.Sync()
      Retention.Purge(time())
      arm()
  end
  ```
  becomes
  ```lua
  function Retention.Sync()
      if busy() then return arm(Retention.RETRY) end   -- docs/performance.md: the purge runs out of combat
      Retention.Purge(time())
      arm()
  end
  ```
- **Risk:** the Results window's count can be stale for up to `RETRY` (60 s) after an in-combat reload.
  Add a case: in-combat `Sync` purges nothing and arms `RETRY`, and the out-of-combat `OnTimer` then purges.
  The test count moves (see C-01's movement rule).

### C-05 — character-safe share cut (F-005)

- **Target:** `modules/Share.lua:136`. Factor the boundary walk out of `Recorder.ClampNote` into one shared
  helper, for example `NS.Format.CutBytes(s, maxBytes)`, which cuts at the last character start at or
  before `maxBytes`. `ClampNote` keeps its character-count semantics, so this is a byte-budget helper beside
  it, not a merge of two different questions (anti-pattern #55).
- **Before → after:** `return lineWith(record, 0):sub(1, Share.MAX_CHAT)` →
  `return NS.Format.CutBytes(lineWith(record, 0), Share.MAX_CHAT)`, where the cut never ends inside a
  multibyte sequence.
- **Test:** a line of 300 bytes with `\194\183` straddling byte 255 cuts to at most 255 bytes, and its last
  byte is not a lead or continuation byte of an incomplete sequence.

### C-06 — docs and comments (F-006, F-007)

- `docs/performance.md:94`: restate `logPaint` from a fresh `lua tests/perf.lua` run, with its date, at
  the default five rows.
- `tests/perf.lua:25` and `:243`: "ten rows painted" becomes "the default rows painted (five,
  `sequence.drawer.rows`)". These are comments only, and no ceiling changes.
- `CLAUDE.md:34-37`: add `docs/message-bus.md` and `docs/tooltips.md` to the topic-doc list.

### C-07 — re-vendor at the sweep's tag (F-008)

- This is the collection sweep's `/dev-copilot:wow-revendor-libka0s` run, whole folder, as its own commit.
  The `CLAUDE.md` provenance line, the icon and sound declarations and `tests/test_vendor_sync.lua`'s inputs
  move with it. It is not part of this review's code changes.

## Standards conformance (per change)

| Change | Conformance |
|---|---|
| C-01 | slash-commands-§7 (*The conformance test every addon ships*), testing-§12 (falsification comments), testing-§7 (inventory and badge move together). No new deviation. |
| C-02 | anti-patterns #52 (no `part2` helpers) and #55 (no premature shared abstraction). No commit gate on complexity (automated-tests-§3). |
| C-03 | layout-§1 (peel along a seam), toc-file LOAD-BEARING note convention. |
| C-04 | performance-§6 / `docs/performance.md`'s stated invariant. No new timer mechanism (reuses `RETRY`). |
| C-05 | Single shared helper, with no duplicate UTF-8 walk. |
| C-06 | documentation-§3 (the doc set unchanged; content corrected). US English. |
| C-07 | library-stack-§5: never edit `libs/`, re-vendor whole. |
