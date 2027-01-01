# Combat Trail (Retail and Forever)

![Interface](https://img.shields.io/badge/Midnight-12.1.7-purple)
![Interface](https://img.shields.io/badge/Forever-1.60.1-brown)
![CurseForge Version](https://img.shields.io/curseforge/v/1864863)
<br>
[![License](https://img.shields.io/badge/License-MIT-orange)](LICENSE)
[![Standard](https://img.shields.io/badge/Ka0s-WoW_Addon_Standard-yellow)](https://github.com/tusharsaxena/WowAddonStandards)
[![Tests](https://img.shields.io/badge/Tests-2183%2F2183_passing-green)](docs/automated-tests/RESULTS.md)

![Combat Trail: Your rotation and your DPS, fight by fight](https://media.forgecdn.net/attachments/2505/159/combattrail-showcase-webp.webp)

Combat Trail shows what you and your pet just cast as icons sliding
along two lanes, with tick marks for the global cooldown, so you can watch your rotation while you
play it. Each time you fight, a small DPS window climbs with your damage, draws it as a chart and sets
it against your best fight on the same boss or target.

When the fight ends it is saved with its spells, casts, gear, talents and the consumables you used,
so you can open an old pull next to a new one and see what changed. On Retail there is also Race mode
(the old DPS Race addon, now built in): a timed fight on a training dummy, with a countdown, a buzzer
and your best kept for each dummy and length.

All the numbers come from Blizzard's built-in damage meter, so you don't need another meter running.
Everything can be set up on the addon's page under Settings → AddOns, or from chat with `/ct` (or
`/combattrail`).

Supports Retail and WoW Forever.

## Screenshots

**_Watch your rotation, beat your best_**

![Watch your rotation, beat your best](https://media.forgecdn.net/attachments/2505/160/combattrail-showcase-01-jpg.jpg)

**_Every cast on a trail_**

![Every cast on a trail](https://media.forgecdn.net/attachments/2505/161/combattrail-showcase-02-jpg.jpg)

**_Your fight as it happens_**

![Your fight as it happens](https://media.forgecdn.net/attachments/2505/162/combattrail-showcase-03-jpg.jpg)

**_Race the training dummy_**

![Race the training dummy](https://media.forgecdn.net/attachments/2505/163/combattrail-showcase-04-jpg.jpg)

**_Every fight kept and ranked_**

![Every fight kept and ranked](https://media.forgecdn.net/attachments/2505/164/combattrail-showcase-05-jpg.jpg)

**_Open any fight again_**

![Open any fight again](https://media.forgecdn.net/attachments/2505/165/combattrail-showcase-06-jpg.jpg)

**_Old pull, new pull_**

![Old pull, new pull](https://media.forgecdn.net/attachments/2505/166/combattrail-showcase-07-jpg.jpg)

**_Your casts, lined up_**

![Your casts, lined up](https://media.forgecdn.net/attachments/2505/167/combattrail-showcase-08-jpg.jpg)

**_Nine skins, one click_**

![Nine skins, one click](https://media.forgecdn.net/attachments/2505/168/combattrail-showcase-09-jpg.jpg)

## Usage

### Getting started

The two lanes are there as soon as you log in: the Player lane, with the Pet lane docked under it. Each
cast slides in at the "now" edge and drifts away. A red cross marks a cast that was interrupted or
canceled, and big cooldowns glow. To move the lanes, type `/ct lanes unlock` (or open Edit Mode), drag
them, then `/ct lanes lock`. The lanes have their own lock, so `/ct lock` and `/ct unlock` never touch
them, and **Lock the lanes** on Lanes → General keeps Edit Mode from unlocking them.

The minimap button opens the settings; right-click it for on/off, lock, the HUD, skins, test mode and
the sim. Key bindings for the HUD, the Results window, the lanes and (on Retail) the Race window are
under Options → Keybindings or General → Keybindings. `/ct config` opens the settings, `/ct version`
prints the version, and `/ct enable` and `/ct disable` switch the addon without a reload. `/ct list`,
`/ct get`, `/ct set` and `/ct reset` work on settings by name (`/ct set history.days 14`), and
`/ct resetall` restores every one after asking. `/ct perf` measures what the addon costs in a fight,
and `/ct probe` reports what your client tells addons.

### The lanes

A lane can also sit on your player or pet frame: it finds ElvUI, Shadowed Unit Frames, Cell, PitBull,
Unhalted Unit Frames and Blizzard's frames, or you can type a frame's name. On the Lanes page, pick a
lane at the top to set it up; **Link to Player lane** makes the Pet lane copy the Player lane's look.
`/ct lane pet off` turns a lane off and `/ct lane player on` brings one back, and `/ct lanes toggle`
flips the lanes' lock. Auto attacks are ignored by default; `/ct ignore add Hunter's Mark` hides
another spell (add `pet` for the Pet lane), and `/ct ignore remove`, `list` and `reset` manage the
list.

### The DPS HUD

The DPS HUD opens when a fight starts and fades a few seconds after it ends. It shows the clock, your
target, your damage and DPS with your pet's, a pace bar against your best on that target, a damage chart
marked with your big cooldowns, and your top spells. In combat the game hides the real numbers from
addons, so there are no live percentages or "ahead by" figure; when the fight ends the card fills in
your final damage and DPS, each spell's share, a **New best** chip and whether the fight was saved. A
new best can also pop up a toast, off by default for fights (History → New-best toast). `/ct hud show`
and `/ct hud hide` open and close it, and `/ct hud pin` stops it fading. Its title bar opens
Results, the Combat Sequence, the settings and, on Retail, the Race window. Unlock the HUD and drag its
corner to change the width and the number of spell rows (260 wide with five rows to start); the mouse
wheel scrolls the rest. The corner is hidden while the HUD is locked.

The minimize button folds the HUD, and the Race window beside it, to its title bar. The Results
window, the detached Combat Sequence and a detached Race window have one too.

### The Combat Sequence

The Combat Sequence sits under the HUD's spell rows; the HUD's list button or `/ct sequence` opens and
closes it. It lists the fight newest first: your casts and your pet's, buffs you gain and lose, debuffs
on you and your target, and your death, but no damage. It clears at each pull. Its eye shows filter
chips, and scrolling back pauses it until you press **Resume**. `/ct sequence detach` (or its chevron
button) moves it into its own window and `/ct sequence dock` puts it back. Your 100 newest saved fights keep
their sequence, up to 400 lines each; the Combat Sequence page changes both limits.

### The Results window

A fight is saved if it passes the History page's recording filters: 30 seconds or longer by default (15
on WoW Forever), in the content kinds you leave ticked. Retail's training dummies count as Training
dummies fights, and `/ct dummy add` adds your target to them on either client (`/ct dummy` lists yours,
`/ct dummy remove` takes one off, and `/ct dummy defaults` clears your own so only the built-in ones
count). Open the Results window with `/ct results` or the HUD's chart button.
It lists your fights with filters for character, spec, content, target, difficulty and date; each row
shows the gap to your best (a trophy marks the best), the trinkets and consumables used and your note.
The **Insights** tab (`/ct results insights`) sums up your progress, how consistent each spec is, the
days and hours you fight and your recent bests. On WoW Forever the talent tree with the most points stands in for the spec.

### Fight details

Click a fight to open its detail, from DPS and spells to gear, talents and its saved Combat Sequence.
**Timeline** lines up your casts against another fight, **Compare** sets two fights side by side, and
**View gear** shows your gear and stats. **Edit** on the Usage section fixes what the fight used, and
right-clicking an item there while editing hides it from every fight (History → Usage lists what you
hid). Right-click a fight to add a note, share it to chat, compare with it or delete it. Fights are
kept for 90 days and the oldest go past 500, but one that holds a best stays and does not count toward the 500; `/ct purge` clears old
ones now. The Results window closes when combat starts unless you turn
that off on the History page.

### Race mode

Race mode is Retail only. Walk up to a training dummy and the Race window opens beside the HUD (or use
the HUD's flag, or `/ct race show`; `/ct race hide` closes it and `/ct race toggle` flips it). Pick a
length and press **Arm Race**, or type `/ct race arm 90` (`1:30` and `3m` work too). Your first hit
starts the clock. The window counts down and shows where your best stood at each point. The last ten
seconds count down in the middle of the screen, a voice reads the last five, and the buzzer says STOP
(FAILED if you leave combat or die first, NEW BEST if you beat your best). **Stop Now** takes the
result without waiting for damage still landing. The card shows your score, the gap to your best and
any flags. `/ct race cancel` turns a race into a plain dummy fight, and a `/reload` mid-race picks up
where it left off. `/ct race ignore` manages the spells that never flag a late cast, and
`/ct results races` lists your races. The Race mode page sets auto-arm, the countdown and its voice,
and the scoring rules.

### Test mode, sim and looks

To set things up without fighting, type `/ct test`: the lanes, the HUD and the Results window show
samples until combat starts. On Retail `/ct test race result` (or `idle`, `armed`, `running`) holds a
sample race; on WoW Forever `/ct test notree` shows a character with no talent tree yet.
`/ct test merged` counts the pet's damage as yours, the way the meter does in combat. `/ct sim` plays
a made-up fight in real time; `/ct sim newbest`, `behind`, `first`, `short` or `lost` picks the
ending, and on Retail `race-newbest`, `race-died` and six more play a race. Nothing from either mode
is saved.

`/ct skin` opens the skin picker, which shows each skin on the lanes and the HUD in test mode;
**Apply** keeps your pick, and closing the picker puts everything back. Every window and the lanes
fade in and out (0.2 seconds each way to start); General → Window turns the fade off or changes how
long it takes. Tool window scale on the same tab resizes the skin picker, the simulator panel and the
debug windows.

Everything else is on the addon's page under Settings → AddOns, which `/ct config` opens, and
`/ct help` (or `/combattrail help`) lists every command.

## How the trail and the HUD work

- Each lane listens to the game's own cast events for you or your pet. A finished cast adds its icon
  at the "now" edge, and every icon slides away at a steady speed, so its distance from the edge is how
  long ago you cast it.
- A fight starts when you enter combat and follows Blizzard's damage meter: one meter session is one
  fight. Feign Death, Vanish and Shadowmeld don't split a fight if you're back in combat within a few
  seconds, and a boss the meter split in two is joined back into one fight.
- During the fight the HUD copies the meter's numbers straight into its bars and text, so it always
  shows what the meter shows.
- A few seconds after you leave combat and your damage stops, Combat Trail reads the fight's
  totals from the meter. Your DPS is your damage plus your pet's, divided by the length of the fight.
- The fight is saved if it passes the recording filters. Your best on a boss or target is the saved
  fight with the highest DPS for that character, spec and difficulty, worked out from your saved fights each time.
- A race is the same fight with a clock on it: only the damage done between your first hit and the
  buzzer counts, and the best is kept per character, spec, kind of dummy and race length.

## FAQ

| Question | Answer |
|---|---|
| Do I need to install anything else? | No. Everything the addon needs comes inside it, and it reads Blizzard's own damage meter, so no other meter is needed. |
| Does it work on WoW Forever? | Yes, from the same download. Delves, arenas and Mythic+ don't exist there, so their settings and filters don't appear, and Race mode is Retail only. Profiles don't carry over between the two games, because each keeps its own saved settings. |
| Why doesn't the HUD show percentages or how far ahead I am while I fight? | In combat the game hides the meter's numbers from addons. An addon can put them in a bar or print them, but it can't divide, add or compare them. The card has the percentages and the difference once combat ends. |
| Why can't I see the damage chart of an older fight? | The chart is built from the meter's in-combat numbers, which the game won't let addons save. A fight keeps its chart until you reload or log out. Everything else about it is saved. |
| Why wasn't my fight saved? | It was shorter than the minimum length, its content is unticked in the History page's recording filters, or the meter lost it (a reset or a logout before it was read). The card says which. |
| Why is my DPS a little different from Blizzard's meter? | Combat Trail adds your pet's damage to yours and divides by the fight's length as the meter reports it. The meter's own DPS figure is saved with the fight too, in the *Meter DPS* box. |
| Does it read the combat log? | No. Everything comes from the damage meter and the game's cast and aura events. That's why the Combat Sequence shows the order of your casts, buffs and debuffs but no damage per hit. |
| Why does the Combat Sequence show no buffs or debuffs during a fight on WoW Forever? | WoW Forever hides buffs and debuffs from addons during combat, so those rows only show the changes read as combat ends. Your casts and your pet's still show throughout. |
| What happened to DPS Race? | It's Race mode now, on Retail, inside Combat Trail. Races are saved in the same history as your other fights. |
| Why did my race end early when combat dropped for a moment? | A race ends the first time you leave combat before the buzzer, even when Feign Death or Vanish keeps the fight itself going. That race is incomplete, and an incomplete race never counts as a best. |
| Why is my race flagged? | Usually because a cast started after the buzzer's grace, your damage started again after a pause, you reloaded after the buzzer, or you died. It's also flagged when the damage meter was still on a session from before you armed the race. The Flags section of its detail says which. A spell on the late-cast ignore list never flags a race. |
| Why does my race score more than it did in DPS Race? | Combat Trail adds your pet's damage to your own, in a race as in any fight. |
| Are my fights shared with anyone? | No. They stay in your own saved settings unless you share one to chat yourself. |

## Troubleshooting

| Symptom | Fix |
|---|---|
| Nothing shows at all | Check that **Enable Ka0s Combat Trail** is ticked on General → Master controls (`/ct enable` ticks it) and that **General visibility** isn't set to *Never*, or to a combat state you're not in. |
| The HUD stays empty in a fight | Make sure Blizzard's damage meter is on. The HUD reads its numbers from it. |
| A lane doesn't show | Try `/ct lane player on`, then check the lane's Visibility tab: it may be set to show only in combat, or to hide while mounted or resting. |
| A lane I put on a unit frame moved to the middle of the screen | That frame wasn't found, so the lane went back to a free position. Pick another frame on the Size and position tab, or type the frame's name yourself. |
| I can't move a lane | The lanes have their own lock. Type `/ct lanes unlock`, and untick **Lock the lanes** on Lanes → General if you want Edit Mode to move them. |
| A spell I don't care about fills the lane | Type `/ct ignore add` and the spell's name, or add it on the lane's Ignored spells tab. |
| I can't find the HUD or the Results window | `/ct hud show` or `/ct results`. **Reset position** on General → Master controls puts every window back where it started. |
| The sim won't start | It doesn't run in combat, in test mode, in an instance or in a group. Chat says which. |
| The settings panel won't open | It doesn't open in combat. Try again once combat ends. |
| Something looks wrong and I want to report it | Follow [Reporting a bug](#reporting-a-bug) below. |

## Reporting a bug

- Type `/ct debug on` and reproduce the bug.
- Type `/ct diagnostics`.
- If the debug window isn't open, open it with `/ct debug`. Press **Copy**, copy the entire output, and include it with your bug report.

The report is added after the debug trace in the same window, so one copy carries both.

## Issues and feature requests

Bugs, ideas and planned work all go in the GitHub issue tracker:
[https://github.com/tusharsaxena/CombatTrail/issues](https://github.com/tusharsaxena/CombatTrail/issues).
Please file reports there rather than in comments, so nothing gets lost.

## Version History

| Version | Date | Highlights |
|---|---|---|
| 2.3.0 | 2027-01-02 | - Fights are now kept for 90 days by default, up from 7, and a fight that holds a best no longer counts toward the saved fight limit<br>- Added a When You Fight chart to Insights, showing the days and hours you fight, and changing an Insights filter no longer freezes the game for a moment when you have hundreds of saved fights<br>- Added sliders for each cast lane's now line width and glow thickness, and a Tool window scale setting for the debug console, the simulator and the other tool windows<br>- Fixed Label text and Frame by name in the lane settings: both showed an empty dropdown, and you can now type in them<br>- Fixed the live DPS showing a long tail of decimals, and the HUD's damage chart filling up too early for pet classes |
| 2.2.0 | 2026-12-26 | - The Results window stays quick with a long fight history: the fight list, its filters, Insights, the Timeline and Compare keep their work between redraws, and the History tab counts the saved fights' size a few at a time instead of all at once<br>- Race mode's Callout tab has three new settings: Opacity, Tag line scale and Fade-out duration<br>- Game icons are cropped the same way in every window<br>- The debug console and the perf panel now read "Combat Trail" in their title bars<br>- Test mode's sample fights on Retail wear 12.1.7 gear, with a current trinket and potion |
| 2.1.0 | 2026-12-17 | - Added a minimize mark to the DPS HUD, the Race window, the Results window and the detached Combat Sequence: it folds the window to its title bar, and a folded window reads TEST or SIM in test mode or a sim<br>- The windows, the DPS HUD and the cast lanes fade in and out. Settings > General gained a Window tab to turn the fade off or set how long it takes<br>- A locked window hides its resize grip, and the title bar can no longer be hidden. The Global font scale setting, which did nothing, is gone<br>- Fixed the DPS HUD footer on WoW Forever for a character with no talent tree read yet: it showed nothing and now shows the name |
| 2.0.0 | 2026-12-13 | - First release, on Retail and WoW Forever: Player and Pet cast lanes, a live DPS HUD on every fight, and a saved history of your fights with detail, timeline, compare and gear view. On WoW Forever the talent tree with the most points stands in for the spec<br>- DPS Race merged in as Race mode on Retail: the Race window docks beside the DPS HUD, with a spoken countdown and buzzer, race boards, auto-arm near a training dummy, resume after a `/reload`, the new-best toast and an Insights tab over every fight<br>- Added the Combat Sequence (`/ct sequence`): your casts and your pet's, the buffs and debuffs on you and your target, and your death, in order, under the HUD's spell rows or in its own window, and saved with each fight<br>- The Results window gained Used and Note columns, notes on any fight and folding sections in the detail. Compare paints this fight yellow and the other blue and lists the trinkets and consumables each used<br>- Added training dummies on both clients with your own list (`/ct dummy`), and `/ct test` and `/ct sim` to set up the windows out of combat. Fights are saved from 30 s on Retail and 15 s on WoW Forever |

## Credits

The window controls, the debug console, the skin picker and the buttons in the Results window and the Timeline draw icons from [Open Iconic](https://github.com/iconic/open-iconic) by Waybury (MIT), and the status marks, the trophy and the pet's paw come from [Phosphor](https://github.com/phosphor-icons/core) by Phosphor Icons (MIT). Only the icons this addon draws are included, each set with its license file beside it.

The spoken countdown voices are eight packs, synthesized by machine; no person recorded them. Seven come from [Piper](https://github.com/OHF-Voice/piper1-gpl) and its [piper-voices](https://huggingface.co/rhasspy/piper-voices) models (MIT), and one from [Kokoro](https://huggingface.co/hexgrad/Kokoro-82M). Each pack ships with its credits and license files beside it.

- **Arena announcer (John)**, the default voice: the Male (John) clips below, reworked into an arena-announcer sound (pitch, EQ, compression, saturation and a hall reverb). Its source is public domain.
- **Female (Kathleen)**: Piper's `en_US-kathleen-medium`, built on the kathleen dataset of the [Nabu Casa Voice Datasets](https://github.com/OHF-Voice/voice-datasets) (CC0 1.0). It was fine-tuned from a base model trained on reader 92 (Cori Samuel) of the [Hi-Fi Multi-Speaker English TTS Dataset](https://www.openslr.org/109/) by Bakhturina, Lavrukhin, Ginsburg and Zhang, NVIDIA Corporation, Interspeech 2021, licensed [CC BY 4.0](https://creativecommons.org/licenses/by/4.0/). The base model was fine-tuned on another speaker, and the clips are that model's output, trimmed and normalized.
- **Female (Bella)**: Kokoro-82M v1.0's `af_bella` voice by hexgrad (Apache 2.0), on the StyleTTS 2 architecture, run through kokoro-onnx. Its training data includes the SIWIS French Speech Synthesis Database by Junichi Yamagishi, Pierre-Edouard Honnet, Philip Garner and Alexandros Lazaridis, University of Edinburgh ([doi.org/10.7488/ds/1705](https://doi.org/10.7488/ds/1705)), licensed [CC BY 4.0](https://creativecommons.org/licenses/by/4.0/), and Koniwa `tnc`, read-aloud audio by the announcers of TV Nishi-Nippon ([tnc.co.jp/forchildren/roudoku](https://www.tnc.co.jp/forchildren/roudoku)), collected in [Koniwa](https://github.com/koniwa/koniwa) (maintained by shirayu), licensed [CC BY 3.0](https://creativecommons.org/licenses/by/3.0/). That audio was one part of the model's training data, and the clips are the model's output, resampled, trimmed and normalized. The rest of Kokoro's training data is not published, and part of it is synthetic audio from closed commercial voices, so its terms cannot be checked; the pack's `CREDITS.md` records that caveat.
- **Female (Kristin)** and **Female (Cori)**: Piper's `en_US-kristin-medium` and `en_GB-cori-high`. **Male (John)** and **Male (Norman)**: Piper's `en_US-john-medium` (fine-tuned from kristin) and `en_US-norman-medium`. All four were trained on [LibriVox](https://librivox.org) recordings assembled by [Bryce Beattie](https://brycebeattie.com/files/tts/), public domain; credited here as a courtesy.
- **Male (Joe)**: Piper's `en_US-joe-medium`, built on the joe dataset of the Nabu Casa Voice Datasets (CC0 1.0), fine-tuned from Piper's `nl_BE-rdh-medium` (CC0 1.0); credited as a courtesy.
