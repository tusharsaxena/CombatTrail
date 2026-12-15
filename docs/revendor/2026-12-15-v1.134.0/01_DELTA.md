Delta: LibKa0s v1.133.0 -> v1.134.0

# 01 Delta

Combat Trail, branch `feat/2026-12-15-fade-fold-marker`, item FF-1 of Ka0sAddonsCommonTasks
`docs/2026-12-15-FADE_AND_FOLDED_MARKER/` (calls C1 to C8). The run is unattended: this is
`/dev-copilot:wow-revendor-libka0s` (dev-copilot 2.30.0) with no owner interview, and the run's plan
pre-decides the adoption. The tag was read only through
`git -C ../LibKa0s archive v1.134.0 LibKa0s testkit tools`.

## Base and tag

- `grep -n '[Bb]undles' CLAUDE.md` before the copy: line 63, `Bundles [LibKa0s](...) v1.133.0 (MIT).`
- The last payload commit, `git log -1 --format=%H -- libs/LibKa0s tests/_kit`, is `36d8919`
  (`RV133-CT: re-vendor LibKa0s v1.133.0`). Its `CLAUDE.md` names `v1.133.0`. The two agree.
- New tag: `v1.134.0`, `git -C ../LibKa0s rev-parse v1.134.0^{commit}` =
  `a7d4b3a85cb4dc2191262682f8a6e5f29524480c`, the newest tag. It is a **local** tag (call C7), pushed
  at the run's finalize. This is not a refresh: the provenance line named v1.133.0.
- `git -C ../LibKa0s log --oneline v1.133.0..v1.134.0`: LK-FOLD (`dad7f028`), LK-FADE (`0605e005`),
  LK-REV (`c3d7a6a8`), LK-REL (`fda63234`, `c80e28ef`, `a7d4b3a8`), plus the v1.133.0 merge and an
  LK-139 releasing.md line.
- `git -C ../LibKa0s diff --stat v1.133.0 v1.134.0 -- LibKa0s testkit`: 15 files, 932 insertions and
  44 deletions; the new `LibKa0s/WidgetsFade.lua` is 495 of them.

Step 0 pre-flight for this addon: the newest single-tag bundle, `2026-12-14-v1.133.0`, states base
`v1.132.0`. The provenance line at its re-vendor's parent (`36d8919^`) names `v1.132.0`, so it is ok and
no base correction is owed.

## 3b and 3c, minors

The line and the minors agree at v1.133.0. The per-file loop over the tag's `LibKa0s.xml` prints:

| File | Old | New |
|---|---|---|
| `WidgetsFade.lua` | (new) | `FADE_MINOR` 1 |
| `WidgetsHeader.lua` | `HEADER_MINOR` 5 | 6 |
| `WidgetsCopyWindow.lua` | `COPY_MINOR` 8 | 9 |
| `OptionsAppearance.lua` | `APPEARANCE_MINOR` 8 | 9 |
| `OptionsSkinPicker.lua` | `PICKER_MINOR` 13 | 14 |
| `DebugLog.lua` | 24 | 25 |
| `ExportWindow.lua` | `WINDOW_MINOR` 1 | 2 |
| `PerfPanel.lua` | `PANEL_MINOR` 14 | 15 |
| `SimPanelRender.lua` | `RENDER_MINOR` 7 | 8 |
| `IconBrowser.lua` | `BROWSER_MINOR` 4 | 5 |
| `WaypointArrow.lua` | 4 | 5 |

One file is added (`WidgetsFade.lua`, listed in the tag's `LibKa0s.xml`), none removed, no major is new
and no `NEEDS_*` floor rises. No cross-major skew.

## 3d, diffs

Before the copy the content diff shows the eleven files above plus `LibKa0s.xml`, and in the kit
`README.md`, `framework.lua` and `mock_base.lua`, plus `Only in <extract>/LibKa0s/media/` lines for the
undeclared icons and sounds. After the copy, and before the prune, `diff -r --strip-trailing-cr` of both
payloads is empty. Nothing is `Only in` the addon.

## 3e, consumption

The moved files reach this addon through `LibKa0s-Widgets-1.0` (`core/WidgetsSetup.lua:24`: the fader
and the fold), `LibKa0s-Options-1.0` (`settings/OptionsSetup.lua:13`: FadeRows),
`LibKa0s-DebugLog-1.0` (`core/DebugLogSetup.lua:6`: the console now fades), `LibKa0s-Perf-1.0`
(`core/PerfSetup.lua:5`: the perf panel) and `LibKa0s-Sim-1.0` (`core/SimSetup.lua:8`: the sim step
panel). `ExportWindow`, `IconBrowser` and `WaypointArrow` load but this addon opens none of them.

## 3f, kit

`Kit.VERSION` 75 -> 76: `mock_base` sets `LIBKA0S_FADE_MODE = "instant"`, so every fade ends inside its
call headless. No suite here pins `KIT_VERSION` or a moved `MODULES` minor. The two payloads are still
copied together, by the pairing rule.

## 3g, contract delta

**Library windows answer a logical shown state.** The debug console (`D:IsShown()`), the perf panel and
the sim step panel (`IsPanelShown`) and the copy and export windows now fade, and their shown reads are
false from the start of a fade-out. The host sites that read one: `core/PerfSetup.lua:63` (opens the
console when it is not shown: a logical read is the right one) and nothing else
(`grep -rn "IsPanelShown\|DebugLog.*IsShown\|D:IsShown" core modules settings`). Headless the fade is
instant, so no suite sees a difference.

**WidgetsHeader 6:** `W.Fold` gains `spec.marker`; an existing fold with no marker is unchanged. Its
adoption is FF-3.

**Blockers:** none.

## 3h, span

No tag was vendored without a bundle (v1.133.0 has `2026-12-14-v1.133.0/`). No span bundle.

## 3i, icons

The fade and the marker draw no art. The declaration stays the same 30 names, the next non-blank line
under the provenance line. The prune: `kept 33 file(s), removed 5809` for icons and `kept 362 file(s),
removed 0` for sounds. No name was refused. The README's credits are unchanged.

## 3j, tests that assume the whole icon folder

`grep -rn "media/icons\|lib.ICONS\|\.ICONS)" tests --include='*.lua' | grep -v '/_kit/'`: the same two
declared-icon reads as at v1.133.0 (`test_hud_race_button.lua`, `test_log_window.lua`). Not blockers.
