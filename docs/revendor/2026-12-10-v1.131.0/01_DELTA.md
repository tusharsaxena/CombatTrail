Delta: LibKa0s v1.130.1 -> v1.131.0

# 01 Delta

Combat Trail, branch `feat/2026-12-10-perf-findings`, item PF-RV-CT of Ka0sAddonsCommonTasks
`docs/2026-12-10-PERF_FINDINGS_REMEDIATION/`. The run is unattended: this is
`/dev-copilot:wow-revendor-libka0s` (dev-copilot 2.14.0), and the run lead decides on the owner's
behalf. The tag was read only through `git -C ../LibKa0s archive v1.131.0 LibKa0s testkit tools`.
Written before the copy.

## Base and tag

- `grep -n '[Bb]undles' CLAUDE.md` before the copy: line 63, `Bundles [LibKa0s](...) v1.130.1 (MIT).`
- The last payload commit, `git log -1 --format=%H -- libs/LibKa0s tests/_kit`, is `c1159de`
  (`SF: fix the uncommitted LibKa0s v1.130.1 re-vendor (SF-RV)`). Its `CLAUDE.md` names `v1.130.1` and
  its parent's names `v1.130.0`. The two agree.
- `diff -rq` of the v1.130.1 extract against `libs/LibKa0s` shows only `Only in <extract>/LibKa0s/media/`
  lines for the undeclared icons and sounds; against `tests/_kit` it shows nothing. The line and the
  bytes agree.
- New tag: `v1.131.0`, `git -C ../LibKa0s rev-parse v1.131.0^{commit}` =
  `1eb4f011f3516287353c85ff3c6eb09327ed5569`. It is the newest tag
  (`git -C ../LibKa0s tag --sort=-v:refname | head -1`). It is a **local** tag:
  `git -C ../LibKa0s ls-remote --tags origin v1.131.0` prints nothing. The run pushes it at finalize.
  This is not a refresh: the provenance line names v1.130.1, not v1.131.0.
- `git -C ../LibKa0s log --oneline v1.130.1..v1.131.0`: seven commits, `247cee3e` (PF-LK-01),
  `075790de` and `7b1687f1` (PF-LK-02), `75db4188` and `889da520` (PF-LK-04), `034cfdcb` and
  `1eb4f011` (PF-LK-03, the release and its record).
- `git -C ../LibKa0s diff --stat v1.130.1 v1.131.0 -- LibKa0s testkit`: four library files,
  `OptionsSkinPicker.lua`, `OptionsSkinPickerQueue.lua`, `Perf.lua` and `TooltipBlock.lua`. Nothing
  under `testkit/` moved.

Step 0 pre-flight for this addon: the newest single-tag bundle, `2026-12-10-v1.130.1`, states base
`v1.130.0`. The provenance line at its re-vendor's parent (`c1159de^`) names `v1.130.0`, so it is ok and
no base correction is owed. The pre-flight ran for this addon only, not the whole roster.

## 3b and 3c, minors

The line and the minors agree at v1.130.1. The per-file loop over the tag's `LibKa0s.xml`
(`grep -hoE 'local (MAJOR, )?[A-Z_]*MINOR *= *("[^"]+", *)?[0-9]+'` on each side) prints four files:

| File | Old | New |
|---|---|---|
| `TooltipBlock.lua` | `LibKa0s-TooltipBlock-1.0` 2 | 3 |
| `OptionsSkinPicker.lua` | `PICKER_MINOR` 12 | 13 |
| `OptionsSkinPickerQueue.lua` | `QUEUE_MINOR` 2 | 3 |
| `Perf.lua` | `LibKa0s-Perf-1.0` 17 | 18 |

No file is new, no major is new, and no `NEEDS_*` floor rises (the tag's `CHANGELOG.md` v1.131.0
block). The addon is behind on no file, so there is no cross-major skew.

## 3d, diffs

Before the copy, `diff -rq --strip-trailing-cr` and `diff -rq` of the v1.131.0 extract's `LibKa0s/`
against `libs/LibKa0s` show the four files above plus the `Only in <extract>/LibKa0s/media/` lines for
the undeclared icons and sounds. Against `tests/_kit` both diffs are empty. Nothing is `Only in` the
addon, so no file is deleted.

## 3e, consumption

`grep -rnoE 'LibStub\("LibKa0s-[A-Za-z]+-1\.0", true\)' . --include='*.lua' --exclude-dir=libs
--exclude-dir=tests` finds the same 20 majors as at v1.130.1: Bus, Callout, Charts, Compat, Core,
DebugLog, Env, Launcher, Lifecycle, Media, Options, Perf, Pool, Schema, Sim, Skin, Slash, Toast, Tooltip
and Widgets. Of the moved majors, Combat Trail consumes Perf (`core/PerfSetup.lua:5`) and Options (the
first-run skin picker, `core/SkinSetup.lua`). It does not consume TooltipBlock
(`grep -rn TooltipBlock --include='*.lua' . --exclude-dir=libs --exclude-dir=_kit` finds nothing).

## 3f, kit

`Kit.VERSION` is 74 on both sides (`grep -n 'Kit.VERSION' testkit/framework.lua
tests/_kit/framework.lua`). Both payloads still move together in one commit, which is the pairing rule.

## 3g, contract delta

- **Perf 18** (`CHANGELOG.md` v1.131.0, PF-LK-01): an empty bucket table prints `(no bucket fired)`
  under its header. No member moves. A host suite that pins an empty capture's report line count counts
  one more. `grep -rn 'no bucket fired\|MODULES.Perf' tests --include='*.lua'` outside `_kit` finds
  nothing; the gate after the copy is the check.
- **OptionsSkinPicker 13 / OptionsSkinPickerQueue 3** (PF-LK-04): a player's close of the skin picker
  (close control, Escape, Apply, the gear, Apply to all) settles a store whose `spec.get` answers no skin
  on `Skin:DefaultSkin()`, applied and written through `spec.set`; `O.HideSkinPicker` (the host's own
  close) settles nothing. Combat Trail's host members: `get = NS.SkinChoice`
  (`core/SkinSetup.lua:377-380`) always answers a skin, the stored `skin.skin` else `NS.DEFAULT_SKIN`,
  and the profile default is `skin = NS.DEFAULT_SKIN` (`defaults/Profile.lua:373`), where
  `NS.DEFAULT_SKIN = Skin:DefaultSkin()` (`core/SkinSetup.lua:90`). So a new profile's store already
  holds the client default, the settle is a no-op here, and a close already wore WoW Forever on Forever
  and Ka0s Default on Retail. `set = NS.WriteSkinChoice` takes `(source, skin)` as the settle calls it.
  `grep -rn 'MODULES.OptionsSkinPicker' tests --include='*.lua'` outside `_kit` finds no pin.
- **TooltipBlock 3** (PF-LK-02): not consumed.

`grep -rn '__Attach[A-Za-z]*'` outside `libs/` and `_kit/` finds no host-supplied seam.

### Blockers

None.

## 3h, unrecorded tags

The listing, run before the copy from the horizon 2026-11-13, finds every vendored tag recorded.
`grep -vxF -f recorded.txt vendored.txt` prints nothing, so no span bundle is owed.

## 3i, icon declaration

`grep -n 'LibKa0s icons:' CLAUDE.md` finds line 64, the next non-blank line under the provenance line.
It is kept as it stands (28 names), and so is the sound declaration on line 65 (8 packs). The provenance
sentence ends its line, so there is no split. The tag's `docs/releasing.md` and `CHANGELOG.md` v1.131.0
block add no library-drawn icon, and no candidate draws a new catalog name.

## 3j, tests that assume the whole icon folder

`grep -rn "media/icons\|lib.ICONS\|\.ICONS)" tests --include='*.lua'` (outside `_kit`) finds
`tests/test_hud_race_button.lua:260` and `tests/test_log_window.lua:94`, the same two as at v1.130.1.
Both open only declared icons, so neither is a blocker.

`grep -rn '__releaseChrome'` outside `libs/` and `_kit/` finds nothing. The README's `## Credits` names
Open Iconic and Phosphor, and the declaration still ships both sets and no `gi:` mark, so the credits
stay as they are.
