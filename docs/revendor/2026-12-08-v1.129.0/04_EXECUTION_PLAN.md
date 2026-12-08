# 04 Execution plan

Milestone M6 of Ka0sAddonsCommonTasks `docs/2026-12-08-COLLECTION_SWEEP/`, item `RV-CombatTrail`. One commit
per adoption, each gated on luacheck 0/0, both kit profiles and the seed tool's tests, with
`docs/test-cases.md`, the README badge and `docs/testing.md` moved when the case count moves.

| Step | What | Characterization first | Proof | Commit |
|---|---|---|---|---|
| 1 | Re-vendor v1.129.0 (+ CT-21) | n/a (the copy) | `tests/test_vendor_sync.lua` green, content diff empty before the prune | `10c6dcf` |
| 2 | `skinnoticearm`: `NS.MaybeShowSkinNotice` builds `O.SkinNoticeArm` over `NS.SkinPickerSpec` and the notice store, `isStoodDown = NS.IsStoodDown`, the retry on the addon's AceTimer; `NS.CancelSkinNoticeRetry` calls `notice.Cancel()` | `tests/test_disabled.lua`: the retry claims the notice once combat ends (green before) | the adoption case: no `NOTICE_RETRY` in `core/SkinSetup.lua`, one retry armed per combat ask (red under the old block); the two stand-down cases stay green | `12c32be` |
| 3 | `gapbelow`: `{ gapBelow = true }` at the nine sites | n/a (the new suite is the red case) | `tests/test_flush_notes.lua`: every tab of History, Lanes (Pet linked) and Race mode has no flush note; red at all nine sites before; smoke SM-CT-S16, SM-CT-S17 | `d39856f` |
| 4 | `onshown`: `panel.onShown = repaintSettings`; delete the wrappers, `PANEL_NAME` and `hookPanel` | `tests/test_sim.lua`: one repaint per idle show and per hide, none for a repeat (green before) | the adoption case: `ShowPanel` / `HidePanel` are the library's own (`debug.getinfo` source), the module neither hooks nor names the window, the close mark repaints once | `26c09bf` |
| 5 | This bundle's decisions and summary, and the run register's decline rows | n/a | n/a | the bundle commit |

No adoption draws a new catalog name, so the `LibKa0s icons:` line and the prune are unchanged after the copy.
