# 01 — Current state: Ka0s Combat Trail

**Run:** 2026-12-08, `/dev-copilot:wow-standards-audit`, first audit of this repository (no earlier
`docs/audits/` folder existed, so the deviation-ID prefix **`CT-`** is assigned here; the prefix
already appears in this repo's own plan item names, e.g. `R4-CT-07`).
**Audited commit:** `1ef1141` on `feat/2026-12-08-collection-sweep`, clean tree.
**Standard:** Ka0s WoW Addon Standard **v2.127.0 (2026-12-07)**, read from the sibling checkout
`../WowAddonStandards` at `969d90b85ff0d81d1f0e1d3cd3eb2d8ef96cd27f`. The sibling's
`git status --porcelain` was empty and its `HEAD` equaled `git ls-remote origin refs/heads/master`
(`969d90b…`), so the playbook's sibling-checkout conditions held and no network fetch was needed.
Playbook: that checkout's `AUDIT.md`.

**Kind resolved:** **Addon**. `dev-copilot-profile` reported `profile=wow`, `kind=addon`
(`reason=toc:## Interface`). That matches `standards/ADDONS.md:22`, whose addon table carries
`Ka0s Combat Trail`. Rule set used: every section of the standard and the whole `AUDIT.md` playbook.

**Roster row (`ADDONS.md:22`):** Clients `Retail · Forever`; launcher menu entries
`Enabled · Locked · Test mode · Sim mode · Show window (the DPS HUD)`; skin picker preview `test`.

---

## Layout (layout)

- Source folders are `core/` (22 files), `defaults/` (5), `locales/` (3), `modules/` (91) and
  `settings/` (10). The TOC loads 123 authored `.lua` files (the TOC-derived load list, see
  `03_EVIDENCE.md` §E-2).
- The root holds `CombatTrail.toc`, `Bindings.xml`, `Bindings_Mainline.xml`, `README.md`,
  `CLAUDE.md`, `DEPENDENCIES.md`, `LICENSE`, `.gitattributes`, `.gitignore`, `.luacheckrc` and
  `.pkgmeta`. `Bindings_Mainline.xml` is covered by a ratified register row (see Register below).
- `tools/` holds `make_logo.py` and the seed tool `tools/seeds/seeds.py` with its tests and
  fixtures. Both are generators this repo authors. They sit under `tools/`, are not in the TOC and
  are `.pkgmeta`-ignored (`.pkgmeta` line `  - tools`). That is compliant with `layout-§1`.
- `media/logos/` holds `combattrail.logo.128.tga` and `combattrail.logo.png` and nothing else. No
  private copy of a LibKa0s font, texture or icon exists.
- **The 1500-line cap.** The default denominator (`git ls-files '*.lua' | grep -vE '^(libs/|tests/_kit/)'`)
  is 221 files, 88,876 lines. None is over 1500. The largest is `modules/Hud.lua` at 1499. Fourteen
  files sit in the 1000–1500 band. The hub's census heading `### Files over the 1500-line cap`
  (`docs/ARCHITECTURE.md:386`) reads "Nothing is over the cap today", which agrees with the tree.
  The kit gate `test_layout_cap` is declared (`tests/run.lua:214`) and green.

## TOC (toc-file)

- `CombatTrail.toc:1-13`: the field order matches `toc-file-§1`. `## Interface: 120105, 16001` is
  the dual-client line `toc-file-§3` requires, with no load-gating line. `## IconTexture` points at
  the addon's own logo. `# X-Curse-Project-ID: not published on CurseForge yet` is the compliant
  unpublished form.
- The logo's TGA header bytes are `0 0 2 … 128 0 128 0 32 8`: uncompressed (type 2), 128×128,
  32-bit. That is compliant (`03_EVIDENCE.md` §E-5).
- `libs\LibKa0s\LibKa0s.xml` is listed once, after Ace3 (`CombatTrail.toc:29`).
- Load-bearing annotations are present at every group. `test_toc_paths` (kit revision 68) is
  declared (`tests/run.lua:217`) and green. I spot-checked `settings\Slash.lua`'s unannotated line:
  its only file-scope reads are of `core\` members (`NS.Compat`), so the position is conventional.
  I did not re-derive every position.

## Libraries (library-stack)

- `libs/` vendors Ace3, LibStub, CallbackHandler, LibSharedMedia-3.0, LibDataBroker-1.1,
  LibDBIcon-1.0 and LibKa0s. AceGUI-3.0-SharedMediaWidgets is not vendored, which is correct.
- The provenance line is in root `CLAUDE.md:61`: `Bundles [LibKa0s](https://github.com/tusharsaxena/LibKa0s) v1.124.1 (MIT).`
  The `LibKa0s icons:` declaration is at `:62` and `LibKa0s sounds:` at `:63`. None of the three
  lines is in `README.md`.
- `diff -r` against `../LibKa0s` at tag `v1.124.1` (`4b3d69b`): the ship payload is identical apart
  from 1,632 `Only in <lib>/media/{icons,sounds}` lines, all for undeclared art. The test kit is
  identical. Kit `VERSION` is 68. Details are in `03_EVIDENCE.md` §E-6.
- Twenty LibKa0s majors are consumed: Bus, Callout, Charts, Compat, Core, DebugLog, Env, Launcher,
  Lifecycle, Media, Options, Perf, Pool, Schema, Sim, Skin, Slash, Toast, Tooltip and Widgets. Each
  is reached through a setup file with a `LibStub(..., true)` lookup and a degradation branch, for
  example `core/LifecycleSetup.lua:6`, `:59-87` and `core/LauncherSetup.lua:13`, `:73-99`.
  `test_load.lua:79` loads the addon with no library files.

## Patterns (architecture, events-frames-taint, compat, clients)

- **Bus.** Seventeen messages are declared once in `core/Bus.lua:12-62`, with PascalCase wire names
  `Ka0s_CombatTrail_<Event>`. No call site types a `Ka0s_` literal. Receivers come from
  `NS.NewBusTarget()` on the `LibKa0s-Bus-1.0` record (`core/Bus.lua:125-133`), which the latch
  stands down and replays.
- **Event registration** goes through `NS.SafeRegisterEvent` / `SafeRegisterUnitEvent`
  (`core/CoreSetup.lua:62-87`). Rejected names are recorded in `NS.rejectedEvents`.
- **Private frames.** The unit-only filters in `modules/LaneCasts.lua:255` and
  `modules/RaceWatchers.lua:94` are compliant. Five other private frames carry non-unit events
  (CT-08).
- **Compat / clients.** `core/Compat.lua` is the only file that names `WOW_PROJECT_*` or
  `GetBuildInfo`; the grep outside it returns nothing. Per-client features are declared and gated
  through `NS.Compat.ForClient`, and the per-client feature table is at `docs/ARCHITECTURE.md:40-73`.
  The suite is green under both kit profiles. No `ForeverDB` read exists.
- **Blizzard hooks.** There is no `hooksecurefunc`. The fifteen `HookScript` hits are on the addon's
  own frames. Chat sends go through `Compat.ChatSender` (`core/Compat.lua:715-720`) from
  `modules/Share.lua:205-219` (CT-10).
- **Layers.** `NS.Constants.LAYERS` is at `core/Constants.lua:75-79` with its stack comment from
  `:16`. No `SetFrameStrata("…")` literal exists. Two `SetFrameLevel` calls use a literal `+ 10`
  (CT-09). Every movable window calls `SetToplevel(true)`.

## Settings (options-ui, skinning, savedvariables)

- AceDB is used with a migration runner in `core/Database.lua`. The settings stamp is 12, pinned
  by `tests/test_load.lua:103`. AceDB's profile callbacks are registered at `core/Database.lua:343-346`.
  `slash-commands-§7` requires those callbacks to survive a stand-down.
- Every write to a row path goes through `NS.SetByPath`. Named non-setting state is tabled in
  `docs/schema.md:115-138`. One writer is missing from that table (CT-16).
- **The General page** (`settings/General.lua`): Master controls are composed by
  `H.MasterControls`. General visibility, Master scale and Master opacity are omitted (CT-04), and
  three `extra` rows are passed (CT-05). The page has a skin tab, relabeled and re-keyed
  "Look and skin" (CT-06), and the Keybindings tab is last (`:226`).
- **Skins** are adopted: `Skin:RegisterOwner(addonName, …)` at `core/SkinSetup.lua:692`. The suites
  `test_skin_switch` and `test_skin_values` are declared and green.
- **Media pickers.** The toast sound row uses `Ka0sMedia_Sound` (`settings/History.lua:205`). The
  lane border rows are swapped to `Ka0sMedia_Statusbar` (`settings/Lanes.lua:183-185`). There is no
  `LSM30_` hit.

## Slash (slash-commands)

- `NS.COMMANDS` is at `settings/Slash.lua:40-97`. It holds the thirteen reserved verbs plus `skin`,
  then the feature verbs, with `probe` top-level (`:79`). `lock` and `unlock` exist (a MAY).
- Feature verbs are wrapped in `feature(...)` and refuse while stood down. `lane`, `ignore`, `dummy`
  and Retail `race` are kept live through `HOST_LIVE_VERBS` (`:123-124`). That declines the
  feature-verb SHOULD for those verbs, which is permitted and owes no register row.
- **Register row:** the primary slash `/ct` collides with CTMod. This is ratified at
  `docs/ARCHITECTURE.md:379` (see Register).

## Disabled state (slash-commands-§7)

- **Latch.** `LibKa0s-Lifecycle-1.0` provides one latch with the two holds `disabled` and `perf`
  (`core/LifecycleSetup.lua:50-58`, `:91-92`, `:99-101`). The Enable row's `onChange` calls
  `NS.ApplyEnabled` (`settings/General.lua:118`), and `/ct enable` and `/ct disable` route through
  the same seam (`settings/Slash.lua:46-47`).
- **Stand-down.** `standDown` (`core/LifecycleSetup.lua:20-35`) unregisters every AceEvent event and
  message on the addon object, cancels its AceTimers, stands down the bus record and calls
  `Suspend` on 26 modules. LaneAnchor's EditMode callbacks are unregistered
  (`modules/LaneAnchor.lua:495-500`). The skin picker's combat deferral is dropped
  (`core/SkinSetup.lua:483-485`, `:497-498`). By reading the code, the registration set appears to
  stand down.
- **Survivors found:** one `C_Timer.After` retry whose stood-down branch writes SavedVariables
  (CT-02), and six zero-delay `C_Timer.After` one-shots (CT-02a).
- **The conformance suite `tests/test_disabled.lua` does not exist** (CT-01). Pieces of the ten
  steps are scattered: perf-hold refusals in `tests/test_slash.lua:141-150`, and per-module
  `__fireUnconditional` reach assertions in `tests/test_lane_casts.lua:345` and
  `tests/test_lane_visibility.lua:402`.

## Launcher (launcher)

- One descriptor, `NS.LAUNCHER_DESCRIPTOR` (`core/LauncherSetup.lua:102-128`), passes the `label`
  `Ka0s Combat Trail`. Its pairs match the roster column: `isEnabled`/`setEnabled`,
  `isLocked`/`toggleLock`, `isTestMode`/`toggleTestMode`, `isWindowShown`/`toggleWindow`,
  `isSimMode`/`toggleSim`. It also passes `debug` and `debugAtEnable`.
- The minimap state lives in `db.global.minimap`. The row path is `general.minimap.shown`
  (`NS.MINIMAP_PATH`), with get/set inverting through `NS.Launcher`.
- Key bindings: `Bindings.xml` holds three `CLICK` lines and `Bindings_Mainline.xml` four. Each
  carries `category="BINDING_HEADER_COMBATTRAIL"`, with no header and no default. The buttons are
  plain and hidden, registered `AnyDown` (`core/LauncherSetup.lua:27-38`). The header and labels
  are set at file scope through `L`. `test_bindings` is declared and green.

## Debug (debug-logging)

- `core/DebugLogSetup.lua` passes `addonName` (`:70`). There is a `diagnostics` row and
  `debug diagnostics`. `test_diagnostics_contract` is declared and green, with one declared skip:
  the opt-out case, because this addon keeps the default.
- The Slash (`settings/Slash.lua:224`), Options (`settings/OptionsSetup.lua:68`), Launcher and
  Lifecycle descriptors each pass `debug`.
- Reports go through `D:Report`, for example `modules/Probe.lua:647`. There is no `DevTools_Dump`.

## Tests (testing, lint)

- `luacheck .` (bounded): **0 warnings / 0 errors in 221 files**. `.luacheckrc` excludes `libs/`,
  `tests/_kit/` and the frozen doc stores. It has no top-level `ignore`. The harness globals sit in
  a `files["tests/"]` stanza.
- `lua tests/run.lua` (bounded, Retail profile): **1871 passed, 0 failed, 1 skipped, 1872 total**.
- `KA0S_KIT_CLIENT=forever lua tests/run.lua`: **1861 passed, 0 failed, 1 skipped, 1862 total**.
- The kit gates `test_eol`, `test_prose`, `test_layout_cap`, `test_lizard_sighted`,
  `test_client_globals`, `test_toc_paths`, `test_diagnostics_contract`, `test_skin_switch` and
  `test_skin_values` are declared by kit path (`tests/run.lua:212-222`). `tests/test_vendor_sync.lua`
  is present.
- **Missing conformance suites:** `tests/test_disabled.lua` (CT-01) and
  `tests/test_surface_parity.lua` (CT-03).

## Performance (performance, automated-tests)

- `core/PerfSetup.lua` wires `LibKa0s-Perf-1.0` on the latch, with `CombatTrailPerfDB` in the TOC.
  `tests/perf.lua` exists. `docs/perf-analysis/` holds only `README.md`, so no in-game capture has
  been recorded yet.
- **Complexity, measured today** through the bounded sighted runner
  (`bash tests/_kit/run-automated-tests.sh --suite complexity --no-bundle`): pass, **10 warnings**,
  max CCN **30**, 7935 functions, `blindFiles 0`, `crashedFiles 0`, 14 band files, 0 over the cap.
- **The record** `docs/automated-tests/RESULTS.md` is stale. Its newest row is `20261110-130352`
  at `d8ce97c`, 290 commits behind HEAD, and it says max CCN 15, 0 warned, 2 band files and "ships
  no `tests/perf.lua`" (CT-13).
- There has been no release: no git tag exists, and the README's Version History marks 0.1.0
  `Unreleased`. The release checkpoint therefore has not come due.

## Packaging (packaging)

- `.pkgmeta` ignores `.luacheckrc`, `.pkgmeta`, `.gitignore`, `.gitattributes`, `docs`, `tests`,
  `tools`, `CLAUDE.md`, `DEPENDENCIES.md`, `media/logos/*.png`, `_dev` and `*.bak`. It has no
  `externals:`.
- Checks (a), (b) and (c) print nothing. `.pytest_cache/` is untracked and ignored by its own
  `.gitignore`, so it owes no line.

## `.gitattributes` (line-endings)

- The pin is `* text=auto eol=crlf` (line 26), with the `*.sh` / `*.py` carve-outs at lines 36-37
  and 20 `binary` marks. The first 84 lines are **byte-identical** to the client-bound canonical body
  of `line-endings-§5`, with nothing after them.
- Working-tree agreement (check e): **0** files disagree with the declared pin. `test_eol` (kit 68)
  is declared and green.

## Root doc set (documentation-§1/§2/§7)

- **`README.md`.** H1 `# Ka0s Combat Trail`. The badge row is WoW (dual-client), License, Standard
  (bare, not a link) and Tests `1871/1871`. The description opens "Supports Retail and WoW Forever."
  The sections are Usage (it names `/ct skin` in prose), How the trail and the HUD work, FAQ,
  Troubleshooting (with the Reporting-a-bug row), Reporting a bug (verbatim), Issues and feature
  requests, Version History and Credits (Open Iconic, Phosphor, and the eight voice packs). It has
  no numbered list, no logo, no font text and no library inventory. It has no `## Screenshots`
  (CT-15).
- **`CLAUDE.md`.** A stub with `## Standards compliance (read first)`, the provenance, icons and
  sounds lines, and the gate.
- **`DEPENDENCIES.md`.** Names lua5.1, luacheck, ka0s-bounded, lizard, python3 and pytest.

## `docs/` (documentation-§3)

- **The trio** is present. `docs/ARCHITECTURE.md` is 398 lines with all ten mandated sections. Its
  Overview runs to about 180 lines, but Overview never spills.
- **Tier 1:** all six are present under their canonical names.
- **Tier 2:** `slash-dispatch.md`, `midnight-quirks.md`, `forever-quirks.md`, `compat-layer.md`,
  `message-bus.md`, `profiles.md`, `known-limitations.md`, `debug.md` and `perf-analysis/README.md`
  are present. `taint.md` has a *Not applicable* row; Taint Notes is 9 lines. **`forever-probes.md`
  is absent and has no row, though its trigger has fired** (CT-11).
- **Quirks blocks.** `docs/midnight-quirks.md:5` carries the Retail catalog v2.127.0 block and
  `docs/forever-quirks.md:5` the Forever catalog v2.127.0 block, each closed by `END VENDORED`.
  Commit `1ef1141` restamped both blocks to v2.127.0.
- **`## Documentation map`** has four tables: Required, Conditional, Verification and record, and
  Addon-specific. It covers all 24 live `.md` files under `docs/` once each (the hub is omitted,
  which is a MAY). It names the frozen stores as directories. There are no orphans and no dangling
  rows.
- No non-canonical Tier 1/2 filename exists. There is no retired `file-index.md`, `conventions.md`,
  `complexity.md` or `docs/perf-runs/`, and no `docs/pending/LEDGER.md`.
- `docs/superpowers/` holds 6 specs (5 files and the `2026-11-10-combat-trail-mockup` directory)
  and 10 plans (CT-14).
- **Re-vendor store.** Eleven bundles cover every tag vendored since the horizon of 2026-11-13. The
  check printed **no unrecorded tag** (`03_EVIDENCE.md` §E-9).
- In-repo `path:line` citations in the 25 live docs: **0**.

## Register and issue store (audit-review-history)

`docs/ARCHITECTURE.md:375-384` → `## Documented deviations` holds three rows, all owner-ratified:

| Rule | Decided | Re-check trigger evaluated against this tree |
|---|---|---|
| slash-commands-§2 (`/ct` collides with CTMod) | 2026-11-10 | Not fired: nothing in the repo reports CTMod in use. |
| toc-file-§3, layout-§1, launcher-§6 (`Bindings_Mainline.xml`) | 2026-11-13 | Not fired: the Forever check SM-CT-RM58 (`docs/smoke-tests.md:524`) is still open, and the standard still has no per-flavor bindings rule (`open-evolutions.md:379` records it as open). |
| skinning-§9 / options-ui (owner's own option defaults) | 2026-11-23 | Not fired by anything readable here. No owner instruction is recorded, and the trigger explicitly excludes a collection sweep. |

None of the three rows cites an audit, review or issue id, so none was left unresolved. The cited
rules are unchanged in substance at v2.127.0.

The issue store (`gh issue list --state all`, 13 issues) holds one `state:will-not-do` issue, #7.
It is a declined feature, not a declined standard rule, so it owes no register row. Issue #2 is
closed but still carries `state:triaged` (CT-17). No issue has a `[status]` title prefix.

## Not checked, or partly checked

These are stated so a reader does not take them as passes:

- **Every TOC position.** I spot-checked positions rather than re-deriving each one. The kit's
  path gate is green.
- **The options-ui content checks (a) to (m).** I ran the mechanical greps (vocabulary, LSM,
  scroll arrows, keybinding APIs, settings-window closes). The page-by-page tab lists and the AceGUI
  pool-leak read (j) were **not** walked line by line.
- **`events-frames-taint-§9`/`§10`** found no `hooksecurefunc` and no call to a Blizzard handler in
  the hooks, so no wow-ui-source lookup was needed.
- **Every module's `Suspend`.** I did not read each one. The registration census in §E-11 was
  reconciled at the latch level (the addon object, the bus record, the EditMode callbacks and the
  skin deferral) and not per module. That gap is exactly what CT-01's missing suite would close.
