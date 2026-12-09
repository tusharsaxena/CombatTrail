# Compat layer — Ka0s Combat Trail

The addon-specific shims on `NS.Compat` (documentation-§3, Tier 2: `core/Compat.lua` publishes three
or more beyond what LibKa0s supplies; the count is
`cat core/Compat*.lua | grep -cE '^\s*function\s+[A-Za-z_][A-Za-z0-9_]*\.'`).

`core/Compat.lua` is the family's root and only file. No other file names a version-variant client
API: a module calls `NS.Compat.Name(...)`. The members LibKa0s-Compat-1.0 supplies (the client
checks `IsRetail`, `IsForever`, `ClientKey`, `ForClient`; the secret guards `IsSecret`, `CanAccess`,
`IsSafeKey`; the spec readers; `UnitCharacterName` and `RealmKey`) are bound here with a stub arm for
a library-absent load and are documented by the library, not here.

## The addon's own shims

| Shim | Answers | Client notes |
|---|---|---|
| `CanAccessTable(t)` | Whether a table may be read (`canaccesstable`, else readable) | No LibKa0s major carries it |
| `SpellTexture(id)` | A spell's icon, the id passed through untested | `C_Spell.GetSpellTexture`, else `GetSpellTexture`; may answer secret in combat |
| `SpellName(id)` | A spell's name | `C_Spell.GetSpellName`, else `GetSpellInfo` |
| `IsAutoRepeatSpell(id)` | Whether an auto-repeat spell (Auto Shot, Shoot) is repeating now: Race mode's late-cast judge takes a sealed success as no press while one does (modules/Race.lua) | `C_Spell.IsAutoRepeatSpell`, nil without it; may answer secret in combat, read through `NS.Secrets` |
| `SpellBaseCooldown(id)` | A spell's base cooldown in ms (the lanes' glow) | May answer secret in combat; read through `NS.Secrets` |
| `SpellHaste()` | The player's spell haste (the haste-adjusted ticks) | Read only out of combat |
| `InPetBattle()` | Whether a pet battle is on | False where the client has none |
| `InVehicle()` | Whether the player rides a vehicle | |
| `InInstance()` | Whether the player is inside an instance (the sim refuses there, test-sim 2026-12-09 TS-3) | |
| `InGroup()` | Whether the player is in a party or a raid (the sim refuses there, TS-3) | |
| `InDelve()` | Whether a delve is in progress | Retail only: always false on WoW Forever |
| `KeystoneLevel()` | The active Mythic+ keystone level | Retail only: always nil on WoW Forever |
| `DelveTierText()` | The delve tier, from the scenario tracker's widgets | Retail only; not verified in game (smoke list) |
| `PvpRules()` | `{ ratedBG, ratedArena, soloShuffle, blitz }` for the board key's PvP bracket | Arena brackets false on WoW Forever |
| `TalentTrees()` | WoW Forever's talent trees, `{ { name, icon, points }, ... }` in tree order, and `"sealed"` as a second value when any answer on the way was secret or an inaccessible table: the spec group or config ID, the config info or its tree IDs, the group list or a row, a group's points (a sealed table is never indexed; modules/Identity.lua picks the predominant tree and keeps its last plain read on `"sealed"`) | Forever only, nil on Retail. `GetNumTalentTabs` / `GetTalentTabInfo` (both return shapes), then the active config's tree in `C_Traits` (`GetGroupDisplayInfoByTreeID`, `GetGroupCurrencyInfo`). Measured on Forever build 70862, out of combat (SM-CT-P7, 2026-11-10): the talent-tab pair is absent and C_Traits answers (config, tree, three groups with their points), so the C_Traits arm is the one in use; `GetSpecializationInfo`'s class-wide pseudo spec is never read (forever-quirks.md) |
| `TalentApis()` | Every talent API's raw answer, for `/ct probe` | Forever only, nil on Retail |
| `PixelSize(frame)` | One physical pixel in `frame`'s UI units: `PixelUtil.GetPixelToUIUnitFactor()` over the frame's effective scale (the spell rows' snap, modules/Hud_Breakdown.lua) | 1 where the client has no PixelUtil; a frame with no effective scale reads as scale 1 |
| `BuildInfo()` | Version, build, interface (the probe, the record) | |
| `ClientApis()` | Which version-variant APIs exist (the probe) | |
| `NamespaceFunctions(ns)` | The function names a client namespace (e.g. `"C_StringUtil"`) carries, sorted, for `/ct probe` | Empty where the namespace is absent |
| `NamespaceFunction(ns, name)` | One function of a client namespace (modules/Format.lua) | nil where the namespace or the function is absent |
| `ColorCurveApi()` | The color-curve API for the probe (issue #7): `{ util, create, step, color }` from `C_CurveUtil.CreateColorCurve`, `Enum.LuaCurveType.Step` and `CreateColor` | Each nil where the client lacks it |
| `ChatSender()` | The function that sends one chat message (Share) | `C_ChatInfo.SendChatMessage`, else `SendChatMessage` |
| `ChatLocked()` | Whether chat sends are refused now (encounters, rated PvP) | False where the client has no lockdown |
| `NumberFormatterCandidates()` | The client's secret-safe number abbreviator constructors, `CreateAbbreviatedNumberFormatter` then `CreateNumericRuleFormatter`, as `{ name, make }` (modules/Format.lua) | Empty where the client has none; Format checks each and takes the first that passes, else falls back to `AbbreviateNumbers` |
| `PopupEditBox(dialog)` | A StaticPopup's edit box (the note popup) | The field name differs between clients |

## Rules

- A client check is always `NS.Compat.IsRetail()`, `IsForever()`, `ClientKey()` or
  `ForClient(list)` (clients-§3), never a project-id comparison in a module.
- A Retail-only shim answers its "absent" value on WoW Forever (false or nil), so a caller needs no
  client check of its own.
- A shim that can meet a secret never tests it; the caller reads the answer through `NS.Secrets`.
