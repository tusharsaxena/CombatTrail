Delta: LibKa0s v1.131.1 -> v1.132.0

# 01 Delta

Combat Trail, branch `feat/2026-12-13-issue-batch`, item RV-CT of Ka0sAddonsCommonTasks
`docs/2026-12-13-ISSUE_BATCH/`. The run is unattended: this is `/dev-copilot:wow-revendor-libka0s`
(dev-copilot 2.30.0), and the run lead decides on the owner's behalf. The tag was read only through
`git -C ../LibKa0s archive v1.132.0 LibKa0s testkit tools`. The copy itself is `5f72a7f`.

## Base and tag

- `grep -n '[Bb]undles' CLAUDE.md` before the copy: line 63, `Bundles [LibKa0s](...) v1.131.1 (MIT).`
- The last payload commit, `git log -1 --format=%H -- libs/LibKa0s tests/_kit`, is `b500144`
  (`RV-1311: re-vendor LibKa0s v1.131.1`). Its `CLAUDE.md` names `v1.131.1`. The two agree.
- `diff -rq` of the v1.131.1 extract against `libs/LibKa0s` shows only `Only in <extract>/LibKa0s/media/`
  lines for the undeclared icons and sounds; against `tests/_kit` it shows nothing. The line and the
  bytes agree.
- New tag: `v1.132.0`, `git -C ../LibKa0s rev-parse v1.132.0^{commit}` =
  `0c70eaf47139ce59d4ed36f63caaec8042ac532a`, the newest tag. It is a **local** tag, pushed at the
  run's finalize. This is not a refresh: the provenance line named v1.131.1.
- `git -C ../LibKa0s log --oneline v1.131.1..v1.132.0`: ten commits, LK-138 (`173ca1e1`), LK-137
  (`a5e713a3`), LK-136 (`b517dfd6`), LK-135 (`3f6c5604`), LK-FP (`8a432870`), LK-TABS (`534096c5`),
  LK-EUI (`05ef2fc2`), LK-REV (`af5e44a2`) and LK-TAG (`9371f3da`, `0c70eaf4`).
- `git -C ../LibKa0s diff --stat v1.131.1 v1.132.0 -- LibKa0s testkit`: eight library files (one new)
  and three kit files (one new), 1047 insertions and 29 deletions.

Step 0 pre-flight for this addon: the newest single-tag bundle, `2026-12-10-v1.131.0`, states base
`v1.130.1`. The provenance line at its re-vendor's parent (`6262de6^`) names `v1.130.1`, so it is ok and
no base correction is owed. The pre-flight ran for this addon only.

## 3b and 3c, minors

The line and the minors agree at v1.131.1. The per-file loop over the tag's `LibKa0s.xml`
(`grep -hoE 'local (MAJOR, )?[A-Z_]*MINOR *= *("[^"]+", *)?[0-9]+'` on each side) prints seven files:

| File | Old | New |
|---|---|---|
| `SkinEUI.lua` | `EUI_MINOR` 4 | 5 |
| `WidgetsHeader.lua` | `HEADER_MINOR` 4 | 5 |
| `WidgetsFramePick.lua` | (new) | `FRAMEPICK_MINOR` 1 |
| `OptionsTabs.lua` | `TABS_MINOR` 18 | 19 |
| `OptionsComposeMaster.lua` | `MASTER_MINOR` 2 | 3 |
| `Perf.lua` | `LibKa0s-Perf-1.0` 18 | 19 |
| `Sim.lua` | `LibKa0s-Sim-1.0` 8 | 9 |

One file is new (`WidgetsFramePick.lua`, loaded after `WidgetsDragPlace.lua`), no major is new, and no
`NEEDS_*` floor rises (the tag's `CHANGELOG.md` v1.132.0 block). The addon is behind on no file, so there
is no cross-major skew.

## 3d, diffs

Before the copy, the content diff shows the seven files above, `LibKa0s.xml`, `testkit/README.md` and
`testkit/framework.lua`, and `Only in <extract>` for `WidgetsFramePick.lua` and `testkit/real_name.lua`.
Nothing is `Only in` the addon, so no file is deleted. After the copy, and before the prune,
`diff -r --strip-trailing-cr` of both payloads is empty.

## 3e, consumption

`grep -rnoE 'LibStub\("LibKa0s-[A-Za-z]+-1\.0", true\)' . --include='*.lua' --exclude-dir=libs
--exclude-dir=tests` finds the same 20 majors as at v1.131.1: Bus, Callout, Charts, Compat, Core,
DebugLog, Env, Launcher, Lifecycle, Media, Options, Perf, Pool, Schema, Sim, Skin, Slash, Toast, Tooltip
and Widgets. Every moved file belongs to a major Combat Trail consumes (Options, Perf, Sim, Skin,
Widgets).

`tests/run.lua` reads the library's files out of `LibKa0s.xml` (`Loader.xmlFiles`), so
`WidgetsFramePick.lua` loads with no edit to the load list.

## 3f, kit

`Kit.VERSION` 74 -> 75 (`grep -n 'Kit.VERSION' testkit/framework.lua tests/_kit/framework.lua`), with
the new `testkit/real_name.lua` (`Kit.guardRealName`, `Kit.assertNoRealName`, `Kit.REAL_NAME`). Both
payloads move together in one commit, which is the pairing rule.

## 3g, contract delta

- **OptionsComposeMaster 3** (LK-135): `LOCK_PREVIEW_TIP` gains "or your own content". It reaches
  only a host that passes `lockIsPreview`; `grep -rn lockIsPreview --include='*.lua' . --exclude-dir=libs
  --exclude-dir=_kit` finds nothing, and SM-CT-S18 quotes Combat Trail's own tail, which is unchanged.
- **Perf 19** (LK-136): a capture's context leads with a `client:` line and, on WoW Forever, `who:`
  reads `First Surname (Ruleset)`. No suite here counts the context lines or matches `Name-`
  (`grep -rn "who:\|Name-" tests --include='*.lua'` outside `_kit` finds only `test_toast.lua:124`, a
  toast payload's `who` field, not the Perf line). The gate after the copy is the check: green.
- **WidgetsHeader 5** (LK-137): `W.Fold` and a stock minimize mark are additive; `W.HeaderButtons`
  draws as before for a spec with no `minimize`. Combat Trail passes none.
- **OptionsTabs 19, SkinEUI 5, WidgetsFramePick 1, Sim 9**: additive (a `muted` tab field, a checkbox
  `borderInset`, a new widget, three new Sim members).

**Blockers:** none.

## 3h, span

One tag was vendored and never recorded: v1.131.1 (`b500144`). The span bundle
`2026-12-13-v1.131.1-v1.131.1/` records it.

## 3i, icons

The declaration is kept as it was, 28 names, the next non-blank line under the provenance line, and the
sound declaration (eight packs) under it. The prune after the whole copy: `kept 31 file(s), removed
5811` for icons (the catalog the copy brought back, less the declared names and the license files) and
`kept 362 file(s), removed 0` for sounds. No declared name was refused. The README's credits (Open
Iconic and Phosphor, and the voices) are unchanged, since no icon set was added or removed.

## 3j, tests that assume the whole icon folder

`grep -rn "media/icons\|lib.ICONS\|\.ICONS)" tests --include='*.lua' | grep -v '/_kit/'`:
`test_hud_race_button.lua:260` and `test_log_window.lua:94` open declared icons only. Not blockers.
