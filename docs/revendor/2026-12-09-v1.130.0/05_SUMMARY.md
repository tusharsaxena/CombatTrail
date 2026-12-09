# 05 Summary

Combat Trail re-vendored LibKa0s **v1.129.0 -> v1.130.0** (commit `b59690cd`) on
`feat/2026-12-09-addon-polish`. The base came from the CLAUDE.md provenance line (01, 3a) and agrees
with the payload.

## The tag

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

Kit revision 72 -> 73. No file is new or deleted, and there is no cross-major skew. No span bundle was
owed and no base correction was owed.

## The re-vendor commit, `3050751`

- Both payloads were copied whole from the tag, and the content diff was empty before the prune. The
  provenance line and the archive sentence in CLAUDE.md now name v1.130.0 and commit `b59690cd`.
- The `LibKa0s icons:` line (28 names) and the sound line (8 packs) are kept. The tag's
  `tools/prune-icons.lua` kept 31 icon files (removed 5811) and 362 sound files (removed 0). No set was
  added or removed, so the README credits (Open Iconic, Phosphor, the voice packs) are unchanged. There
  was no provenance split and no dead stub mirror.
- **Contract blockers: none.** Two changes under unchanged signatures reach this addon. Both leave it
  correct on the copy, and the dry run showed it:
  - The composed Test mode row's `default = false` (Options 41 document, lines 87-92) means Reset all
    settings now writes false through `NS.SetTestMode`. That is a no-op while test mode is off.
  - OptionsFlow 4's `geterrorhandler` report (Options 41 document, lines 20-22) is silent headless. The
    new `tests/test_flow_report.lua` installs a recording handler and opens every tab of every page.
    It finds no report on either client, and goes red with a planted row.
- Docs: `docs/testing.md` (counts, kit 73, the new suite), `docs/test-cases.md` and the README badge.

## Reached the addon for free (class A)

- Reset all settings now ends test mode (OptionsComposeMaster 2).
- The skin tooltips name "the General page > Skin" on the composed font and bar groups (OptionsCompose
  22). No smoke row quoted the old words.
- The kit's prose gate skips `docs/seed-research/`, `docs/test-sim/` and `docs/settings-rework/`. The
  Documentation map already named both new stores (`docs/ARCHITECTURE.md:328`), and no waiver had to go.
- The OptionsFlow report, held by the re-vendor commit's new suite.
- The Sim document's corrected host contract, with no minor move.

## Adopted

| Id | Commit | What |
|---|---|---|
| B-2 | `9b32163` | Reset all settings, Purge history… and Reset lane… refuse in combat on the press and on the accept, through `O.RefuseInCombat` (options-ui-§2, anti-pattern #132). `/ct resetall`'s popup keeps the slash verb's own rule. The library-absent stub answers false. New suite `tests/test_confirm_combat.lua`; smoke row SM-CT-S19 |
| B-1 | `8e12106` | `NS.SetTestMode(false)` ends test mode only, so a running sim survives a reset or a `/ct set general.testMode false`. A *Reset all settings ends test mode* case watches the row's own set; smoke row SM-CT-S20 |
| B-3 | `63fb791` | The call-out's sample words (NEW_BEST, FAILED), the sample race's STOP and its countdown numbers carry TEST or SIM on Callout 8's tag line, and keep their voice. A real race's carry none. Smoke row SM-CT-RM103. Closes test-sim C5 |
| B-4 | `3a140a7` | Sample new-best toasts read "TEST · New best:" or "SIM · New best:". The tag has one home, `Preview.ModeTag`, which B-3 now reads too. Smoke row SM-CT-M18. Closes test-sim B3 |
| B-5 | `19e4ba0` | The runner takes `secret`, `isSecret`, `reveal` and `installSecretValue` from `Kit.expose` (kit 73) |

## Declined

There are no GitHub issues and no side-findings rows. The run makes no GitHub writes, and none of these
is worth tracking (03).

- B-6 `needs`: no composed group sits under a feature switch on its own tab.
- B-7 `PageHeader{ layout }`: not applicable.
- B-8 `O.Section{ parent }`: not applicable.
- B-9 `panel.close = "session"`: a sim strip is certain to stay up on the lanes.
- B-10 `installSecretType`: there is no hand-written `type` shadow to retire.
- C-1 WaypointArrow: not used.

Nothing was skipped or left unreached.

## Gates

Every commit was gated on `ka0s-bounded luacheck .`, `ka0s-bounded lua tests/run.lua`,
`KA0S_KIT_CLIENT=forever` and `python3 -m pytest -q -p no:cacheprovider tools/seeds`.

| Commit | luacheck | Retail | Forever | seeds |
|---|---|---|---|---|
| before the copy | 0/0, 227 files | 1951 passed, 1 skipped | 1941 passed, 1 skipped | — |
| `3050751` | 0/0, 228 files | 1953 passed | 1943 passed | 37 passed |
| `9b32163` | 0/0, 229 files | 1957 passed | 1947 passed | 37 passed |
| `8e12106` | 0/0, 229 files | 1959 passed | 1949 passed | 37 passed |
| `63fb791` | 0/0, 229 files | 1959 passed | 1949 passed | 37 passed |
| `3a140a7` | 0/0, 229 files | 1960 passed | 1950 passed | 37 passed |
| `19e4ba0` | 0/0, 229 files | 1960 passed | 1950 passed | 37 passed |

Every run after the copy had 0 failed and 1 declared skip. The machine was heavily loaded during the
`19e4ba0` gate: its Retail and Forever runs outlived the tool's 600 s foreground limit and finished
in the background. Both completed green before the commit was made. The new smoke rows (SM-CT-S19, S20, RM103,
M18) and their sign-off log line await the owner's in-game run, and no Result is filled.
