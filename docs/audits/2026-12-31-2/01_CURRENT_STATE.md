# 01: Current state, Ka0s Combat Trail

Audited on 2026-12-31 against the Ka0s WoW Addon Standard **v2.154.0** (sibling checkout `../WowAddonStandards` at `e0d5927ba4b214e60a2c6542a2f2ed0e1246ba60`). The sibling was clean and its HEAD equaled `git ls-remote origin refs/heads/master`, so the working copy was read.

- **Repository:** `CombatTrail`, branch `feat/2026-12-30-pre-release`, HEAD `0e3a13632df3d80f39d0c4d10251d223f88131b6`, clean at the start.
- **Kind:** addon. **Clients:** Retail and Forever (`standards/ADDONS.md`). **Version:** 2.2.0.
- **Previous audit:** `docs/audits/2026-12-31`, made earlier the same day against v2.153.1 at `b4cc93a`. Its two rows are still open.
- **Bundled library:** LibKa0s v1.152.0, a published tag.

## How this run was scoped

Two things moved since the morning's audit: the standard (v2.153.1 to v2.154.0) and the addon (`git diff
4c4f0be..HEAD`). The standard's whole rule diff was read: one new rule, the save box (standalone-windows,
options-ui-§36, anti-pattern #151). The addon's diff of `core/`, `modules/` and `settings/` was read in full,
line by line. Every suite, census and probe below was run again. The sections that neither
diff touches were not read against the code a second time: for them this run rests on the morning's reading.

## Section by section

| Section | State | Where |
|---|---|---|
| layout | 239 authored `.lua` files, none over 1500 lines, 14 from 1000 to 1500. `modules/Hud.lua` is at 1492. | `docs/ARCHITECTURE.md` |
| toc-file | Two interface numbers, one `libs\LibKa0s\LibKa0s.xml`. Two topic locale lines have no load-order note (CT-24d). | `CombatTrail.toc` |
| architecture | One write seam, one bus with its message names in one file. | `settings/Schema.lua`, `core/Bus.lua` |
| library-stack | Both vendoring diffs are empty at the pinned tag outside the undeclared icons and Forever files. One provenance line, with the icon line under it. | `CLAUDE.md` |
| localization | Four enUS files. 1342 keys read, 1530 defined, none missing. The repeats and unread keys of CT-24 are still there. | `locales/` |
| slash-commands | Dispatcher, reserved verbs, schema CLI and `diagnostics` from the library. Disabling is a real teardown on one latch. | `settings/Slash.lua`, `core/LifecycleSetup.lua` |
| options-ui | Library panel and composers. Two text rows on the Lanes page draw an empty dropdown (CT-26). No save box on a settings page. | `settings/Lanes.lua` |
| standalone-windows | Three text boxes in all, none of them a save box (below). | `modules/` |
| debug-logging | The new log lines hand their values to the library as they are. No text is built while logging is off, and the stand-in for an absent library answers every call they make. | `core/DebugLogSetup.lua` |
| performance | 64 frame-budget checks, none over. An Insights filter change at 1000 fights is still over budget (CT-25). | `tests/perf.lua` |
| testing | Green on both clients. All ten steps of the disabled suite are there. | `tests/` |
| automated-tests | Newest run `20261226-112235`, 91 commits behind HEAD. The next release run renews it. | `docs/automated-tests/` |
| documentation | The Documentation map has its four tables. Both quirks blocks hold every line of the v2.154.0 catalogs. README title, badges, client sentence and test count are right. | `docs/`, `README.md` |
| line-endings, lint, packaging | Canonical `.gitattributes`, no stray files, 0 lint warnings, dev files kept out of the package. | `.gitattributes`, `.pkgmeta` |

The debug console, options toolkit, slash dispatcher, performance harness and test framework are LibKa0s modules
here. The addon carries only their setup files, which is the compliant state.

## The text boxes in this addon's windows

| Box | What it is | Save box? |
|---|---|---|
| A fight's note | a dialog with its own Save button | No: the dialog's button is the save |
| The whisper target | a dialog with its own Send button | No: the dialog's button is the send |
| *Custom* race length, Race window | picks the length *Arm Race* will use | No: nothing is stored. The pick lives in a local table and is gone after `/reload`; the stored length is *Default race length* on the settings page. |

None of the three stores or wipes its text on losing the keys.

## The disabled state

The addon stands down; it is not a draw gate. This run's own probe opened both cast lanes, the DPS HUD, the detached
Combat Sequence, the Results window with a view window, the Race window, a new-best toast and the race call-out. After
`general.enabled` was written false it read **0** registrations (Edit Mode callbacks counted), **0** timers, **0**
OnUpdate scripts and no window of the addon on screen. Every event was then fired anyway: each reached a handler, with
**0** saved-data writes, **0** chat lines and **0** new frames. The same held on WoW Forever, and again with debug
logging switched on. The slash surface keeps answering: `tests/test_disabled.lua` step 7 passes.

## Recorded deviations, read first

`docs/ARCHITECTURE.md` § `## Documented deviations` holds three rows the owner ratified: `/ct` shared with CTMod,
`Bindings_Mainline.xml`, and the options that default to the owner's own look. None counts below. The two closed
`state:will-not-do` issues (#4, #7) decline features, not rules.

## Not findings

- **Art and marks.** The addon ships no art but its logo. The close, zoom, reset, scroll and help marks come from the
  shared catalog; the letters beside them in the code are fallbacks for an absent library.
- **`modules/Hud.lua` at 1492 lines** is under the cap by 8. The next change to it should move a part out first.
- **Open issues** #14, #8 and #1 are product work, not rules of the standard.
