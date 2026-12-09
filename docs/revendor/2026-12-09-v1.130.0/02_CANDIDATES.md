# 02 Candidates

The candidates come from three sources: `git -C ../LibKa0s log --oneline v1.129.0..v1.130.0`, the tag's
`CHANGELOG.md` v1.130.0 block (`### ` headings LG-01 to LG-13, lines 19-99) and the `What changed` and
`Since` sections of the moved majors' documents. Those documents are Options
`version-41.5.48.4.7.2.9.18.3.2.4.22.2.13.7.5.8.8.12.2.1.2.5.2-docs.md` (written "O41" below),
Callout `version-8.1.1.7-docs.md` ("C8"), Sim `version-8.3.13.6-docs.md`, testkit
`version-73-docs.md` ("K73") and the Toast note in `version-5-docs.md`. The run's gap file is
Ka0sAddonsCommonTasks `docs/2026-12-09-ADDON_POLISH/GAPS.md` ("GAPS"), searched for "CombatTrail". No
3g contract change was a blocker (01), so none is listed here.

## Class A: reached the addon on the re-vendor alone

| Id | What arrived | Evidence |
|---|---|---|
| A-1 | The composed Test mode row declares `default = false`, so Reset all settings ends test mode (OptionsComposeMaster 2, G-11) | O41:85-92; `settings/General.lua:62` passes `testModePath` |
| A-2 | The skin tooltips name the Skin tab's place: Font flags' *From skin* ends "on the General page > Skin", and *Use the skin's font* / *texture* name "the General page > Skin" (OptionsCompose 22, G-47) | O41:73-84; Combat Trail composes `FontGroup` and `BarGroup` with `fromSkin` (`settings/Hud.lua:142`, `:242`, `:262`; `settings/Lanes.lua:331`). No smoke row or suite quotes the old words (`grep -rn "on this addon's Skin tab\|Font outline setting" docs/smoke-tests.md tests/*.lua` is empty) |
| A-3 | The kit's prose gate skips `docs/seed-research/`, `docs/test-sim/` and `docs/settings-rework/` (kit 73, G-23) | K73:14, :22-23. `tests/prose_waivers.lua` has no `skipDirs` entry to retire. The Documentation map already names both stores (`docs/ARCHITECTURE.md:328`, from `485fe60`) |
| A-4 | OptionsFlow 4 reports a row with no subgroup after a subsection | O41:20-28. None fires here, and `tests/test_flow_report.lua` holds that (re-vendor commit) |
| A-5 | The Sim 7.3.12.5 document's host contract was corrected in place (LG-01), with no minor move | CHANGELOG.md:19-24. Not named for Combat Trail; its docs restate no H7/H8 row |

## Class B: host change required

| Id | What it is | Evidence | Files it touches | Blast radius | Recommendation |
|---|---|---|---|---|---|
| B-1 | G-11 follow-through: the Test mode row's set takes a value, so set(false) ends test mode only and never a running simulation, plus a *Reset all settings ends test mode* case | O41:92 ("Every other `testModePath` host adds a *Reset all settings ends test mode* case"); GAPS G-11 Consumers (Combat Trail named: "check that the bound test-mode set is value-based ... and add a 'Reset all settings ends test mode' test") | `core/CombatTrail.lua`, `tests/test_preview.lua` | Additive: one guard on an existing set | **Adopt** (named) |
| B-2 | `O.RefuseInCombat` on the settings pages' own confirmations: Reset all settings, Purge history… and Reset lane…, on the press and in `OnAccept` | O41:40-46; options-ui-§2 *A host confirmation is refused in combat too* (MUST from this re-vendor, anti-pattern #132); GAPS G-37 Consumers ("CombatTrail (General, History, Lanes)") | `settings/General.lua`, `settings/History.lua`, `settings/Lanes.lua`, `settings/OptionsSetup.lua` (the stub), tests | Additive: a refusal before writes the popups already make | **Adopt** (named, and a MUST) |
| B-3 | The call-out's tag line on test and sim words: the sample's NEW_BEST and FAILED, the buzzer's STOP in a sample race, and a sample race's countdown numbers carry `TEST` or `SIM` | C8:20-33; CHANGELOG.md:74-80 ("Adopters: CombatTrail's `Countdown.SampleSay` passes `tag`"); GAPS G-16 Consumers ("CombatTrail: G-1 is resolved ... C5 and B3 close on that work") | `modules/Countdown.lua`, `locales/enUS.lua`, `tests/test_countdown.lua`, `tests/test_showcase.lua` | Additive: an opts field on calls that exist | **Adopt** (named) |
| B-4 | A test toast carries the mode's tag in its own text: *Test toast*, test mode's held sample race and the sim's toast | Toast `version-5-docs.md:215-222`; CHANGELOG.md:79 ("CharacterLedger and CombatTrail tag their test toasts in `build`"); GAPS G-16 Consumers | `modules/BestToast.lua`, `modules/Preview.lua`, `tests/test_toast.lua`, `tests/test_showcase.lua` | Additive: one payload field drawn on the title line | **Adopt** (named) |
| B-5 | Kit 73's `Kit.expose` carries the secret simulator, so the runner's hand-threaded `secret`, `isSecret`, `reveal` and `installSecretValue` lines go | K73:53-58; GAPS G-22 Consumers ("Optional cleanup ... CombatTrail") | `tests/run.lua` | Replaces four runner lines with the kit's own members (the same functions) | **Adopt** (named) |
| B-6 | `spec.needs` on composed groups: the ` Needs <label>.` tail on every emitted row (OptionsCompose 22) | O41:61-72; CHANGELOG.md:37-42 ("every other host with a composed group under a feature switch MAY pick it up") | — | Additive | **Decline**. No composed group here sits under a feature switch on its own tab. The only switch that governs composed rows is *Enable this lane*, which governs the whole lane, so a tail on every one of its rows would be noise. The hand-written tails (`settings/Hud.lua:158`, `:182`, `:251`, `:280`) are all on plain rows |
| B-7 | `O.PageHeader{ layout }`, the band's AceGUI container (OptionsHeader 2) | O41:50-60 | — | Additive | **Decline**. Not applicable: no `PageHeader` call and no hand-built band group |
| B-8 | `O.Section(ctx, label, { parent })`, a heading in a bespoke editor (OptionsWidgets 48) | O41:30-39 | — | Additive | **Decline**. Not applicable: no bespoke editor draws its own headings |
| B-9 | `d.panel.close = "session"`, a step-panel pin that follows the session (Sim 8) | Sim `version-8.3.13.6-docs.md:20-27`; preview-mode (a host pins "whenever no strip is certain to stay on screen for the whole session") | — | Additive | **Decline**. A strip is certain to stay up: the lanes are HUD displays with no close mark and carry the cyan sim strip for the whole session (`modules/LaneAnchor.lua`, test-sim TS-1, `6af0e9a`), as do the HUD and the Results window. That is the case the panel's close mark was kept for (`docs/test-sim/2026-12-09/01_INVENTORY.md:221-223`) |
| B-10 | `Kit.installSecretType(env)`, a mock-table `type` that answers a wrapper's real type | K73:41-48 | — | Additive | **Decline**. No suite shadows `type` by hand, so there is nothing to retire. Combat Trail's invariant is that a secret value is only copied into a C-side widget and never inspected, and its suites already assert that through the simulator's traps |

## Class C: whole-module adoption

| Id | Module | Evidence | Recommendation |
|---|---|---|---|
| C-1 | `LibKa0s-WaypointArrow-1.0` minor 4 (`sampleStrip`) | CHANGELOG.md:81-86 | **Decline**. No lookup and no waypoint anywhere in the addon (3e). The same settled reason as at v1.129.0 |
