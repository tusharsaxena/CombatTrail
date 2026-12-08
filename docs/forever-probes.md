# Forever probes — Ka0s Combat Trail

The in-game facts the WoW Forever port still leaves open: client behavior the code assumes or guards
against that the owner has not yet measured in game (documentation-§3, Tier 2, `forever-probes.md`).
Each probe says what to do, what to read and **what the code assumes today**, so a different answer is
a finding and not a surprise.

Run them on the WoW Forever client (build 1.60.1 or later) and record the answer on the probe's
`Result:` line with the date and the client build. These are the owner's to run; an agent never fills
a result. An answered entry stays on this sheet as its record, and a result that contradicts the
default becomes a finding in `docs/forever-quirks.md` → *CombatTrail-specific quirks*
(forever-quirks-§1).

The verb is `/ct probe` (slash-commands-§2); its steps are in `docs/smoke-tests.md`, *The probe*.

## The meter

**P1. Is the pet its own meter source in combat? (SM-CT-P4 on Forever.)** On a Hunter with a pet
out, type `/ct probe start`, fight a training dummy for at least ten seconds, then type `/ct probe`
and copy the report. Read: the **pet is separate source** line of the in-combat (+5 s) sample, and
that sample's *pet rows in player source* line (SM-CT-P8). Out of combat (2026-11-10, build 70862)
the pet's GUID answered an empty source and the player's spell list held no pet spells
(`docs/forever-quirks.md`, *The pet is not its own meter source on WoW Forever out of combat*); in
combat it is unmeasured. **Assumes:** `Meter.PET_SEPARATE` stays `true` (`modules/Meter.lua`): the
pet's own source is asked for, and when it comes back empty `ReadFinal` moves the player's rows that
are the pet's (a row the meter names a creature on, else a spell the cast set names) to a pet part, so
a zero pet adds nothing and no damage is counted twice. Result:
