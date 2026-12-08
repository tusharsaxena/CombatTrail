# 03 — Smoke tests (in-client)

This is for what only the game client can verify. The headless suites ran in `01_FINDINGS.md`'s
measurement block. After the changes land, re-run them once as pre-flight:
`~/.claude/dev-copilot/bin/ka0s-bounded lua tests/run.lua`, the same with `KA0S_KIT_CLIENT=forever`,
`~/.claude/dev-copilot/bin/ka0s-bounded luacheck .` and
`python3 -m pytest -q -p no:cacheprovider tools/seeds`. All four must be green.

## Pre-flight

- Use two clients: Retail `## Interface: 120105` and WoW Forever `16001`. Run each section on both unless it
  says otherwise.
- `/console scriptErrors 1` on both clients. Keep BugSack or the default error frame visible.
- Use a character with a pet class (Hunter or Warlock) for the Share and HUD checks, and a training dummy
  nearby.
- Run `/ct debug on` before each section and `/ct debug off` after. Keep the console open for the `Retention`
  and `Share` lines.

## Per-change tests

### C-01 — disabled-state conformance (headless only)

- **Change covered:** C-01, `tests/test_disabled.lua`.
- **Setup:** none in client. This change is headless.
- **Steps:** (1) `/ct disable`. (2) Pull a dummy, cast for 10 s, leave combat. (3) `/ct enable`.
- **Expected:** after (1), the HUD, the lanes and any open window are hidden, and the chat shows
  `general.enabled = false`. During (2) there is no chat line, no frame shows, and no Lua error appears.
  After (3) the lanes show again on the next cast.
- **Pass / Fail:** Pass if (2) produced zero chat lines and zero frames.

### C-02 — complexity reductions

- **Change covered:** C-02, the ten functions reduced below CCN 16.
- **Setup:** pet out. The HUD's *Open when a fight starts* is on.
- **Steps:** (1) Pull a dummy for 30 s with the pet attacking. (2) Hover the HUD's footer, the chart's pace
  strip and one spell row. (3) Open `/ct results`, select the fight, and open its Combat Sequence section.
  (4) On Retail, run `/ct race`, arm a 0:30 race, and open the Race window's settings gear during the idle
  body.
- **Expected:** the HUD's DPS, the Pet row and the spell rows update at the refresh rate. Tooltips open
  in the places `docs/tooltips.md` names. The sequence lists your casts and auras. The race settings open.
  No Lua error appears.
- **Pass / Fail:** Pass if every figure moves during (1) and no error appears in (1) to (4).

### C-03 — the HUD peel

- **Change covered:** C-03, `modules/Hud_Footer.lua`.
- **Steps:** (1) `/reload`. (2) `/ct hud` to show the HUD. (3) Drag-resize it to its least width, then its
  widest. (4) Pull a dummy.
- **Expected:** the footer draws at every width, with nothing clipped or overlapping, and its figures update
  in combat.
- **Pass / Fail:** Pass if the footer matches the pre-change build's layout at both widths.

### C-04 — the purge waits for combat

- **Change covered:** C-04, `Retention.Sync` deferring in combat.
- **Setup:** History > *Keep fights for* set to 1 day, with at least one stored fight older than a day (or
  `/ct test` sample history), and `/ct debug on`.
- **Steps:** (1) Pull a dummy and stay in combat. (2) `/reload` while still in combat. (3) Stay in combat
  20 s more, then leave combat and wait 70 s.
- **Expected:** no `Retention` purge line during (2) or in combat. Within about 60 s after leaving combat,
  one `Retention` line reads `purged N fight(s)…`, and the Results list shrinks to match.
- **Pass / Fail:** Pass if the purge line appears only after combat ends.

### C-05 — character-safe share cut

- **Change covered:** C-05, the share line never splitting a UTF-8 character.
- **Setup:** a stored fight against a target with a long multibyte name. On a deDE or frFR client, a named
  boss with an accent works. Add a note so the line is long.
- **Steps:** in `/ct results`, select the fight, open *Share*, choose *Say* (or *Whisper* to yourself).
- **Expected:** the message arrives whole, with no replacement glyph at its end and no error.
- **Pass / Fail:** Pass if the received message's last character renders correctly.

### C-06 — docs only

No client check.

### C-07 — re-vendor (the sweep's)

- **Steps:** load CombatTrail together with LootHistory and TradeCraft, then `/ct diagnostics`.
- **Expected:** the report's library section shows one LibKa0s minor per major, matching the provenance tag,
  and no error appears.

## Regression suite

1. `/reload` cleanly on both clients, with no Lua error.
2. Delete the `CombatTrailDB` SavedVariables, then log in. The defaults populate and the first-run skin
   picker shows about 2 s in.
3. Combat enter and leave with the lanes, the HUD and the Combat Sequence drawer visible: casts push,
   the HUD updates, and the fight is stored ("fight … stored" in `/ct debug`).
4. Profiles page: create, copy and reset a profile. Each repaints with its own skin, and the enabled state
   follows the profile.
5. Open every Settings page (General, Lanes, DPS HUD, Combat Sequence, History, Race mode on Retail,
   Profiles) and toggle at least one row on each.
6. `/ct`, `/ct help`, `/ct config`, `/ct version`, `/ct diagnostics` all answer, and still answer after
   `/ct disable`.

## Cross-addon in-client check

With the whole roster loaded, type each roster addon's root slash and confirm it reaches its own addon.
`/ct` and `/combattrail` must reach Combat Trail. Note the ratified CTMod deviation in
`docs/ARCHITECTURE.md`. Then open Settings > AddOns and confirm each addon appears exactly once, and
each multi-page addon's pages appear once each.

## Performance spot-check (F-004 only)

`/ct perf` two-arm capture per the standard's protocol, recorded through `/dev-copilot:wow-perf-analysis`
as a frozen `docs/perf-analysis/<YYYYMMDD-HHMMSS>/` bundle. Include one in-combat `/reload` in the clean
arm and read the bucket figures, not the frame-time delta. This is evidence that C-04 removed the purge from
the in-combat window.

## Sign-off

| ID | Tested? | Pass/Fail | Notes |
|---|---|---|---|
| C-01 | | | |
| C-02 | | | |
| C-03 | | | |
| C-04 | | | |
| C-05 | | | |
| C-06 | n/a | n/a | docs only |
| C-07 | | | the sweep's re-vendor |
