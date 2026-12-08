Delta: LibKa0s v1.124.1 -> v1.129.0

# 01 Delta

Combat Trail, branch `feat/2026-12-08-collection-sweep`, item `RV-CombatTrail` of the cross-repo run
Ka0sAddonsCommonTasks `docs/2026-12-08-COLLECTION_SWEEP/` (milestone M6). The run is unattended: this is
Steps 0 to 4 of `/dev-copilot:wow-revendor-libka0s` (dev-copilot 2.13.1), and the run lead's standing
rules stand in for the interview (`01_SPEC.md` §6). It also settles `CT-21` (the vendored copy lagging the
collection), which M5 deferred to this re-vendor. The tag was read only through
`git -C ../LibKa0s archive v1.129.0 LibKa0s testkit tools`. Written before the copy.

## Base and tag

- `grep -n '[Bb]undles' CLAUDE.md` before the copy: line 63, `Bundles [LibKa0s](...) v1.124.1 (MIT).`
- The last payload commit, `git log -1 --format=%H -- libs/LibKa0s tests/_kit`, is `aa3ae26` (RV1241-CT),
  and its `CLAUDE.md` names `v1.124.1`. Two `CLAUDE.md` commits since (`ec452a3` CT-14, `f68a090` CT-20)
  leave the line alone. The two agree.
- `diff -rq` of the v1.124.1 extract against `libs/LibKa0s` showed only `Only in <extract>/LibKa0s/media/`
  lines for the undeclared icons and sounds, and against `tests/_kit` nothing: the line and the bytes agree.
- New tag: `v1.129.0`, `git -C ../LibKa0s rev-parse v1.129.0^{commit}` ->
  `1e8cca1116748ae4ace9700e4b81724cdaca6628` (the newest tag, `git tag --sort=-v:refname | head -1`).
- `git -C ../LibKa0s log --oneline v1.124.1..v1.129.0`: 69 commits.
- `git -C ../LibKa0s diff --stat v1.124.1 v1.129.0 -- LibKa0s testkit`: 56 files, +3727 / -610.

Step 0 pre-flight for this addon: the newest single-tag bundle, `2026-12-02-v1.124.1`, states base
`v1.124.0`, and the provenance line at its re-vendor's parent (`aa3ae26^`) names `v1.124.0`: ok. No base
correction is owed.

## 3b and 3c, minors

The line and the minors agree at v1.124.1. Every file whose minor moved, read from the tag's
`LibKa0s.xml` with `grep -hoE 'local (MAJOR, )?[A-Z_]*MINOR *= *("[^"]+", *)?[0-9]+'`:

| File | v1.124.1 | v1.129.0 |
|---|---|---|
| Core.lua | 20 | 21 |
| CorePixel.lua | 2 | 3 |
| TooltipBlock.lua | 1 | 2 |
| Lifecycle.lua | 3 | 4 |
| Bus.lua | 2 | 3 |
| Schema.lua | 3 | 4 |
| ForeverDB.lua | 4 | 6 |
| Recipes.lua | new | 2 |
| RecipesForever.lua | new | 1 |
| GatherNodes.lua | new | 1 |
| Verdict.lua | 3 | 4 |
| VerdictSettings.lua | 2 | 3 |
| Toast.lua | 4 | 5 |
| Feed.lua | 4 | 5 |
| FeedModel.lua | 6 | 8 |
| FeedRow.lua | 5 | 8 |
| FeedRowFit.lua | 2 | 3 |
| FeedPreview.lua | 2 | 3 |
| CalloutSettings.lua | 6 | 7 |
| Charts.lua | 3 | 4 |
| Skin.lua | 18 | 19 |
| SkinAce.lua | 9 | 10 |
| Widgets.lua | 31 | 32 |
| WidgetsDragHandle.lua | 18 | 19 |
| WidgetsCopyWindow.lua | 7 | 8 |
| WidgetsHeader.lua | 3 | 4 |
| WidgetsDragPlace.lua | 2 | 3 |
| Export.lua | new | 1 |
| ExportWindow.lua | new | 1 |
| DebugLog.lua | 23 | 24 |
| DebugLogDiagnostics.lua | 15 | 17 |
| DebugLogGates.lua | 1 | 2 |
| Slash.lua | 23 | 24 |
| Launcher.lua | 11 | 12 |
| Options.lua | 39 | 40 |
| OptionsWidgets.lua | 46 | 47 |
| OptionsAppearance.lua | 7 | 8 |
| OptionsSkinPickerQueue.lua | 1 | 2 |
| OptionsMedia.lua | 4 | 5 |
| OptionsIconChooser.lua | 1 | 2 |
| IconBrowser.lua | 3 | 4 |
| IconBrowserLease.lua | new | 1 |
| Perf.lua | 16 | 17 |
| Sim.lua | 6 | 7 |
| SimPanel.lua | 11 | 12 |
| SimPanelRender.lua | 4 | 5 |

No file goes backwards, so there is no cross-major skew. New majors: Recipes (with RecipesForever and
GatherNodes) and Export (with ExportWindow). New secondary file: IconBrowserLease (the #128 peel).

## 3d, diffs

Before the copy, content and byte diffs against the v1.129.0 extract show the minors above, the new
files as `Only in <extract>`, and the undeclared icons and sounds. Nothing is `Only in` the addon's
`libs/LibKa0s` or `tests/_kit`, so no file is deleted. The working tree checks out CRLF
(`git check-attr eol` answers `crlf` for both payloads; the index is LF), so the byte diff reads every
text file as different and the content diff (`--strip-trailing-cr`) is the one that must be empty.

## 3e, consumption

`grep -rnoE 'LibStub\("LibKa0s-[A-Za-z]+-1\.0", true\)' . --include='*.lua' --exclude-dir=libs
--exclude-dir=tests`: Bus, Callout, Charts, Compat, Core, DebugLog, Env, Launcher, Lifecycle, Media,
Options, Perf, Pool, Schema, Sim, Skin, Slash, Toast, Tooltip, Widgets (20 majors). No lookup of Feed,
ForeverDB, Verdict, TooltipBlock, IconBrowser, Item, Role, WaypointArrow, Recipes or Export: those
arrive through `LibKa0s.xml` and stay unused. (The v1.124.0 bundle's 3e listed IconBrowser, Item and
WaypointArrow among the lookups; the grep above, run with `--exclude-dir` rather than a path filter,
finds none of them in the addon's own files today.)

## 3f, kit

`Kit.VERSION` 68 -> 72 (`grep -n 'Kit.VERSION' testkit/framework.lua tests/_kit/framework.lua`). Both
payloads move together in one commit (the pairing rule). New kit files: `flush_notes.lua` and
`mock_recipes.lua`. `testkit/inventory.lua` is unchanged between the two tags, so no new kit suite is owed
in `tests/run.lua`.

## 3g, contract delta

The moved majors this addon consumes are Core (Core, CorePixel), Lifecycle, Bus, Schema, Toast, Callout
(CalloutSettings), Charts, Skin (Skin, SkinAce), Widgets (Widgets, DragHandle, CopyWindow, Header,
DragPlace), DebugLog (DebugLog, Diagnostics, Gates), Slash, Launcher, Options (Options, Widgets,
Appearance, SkinPickerQueue, Media, IconChooser), Perf and Sim (Sim, SimPanel, SimPanelRender).

Read against the tag's `CHANGELOG.md` v1.125.0 to v1.129.0 blocks: every entry's *What a consumer owes*
reads "nothing" or "nothing unless it adopts", and no `NEEDS_*` floor rises (the M3 hand-off,
Ka0sAddonsCommonTasks `docs/2026-12-08-COLLECTION_SWEEP/plan-data/m3-handoff.md`, P1: "No member,
signature or floor moved"). The tightened half the changelog names is ForeverDB minor 6's
`Available() -> false, "combat"` (LibKa0s@v1.129.0 `CHANGELOG.md:162`); Combat Trail has no ForeverDB
lookup, so it does not reach this addon. `grep -rn '__Attach[A-Za-z]*'` outside `libs/` and `_kit/` finds
no host-supplied seam.

Visible changes that arrive on the copy (class A, no host change): CalloutSettings minor 7 gives the
call-out preview's sample line an 8 px gap above its Test countdown / Play pair, and OptionsAppearance
minor 8 adds an 8 px gap under the Skin tab's skin note (`CHANGELOG.md:89`). Both are library-drawn rows on
Combat Trail's Race call-out tab and Skin tab.

Slash minor 24 adds the instance member `Sl:PerfHeldLine`. `tests/test_surface_parity.lua`'s Slash case
lists the four members this addon calls (it is not a whole-surface check), so it owes nothing.

### Blockers

None found before the copy. No suite pins a library minor or `KIT_VERSION` exactly (`grep -rnE
'MODULES|KIT_VERSION|Kit\.VERSION' tests --include='*.lua'` outside `_kit` finds only comments).
`tests/run.lua` and `tests/perf.lua` read `LIB_FILES` from `LibKa0s.xml` (`Loader.xmlFiles`), so the new
files (IconBrowserLease, Export, ExportWindow, Recipes) load in order with no hand-typed list to extend.

## 3h, unrecorded tags

The listing, run before the copy: vendored since the horizon (2026-11-13) `v1.96.0 v1.98.0 v1.100.0
v1.102.0 v1.105.0 v1.106.0 v1.107.0 v1.108.0 v1.109.0 v1.111.0 v1.112.0 v1.113.0 v1.124.0 v1.124.1`;
recorded the same list. Unrecorded: none, so no span bundle is owed.

## 3i, icon declaration

`grep -n 'LibKa0s icons:' CLAUDE.md`: line 64, the next non-blank line under the provenance line. Kept
as it stands; the sound declaration on line 65 is kept too. The copy adopts nothing that draws a new
catalog name.

## 3j, tests that assume the whole icon folder

`grep -rn "media/icons\|lib.ICONS\|\.ICONS)" tests` (outside `_kit`): `tests/test_hud_race_button.lua:260`
and `tests/test_log_window.lua:94` open only declared icons. Neither is a blocker.

`grep -rn '__releaseChrome'` outside `libs/` and `_kit/`: nothing.
