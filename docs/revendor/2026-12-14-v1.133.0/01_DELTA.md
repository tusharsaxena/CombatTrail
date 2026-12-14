Delta: LibKa0s v1.132.0 -> v1.133.0

# 01 Delta

Combat Trail, branch `feat/2026-12-13-issue-batch`, item RV133-CT of Ka0sAddonsCommonTasks
`docs/2026-12-13-ISSUE_BATCH/M6_MINIMIZE_ROLLOUT.md`. The run is unattended: this is
`/dev-copilot:wow-revendor-libka0s` (dev-copilot 2.30.0) with no owner interview, and the run lead
decides on the owner's behalf. The tag was read only through
`git -C ../LibKa0s archive v1.133.0 LibKa0s testkit tools`.

## Base and tag

- `grep -n '[Bb]undles' CLAUDE.md` before the copy: line 63, `Bundles [LibKa0s](...) v1.132.0 (MIT).`
- The last payload commit, `git log -1 --format=%H -- libs/LibKa0s tests/_kit`, is `5f72a7f`
  (`RV-CT: re-vendor LibKa0s v1.132.0`). Its `CLAUDE.md` names `v1.132.0`. The two agree.
- New tag: `v1.133.0`, `git -C ../LibKa0s rev-parse v1.133.0^{commit}` =
  `07813e5006e18e56826eed6df0fd66d6e4dc1540`, the newest tag. It is a **local** tag, pushed at the
  run's finalize. This is not a refresh: the provenance line named v1.132.0.
- `git -C ../LibKa0s log --oneline v1.132.0..v1.133.0`: four commits, all LK-139 (`183b1cdf`
  characterization, `cd765532` the fold, `39231f1e` the version, `07813e50` the release record).
- `git -C ../LibKa0s diff --stat v1.132.0 v1.133.0 -- LibKa0s testkit`: one file,
  `LibKa0s/DebugLogWindow.lua`, 93 insertions and 10 deletions.

Step 0 pre-flight for this addon: the newest single-tag bundle, `2026-12-13-v1.132.0`, states base
`v1.131.1`. The provenance line at its re-vendor's parent (`5f72a7f^`) names `v1.131.1`, so it is ok and
no base correction is owed.

## 3b and 3c, minors

The line and the minors agree at v1.132.0. The per-file loop over the tag's `LibKa0s.xml` prints one
file:

| File | Old | New |
|---|---|---|
| `DebugLogWindow.lua` | `WINDOW_MINOR` 5 | 6 |

No file is added or removed, no major is new and no `NEEDS_*` floor rises. No cross-major skew.

## 3d, diffs

Before the copy the content diff shows `DebugLogWindow.lua` only, plus `Only in <extract>/LibKa0s/media/`
lines for the undeclared icons and sounds. After the copy, and before the prune,
`diff -r --strip-trailing-cr` of both payloads is empty. Nothing is `Only in` the addon.

## 3e, consumption

`LibKa0s-DebugLog-1.0` is looked up in `core/DebugLogSetup.lua:6`, so the moved file reaches this
addon: the `/ct` debug console.

## 3f, kit

`Kit.VERSION` stays 75 on both sides. The two payloads are still copied together, by the pairing rule.

## 3g, contract delta

**DebugLogWindow 6** (LK-139): the console's title bar reads Copy, Clear, minimize, settings, close, and
one `W.Fold` folds it to its title bar for the session (no stored state). No host member is called and
no signature moves. `grep -rn "titleBarOffsets\|DebugLogWindow\|minimizeButton" tests --include='*.lua'`
outside `_kit` finds nothing, so no suite here pins the console's title-bar order, offsets, minimum
width or minor.

**Blockers:** none.

## 3h, span

No tag was vendored without a bundle (v1.132.0 has `2026-12-13-v1.132.0/`). No span bundle.

## 3i, icons

The console's minimize mark is library-drawn: `minimise` (expanded face) and `expand` (folded face),
both Open Iconic. The declaration gains both names (30 names), still the next non-blank line under the
provenance line, so the prune keeps their art; without them the console's new mark would draw blank.
The prune: `kept 33 file(s), removed 5809` for icons and `kept 362 file(s), removed 0` for sounds. No
name was refused. The README's credits are unchanged: Open Iconic is already credited, and no set was
added or removed.

`minimise` is the library's catalog key, British-spelled, and the kit's US-English gate reddened on
`CLAUDE.md`'s declaration. `tests/prose_waivers.lua` waives `minimis` for `CLAUDE.md` alone, as Multi
Meters and Drop Watcher already do, with the reason beside it.

## 3j, tests that assume the whole icon folder

`grep -rn "media/icons\|lib.ICONS\|\.ICONS)" tests --include='*.lua' | grep -v '/_kit/'`: the same two
declared-icon reads as at v1.132.0 (`test_hud_race_button.lua`, `test_log_window.lua`). Not blockers.
