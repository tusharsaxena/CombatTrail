# 01: Current state, Ka0s Combat Trail

Audited on 2026-12-30 against the Ka0s WoW Addon Standard **v2.153.1** (sibling checkout `../WowAddonStandards` at `2a41941c8c3a2b9353ee26bb52b428234448a5c8`). The sibling was clean (`git status --porcelain` printed nothing) and its HEAD equaled
`git ls-remote origin refs/heads/master`, so the working copy was read and nothing was fetched.

- **Repository:** `CombatTrail`, branch `feat/2026-12-30-pre-release`, HEAD `825d71b61f081ddb4ca76356a856afc8b1fcebb5`, clean at the start.
- **Kind:** addon. **Clients:** Retail and Forever (`standards/ADDONS.md`). **Version:** 2.2.0.
- **Previous audit:** `docs/audits/2026-12-08`, standard v2.127.0.
- **Bundled library:** LibKa0s v1.150.0.

## Section by section

| Section | State | Where |
|---|---|---|
| layout | 236 authored `.lua` files (default scope), none over 1500 lines, 14 in the 1000 to 1500 band. No catch-all folders. | `docs/ARCHITECTURE.md`, *Files over the 1500-line cap* |
| toc-file | `## Interface: 120107, 16001`, version 2.2.0, one `libs\LibKa0s\LibKa0s.xml`, load-order notes at the load-bearing lines, CurseForge project ID present. | `CombatTrail.toc` |
| architecture | One write seam, one bus with every message name in one file, schema rows registered per page. | `settings/Schema.lua`, `core/Bus.lua` |
| library-stack | Both vendoring diffs are empty at the pinned tag outside the declared subsets. Provenance line and the icons, sounds and Forever lines are together in `CLAUDE.md`, none in `README.md`. Three catalog marks are drawn by hand (CT-23). | `CLAUDE.md`, `libs/LibKa0s/`, `tests/_kit/` |
| clients | Client questions go through `core/Compat.lua` alone. Race mode is Retail only and says so. | `core/Compat.lua` |
| slash-commands | Dispatcher, reserved verbs, schema CLI and `diagnostics` come from the library. The disabled state is a real teardown on one latch with the holds `disabled` and `perf` (below). | `settings/Slash.lua`, `core/LifecycleSetup.lua` |
| options-ui | Library panel and composers. General has Master controls, Window, Skin and Keybindings. The fade tooltips are reworded (CT-21). Popups that a page opens refuse in combat through `RefuseInCombat`, on the press and on the accept. | `settings/` |
| standalone-windows | Stock header marks, one fold per titled window, the library's fade, grips hidden while locked, no line under the Results tabs. Five titles are off the form (CT-20). | `core/WidgetsSetup.lua`, `modules/` |
| skinning | Owner registered, colors by token, figure boxes on the plain Card, game icons cropped through the library. The skin stub answers every name the library lists. | `core/SkinSetup.lua`, `tests/run.lua` |
| frame-layering | One layers table. Three levels bypass it (CT-09). | `core/Constants.lua` |
| events-frames-taint | Registrations go through the guarded helpers; non-unit events sit on AceEvent targets. Chat sends happen on a click only and refuse in combat. | `modules/Share.lua` |
| savedvariables | AceDB plus the performance global. Fights are kept 90 days by default since `dad66a1`; the old default was 7, so no migration step is owed. | `defaults/Profile.lua`, `docs/schema.md` |
| performance | Harness wired, 55 of 55 frame budgets hold, no large data. Some transitions are unmeasured (CT-22). | `tests/perf.lua`, `docs/performance.md` |
| preview-mode | Test mode and simulator with the library's strips and the fold's own marker, sample people from the library. | `modules/Preview.lua`, `modules/Sim.lua` |
| testing | Green on both clients. Gaps in the disabled suite (CT-01) and the parity suite (CT-03). | `tests/` |
| automated-tests | Newest run `20261226-112235`, the 2.2.0 release run. Its watch list holds stale acceptances (CT-12). | `docs/automated-tests/` |
| documentation | Every required doc and every triggered one is present and mapped; both quirks files carry the v2.153.1 block word for word. README has the right title, badges, client sentence and a Usage of 1293 words in sub-sections. | `docs/`, `README.md` |
| line-endings, lint, packaging | Canonical `.gitattributes`, no stray files, 0 lint warnings, dev files kept out of the package. | `.gitattributes`, `.luacheckrc`, `.pkgmeta` |

## The disabled state

The addon really stands down; it is not a draw gate. `core/LifecycleSetup.lua` unregisters the addon's
events and messages, cancels its timers and next-frame work, stands the bus down and calls `Suspend` on
27 modules. A probe on the vendored mocks with the HUD, Results window, Race window and both cast lanes
on screen read, after `general.enabled` was written false: **0** registrations, **0** timers, **0** shown
frames with an OnUpdate script, and every one of those windows and lanes hidden. The command and output are
in `03_EVIDENCE.md`. The slash surface, launcher and settings panel stay live, as slash-commands-§2 asks.

## Recorded deviations, read first

`docs/ARCHITECTURE.md:375` holds three rows ratified by the owner. None of their triggers has fired, and none counts below.

| Row | Rule | Decided |
|---|---|---|
| `/ct` is also CTMod's command | slash-commands-§2 | 2026-11-10 |
| `Bindings_Mainline.xml` for the Retail-only Race key | toc-file-§3, layout-§1, launcher-§6 | 2026-11-13 |
| Options that default to the owner's own look | skinning-§9, options-ui | 2026-11-23 |

The issue store has two closed `state:will-not-do` issues (#4, #7). Both decline a feature, not a rule of
the standard, so no register row is missing.

## Not findings, listed for the next runs

- **Settings coverage and wording have not been reviewed here yet.** There is no `docs/settings/` or
  `docs/settings-coverage/` bundle, so uncovered elements and older wording are review items
  (options-ui-§25, §31 to §33). `docs/settings-panel.md` has no `## Fixed by design` section yet
  for the same reason; the first `/dev-copilot:wow-settings` run fills it.
