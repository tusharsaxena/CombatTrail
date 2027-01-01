# CombatTrail: version proposal, 2026-12-30

Base: 2.2.0. Proposed: **2.3.0 (minor)**, the owner confirms it.

- Set by bdffa36 "RV-CT: re-vendor LibKa0s v1.148.0 and add Tool window scale": a new setting, `general.toolScale`.
- Raised: a0c9d3e "CT-169: Insights shows when you fight", from patch to minor. It adds a section to Insights.
- No major. No stored setting or slash verb was removed or renamed, and the schema version did not move. dad66a1 changes the default of `history.days` from 7 to 90; eb371b0 changes which fights count toward `history.maxFights`. The three skin tokens 2340338 dropped were internal.
- Flags from the helper: none.

## Commits

| Commit | Subject | Level | Why |
|---|---|---|---|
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
| a0c9d3e | CT-169: Insights shows when you fight | minor | raised: a new Insights section |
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

Drafted by Claude from the commits, then checked with the humanize skill. The owner may change any word.

- Combat Trail now keeps your fights for 90 days by default, up from 7, and fights that hold a best no longer use up the saved fight limit
- Insights has a new When You Fight chart that shows which days and hours you fight most
- Settings > General > Window has a new Tool window scale slider for the debug console, the simulator and the other tool windows
- Fixed the live DPS showing a long tail of decimals
- Fixed the HUD's damage chart for pet classes: its bars no longer fill up too early

Performance sentence: none yet. It comes from the 2.3.0 battery, which has not run.
