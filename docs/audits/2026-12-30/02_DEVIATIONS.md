# 02: Deviations, Ka0s Combat Trail

Audited on 2026-12-30 against the Ka0s WoW Addon Standard **v2.153.1** (sibling checkout `../WowAddonStandards` at `2a41941c8c3a2b9353ee26bb52b428234448a5c8`). Prefix **`CT-`**. IDs from the 2026-12-08 audit are reused where the deviation recurs; new ones start at CT-20.

Grades are impact, not rule strength. **High**: a player, their saved data or their session is hit today.
**Medium**: reachable and degraded. **Low**: a latent risk, a convention or a test or doc gap. **Info**: an
observation. A Low row that fails a MUST still names the MUST.

## Tally

| Basis | High | Medium | Low | Info | Total | MUST failures |
|---|---|---|---|---|---|---|
| **Headline: roots only** | 0 | 0 | 8 | 0 | **8** | **8** |
| **Including dependents** | 0 | 0 | 8 | 0 | **8** | **8** |

There are no dependents: each row has its own cause and its own fix. The three ratified register rows
(`docs/ARCHITECTURE.md:375`) are not counted. **Verdict: minor deviations.** Nothing blocks a release under
releasing-§2.B17, which asks for a MUST graded Medium or higher.

## Roots

| ID | Rule | Strength | Grade | Description | Fix direction |
|---|---|---|---|---|---|
| CT-01 | slash-commands-§7 (*The conformance test every addon ships*, steps 1, 4 and 5) | MUST | Low | `tests/test_disabled.lua` now exists and runs all ten steps, but three are narrow. Step 5 reads the DPS HUD only through `Hud.IsShown()` and never reads its frame (`tests/test_disabled.lua:125` only asserts the table is not nil), and never looks at the cast lanes, the Race window or the detached Combat Sequence. Step 4 (`tests/test_disabled.lua:103`) names OnUpdate and asserts timers only. Step 1 (`tests/test_disabled.lua:78`) takes no armed-timer set and no shown-frame set. A probe run shows the addon itself does stand down fully, so this is a gap in the test, not in the addon. Recurs in part: the first audit filed the missing file. | Snapshot the timers and the shown frames in step 1, then assert every one of them down in steps 4 and 5, OnUpdate scripts included. |
| CT-03 | testing-§8 (*Stub-surface parity*, one case per adopted module) | MUST | Low | `tests/test_surface_parity.lua` covers DebugLog, Perf, Pool, Launcher, Lifecycle, Slash, Bus, Sim, Core, Widgets, Media, Env, Toast, Callout and Options, but has no case for the Skin, Schema, Compat, Charts, Stepper or Tooltip modules. The Skin stub says so itself (`core/SkinSetup.lua:615`). The Skin stub was compared by hand in this audit and is complete today. Recurs in part. | Add the six missing cases, each naming its grep, and drop the comment that says no suite holds the list. |
| CT-09 | frame-layering-§5; anti-patterns #99 | MUST | Low | Three frame levels add a bare `2` instead of a named `LAYERS.LEVEL` member: `modules/Hud_Chart.lua:660` (the Pace bar's tick), `modules/Results_RaceDetail.lua:284` (the race timing strip's marks) and `modules/Results_Table.lua:632` (a table column's resize grip). The two sites of the first audit are fixed; the class recurs at new sites. | Name the three offsets in `core/Constants.lua` and add a case that every `SetFrameLevel` names the table. |
| CT-12 | performance-§10 (*A disposition is a decision with a shelf life*); automated-tests-§4; anti-patterns #53 | MUST | Low | Eleven of the 14 files in the 1000 to 1500 line band have been "accepted" by three release runs in a row (2.0.0, 2.1.0, 2.2.0), and each row says itself that it is owed a fix or a tracked deviation (`docs/automated-tests/RESULTS.md:168` is the first). The other three (`Hud.lua`, `RaceWindow.lua`, `Results.lua`) read "watch". Graduates: its old root CT-13 is closed. | Turn the eleven into tracked entries under this ID with an owner and a line count that forces the split, and point the watch list at it. Split no file now. |
| CT-20 | standalone-windows, *Title text* | MUST | Low | Every window title bar is to read the addon's plain name, or `<Name> · <View>` with a middle dot. Five do not: the Results window reads "Combat Trail — Results" with a long dash (`modules/Results.lua:221`), and four leave the name out: "Race" (`modules/RaceWindow.lua:297`), "Compare" (`modules/Results_Compare.lua:403`), "Gear view" (`modules/Results_Gear.lua:338`) and "Ability timeline" (`modules/Results_Timeline.lua:145`). No title carries the `Ka0s` brand, so anti-pattern #136 itself is not hit. The suite covers only the two library windows, where the rule asks for a case per titled window. It is graded Low because nothing misleads a player. | Retitle the five to `Combat Trail · <View>` and add one title case and one smoke row per window. |
| CT-21 | options-ui-§24 (*The words are the library's*); anti-patterns #134 | MUST | Low | General > Window rewrites the tooltips of the three fade rows through `strings` (`settings/General.lua:170`, `settings/General.lua:174`, `settings/General.lua:176`): it lists this addon's windows and says "a window or a lane". That field is only for a translation of the library's own words. The labels match the library's, and *Tool window scale* already uses the library's tooltip. | Drop the three rewritten tooltips and their locale lines, and assert the drawn words equal the library's. |
| CT-22 | performance-§13 (*Measured offline*: one scenario for each transition); anti-patterns #137 | MUST | Low | `tests/perf.lua` holds 55 frame-budget checks, all inside budget, but some transitions have no scenario: folding and unfolding the DPS HUD, the Race window and the detached Combat Sequence (only the Results window's fold is measured, `tests/perf.lua:532`), a zoom step in the Fight Timeline (only its open and re-open, `tests/perf.lua:541`), and turning test mode or a simulation off (only the starts, `tests/perf.lua:702`). | Add the missing scenarios with measured ceilings, and list them in `docs/performance.md`. |
| CT-23 | library-stack-§8 (*The catalog is the vocabulary*); anti-patterns #63 | MUST | Low | Three controls on the Fight Timeline's Casts line draw their own art where the shared icon catalog has a mark: zoom in and zoom out are hand-drawn strokes (`modules/Results_Timeline.lua:287`, `modules/Results_Timeline.lua:289`, built by `modules/Results_Timeline.lua:239`), and help is a typed "?" (`modules/Results_Timeline.lua:277`). The catalog carries `zoom-in`, `zoom-out` and `help`; the arrows and reset beside them already draw from it. The icon declaration (`CLAUDE.md:66`) names none of the three. | Declare the three icons, vendor their files from the pinned tag and pass their names to `control`. |

## Dependents

None.

## The 2026-12-08 deviations, read again

| ID | Now |
|---|---|
| CT-01 | Open in part, above. The suite exists; three of its steps are narrow. |
| CT-02, CT-02a | Closed. The skin notice retries on the addon's own timer, and the six settles go through `NS.NextFrame`, both canceled by the stand-down. |
| CT-03 | Open in part, above. |
| CT-04, CT-05, CT-06 | Closed. Master controls is the full set, *Debug logging* is off the page, and the Skin tab keeps the library's name and key. |
| CT-07 | Closed. `docs/testing.md` keeps complexity out of the commit gate and names the runner. |
| CT-08 | Closed, with a case that holds it. |
| CT-09 | The two old sites are closed; three new ones are open, above. |
| CT-10 | Closed. A long line is refused, a failed send tells the player, and test mode prints. |
| CT-11 | Closed. `docs/forever-probes.md` exists and is mapped. |
| CT-12 | Open, above, as a root. |
| CT-13 | Closed. The record is the 2.2.0 release run. |
| CT-14, CT-15 | Closed. No unpaired files since, and the README has its screenshots. |
| CT-16 | Closed. `docs/schema.md` names `Race.ForgetLength`. |
| CT-17 | Closed. Issue #2 reads `state:done`. |
| CT-18 | The three register rows still stand. |
| CT-19 | Closed. The bundled library is the newest release, v1.150.0. |

The commits titled `CT-01:` and `CT-02:` of 2026-12-30 (`dad66a1`, `eb371b0`) belong to the 90-day
retention plan and have nothing to do with the rows of the same number here.
