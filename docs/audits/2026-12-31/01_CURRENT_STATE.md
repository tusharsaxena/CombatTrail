# 01: Current state, Ka0s Combat Trail

Audited on 2026-12-31 against the Ka0s WoW Addon Standard **v2.153.1** (sibling checkout `../WowAddonStandards` at `2a41941c8c3a2b9353ee26bb52b428234448a5c8`). The sibling was clean and its HEAD equaled `git ls-remote origin refs/heads/master`, so the working copy was read.

- **Repository:** `CombatTrail`, branch `feat/2026-12-30-pre-release`, HEAD `b4cc93a5592e6e820e9d026b6a7baaeef936db25`, clean at the start.
- **Kind:** addon. **Clients:** Retail and Forever (`standards/ADDONS.md`). **Version:** 2.2.0.
- **Previous audit:** `docs/audits/2026-12-30`, the same standard version. Its eight rows have been worked on since, and the library moved from v1.150.0 to v1.152.0, so code changed outside a chain and that audit no longer holds.
- **Bundled library:** LibKa0s v1.152.0, a local tag (`91c9a84e`) that is not pushed yet.

The whole diff since the previous audit was reviewed in outline. The diffs of `settings/Lanes.lua`, `Hud.lua`,
`Log.lua`, `History.lua`, `Race.lua` and `core/Database.lua` were covered by greps, the suites and the settings
review, not read line by line.

## Section by section

| Section | State | Where |
|---|---|---|
| layout | 238 authored `.lua` files (default scope), none over 1500 lines, 14 from 1000 to 1500. | `docs/ARCHITECTURE.md` |
| toc-file | Two interface numbers, one `libs\LibKa0s\LibKa0s.xml`. Two topic locale lines have no load-order note of their own (CT-24d). | `CombatTrail.toc` |
| architecture | One write seam, one bus with its message names in one file, schema rows per page. | `settings/Schema.lua`, `core/Bus.lua` |
| library-stack | Both vendoring diffs are empty at the pinned tag outside the declared icons, sounds and Forever files. One provenance line, in `CLAUDE.md`. | `CLAUDE.md`, `libs/LibKa0s/`, `tests/_kit/` |
| clients | Client questions go through `core/Compat.lua`. Race mode is Retail only and says so. | `core/Compat.lua` |
| localization | Four enUS files, one table. 1342 keys read, 1530 defined, none missing. Two keys sit in two files, five are read by nothing, and no test looks (CT-24). | `locales/` |
| slash-commands | Dispatcher, reserved verbs, schema CLI and `diagnostics` from the library. Disabling is a real teardown on one latch with the holds `disabled` and `perf`. | `settings/Slash.lua`, `core/LifecycleSetup.lua` |
| options-ui | Library panel and composers. The settings review of 2026-12-30 is closed and `docs/settings-panel.md` has its `## Fixed by design` table. | `settings/`, `docs/settings/` |
| standalone-windows | Stock header marks, folds, fade, titles in the `<Name> · <View>` form. | `core/WidgetsSetup.lua`, `modules/` |
| skinning, frame-layering | Owner registered, colors by token. Frame levels read the layers table; the lanes order their icons inside one band. | `core/SkinSetup.lua`, `core/Constants.lua` |
| events-frames-taint | Registrations go through the guarded helpers. Chat sends happen on a click only. | `core/Compat.lua`, `modules/Share.lua` |
| savedvariables | AceDB plus the performance global. The two new lane settings have defaults, schema rows and docs. | `defaults/Profile.lua`, `docs/schema.md` |
| performance | Harness wired, 64 frame-budget checks. One transition is known to be over budget with a long history (CT-25). | `tests/perf.lua`, `docs/performance.md` |
| preview-mode | Test mode and simulator on the library's strips, sample names from the library. | `modules/Preview.lua`, `modules/Sim.lua` |
| testing | Green on both clients. All ten steps of the disabled suite are there. | `tests/` |
| automated-tests | Newest run `20261226-112235`, the 2.2.0 release run, 65 commits behind HEAD. | `docs/automated-tests/` |
| documentation | Every required and triggered doc is present and mapped (25 live files). Both quirks blocks match the v2.153.1 catalogs word for word. README title, badges and client sentence are right; Usage is 1316 words in sub-sections. | `docs/`, `README.md` |
| line-endings, lint, packaging | Canonical `.gitattributes`, no stray files, 0 lint warnings, dev files kept out of the package. | `.gitattributes`, `.luacheckrc`, `.pkgmeta` |

The debug console, options toolkit, slash dispatcher, performance harness and test framework are LibKa0s modules
here. The addon carries only their setup files, which is the compliant state.

## The disabled state

The addon stands down; it is not a draw gate. A probe opened more than the suite does: both cast lanes, the DPS
HUD, the detached Combat Sequence, the Results window with a view window open beside it, the Race window, a
new-best toast and the race call-out. After `general.enabled` was written false it read **0** registrations,
**0** timers, **0** OnUpdate scripts and no window of the addon on screen. Every event was then fired anyway:
each reached a handler, and there were **0** saved-data writes, **0** chat lines and **0** new frames. The same
held on WoW Forever. The Fight Timeline, Compare and Gear windows replace each other, so the probe ended with
Gear open. The figures are in `03_EVIDENCE.md`.

## Recorded deviations, read first

`docs/ARCHITECTURE.md` § `## Documented deviations` holds three rows the owner ratified: `/ct` shared with CTMod,
`Bindings_Mainline.xml`, and the options that default to the owner's own look. No trigger has fired. For the
third, `libs/LibKa0s/Callout.lua` at v1.152.0 still has no opt-out for its meaning colors. None counts below. The
two closed `state:will-not-do` issues (#4, #7) decline features, not rules.

## Not findings

- **Three watch-list rows** (`Hud.lua`, `RaceWindow.lua`, `Results.lua`) read "watch" for a third release run.
  They are not acceptances, each names its next step, and all three files are under the cap. The next release run
  should give them an owner and a split line, as the other eleven have.
- **Time figures of the perf suite move with the machine.** Five full runs of this tree gave one clean pass; the
  2.2.0 release tree went over in the same way beside it. No byte, call, row or frame ceiling was over.
- **Open issues** #14 (a Retail Beast Mastery pet damage bug), #8 and #1 are product work, not rules of the standard.
