# CombatTrail: what is owed, 2026-12-30

## The owner, in game

Load check, one new dated result per client: SM-CT-L13 `docs/smoke-tests.md:115`, on Retail and on Forever (B7; the last ones are from 2026-12-25, before the tag).

Smoke checks (B8), all blank:

- SM-CT-FD15 `docs/smoke-tests.md:362`: new, both clients
- SM-CT-R46 `docs/smoke-tests.md:427`: new, both clients
- SM-CT-RM52 `docs/smoke-tests.md:637`: its line changed since the tag (Retail)
- SM-CT-RM71 `docs/smoke-tests.md:656`: its line changed since the tag (Retail)
- SM-CT-FB1 `docs/smoke-tests.md:748`: new
- SM-CT-FB2 `docs/smoke-tests.md:749`: new
- SM-CT-FB3 `docs/smoke-tests.md:750`: new
- SM-CT-FB4 `docs/smoke-tests.md:751`: new
- SM-CT-FB5 `docs/smoke-tests.md:752`: new (Retail)
- SM-CT-FB6 `docs/smoke-tests.md:753`: new
- SM-CT-FB7 `docs/smoke-tests.md:754`: new

Also from an earlier step: name the current Retail fight buffs for the Used column (`docs/smoke-tests.md:416`).

## The owner, a decision

- Version: 2.3.0, to confirm.
- Warnings to read: W1, W2, W3, W5, W6 (`01_CHECKLIST.md`).
- 15 Forever seed rows wait for the owner's review. They are not saved as questions yet, because the Forever half of the seeds step could not run.

Open questions: 96, none answered. None blocks a release by itself; each changes files, so an answer comes before the battery.

### Audit rows (8)

| Id | Question | Evidence | Recommendation |
|---|---|---|---|
| CT-01 | Widen the disabled-state test so it also checks the lanes, the Race and Combat Sequence windows and leftover OnUpdate scripts? (05_EXECUTION_PLAN.md step 1.1; slash-commands-§7; Low, a MUST) | `tests/test_disabled.lua:116` | Yes. Test only, no change in game. |
| CT-03 | Add the six missing tests that the addon's stand-ins for an absent library answer every call it makes? (05_EXECUTION_PLAN.md step 1.2; testing-§8; Low, a MUST) | `core/SkinSetup.lua:615` | Yes. Test only, no change in game. |
| CT-09 | Give three bare frame-level numbers a name in the addon's layers table? (05_EXECUTION_PLAN.md step 1.3; frame-layering-§5; Low, a MUST) | `modules/Hud_Chart.lua:660` | Yes. Same picture in game. |
| CT-12 | Turn the eleven large files accepted three releases in a row into tracked entries with an owner, instead of splitting them now? (05_EXECUTION_PLAN.md step 2.1; performance-§10; Low, a MUST) | `docs/automated-tests/RESULTS.md:168` | Yes, as tracked entries. Splitting eleven files before a release adds risk for no gain in game. |
| CT-20 | Retitle five windows to "Combat Trail · <View>", the form the standard gives every window title? (05_EXECUTION_PLAN.md step 3.1; standalone-windows, *Title text*; Low, a MUST) | `modules/Results.lua:221` | Yes for Results, Compare, Gear view and Ability timeline. For Race, yes if the longer title fits at 260 px, otherwise keep "Race" with a register row. |
| CT-21 | Use the library's own tooltips on the three fade rows of General > Window in place of this addon's wording? (05_EXECUTION_PLAN.md step 3.2; options-ui-§24; Low, a MUST) | `settings/General.lua:170` | Yes. The rows then read the same in every Ka0s addon. |
| CT-22 | Add frame-budget checks for the window folds, the timeline zoom and leaving test or sim mode, which have none today? (05_EXECUTION_PLAN.md step 1.4; performance-§13; Low, a MUST) | `tests/perf.lua:532` | Yes. Test only, no change in game unless a check comes out over budget. |
| CT-23 | Draw the Fight Timeline's zoom in, zoom out and help marks from the shared icon catalog instead of by hand? (05_EXECUTION_PLAN.md step 3.3; library-stack-§8; Low, a MUST) | `modules/Results_Timeline.lua:287` | Yes. It changes the look of three small marks, so a quick look in game is worth it. |

### Settings panel (29)

| Id | Question | Evidence | Recommendation |
|---|---|---|---|
| SETTINGS:gap:modules/LaneRender.lua:line-thickness | Should the lanes get a Now line width and a Glow thickness setting? | `modules/LaneRender.lua:66` | Build. Every other line on a lane already has one. |
| SETTINGS:gap:docs/settings-panel.md:fixed-by-design | Should the 35 values that stay fixed be recorded in a Fixed by design table? | `docs/settings/2026-12-30/03_PROPOSAL.md` | Fixed, all rows as drafted. Name any row you would rather have as a setting. |
| SETTINGS:words:lanes/General | Should the words of Lanes > General be fixed (3 rows)? | `settings/Lanes.lua:200` | Fix. |
| SETTINGS:words:lanes/Size and position | Should the words of Lanes > Size and position be fixed (13 rows)? | `settings/Lanes.lua:209` | Fix. |
| SETTINGS:words:lanes/Icons | Should the words of Lanes > Icons be fixed (11 rows)? | `settings/Lanes.lua:279` | Fix. |
| SETTINGS:words:lanes/Background and border | Should the words of Lanes > Background and border be fixed (7 rows)? | `settings/Lanes.lua:287` | Fix. |
| SETTINGS:words:lanes/Ticks and labels | Should the words of Lanes > Ticks and labels be fixed (9 rows)? | `settings/Lanes.lua:311` | Fix. |
| SETTINGS:words:lanes/Visibility | Should the words of Lanes > Visibility be fixed (14 rows)? | `settings/Lanes.lua:349` | Fix. This tab has a text that misleads. |
| SETTINGS:words:hud/Behavior | Should the words of DPS HUD > Behavior be fixed (11 rows)? | `settings/Hud.lua:165` | Fix. This tab has a text that misleads. |
| SETTINGS:words:hud/Layout | Should the words of DPS HUD > Layout be fixed (9 rows)? | `settings/Hud.lua:206` | Fix. |
| SETTINGS:words:hud/Clock and figures | Should the words of DPS HUD > Clock and figures be fixed (8 rows)? | `settings/Hud.lua:218` | Fix. |
| SETTINGS:words:hud/Damage chart | Should the words of DPS HUD > Damage chart be fixed (5 rows)? | `settings/Hud.lua:250` | Fix. |
| SETTINGS:words:hud/Spell rows | Should the words of DPS HUD > Spell rows be fixed (6 rows)? | `settings/Hud.lua:255` | Fix. |
| SETTINGS:words:hud/Window | Should the words of DPS HUD > Window be fixed (8 rows)? | `settings/Hud.lua:279` | Fix. This tab has a text that misleads. |
| SETTINGS:words:sequence/General | Should the words of Combat Sequence > General be fixed (3 rows)? | `settings/Log.lua:97` | Fix. |
| SETTINGS:words:sequence/Docked drawer | Should the words of Combat Sequence > Docked drawer be fixed (2 rows)? | `settings/Log.lua:104` | Fix. |
| SETTINGS:words:sequence/Detached window | Should the words of Combat Sequence > Detached window be fixed (6 rows)? | `settings/Log.lua:118` | Fix. |
| SETTINGS:words:sequence/Order and display | Should the words of Combat Sequence > Order and display be fixed (9 rows)? | `settings/Log.lua:134` | Fix. This tab has a text that misleads. |
| SETTINGS:words:sequence/What to show | Should the words of Combat Sequence > What to show be fixed (7 rows)? | `settings/Log.lua:161` | Fix. |
| SETTINGS:words:sequence/Storage | Should the words of Combat Sequence > Storage be fixed (9 rows)? | `settings/Log.lua:177` | Fix. This tab has a text that misleads. |
| SETTINGS:words:sequence/Results window | Should the words of Combat Sequence > Results window be fixed (5 rows)? | `settings/Log.lua:196` | Fix. |
| SETTINGS:words:history/Recording filters | Should the words of History > Recording filters be fixed (11 rows)? | `settings/History.lua:102` | Fix. This tab has a text that misleads. |
| SETTINGS:words:history/History | Should the words of History > History be fixed (3 rows)? | `settings/History.lua:126` | Fix. |
| SETTINGS:words:history/Results window | Should the words of History > Results window be fixed (5 rows)? | `settings/History.lua:132` | Fix. |
| SETTINGS:words:history/New-best toast | Should the words of History > New-best toast be fixed (6 rows)? | `settings/History.lua:204` | Fix. |
| SETTINGS:words:race/General | Should the words of Race mode > General be fixed (5 rows)? | `settings/Race.lua:149` | Fix. This tab has a text that misleads. |
| SETTINGS:words:race/End of the race | Should the words of Race mode > End of the race be fixed (4 rows)? | `settings/Race.lua:157` | Fix. |
| SETTINGS:words:race/Scoring rules | Should the words of Race mode > Scoring rules be fixed (2 rows)? | `settings/Race.lua:224` | Fix. |
| SETTINGS:words:race/Race window | Should the words of Race mode > Race window be fixed (4 rows)? | `settings/Race.lua:245` | Fix. |

### Retail seed lists (59)

| Id | Question | Evidence | Recommendation |
|---|---|---|---|
| SEED:retail:buffs:59641 | Should Warchief's Blessing (spell 59641) count as a world or event buff in the Results window's Used column on Retail? | `tools/seeds/retail_rulings.json:118` | Reject: it looks like a quest or scenario aura, not the head turn-in, and the data shows no source |
| SEED:retail:buffs:61212 | Should Warchief's Blessing (spell 61212) count as a world or event buff in the Results window's Used column on Retail? | `tools/seeds/retail_rulings.json:122` | Reject: it looks like a quest or scenario aura, not the head turn-in, and the data shows no source |
| SEED:retail:buffs:64670 | Should Warchief's Blessing (spell 64670) count as a world or event buff in the Results window's Used column on Retail? | `tools/seeds/retail_rulings.json:126` | Reject: it looks like a quest or scenario aura, not the head turn-in, and the data shows no source |
| SEED:retail:buffs:101115 | Should Fire Festival Fury (spell 101115) count as a world or event buff in the Results window's Used column on Retail? | `tools/seeds/retail_rulings.json:2` | Accept: it is a Midsummer buff that raises critical strike, by its own tooltip |
| SEED:retail:buffs:405815 | Should Sayge's Dark Fortune (spell 405815) count as a world or event buff in the Results window's Used column on Retail? | `tools/seeds/retail_rulings.json:102` | Reject: nothing in the data shows it changes a stat |
| SEED:retail:wellfed:33774 | Should Underspore Pod (spell 33774, from item 28112, Underspore Pod) count as buff food in the Results window's Used column on Retail? | `tools/seeds/retail_rulings.json:1906` | Reject: it is not shown to outlast the meal |
| SEED:retail:wellfed:43730 | Should Electrified (spell 43730, from item 33866, Stormchops) count as buff food in the Results window's Used column on Retail? | `tools/seeds/retail_rulings.json:2234` | Accept: it adds damage in a fight, as Dragonbreath Chili does |
| SEED:retail:wellfed:128307 | Should Bubbling Beverage (spell 128307, from item 88530, Bubbling Beverage) count as buff food in the Results window's Used column on Retail? | `tools/seeds/retail_rulings.json:710` | Reject: it changes no stat |
| SEED:retail:wellfed:128308 | Should Sparkling Water (spell 128308, from item 88529, Sparkling Water) count as buff food in the Results window's Used column on Retail? | `tools/seeds/retail_rulings.json:714` | Reject: it changes no stat |
| SEED:retail:wellfed:142271 | Should Barrens Toughness (spell 142271, from item 98111, K.R.E.) count as buff food in the Results window's Used column on Retail? | `tools/seeds/retail_rulings.json:934` | Reject: it changes damage taken only, which is not among the changes the rule accepts |
| SEED:retail:wellfed:147055 | Should Singing Crystal (spell 147055, from item 103641, Singing Crystal) count as buff food in the Results window's Used column on Retail? | `tools/seeds/retail_rulings.json:978` | Accept: it adds damage in a fight |
| SEED:retail:wellfed:147226 | Should Book of the Ages (spell 147226, from item 103642, Book of the Ages) count as buff food in the Results window's Used column on Retail? | `tools/seeds/retail_rulings.json:982` | Accept: it raises a stat |
| SEED:retail:wellfed:147476 | Should Dew of Eternal Morning (spell 147476, from item 103643, Dew of Eternal Morning) count as buff food in the Results window's Used column on Retail? | `tools/seeds/retail_rulings.json:990` | Accept: it adds healing in a fight |
| SEED:retail:wellfed:154295 | Should Very Well Fed (spell 154295) count as buff food in the Results window's Used column on Retail? | `tools/seeds/retail_rulings.json:1002` | Reject: it is a heal over time, and no food in the data gives it |
| SEED:retail:wellfed:161495 | Should Star Root Tuber (spell 161495, from item 111842, Star Root Tuber) count as buff food in the Results window's Used column on Retail? | `tools/seeds/retail_rulings.json:1078` | Reject: it changes damage taken only, which is not among the changes the rule accepts |
| SEED:retail:wellfed:175797 | Should Super Well Fed (spell 175797) count as buff food in the Results window's Used column on Retail? | `tools/seeds/retail_rulings.json:1158` | Reject: it reads as a buff for a creature, and no food in the data gives it |
| SEED:retail:wellfed:192475 | Should Rotten Flank (spell 192475, from item 128875, Rotten Flank) count as buff food in the Results window's Used column on Retail? | `tools/seeds/retail_rulings.json:1246` | Reject: it is a penalty, not buff food |
| SEED:retail:wellfed:270372 | Should Pineapple Pizza (spell 270372, from item 160092, Pineapple Pizza) count as buff food in the Results window's Used column on Retail? | `tools/seeds/retail_rulings.json:1574` | Reject: it is a penalty, not buff food |
| SEED:retail:wellfed:276214 | Should Marie's Fresh Baked Cookies (spell 276214, from item 162117, Marie's Famous Cookies) count as buff food in the Results window's Used column on Retail? | `tools/seeds/retail_rulings.json:1598` | Accept: it is a buff food, and the Versatility it grants (274375) is already on the list |
| SEED:retail:wellfed:279882 | Should Torga's Swiftness (spell 279882, from item 163707, Scroll of Torga's Swiftness) count as buff food in the Results window's Used column on Retail? | `tools/seeds/retail_rulings.json:1602` | Reject: it changes run speed only |
| SEED:retail:wellfed:295402 | Should Unagi Skewer (spell 295402, from item 169280, Unagi Skewer) count as buff food in the Results window's Used column on Retail? | `tools/seeds/retail_rulings.json:1682` | Accept: it adds damage in a fight |
| SEED:retail:wellfed:383212 | Should Regrettably Well Fed (spell 383212, from item 197772, Churnbelly Tea) count as buff food in the Results window's Used column on Retail? | `tools/seeds/retail_rulings.json:2018` | Reject: it changes no combat stat |
| SEED:retail:wellfed:391589 | Should Coal-Fired Rib Rack (spell 391589, from item 200888, Coal-Fired Rib Rack) count as buff food in the Results window's Used column on Retail? | `tools/seeds/retail_rulings.json:2026` | Accept: it is a food that raises a combat stat |
| SEED:retail:wellfed:391590 | Should Charred Porter (spell 391590, from item 200887, Charred Porter) count as buff food in the Results window's Used column on Retail? | `tools/seeds/retail_rulings.json:2030` | Accept: it is a food that raises a combat stat |
| SEED:retail:wellfed:391596 | Should Cinna-Cinderbloom Tea (spell 391596, from item 200885, Cinna-Cinderbloom Tea) count as buff food in the Results window's Used column on Retail? | `tools/seeds/retail_rulings.json:2034` | Reject: it changes run speed only |
| SEED:retail:wellfed:391603 | Should Aruunem Berrytart (spell 391603, from item 200759, Aruunem Berrytart) count as buff food in the Results window's Used column on Retail? | `tools/seeds/retail_rulings.json:2038` | Reject: it changes damage taken only, which is not among the changes the rule accepts |
| SEED:retail:wellfed:391615 | Should Stonetalon Bloom Skewer (spell 391615, from item 200890, Stonetalon Bloom Skewer) count as buff food in the Results window's Used column on Retail? | `tools/seeds/retail_rulings.json:2042` | Accept: it is a food that raises a combat stat |
| SEED:retail:wellfed:391619 | Should Dragonfruit Punch (spell 391619, from item 200892, Dragonfruit Punch) count as buff food in the Results window's Used column on Retail? | `tools/seeds/retail_rulings.json:2046` | Reject: it changes no combat stat |
| SEED:retail:wellfed:391620 | Should Azsunian Poached Lobster (spell 391620, from item 200893, Azsunian Poached Lobster) count as buff food in the Results window's Used column on Retail? | `tools/seeds/retail_rulings.json:2050` | Accept: it is a food that raises a combat stat |
| SEED:retail:wellfed:391624 | Should Rare Vintage Arcwine (spell 391624, from item 200894, Rare Vintage Arcwine) count as buff food in the Results window's Used column on Retail? | `tools/seeds/retail_rulings.json:2054` | Accept: it is a food that raises a combat stat |
| SEED:retail:wellfed:391626 | Should Captain's Caramelized Catfish (spell 391626, from item 200896, Captain's Caramelized Catfish) count as buff food in the Results window's Used column on Retail? | `tools/seeds/retail_rulings.json:2058` | Accept: it is a food that raises a combat stat |
| SEED:retail:wellfed:391628 | Should Mantis Shrimp Cocktail (spell 391628, from item 200898, Mantis Shrimp Cocktail) count as buff food in the Results window's Used column on Retail? | `tools/seeds/retail_rulings.json:2062` | Reject: it changes no combat stat |
| SEED:retail:wellfed:391641 | Should Seared Sea Mist Noodles (spell 391641, from item 200899, Seared Sea Mist Noodles) count as buff food in the Results window's Used column on Retail? | `tools/seeds/retail_rulings.json:2066` | Accept: it is a food that raises a combat stat |
| SEED:retail:wellfed:391643 | Should Fried Emperor Wraps (spell 391643, from item 200900, Fried Emperor Wraps) count as buff food in the Results window's Used column on Retail? | `tools/seeds/retail_rulings.json:2070` | Accept: it is a food that raises a combat stat |
| SEED:retail:wellfed:391657 | Should Ravenberry Panacotta Delight (spell 391657, from item 200902, Ravenberry Panacotta Delight) count as buff food in the Results window's Used column on Retail? | `tools/seeds/retail_rulings.json:2074` | Accept: it is a food that raises a combat stat |
| SEED:retail:wellfed:391664 | Should Moira's Choice Espresso (spell 391664, from item 200903, Moira's Choice Espresso) count as buff food in the Results window's Used column on Retail? | `tools/seeds/retail_rulings.json:2078` | Accept: it is a food that raises a combat stat |
| SEED:retail:wellfed:392749 | Should Wild Truffle (spell 392749, from item 200966, Wild Truffle) count as buff food in the Results window's Used column on Retail? | `tools/seeds/retail_rulings.json:2094` | Accept: it raises maximum health |
| SEED:retail:wellfed:393372 | Should Nutritiously Well Fed (spell 393372) count as buff food in the Results window's Used column on Retail? | `tools/seeds/retail_rulings.json:2098` | Accept: it is a Well Fed that raises a stat |
| SEED:retail:wellfed:394174 | Should Bivigosa's Blood Sausage (spell 394174, from item 201090, Bivigosa's Blood Sausages) count as buff food in the Results window's Used column on Retail? | `tools/seeds/retail_rulings.json:2106` | Accept: it is a food that raises two stats |
| SEED:retail:wellfed:394196 | Should Craft Creche Crowler (spell 394196, from item 201089, Craft Creche Crowler) count as buff food in the Results window's Used column on Retail? | `tools/seeds/retail_rulings.json:2114` | Accept: it is a food that raises all stats |
| SEED:retail:wellfed:405420 | Should Crimson Infusion (spell 405420, from item 206139, Volatile Crimson Embers) count as buff food in the Results window's Used column on Retail? | `tools/seeds/retail_rulings.json:2154` | Accept: it raises damage, and its sister Prismatic Infusion (405449) is already on the list |
| SEED:retail:wellfed:405444 | Should Temporal Infusion (spell 405444, from item 206143, Energized Temporal Spores) count as buff food in the Results window's Used column on Retail? | `tools/seeds/retail_rulings.json:2158` | Reject: it changes run speed and lowers health |
| SEED:retail:wellfed:405452 | Should Primordial Infusion (spell 405452, from item 206144, Curious Primordial Fungus) count as buff food in the Results window's Used column on Retail? | `tools/seeds/retail_rulings.json:2166` | Reject: it changes damage taken only, which is not among the changes the rule accepts |
| SEED:retail:wellfed:405454 | Should Stone Infusion (spell 405454, from item 206142, Gritty Stone Potion) count as buff food in the Results window's Used column on Retail? | `tools/seeds/retail_rulings.json:2170` | Accept: it raises armor, a stat |
| SEED:retail:wellfed:410276 | Should Agonizing Pain (spell 410276, from item 205684, Forbidden Flounder) count as buff food in the Results window's Used column on Retail? | `tools/seeds/retail_rulings.json:2186` | Reject: it is a penalty, not buff food |
| SEED:retail:wellfed:450905 | Should Devouring Residue (spell 450905, from item 224044, Devouring Residue) count as buff food in the Results window's Used column on Retail? | `tools/seeds/retail_rulings.json:2282` | Reject: it changes damage taken only, which is not among the changes the rule accepts |
| SEED:retail:wellfed:450906 | Should Kelp Grasp (spell 450906, from item 224045, Kelp Grasp) count as buff food in the Results window's Used column on Retail? | `tools/seeds/retail_rulings.json:2286` | Reject: it lands on enemies, not on you |
| SEED:retail:wellfed:450907 | Should Sand Tornado (spell 450907, from item 224046, Sand Tornado) count as buff food in the Results window's Used column on Retail? | `tools/seeds/retail_rulings.json:2290` | Reject: it lands on enemies, not on you |
| SEED:retail:wellfed:455290 | Should Sweet Eclipse (spell 455290, from item 212491, Sweet Eclipse) count as buff food in the Results window's Used column on Retail? | `tools/seeds/retail_rulings.json:2350` | Accept: it raises critical strike |
| SEED:retail:wellfed:455325 | Should Darkstem Stew (spell 455325, from item 215448, Darkstem Stew) count as buff food in the Results window's Used column on Retail? | `tools/seeds/retail_rulings.json:2354` | Accept: it adds damage in a fight |
| SEED:retail:wellfed:462148 | Should Pep-In-Your-Step (spell 462148, from item 222745, Pep-In-Your-Step) count as buff food in the Results window's Used column on Retail? | `tools/seeds/retail_rulings.json:2530` | Reject: it changes no combat stat and ends when you are hit |
| SEED:retail:wellfed:466400 | Should Well Fed & Inspired (spell 466400) count as buff food in the Results window's Used column on Retail? | `tools/seeds/retail_rulings.json:2662` | Accept: it raises haste, and the contract names this buff |
| SEED:retail:wellfed:1214555 | Should Omega Oyster Outbreak (spell 1214555, from item 234618, Omega Oyster Outbreak) count as buff food in the Results window's Used column on Retail? | `tools/seeds/retail_rulings.json:274` | Accept: it raises the primary stat |
| SEED:retail:wellfed:1214575 | Should Kaja Classic Original Taste (spell 1214575, from item 234620, Perfectly Preserved Kaja'Classic Original Taste) count as buff food in the Results window's Used column on Retail? | `tools/seeds/retail_rulings.json:278` | Accept: it raises all stats |
| SEED:retail:wellfed:1239149 | Should Satiated (spell 1239149, from item 245573, Salmon) count as buff food in the Results window's Used column on Retail? | `tools/seeds/retail_rulings.json:574` | Accept: it is a food that raises Versatility |
| SEED:retail:wellfed:1248409 | Should Kaja Classic Original Taste (spell 1248409, from item 249028, Perfectly Preserved Kaja'Classic Original Taste) count as buff food in the Results window's Used column on Retail? | `tools/seeds/retail_rulings.json:630` | Accept: it raises all stats |
| SEED:retail:wellfed:1248415 | Should Omega Oyster Outbreak (spell 1248415, from item 249030, Omega Oyster Outbreak) count as buff food in the Results window's Used column on Retail? | `tools/seeds/retail_rulings.json:634` | Accept: it raises the primary stat |
| SEED:retail:wellfed:1263074 | Should Amani Extract (spell 1263074, from item 263974, Relaxing Tisane) count as buff food in the Results window's Used column on Retail? | `tools/seeds/retail_rulings.json:682` | Reject: a plain heal over time changes no stat |
| SEED:retail:wellfed:1271918 | Should Sanctified Touch (spell 1271918, from item 264391, Sanctified Touch) count as buff food in the Results window's Used column on Retail? | `tools/seeds/retail_rulings.json:686` | Accept: it adds healing in a fight, as Dragonbreath Chili adds damage |

## A command

- W5: fix dev-copilot's `scripts/foreverdb.py`, which stops at an `if` statement in ForeverDB v2026.12.30.371's `ForeverDB_API.lua`, then `/dev-copilot:wow-validate-seeds`.
- B18, W7: `/dev-copilot:wow-debug-coverage`.
- B13: `/dev-copilot:sync-docs`, then commit (`docs/testing.md:128`, `:130`, and the 6 dead exports in `01_CHECKLIST.md`).
- B15: `/dev-copilot:wow-test-sim-mode-data release`, before the battery.
- B4: `/dev-copilot:wow-automated-tests release=2.3.0 commit`.
- W6: `/dev-copilot:wow-apply-fixes` with the `CT-*` ids the owner accepts.
- W3: `/dev-copilot:wow-screenshot-showcase`, if the owner wants new screenshots.

`/dev-copilot:wow-pre-release CombatTrail` runs all of these but the reader fix and the showcase, in order.

## The bump

- B12: `/dev-copilot:bump-version 2.3.0`.

## After the bump is merged and pushed

- B14: `/dev-copilot:wow-update-curseforge-project apply`, then `/dev-copilot:wow-release-checklist after-bump`.
