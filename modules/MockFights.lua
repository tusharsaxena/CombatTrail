local _, NS = ...
-- modules/MockFights.lua — the sample data test mode and the sim draw (spec §7 "Test mode", §8 "Sim
-- mode", plan Task 5.1): a made-up fight history for the Results window (about fifty fights across
-- the content kinds, mockup §5), and the made-up fight the HUD and the lanes play. Ported from DPS
-- Race @045f479 (modules/MockRuns.lua) without its race: no length board, no late cast, no status
-- other than a stored fight's "final".
--
-- MADE FRESH, KEPT IN MEMORY, NEVER STORED. Every table here is built on the call, for two made-up
-- hunters on the player's realm. Nothing is written to NS.db: the Results window reads the history
-- through modules/Results_Source.lua's sample seam, the HUD hears the sample fight from
-- modules/Preview.lua and modules/Sim.lua, never from the bus, and no talent loadout is interned
-- (a sample record carries its talents inline, as it carries its gear: Loadouts.TalentsOf, TS-8).
--
-- ONE FIGHT, ONE PLAN. A sample fight is built the way a real one comes about: a PLAN of what
-- happened (its casts and every damage hit, from the client's rotation in modules/MockRotations.lua,
-- with a generator seeded from the fight's id), and everything a window draws is read from that
-- plan: the record's spells, casts, cooldowns and usage, the chart's steps, the HUD's live and final
-- reads, the lanes' icons. The seed makes it repeatable: the same id always plans the same fight.
-- Never math.random here.
--
-- CLIENTS (clients-§4). Each board declares the clients it exists on: Mythic+, delves, arenas and
-- the training dummies (an empty seed on WoW Forever, defaults/Dummies.lua) are Retail's, so the
-- Forever history holds none of them. The figures are scaled per client, picked once at FILE SCOPE.
--
-- ONE SHOWCASE (callout plan row C6, owner 2026-11-14): the set is fixed, the same for every
-- character that opens it: the two hunters live on MockFights.REALM, never the player's realm.
-- Every view reads the one plan, so they agree: a record's damage is its player plus its pet and its
-- spell rows add up to it, its DPS is that damage over its length, the live read's DPS is its damage
-- over the HUD's clock (seconds past the first hit), the live pet rows carry the pet's name for the
-- breakdown's name column (as Meter.ReadLive's do while a pet is out), and the Race window's
-- checkpoints are its best's straight line. The player's own settings still apply as they do to a
-- real fight: the recording filters, a lane's ignore list, the late-cast ignore list.

local MockFights = {}
NS.MockFights = MockFights

local L = NS.L

-- The first damage lands this long after combat entry (the HUD's clock starts there).
MockFights.FIRST_HIT = 1.0

-- How a plan varies a rotation: a spell's luck over the fight (either way), the drift of its first
-- cast (s) and of its cadence (a fraction), the chance a cast is skipped, the chance one is
-- interrupted (the lanes' mark), the crit chance (a crit doubles the hit), a direct hit's flight
-- time (s), and how far behind the pet's cast follows the player's (Kill Command).
local LUCK, DRIFT_FROM, DRIFT_EVERY, SKIP, INTERRUPT, CRIT, TRAVEL, ECHO = 0.16, 0.25, 0.06, 0.05, 0.02, 0.25, 0.3, 0.1
local HOUR = 3600
local RETAIL = { "retail" }

-- The client's figures (clients-§5): a Retail fight's DPS is in the hundreds of thousands, a
-- Forever one's in the hundreds; the level, the spec and the item levels follow.
local FOREVER = NS.Compat.IsForever()
local CLIENT = FOREVER and {
    scale = 4, level = 60, raid = { 9, "40 Player" },
    -- The predominant talent tree stands in for the spec (modules/Identity.lua, v0.2 plan Task A4).
    specID = "tree:HUNTER:1", specName = "Beast Mastery", specIcon = 132164, trees = { 31, 20, 0 },
    stats = { v = 1, stamina = 4100, armor = 3900, critRating = 0, crit = 18.20, hasteRating = 0, haste = 0 },
    -- A sample carries its gear inline, never a set in db.global.gearSets (Loadouts.GearOf reads both).
    gear = { [1] = "16939", [5] = "16942", [7] = "16938", [13] = "19991", [18] = "18855" },
} or {
    scale = 1000, level = 90, raid = { 15, "Heroic" }, specID = 253, specName = "Beast Mastery",
    stats = { v = 1, primaryStat = 2, primary = 41800, stamina = 182000, armor = 24100, critRating = 5120,
              crit = 24.31, hasteRating = 6480, haste = 21.60, masteryRating = 4380, mastery = 42.15,
              versRating = 2310, vers = 7.11 },
    -- The 12.1.7 season's (test-sim 2026-12-26 TS-1): Frenzy's Rebuke (Vorasius), Robes of the Voidbound
    -- (Imperator Averzian), Eternal Flame Scaleguards (Belo'ren), Ranger-Captain's Iridescent Insignia
    -- and Ranger-Captain's Lethal Recurve (Crown of the Cosmos), each in the `wow` DB2's ItemSparse and
    -- JournalEncounterItem at 12.1.7.71586 (docs/test-sim/2026-12-26/evidence/). The stats block above
    -- is still last season's scale: no DB2 table states a Heroic hunter's ratings, so it was left.
    gear = { [1] = "249317", [5] = "249310", [7] = "249324", [13] = "249345", [16] = "249288" },
    -- Its talents inline too (Loadouts.TalentsOf, test-sim 2026-12-09 TS-8): a made-up loadout on the
    -- Dark Ranger hero tree (Black Arrow is in the rotation), with no import string, since a made-up one
    -- could not open a tree. WoW Forever's talents line reads `trees` above instead.
    talents = { specID = 253, name = "Single target", heroName = "Dark Ranger" },
}
MockFights.SCALE = CLIENT.scale

-- The two made-up hunters: the main one every sample fight of the HUD and the sim is fought by,
-- both on one made-up realm, and the player targets of the battleground and the arena. Every one is
-- read from LibKa0s-Sim-1.0, never typed here (preview-mode *Sample characters*, *Every name comes
-- from the library*, standard v2.120.0; LibKa0s#87, #104): the main hunter is the collection's
-- protagonist, Sim.Sample()[1] for the running client; the alt, its pet and the targets are the
-- first of their class in the library's shared crowd, Sim.SampleCrowd(client, CROWD_SIZE,
-- CROWD_SEED). The seed keeps the showcase the same on every load, and this one names the same
-- people on both clients. CROWD_SIZE is the Retail class count, which the library guarantees holds
-- every class. Read once at FILE SCOPE (core/SimSetup.lua resolved NS.SimLib earlier). With no
-- library there is no list to fall back on, so each is the unknown name the Results window shows.
MockFights.CROWD_SIZE, MockFights.CROWD_SEED = 13, 13307
local NAMELESS = { name = "?", realm = "?" }

local function protagonist(Sim)
    local rows = type(Sim.Sample) == "function" and Sim.Sample()
    local row = type(rows) == "table" and rows[1]
    if type(row) == "table" and row.classFile == "HUNTER" and row.name and row.realm and row.pet then
        return row
    end
    return NAMELESS
end

--- The library's people: the protagonist and the first crowd row of each class, by class.
local function samplePeople()
    local Sim = NS.SimLib
    if type(Sim) ~= "table" then return NAMELESS, {} end
    local byClass = {}
    if type(Sim.SampleCrowd) == "function" then
        for _, row in ipairs(Sim.SampleCrowd(NS.Compat.ClientKey(), MockFights.CROWD_SIZE, MockFights.CROWD_SEED)) do
            byClass[row.classFile] = byClass[row.classFile] or row
        end
    end
    return protagonist(Sim), byClass
end
local HUNTER, CROWD = samplePeople()
local ALT = CROWD.HUNTER or NAMELESS
-- The name a person carries on this client (preview-mode, *Sample characters*, rule 3; forever-quirks-
-- §4; test-sim 2026-12-09 TS-4): on WoW Forever the whole "First Surname" the client names a character
-- by (the library's `fullName`), on Retail the one word beside its realm.
local function nameOf(row) return FOREVER and row.fullName or row.name end
--- The crowd's first `classFile`'s name, or the unknown name.
local function crowdName(classFile) return nameOf(CROWD[classFile] or NAMELESS) end
MockFights.REALM = HUNTER.realm
-- The Retail item levels sit on the 12.1.7 Heroic raid track, 259 to 285 (ItemBonusListGroup 611's
-- ItemScalingConfig rows at 12.1.7.71586; test-sim 2026-12-26 TS-1).
local CHARS = {
    me = { name = nameOf(HUNTER), ilvl = FOREVER and 66.2 or 271.4, pet = HUNTER.pet },
    alt = { name = nameOf(ALT), ilvl = FOREVER and 63.0 or 266.0, pet = ALT.pet },
}

-- ── the boards ──────────────────────────────────────────────────────────────────────────────────
-- What a fight was against, as a fight's snapshot and encounter carry it (modules/Identity.lua reads
-- them into the identity, so a sample's board key is a real one's). The content is real and the
-- client's own (test-sim 2026-12-09 TS-6; clients-§5, picked once at FILE SCOPE): Midnight's on
-- Retail; on WoW Forever Molten Core, Stratholme and Winterspring, each map and encounter ID checked in
-- the `wowf` DB2 (Map, DungeonEncounter, 1.60.1.71346) and each creature in ForeverDB (v2026.11.27.57).
-- The board KEYS are the same on both clients (Preview.BOARD and the sim's scenarios name them), so
-- on WoW Forever "vorasius" is Lucifron's board, "averzian" Magmadar's and "salhadaar" Ragnaros's.
-- On Retail "gale" is Emberdawn's: the key keeps its old word.
-- Each Retail map and encounter ID is checked by name in the `wow` DB2 (Map, DungeonEncounter,
-- 12.1.7.71586; test-sim 2026-12-31 TS-5, docs/test-sim/2026-12-31/evidence/). The client's tables name
-- no boss's creature ID, so the Retail bosses carry none, as a real fight whose GUID could not be read.

local CONTENT = FOREVER and {
    raid = { "Molten Core", 409 },
    bosses = { vorasius = { 663, "Lucifron", 12118 }, averzian = { 664, "Magmadar", 11982 },
               salhadaar = { 672, "Ragnaros", 11502 } },
    dungeon = { "Stratholme", 329, 484, "Baron Rivendare", 10440 },
    world = { "Winterspring", "Winterfall Ursa", 7438 },
    battleground = 489,   -- Warsong Gulch's map on WoW Forever; Retail's is 2106 (489 is "Classic" there)
} or {
    raid = { "The Voidspire", 2912 },
    bosses = { vorasius = { 3177, "Vorasius" }, averzian = { 3176, "Imperator Averzian" },
               salhadaar = { 3179, "Fallen-King Salhadaar" } },
    dungeon = { "Murder Row", 2813, 3101, "Kystia Manaheart" },
    world = { "Eversong Woods", "Ghostclaw Lynx", 250496 },
    battleground = 2106,
}

local function raid(encounterID, name, creatureID, diff)
    return {
        where = { instanceType = "raid", instanceName = CONTENT.raid[1], instanceID = CONTENT.raid[2],
                  difficultyID = diff[1], difficultyName = L[diff[2]] },
        encounter = { id = encounterID, name = name, difficultyID = diff[1] },
        target = { name = name, creatureID = creatureID },
    }
end

local function keystone()
    return { instanceType = "party", instanceName = "Windrunner Spire", instanceID = 2805, difficultyID = 8,
             difficultyName = L["Mythic Keystone"], keystoneLevel = 12 }
end

local function boss(key, diff)
    local e = CONTENT.bosses[key]
    return raid(e[1], e[2], e[3], diff)
end

local function boards()
    local d, w = CONTENT.dungeon, CONTENT.world
    local out = {
        vorasius = boss("vorasius", CLIENT.raid),
        averzian = boss("averzian", CLIENT.raid),
        -- The sim's "first" scenario fights here: no history row names it.
        salhadaar = boss("salhadaar", CLIENT.raid),
        dungeon = {
            where = { instanceType = "party", instanceName = d[1], instanceID = d[2], difficultyID = 1,
                      difficultyName = L["Normal"] },
            encounter = { id = d[3], name = d[4], difficultyID = 1 },
            target = { name = d[4], creatureID = d[5] },
        },
        bg = { where = { instanceType = "pvp", instanceName = "Warsong Gulch",
                         instanceID = CONTENT.battleground, difficultyID = 0,
                         maxPlayers = 10, pvpBracket = "10" },
               target = { name = crowdName("SHAMAN") } },
        world = { where = { instanceType = "none", instanceName = w[1], difficultyID = 0 },
                  target = { name = w[2], creatureID = w[3] } },
    }
    if not NS.Compat.ForClient(RETAIL) then return out end
    out.vorasiusM = boss("vorasius", { 16, "Mythic" })
    out.gale = { where = keystone(), encounter = { id = 3056, name = "Emberdawn", difficultyID = 8 },
                 target = { name = "Emberdawn" } }
    out.ravager = { where = keystone(), target = { name = "Spire Ravager" } }
    out.delve = { where = { instanceType = "scenario", instanceName = "Twilight Crypts", instanceID = 2961,
                            difficultyID = 208, difficultyName = L["Delves"], isDelve = true, delveTier = 8 },
                  target = { name = "Twilight Shadowblade", creatureID = 239854 } }
    out.arena = { where = { instanceType = "arena", instanceName = "Nagrand Arena", instanceID = 1505,
                            difficultyID = 0, maxPlayers = 3, pvpBracket = "r3" },
                  target = { name = crowdName("ROGUE") } }
    out.dummy = { where = { instanceType = "none", instanceName = "Silvermoon City", difficultyID = 0 },
                  -- The seed's name, not the player's list's: a switched-off built-in keeps its name here.
                  target = { name = (NS.Dummies.BuiltIn(31146) or {}).name, creatureID = 31146 } }
    return out
end

--- The board `key` as a fight carries it ({ where, encounter?, target }), or nil when this client
--- has no such board. A table is taken as the board itself (a race sample's dummy, modules/MockRaces.lua).
function MockFights.Board(key)
    if type(key) == "table" then return key end
    return boards()[key]
end

-- The history: { who, board, ago (hours), len (s), dps (thousands on Retail), chart?, note?,
-- noMajor? (missed its long cooldowns), noPet?, dry? (no potion) }. A board this client lacks is
-- left out of its history. The newest open-world fight's note is exactly Recorder.NOTE_MAX characters,
-- so a full note's wrapping is drawn on both clients (test-sim 2026-12-09 TS-17). The last rows reach
-- back through the 90 days a fight is kept, each a whole number of weeks before a newer one's hour, so
-- Insights' heatmap has a busy hour and its shades between (test-sim 2026-12-31 TS-1). They are slower
-- than the newer fights on their boards, so no best moves, and they stay at the end: a row's place is
-- its fight's id, and the id its plan's seed.
local HISTORY = {
    { "me", "vorasius", 2, 252, 186.9, chart = true, note = "Sample note: every cooldown in the opener" },
    { "me", "vorasius", 50, 271, 182.9 },
    { "me", "vorasius", 74, 266, 179.4, dry = true },
    { "me", "vorasius", 98, 259, 176.0 },
    { "me", "vorasius", 122, 280, 171.2 },
    { "me", "vorasius", 146, 290, 168.5, noMajor = true },
    { "alt", "vorasius", 30, 248, 168.0 },
    { "me", "vorasiusM", 3, 310, 162.4, chart = true },
    { "me", "vorasiusM", 51, 322, 158.8 },
    { "me", "averzian", 2.2, 338, 172.2, chart = true },
    { "me", "averzian", 50.5, 351, 169.9 },
    { "me", "averzian", 74.3, 344, 166.1 },
    { "alt", "averzian", 31, 360, 155.3 },
    { "alt", "averzian", 160, 372, 149.0 },
    { "me", "gale", 20, 126, 169.0, chart = true },
    { "me", "gale", 44, 131, 165.2 },
    { "alt", "gale", 68, 140, 151.7 },
    { "me", "ravager", 20.2, 48, 238.3 },
    { "me", "ravager", 20.4, 41, 225.0 },
    { "me", "ravager", 44.1, 52, 231.6 },
    { "me", "dungeon", 26, 95, 158.2 },
    { "me", "dungeon", 140, 102, 150.1 },
    { "alt", "dungeon", 92, 99, 147.4 },
    { "me", "delve", 6, 74, 162.0 },
    { "me", "delve", 30, 81, 158.6 },
    { "me", "delve", 54, 69, 160.3, note = "Sample note: tier 8 with the bountiful key" },
    { "me", "bg", 9, 64, 121.4 },
    { "me", "bg", 33, 58, 117.9 },
    { "me", "bg", 105, 71, 124.0 },
    { "me", "arena", 10, 92, 98.2 },
    { "me", "arena", 34, 105, 95.6 },
    { "me", "world", 12, 41, 142.0,
      note = "Sample note: an open-world pull, every cooldown lined up with the opener, the pet on the target from the first second, focus never capped, the trinket held for the second window, and no death to note." },
    { "me", "world", 60, 36, 139.5 },
    { "alt", "world", 84, 44, 131.8 },
    { "me", "dummy", 1, 90, 178.0, chart = true, note = "Sample note: a clean dummy pull" },
    { "me", "dummy", 2.5, 90, 166.2, noPet = true },
    { "me", "dummy", 25, 90, 174.4 },
    { "me", "dummy", 49, 120, 172.9 },
    { "me", "dummy", 145, 60, 169.3 },
    { "alt", "dummy", 26, 90, 160.1 },
    { "me", "world", 180, 38, 134.2 },
    { "me", "world", 348, 43, 132.9 },
    { "me", "world", 516, 36, 131.5 },
    { "me", "world", 852, 40, 129.8 },
    { "me", "world", 1356, 44, 127.4 },
    { "me", "world", 2028, 37, 125.1 },
    { "me", "bg", 201, 61, 115.8 },
    { "me", "bg", 369, 70, 113.2 },
    { "me", "bg", 705, 58, 111.7 },
    { "alt", "world", 252, 41, 127.3 },
    { "alt", "world", 1596, 39, 124.6 },
}
MockFights.HISTORY = HISTORY

-- ── who ─────────────────────────────────────────────────────────────────────────────────────────

--- A made-up hunter as a record's `who` carries it ("me", the main one, or "alt"), on the sample
--- realm and the player's client. `noTree`: the same person read with no talent tree (no specID,
--- specName, specIcon or trees), as a low-level WoW Forever character is (`/ct test notree`, test-sim
--- 2026-12-14 TS-3; CT-REV).
--- @param key string|nil
--- @param noTree boolean|nil
--- @return table who
function MockFights.Character(key, noTree)
    local c = CHARS[key] or CHARS.me
    local who = { name = c.name, realm = MockFights.REALM, client = NS.Compat.ClientKey(), class = "HUNTER",
                  level = CLIENT.level, ilvl = c.ilvl, petName = c.pet, petFamily = "Wolf" }
    if not noTree then
        who.specID, who.specName = CLIENT.specID, CLIENT.specName and L[CLIENT.specName]
        who.specIcon, who.trees = CLIENT.specIcon, CLIENT.trees
    end
    return who
end

--- The identity a fight against board `key` (a key or a board table) resolves to (modules/Identity.lua's
--- own Resolve).
--- @return table|nil identity
function MockFights.Identity(key)
    local b = MockFights.Board(key)
    if not b then return nil end
    return NS.Identity.Resolve({ snapshot = { target = b.target, where = b.where }, encounter = b.encounter })
end

-- ── the plan: one fight ─────────────────────────────────────────────────────────────────────────

-- A repeatable generator for `id` (Park-Miller): 0 <= r() < 1, the same sequence for the same id.
local function seeded(id)
    local MOD, text = 2147483647, tostring(id)
    local state = 7
    for i = 1, #text do state = (state * 31 + text:byte(i)) % MOD end
    state = math.max(1, state)
    local function r()
        state = (state * 16807) % MOD
        return state / MOD
    end
    for _ = 1, 4 do r() end
    return r
end

local function either(r, spread) return (r() * 2 - 1) * spread end
local function round1(v) return math.floor(v * 10 + 0.5) / 10 end

local function rowOn(row, o)
    if row.onPlayer then return false end   -- a sequence aura alone (TS-7): no cast, no damage
    if row.major and o.noMajor then return false end
    if (row.pet or row.echo) and o.noPet then return false end
    if row.use == "potion" and o.dry then return false end
    return true
end

local function addHit(plan, at, id, size, pet, r)
    if at > plan.length then return end
    local amount = size * (r() < CRIT and 2 or 1)
    plan.hits[#plan.hits + 1] = { t = math.max(MockFights.FIRST_HIT, at), id = id, amount = amount, pet = pet }
end

local function addCast(plan, t, id, pet, cut)
    plan.casts[#plan.casts + 1] = { t = round1(t), spellID = id, unit = pet and "pet" or "player",
                                    interrupted = cut == true }
end

-- One cast's damage: a direct hit after its flight, or its ticks; an echo's lands as the pet's.
local function castHits(plan, row, t, size, r)
    if row.none or not row.hit then return end
    local id, pet = row.id, row.pet == true
    if row.echo then id, pet, t = row.echo, true, t + ECHO end
    if not row.ticks then return addHit(plan, t + TRAVEL, id, size, pet, r) end
    for i = 1, row.ticks do addHit(plan, t + i * row.gap, id, size, pet, r) end
end

-- Whether the plan's one ruled interruption falls on this cast (test-sim 2026-12-09 TS-14): the first
-- cast of the player's that deals damage inside `plan.cut`'s window, in rotation order, so the lanes'
-- interrupted mark is on screen in test mode's held window and in a sim by rule, not by the seed's
-- 2 percent. The seeded roll is drawn first either way, so the rest of the plan does not shift for it.
local function ruledCut(plan, row, t)
    local w = plan.cut
    if not w or w.done or row.none or row.pet or t <= w[1] or t > w[2] then return false end
    w.done = true
    return true
end

-- One cast of `row` at `t`: the lanes' casts, the usage's uses and the damage.
local function castOnce(plan, row, t, size, r)
    if row.passive then return castHits(plan, row, t, size, r) end
    local cut = not row.none and r() < INTERRUPT
    if not cut then cut = ruledCut(plan, row, t) end
    addCast(plan, t, row.id, row.pet, cut)
    if cut then return end
    if row.echo then addCast(plan, t + ECHO, row.echo, true, false) end
    if row.use then plan.uses[#plan.uses + 1] = { row = row, t = round1(t) } end
    castHits(plan, row, t, size, r)
end

-- One rotation row through the fight. Its first cast is never skipped.
local function playRow(plan, row, r)
    local size = (row.hit or 0) * (1 + either(r, LUCK))
    local every = row.every * (1 + either(r, DRIFT_EVERY))
    local t, first = math.max(0, row.from + either(r, DRIFT_FROM)), true
    if row.major then
        plan.majors = (plan.majors or 0) + 1
        if plan.majors == 2 and plan.lateMajor then t = plan.lateMajor end
    end
    if not row.passive then plan.cooldowns[row.id] = row.cd or 0 end
    if row.echo then plan.cooldowns[row.echo] = 0 end
    while t < plan.length do
        if first or r() >= SKIP then castOnce(plan, row, t, size, r) end
        first = false
        t = t + every
    end
end

local function byTime(a, b)
    if a.t ~= b.t then return a.t < b.t end
    return a.id < b.id
end

-- The hits scaled to `damage` exactly (the largest takes the rounding), in time order.
local function settle(plan, damage)
    local sum = 0
    for _, h in ipairs(plan.hits) do sum = sum + h.amount end
    if sum <= 0 then return end
    local kept, top = 0, plan.hits[1]
    for _, h in ipairs(plan.hits) do
        h.amount = math.floor(h.amount * damage / sum)
        kept = kept + h.amount
        if h.amount > top.amount then top = h end
    end
    top.amount = top.amount + damage - kept
    table.sort(plan.hits, byTime)
end

--- The plan of one fight: what was cast and every damage hit, `damage` in all over `length` s.
--- `cut` { from, to } rules one interrupted cast inside that window (TS-14, ruledCut).
--- `lateMajor` holds the second long cooldown back to that second (test mode's lane, test-sim
--- 2026-12-31 TS-3): neither deals damage, so nothing else in the plan moves.
--- @param o table  { id, length, damage, noMajor?, noPet?, dry?, cut?, lateMajor? }
--- @return table plan  { id, length, casts, cooldowns, hits, uses }
function MockFights.Plan(o)
    local plan = { id = o.id, length = o.length, casts = {}, cooldowns = {}, hits = {}, uses = {},
                   cut = type(o.cut) == "table" and { o.cut[1], o.cut[2] } or nil, lateMajor = o.lateMajor }
    local r = seeded(o.id)
    for _, row in ipairs(NS.MOCK_ROTATION) do
        if rowOn(row, o) then playRow(plan, row, r) end
    end
    settle(plan, math.floor(o.damage))
    table.sort(plan.casts, function(a, b)
        if a.t ~= b.t then return a.t < b.t end
        return a.spellID < b.spellID
    end)
    return plan
end

-- ── what the plan's meter holds ─────────────────────────────────────────────────────────────────

local function byTotal(a, b)
    if a.total ~= b.total then return a.total > b.total end
    return a.spellID < b.spellID
end

--- The plan's totals `t` seconds into the fight: the player's, the pet's, and each spell's.
--- @return number player, number pet, table spells  { { spellID, total, isPet } }, highest first
function MockFights.TotalAt(plan, t)
    local player, pet, rows, index = 0, 0, {}, {}
    for _, h in ipairs(plan.hits) do
        if h.t > t then break end
        if h.pet then pet = pet + h.amount else player = player + h.amount end
        local key = (h.pet and "p" or "") .. h.id
        local row = index[key]
        if not row then
            row = { spellID = h.id, total = 0, isPet = h.pet }
            index[key], rows[#rows + 1] = row, row
        end
        row.total = row.total + h.amount
    end
    table.sort(rows, byTotal)
    return player, pet, rows
end

-- One source's part of a read, over `secs` seconds; nil with no spell of its own. `name`, for a live
-- read: each row's creature name as the meter carries it (the pet's on the pet's rows, "" on the
-- player's).
local function part(spells, isPet, total, secs, name)
    local list, max = {}, 0
    for _, sp in ipairs(spells) do
        if sp.isPet == isPet then
            list[#list + 1] = { spellID = sp.spellID, total = sp.total, dps = sp.total / secs, creatureName = name }
            max = math.max(max, sp.total)
        end
    end
    if #list == 0 then return nil end
    return { total = total, dps = total / secs, maxAmount = max, spells = list }
end

-- The folded live read: one source, the pet's rows in it under the pet's name (LiveAt's `merged`).
local function mergedLive(spells, total, secs, petName)
    local list, max = {}, 0
    for i, sp in ipairs(spells) do
        list[i] = { spellID = sp.spellID, total = sp.total, dps = sp.total / secs,
                    creatureName = petName and (sp.isPet and petName or "") or nil }
        max = math.max(max, sp.total)
    end
    local p = #list > 0 and { total = total, dps = total / secs, maxAmount = max, spells = list, rung = "sample" } or nil
    return { player = p, pet = nil, petOut = petName ~= nil, petDash = petName ~= nil and NS.Meter.FOLDS_PET }
end

--- The live read `t` seconds into the fight (combat entry's clock), in Meter.ReadLive's shape (plain,
--- where a real one is opaque); a source with no hit yet is nil, as the meter has no row for it. Its
--- DPS is the damage over the HUD's clock, the seconds past the first hit (at least one). With the
--- plan's pet named (MockFights.Fight), the pet is out: `petOut`, and the pet's rows carry its name.
--- A plan with `merged` set (`/ct test merged`, test-sim 2026-12-31 TS-2) reads as a pet class's fight
--- does in combat, the pet folded in: every row and the whole damage the player's, no pet part, and on a
--- folding client (Meter.FOLDS_PET) the Pet row's dash (`petDash`).
--- @return table live  { player = {total, dps, rung, maxAmount, spells}|nil, pet = {...}|nil, petOut, petDash }
function MockFights.LiveAt(plan, t)
    t = math.min(t, plan.length)
    local player, pet, spells = MockFights.TotalAt(plan, t)
    local secs = math.max(1, t - MockFights.FIRST_HIT)
    local petName = plan.petName
    if plan.merged then return mergedLive(spells, player + pet, secs, petName) end
    local p = part(spells, false, player, secs, petName and "" or nil)
    if p then p.rung = "sample" end
    return { player = p, pet = part(spells, true, pet, secs, petName), petOut = petName ~= nil, petDash = false }
end

--- The read after combat, in Meter.ReadFinal's shape, over `duration` seconds.
--- @return table final  { duration, player, pet|nil, merged = { total, dps, spells } }
function MockFights.FinalOf(plan, duration)
    local player, pet, spells = MockFights.TotalAt(plan, math.huge)
    local p = part(spells, false, player, duration) or { total = 0, dps = 0, spells = {} }
    local q = part(spells, true, pet, duration)
    local merged = {}
    for i, sp in ipairs(spells) do merged[i] = { spellID = sp.spellID, total = sp.total, isPet = sp.isPet } end
    return { duration = duration, player = p, pet = q,
             merged = { total = player + pet, dps = (player + pet) / duration, spells = merged } }
end

--- The plan's casts by `t` seconds (modules/Casts.lua's list shape) and their base cooldowns.
--- @return table casts, table cooldowns
function MockFights.CastsAt(plan, t)
    local out = {}
    for _, c in ipairs(plan.casts) do
        if c.t > t then break end
        out[#out + 1] = c
    end
    return out, plan.cooldowns
end

--- A chart store for the whole plan (modules/Slices.lua's Seed shape): the running totals at each
--- step's boundary, plain.
--- @return table rec
function MockFights.Slices(plan)
    local step, hits = NS.Slices.STEP, plan.hits
    local values, pet, i, k, player, petTotal = {}, {}, 1, 1, 0, 0
    while NS.Slices.Boundary(k) <= plan.length + 1e-6 do
        local at = NS.Slices.Boundary(k)
        while i <= #hits and hits[i].t <= at do
            local h = hits[i]
            if h.pet then petTotal = petTotal + h.amount else player = player + h.amount end
            i = i + 1
        end
        values[k], pet[k] = player, petTotal
        k = k + 1
    end
    return { step = step, values = values, pet = pet, count = k - 1, filled = k - 1, next = k, open = false }
end

--- Fill fight `fightID`'s open chart store up to `t` seconds, one read per step (test mode's held
--- HUD draws its chart so far). A `merged` plan's steps hold the pet's damage in the player's total, with
--- none beside it, as a real fight's do in combat (Slices.PlayerOnly).
function MockFights.FillSlices(fightID, plan, t)
    local k = 1
    while NS.Slices.Boundary(k) <= t + 1e-6 do
        local player, pet = MockFights.TotalAt(plan, NS.Slices.Boundary(k))
        if plan.merged then player, pet = player + pet, nil end
        NS.Slices.Record(fightID, NS.Slices.Boundary(k), player, pet)
        k = k + 1
    end
end

-- ── the sample Combat Sequence (owner feedback round 4, R4-CT-01) ──────────────────────────────
-- What a real fight's capture would have heard of the plan (modules/CombatLog.lua's saved line
-- shape): each plan cast a CAST line (the player's or the pet's, an interrupted one marked), and the
-- made-up auras of the rotation's `buff` and `debuff` rows: a buff on the player, a debuff the player
-- put on the target (the sequence's one target, `g` 1); and its `onPlayer` rows, a debuff on the player
-- (TS-7). A cast whose aura is still up refreshes it,
-- which is no line (as UNIT_AURA's refresh is none); an aura that runs out inside the fight is its
-- loss line, one that would outlast it has none. Pure: read from the plan alone, no generator.

-- [spellID] = { kind, seconds } from the client's rotation (an interrupted cast puts on nothing),
-- read at the first call.
local auraOf
local function auras()
    if auraOf then return auraOf end
    auraOf = {}
    for _, row in ipairs(NS.MOCK_ROTATION) do
        if row.buff then auraOf[row.id] = { "buff", row.buff }
        elseif row.debuff then auraOf[row.id] = { "debuff", row.debuff } end
    end
    return auraOf
end

local function line(out, t, k, u, id, f, g)
    out[#out + 1] = { t = round1(t), k = k, u = u, id = id, f = f, g = g, o = #out + 1 }
end

local function auraLine(out, aura, on, t)
    local K, U = NS.CombatLog.KIND, NS.CombatLog.UNIT
    if aura.kind == "buff" then return line(out, t, on and K.BUFF_ON or K.BUFF_OFF, U.player, aura.id) end
    line(out, t, on and K.DEBUFF_ON or K.DEBUFF_OFF, U.target, aura.id, nil, 1)
end

-- One cast's aura: gained, or refreshed while it is still up (an earlier one that ran out is lost).
local function castAura(out, up, c)
    local a = auras()[c.spellID]
    if not a or c.interrupted then return end
    local cur = up[c.spellID]
    if cur and cur.till >= c.t then
        cur.till = c.t + a[2]
        return
    end
    if cur then auraLine(out, cur, false, cur.till) end
    cur = { id = c.spellID, kind = a[1], till = c.t + a[2] }
    if not up[c.spellID] then up[#up + 1] = c.spellID end
    up[c.spellID] = cur
    auraLine(out, cur, true, c.t)
end

local function byLine(a, b)
    if a.t ~= b.t then return a.t < b.t end
    return a.o < b.o
end

-- The rotation's made-up debuffs on the player (its `onPlayer` rows, test-sim 2026-12-09 TS-7): gained
-- on their own clock, lost when they run out inside the fight; no cast puts them on.
local function playerDebuffs(out, length)
    local K, U = NS.CombatLog.KIND, NS.CombatLog.UNIT
    for _, row in ipairs(NS.MOCK_ROTATION) do
        if row.onPlayer then
            local t = row.from
            while t < length do
                line(out, t, K.DEBUFF_ON, U.player, row.id)
                if t + row.onPlayer <= length then line(out, t + row.onPlayer, K.DEBUFF_OFF, U.player, row.id) end
                t = t + row.every
            end
        end
    end
end

--- The plan's Combat Sequence, oldest first, in the saved log's shape ({ t, k, u, id?, f?, g? }),
--- every line of the plan (MockFights.Record keeps the newest a saved fight keeps). Made once per
--- plan and kept on it (`plan.sequence`): read it, never change it.
--- @return table lines
function MockFights.SequenceOf(plan)
    if plan.sequence then return plan.sequence end
    local K, U, F = NS.CombatLog.KIND, NS.CombatLog.UNIT, NS.CombatLog.FLAG
    local out, up = {}, {}
    for _, c in ipairs(plan.casts) do
        line(out, c.t, K.CAST, c.unit == "pet" and U.pet or U.player, c.spellID, c.interrupted and F.INTERRUPTED or nil)
        castAura(out, up, c)
    end
    for _, id in ipairs(up) do
        local cur = up[id]
        if cur.till <= plan.length then auraLine(out, cur, false, cur.till) end
    end
    playerDebuffs(out, plan.length)
    table.sort(out, byLine)
    for _, e in ipairs(out) do e.o = nil end
    plan.sequence = out
    return out
end

-- The record's saved log: the newest lines a saved fight keeps by default, and how many were not.
local function logOf(plan)
    local all, keep = MockFights.SequenceOf(plan), NS.Constants.LOG.MAX_PER_FIGHT
    local first, log = math.max(1, #all - keep + 1), {}
    for i = first, #all do
        local e = all[i]
        log[#log + 1] = { t = e.t, k = e.k, u = e.u, id = e.id, f = e.f, g = e.g }
    end
    return log, first - 1
end

-- ── the record ──────────────────────────────────────────────────────────────────────────────────

-- What the plan used (modules/Usage.lua's record shape): the trinket and the potion it cast, the
-- food it ate before the pull.
local function usageOf(plan)
    local used, candidates, byItem = {}, {}, {}
    for _, row in ipairs(NS.MOCK_ROTATION) do
        if row.use then candidates[#candidates + 1] = { itemID = row.item, kind = row.use, slot = row.slot } end
    end
    for _, u in ipairs(plan.uses) do
        local e = byItem[u.row.item]
        if not e then
            e = { itemID = u.row.item, kind = u.row.use, slot = u.row.slot, times = {}, n = 0, src = "cast" }
            byItem[u.row.item], used[#used + 1] = e, e
        end
        e.n = e.n + 1
        e.times[#e.times + 1] = u.t
    end
    used[#used + 1] = { kind = "food", n = 1, src = "buff" }
    return { v = NS.Usage.VERSION, used = used, candidates = candidates, edited = false }
end

local function buildOf()
    local _, build = NS.Compat.BuildInfo()
    return NS.Secrets.PlainString(build)
end

local function copy(t)
    local out = {}
    for k, v in pairs(t or {}) do out[k] = v end
    return out
end

-- A sample fight's targets (issue #6): its primary target with most of the damage, and two adds of one
-- kind merged into one row, as Recorder.Targets stores them.
local function targetsOf(ident, merged)
    local main = math.floor(merged * 0.7 + 0.5)
    return NS.Recorder.Targets({
        { name = type(ident.targetName) == "string" and ident.targetName or NS.L["Unknown target"], total = main },
        { name = NS.L["Sample add"], total = math.floor((merged - main) / 2) },
        { name = NS.L["Sample add"], total = merged - main - math.floor((merged - main) / 2) },
    })
end

--- A sample fight's record in the stored shape (modules/Recorder.lua's header), never stored, and
--- the plan it was read from.
--- @param o table  { id, t (epoch), who, board, length, damage | dps, note?, noMajor?, noPet?, dry? }
--- @param plan table|nil  MockFights.Plan's; made here when nil
--- @return table record, table plan
function MockFights.Record(o, plan)
    plan = plan or MockFights.Plan({ id = o.id, length = o.length, damage = o.damage or o.dps * o.length,
                                     noMajor = o.noMajor, noPet = o.noPet, dry = o.dry })
    local final = MockFights.FinalOf(plan, o.length)
    local ident = MockFights.Identity(o.board)
    local merged = final.merged.total
    local record = {
        schema = NS.Recorder.CT_SCHEMA, id = o.id, t = o.t or time(), duration = o.length, who = o.who,
        identity = ident, boardKey = NS.Identity.BoardKey(ident),
        damage = { merged = merged, player = final.player.total, pet = final.pet and final.pet.total },
        dps = round1(merged / o.length), meterDps = round1(merged / math.ceil(o.length)),
        spells = NS.CastCodec.EncodeSpells(final.merged.spells), casts = NS.CastCodec.Encode(plan.casts),
        cooldowns = plan.cooldowns, gear = copy(CLIENT.gear), stats = copy(CLIENT.stats), usage = usageOf(plan),
        talents = CLIENT.talents and { specID = CLIENT.talents.specID, name = L[CLIENT.talents.name],
                                       heroName = L[CLIENT.talents.heroName] } or nil,
        targets = targetsOf(ident, merged),
        logTargets = { { name = ident and ident.targetName or nil } },
        note = o.note, client = NS.Compat.ClientKey(), build = buildOf(), version = NS.version,
        status = "final", sample = true,
    }
    record.log, record.logDropped = logOf(plan)
    return record, plan
end

--- The sample history for the Results window: { fights, slices }, built fresh (Source.Use's shape),
--- the sample races among the fights on Retail. MockFights.Dataset hands out copies of one build.
--- @return table dataset
function MockFights.Build()
    local now, have = time(), boards()
    local data = { fights = {}, slices = {} }
    for i, h in ipairs(HISTORY) do
        if have[h[2]] then
            local record, plan = MockFights.Record({
                id = ("sample-%02d"):format(i), t = math.floor(now - h[3] * HOUR), who = MockFights.Character(h[1]),
                board = h[2], length = h[4], dps = h[5] * CLIENT.scale, note = h.note and L[h.note] or nil,
                noMajor = h.noMajor, noPet = h.noPet, dry = h.dry,
            })
            data.fights[#data.fights + 1] = record
            if h.chart then data.slices[record.id] = MockFights.Slices(plan) end
        end
    end
    -- Race mode's sample races beside the fights (Retail only: modules/MockRaces.lua loads nowhere else).
    if NS.MockRaces then NS.MockRaces.AddTo(data, now) end
    return data
end

-- THE SESSION'S BUILD (PL-R-CombatTrail F2, the 2026-12-19 perf audit's row 2). Building the sample
-- history costs 73 to 103 ms and 20 MB in one frame, and test mode, the sim and every state word
-- asked for a fresh one. It is built once a session (dropped on a SETTINGS_CHANGED: the Training
-- dummies and late-cast lists, and the profile, decide what a sample race reads as) and each ask gets
-- a copy: a fresh fights array of fresh record tables, each record's own fields copied, its usage
-- table (Usage.SetUsed rewrites its lists) copied a level deeper, and each `t` moved on by the time
-- since the build, so a copy is dated as a fresh build would be. A sample note, a usage edit or a
-- delete then changes the copy alone. The bulky parts (the plan's casts, the log, the slices) are
-- shared, read-only, between the copies.
local built, builtAt

local function copyRecord(r, shift)
    local out = {}
    for k, v in pairs(r) do out[k] = v end
    if type(r.usage) == "table" then
        local u = {}
        for k, v in pairs(r.usage) do u[k] = v end
        for _, key in ipairs({ "used", "candidates" }) do
            if type(u[key]) == "table" then
                local list = {}
                for i, e in ipairs(u[key]) do list[i] = e end
                u[key] = list
            end
        end
        out.usage = u
    end
    if type(out.t) == "number" then out.t = out.t + shift end
    return out
end

--- The sample history for the Results window: a copy of the session's build (above).
--- @return table dataset  { fights, slices }
function MockFights.Dataset()
    local now = time()
    if not built then built, builtAt = MockFights.Build(), now end
    local shift = now - builtAt
    local data = { fights = {}, slices = {} }
    for i, r in ipairs(built.fights) do data.fights[i] = copyRecord(r, shift) end
    for id, sl in pairs(built.slices) do data.slices[id] = sl end
    return data
end

--- Drop the session's build: the next Dataset builds again.
function MockFights.Forget()
    built, builtAt = nil, nil
end

do
    local bus = NS.NewBusTarget and NS.NewBusTarget()
    if bus then bus:RegisterMessage(NS.MSG.SETTINGS_CHANGED, function() MockFights.Forget() end) end
end

-- ── the HUD's sample fight ──────────────────────────────────────────────────────────────────────

--- A sample fight as modules/Fight.lua's would read to the HUD: flagged `sample`, carrying its plan
--- (the HUD reads its live figures and casts from it, never the meter) and the snapshot and
--- encounter its identity resolves from. The caller stamps startT and firstHitT.
--- @param o table  { id, board, who, plan }
--- @return table fight
function MockFights.Fight(o)
    local b = MockFights.Board(o.board) or MockFights.Board("vorasius")
    -- The pet out with its name: the HUD's live pet rows show it (LiveAt).
    if o.plan and type(o.who) == "table" then o.plan.petName = o.who.petName end
    return { id = o.id, sample = true, plan = o.plan, sessions = {},
             snapshot = { who = o.who, target = b.target, where = b.where }, encounter = b.encounter }
end

--- A sample fight against `data` (the sample history) on board `o.board`: its DPS set `o.factor`
--- against the main hunter's best there (a board with none fights at the main hunter's best DPS of
--- the history's first row).
--- @param o table  { id, board, length, factor?, cut?, lateMajor? (Plan's), noTree? (Character's),
---   merged? (LiveAt's) }
--- @param data table  MockFights.Dataset's
--- @return table sample  { fight, plan, who, ident, best|nil, dps }
function MockFights.Sample(o, data)
    local who = MockFights.Character("me", o.noTree)
    local ident = MockFights.Identity(o.board) or MockFights.Identity("vorasius")
    local probe = { who = who, boardKey = NS.Identity.BoardKey(ident), identity = ident, status = "final" }
    local key = NS.Bests.Key(probe)
    local best = key and NS.Bests.Compute(data and data.fights or {})[key] or nil
    local dps = HISTORY[1][5] * CLIENT.scale
    if best and o.factor then dps = best.dps * o.factor end
    local plan = MockFights.Plan({ id = o.id, length = o.length, damage = dps * o.length, cut = o.cut,
                                   lateMajor = o.lateMajor })
    plan.merged = o.merged == true or nil
    local fight = MockFights.Fight({ id = o.id, board = o.board, who = who, plan = plan })
    return { fight = fight, plan = plan, who = who, ident = ident, best = best, dps = dps, board = o.board }
end
