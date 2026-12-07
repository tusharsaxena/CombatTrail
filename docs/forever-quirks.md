# Forever quirks — Ka0s Combat Trail

The WoW Forever client behaviors this addon works around (documentation-§3, Tier 2). Combat Trail ships on Retail and WoW Forever, so it carries this file beside `docs/midnight-quirks.md`, which holds the Retail ones (forever-quirks-§1). The first part of this file is the collection's forever-quirks catalog, vendored whole from the Ka0s WoW Addon Standard (forever-quirks-§1) and replaced wholesale by `/dev-copilot:wow-revendor-standards`; never edit inside its markers. A correction belongs in this addon's own section, which follows it.

<!-- BEGIN VENDORED: forever quirks catalog v2.127.0 (source: WowAddonStandards) -->
> Part of the **[Ka0s WoW Addon Standard](https://github.com/tusharsaxena/WowAddonStandards/blob/master/standards/STANDARDS.md)** — the split standard. This section is vendored whole into the `docs/forever-quirks.md` of every addon that ships on WoW Forever (§1), so its links are absolute. Cross-references use the `filename-§N` form (see the index's section map).

## Forever quirks

The WoW Forever catalog: the client behaviors the collection has measured **on WoW Forever** (clients-§1),
each written up so the next addon reads it instead of rediscovering it. It is the Forever counterpart of
client-quirks, which is the **Retail** catalog. The two are kept apart because an addon that ships on one
client needs only that client's catalog, and because a behavior measured on one client is not assumed to
hold on the other.

*Why this section exists.* Through v2.116.0 the collection had one catalog, client-quirks, written on
Retail, and one Forever entry inside it (the two-word names, now §4). Ka0s Skill Master (renamed Ka0s
Character Ledger in v2.122.2), Forever-only since v2.105.0 (clients-§9), carried that Retail catalog whole in its `docs/midnight-quirks.md` and had
nowhere upstream to put what it measured on Forever: on 2026-11-10 (build 70862) the client answered a
secret number and refused an aura read, the Retail secret-value rules measured again on the other client.
The owner's ruling of 2026-11-10 split the catalog per client, one file per client an addon ships on
(CharacterLedger `docs/superpowers/plans/2026-11-10-feedback-1.md`, *Owner decisions*).

### 1. How an entry is written, promoted and vendored (MUST)

**The entry shape is client-quirks-§1's**, unchanged: the behavior, *Measured*, *Cost*, *Client*, *Do*
and *Source*. Every entry here is *Client:* Forever, stamped with the client version and build it was
measured on (`1.60.1, build 70862`). A Forever entry is not assumed to hold on Retail, and a Retail entry
is not assumed to hold on Forever until §2 says it was measured here.

**Promotion (MUST).** An entry enters this catalog by a harvest, under one of two bars:

- **An engine behavior the Retail catalog already carries** enters on **one** repo's measurement on
  Forever. The two-repo bar was met when the behavior was first promoted; what the Forever measurement adds
  is the fact that the same engine does it here. The entry names the Retail entry it repeats
  (the client-quirks subsection, cited by its number) and adds the Forever build, call and error text, never a second copy of the Retail
  write-up.
- **A behavior new to Forever** needs **two** repos that met it independently, as client-quirks-§1
  requires. A behavior one repo found stays in that repo's own section of `docs/forever-quirks.md` and is
  listed in §5 as one repo, awaiting a second.

The two-word names entry (§4) predates both bars and stands on the owner's ruling of 2026-11-08.

**Expiry.** client-quirks-§1's rule, read per client: when the Forever client version or build moves past
the newest *Measured* stamp in an entry and an addon observes otherwise, the entry is corrected in a
standard release, not worked around in the addon. An entry nobody can reproduce moves to §5 as an open
probe rather than being deleted.

**What an addon does with this section (MUST): carry it as a vendored block in `docs/forever-quirks.md`.**
Every addon whose roster **Clients** value includes Forever (`Retail · Forever` or `Forever`, clients-§2)
carries `docs/forever-quirks.md` (documentation-§3), shaped as client-quirks-§1 describes for
`docs/midnight-quirks.md`: the vendored block, opened by a `BEGIN VENDORED` HTML comment naming the
**Forever** quirks catalog's version and source and closed by an `END VENDORED` HTML comment, each spelled
exactly as `/dev-copilot:wow-revendor-standards` writes it; then the addon's own section. The markers are
described here rather than shown, for client-quirks-§1's reason: this text travels inside them.

```markdown
[the BEGIN VENDORED comment, stamped forever quirks catalog v<X.Y.Z>]
… this section, whole …
[the END VENDORED comment]

## <Addon>-specific quirks

… the addon's own Forever quirks: one no second repo has met, its measured API shapes, a pointer to its probe sheet …
```

- The block is copied whole, replaced wholesale and never edited inside the markers, under client-quirks-§1's
  discipline. A correction belongs in the addon's own section, where the next harvest finds it.
- The own section **MUST NOT** restate a behavior the block carries, and a harvest that promotes an entry
  prunes the addon's copy.
- **One file per client.** A `Retail · Forever` addon carries both files, `docs/midnight-quirks.md` with the
  Retail catalog and `docs/forever-quirks.md` with this one, and files each own finding under the client it
  was measured on. A `Forever` addon carries `docs/forever-quirks.md` only; a `docs/midnight-quirks.md` in a
  Forever-only addon is a retired name (documentation-§3), and its own findings move into
  `docs/forever-quirks.md`. A `Retail` or `Retail (port pending)` addon carries no `docs/forever-quirks.md`.
- An addon with no Forever quirks of its own still carries the block, with an empty own section.
- **The probe sheet lives in `docs/forever-probes.md` while any probe is unanswered** (documentation-§3,
  Tier 2, which carries the trigger), and the own section cites it rather than carrying the probes inline. One entry per unanswered probe: what to run,
  what to read, the safe default the code ships until it answers, and a `Result:` line. The owner runs
  each probe on the client and records the result there, dated and stamped with the client build; an
  agent never fills a `Result:` line, because a result is a measurement and an agent did not take it. A
  recorded result that contradicts the default becomes a finding in the own section, with its build, and
  from there a harvest can promote it under the bars above.

### 2. Which Retail entries hold on Forever

WoW Forever runs on the modern engine: it carries modern client APIs (clients-§3) alongside its
vanilla-era game data, and §3 measured its secret-value system and its taint attribution at work.
That is a reason to expect the Retail catalog's engine behaviors here, and it is **not** a measurement. Each
Retail section's status on Forever, as of the build each row names (the newest is 71139):

| Retail entry | Status on Forever | Evidence |
|---|---|---|
| client-quirks-§2, secret values | **measured**: the secret-value system is live on Forever (§3) | §3, build 70862 |
| client-quirks-§2, secret geometry | **measured**: a frame anchored to `GameTooltip` answered a secret width (§3) | §3, build 70888 |
| client-quirks-§2, the aura readers raise while auras are secret | **measured**: the aura read raises in combat and reads plain out of combat (§3) | §3, builds 70862 and 71139 |
| client-quirks-§2, the number-formatter instances refuse a secret; `AbbreviateNumbers` takes it | **measured** (§3) | §3, build 70888 |
| client-quirks-§2, a secret cannot be a table key; a secret written to SavedVariables as `nil`; a non-boolean secret compared with `nil` | **assumed**: follows from §3, not probed on Forever | none |
| client-quirks-§2, restricted spell cooldowns, `notInterruptible`, `InChatMessagingLockdown` | **assumed**, not probed on Forever | none |
| client-quirks-§3, events (silent valid events, state lagging its event, empowered casts, `ADDON_RESTRICTION_STATE_CHANGED`) | **assumed**, not probed on Forever. The instances that name a Retail-only feature (the warband bank tab, a Mythic+ observation) do not arise there, because the feature is absent (clients) | none |
| client-quirks-§4, Blizzard's aura buttons, escape and protected `Hide()`, a boot-time write to the secure surface tainting the game menu | **assumed**, not probed on Forever | none |
| client-quirks-§5, item cache, `C_TooltipInfo` templates, secret tooltip text, enum renumbering | **assumed**, not probed on Forever | none |
| client-quirks-§5, `GetNormalizedRealmName` nil early in login | **assumed**; on Forever the realm a character is keyed by is the ruleset, not this name (§4) | §4 |
| client-quirks-§5, a template-less `FontString` raises on `SetText` | **assumed**; the kit's mock enforces it under both profiles, which is not a client measurement | none |
| client-quirks-§5, an addon-supplied font loads lazily | **assumed**, not probed on Forever | none |
| client-quirks-§6, the open probes | open on Forever as on Retail | none |

An *assumed* row is a working assumption: write the Retail workaround on Forever too, and record what you
see, with the build, in your own section. A measurement promotes the row to *measured* under §1's
one-repo bar.

### 3. Secret values on Forever (measured)

**`UnitStat` can answer a secret number.** *Client:* Forever (1.60.1, build 70862). *Measured:* the owner's
in-game error, 2026-11-10: inside an AceTimer callback, a comparison on the value `UnitStat("player", i)`
answered raised "attempt to compare field 'value' (a secret number value)" (the error as CharacterLedger's
`tests/test_statdata.lua` records it). Whether the player was in combat is not recorded. *Cost:* a raise on every rescan of the
path that compares the stat; the stat line stops updating. *Do:* client-quirks-§2's rule: test
`issecretvalue` before any comparison or arithmetic on a stat reader's return, keep the last plain value
(marked stale) rather than the secret, and rescan on `PLAYER_REGEN_ENABLED`. The combat edge is assumed:
if the secret persists out of combat, the stale value stands until a later scan reads it plain. *Retail entry:*
client-quirks-§2, the secret-value family. *Source:* CharacterLedger `docs/forever-quirks.md`, its own
section's measured findings; promoted under §1's one-repo bar for an engine behavior.

**`C_UnitAuras.GetBuffDataByIndex` can raise instead of answering a secret.** *Client:* Forever (1.60.1,
build 70862; the combat edge, build 71139). *Measured:* the owner's in-game error, 2026-11-10: the read
raised "Auras cannot be accessed when secret while tainted by 'SkillMaster'" (recorded before the rename to
CharacterLedger). The call fails outright; it does not hand back a secret table to test. CombatTrail
measured the edge, build 71139, 2026-11-26: `C_UnitAuras.GetAuraDataByIndex` raised at every index of
every filter walk in combat and read plain out of combat, and every in-combat `UNIT_AURA` it counted
carried the full-update shape (or a flag it could not read plain), so no added or removed list was there to
read instead. *Cost:* a raise that takes down the whole scan, not one missing value, so an `issecretvalue`
guard on the return never runs. *Do:* the Retail entry's rule: call the aura reader through `pcall` and
treat a failure as "auras are secret now", keep the last plain list, and read again after combat.
*Retail entry:* client-quirks-§2, "While auras are secret, the aura readers raise rather than answer".
*Source:* CharacterLedger `docs/forever-quirks.md`, its own section's measured findings; the combat edge,
CombatTrail `docs/forever-quirks.md`, "The Combat Sequence cannot read auras by index in combat"; promoted
under §1's one-repo bar for an engine behavior.

**In combat the damage meter is secret and the casts are not.** *Client:* Forever (1.60.1, build 70888).
*Measured:* `/ct probe`, four solo Hunter fights, 2026-11-11: five seconds into combat the player source's
total read secret, and two seconds after combat plain; every cast heard in combat (the player's and the
pet's) carried a plain spell ID and a plain castGUID; every meter spell row's `creatureName` read secret in
combat. Whether a pet's GUID is secret in combat is not measured (§5). *Cost:* arithmetic or a comparison on
a live meter value raises, and a pet's meter row cannot be told from its owner's in combat. *Do:*
client-quirks-§2's rule for every meter value in combat; a cast's spell ID and castGUID may be keyed and
compared. *Retail entry:* client-quirks-§2, the secret-value family. *Source:* CombatTrail
`docs/forever-quirks.md`, "In combat on WoW Forever, the meter is secret and the casts are not"; promoted
under §1's one-repo bar for an engine behavior.

**A frame anchored to `GameTooltip` can answer a secret width.** *Client:* Forever (1.60.1, build 70888).
*Measured:* the owner's in-game errors, 2026-11-12: a bar anchored to a `GameTooltipTextLeftN` line after
`SetWidth(200)` answered `GetWidth()` as a secret number, and its layout raised "attempt to perform
arithmetic on a secret number value" on every hover. *Cost:* a raise per hover, and the bar stops laying
out. *Do:* client-quirks-§2's rule: never read geometry back from a frame under a tooltip; keep the width
you set, and test `issecretvalue` on any geometry read before arithmetic. *Retail entry:* client-quirks-§2,
"A frame handed a secret has secret geometry". *Source:* CharacterLedger `docs/forever-quirks.md`, "The
character panel and secret geometry"; promoted under §1's one-repo bar for an engine behavior.

**The number-formatter instances refuse a secret here too.** *Client:* Forever (1.60.1, build 70888).
*Measured:* `/ct probe`'s formatter trial, 2026-11-11, in combat, on the live DPS figure: the
`CreateAbbreviatedNumberFormatter` and `CreateNumericRuleFormatter` instances' `FormatNumber` raised
"Secret values are only allowed during untainted execution for this argument", while `AbbreviateNumbers`,
`C_StringUtil.FloorToNearestString`, `RoundToNearestString` and `TruncateWhenZero` each answered a secret
string. *Cost:* as the Retail entry's: a raise per secret cell per refresh. *Do:* the Retail entry's
routing; `FloorToNearestString` is a further reader that takes a secret here. *Retail entry:*
client-quirks-§2, "The `C_StringUtil` number-formatter instances refuse a secret; `AbbreviateNumbers` takes
it". *Source:* CombatTrail `docs/forever-quirks.md`, "The client number formatters refuse a secret from
addon code; FloorToNearestString takes it"; promoted under §1's one-repo bar for an engine behavior.

### 4. Names and realms

**On Forever a character's name is two words, unique per region, and its realm is a long label.** *Client:*
Forever (1.60.1, build 70790). *Measured:* the owner's in-game probe of 2026-11-08 (Ka0sAddonsCommonTasks
`docs/2026-11-07-WOW_FOREVER_PORT_STEP5/W1_FOREVER_NAME_PROBE.md`). Every character has a first name and a
surname, and only the pair is unique; `RegionalUniqueNamesEnabled()` answers true. The name APIs answer:

| Call | Forever answers | Retail answers |
|---|---|---|
| `UnitName(unit)`, `UnitFullName(unit)` | `"Traxex"`, `"Silentshot"`: the **surname** second | the name, then the realm (nil on your own realm) |
| `GetUnitName(unit, true)`, `Ambiguate(…, "short")` | `"Traxex Silentshot"` | `"Name"`, or `"Name-Realm"` across realms |
| a chat event's sender (arg 2) | `"Doom Dock"`, no realm suffix | `"Name-Realm"` |
| `GetRealmName()` / `GetNormalizedRealmName()` | `"CAMWOW AU1 Realm 2 PvP"` / `"CAMWOWAU1Realm2PvP"` | the realm, with and without its spaces |
| AceDB-3.0 40's `db.keys` | `char` `"Traxex Silentshot"`, `realm` `"PvP"`, `factionrealm` `"Alliance - PvP"` | `"Name - Realm"`, the realm |

Players know a realm by its ruleset (Normal, PvP, RP-PvP), not by its label, and there is no cross-realm play to
put a realm on another player. A surname cannot hold a hyphen: the game does not allow one (the owner,
2026-11-24, recorded in LootHistory `docs/forever-quirks.md`), which is why a realm cut on `-` finds nothing
on Forever and leaves the name whole. *Cost:* `local name, realm = UnitName(unit)` reads the surname as a realm and
builds `"Traxex-Silentshot"`; a one-value `UnitName(unit)` keeps only the first name, so two characters that
share one ("Traxex Silentshot", "Traxex Ironhide") collide in a key, a filter or a roster; a surface sized for
one Retail word truncates the pair; a `Name-Realm` key built from `GetNormalizedRealmName` is unique but is
not the identity the player or AceDB uses. *Do:* read a character through `LibKa0s-Compat-1.0`'s identity readers (from `LibKa0s v1.94.0`):
`UnitCharacterName(unit)` for any unit, `CharacterKey()` and `RealmKey()` for the player, and `RegionalNames()`
for the question itself. They implement this rule. When `RegionalUniqueNamesEnabled` exists and answers true,
a character's identity is its **whole name**: `GetUnitName(unit, true)` for any unit, or
`UnitNameUnmodified("player")`'s two returns joined by a space for the player, and its realm is the
**ruleset** AceDB 40 derives from `C_GameRules` (`Hardcore`, `RP-PvP`, `RP`, `PvP`, `PvE`). The ruleset is the realm key for stored realm data too, by the owner's
ruling of 2026-11-08, so two PvP realms share one realm key. An addon whose
profile store is AceDB reads those as `db.keys.char` and `db.keys.realm` and never derives them again. That
test is feature detection inside the compat family (clients-§3, compat), never a client check in feature
code. Never read `UnitName`'s second return as a realm, never split a name on whitespace or key on its first
word, and size every surface that shows a name, a realm or a profile key for the long form, or truncate it
with the whole value in a tooltip. *Source:* the owner's ruling and probe of 2026-11-08 during the WoW
Forever port's step 5, recorded ahead of the two-repo bar by that ruling; AceDB-3.0 minor 40's key block.
Carried in client-quirks-§5 from v2.103.0 to v2.116.0, and moved here in v2.117.0.

### 5. Open probes and one-repo findings (not rules)

Each needs an in-game probe, recorded with the build, or a second repo, before it becomes an entry.

- **The missing-API surface.** The Forever client (build 70790) lacks some Retail APIs, `SetDesaturation`
  among them, which LibKa0s tracks in LibKa0s#44. Feature-detect at the call site or in the compat family
  (clients-§3) until the library's list is complete.
- **A pet's GUID in combat on Forever.** §3 measured the meter values secret and the cast spell IDs and
  castGUIDs plain in combat (build 70888), which settled the rest of what this probe asked. Whether a
  pet's GUID is secret in combat is not measured; CombatTrail treats it as possibly secret, and an
  in-combat probe would settle it.
- **One repo, awaiting a second.** Each is recorded in that repo's own section of its quirks doc and
  promotes under §1 when a second repo meets it:
  - `C_SkillInfo.GetSkillLineInfo(i)` answers one table with `isCollapsed`, `rank`, `maxRank`, `modifier`,
    `skillID` and `parentSkillLineID`, not the Retail-style `skillRank` / `skillMaxRank`; none of the 1.12
    skill globals exist. *Measured:* build 70862. *Source:* CharacterLedger.
  - `C_Item.GetWeaponEnchantInfo(weaponSlot)` takes an `Enum.WeaponSlot` (`MainHand` 0, `OffHand` 1,
    `Ranged` 2), raises on 16 and without one, and answers an array of records. *Measured:* build 70862.
    *Source:* CharacterLedger.
  - Each profession and secondary skill is listed twice in the skill list, the vanilla line and a child line
    whose `parentSkillLineID` is the vanilla one, in either order. *Measured:* build 70862. *Source:*
    CharacterLedger.
  - Registering `COMBAT_LOG_EVENT_UNFILTERED` raises `ADDON_ACTION_FORBIDDEN`, which `pcall` does not
    catch. *Measured:* build 70862. *Source:* CombatTrail.
  - `C_DamageMeter` ships whole, its two enums match Retail, and the player source's `amountPerSecond` is
    nil in and out of combat. *Measured:* build 70862, out of combat; build 70888, in combat. *Source:*
    CombatTrail.
  - `Enum.ItemConsumableSubclass` keeps Retail's numbers and adds Draught 13, Device 14 and
    ItemenhancementTemporary 15, while the stones and oils report subclass 8. *Measured:* the enum is read
    from BlizzardInterfaceResources' `forever` 1.60.1 (70532) dump, not probed in game; the stones' and oils'
    subclass 8 is from the owner's item dump on build 70862. *Source:* ConsumableMaster.
  - `ToggleCharacter("PaperDollFrame")` from addon code taints `CharacterFrame:OnShow`, which raised
    "attempt to compare a secret number value" in `TextStatusBar.lua`, out of combat; a secure
    `/click CharacterMicroButton` opens the panel untainted. A Forever witness for events-frames-taint-§10.
    *Measured:* build 70888, 2026-11-12. *Source:* CharacterLedger.
  - The character panel's Skills tab is `SkillsFrame`; `ToggleCharacter("SkillFrame")`, the 1.12 name,
    finds no frame and silently does nothing. *Measured:* build 70888, 2026-11-12. *Source:* CharacterLedger.
  - A color curve's `Evaluate` on a secret raises "Secret values are only allowed during untainted
    execution". *Measured:* build 70888, 2026-11-11, in combat. *Source:* CombatTrail.
  - `string.format("%d", secret)` answers a secret string rather than raising. *Measured:* build 70888,
    2026-11-11, in combat. *Source:* CombatTrail. A lead for client-quirks-§6's `string.format` probe,
    which is a Retail probe this does not settle.
  - The pet is folded into its owner's meter source, its melee a second Auto Attack row, each row's
    `creatureName` the pet's name or `""` for the owner. *Measured:* build 70888, 2026-11-11, out of combat.
    *Source:* CombatTrail.
  - The EnemyDamageTaken view has one row per enemy, keyed by `sourceCreatureID`, with no `sourceGUID`.
    *Measured:* build 70888, 2026-11-11. *Source:* CombatTrail.
  - The ammo slot (inventory slot 0) is a reference to a carried ammo type, the stack staying in its bag;
    `GetInventoryItemsForSlot(0, t)` fills nothing. *Measured:* the owner's probes on 1.60.1, 2026-11-28.
    *Source:* OutfitterReborn.
  - A nameplate sits on WORLD strata at level 100, under every UI strata. *Measured:* the owner,
    2026-11-20. *Source:* RangeMaster.
  - `C_Spell.GetSpellInfo(id).maxRange` reports the talented range (41 yards for Auto Shot at Hawk Eye
    3/3). *Measured:* the owner, 2026-11-19. *Source:* RangeMaster, filed in its `docs/midnight-quirks.md`.
  - A melee spell whose range is 0 to 0 (Raptor Strike, Attack) answers in range from any distance.
    *Measured:* the owner, 2026-11-19 and 2026-11-24. *Source:* RangeMaster, filed in its
    `docs/midnight-quirks.md`.
  - Class ids skip 6 and 10, and `GetNumClasses` answers 9, so a `1..GetNumClasses()` loop with
    `GetClassInfo` loses the Druid; `C_SpecializationInfo.GetAllClassIDs` lists them. *Measured:* not
    measured, read from the client's data and documentation. *Source:* KickCD.
  - `UnitCastingInfo`'s `notInterruptible` is documented nilable. *Measured:* not measured, the
    generated documentation. *Source:* KickCD.
  - `C_LootHistory`'s drop key is `lootListKey`, where Retail names it `lootListID`. *Measured:* the
    1.60.1 interface files, not in game. *Source:* DropWatcher.
  - The character bank is bags (`CharacterBankTab_1..9`, 6 to 14), the warband bank is locked, `Keyring`
    (-1) is a live container, a bank container can answer 0 slots at the open, and there is no bare
    `GetCoinTextureString`. *Measured:* not measured beyond the keyring-to-bank move (the owner,
    2026-11-24). *Source:* LootHistory and BankLedger, which count as **one** witness: they share one
    port research and one set of rulings, so neither is the other's second repo.
  - Whether Forever's `TooltipDataProcessor` exists and takes `AddTooltipPostCall` for the Item and
    Currency data types. *Measured:* not measured. *Source:* LootHistory, TradeCraft and ItemSearch, each
    unmeasured, so no witness yet.
  - Which event a talent point fires (`CHARACTER_POINTS_CHANGED`, `PLAYER_TALENT_UPDATE`,
    `TRAIT_CONFIG_UPDATED`): DropWatcher names two, RangeMaster calls it unknown. *Measured:* not
    measured. *Source:* DropWatcher, RangeMaster.

### 6. Classes, specs and spell ranks

Appended after §5 rather than placed before it, so that an addon's own section citing forever-quirks-§5
keeps pointing at the open probes.

**A class has one class-wide spec, and its talent trees are trait groups.** *Client:* Forever (1.60.1,
build 70862). *Measured:* the owner's probe, 2026-11-10, out of combat, on a Hunter: `GetSpecialization`
answered 1 and `GetSpecializationInfo` a pseudo spec named for the class (1485, "Hunter", no icon) whatever
the points; `GetNumTalentTabs` and `GetTalentTabInfo` are absent; the three classic trees are `C_Traits`
groups of the active config (`C_Traits.GetGroupDisplayInfoByTreeID`, the points spent per group from
`C_Traits.GetGroupCurrencyInfo`). The DB2 `ChrSpecialization` (1.60.1) carries one class-named row per
class, 1482 to 1491, and 1493 for pets. Only the Hunter's runtime answer has been read, and in combat is
not measured. *Cost:* a table keyed by Retail spec ids finds no row, and a per-spec record files every
fight of a class under one spec. *Do:* key class data by class, and by tree where it matters; read the
trees through the trait groups behind feature detection in the compat family (clients-§3), never through
`GetSpecializationInfo` on Forever, and treat each answer on the way as possibly secret until in-combat is
measured. *Source:* CombatTrail `docs/forever-quirks.md`, "WoW Forever's talent trees come from C_Traits;
its specialization is class-wide"; two repos, with KickCD `docs/forever-quirks.md`, "One spec per class"
(harvest 2026-12-07).

**Every spell rank is its own spell ID.** *Client:* Forever (1.60.1). *Measured:* the DB2 spell tables:
Kick is 1766 to 1769, Earth Shock seven ids, Pummel 6552 and 6554, and a higher rank can cost far more
(Earth Shock 30 mana at rank 1, 450 at rank 7). Whether a superseded rank still answers
`C_SpellBook.IsSpellKnown` or `C_Spell.IsSpellInRange` once the next is learned is *not measured*. *Cost:*
a seed list keyed by one rank can read not learned, or never in range, once the next rank is trained, and a
cost read from one rank is wrong for another. *Do:* store one row per ability and resolve it live to the
highest known rank (by a rank table, or by `C_Spell.GetSpellInfo(name).spellID`), refreshed on
`SPELLS_CHANGED` and `LEARNED_SPELL_IN_SKILL_LINE`. *Source:* KickCD `docs/forever-quirks.md`, "Every rank
is its own spell id"; two repos, with RangeMaster `docs/forever-quirks.md` (harvest 2026-12-07).
<!-- END VENDORED -->

## CombatTrail-specific quirks

Each entry follows forever-quirks-§1's shape. The probe findings come first; `/ct probe` exists to
extend them (its steps are in `smoke-tests.md`, *The probe*).

**Registering `COMBAT_LOG_EVENT_UNFILTERED` is forbidden on WoW Forever.** *Client:* Forever (build
70862). *Measured:* the owner's BugGrabber report, 2026-11-10, from the throwaway KCTProbe.
*Cost:* the client raises `ADDON_ACTION_FORBIDDEN`, which `pcall` does not catch, so the addon's load
is blamed. *Do:* never register it, on either client; the probe reports "combat log: protected, not
used" instead. *Source:* this repo, `modules/Probe.lua` header.

**WoW Forever ships `C_DamageMeter` whole.** *Client:* Forever (build 70862). *Measured:* the owner's
probe, 2026-11-10, out of combat. All eight Retail functions are present
(`Probe.EXPECTED_FUNCTIONS`), `Enum.DamageMeterType` and `Enum.DamageMeterSessionType` match
Retail, and `IsDamageMeterAvailable()` answers true. *Cost:* none; it is why the addon serves both
clients from one meter reader. *Do:* still read every function through `Meter.Call` (pcall) and
check the namespace before use. *Source:* spec §3.

**The player source's `amountPerSecond` is nil out of combat on WoW Forever.** *Client:* Forever
(build 70862). *Measured:* the same probe. `totalAmount` and `combatSpells` answered. *Cost:* a DPS
read from the field alone is nil after combat. *Do:* derive DPS from the total and the session
duration; keep the meter's own figure only when it answers (`meterDps` is optional on the record).
*Source:* spec §3, `modules/Meter.lua`.

**The pet is not its own meter source on WoW Forever out of combat.** *Client:* Forever (build
70862). *Measured:* `/ct probe`, 2026-11-10, out of combat, a 3 s session. The Current session lists
one source, the player; the pet's GUID answers an empty source (total 0, no spells), and the
player's spell list holds no pet spells. *Cost:* the HUD's pet figure and the pet's spell rows are
empty there. The pet's damage is most likely folded into the player's total (the owner's read of
the probe); that it is not simply uncounted is not measured. *Do:* nothing yet; `Meter.PET_SEPARATE` stays true (a zero pet adds nothing). In combat is
unmeasured: the probe's "pet is separate source" line in combat (SM-CT-P4 on Forever) settles it.
*Source:* this repo, `modules/Meter.lua`.

**WoW Forever folds the pet into its owner's meter source and names it on each row.** *Client:*
Forever (1.60.1, build 70888). *Measured:* the owner's HUD screenshots and debug logs, 2026-11-10:
the pet's spells (Claw, Bite) come back in the player's source, and the pet's melee is a SECOND
Auto Attack row beside the owner's (two "Attack" rows when both melee; a single one, credited to the
player, when only the pet fought). A spell row carries `creatureName` (the Midnight documentation's
DamageMeterCombatSpell field), the meter's own mark of a creature's row. *Measured* (`/ct probe`,
2026-11-11, build 70888): out of combat the pet's rows read `creature "Whisper"` and the owner's
`creature ""` (an empty string, not nil); in combat every row's name is `<secret>`, so the owner's
"" and the pet's name cannot be told apart there. *Do:* `Meter.ReadFinal` moves every row the meter
plainly names a creature on to the pet part (Auto Attack too), the cast set only as the fallback for
an unnamed row (`petsRow`), and a name still secret seals the read until it settles.
`Secrets.NamesCreature` counts a plain non-empty name only (a sealed one counted, at first, which
painted every live row as the pet's). Live, a plain name colors the row; a secret one colors none,
and the breakdown hands it to the share column's FontString instead (empty live), where the owner's
"" draws nothing and the pet's draws its name. A pet source with no rows is dropped live, never a
confident 0 from it; instead `Meter.ReadLive` splits the pet's live figure out of the player's rows
by the same rule when every value it reads is plain and no row was skipped as unreadable, else the
Pet row reads a dash while a pet is out (`petDash`; callout plan row C7). The split runs with no pet
out too (row C9): a pet that dies mid-fight leaves its rows in its owner's source. With the names secret in combat, as measured here, a live fight on this build
takes the dash; the probe's *pet rows in player source* line (SM-CT-P8) says so per sample, and a
later build that answers plain values in combat gets the split with no change. *Source:* this repo,
`modules/Meter.lua`, `modules/Hud_Breakdown.lua`, `core/Secrets.lua`.

**WoW Forever's EnemyDamageTaken view has one row per enemy, keyed by creature ID.** *Client:*
Forever (1.60.1, build 70888). *Measured:* `/ct probe`, 2026-11-11: each enemy row carries `name`,
`sourceCreatureID`, `totalAmount`, `amountPerSecond`, `classification` and the death fields, and no
`sourceGUID`. In a solo pet-only fight on two mobs the rows (706 and 545) summed to the player's
1251 total. A two-mob fight (Redridge Basher 731, Redridge Mystic 512) summed to the player's 1243, and
its session `totalAmount` read 1243 too; one earlier one-enemy fight's did not (579 against its
row's 1183), so a total is summed from the rows. The drill-down by creature ID answers
(`GetCombatSessionSourceFromType(Current, EnemyDamageTaken, nil, creatureID)`): one spell row,
`spellID` 0 and `creatureName` "", holding the row's whole total, so it does not split a target's
damage by who dealt it. Not measured: whether a row counts only your damage or the group's, and
whether two same-named mobs share a row (the lookup is by creature ID). *Do:* nothing built on it yet
(issue #6); the probe drills each row by GUID and by creature ID and prints the session's fields.
*Source:* this repo, `modules/Probe.lua`.

**A color curve cannot evaluate a secret from addon code.** *Client:* Forever (1.60.1, build 70888).
*Measured:* `/ct probe`'s color curve section, 2026-11-11: `C_CurveUtil` (CreateColorCurve,
CreateCurve, EvaluateColorFromBoolean, EvaluateColorValueFromBoolean, EvaluateGameCurve),
`Enum.LuaCurveType.Step` (1) and `CreateColor` exist; a step curve maps plain IDs exactly (16829 to
the pet color, 75 to the player color), and its color unpacks and reaches `SetStatusBarColor`. On a
secret spell ID in combat, `curve:Evaluate` raises "Secret values are only allowed during untainted
execution". *Do:* issue #7's route is closed; live rows stay in the player color mid-combat.
*Source:* this repo, `modules/ProbeCurve.lua`.

**The Combat Sequence cannot read auras by index in combat, so its in-combat buff and debuff rows are lost.**
*Client:* Forever (1.60.1, build 71139). *Measured:* the owner's `/ct diagnostics` after a Beast Mastery
hunter's fight with the pet out and Serpent Sting on the target, 2026-11-26 (owner feedback round 5,
R5-CT-03's aura tally, run on the build before R5-CT-05 split its counters):

```
combat sequence registered=false refused=none lines=50
combat sequence aura events player=1 target=4 info=0 none=0 full=5 sealedInfo=0
combat sequence aura gains seen=0 lined=0 sealedTable=0 sealedInstance=0 sealedSpell=0 sealedSource=0 notYours=0 targetBuff=0
combat sequence aura losses seen=0 lined=0 unknown=0 sealed=0 walks complete=5 incomplete=6 raised=280 unreadable=0
```

`UNIT_AURA` is registered and never refused (`refused=none`), but every one the tally counted had the
"full" shape (`isFullUpdate` plainly true or sealed; that build could not tell which), so none carried a
list to read (`gains seen=0`, `losses seen=0`) and each was a diff. Every in-combat walk raised at every
index: 280 is 7 filter walks times `AURA_LIMIT` 40 (the player's one event over its two filters, the
target's four events, and one target-change walk). The 5 complete walks are the out-of-combat ones. Only
5 `UNIT_AURA` reached the tally in a whole fight, suspiciously few: that build dropped an event whose unit
argument could not be read plain before any counter, so the count may hide more (not yet measured). `COMBAT_LOG_EVENT_UNFILTERED` is
forbidden on Forever, so there is no other source. *Cause:* §3's measured aura read: in combat, on a
tainted (addon) path, `C_UnitAuras.GetAuraDataByIndex` raises ("Auras cannot be accessed when secret
while tainted") instead of answering, so the diff's walk is always incomplete and, by design, an
incomplete walk draws no line. This matches the saved fights: the auras on at the pull are read plain,
and the only fades logged sit at a death (out of combat). *Cost:* the Buffs and Debuffs rows hold only
the changes read as combat ends, before the fight's capture closes. *Do:* (R5-CT-05) the tally counts an event whose unit
cannot be read plain (`sealedUnit`), tells a plainly true `isFullUpdate` (`full`) from a sealed one
(`sealedFull`), and a raise now ends that filter's walk, so a refused unit costs one read and `raised`
counts raising walks, not reads (this fight would read `raised=7`); (R5-CT-06) a sealed `isFullUpdate`
whose `addedAuras` / `removedAuraInstanceIDs` can still be read has them lined (each aura still refused
when any field is sealed) before the diff, in case the client hands a never-secret aura over in the
update info; (R5-CT-07) on Forever the Buffs and Debuffs chips and their settings tell the player, in
plain words, that WoW Forever hides buffs and debuffs from addons during combat. Smoke row R5-CT-SM3
re-measures with the split counters. *Source:* this repo, `modules/CombatLog.lua`; the owner's
`/ct diagnostics`, 2026-11-26.
