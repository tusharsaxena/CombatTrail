Delta: LibKa0s v1.130.0 -> v1.130.1

# 01 Delta

Combat Trail, branch `feat/2026-12-10-side-findings`, the LibKa0s re-vendor that follows the library's
side-finding release (KickCD's KC-AT-1 of Ka0sAddonsCommonTasks `docs/2026-12-09-ADDON_POLISH/`). The
run is unattended: this is `/dev-copilot:wow-revendor-libka0s` (dev-copilot 2.13.1), and the run lead
decides on the owner's behalf. The tag was read only through
`git -C ../LibKa0s archive v1.130.1 LibKa0s testkit tools`. Written before the copy.

## Base and tag

- `grep -n '[Bb]undles' CLAUDE.md` before the copy: line 63, `Bundles [LibKa0s](...) v1.130.0 (MIT).`
- The last payload commit, `git log -1 --format=%H -- libs/LibKa0s tests/_kit`, is `3050751`
  (`LG: re-vendor LibKa0s v1.130.0`), and its `CLAUDE.md` names `v1.130.0`. The `CLAUDE.md` commits since
  (`git log --format='%h %s' 3050751..HEAD -- CLAUDE.md`) leave the line alone. The two agree.
- `diff -rq --strip-trailing-cr` of the v1.130.0 extract against `libs/LibKa0s` shows only
  `Only in <extract>/LibKa0s/media/` lines for the undeclared icons and sounds. Against `tests/_kit` it
  shows nothing. The line and the bytes agree.
- New tag: `v1.130.1`. `git -C ../LibKa0s rev-parse v1.130.1^{commit}` gives
  `0fb3ee3e35220c558afd061c5e8a4dbe7adccf51`. It is the newest tag
  (`git -C ../LibKa0s tag --sort=-v:refname | head -1`) and it is pushed
  (`git -C ../LibKa0s ls-remote --tags origin v1.130.1` answers the tag object `871239e8`).
- `git -C ../LibKa0s log --oneline v1.130.0..v1.130.1`: three commits, `67f4cb8f` (kit revision 74),
  `8fbfb952` (the release) and `0fb3ee3e` (its release record).
- `git -C ../LibKa0s diff --stat v1.130.0 v1.130.1 -- LibKa0s testkit`: three kit files,
  `testkit/README.md`, `testkit/framework.lua` and `testkit/run-automated-tests.sh`. Nothing under
  `LibKa0s/` moved.

Step 0 pre-flight for this addon: the newest single-tag bundle, `2026-12-09-v1.130.0`, states base
`v1.129.0`. The provenance line at its re-vendor's parent (`3050751^`) names `v1.129.0`, so it is ok and
no base correction is owed. The pre-flight ran for this addon only, not the whole roster.

## 3b and 3c, minors

The line and the minors agree at v1.130.0. The per-file loop over the tag's `LibKa0s.xml` (113 files,
`grep -hoE 'local (MAJOR, )?[A-Z_]*MINOR *= *("[^"]+", *)?[0-9]+'` on each side) prints no file whose
constant differs. No minor moves, no file is new, no major is new, and no `NEEDS_*` floor rises (the
tag's `CHANGELOG.md` v1.130.1 block: "every file at its v1.130.0 minor"). There is no cross-major skew.

## 3d, diffs

Before the copy:

- `diff -rq --strip-trailing-cr` and `diff -rq` of the v1.130.1 extract's `LibKa0s/` against
  `libs/LibKa0s` both show only the `Only in <extract>/LibKa0s/media/` lines for the undeclared icons
  and sounds. The library payload is already the tag's.
- Against `tests/_kit`, both the content and the byte diff show the same three files:
  `README.md`, `framework.lua` and `run-automated-tests.sh`. Nothing is `Only in` the addon, so no file
  is deleted.

`git check-attr eol` answers `crlf` for `libs/LibKa0s/Core.lua` and `tests/_kit/framework.lua`, and `lf`
for `tests/_kit/run-automated-tests.sh` (the `*.sh` shebang carve-out). The extract matches: 977 CR
bytes in `testkit/framework.lua`, none in `testkit/run-automated-tests.sh`.

## 3e, consumption

`grep -rnoE 'LibStub\("LibKa0s-[A-Za-z]+-1\.0", true\)' . --include='*.lua' --exclude-dir=libs
--exclude-dir=tests` finds the same 20 majors as at v1.130.0: Bus, Callout, Charts, Compat, Core,
DebugLog, Env, Launcher, Lifecycle, Media, Options, Perf, Pool, Schema, Sim, Skin, Slash, Toast, Tooltip
and Widgets. None of them moved.

## 3f, kit

`Kit.VERSION` goes from 73 to 74 (`grep -n 'Kit.VERSION =' testkit/framework.lua
tests/_kit/framework.lua`). Both payloads move together in one commit, which is the pairing rule; the
library half is byte-identical, so in practice only `tests/_kit/` changes. No kit file is added or
removed and no kit suite is renamed (testkit `version-74-docs.md`, "No file is added or removed, no kit
suite is added, removed or renamed, and no public member moves"), so `tests/run.lua` owes nothing.

## 3g, contract delta

No major this addon consumes moved a minor, so no API document is read for a contract change. The one
change in range is the kit runner's perf-row predicate (testkit `version-74-docs.md`, *What changed*):
a five-column row is counted and tabled exactly as before, and a five-column table renders byte for
byte as before. Combat Trail's `tests/perf.lua` prints the five-column table (its last run recorded
**9 scenarios**, `docs/automated-tests/RESULTS.md:63`), so nothing it records changes.

`grep -rnE 'KIT_VERSION|Kit\.VERSION' tests --include='*.lua'` outside `_kit` finds nothing, so no
suite pins kit 73. `grep -rn '__Attach[A-Za-z]*'` outside `libs/` and `_kit/` finds no host-supplied
seam.

### Blockers

None.

## 3h, unrecorded tags

The listing, run before the copy, found these tags vendored since the horizon (2026-11-13): `v1.96.0
v1.98.0 v1.100.0 v1.102.0 v1.105.0 v1.106.0 v1.107.0 v1.108.0 v1.109.0 v1.111.0 v1.112.0 v1.113.0
v1.124.0 v1.124.1 v1.129.0 v1.130.0`. The recorded list is the same. None is unrecorded, so no span
bundle is owed.

## 3i, icon declaration

`grep -n 'LibKa0s icons:' CLAUDE.md` finds line 64, the next non-blank line under the provenance line.
It is kept as it stands (28 names), and so is the sound declaration on line 65 (8 packs). The provenance
sentence ends its line, so there is no split. No candidate draws a new catalog name.

## 3j, tests that assume the whole icon folder

`grep -rn "media/icons\|lib.ICONS\|\.ICONS)" tests --include='*.lua'` (outside `_kit`) finds
`tests/test_hud_race_button.lua:260` and `tests/test_log_window.lua:94`, the same two as at v1.130.0.
Both open only declared icons, so neither is a blocker.

`grep -rn '__releaseChrome'` outside `libs/` and `_kit/` finds nothing. The README's `## Credits` names
Open Iconic and Phosphor, and the declaration still ships both sets and no `gi:` mark, so the credits
stay as they are.
