# Test and sim mode re-look 2026-12-31, second run: 02 Coverage (Ka0s Combat Trail)

Marks as in the 2026-12-26 bundle: `T` test mode, `S:<scenario>` a scenario, `K:<file>` a headless case,
`M:<ID>` a smoke row, `n/a` cannot apply. R is Retail, F WoW Forever.

## The rows the last bundle closed, read again

| # | Row | Test mode (R / F) | Scenario (R / F) | Suite | Smoke |
|---|---|---|---|---|---|
| HM-a, HM-b | The heatmap's shades, and the history through the 90 days kept | T / T | same history | K:test_showcase | M:M27 |
| MG-a, MG-b | A live fight with the pet folded in, its chart and pace | T (`merged`) / T (`merged`) | no scenario; the held state shows it | K:test_preview | M:M28 |
| GL-a | A long cooldown's glow as test mode opens | T / T | S: any | K:test_showcase | M:M29 |
| CU-a, CU-b | Each board's name, map and encounter agree; a Midnight delve | T / T, delve n/a on F | S:newbest / S:newbest | K:test_showcase | M:M30 (R), M:M13 (F) |
| TI-a | The Race window's title with the sample word | T / n/a | S: any race / n/a | K:test_window_chrome | M:M23 |

## The rows this run looked at

| # | Row | Finding |
|---|---|---|
| DB-a | Test mode and every scenario with debug logging on | K, both clients (01, *One extra check*) |
| DB-b | The report while test mode is on (`source=sample`) | Not a display. The report is read as text, so no sample is owed |
| SD-a | The two new WoW Forever buffs in the Used column | The sample's own buff and food draw the same rows; M:R51 and M:R52 read the new ones in game |
| HO-a | The HUD opened by a sample fight and closed with it | T, S: any. The change only names the cause in the log |

## The standards check

| Rule | Finding |
|---|---|
| preview-mode, *Preview / test mode* | Compliant, unchanged |
| preview-mode, *The in-game simulator* | Compliant: the refusals print the same lines, and the seam and the start routes did not change |
| preview-mode, *Sample characters* | Compliant: every person is the library's |
| preview-mode, *Kept current*, **Coverage** | Compliant: nothing drawn was added since the last bundle |
| preview-mode, *Kept current*, **Currency** | Compliant: the client builds the seed step confirmed today (12.1.7.71586 and 1.60.1.71619) are the ones the sample IDs were checked on |
| preview-mode, *Kept current*, **Fidelity** | Compliant: every scenario plays to its end on both clients, with logging off and on |

## Event-driven features with no scenario step

None is new. The list and its reasons stay in `docs/slash-dispatch.md`.
