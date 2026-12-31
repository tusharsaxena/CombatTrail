# Test and sim mode re-look 2026-12-31 — 02 Coverage (Ka0s Combat Trail)

Marks as in the 2026-12-26 bundle: `T` test mode, `S:<scenario>` a scenario, `K:<file>` a headless case,
`M:<ID>` a smoke row, `—` not covered, `n/a` cannot apply. R is Retail, F WoW Forever. The state is as found,
before the fixes.

| # | Row | Test mode (R / F) | Scenario (R / F) | Suite | Smoke |
|---|---|---|---|---|---|
| HM-a | The heatmap's shades from one fight to a busy hour | **3 shades / 2 shades** | same history | K:test_insights | M:R47 |
| HM-b | The history through the 90 days kept; the *Last 30 days* and *Last 7 days* filters dropping some of it | **— / —** | same | — | — |
| MG-a | A live fight with the pet folded in: no Pet figure (R), a dash (F) | **— / —** | — / — | K:test_hud_breakdown | M:P8 (real fight) |
| MG-b | The chart and the pace on the merged damage | **— / —** | — / — | K:test_hud_chart | M:FB9 (real fight) |
| GL-a | A long cooldown's glow, its color and thickness, as test mode opens | **after 34 s / after 34 s** | S: any, in the opener | K:test_lane_render | M:N29 (real cast) |
| CU-a | Each board's name, map and encounter agree | **— (5 boards) / T** | S:newbest and behind (Vorasius) / T | K:test_showcase (F only) | M:M13 (F only) |
| CU-b | The delve is this expansion's | **— / n/a** | n/a | — | — |
| CU-c | Spells, gear, trinket, potion | T / T | S: any | K:test_showcase | M:M16 |
| TI-a | The Race window's title with the sample word, a line of the locale's | **bare key / n/a** | same, with no Widgets library | K:test_window_chrome | M:M23 (**old title**) |
| FB-a | Figure boxes, the number ladder, the catalog's timeline marks | T / T | S: any | their own suites | M:FB1 to FB5 |
| LW-a | Now line width | T / T | S: any | K:test_lane_render | M:N28 |
| SP-a | The step panel at the Tool window scale | n/a | S: any | the library's | M:FD13 |
| RC-a | The call-out's CANCELED and TIME_UP, a race restart | n/a | **— / n/a** (the why-not list) | K:test_countdown | M: section 10 |

## The standards check

| Rule | Finding |
|---|---|
| preview-mode, *Preview / test mode* | Compliant: session-only, refused in combat, ended by it, strip shown |
| preview-mode, *The in-game simulator* | Compliant; the Sim document's host contract asks nothing new |
| preview-mode, *Sample characters* | Compliant: every person is the library's |
| preview-mode, *Kept current*, **Coverage** | Gaps HM-a, HM-b, MG-a, MG-b, GL-a |
| preview-mode, *Kept current*, **Currency** | Gaps CU-a, CU-b on Retail |
| preview-mode, *Kept current*, **Fidelity** | Compliant: no data names a removed option, every scenario plays out |
| localization | TI-a: the drawn line is not in the locale |

## Event-driven features with no scenario step

RC-a alone, on `docs/slash-dispatch.md`'s why-not list since 2026-12-09. Nothing that landed since the last
bundle adds an event: the retention purge refuses under a sim already.
