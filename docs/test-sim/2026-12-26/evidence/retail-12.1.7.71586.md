# Evidence: the Retail sample loadout, `wow` 12.1.7.71586 (test-sim 2026-12-26 TS-1)

Checked 2026-12-26 for `modules/MockFights.lua` and `modules/MockRotations.lua`. The build is the newest
live `wow` build the wago.tools builds API named that day (`https://wago.tools/api/builds/latest`:
`"wow": "12.1.7.71586"`, created 2026-12-18), the TOC's Interface 120107. Each table was fetched whole
as `https://wago.tools/db2/<Table>/csv?build=12.1.7.71586` into the session scratchpad (never the repo);
the rows below are copied from those files, nothing typed by hand.

## Items (ItemSparse, Item)

| ItemID | Name (ItemSparse.Display_lang) | ExpansionID | Item.ClassID / SubclassID / InventoryType | CraftingQualityID | Used as |
|---|---|---|---|---|---|
| 249317 | Frenzy's Rebuke | 11 | 4 / 3 / 1 | 0 | gear slot 1 (head) |
| 249310 | Robes of the Voidbound | 11 | 4 / 3 / 20 | 0 | gear slot 5 (chest) |
| 249324 | Eternal Flame Scaleguards | 11 | 4 / 3 / 7 | 0 | gear slot 7 (legs) |
| 249345 | Ranger-Captain's Iridescent Insignia | 11 | 4 / 0 / 12 | 0 | gear slot 13 + the rotation's trinket |
| 249288 | Ranger-Captain's Lethal Recurve | 11 | 2 / 2 / 15 | 0 | gear slot 16 (bow) |
| 241308 | Light's Potential | 11 | 0 / 1 / 0 | 14 | the rotation's potion |
| 241309 | Light's Potential | 11 | 0 / 1 / 0 | 13 | not used (the lower crafting quality) |

Class 4 subclass 3 is Mail (a hunter's armor); class 2 subclass 2 is Bow; class 0 subclass 1 is Potion.

## Where the gear drops (JournalEncounterItem, JournalEncounter, JournalInstance)

| ItemID | JournalEncounterID | Encounter | DungeonEncounterID | Instance (JournalInstance) |
|---|---|---|---|---|
| 249324 | 2739 | Belo'ren, Child of Al'ar | 3182 | March on Quel'Danas (1308) |
| 249310 | 2733 | Imperator Averzian | 3176 | The Voidspire (1307) |
| 249317 | 2734 | Vorasius | 3177 | The Voidspire (1307) |
| 249288 | 2738 | Crown of the Cosmos | 3181 | The Voidspire (1307) |
| 249345 | 2738 | Crown of the Cosmos | 3181 | The Voidspire (1307) |

## On-use effects (ItemXItemEffect, ItemEffect; TriggerType 0 = on use)

| ItemID | ItemEffectID | TriggerType | SpellID | SpellCategoryID | CategoryCoolDownMSec |
|---|---|---|---|---|---|
| 241308 | 211347 | 0 | 1236616 | 0 | -1 |
| 249345 | 225136 | 1 | 1260265 | 0 | -1 |
| 249345 | 225137 | 0 | 1260266 | 0 | -1 |

## Cooldowns (SpellCooldowns)

| SpellID | RecoveryTime | CategoryRecoveryTime |
|---|---|---|
| 1236616 | 0 | 300000 |
| 1260266 | 180000 | 20000 |

The trinket's row moves to `every = 180, cd = 180000`; the potion keeps `every = 300, cd = 300000`.

## Spell names (SpellName)

| SpellID | Name_lang |
|---|---|
| 1260266 | Silverstrike Trick Shot |
| 1260265 | Ranger-Captain's Iridescent Insignia |
| 1236616 | Light's Potential |
| 19574 | Bestial Wrath |
| 359844 | Call of the Wild |
| 217200 | Barbed Shot |
| 34026 | Kill Command |
| 83381 | Kill Command |
| 193455 | Cobra Shot |
| 466930 | Black Arrow |
| 53351 | Kill Shot |
| 2643 | Multi-Shot |
| 75 | Auto Shot |
| 16827 | Claw |
| 118459 | Beast Cleave |
| 201754 | Stomp |
| 6603 | Auto Attack |
| 11196 | Recently Bandaged |

## Item levels (the Heroic track)

The raid items' bonus tree (ItemXBonusTree 249345 -> 5725, ItemBonusTreeNode) gives ItemContext 5
(Raid Heroic) ItemBonusListGroup 611. Its entries (ItemBonusListGroupEntry) carry bonus type 49, whose
value is an ItemScalingConfig row:

| ItemScalingConfig ID | ItemLevel |
|---|---|
| 219 | 259 |
| 220 | 263 |
| 221 | 266 |
| 222 | 269 |
| 223 | 272 |
| 224 | 276 |
| 225 | 279 |
| 226 | 282 |
| 227 | 285 |

So the Heroic track runs 259 (rank 1, config 219) to 285 (rank 9, config 227). The sample hunter is set to
271.4 and the alt to 266.0, inside it.

## Not changed: the stats block

`MockFights.lua`'s Retail `stats` (primary 41800, ratings and percentages) are still the old scale. No
DB2 table states what a Heroic-geared hunter's ratings come to; deriving them needs the stat budget
and combat-rating curves, and a number that cannot be checked is not set. **Deferred** (see 04_PLAN.md).
