# Sample content checked in the clients' own tables, 2026-12-31

Source: wago.tools' DB2 exports, `wow` 12.1.7.71586 (Retail) and `wowf` 1.60.1.71619 (WoW Forever),
tables DungeonEncounter, Map, Difficulty, SpellName, ItemSparse, BattlemasterListXMap and Creature,
read on 2026-12-31. "Was" is `modules/MockFights.lua` at `bfa402d`.

## Retail boards

| Board | Was | The table says | Now |
|---|---|---|---|
| raid map | The Voidspire, 2912 | 2912 The Voidspire | unchanged |
| vorasius, vorasiusM | 3176 "Vorasius" | 3176 Imperator Averzian; 3177 Vorasius | 3177 "Vorasius" |
| averzian | 3177 "Imperator Averzian" | 3177 Vorasius; 3176 Imperator Averzian | 3176 "Imperator Averzian" |
| salhadaar | 3179 "Fallen-King Salhadaar" | 3179 Fallen-King Salhadaar (2912) | unchanged |
| dungeon | Murder Row, 2813, 3101 "Gutterlord Vex" | 2813 Murder Row; 3101 Kystia Manaheart. No "Gutterlord Vex" in the table | 3101 "Kystia Manaheart" |
| gale | Windrunner Spire, 2805, 3056 "Restless Gale" | 2805 Windrunner Spire; 3056 Emberdawn. No "Restless Gale" | 3056 "Emberdawn" |
| delve | "The Sinkhole", 2689 | 2689 Tak-Rethan Abyss; The Sinkhole is 2687 and 2767, all The War Within's (ExpansionID 10) | Twilight Crypts, 2961 (ExpansionID 11) |
| bg | "Warsong Gulch", 489 | 489 Classic Warsong Gulch; 2106 Warsong Gulch, on BattlemasterList 1014 | 2106 |
| arena | Nagrand Arena, 1505 | 1505 Nagrand Arena | unchanged |

Difficulties 1 Normal, 8 Mythic Keystone, 15 Heroic, 16 Mythic and 208 Delves carry the names the boards
use. Windrunner Spire is a keystone dungeon (MapChallengeMode 557).

## Retail creatures

The client's Creature table names 250496 Ghostclaw Lynx and 239854 Twilight Shadowblade, the open-world
and the delve targets now. It holds none of the ids the old rows typed (240432, 240435, 240437, 241102,
247010, 231606, 245017, 244001), nor any boss, so the bosses and the keystone's trash carry no creature
ID. Where those two creatures stand is not in the table: the names and IDs are checked, the places not.
"Spire Ravager" is a made-up trash name with no ID.

## WoW Forever boards

| Board | Map | Encounter |
|---|---|---|
| vorasius, averzian, salhadaar | 409 Molten Core | 663 Lucifron, 664 Magmadar, 672 Ragnaros |
| dungeon | 329 Stratholme | 484 Baron Rivendare |
| bg | 489 Warsong Gulch | none |

All as the file has them.

## Spells and items

Every rotation spell ID names itself on its client: Retail Bestial Wrath 19574, Call of the Wild 359844,
Barbed Shot 217200, Kill Command 34026 and 83381, Cobra Shot 193455, Black Arrow 466930, Kill Shot 53351,
Multi-Shot 2643, Auto Shot 75, Claw 16827, Beast Cleave 118459, Stomp 201754, Auto Attack 6603, Silverstrike
Trick Shot 1260266, Light's Potential 1236616, Recently Bandaged 11196; WoW Forever Bestial Wrath 19574,
Rapid Fire 3045, Serpent Sting 25295, Aimed Shot 20904, Multi-Shot 2643, Arcane Shot 14287, Auto Shot 75, Claw
3009, Bite 17253, Attack 6603, Devilsaur Glare 24352, Restore Mana 17531, Recently Bandaged 11196. The Retail
gear and potion (249317, 249310, 249324, 249345, 249288, 241308) match ItemSparse. On WoW Forever 18855
and 13444 are in ItemSparse; 16939, 16942, 16938 and 19991 are not in the exported table (the client gets
such items from the server), so they rest on the 2026-12-09 check.
