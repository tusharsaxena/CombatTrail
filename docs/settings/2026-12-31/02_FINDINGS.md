# Settings review 2026-12-31: findings

The follow-up to `docs/settings/2026-12-30/`, over what changed since its inventory.

## Coverage now

The changed files draw nothing new that a player could want to set. The timeline's marks are the shared catalog's, and the
new level names keep their old values. No missing setting (SC), no misplaced row (SL), no badly worded row (SR).

## Rulings of 2026-12-30

All 29 are built: D-1 is SET-1, D-2 is SET-2, and D-3 to D-29 are SET-3.

## Side findings

For `/dev-copilot:review`, not changed here:

- The Race window's title in test mode and in the sim asks for a text the locale file does not hold.
  `modules/RaceWindow.lua:454` asks for *Combat Trail · Race · %s*, and `locales/enUS_Race.lua:450` still defines *Combat
  Trail Race · %s*, which nothing uses. The commit that renamed the titles (`24b504f`) left the two apart.
- *Show DPS HUD in combat* off is the same as *Show the HUD: Only when you open it*, except for races. Carried from S-4 of
  the 2026-12-09 rework; still open.
- `defaults/Profile.lua` and some comments still speak of the retired global font scale. Carried from 2026-12-30.
- The clock is drawn about one and a half times its *Font size*. Its tooltip now says so. Carried from 2026-12-30.

## Upstream items

The four of 2026-12-30 stand, and none is asked again. v1.151.0 changed none of them.
