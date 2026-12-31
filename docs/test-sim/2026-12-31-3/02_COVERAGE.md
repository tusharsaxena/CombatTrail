# Test and sim mode re-look 2026-12-31, third run: 02 Coverage (Ka0s Combat Trail)

Marks as in the 2026-12-26 bundle: `T` test mode, `S:<scenario>` a scenario, `K:<file>` a headless case,
`M:<ID>` a smoke row, `—` a gap, `n/a` cannot apply. Every row below reads the same on Retail and WoW Forever.
The rows of the earlier bundles stand.

| # | Row | Test mode | Scenario | Suite | Smoke |
|---|---|---|---|---|---|
| IN-a | Insights over fewer than 100 fights, drawn at once | T | S: any | K:test_insights | M:M26, M:M27 |
| IN-b | Insights over a long history: the loading sign over the dimmed figures | n/a (1) | n/a (1) | K:test_insights | M:PL12 |
| IN-c | Test mode turned on while a pass over the player's fights runs, and turned off over a long history | T | same swap | **—** | **—** |
| LN-a | A lane label typed in the new text box | T: the lane's label | S: any | K:test_lanes_page | M:S30 |

(1) The sign shows for well under a second, and only from 100 fights on. A sample history that long would
bury the Fights list, and the sign would still be gone before a player could look at it.

## The standards check

| Rule | Finding |
|---|---|
| preview-mode, *Preview / test mode* | Compliant while test mode is on. One moment after it ends is a side finding (`03_FIX_LIST.md`) |
| preview-mode, *The in-game simulator* | Compliant, unchanged |
| preview-mode, *Sample characters* | Compliant: every person is the library's |
| preview-mode, *Kept current*, **Coverage** | One gap: IN-c |
| preview-mode, *Kept current*, **Currency** | Compliant: today's seed step confirmed the client builds the sample IDs were checked on (12.1.7.71586 and 1.60.1.71619) |
| preview-mode, *Kept current*, **Fidelity** | Compliant: every scenario plays to its end on both clients, and every string the samples use is still there |

## Event-driven features with no scenario step

None is new. The list and its reasons stay in `docs/slash-dispatch.md`.
