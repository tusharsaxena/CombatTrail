# Test and sim mode re-look 2026-12-31 — 03 Fix list (Ka0s Combat Trail)

Six rows, no P1. All six close in sample data, a state word, a locale line, suites, smoke rows and docs, so
`release` mode takes every one. Two carried rows stay open, with a question each.

| ID | Priority | What | Clients | Closes |
|---|---|---|---|---|
| TS-1 | P2 | The sample history reaches back 84 days, with a busy hour | Both | HM-a, HM-b |
| TS-2 | P2 | `/ct test merged`: the pet's damage folded in, as in combat | Both | MG-a, MG-b |
| TS-3 | P3 | A glowed icon on the lane as test mode opens | Both | GL-a |
| TS-4 | P3 | The Race window's sample title is a line of the locale's | Retail | TI-a |
| TS-5 | P2 | Each Retail board's name, map and encounter agree; a Midnight delve | Retail | CU-a, CU-b |
| TS-6 | P3 | Smoke rows for the above; SM-CT-M23's title | Both | the Smoke column |

### TS-1 — one week of samples for a 90-day store
- **Evidence:** `modules/MockFights.lua`, `HISTORY`: no row past 160 hours.
- **Fix:** eleven short fights appended, each whole weeks before a newer one's hour. Slower than their
  boards' newer fights, so no best and no sim result moves; at the end, so no fight's id or plan moves.
- **Test:** `tests/test_showcase.lua`, "showcase: the sample history reaches back ...".

### TS-2 — the merged live read is never drawn
- **Evidence:** `modules/MockFights.lua`, `LiveAt` answers a pet part always; `modules/Hud_Chart.lua`,
  `Chart.LiveView` scales by `Slices.PlayerOnly`, which a sample always answers true.
- **Fix:** a state word on both clients, held like `notree`. Bare `/ct test` keeps the fuller view.
- **Test:** `tests/test_preview.lua`, "preview: /ct test merged ...".

### TS-3 — no glow until the loop comes round
- **Evidence:** `modules/MockRotations.lua`: both `major` rows cast before second 1.
- **Fix:** test mode's plan holds the second one to 5 s before the held moment. It deals no damage, so no
  figure moves.
- **Test:** `tests/test_showcase.lua`, "showcase: test mode's lane shows a long-cooldown cast ...".

### TS-4 — a stale locale line
- **Evidence:** `locales/enUS_Race.lua:450` held "Combat Trail Race · %s"; `modules/RaceWindow.lua:454` asks
  for "Combat Trail · Race · %s" (CT-20).
- **Test:** `tests/test_window_chrome.lua`, one assertion in the title's case.

### TS-5 — names on other bosses' IDs
- **Evidence:** `evidence/dungeon-encounter-and-map.md`; `modules/MockFights.lua:145-147`, `:184`, `:191-196`
  at `bfa402d`. The names draw, and no ID is handed to the client, so P2.
- **Test:** `tests/test_showcase.lua`, "showcase: every Retail sample board ...".

### TS-6 — smoke rows
- SM-CT-M27 to SM-CT-M30 new, Results blank. SM-CT-M23's expectation names the title CT-20 draws, and its
  pass is withdrawn.

## Deferred carry-overs

- **2026-12-09 TS-10 (P3, Retail): DEFERRED.** The call-out's CANCELED and TIME_UP and a race restart have no
  scenario. `docs/slash-dispatch.md` says why, which is what preview-mode asks of an event with none.
  Question `SIM:2026-12-09:TS-10`.
- **2026-12-26 TS-1, the rest of it (P3, Retail): DEFERRED.** The sample hunter's stats block is last season's
  scale. No client table states a Heroic hunter's ratings, so a true figure needs one read off a character.
  Question `SIM:2026-12-26:TS-1`.

## Left alone

- The suites' own fixtures and two comments that type 3176 beside "Vorasius" build their records by hand and
  read no sample data.
- No sample race is older than a week; the fights carry the history's length for both tabs.

## Upstream items

None.
