Delta: LibKa0s v1.129.0 -> v1.130.0

# 01 Delta

Combat Trail, branch `feat/2026-12-09-addon-polish`, the LibKa0s re-vendor of the cross-repo run
Ka0sAddonsCommonTasks `docs/2026-12-09-ADDON_POLISH/` (P4 follow-up). The run is unattended: this is
`/dev-copilot:wow-revendor-libka0s` (dev-copilot 2.13.1), and the run lead's rulings stand in for the
interview. Adopt every candidate `GAPS.md` names for Combat Trail in a consumer list, plus any other
candidate whose value clearly beats its cost. Decline the rest with a reason here, and file no GitHub
issue. The tag was read only through
`git -C ../LibKa0s archive v1.130.0 LibKa0s testkit tools`. Written before the copy.

## Base and tag

- `grep -n '[Bb]undles' CLAUDE.md` before the copy: line 63, `Bundles [LibKa0s](...) v1.129.0 (MIT).`
- The last payload commit, `git log -1 --format=%H -- libs/LibKa0s tests/_kit`, is `10c6dcf`
  (RV-CombatTrail + CT-21), and its `CLAUDE.md` names `v1.129.0`. The `CLAUDE.md` commits since leave
  the line alone. The two agree.
- `diff -rq` of the v1.129.0 extract against `libs/LibKa0s` shows only `Only in <extract>/LibKa0s/media/`
  lines for the undeclared icons and sounds. Against `tests/_kit` it shows nothing, so the line and the
  bytes agree.
- New tag: `v1.130.0`. `git -C ../LibKa0s rev-parse v1.130.0^{commit}` gives
  `b59690cd5dcdf1deed01df0997fbddc4c52e5d52`. It is the newest tag (`git tag --sort=-v:refname | head -1`)
  and it is pushed (`git -C ../LibKa0s ls-remote --tags origin v1.130.0` answers `aef8b29`).
- `git -C ../LibKa0s log --oneline v1.129.0..v1.130.0`: 26 commits (LG-01 to LG-13 and the release).
- `git -C ../LibKa0s diff --stat v1.129.0 v1.130.0 -- LibKa0s testkit`: 18 files, +506 / -82.

Step 0 pre-flight for this addon: the newest single-tag bundle, `2026-12-08-v1.129.0`, states base
`v1.124.1`. The provenance line at its re-vendor's parent (`10c6dcf^`) names `v1.124.1`, so it is ok and
no base correction is owed. The pre-flight ran for this addon only, not the whole roster.

## 3b and 3c, minors

The line and the minors agree at v1.129.0. These are the files whose minor moved, read from the tag's
`LibKa0s.xml` with `grep -hoE 'local (MAJOR, )?[A-Z_]*MINOR *= *("[^"]+", *)?[0-9]+'`. The other 102
files are unchanged.

| File | v1.129.0 | v1.130.0 |
|---|---|---|
| Callout.lua | 7 | 8 |
| WaypointArrow.lua | 3 | 4 |
| Options.lua | 40 | 41 |
| OptionsWidgets.lua | 47 | 48 |
| OptionsFlow.lua | 3 | 4 |
| OptionsHeader.lua | 1 | 2 |
| OptionsCompose.lua | 21 | 22 |
| OptionsComposeMaster.lua | 1 | 2 |
| Sim.lua | 7 | 8 |
| SimPanel.lua | 12 | 13 |
| SimPanelRender.lua | 5 | 6 |

`Schema.lua` and `SimTimeline.lua` change in comments only, so their minors stay. No file goes
backwards, so there is no cross-major skew. No file is new and no major is new.

## 3d, diffs

Before the copy, the content diff (`diff -rq --strip-trailing-cr`) against the v1.130.0 extract shows
the thirteen library files above plus `Schema.lua` and `SimTimeline.lua`, the kit's `README.md`,
`framework.lua`, `prose_lists.lua`, `prose_selftests.lua` and `secrets.lua`, and the undeclared icons
and sounds. Nothing is `Only in` the addon's `libs/LibKa0s` or `tests/_kit`, so no file is deleted.
The working tree checks out CRLF (`git check-attr eol` answers `crlf` for both payloads), and so does
the extract. The byte diff reads the same files as the content diff.

## 3e, consumption

`grep -rnoE 'LibStub\("LibKa0s-[A-Za-z]+-1\.0", true\)' . --include='*.lua' --exclude-dir=libs
--exclude-dir=tests` finds 20 majors: Bus, Callout, Charts, Compat, Core, DebugLog, Env, Launcher,
Lifecycle, Media, Options, Perf, Pool, Schema, Sim, Skin, Slash, Toast, Tooltip and Widgets. That is
the same set as at v1.129.0. WaypointArrow has no lookup here, so its minor 4 does not reach this addon.

## 3f, kit

`Kit.VERSION` goes from 72 to 73 (`grep -n 'Kit.VERSION' testkit/framework.lua
tests/_kit/framework.lua`). Both payloads move together in one commit, which is the pairing rule. No kit
file is new, and `testkit/inventory.lua` is byte-identical between the two tags (same md5), so
`tests/run.lua` owes no new kit suite.

## 3g, contract delta

These are the moved majors this addon consumes: Callout (8), Options (Options 41, Widgets 48, Flow 4,
Header 2, Compose 22, ComposeMaster 2) and Sim (Sim 8, SimPanel 13, SimPanelRender 6). The documents
read were:

- `docs/api/Options/version-40.5.47.3.7.2.9.18.3.1.4.21.1.13.7.5.8.8.12.2.1.2.5.2-docs.md`, whose row 16
  is `Superseded by` the
  `version-41.5.48.4.7.2.9.18.3.2.4.22.2.13.7.5.8.8.12.2.1.2.5.2-docs.md` document.
- `docs/api/Callout/version-7.1.1.7-docs.md`, whose row 15 is `Superseded by` version 8.1.1.7.
- `docs/api/Sim/version-8.3.13.6-docs.md`.

Every entry in the tag's `CHANGELOG.md` v1.130.0 block says a consumer owes "nothing" or "nothing unless
it adopts", apart from two. Those two contract changes sit under surfaces whose signature did not move,
and both reach this addon:

1. **OptionsComposeMaster minor 2: the composed Test mode row declares `default = false`** (Options 41
   document, lines 87-92). Combat Trail passes `testModePath = "general.testMode"`
   (`settings/General.lua:62`), and Reset all settings walks the session rows
   (`settings/OptionsSetup.lua:8-11`, `vetoedFromResetAll` keeps a `sessionOnly` row in), so from this tag
   the reset calls the row's bound set with `false`. That set is `NS.SetTestMode(on)`
   (`core/CombatTrail.lua:235-237`). Its off arm is `Preview.Stop()`, which returns false and prints
   nothing when no preview runs (`modules/Preview.lua:470-471`). So set(false) while off already does
   nothing, and the reset is safe on the copy. One edge: while a simulation runs, `NS.IsTestMode()` is
   false, but `Preview.Stop()` would end the simulation. On the reset path that does no harm, because
   the Sim mode row's own `default = false` ends the simulation in the same reset. That is not a blocker.
   Making the set fully value-based is part of the G-11 candidate (02).
2. **OptionsFlow minor 4: an unsubsectioned row after a subsection is reported through
   `geterrorhandler`** (Options 41 document, lines 20-22). A page carrying such a row raises a Lua error
   report when opened. The kit's mocks define no `geterrorhandler`, so no headless suite can see the
   report unless it installs one, and `tests/test_settings.lua:31-39` opens only the first tab of each
   page. Checked before the copy, in a scratch copy of the repo carrying the v1.130.0 payload: a probe
   suite that installs a recording handler, opens every page and selects each of its tabs found no
   report on Retail. The same probe went red, naming the row, with one row planted after History >
   Recording filters > Content to store, so it is falsifiable. The probe lands in the re-vendor commit
   as `tests/test_flow_report.lua`, so it keeps holding after the copy and on WoW Forever.

Callout minor 8, Options minor 41 (`O.RefuseInCombat`), OptionsWidgets 48, OptionsHeader 2,
OptionsCompose 22 and Sim 8 are additive: each is a new opt-in field or member, and nothing moves for a
host that passes none.

`grep -rn '__Attach[A-Za-z]*'` outside `libs/` and `_kit/` finds no host-supplied seam.

### Blockers

None. The two contract changes above leave Combat Trail correct on the copy, as the dry run showed.
`grep -rnE 'MODULES|KIT_VERSION|Kit\.VERSION|MINOR' tests --include='*.lua'` outside `_kit` finds only a
comment (`tests/test_disabled.lua:86`), so no suite pins a moved minor or kit 72. `tests/run.lua` and
`tests/perf.lua` read `LIB_FILES` from `LibKa0s.xml`. No Skin, Widgets or Toast file moves, so the
Skin facade (`core/SkinSetup.lua`) and the stubs `tests/test_surface_parity.lua` checks owe nothing.

The dry run used a scratch copy of the repo, its `.git` included, with both payloads copied from the
extract, the provenance line rolled and the tag's `tools/prune-icons.lua` run. Its results:
`lua tests/run.lua` 1952 passed, 0 failed, 1 skipped; `KA0S_KIT_CLIENT=forever` 1942 passed, 0 failed,
1 skipped; `luacheck .` 0/0 in 227 files. The extra case on each profile is the kit's own.

## 3h, unrecorded tags

The listing, run before the copy, found these tags vendored since the horizon (2026-11-13): `v1.96.0
v1.98.0 v1.100.0 v1.102.0 v1.105.0 v1.106.0 v1.107.0 v1.108.0 v1.109.0 v1.111.0 v1.112.0 v1.113.0
v1.124.0 v1.124.1 v1.129.0`. The recorded list is the same. None is unrecorded, so no span bundle is
owed.

## 3i, icon declaration

`grep -n 'LibKa0s icons:' CLAUDE.md` finds line 64, the next non-blank line under the provenance line.
It is kept as it stands, and so is the sound declaration on line 65. No candidate adopted in this run
draws a new catalog name: the call-out's tag line and the toast's tag are text.

## 3j, tests that assume the whole icon folder

`grep -rn "media/icons\|lib.ICONS\|\.ICONS)" tests` (outside `_kit`) finds
`tests/test_hud_race_button.lua:260` and `tests/test_log_window.lua:94`. Both open only declared icons,
so neither is a blocker.

`grep -rn '__releaseChrome'` outside `libs/` and `_kit/` finds nothing. The README's `## Credits` names
Open Iconic and Phosphor, and the declaration still ships both sets and no `gi:` mark, so the credits
stay as they are.
