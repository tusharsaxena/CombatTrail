# 02 — Deviations: Ka0s Combat Trail

Audited against standard **v2.127.0**, commit `1ef1141`. Prefix **`CT-`**. This is the first audit,
so every ID is new.

**How grades work.** The grade is impact, not rule strength (`AUDIT.md`, *Grading a deviation*).
**High** means a user, their SavedVariables or their session can hit it today. **Medium** means
reachable but degraded. **Low** means a user cannot reach it in the current code. **Info** is an
observation. Each entry names the rule's strength separately.

## Tally

| Basis | High | Medium | Low | Info | Total | MUST failures |
|---|---|---|---|---|---|---|
| **Headline: roots only** | 0 | 1 | 14 | 3 | **18** | **13** |
| **Including `derived from` dependents** (CT-02a, CT-12) | 0 | 1 | 16 | 3 | **20** | **14** |

- **The MUST count excludes:**
  - Info rows.
  - The two SHOULD rows, CT-14 and CT-15.
  - CT-12, a watch-list decision gap (anti-patterns #53).
  - The three ratified register rows (CT-18), which are recorded deviations and do not count.
- **The extra MUST in the right-hand column is CT-02a.**

## Roots

| ID | Rule | Strength | Grade | Description | Fix direction |
|---|---|---|---|---|---|
| CT-01 | slash-commands-§7 (*The conformance test every addon ships*), testing-§1 | MUST | Low | `tests/test_disabled.lua` does not exist and has never existed in git history, so the disabled-state contract is not gated. Pieces are scattered across `test_slash.lua` and per-module suites. | Write the ten-step suite against the existing latch and declare it in `tests/run.lua`. Steps 3, 6 and 10 need `-- red under:` comments. |
| CT-02 | slash-commands-§7 (*timers canceled*; *no SavedVariables write from a game event*) | MUST | **Medium** | `NS.MaybeShowSkinNotice` arms a `C_Timer.After(NOTICE_RETRY = 5)` retry when the notice is refused for combat (`core/SkinSetup.lua:560-566`). That one-shot timer cannot be canceled. If the addon stands down within the 5 s, the timer still fires and takes the stood-down branch, which calls `O.SkinNotice(nil, noticeStore, true)` (`:553-556`). That call can write `db.global.skinNotice` through `noticeStore.set` (`:547`) after the player turned the addon off. The write lands in account-wide state the player did not touch, but it is narrow: it needs combat at load, a fresh notice and a disable within 5 s. | Route the retry through an AceTimer on `NS.addon`, which `standDown`'s `CancelAllTimers` reaches, or through the latch's `PLAYER_REGEN_ENABLED` carve-out. The stood-down branch should write nothing. |
| CT-03 | testing-§8 (*Stub-surface parity*) | MUST | Low | `tests/test_surface_parity.lua` does not exist. `tests/test_load.lua:79` proves the library-absent load completes, but no case compares each adopted module's member list across the live instance and the stub, and no case names its grep. There are twenty adopted majors. | Add the suite with one parity case per adopted module. Use `Kit.assertSurfaceParity`, a grep-derived list and a partial-file-list degraded arm. |
| CT-04 | options-ui-§15 (*The set is canonical*; *only a frameless addon omits the frame-only rows*) | MUST | Low | `settings/General.lua:58` passes `omit = { visibility = true, scale = true, alpha = true }` to `MasterControls`. The addon draws eight movable windows, so Master scale, Master opacity and General visibility are owed. **Adoption decline**: collated in `05_EXECUTION_PLAN.md` § *Adoption declines for owner review*. | Drop the omit, or file a register row with the owner's reasoning. |
| CT-05 | options-ui-§15 (*`extra`: at most two; a developer knob is never an extra*) | MUST | Low | `settings/General.lua:77-90` passes three extras. The third is `general.debug` "Debug logging", a session-only developer-log switch. | Move *Debug logging* off Master controls. The debug console row and `/ct debug` already cover it. |
| CT-06 | skinning-§3 (*labeled exactly `Skin`, key `Appearance`*; *`spec.strings` translates, and only translates*) | MUST | Low | The skin tab is relabeled *Look and skin* through `strings = { TAB_LABEL = L["Look and skin"] }` (`settings/General.lua:146`). It is keyed `NS.SKIN_TAB_KEY = "Look and skin"` (`core/SkinSetup.lua:471`), not `Appearance`. **Adoption decline**: collated in `05`. | Take the library's `Skin` label and the `Appearance` key, and migrate a stored active tab. Or file a register row. |
| CT-07 | testing-§4 (*the commit gate is lint and the harness, nothing else*); automated-tests-§3; anti-patterns #92 | MUST | Low | `docs/testing.md:16` lists `ka0s-bounded lizard -C 15 -x "./libs/*" -x "./tests/_kit/*" .` as a commit-gate row, and `:30` repeats `lizard -C 15` as a gate condition. That puts complexity in the commit gate, and it quotes raw `lizard`, which is blind in Lua, instead of the runner's sighted complexity suite. | Drop both lizard lines from the commit gate. Name the release-time sighted run (`run-automated-tests.sh --suite complexity`) in its own section. |
| CT-08 | events-frames-taint-§1 (*MUST NOT create per-module frames to carry ordinary event traffic*) | MUST | Low | Five modules carry **non-unit** events on private `CreateFrame("Frame")` frames, outside the unit-filter carve-out:<br>- `modules/LaneVisibility.lua:288` (with `:308`)<br>- `modules/Loadouts.lua:401` (`RECON_EVENTS`, `:406`)<br>- `modules/LaneAnchor.lua:536` (`PLAYER_ENTERING_WORLD`, `:539`)<br>- `modules/Probe.lua:722` (`PLAYER_REGEN_*`, `:726-727`)<br>- `modules/CombatLog.lua:624` (`EVENTS`, `:634-635`)<br>The unit-only frames in `LaneCasts.lua:255` and `RaceWatchers.lua:94` are compliant. | Move the non-unit registrations onto AceEvent targets, as `Watchers.lua:80` already does, and keep `SafeRegisterEvent`'s rejection record. Or ratify a row if the pcall-per-name refusal handling truly needs a frame. |
| CT-09 | frame-layering-§5; anti-patterns #99 | MUST | Low | Two frame-level offsets are literal: `modules/Results_Timeline.lua:264` and `modules/Results_TimelineMarks.lua:214`, both `GetFrameLevel() + 10`. Neither uses a `LAYERS.LEVEL` member. | Name the offset in `core/Constants.lua`'s `LEVEL` table and use it at both sites. |
| CT-10 | events-frames-taint-§11 (the chat-send rules and their conformance cases) | MUST | Low | `modules/Share.lua` is mostly compliant (pcall'd sender, player act, combat and chat-lock refusal). Four parts fall short:<br>- `plainLine` truncates instead of refusing when even the shortest line exceeds 255 bytes (`:136`).<br>- A failed send is only debug-logged and returns false without telling the player (`:212-215`).<br>- The test-mode clause is met by disabling the share, not by printing (`modules/Results.lua:275-277`). The disable is safe, but the rule names print.<br>- `tests/test_share.lua` lacks the named conformance cases: raising sender, over-255 refusal, test mode. | Refuse the over-long line with a printed reason, and print one tagged line on a failed send. Add the conformance cases. |
| CT-11 | documentation-§3 (Tier 2 `forever-probes.md`, new in v2.127.0) | MUST | Low | `docs/forever-quirks.md:344-345` records an unanswered probe: "In combat is unmeasured: the probe's 'pet is separate source' line in combat (SM-CT-P4 on Forever) settles it." The trigger has therefore fired, but there is no `docs/forever-probes.md` and no Conditional row for it in `docs/ARCHITECTURE.md`'s map. | Create `docs/forever-probes.md` listing the open probes, and register it in the Conditional table. |
| CT-13 | automated-tests-§4/§6; anti-patterns #51 | MUST (record currency at release) | Low | The record `docs/automated-tests/RESULTS.md` is 290 commits stale. Its newest run, `20261110-130352` at `d8ce97c`, reads 0 warned, max CCN 15 and 2 band files. Today's sighted run reads **10 warned, max CCN 30, 14 band files**. No tag exists yet, so this is a release-process gap, not a commit-gate failure. It will block the first tag (`suites.complexity.warnings == 0`). | Before tagging 0.1.0, either reduce the ten warned functions or record each one, then run the full bundle. |
| CT-14 | documentation-§3 (`docs/superpowers/` pair shape) | SHOULD | Low | Six specs pair with ten plans by stem, and several plans (`v0.2-recon`, `race-mode-recon`, `callout-adoption`, `race-window-redesign`) have no spec of the same stem. This is reported once, as the rule asks. | Do not rename existing files. New pairs should share a stem. |
| CT-15 | documentation-§1 (`## Screenshots`) | SHOULD | Low | `README.md` has no `## Screenshots` section, and `media/` holds no screenshots. | Add screenshots before publishing. |
| CT-16 | architecture-§5 (named non-setting writes) | MUST | Low | `docs/schema.md:131` names `Race.Arm` as the only writer of `race.lastLength`. `Race.ForgetLength` (`modules/Race.lua:217-222`) also writes it (`= nil`). | Add `Race.ForgetLength` to the row. |
| CT-17 | audit-review-history (issue-store hygiene) | — | Info | Issue #2 is CLOSED but still labeled `state:triaged`. Issue #4 still names the retired DPS Race. | Relabel #2 `state:done`, and refresh #4's wording. |
| CT-18 | (register) | — | Info | The three ratified rows (`docs/ARCHITECTURE.md:379-381`) are confirmed in force. None of their re-check triggers has fired. They are recorded deviations and do not count toward the tally. | None. |
| CT-19 | library-stack-§7 (scheduling) | — | Info | The vendored tag is v1.124.1. The sibling `../LibKa0s` has released up to v1.128.0. This is a scheduling question, not drift: both diffs are empty at the pinned tag. | Re-vendor at the next convenient change. |

## Dependents

| ID | Derived from | Rule | Grade | Description |
|---|---|---|---|---|
| CT-02a | CT-02 | slash-commands-§7 | Low | Six more `C_Timer.After(0, …)` one-shots cannot be canceled at stand-down:<br>- `modules/Results.lua:696` and `:1100`<br>- `modules/Results_Compare.lua:548`<br>- `modules/Results_Gear.lua:416`<br>- `modules/Results_Timeline.lua:402`<br>- `modules/Sizing.lua:52`<br>All are zero-delay layout settles on the addon's own frames, and none was found to write SavedVariables. The cause is the same as CT-02, a timer the latch does not own. This one does not graduate: its grade is lower than its root's. |
| CT-12 | CT-13 | automated-tests (watch list); anti-patterns #53 | Low | The watch list holds two "Accepted" band rows (`locales/enUS.lua` and `modules/Results_Timeline.lua`) from a run that knew 2 band files. Today there are 14, so the dispositions need re-deciding at the same refresh. |

## Recorded (ratified) deviations — not counted

| Register row | Rule | Decided | Status |
|---|---|---|---|
| `/ct` collides with CTMod | slash-commands-§2 | 2026-11-10 | In force |
| `Bindings_Mainline.xml` per-client bindings | toc-file-§3, layout-§1, launcher-§6 | 2026-11-13 | In force. The SM-CT-RM58 re-check is still open. |
| Owner-look option defaults | skinning-§9, options-ui | 2026-11-23 | In force |

## Non-findings stated so they are not filed

- **Feature verbs `lane`, `ignore`, `dummy` and `race` stay live while disabled** (`settings/Slash.lua:123-124`). This declines the slash-commands-§2 feature-verb SHOULD, which is permitted and owes no row.
- **`lock` and `unlock` verbs exist.** slash-commands-§8 is a MAY.
- **No `hooksecurefunc`**, so there is nothing to undo.
- **The register-mandated AceDB profile callbacks** survive the stand-down by design.
- **The `media/icons` and `media/sounds` `Only in` lines** are the declared subset (library-stack-§7), not drift.
- **The Options stub is load-completing.** That is the documented exception, not a stub gap.
