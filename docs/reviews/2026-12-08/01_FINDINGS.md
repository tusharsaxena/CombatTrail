# 01 — Findings: Ka0s Combat Trail, full-repository review (2026-12-08)

**Verdict: minor issues.** Nothing Critical or High. The shipped code is in good shape: the secret-value
contract holds on every client read sampled, the stand-down is a single two-hold latch, and lint and both
kit profiles are green. What this review found is evidence and maintainability debt: the release gate is
currently red on complexity, the whole-addon disabled-state conformance suite is missing, and one file
sits a single line under the 1500-line cap.

**Resolved scope:** `all`, meaning the whole repository at `1ef1141` on `feat/2026-12-08-collection-sweep`
with a clean tree. Vendored `libs/` and `tests/_kit/` were checked only for sync with their source and are
not otherwise reviewed. Of the 221 authored Lua files (`git ls-files '*.lua' | grep -vE '^(libs/|tests/_kit/)'`),
the review read the core, the fight path (Watchers, Fight, Meter, Recorder, Retention), lane capture and
anchoring, Share, the slash wiring, the migrations and the stand-down/Suspend paths in full or in part. The
Results, Race window and HUD drawing code was covered by sampling and the complexity record, not read line
by line.

**Standards cross-check:** done against the sibling checkout `../WowAddonStandards` at
`969d90b85ff0d81d1f0e1d3cd3eb2d8ef96cd27f` (standard **v2.127.0**, 2026-12-07). All three overlay checks
passed: the tree is clean, `HEAD` equals `origin/master` per `git ls-remote`, and no fetched copy exists to
diff against.

**Profile:** `dev-copilot-profile` printed `profile=wow kind=addon`. `roster_clients.py CombatTrail`
printed `retail+forever`, so the suite ran under both kit profiles.

## Measurement run

All runs were fresh, from the repo root, through `~/.claude/dev-copilot/bin/ka0s-bounded` (abbreviated
`kb`), with output going to a scratch path outside the repo. No committed artifact was modified.

| Suite | Result | Command |
|---|---|---|
| luacheck | **pass**: 0 warnings / 0 errors in 221 files | `kb luacheck .` |
| Headless suite, Retail | **pass**: 1871 passed, 0 failed, 1 skipped (1872 total) | `kb lua5.1 tests/run.lua` |
| Headless suite, Forever | **pass**: 1861 passed, 0 failed, 1 skipped (1862 total) | `KA0S_KIT_CLIENT=forever kb lua5.1 tests/run.lua` |
| Inventory, Retail | **matches** the committed `docs/test-cases.md` byte for byte after CR normalization (Total 1871, Skipped 1) | `kb lua5.1 tests/run.lua --list` → scratch, then `diff <(tr -d '\r' < docs/test-cases.md) …` |
| Inventory, Forever | Total 1861, Skipped 1. No committed counterpart (`docs/testing.md:74-75` states 1861, which agrees) | `KA0S_KIT_CLIENT=forever kb lua5.1 tests/run.lua --list` |
| The one skip | `diagnostics contract: an addon that opts out …`. It is the kit's declared skip, because this addon keeps the default | — |
| Seed tool | **pass**: 37 passed | `timeout 600 python3 -m pytest -q -p no:cacheprovider tools/seeds` |
| Offline perf | **ran** (exit 0). Per-iteration bytes: logAuraCaptureOff 0.2, logAuraCaptureOn 0.2, logAuraDiffCaptureOff 0.2, logAuraDiffCaptureOn 0.2, logCast 0.0, busyFight 0.2, **logPaint 3928.2**, logPaintIdle 0.0, logPlaceIdle 0.2. Every ceiling held | `kb lua5.1 tests/perf.lua` |
| Complexity (sighted, kit rev 68) | **pass as a suite, red against the release gate**: 10 warnings, max CCN 30, 7935 functions, 67518 NLOC. No blind or crashed files reported | `kb bash tests/_kit/run-automated-tests.sh --suite complexity --no-bundle` |
| `make test` | not applicable (no `Makefile`) | — |
| Vendor sync, LibKa0s | **clean**: no content difference outside the declared icon and sound pruning | `git -C ../LibKa0s archive v1.124.1` → scratch; `diff -rq libs/LibKa0s <scratch>/LibKa0s`, filtering `media/icons` and `media/sounds` "Only in" lines |
| Vendor sync, kit | **clean**: `tests/_kit` is identical to `testkit/` at v1.124.1 (commit `2189d2e0`, matching the `CLAUDE.md` provenance line) | `diff -rq tests/_kit <scratch>/testkit` |
| Cross-addon class 1 (slash) | **clean**. The overlay's census printed 40 roots and no duplicates, but its regex misses this addon's own `ct`/`combattrail`, which are registered as `NS.SLASH = "ct"` with no leading slash. Neither collides with the 40. That makes **42 roots, no collisions, and no raw `SLASH_*` in any loaded source** | the two loops under *Slash-token distinctness*, run from the `GIT/` parent |
| Cross-addon class 2 (minors) | **split**: 19 addons on one line, 2 on another. The 2 are LootHistory (provenance v1.128.0) and TradeCraft (v1.127.0). Against v1.124.1 they differ only in `Feed:5`, `ForeverDB:5` and a new `Recipes:1`. See F-008 | the *Vendored LibKa0s minors* loop. Provenance lines: 19 × v1.124.1, LootHistory v1.128.0, TradeCraft v1.127.0 |
| Cross-addon class 3 (bytes) | **clean** against reference AbsorbTracker: no difference outside the per-consumer pruned media. File counts are 202 (AbsorbTracker) and 579 (CombatTrail), and differ only because of the pruning | `diff -rq AbsorbTracker/libs/LibKa0s CombatTrail/libs/LibKa0s` |
| Cross-addon class 4 (`## Interface:`) | **clean per slot**: one Retail value, `120105`, and one Forever value, `16001`. CombatTrail is `120105, 16001`, which is correct for `retail+forever` | the *`## Interface:` uniformity* loop |
| Library baseline at v1.124.1 | 29 majors (`tests/majors.lua`), kit revision 68, 6390 payload files (unpruned). Newest library tag: v1.128.0 | the baseline table's commands |

**Committed artifacts that disagree with today's run:**

- `docs/automated-tests/RESULTS.md:68` says "Max CCN **15** across 3736 functions, **0** of them warned on".
  Today's run shows max CCN 30 across 7935 functions, 10 of them warned on. The runner itself reports the
  newest bundle `20261110-130352` was measured at `d8ce97c`, "290 commit(s) behind HEAD". See F-002.
- `docs/performance.md:94` says "`logPaint` is 2,736 bytes a repaint at the default five rows". Today it
  measured 3928.2. See F-006.
- `docs/test-cases.md`, the README `[tests]` badge (`1871/1871`) and `docs/testing.md:74-75` all agree with
  today's run.

## Medium

### F-001 `[tests]` No whole-addon disabled-state conformance suite: `tests/test_disabled.lua` does not exist

- **Where:** `tests/` holds no `test_disabled.lua` (`git ls-files tests/test_disabled.lua` prints nothing).
  The only whole-addon enable/disable case is `tests/test_settings.lua:93`, "settings: general.enabled false
  stands the addon down, true stands it up". It asserts the hold flag alone (`:97`
  `assertTrue(NS.IsDisabled())`), never the mock's registration set.
- **Problem:** stand-down coverage is spread across per-module cases (`fight: disabled addon registers
  nothing`, `lane casts: a disabled login registers nothing`, `lane anchor: stand-down drops the Edit Mode
  callbacks…`, and others). No single case drives the real write seam and then asserts that **everything** the
  addon registered is gone by count and name (slash-commands-§7, step 3). None fires every `R_on` event and
  asserts that each reached a handler, using the kit's `__fireUnconditional` count, with zero SV writes,
  prints and shows (step 6). `__fireUnconditional` appears only in `tests/test_lane_casts.lua` and
  `tests/test_lane_visibility.lua`. No case covers the launcher's Left/Right click while disabled (step 8),
  a setting changed while disabled (step 9), or the `perf`/`disabled` latch with the holds in both orders
  (step 10). The `perf` hold appears only in the refusal-line cases (`tests/test_slash.lua:136`,
  `tests/test_race_settings.lua:400`).
- **Impact:** `core/LifecycleSetup.lua:14` lists 26 modules that stand down on their own terms, and
  modules join the list as features land. A new module that registers an event or arms a timer and is
  missing from `MODULES`, or whose `Suspend` misses one registration, keeps watching while the addon is
  off. Every existing case stays green, because each one only checks the module it was written for.
- **Reachability:** Today, only the test suite. Every Suspend sampled (Watchers, Fight, AutoArm,
  Loadouts, RaceWindow, Results, Hud, HudLog, LogWindow, RaceClock, Preview) does tear down its own
  registrations and timers, so no player-facing leak was found. This is a coverage gap, so it is capped
  at Medium.
- **Fix direction:** add the suite slash-commands-§7 (*The conformance test every addon ships*) prescribes,
  with `-- red under:` comments on steps 3, 6 and 10 (testing-§12).

### F-002 `[complexity]` Ten functions now sit above CCN 15, so the release gate would block the next tag, and the committed record is 290 commits stale

- **Where:** today's sighted run, with warned functions taken from the runner's shadow in scratch:

  | Function | CCN | Location |
  |---|---|---|
  | `geometry` | 30 | `tests/test_hud_idle_layout.lua:48` |
  | `Meter.ReadLive` | 25 | `modules/Meter.lua:716` |
  | `Strip.Draw` | 19 | `modules/Hud_Chart.lua:463` |
  | `Style.TipGroup` | 18 | `modules/Style.lua:584` |
  | `onSettings` | 18 | `modules/RaceWindow.lua:1151` |
  | `placeProfile` | 17 | `modules/Hud_States.lua:410` |
  | `liveFolded` | 16 | `modules/Meter.lua:671` |
  | `Format.Trial` | 16 | `modules/Format.lua:360` |
  | `mapped` | 16 | `modules/CombatLog.lua:354` |
  | `footer` | 16 | `modules/Hud.lua:837` |

  The committed record (`docs/automated-tests/RESULTS.md:68`, bundle `20261110-130352`, sighted:
  `blindFiles 0`) shows 0 warnings over 3736 functions. That record's "Functions `lizard` warned on" table
  reads "None."
- **Problem:** the tag is gated on `suites.complexity.warnings == 0` (automated-tests-§3, *The release
  gate*). The tree has more than doubled since the last recorded run, from 29566 to 67518 NLOC, and has
  crossed the threshold ten times without a run to record it. The record was sighted then and is sighted
  now, so these are real crossings, not newly measured functions. Several of these functions are new since
  the record. `Meter.ReadLive` and `liveFolded` are dense nil and secret defaulting (`and`/`or` chains)
  rather than tangled control flow, which counts toward CCN in Lua.
- **Impact:** the next `/dev-copilot:bump-version` cannot tag. The watch list's blank `Disposition` cells,
  which tell the owner something crossed, do not exist yet because no run has been recorded.
- **Reachability:** Only the release process, at tag time. No player effect.
- **Fix direction:** reduce each function below 16 without relocating decisions (anti-pattern #52), or
  rule on each one in the watch list at the next release run. Never gate commits on this
  (automated-tests-§3) and never hand-edit `RESULTS.md`.

### F-003 `[design]` `modules/Hud.lua` is at 1499 of layout-§1's 1500-line cap, and the on-notice band has grown from 2 files to 14

- **Where:** census, default scope (authored tracked Lua, `tests/` included):
  `git ls-files '*.lua' | grep -vE '^(libs/|tests/_kit/)' | tr '\n' '\0' | xargs -0 wc -l | awk '$2!="total" && $1>=1000'`
  prints 14 files. The top of the list is `modules/Hud.lua` 1499, `locales/enUS.lua` 1418,
  `tests/test_race_window.lua` 1293, `modules/RaceWindow_States.lua` 1291 and `modules/RaceWindow.lua` 1290.
  The rest are `modules/Results_Table.lua`, `Results.lua`, `Results_Fights.lua`, `Results_Timeline.lua`,
  `Results_Insights.lua`, `Style.lua` and `tests/test_combat_log.lua`, `test_race.lua`,
  `test_results_table.lua`.
  - **Two scopes exist.** The committed record's `bandFiles: 2` is the runner's own measure from
    `20261110-130352`'s `manifest.json`. The 14 here are physical lines (`wc -l`), the scope
    `docs/ARCHITECTURE.md`'s *Files over the 1500-line cap* census uses. Both are true of their own scope
    and date. Today's runner console line does not print a band count.
- **Problem:** `modules/Hud.lua` cannot take one more net line. Its TOC note already records one peel
  (`modules/Hud_Wiring.lua`, "peeled from modules/Hud.lua, R4-CT-07"). The next HUD change will trip the
  kit's `tests/_kit/test_layout_cap.lua` gate and force a peel under deadline pressure, which is the
  condition that produces anti-pattern #52's `part2` helpers.
- **Impact:** maintainability only. The band itself is not a violation.
- **Reachability:** Developers only, on the next edit that grows `modules/Hud.lua`.
- **Fix direction:** peel `modules/Hud.lua` along a named seam (for example the footer, whose builder is
  itself on F-002's list) before the next HUD feature, rather than at the moment the gate trips.

## Low

### F-004 `[perf]` The login and stand-up purge runs in combat, contrary to `docs/performance.md`

- **Where:** `modules/Retention.lua:187` `Retention.Purge(time())`, inside `Retention.Sync()`, has no
  combat check. It is reached from `core/CombatTrail.lua:72` `if NS.Retention then NS.Retention.Sync() end`
  in `NS.RegisterGameEvents`. That function runs from `OnEnable` (`core/CombatTrail.lua:32`) and from every
  stand-up (`core/LifecycleSetup.lua:41`). Only the daily path waits: `modules/Retention.lua:180`
  `if busy() then return arm(Retention.RETRY) end`.
- **Problem:** `docs/performance.md:97` says "The settle read, the record build and the purge run out of
  combat". The purge sorts every stored record (default cap 500, `defaults/Profile.lua:236`, plus any number
  of best holders), runs `Bests.Compute` twice (`modules/Bests.lua:207`), may sweep loadouts and fires
  `FIGHTS_CHANGED`. After a `/reload` in combat, or a `/ct enable` mid-pull, all of that runs while the
  player is fighting.
- **Impact:** a one-off frame cost at a moment the doc promises it will not happen. The size of the cost
  is **unverified**, because no offline scenario measures `Retention.Purge`.
- **Reachability:** Any player who `/reload`s in combat or re-enables the addon mid-combat, with a large
  store. Rare.

### F-005 `[correctness]` A shared line too long for one chat message is cut by bytes, which can split a UTF-8 character

- **Where:** `modules/Share.lua:136` `return lineWith(record, 0):sub(1, Share.MAX_CHAT)`.
- **Problem:** the fallback cut is a byte cut at 255. The separator itself is two bytes (`" \194\183 "`),
  and target, zone and spec names on non-English clients are multibyte, so the cut can land inside a
  character. The same codebase already cuts notes on character boundaries (`modules/Recorder.lua:186`
  `Recorder.ClampNote`, "never a byte cut through one").
- **Impact:** a message ending in a partial UTF-8 sequence is sent to the chosen channel. I have not
  verified how the client and server treat that (dropped, rendered as a replacement glyph, or refused), so
  this is **unverified**.
- **Reachability:** Only a share whose line still exceeds 255 bytes after both top spells are dropped,
  which takes a very long target name plus difficulty plus spec name. Rare on enUS, more plausible on
  multibyte locales.

### F-006 `[docs]` The `logPaint` figure and the row count it describes are stale in two committed places

- **Where:** `docs/performance.md:94` says "`logPaint` is 2,736 bytes a repaint at the default five rows".
  Today's run measured **3928.2**. `tests/perf.lua:25` says "ten rows painted (the default since" and
  `tests/perf.lua:243` says "(six new lines, ten rows painted)", but the default is five
  (`defaults/Profile.lua:267` `drawer = { shown = true, rows = 5, chips = false }`).
- **Impact:** a reader cannot tell which figure is current, or what the scenario paints. The 10,240-byte
  ceiling still holds, so no rise is being masked.
- **Reachability:** Documentation and comments only. No runtime effect.

### F-007 `[docs]` `CLAUDE.md`'s list of "the topic docs the hub's Documentation map lists" omits two of them

- **Where:** `CLAUDE.md:34-37` names thirteen docs (`scope`, `schema`, `settings-panel`, `data-flow`,
  `common-tasks`, `slash-dispatch`, `compat-layer`, `profiles`, `debug`, `known-limitations`,
  `midnight-quirks`, `forever-quirks`, `performance`). The map in `docs/ARCHITECTURE.md` also lists
  `message-bus.md` (Tier 2, Present) and `tooltips.md` (Tier 3). `validate-seeds.md` is named separately at
  `CLAUDE.md:49`.
- **Reachability:** Documentation only. A newcomer following the read order misses the bus and tooltip docs.

### F-008 `[cross-addon]` Vendored LibKa0s minors are split 19 : 2 across the roster, so CombatTrail runs Feed 5 and ForeverDB 5 when co-loaded with LootHistory or TradeCraft

- **Repositories:** CombatTrail (v1.124.1) and the 18 other addons on v1.124.1, against **LootHistory**
  (v1.128.0) and **TradeCraft** (v1.127.0).
- **Problem:** LibStub admits the higher minor whichever addon loads first, so in a session holding
  LootHistory or TradeCraft, CombatTrail's `LibKa0s-Feed-1.0` and `LibKa0s-ForeverDB-1.0` are the minor-5
  copies, which CombatTrail was never tested against. CombatTrail's own code calls neither major. Inside
  its vendored payload, `libs/LibKa0s/DebugLogDiagnostics.lua` references Feed.
- **Impact:** latent. This is the normal state partway through a re-vendor sweep (this branch is the
  collection sweep). What changed in Feed and ForeverDB between minors 4 and 5 was not read for this
  review, so whether the difference matters to CombatTrail is unverified.
- **Reachability:** Any player running CombatTrail with LootHistory or TradeCraft, in either load order:
  LootHistory's and TradeCraft's minor-5 Feed and ForeverDB win over CombatTrail's minor 4.
- **Fix direction:** re-vendor the whole folder at the sweep's tag as its own commit
  (`/dev-copilot:wow-revendor-libka0s`). Never an edit under `libs/`.

## Upstream findings

None. Vendor sync is byte-clean against v1.124.1, and no defect was traced into `libs/` or `tests/_kit/`.

## Adoption declines

None arose in this review. No library surface was proposed for adoption here. If the owner declines any
proposal in `02_PROPOSED_CHANGES.md`, it is recorded in the collection's collated declines document for
later review, **not** filed as an issue, as the owner instructed for this sweep.

## Checked and clean (no finding)

- **Secrets:** `core/Secrets.lua` is the only file that inspects a value. Every client read sampled goes
  through `Secrets.Plain*`: `UnitGUID`, `UnitName`, `UnitLevel` and the aura fields in `modules/CombatLog.lua`,
  `modules/Identity.lua`, `modules/Dummies.lua`, `modules/Share.lua` and `modules/Usage.lua`. The record is
  `plainCopy`'d before storage (`modules/Recorder.lua:216`). No `tostring` or `format` of a raw meter value
  was found outside `/ct probe`.
- **Events:** no `COMBAT_LOG_EVENT_UNFILTERED`. Unit events use `NS.SafeRegisterUnitEvent` with unit
  filters. The fight watchers move only the set difference and remember refused events
  (`modules/Watchers.lua`). The 2026-11-10 review's F-007 is fixed.
- **Stand-down:** a single two-hold latch (`core/LifecycleSetup.lua`), with every refusal routed through
  `NS.StoodDownRefusal`. Each module timer handle is cleared in its `Suspend`, so a stand-up re-arms it. The
  one `C_Timer.NewTicker` (`modules/Results.lua:657`) is canceled in `Results.Suspend`.
- **Taint:** no secure templates, no `SetAttribute`, no `hooksecurefunc` on Blizzard globals, and no
  bindings written from settings code. `HookScript` is used only on the addon's own frames. Share is
  refused in combat and chat lockdown.
- **Layering:** no literal strata and no absolute `SetFrameLevel` in authored code. Every movable window
  sets `SetToplevel(true)`.
- **Deprecated APIs:** none outside `core/Compat.lua`'s ladders.
- **Migrations:** `core/Database.lua`'s 12 steps are idempotent, stamped by the runner, and pinned by
  `test_load.lua`'s step cases.
