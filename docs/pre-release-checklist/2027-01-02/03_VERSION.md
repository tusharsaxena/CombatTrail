# CombatTrail: version proposal, 2027-01-02

Carried from the record of 2027-01-01: nothing but documents changed since.

Base: 2.2.0. Proposed: **2.3.0 (minor)**, the owner confirms it.

- Set by 8f4d8c0 (Now line width and Glow thickness, per lane) and bdffa36 (Tool window scale).
- Raised from patch to minor: a0c9d3e (When You Fight in Insights) and c1ff2bc (`/ct test merged`).
- The helper's flag, "default key removed: nowClassColor", is a false alarm. The key moved to the next line of
  `defaults/Profile.lua` with the same default.
- No major: no stored setting and no slash verb was removed or renamed, and the schema version is 14 at both ends.
  dad66a1 changes the default of `history.days` from 7 to 90.

## Commits

| Commit | Subject | Level | Why |
|---|---|---|---|
| b7b5a95 | Record release checklist 2027-01-01 | none | touches only paths .pkgmeta ignores |
| 296fb8f | Smoke tests: the open release checks passed, the owner's word 2027-01-01 | none | touches only paths .pkgmeta ignores |
| ee03322 | Pre-release: the owner waives the in-game capture for this release, 2027-01-01 | none | touches only paths .pkgmeta ignores |
| 0536c5e | CT-26: the Lanes text rows were fixed in 35fb6b3, whose title names the settings answer SET-5 | none | touches only paths .pkgmeta ignores |
| 0214e02 | Record release checklist 2027-01-01 | none | touches only paths .pkgmeta ignores |
| 87622d9 | Record automated tests 20270101-042630 for 2.3.0 | none | touches only paths .pkgmeta ignores |
| 7b737d1 | Docs: match the stepped Insights pass, the locale test and the text-box rows | none | touches only paths .pkgmeta ignores |
| 1709a81 | Test/sim re-look 2026-12-31, third run: test mode over a stepped Insights pass | patch | player files changed, nothing new named |
| 4ae1c6c | Debug coverage 2026-12-31, third run: nothing to fix | none | touches only paths .pkgmeta ignores |
| ccc957a | Seeds (forever): re-validated against 1.60.1.71619 + ForeverDB v2026.12.31.377 (2027-01-01) | patch | player files changed, nothing new named |
| 3973b49 | Settings review 2026-12-31, third follow-up: nothing to rule | none | touches only paths .pkgmeta ignores |
| 35fb6b3 | SET-5: The lanes' Label text and Frame by name are text boxes | patch | player files changed, nothing new named |
| 5a3831b | CT-25: work a long history's Insights figures out in steps | patch | player files changed, nothing new named |
| e535dd9 | CT-24: hold the enUS strings to one table, each key defined once and read | patch | player files changed, nothing new named |
| f2b961d | Standards audit 2026-12-31, second run: v2.154.0, three open deviations | none | touches only paths .pkgmeta ignores |
| 0e3a136 | Docs: quirks catalogs at standard v2.154.0 | none | touches only paths .pkgmeta ignores |
| 3bf906a | Pre-release: the owner's answers to the last list, 2026-12-31 | none | touches only paths .pkgmeta ignores |
| d37cb90 | README check 2026-12-31: one question about typing a frame's name | none | touches only paths .pkgmeta ignores |
| 621d227 | Docs: match the purge, the message consumers and the test counts | patch | player files changed, nothing new named |
| 58f78e8 | Test/sim re-look 2026-12-31, second run: nothing to fix | none | touches only paths .pkgmeta ignores |
| c7d560b | Debug coverage 2026-12-31, second run: nothing left to fix | none | touches only paths .pkgmeta ignores |
| 4f01fab | DC-10, DC-17: put two comments back above the functions they describe | patch | player files changed, nothing new named |
| 75fc894 | DC-12, DC-14, DC-15, DC-16: log the missing toasts, ignore lists, refusals and the skin picker | patch | player files changed, nothing new named |
| 0a38b45 | DC-9, DC-10, DC-13: log the end of combat, an encounter's result, the pet read and a race's quiet ends | patch | player files changed, nothing new named |
| a43588a | DC-7, DC-17: say what opened and closed the DPS HUD, and fill in the report's windows | patch | player files changed, nothing new named |
| d18d616 | DC-6, DC-19: say why a lane is hidden, and which lanes a sync found on | patch | player files changed, nothing new named |
| 37147fd | DC-5, DC-8, DC-11: name the filter that stopped a fight, and log edits to a stored one | patch | player files changed, nothing new named |
| 02a7065 | DC-4: say what the login purge removed, and why a purge waits or is refused | patch | player files changed, nothing new named |
| 509ae33 | DC-2, DC-3: say when saved data was upgraded, and when a profile was deleted | patch | player files changed, nothing new named |
| 9861025 | DC-1, DC-18: build no debug text while logging is off, and log a raising call once | patch | player files changed, nothing new named |
| c9006c4 | Seeds (forever): re-validated against 1.60.1.71619 + ForeverDB v2026.12.31.375 (2026-12-31) | patch | player files changed, nothing new named |
| 801c876 | Seeds (forever): the owner's 15 answers on the 1.60.1.71619 run (2026-12-31) | patch | player files changed, nothing new named |
| de95c0f | Settings review 2026-12-31, second follow-up: the lanes' two text rows draw an empty dropdown | none | touches only paths .pkgmeta ignores |
| eb2a00d | DEAD:settings/Slash.lua:Sl.__dispatcher: remove the unused `Sl.__dispatcher` | patch | player files changed, nothing new named |
| 1467ab3 | DEAD:modules/Share.lua:Share.AcceptWhisper: remove the unused `Share.AcceptWhisper` | patch | player files changed, nothing new named |
| 774e74e | DEAD:modules/Results_Races.lua:Races.FILTER_KEYS: remove the unused `Races.FILTER_KEYS` | patch | player files changed, nothing new named |
| 0556a6d | DEAD:modules/RaceWindow_States.lua:States.TIPS: remove the unused `States.TIPS` | patch | player files changed, nothing new named |
| a35facd | DEAD:modules/Countdown.lua:Countdown.SAMPLE_WORDS: remove the unused `Countdown.SAMPLE_WORDS` | patch | player files changed, nothing new named |
| 915ddd4 | DEAD:core/Database.lua:NS.__migrationSteps: remove the unused `NS.__migrationSteps` | patch | player files changed, nothing new named |
| 44ffa55 | DEAD:core/Bus.lua:NS.BusLib: remove the unused `NS.BusLib` | patch | player files changed, nothing new named |
| 4c4f0be | Standards audit 2026-12-31: two open deviations | none | touches only paths .pkgmeta ignores |
| b4cc93a | Pre-release: the owner's answers to the second list, 2026-12-31 | none | touches only paths .pkgmeta ignores |
| b2ae096 | SB-SET: Re-vendor LibKa0s v1.152.0; no unsaved settings text to forget | patch | reads as a fix, re-vendor or wording change |
| 3fbf226 | README: match the saved-sequence limit, the fight read, bests and race flags | patch | player files changed, nothing new named |
| c6951ff | Docs: match the call-out, HUD and Pace line defaults, the test and sample counts | none | touches only paths .pkgmeta ignores |
| c1ff2bc | feat(test-sim): 90 days of samples, /ct test merged, and boards on their own IDs | minor | raised: a new test mode option, `/ct test merged` |
| bfa402d | docs(debug-coverage): check the debug log and report, 2026-12-31 | none | touches only paths .pkgmeta ignores |
| f00d701 | Seeds (forever): re-validated against 1.60.1.71619 + ForeverDB v2026.12.30.372 (2026-12-31) | patch | player files changed, nothing new named |
| 2328491 | Seeds (retail): the owner's 59 answers on the 12.1.7.71586 run (2026-12-31) | patch | player files changed, nothing new named |
| 0bb769d | SET-4: Close the settings review of 2026-12-30 and record the follow-up | none | touches only paths .pkgmeta ignores |
| 1d07c2f | SET-3: Clearer words on every settings page this addon writes | patch | player files changed, nothing new named |
| 79eb552 | SET-2: The register of what no setting changes | none | touches only paths .pkgmeta ignores |
| 8f4d8c0 | SET-1: Now line width and Glow thickness, per lane | minor | two new settings per lane, `nowWidth` and `glowSize` |
| 0916295 | CT-23: the timeline's help, zoom in and zoom out marks come from the shared icon catalog | patch | player files changed, nothing new named |
| 3844f2f | CT-21: the fade rows' tooltips are the library's own words | patch | player files changed, nothing new named |
| 24b504f | CT-20: the view windows read Combat Trail, a middle dot and the view | patch | player files changed, nothing new named |
| 6fbd404 | CT-12: the eleven files accepted three releases running are tracked entries | none | touches only paths .pkgmeta ignores |
| 34a585c | CT-22: frame-budget checks for the folds, the zoom and leaving test or sim mode | none | touches only paths .pkgmeta ignores |
| 12347e0 | CT-09: name the last three frame-level offsets in LAYERS.LEVEL | patch | player files changed, nothing new named |
| 26d7f6a | CT-03: a parity case for the Skin, Schema, Compat, Charts, Stepper and Tooltip modules | patch | player files changed, nothing new named |
| 8777a98 | CT-01: the disabled suite holds every window and both cast lanes down | none | touches only paths .pkgmeta ignores |
| fe45fa1 | Re-vendor LibKa0s v1.151.0: unsaved settings text is dropped with its profile | patch | reads as a fix, re-vendor or wording change |
| a423535 | Pre-release: the owner's answers of 2026-12-31 | none | touches only paths .pkgmeta ignores |
| 1eee720 | Record release checklist 2026-12-30 | none | touches only paths .pkgmeta ignores |
| 978379a | Pre-release: correct the figures in three seed questions | none | touches only paths .pkgmeta ignores |
| 55ff1af | Seeds (retail): re-validated against 12.1.7.71586 (2026-12-30) | patch | player files changed, nothing new named |
| 9beaf40 | docs(settings): review the settings panel, 2026-12-30 | none | touches only paths .pkgmeta ignores |
| ec51f02 | Audit: standard v2.153.1, eight Low deviations, none that blocks a release | none | touches only paths .pkgmeta ignores |
| 825d71b | Re-vendor LibKa0s v1.150.0: test kit revision 84, no change in game | none | touches only paths .pkgmeta ignores |
| 7379b97 | Docs: quirks catalog at standard v2.153.1, with the right AbbreviateNumbers call | none | touches only paths .pkgmeta ignores |
| 46bbb80 | Smoke: the owner passed the 4 checks of the 90-day retention, the live DPS and the damage chart | none | touches only paths .pkgmeta ignores |
| c97f1b6 | CT-CHART: The damage chart measures columns that hold the pet's damage by the merged damage | patch | player files changed, nothing new named |
| 806515d | CT-FMT: The live DPS takes the number ladder, with no decimal tail | patch | player files changed, nothing new named |
| eb371b0 | CT-02: count only the fights that hold no best toward the fight cap | patch | player files changed, nothing new named |
| dad66a1 | CT-01: keep fights for 90 days by default | patch | player files changed, nothing new named |
| 86cb759 | R2-CT: re-vendor LibKa0s v1.149.0 and name this addon's own tool windows | patch | reads as a fix, re-vendor or wording change |
| b8d35db | Smoke: the owner passed the 3 checks of the 2026-12-28 issue batch | none | touches only paths .pkgmeta ignores |
| ae1b4d2 | CT-169-F: re-pin insightsFilter for the heatmap, approved by the owner | none | touches only paths .pkgmeta ignores |
| 14b0862 | Hold the insightsFilter ceilings for the owner | none | touches only paths .pkgmeta ignores |
| 12c4191 | CT-169-F: re-pin insightsFilter for the heatmap | none | touches only paths .pkgmeta ignores |
| a0c9d3e | CT-169: Insights shows when you fight | minor | raised: a new section in Insights |
| bdffa36 | RV-CT: re-vendor LibKa0s v1.148.0 and add Tool window scale | minor | adds default key(s) toolScale |
| 4ba073b | Link the README's License, Standard and Tests badges (LibKa0s#174) | patch | player files changed, nothing new named |
| 8eb384a | Re-vendor LibKa0s v1.145.0: the chart bars reach close to their names and numbers | patch | reads as a fix, re-vendor or wording change |
| 384dc13 | Re-vendor LibKa0s v1.144.0: WebP is binary, no change in game | none | touches only paths .pkgmeta ignores |
| 20bfcb2 | Showcase: publish to CurseForge | patch | player files changed, nothing new named |
| 220ddce | Showcase: render the deck | none | touches only paths .pkgmeta ignores |
| 7a0a1a0 | Re-vendor LibKa0s v1.143.0: the Insights cards take the figure box look | patch | reads as a fix, re-vendor or wording change |
| 5221f05 | Docs: the figure box look, its recipe and smoke rows SM-CT-FB1 to FB5 | none | touches only paths .pkgmeta ignores |
| 2340338 | Figure boxes: the skin's Card, a muted label over a white figure (skinning-§12) | patch | player files changed, nothing new named |
| f5a860a | Results window: no line under its tabs | patch | player files changed, nothing new named |

## Release notes

Drafted by the version step from the commits and checked with the humanize skill. The owner has not edited them.

- Fights are now kept for 90 days by default, up from 7, and a fight that holds a best no longer counts toward the saved fight limit
- Added a When You Fight chart to Insights, showing the days and hours you fight, and changing an Insights filter no longer freezes the game for a moment when you have hundreds of saved fights
- Added sliders for each cast lane's now line width and glow thickness, and a Tool window scale setting for the debug console, the simulator and the other tool windows
- Fixed Label text and Frame by name in the lane settings: both showed an empty dropdown, and you can now type in them
- Fixed the live DPS showing a long tail of decimals, and the HUD's damage chart filling up too early for pet classes

Performance sentence: none. The perf suite ran.
