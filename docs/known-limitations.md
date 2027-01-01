# Known limitations — Ka0s Combat Trail

What v2.3.0 (Race mode included) cannot do, or does not yet know (documentation-§3, Tier 2). Each line says why. Items
marked *unverified* wait for the owner's in-game checks in [`smoke-tests.md`](smoke-tests.md), and the
owner's open decisions are listed in the plan's *Owner decisions*.

## Imposed by the client

- **No live percentages, sorting or delta on the HUD.** The meter's numbers are secret in combat. The
  HUD copies them into StatusBars and secret-safe text, and the pace bar sets the live fill against
  the paced fight's damage at the same second; it never reads back which is larger.
- **A stored fight's damage chart lasts one session.** The chart's samples are the meter's in-combat
  totals, secret when taken, so they live in memory (`modules/Slices.lua`) and are gone after a reload
  or logout. The rest of the record is the after-combat plain read and is kept.
- **No combat log.** `COMBAT_LOG_EVENT_UNFILTERED` is protected for addons on both clients, so nothing
  a combat log would give (damage taken, per-target damage in combat, absorbs) is read.
- **The Combat Sequence shows no damage.** No event an addon may hear gives your own hits, each with
  its amount, so the Combat Sequence lists the order of your casts, your buffs and debuffs and your
  death, with no Amount column. `UNIT_COMBAT` reports only what you take, and the hit and heal rows it
  fed went with the rename (CSEQ-1), because they read as your own hits.
- **The Combat Sequence records only while a fight's capture is open.** Its aura and death rows run
  from the pull to the fight's end (its casts from a few seconds before the pull). A buff that ends after combat and before the next pull is not a
  row. The casts the lanes hand in after combat still show in the live view.
- **A missed fade over a false one.** On a full aura update, or a `UNIT_AURA` with no update info, the
  unit is walked and diffed against the auras already known. When the walk stops early (a sealed aura
  or ID, a raising read, or the aura limit reached), nothing is written, so a buff that ended during
  that stretch logs its BUFF- late, at the next complete diff, rather than a buff still up reading as
  gone.
- **No in-combat buff or debuff rows on WoW Forever.** In combat the Forever client refuses an
  addon's aura reads (`C_UnitAuras.GetAuraDataByIndex` raises; measured 2026-11-26, build 71139,
  docs/forever-quirks.md), so every diff's walk is incomplete and draws nothing: the Buffs and Debuffs
  rows hold only the changes read as combat ends, before the fight's capture closes. A sealed full update's readable lists
  are still lined (R5-CT-06), and the chips and settings tell the player (R5-CT-07).
- **No buffs on your target.** The Combat Sequence follows only your debuffs on your target (the
  owner's picks, CSEQ-1). A fight saved while it was still the Combat Log keeps its target-buff lines
  on disk, and every view leaves them out, with its hit and heal lines.
- **A secret castGUID costs the dedupe and some interrupt marks.** While castGUIDs are secret, the lane
  cannot match a cast's START to its end, so an off-GCD instant cast closes the cast in flight and a
  later interrupt of that cast is not marked.
- **A secret spell ID skips the ignore list.** The icon still shows (the texture is copied), but an
  ignored spell whose ID arrives secret is not filtered.

## Rests on the meter

- **One fight is one meter session.** If the meter does not split at `ENCOUNTER_START` mid-combat,
  the trash before the boss is part of the boss fight. *Unverified* on both clients.
- **The pet is its own source.** `Meter.PET_SEPARATE = true` assumes the meter reports the pet beside
  the player and that the player's total does not already hold the pet's damage. The probe cannot see
  double counting. On Retail the live total does hold it in combat (the owner's hunter, 2026-12-30: columns past
  the player's own damage a third of the way in), so with no pet part beside it the live figures, the pace bar
  and the damage chart are all the merged damage; the after-combat read splits them. On WoW Forever, out of combat, the pet's source came back
  empty and the player's list held no pet spells (forever-quirks.md): the pet's damage is most likely
  folded into the player's, and fights since show it is: the pet's rows sit in the player's source,
  each named by `creatureName` (forever-quirks.md), and are split out by that name. In combat the
  HUD shows the Pet row whenever a pet is out: when every value the split needs is plain it shows
  the pet's figure and your own part as the main Damage and DPS, as on Retail, and keeps them if the
  pet dies or is dismissed mid-fight; when any is secret, or a row could not be read at all, the Pet
  figure reads a dash and the main figures stay merged (yours and the pet's), because summing secret
  rows, or a partial list, is not allowed. Which of the two a WoW Forever fight gets is *unverified*: `/ct probe`'s
  samples report it (debug.md). A live pet row the meter names no creature on is the pet's only by
  the cast set, which does not know whose Auto Attack is whose.
- **Targets are read after combat, by name.** The fight detail's Targets section (issue #6) comes
  from the meter's EnemyDamageTaken view, which is secret in combat, so the HUD never shows it.
  Enemies of one name are one row (the meter keys them by creature ID), at most ten are kept, and
  a fight stored before this version has none. Solo, the rows sum to your own damage; whether a
  group fight's row counts only yours is not measured.
- **A meter reset mid-fight loses the fight.** It is marked lost and not stored, and the rest of that
  combat is not tracked. A plain fight is never netted against a session the meter already held;
  only a race is (ruling X3: flagged `sharedSession`, its score less what the session held at the
  arm), and its HUD then draws no pace and no chart.
- **Nothing after the settle is read.** Damage that lands more than the settle window after combat
  ends (a long DoT tail on a dummy) is not in the record.

## WoW Forever

- **In-combat behavior is unverified.** The 2026-11-10 probe (build 70862) ran out of combat only:
  whether the meter's values, cast spell IDs and the pet's GUID are secret in combat there is assumed
  to match Retail until the probe reports; its samples' *pet rows in player source* line says which
  of the live Pet figure's two forms (the split or the dash) this client gets (SM-CT-P8).
- **No built-in training dummies.** No dummy creature ID has been measured, so a dummy fight reads as
  open world until the player adds the dummy to their own list (History > Training dummies, or
  `/ct dummy add` on the target).
- **The talent tree stands in for a spec.** WoW Forever answers one class-wide spec, so the tree
  with the most points is the fight's spec (v0.2 plan A4). The probe (build 70862, out of combat)
  found the trees in C_Traits' trait groups, with the talent-tab API absent (forever-quirks.md);
  whether the config, tree or group IDs or a group's points read secret in combat is not measured.
  A tree read sealed in combat (any of those) keeps the session's last plain read, primed at login
  and every stand-up and refreshed by every out-of-combat read, so a respec followed by a pull
  before any out-of-combat read could file that fight under the old tree.
- **The sample history is 32 fights**, against Retail's 51 fights and 16 races, because the Retail-only boards are absent.
- **Spell and item IDs in the sample rotation are partly unverified** in game. On WoW Forever
  (1.60.1 build 70938, 2026-11-14) every spell row drew its name in `/ct test` and `/ct sim` but
  Multi-Shot rank 5 (25294), which that client does not know; the row is now rank 1, 2643, with the
  same timing and size, so the figures did not move (callout plan row C12). The owner passed SM-CT-M5, the
  WoW Forever check of them, on 2026-12-10.

## Design limits of v2.3.0

- **The HUD key cannot close a HUD General visibility is hiding.** While *General visibility* hides
  the displays (Never, or the wrong side of combat), the HUD is still wanted but not up, so the toggle
  reads it as closed and a press keeps it wanted; it shows when the gate lets it. Close it from the HUD itself
  once it shows, or set *General visibility* back to *Always*.
- **Two lanes only**, Player and Pet (target, focus and party lanes are issue #1). The Insights tab
  (issue #2) came with Race mode.
- **The retention settings are per profile while the store is global**, and the 500-fight cap is
  enforced when the purge runs, not on each save.
- **Your own training dummies are per profile, and a fight's content is decided when it is saved.**
  Adding a creature to the list (or switching a built-in off) changes what the next fight on it is;
  a fight stored before keeps the content it was saved with. A built-in cannot be given another
  category, only switched off. A creature whose GUID arrives secret has no creature ID, so it is never
  a dummy (both clients).
- **The HUD has no Pin control in its title bar** (the icon catalog has none); `/ct hud pin` pins
  it. Its fade-out is General > Window's fade (0.2 s to start, off hides at once), and the best line is solid. The pace bar's green (ahead) and red
  (behind) are wherever the client ends the fill. No word, mark or difference figure says which,
  because the live total is secret.
- **Results:** the detail ships collapsed, there are no `results.*` look keys for the table (its bars
  are the palette's blue, with no class-color option), and the Delta column measures against the
  group's best, while the board's best (whatever the filters) shows only in that cell's tooltip,
  the detail and the compare: the list has no Status column (owner, 2026-11-10).
- **The Results window is wider since v0.2.** The Used and Note columns raise the list's
  least width to 972 px (1412 expanded, with the 440 px detail beside it). The window opens at that
  least (owner, 2026-11-11); drag its corner wider to give the Character column's header drag room. On a small screen
  or a large UI scale, lower History → Results window → Scale. A width a profile stored before is
  held to the new least.
- **The compare's "Trinkets and consumables" list has no cap.** Each item used by either fight adds
  a 22 px line (`Compare.USAGE_ROW_H`), so a fight with many consumables makes a tall window that
  relies on being clamped to the screen and can run past it on a small one.
- **By ability icons do not stack.** A lane is 16 px, so casts closer than an icon overlap there and
  only the one on top takes the pointer. At 1x a filler cast every global cooldown reads as a run of
  icons; zoom in to part them, or switch the lanes to *Ticks*.
- **The sim's "short" scenario is 10 s**, judged by the player's own minimum length: with a minimum of
  10 s or less it is saved and its label no longer holds.
- **Outside an encounter, the live pace can use a different board than the saved fight.** The HUD
  paces against the board of the target held at the pull, while the record is filed on the enemy
  that took the most damage. Pull an add and kill the pack leader, and the live view and the over
  card can disagree about a best. Encounters key both on the encounter, so they agree.
- **Two lanes overlapping at the same frame level mix their icons**; the Frame level tooltip says how
  to separate them.
- **The lanes' skin-following defaults** change their look under Ka0s Default (a gold label, a black
  icon border, the skin's glow and background); the owner rules on these at the smoke test.

## Race mode (Retail)

- **A race is read on Combat Trail's settle, not DPS Race's quiet.** The fight owns the read, so a race
  is read 4 s after combat ends at the earliest (the grace), against DPS Race's 2.5 s of quiet (ruling
  X5); *Stop Now* reads at once.
- **A race's score is the session's merged total, the pet's damage included,** so the record's damage
  and the race agree; DPS Race scored the player's own row, so a pet class races higher here.
- **A race ends at the first combat end before the buzzer,** even when Combat Trail's grace carries
  the fight on (Feign Death): the race is incomplete at that moment while the fight's own record runs
  longer (ruling X4).
- **The late-cast judge works by spell ID.** A late cast whose spell ID is sealed always counts, and a
  sealed success is taken as no press only while Auto Shot or Shoot is repeating.
- **A race resumed after a `/reload` keeps no casts, usage or chart from before it.** The race's own
  fields are in `db.global.pendingRaces` from its first hit, so `Race.Resume` carries it on, but the
  casts (and so the cooldowns and the late-cast judge while the loading screen was up), the usage
  snapshot and the chart's samples were in memory. A race read after the reload is flagged
  `reloaded` past its buzzer; one whose combat ended unseen is incomplete at the resume, its real
  combat end unknowable. A resume after a restart of the machine takes its clock from the stored date.
  The HUD goes live on the resumed fight, paced on its race board, from the resume on.
- **A `/reload` mid-fight still drops a plain fight.** Only a race is written before its read; a
  fight in memory is gone with the reload and the rest of that combat is not tracked (the race's
  `Fight.Adopt` seam could carry plain fights too; not done).
- **The late-cast ignore list is per profile while the store is account-wide,** as the Training
  dummies list is: a profile switch re-scores every saved race by the other profile's list.
- **Auto-show and auto-arm see only the training dummies Combat Trail knows** (the built-ins and your
  own list), and with enemy nameplates off only your target counts: a dummy across the room opens
  nothing until you target it. A nameplate that came up in combat with a sealed GUID is counted at the
  next rescan (the debounced hide's), not when it came.
- **Race mode is Retail only.** WoW Forever has no Race mode page, `/ct race` verb, Race window,
  countdown, call-out, race toast or race filter (clients-§4); a race saved on Retail lists there as a fight
  with its race DPS.
- **No launcher entry for the Race window** (ruling X17). The minimap menu is LibKa0s-Launcher's
  fixed set. Its key, *Toggle Race window*, is Retail's alone, in `Bindings_Mainline.xml` (a
  documented deviation); that WoW Forever reads `Bindings.xml` and never lists it waits for the
  owner's in-game check (SM-CT-RM58). `/ct race show`, `toggle` and `arm` work in a macro, and the DPS
  HUD's title bar has a Race button.
- **An incomplete race whose fight carries on keeps the whole fight's total as its score** (ruling
  X16): no meter read is taken at the early combat end, where secrecy is unproven, so its DPS divides
  that total by the fight's race-clock length (first hit to fight end). Incomplete races never count
  on a board, so this only sets the figure shown.
- **A race on a shared session that the meter splits mid-race scores the fresh session only.** The
  race keeps its clock (its record runs from the pull's combat entry, its first hit the race's), but the
  damage and the casts before the split stay with the shared session's fight, and the chart's steps
  before the split are empty.
- **A race whose fight is parked by a new pull waits for that pull's read.** A pull past Combat Trail's
  grace while the race's fight still settles parks it (modules/Fight.lua), and Fight reads parked fights
  with the next settle. The new pull's combat end, death and casts are never the race's.
- **A race's chart, like a fight's, lasts one session.** The race clock shift on the chart and the
  Timeline (ruling X9) reads the part's `firstHit`; a race saved before that field reads as 0, with no
  shift.
- **Race mode off stops new races only.** An armed race is canceled with the switch (or a profile
  that has it off), but one already running when it goes off runs on to its result; the switch never
  touches a saved race.
- **The Race window never says ahead or behind in words during a race.** The race's live damage is a
  secret value: the Race window shows it beside the best's figures (Best by now's *Current*, and your
  reading in each Checkpoint, the DPS HUD's last read) as text and on a thin mini pace bar, which the
  client fills against the best's figure there, so the green or red is where the fill ends. Nothing
  in Lua compares it, so there is no mark, chip or difference figure (the owner's choice, 2026-11-13).
  Best by now and the Checkpoints are the best's straight line at the clock, and a checkpoint shows as
  passed because the clock reached it, not because the damage did. The full live pace is the DPS HUD's
  pace bar.
- **A best saved without a player-only figure paces a pet class on the whole total.** On Retail, where
  the pet has a meter source of its own, the live figure is the player's alone, so the mini pace bars
  set it against the best's player-only line. A best whose record has no player figure has no such
  line, and the bars fall back to its whole figure.
- **A checkpoint passed before a `/reload` shows a dash for your figure.** Its reading was held in
  memory for that race alone, so a resumed race keeps the best's figure there but not yours.
- **`/ct test race running` is a still frame with no center countdown.** By the owner's decision
  (2026-11-14) test mode holds the race clock still at 0:18, so the held sample has no endsAt and
  nothing counts; the countdown and the buzzer's STOP play only in the sim's race scenarios, on the
  sample's running clock (callout plan row C6).
- **CANCELED and TIME UP are never said.** A race says STOP at its buzzer, FAILED as it ends before
  it and NEW BEST at a new best's result, real or sample (callout plan row C9); a cancel says nothing,
  and no race runs out of time past its buzzer. The sim's `newbest` fight also says NEW BEST, which a
  real fight does not: the call-out speaks for races alone.
- **The center call-out's voice packs are not yet listened to in game.** The eight packs (Arena
  announcer (John), the default; Female Kathleen, Kristin, Cori and Bella; Male Joe, John and Norman;
  seven synthesized with Piper, Bella with Kokoro) passed the library's file checks, and the owner
  listened to their sample reels outside the game on 2026-11-14. How each sounds in game, and its
  volume against the game's on the Master channel, waits for SM-CT-RM77 and SM-CT-RM90.
- **The call-out's settings tab is only partly checked in game.** The Race mode page's one Callout tab
  (LibKa0s-Callout-1.0's section on the host's write route: a Preview block over the Look and Sound
  side tabs, the glow's rows as AuraMaster's) passes the headless suites, which draw it through the
  mock panel; the owner passed the side tabs and the Preview block (SM-CT-RM82) and the 20 s countdown
  (SM-CT-RM86) on 2026-12-10. The drag, the glow and each look, the owner's own defaults among them,
  wait for SM-CT-RM81, SM-CT-RM83 to SM-CT-RM85, SM-CT-RM91 and SM-CT-RM92.
- **The call-out's words cannot be changed or muted.** The stock words (STOP, FAILED, NEW BEST and
  the numbers) and their voice are the addon's: the Callout tab has no text or mute per word, and
  `/ct set callout.texts.*` or `callout.muted.*` is refused (callout plan row C11). *Voice* off
  silences them all; *Center-screen countdown* and *Say STOP at the end* turn the race's parts off.
- **Game TTS depends on the voices the client has installed.** The call-out's *Game TTS* voice speaks
  through `C_VoiceChat.SpeakText` with a voice from `C_VoiceChat.GetTtsVoices()`, so a client with
  none installed (or a language pack without English voices) says nothing, and the voice and its rate
  differ by system. Its rows (*Text to speech voice*, *Speech rate*, *Speech volume*) are drawn only
  while the client lists a voice.
- **A resume inside the countdown speaks the number of the moment.** A `/reload` or a stand-up with
  4 s left shows 4 and says it at once (the old countdown showed it silently): the library has no
  silent first number.
- **Only the last five numbers are spoken.** The call-out's `speakFrom` default (5) shows the higher
  numbers silently, where the old cue sounded on every second; there is no GO at the start, as the
  countdown runs to the race's end.
- **The Race window matches the DPS HUD's height only on the left or right.** Above or below the HUD
  it keeps its own height, and it is never shorter than its tallest screen needs, so a HUD shrunk below
  that leaves the Race window taller than the HUD.
