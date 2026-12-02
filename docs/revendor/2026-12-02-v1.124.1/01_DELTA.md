Delta: LibKa0s v1.124.0 -> v1.124.1

# 01 Delta

Combat Trail, branch `fix/2026-12-02-libka0s-v1-124-1`, item `RV1241-CT` of the hotfix run
Ka0sAddonsCommonTasks `docs/2026-12-02-LIBKA0S_V1_124_1_HOTFIX/`. The run is unattended: this is Steps
0 to 4 and 8 of `/dev-copilot:wow-revendor-libka0s` (dev-copilot 2.13.0). The release adds no surface,
so there are no candidates, no interview and no issue. The tag was read only through
`git -C ../LibKa0s archive v1.124.1 LibKa0s testkit tools`. Written before the copy.

## Base and tag

- `grep -n '[Bb]undles' CLAUDE.md` before the copy: line 61, `Bundles [LibKa0s](...) v1.124.0 (MIT).`
- The last payload commit, `git log -1 --format=%H -- libs/LibKa0s tests/_kit`, is `9361b9e` (RV124-CT),
  and its `CLAUDE.md` names `v1.124.0`. No `CLAUDE.md` commit since rolls the line. The two agree.
- `diff -rq` of the v1.124.0 extract against `libs/LibKa0s` showed only `Only in <extract>/LibKa0s/media/`
  lines for the undeclared icons and sounds, and against `tests/_kit` nothing: the line and the bytes agree.
- New tag: `v1.124.1`, `git -C ../LibKa0s rev-parse v1.124.1^{commit}` ->
  `2189d2e0ed6431f7a6faa9a2aa25d70d84530635` (the newest tag, `git tag --sort=-v:refname | head -1`).
- `git -C ../LibKa0s log --oneline v1.124.0..v1.124.1`: 6 commits (the SD124-LK docs sync and its merge,
  then `19b18d98`, `e9592d61`, `b295f4e9` and the merge `2189d2e0`).
- `git -C ../LibKa0s diff --stat v1.124.0 v1.124.1 -- LibKa0s testkit`: 8 files, +63 / -18.

Step 0 pre-flight for this addon: the newest single-tag bundle, `2026-12-01-v1.124.0`, states base
`v1.113.0`, and the provenance line at its re-vendor's parent (`9361b9e^`) names `v1.113.0`: ok. No base
correction is owed.

## 3b and 3c, minors

The line and the minors agree at v1.124.0. The tag's `LibKa0s/LibKa0s.xml` lists 107 files; every file
whose minor moved, by the 3c loop:

| File | v1.124.0 | v1.124.1 |
|---|---|---|
| `WidgetsDragPlace.lua` | `PLACE_MINOR = 1` | `PLACE_MINOR = 2` |
| `Feed.lua` | `"LibKa0s-Feed-1.0", 3` | `"LibKa0s-Feed-1.0", 4` |
| `FeedModel.lua` | `MODEL_MINOR = 5` | `MODEL_MINOR = 6` |
| `FeedRow.lua` | `ROW_MINOR = 4` | `ROW_MINOR = 5` |
| `FeedRowFit.lua` | `FIT_MINOR = 1` | `FIT_MINOR = 2` |
| `FeedInput.lua` | `INPUT_MINOR = 2` | `INPUT_MINOR = 3` |
| `FeedPreview.lua` | `PREVIEW_MINOR = 1` | `PREVIEW_MINOR = 2` |
| `Callout.lua` | `"LibKa0s-Callout-1.0", 6` | `"LibKa0s-Callout-1.0", 7` |

Version keys: Widgets `31.4.7.18.3.8.8.7.3.2.2`, Feed `4.6.5.2.3.2`, Callout `7.1.1.6`. No file is added
or removed, and no `NEEDS_*` floor rises. No consumer file is behind: no cross-major skew.

## 3d, diffs

Before the copy, `diff -rq --strip-trailing-cr <extract>/LibKa0s libs/LibKa0s` shows exactly the eight
files above as differing, plus `Only in <extract>/LibKa0s/media/` lines for the undeclared icons and
sounds. `diff -rq <extract>/testkit tests/_kit` is empty.

## 3e, consumption

`grep -rnoE 'LibStub\("LibKa0s-[A-Za-z]+-1\.0", true\)'` outside `libs/` and `tests/`: Combat Trail looks
up Callout (`core/CalloutSetup.lua:33`, `core/Database.lua:7`) and Widgets (`core/WidgetsSetup.lua:24`).
It does not look up Feed, and it builds no place spec. The Feed files ride along.

## 3f, kit

`grep -n 'Kit.VERSION'`: revision 68 in both the extract and `tests/_kit/framework.lua`. The kit does not
move. Both payloads are still copied whole together.

## 3g, contract

Read `docs/api/Callout/version-6.1.1.6-docs.md` against `version-7.1.1.6-docs.md` and
`docs/api/Widgets/version-31.4.7.18.3.8.8.7.3.2.1-docs.md` against `version-31.4.7.18.3.8.8.7.3.2.2-docs.md`
at the tag. Each new block says no member, field or default changes and that a consumer owes nothing at
its re-vendor: the private `finite` reader asks `issecretvalue` before it compares. Feed is not consumed.

**Blockers:** none.

## 3h, span

The 3h listing (`vendored.txt` minus `recorded.txt`) is empty: every tag this addon vendored has a
bundle. No span bundle is written.

## 3i and 3j, icons

`grep -n 'LibKa0s icons:' CLAUDE.md`: line 62, the next non-blank line under the provenance line, kept
unchanged, with the sound declaration on line 63. `grep -rn "media/icons\|lib.ICONS\|\.ICONS)" tests`
finds `tests/test_hud_race_button.lua:260` and `tests/test_log_window.lua:94`, which open declared names
only. No blocker.

## Re-pins

No test pins an exact minor or version key of Widgets, WidgetsDragPlace, Feed or Callout; the minor
mentions in `tests/test_callout_settings.lua` are history comments. The doc lines that state the bundled
version as current are `CLAUDE.md:54` (the archive sentence) and `CLAUDE.md:61` (the provenance line).
