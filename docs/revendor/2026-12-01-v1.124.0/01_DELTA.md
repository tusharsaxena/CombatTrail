Delta: LibKa0s v1.113.0 -> v1.124.0

# 01 Delta

Combat Trail, branch `feat/2026-12-01-revendor-libka0s-v1-124`, item `RV124-CT` of the cross-repo run
Ka0sAddonsCommonTasks `docs/2026-12-01-REVENDOR_LIBKA0S_V1_124/`. The run is unattended: this is
Steps 0 to 4 of `/dev-copilot:wow-revendor-libka0s` (dev-copilot 2.13.0). Candidates and adoptions
are the run's milestone M2, which the owner decided upfront, so there was no interview here and no
issue was filed. The tag was read only through `git -C ../LibKa0s archive v1.124.0 LibKa0s testkit
tools`. Written before the copy.

## Base and tag

- `grep -n '[Bb]undles' CLAUDE.md` before the copy: line 61, `Bundles [LibKa0s](...) v1.113.0 (MIT).`
- The last payload commit, `git log -1 --format=%H -- libs/LibKa0s tests/_kit`, is `338dc41` (R4-CT-05),
  and its `CLAUDE.md` names `v1.113.0`. No `CLAUDE.md` commit since. The two agree.
- `diff -rq` of the v1.113.0 extract against `libs/LibKa0s` showed only `Only in <extract>/LibKa0s/media/`
  lines for the undeclared icons and sounds, and against `tests/_kit` nothing: the line and the bytes agree.
- New tag: `v1.124.0`, `git -C ../LibKa0s rev-parse v1.124.0^{commit}` ->
  `d77d485868032116922d67f107cc4482fa8e2c9e` (the newest tag, `git tag --sort=-v:refname | head -1`).
- `git -C ../LibKa0s log --oneline v1.113.0..v1.124.0`: 93 commits.
- `git -C ../LibKa0s diff --stat v1.113.0 v1.124.0 -- LibKa0s testkit`: 46 files, +13288 / -242.

Step 0 pre-flight for this addon: the newest single-tag bundle, `2026-11-20-v1.108.0`, states base
`v1.107.0`, and the provenance line at its re-vendor's parent (`4fa7e21^`) names `v1.107.0`: ok. No base
correction is owed.

## 3b and 3c, minors

The line and the minors agree at v1.113.0. Every file whose minor moved, read from the tag's
`LibKa0s.xml` with `grep -hoE 'local (MAJOR, )?[A-Z_]*MINOR *= *("[^"]+", *)?[0-9]+'`:

| File | v1.113.0 | v1.124.0 |
|---|---|---|
| CorePixel.lua | 1 | 2 |
| Tooltip.lua | 1 | 2 |
| TooltipBlock.lua | new | 1 |
| ForeverDB.lua | new | 4 |
| Verdict.lua (+ Constants, ClassData, TierTokens, Evaluate, Reads, Collect, Facts, Score at 1, Gear and Settings at 2) | new | 3 |
| Feed.lua (+ FeedModel 5, FeedRow 4, FeedRowFit 1, FeedInput 2, FeedPreview 1) | new | 3 |
| Media.lua | 13 | 14 |
| Widgets.lua | 30 | 31 |
| WidgetsDragHandle.lua | 17 | 18 |
| WidgetsHeader.lua | 2 | 3 |
| WidgetsDragPlace.lua | new | 1 |
| DebugLogDiagnostics.lua | 11 | 15 |
| Options.lua | 38 | 39 |
| OptionsTabs.lua | 17 | 18 |
| OptionsSwitch.lua | 1 | 2 |
| OptionsIconChooser.lua | new | 1 |
| IconBrowser.lua | 2 | 3 |
| Sim.lua | 5 | 6 |

No file goes backwards, so there is no cross-major skew. New majors: ForeverDB, Verdict, Feed, TooltipBlock.

## 3d, diffs

Before the copy, content and byte diffs against the v1.124.0 extract show the minors above, the new
files as `Only in <extract>`, and the undeclared icons and sounds. Nothing is `Only in` the addon's
`libs/LibKa0s` or `tests/_kit`, so no file is deleted.

## 3e, consumption

`grep -rnoE 'LibStub\("LibKa0s-[A-Za-z]+-1\.0", true\)'` outside `libs/` and `tests/`: Bus, Callout,
Charts, Compat, Core, DebugLog, Env, IconBrowser, Item, Launcher, Lifecycle, Media, Options, Perf, Pool,
Schema, Sim, Skin, Slash, Toast, Tooltip (`modules/Style.lua:546`, `:877`), WaypointArrow, Widgets. The four
new majors have no lookup.

## 3f, kit

`Kit.VERSION` 60 -> 68. Both payloads move together in one commit (the pairing rule).

## 3g, contract delta

The moved majors this addon consumes are Core (CorePixel), Tooltip, Media, Widgets, DebugLog, Options,
IconBrowser and Sim. The library's re-vendor notes (CHANGELOG v1.123.0, *Re-vendor notes (REL-01)*) state
that every change in the range is additive and no `NEEDS_*` floor rises. The one visible behavior change is
FeedModel's nudge limit, and Combat Trail is not a Feed host. `grep -rn '__Attach[A-Za-z]*'` outside
`libs/` and `_kit/` finds no host-supplied seam. No test pins a library minor exactly.

### Blockers

- Kit revision 68's inventory (`testkit/inventory.lua:228`, `test_toc_paths = "toc-file-§5"`) fails until
  the consumer declares the new kit suite. Fix: `{ name = "test_toc_paths", dir = "tests/_kit/" }` in
  `tests/run.lua`'s suites, in the copy commit.
- Options 39 attaches five `O.IconChooser*` members to every instance. The library-absent stub in
  `settings/OptionsSetup.lua` lists only the members this addon's page files touch, and no test here
  enumerates the instance's members, so nothing is owed for them.
- `tests/run.lua` reads `LIB_FILES` from `LibKa0s.xml`, so the new files load in order automatically.
  Its `EXPECTED` floor names only modules this addon consumes, and none of them is new, so it needs no entry.
- TOC comment paths: every `core\`, `modules\` and `settings\` path in `CombatTrail.toc` comments resolves
  (checked by the new suite in the gate).

## 3h, unrecorded tags

The listing, run before the copy: vendored since the horizon (2026-11-13) `v1.96.0 v1.98.0 v1.100.0
v1.102.0 v1.105.0 v1.106.0 v1.107.0 v1.108.0 v1.109.0 v1.111.0 v1.112.0 v1.113.0`; recorded `v1.96.0
v1.98.0 v1.100.0 v1.102.0 v1.105.0 v1.106.0 v1.107.0 v1.108.0`. Unrecorded: v1.109.0, v1.111.0, v1.112.0,
v1.113.0. They are recorded in the span bundle `2026-12-01-v1.109.0-v1.113.0/`.

## 3i, icon declaration

`grep -n 'LibKa0s icons:' CLAUDE.md`: line 62, the next non-blank line under the provenance line. Kept
as it stands; the sound declaration on line 63 is kept too. No new library-drawn icon is owed, because the
addon adopts nothing new in this item.

## 3j, tests that assume the whole icon folder

`grep -rn "media/icons\|lib.ICONS\|\.ICONS)" tests` (outside `_kit`): `tests/test_hud_race_button.lua:260`
and `tests/test_log_window.lua:94` open only declared icons. Neither is a blocker.

`grep -rn '__releaseChrome'` outside `libs/` and `_kit/`: nothing.
