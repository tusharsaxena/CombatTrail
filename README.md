# Combat Trail (Retail and Forever)

![WoW](https://img.shields.io/badge/WoW-Midnight_12.1.7_and_Forever_1.60.1-purple)
![CurseForge Version](https://img.shields.io/curseforge/v/1864863)
![License](https://img.shields.io/badge/License-MIT-orange)
![Standard](https://img.shields.io/badge/Ka0s-WoW_Addon_Standard-yellow)
![Tests](https://img.shields.io/badge/Tests-1970%2F1970_passing-green)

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

Screenshots will be added here before the first CurseForge release.

## Usage

The two lanes are there as soon as you log in: the Player lane, with the Pet lane docked under it.
Each cast slides in at the "now" edge and drifts away until it fades out. A red cross marks a cast
that was interrupted or canceled, and big cooldowns glow. To move the lanes, type `/ct lanes unlock`
(or open Edit Mode), drag them where you want them, then `/ct lanes lock`; `/ct lanes toggle` flips
between the two. The lanes have a lock of their own, so `/ct lock` and `/ct unlock` never touch
them, and **Lock the lanes** on Lanes → General keeps Edit Mode from unlocking them.

A lane can also sit on your player or pet frame. It finds ElvUI, Shadowed Unit Frames, Cell, PitBull,
Unhalted Unit Frames and Blizzard's own frames by itself, or you can type any frame's name. The Lanes
page has a lane picker at the top and seven tabs for the lane it names: general, size and position,
icons, background and border, ticks and the label, when it shows, and its ignored spells. Tick
**Link to Player lane** on the Pet lane and it copies the Player lane's look while keeping its own
place and label. `/ct lane pet off` turns a lane off from chat, and `/ct lane player on` brings one
back. Auto attacks are ignored out of the box. `/ct ignore add Hunter's Mark` hides another spell from
the Player lane (add `pet` at the end for the Pet lane), and `/ct ignore remove`, `/ct ignore list` and
`/ct ignore reset` look after the list.

The DPS HUD opens when a fight starts and fades a few seconds after it ends. It shows the fight clock,
who you're fighting, your damage and DPS with your pet's beside them, a pace bar against your best
fight on that boss or target, a damage chart marked with your big cooldowns, and your top spells, pet
spells marked with a paw. During the fight the game hides the real numbers from addons. The HUD can
show them but can't do math on them, so there are no live percentages and no "ahead by" figure until
the fight is over. Then the card fills in your final damage and DPS, each spell's share, a **New best** chip when you beat
your best, and whether the fight was saved. A new best can also pop up a toast. Fight toasts start
off, and you turn them on under History → New-best toast.

`/ct hud show` and `/ct hud hide` open and close the HUD, and `/ct hud pin` stops it fading. Its title
bar has buttons for Results, the Combat Sequence, Lock, Settings and Close, plus a flag for the Race
window on Retail while Race mode is on. It starts 260 wide with five spell bars. Unlock it and drag its
corner to change the width and the number of rows. Roll the mouse wheel over the spells to see the
rest. The DPS HUD page sets when it opens, what it paces against, how often it updates and how each
part looks.

The Combat Sequence sits under the HUD's spell rows, and the list button on the HUD, or `/ct sequence`
(`/ct log` works too), opens and closes it. It lists what happened in the fight, newest at the top:
your casts and your pet's, the buffs you gain and lose, the debuffs on you and on your target, and
your death. There's no damage in it, because the game gives addons no per-hit numbers. It clears at
each pull and keeps adding lines after the fight until the next one. The eye beside its heading shows filter chips for
Casts, Pet, Buffs and Debuffs, and scrolling back with the mouse wheel pauses it until you press
**Resume**. `/ct sequence detach` (or its right-chevron button) moves it into a window of its own that
you can drag and resize anywhere, and `/ct sequence dock` puts it back. The Combat Sequence page
covers the rest, including how many lines each fight saves (400 by default, up to 1000).

A fight is saved if it passes the recording filters on the History page: 30 seconds or longer by
default (15 on WoW Forever), in the kinds of content you leave ticked. A fight on a training dummy is
saved as a Training dummies fight. Retail's built-in dummies count, and so does any creature you add
with `/ct dummy add` while it's your target, on either client. `/ct dummy` lists yours and
`/ct dummy remove` takes one off. Open the Results window with `/ct results` or the chart button on
the HUD. It lists your fights with filters for character, spec, content, boss or target, difficulty
and date, grouped by day and character unless you pick another grouping. Each row shows how far the
fight sits from the best, a trophy on the best itself, the trinkets and consumables used and the start
of your note. The **Insights** tab (`/ct results insights`) adds up every fight the filters let
through: your progress, how consistent each spec is, and your recent new bests. On WoW Forever, which
has no specializations, the talent tree you spent the most points in stands in for the spec.

Click a fight to open its detail: damage, DPS, the gap to the best, its spells, gear, talents, what it
used and its saved Combat Sequence, each section folding under its own arrow. From there **Timeline**
shows when you cast each ability next to another fight, **Compare** sets two fights side by side spell
by spell, and **View gear** lays out the gear and stats you pulled with. Right-click a fight to add a
note, share it to chat, compare with it or delete it. Fights are kept for 7 days and the oldest go
once there are more than 500, but a fight that holds a best stays. `/ct purge` clears old ones right
away. The damage chart only lasts until you reload
or log out, because the game won't let addons save the in-combat numbers. The Results window closes
when combat starts unless you turn that off on the History page.

Race mode is on Retail only. Walk up to a training dummy and the Race window opens flush beside the
DPS HUD (or use the HUD's flag, or `/ct race show`). Pick a length (0:30, 1:00, 2:00, 3:00, 5:00, or
Custom up to 15:00), check your best and your top three races on that dummy, and press **Arm Race**,
or type `/ct race arm 90` (`1:30` and `3m` work too). Your first hit starts the clock. While it runs,
the Race window counts down over a bar that turns from green to yellow to red, and shows where your
best stood at this second and at each quarter of the race. The last ten seconds count down in big
numbers in the middle of the screen, a voice reads the last five, and the buzzer shows and says STOP.
Leave combat or die before the buzzer and it says FAILED; beat your best and it says NEW BEST. You
pick the voice from eight on the Race mode page, an arena announcer by default.

After the buzzer the window shows the damage still landing, with **Stop Now** to take the result
without waiting. The result card gives your score, your race DPS, how it compares to your best and any flags, such as a
cast started after the buzzer or dying. **New Race** starts again, **Open** shows the race in the
Results window and **Share** posts it to chat.

`/ct race cancel` calls a race off and the fight goes on as a plain dummy fight. A race you leave
before the buzzer is saved as incomplete and never counts as a best, and a `/reload` mid-race picks up
where it left off. `/ct race ignore` shows the spells that never flag a race when cast late, and can
add or remove them. In the Results window, `/ct results races` (or the Fights / Races / All filter)
lists your races with their own filters, and Insights gets race sections. The Race mode page holds the
switch, the default length, auto-show and auto-arm near a dummy, the countdown and buzzer, the scoring
rules, the center call-out's look and voice, and where the Race window sits.

To set things up without fighting, type `/ct test`. The lanes loop sample casts, the HUD holds a
made-up fight and the Results window opens on a made-up history, each marked as samples, and test mode
switches off when combat starts. On Retail `/ct test race result` (or `idle`, `armed`, `running`)
holds a sample race in the Race window. `/ct sim` opens a small step window that plays a made-up fight
in real time, from the first hit to the card and on into the Results window; `/ct sim newbest`,
`behind`, `first`, `short` or `lost` picks the ending, and on Retail `race-newbest`, `race-died` and
six more play a race. The sim doesn't run in combat, in test mode, in an instance or in a group.
Nothing from either is ever saved. `/ct skin` opens the skin picker: while it's up the lanes and the
HUD show in test mode so you can see each skin on them (the eye beside the list turns that off and
on), **Apply** keeps the skin you picked, and closing the picker puts everything back.

The minimap button opens the settings, and its right-click menu turns the addon on or off, locks the
HUD and windows, shows the HUD, picks a skin, and toggles test mode or the sim. You can bind keys to
toggle the HUD, the Results window, the lanes and, on Retail, the Race window, under Options →
Keybindings or on General → Keybindings. `/ct enable` and `/ct disable` turn the addon on and off
without a reload, and `/ct config` opens the settings. `/ct list` shows every setting, `/ct get`,
`/ct set` and `/ct reset` read, change or reset one by name (`/ct set history.days 14`), and
`/ct resetall` puts every setting back after asking. `/ct version` prints the version, `/ct perf`
measures what the addon costs you during a fight, and `/ct probe` reports what your client tells
addons about the meter, your casts and your pet.

Everything else is on the addon's page under Settings → AddOns, and `/ct help` (or `/combattrail help`)
lists every command.

## How the trail and the HUD work

- Each lane listens to the game's own cast events for you or your pet. A finished cast adds its icon
  at the "now" edge, and every icon slides away at a steady speed, so its distance from the edge is how
  long ago you cast it.
- A fight starts when you enter combat and follows Blizzard's damage meter: one meter session is one
  fight. Feign Death, Vanish and Shadowmeld don't split a fight if you're back in combat within a few
  seconds, and a boss the meter split in two is joined back into one fight.
- During the fight the HUD copies the meter's numbers straight into its bars and text, so it always
  shows what the meter shows.
- A couple of seconds after you leave combat and your damage stops, Combat Trail reads the fight's
  totals from the meter. Your DPS is your damage plus your pet's, divided by the length of the fight.
- The fight is saved if it passes the recording filters. Your best on a boss or target is the saved
  fight with the highest DPS for that character and spec, worked out from your saved fights each time.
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
| Why is my race flagged? | A cast started after the buzzer's grace, your damage started again after a pause, you reloaded after the buzzer, or you died. The Flags section of its detail says which. A spell on the late-cast ignore list never flags a race. |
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
| 0.1.0 | Unreleased | - First release: Player and Pet cast lanes, a live DPS HUD on every fight, and a saved history of your fights with detail, timeline, compare and gear view, on Retail and WoW Forever<br>- From the first in-game feedback: a smaller HUD that matches DPS Race, sized by its number of spell bars (five by default) with a grip and wheel scrolling, and bars in one shared palette; live DPS never shows raw decimals<br>- Fights against the same target are told apart by its level and NPC ID, gear is saved once per equipment set, and the History page and its purge button keep their standard names (older saved fights are cleared once)<br>- The Results window closes when combat starts and gains Used and Note columns, notes on any fight, a resizable Character column and folding sections in the detail<br>- Compare paints this fight yellow and the other blue and lists the trinkets and consumables each used; the timeline draws casts as icons or ticks, yours and your pet's in their own colors<br>- On WoW Forever, the talent tree with the most points stands in for the spec<br>- Race mode on Retail: DPS Race merged in, with the Race window docked beside the DPS HUD (a Race button on the HUD's title bar, both opening near a training dummy, one clock beat for both), a spoken center countdown and buzzer, race boards, auto-show and auto-arm near a training dummy, resume after a `/reload`, the new-best toast, races in the Results window and a new Insights tab over every fight<br>- The Combat Sequence: your casts and your pet's, the buffs gained and lost on you, the debuffs on you and your target, and your death, in order and with no amounts, under the HUD's spell rows or in a window of its own (`/ct sequence`, `/ct log` still works), cleared at each pull, and saved with each fight as a section of its detail<br>- Training dummies on both clients, with your own list (`/ct dummy`); fights are saved from 30 s on Retail and 15 s on WoW Forever, scenarios included |

## Credits

The window controls, the debug console, the skin picker and the Results window's buttons draw icons from [Open Iconic](https://github.com/iconic/open-iconic) by Waybury (MIT), and the status marks, the trophy and the pet's paw come from [Phosphor](https://github.com/phosphor-icons/core) by Phosphor Icons (MIT). Only the icons this addon draws are included, each set with its license file beside it.

The spoken countdown voices are eight packs, synthesized by machine; no person recorded them. Seven come from [Piper](https://github.com/OHF-Voice/piper1-gpl) and its [piper-voices](https://huggingface.co/rhasspy/piper-voices) models (MIT), and one from [Kokoro](https://huggingface.co/hexgrad/Kokoro-82M). Each pack ships with its credits and license files beside it.

- **Arena announcer (John)**, the default voice: the Male (John) clips below, reworked into an arena-announcer sound (pitch, EQ, compression, saturation and a hall reverb). Its source is public domain.
- **Female (Kathleen)**: Piper's `en_US-kathleen-medium`, built on the kathleen dataset of the [Nabu Casa Voice Datasets](https://github.com/OHF-Voice/voice-datasets) (CC0 1.0). It was fine-tuned from a base model trained on reader 92 (Cori Samuel) of the [Hi-Fi Multi-Speaker English TTS Dataset](https://www.openslr.org/109/) by Bakhturina, Lavrukhin, Ginsburg and Zhang, NVIDIA Corporation, Interspeech 2021, licensed [CC BY 4.0](https://creativecommons.org/licenses/by/4.0/). The base model was fine-tuned on another speaker, and the clips are that model's output, trimmed and normalized.
- **Female (Bella)**: Kokoro-82M v1.0's `af_bella` voice by hexgrad (Apache 2.0), on the StyleTTS 2 architecture, run through kokoro-onnx. Its training data includes the SIWIS French Speech Synthesis Database by Junichi Yamagishi, Pierre-Edouard Honnet, Philip Garner and Alexandros Lazaridis, University of Edinburgh ([doi.org/10.7488/ds/1705](https://doi.org/10.7488/ds/1705)), licensed [CC BY 4.0](https://creativecommons.org/licenses/by/4.0/), and Koniwa `tnc`, read-aloud audio by the announcers of TV Nishi-Nippon ([tnc.co.jp/forchildren/roudoku](https://www.tnc.co.jp/forchildren/roudoku)), collected in [Koniwa](https://github.com/koniwa/koniwa) (maintained by shirayu), licensed [CC BY 3.0](https://creativecommons.org/licenses/by/3.0/). That audio was one part of the model's training data, and the clips are the model's output, resampled, trimmed and normalized. The rest of Kokoro's training data is not published, and part of it is synthetic audio from closed commercial voices, so its terms cannot be checked; the pack's `CREDITS.md` records that caveat.
- **Female (Kristin)** and **Female (Cori)**: Piper's `en_US-kristin-medium` and `en_GB-cori-high`. **Male (John)** and **Male (Norman)**: Piper's `en_US-john-medium` (fine-tuned from kristin) and `en_US-norman-medium`. All four were trained on [LibriVox](https://librivox.org) recordings assembled by [Bryce Beattie](https://brycebeattie.com/files/tts/), public domain; credited here as a courtesy.
- **Male (Joe)**: Piper's `en_US-joe-medium`, built on the joe dataset of the Nabu Casa Voice Datasets (CC0 1.0), fine-tuned from Piper's `nl_BE-rdh-medium` (CC0 1.0); credited as a courtesy.
