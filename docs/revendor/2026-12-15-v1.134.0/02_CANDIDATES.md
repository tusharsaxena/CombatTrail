# 02 Candidates

From `git -C ../LibKa0s log --oneline v1.133.0..v1.134.0`, the tag's `CHANGELOG.md` v1.134.0 block and
the run's host brief (Ka0sAddonsCommonTasks `docs/2026-12-15-FADE_AND_FOLDED_MARKER/plan-data/api-brief.md`).

## A. Delivered by the copy (not offered)

- **The library windows fade** (LK-FADE): the `/ct` debug console, the copy window, the perf panel and
  the sim step panel fade in and out with the library defaults until the host registers its config,
  and with the Window tab's values after FF-2.

## B. Host change required (candidates)

1. **The Window tab and the fader** (WidgetsFade 1, OptionsAppearance 9): `W.RegisterFade`,
   `O.FadeRows`, and every window and HUD display this addon builds routed through the fader.
2. **The fold's mode marker** (WidgetsHeader 6): `spec.marker` in place of the host's folded title tag.

## C. Whole-module adoption

None.
