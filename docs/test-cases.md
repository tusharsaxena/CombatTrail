# Test Cases

The full inventory of every headless test case in this repo, grouped by the suite file it
lives in. The `## Totals` table below counts the cases that run: its **Total** is the
authoritative pass count, and the README test badge and any count quoted in the docs must equal
it. A declared skip is listed by name in its group and counted on the `Skipped` row, never in
Total.

**Generated — do not hand-edit.** Regenerate with `lua tests/run.lua --list > docs/test-cases.md`.

### test_load.lua (26)

- load: NS is the AceAddon object named CombatTrail
- load: the identity constants
- load: NS.db.profile exists after OnInitialize, with the defaults' sub-tables
- load: the core seams are published
- load: NS.Compat.ClientKey() follows the kit profile
- load: NS.Compat.ClientKey() is retail on a retail mock and forever on a forever mock
- load: NS.Compat.ForClient keeps a declared feature on its clients only
- load: NS.Print tags its line with the chat prefix
- load: the library-absent load still loads and initializes
- load: the settings stamp is 14 and the fight record's format is 6
- load: a schema 1 store loads empty at the current version, keeping the account's other state
- load: a store already at version 2 keeps its fights
- load: a fresh install runs step 2 harmlessly
- load: step 5 drops the Combat Log's retired keys in every profile, and keeps the rest
- load: step 6 drops the HUD's auto-grow and the log window's attached state in every profile
- load: step 7 carries each profile's lock to the lanes' own, so no lanes unlock by surprise
- load: step 8 drops the Combat Sequence's retired keys in every profile, and keeps the rest
- load: step 9 moves each profile's log to sequence, and its Results fold with it
- load: a profile at schema 5 runs steps 6 to 10 in order and ends with no log
- load: step 10 pins 390 wide on each stored profile that keeps no width, so only new profiles start at 260
- load: step 10 keeps a 260 the player chose under the old default, active or not (R4-REV)
- load: step 11 carries the Combat Sequence's Open when a fight starts to the DPS HUD's (LG22)
- load: step 12 drops the Combat Sequence's who colors (LG27)
- load: step 13 drops the retired Global font scale (LibKa0s#135, CT S-1)
- load: step 14 drops the retired Show title bar, so every window shows its bar (ruling D3, TB-CT)
- load: the debug console and perf panel titles read the plain name, without Ka0s

### test_loadorder.lua (5)

- load order: the runner loaded exactly the TOC's files, in the TOC's order
- load order: the locale and the namespace come first, the AceAddon promotion after the printer
- load order: the hearthstones and the defaults load before the ignore list, and the race before the recorder
- load order: every derived path exists on disk
- load order: no libs/ path leaked into the addon's own list

### test_locale.lua (7)

- locale: the literal reader decodes escapes, joins a concatenation and skips comments
- locale: every enUS key is defined once, in one file
- locale: the reader sees every key the loaded enUS table holds
- locale: every key the code reads has an enUS entry
- locale: every enUS key is read by the addon's files
- locale: every enUS value uses characters every shipped face draws
- locale: each topic file's TOC line says it is load-bearing

### test_vendor_sync.lua (3)

- libs/LibKa0s is the LibKa0s release CLAUDE.md says this addon bundles
- tests/_kit is the test kit that shipped with that release
- the automated-test runner is recorded executable (100755)

### test_settings.lua (19)

- settings: the pages register in the panel's order, General first and Profiles last
- settings: every page is a subcategory under its player-facing name
- settings: every page renders without printing
- settings: the General page's tabs are Master controls, Window, Skin (key Appearance) and Keybindings
- settings: Master controls carries no extras; the lanes' lock and the HUD's in-combat row are drawn on their own pages
- settings: general.enabled round-trips through /ct set and /ct get
- settings: general.locked round-trips through /ct set and /ct get
- settings: general.testMode round-trips through /ct set and /ct get
- settings: general.simMode round-trips through /ct set and /ct get
- settings: general.hudInCombat round-trips through /ct set and /ct get
- settings: general.minimap.shown round-trips through /ct set and /ct get
- settings: general.debug round-trips through /ct set and /ct get
- settings: the minimap row stores LibDBIcon's own hide key in the global store
- settings: general.enabled false stands the addon down, true stands it up
- settings: the session rows never reach the profile
- settings: a stored write announces SETTINGS_CHANGED with its path
- settings: the schema validates against the defaults
- settings: Reset all settings puts every general row back
- settings: library absent, the pages register nothing and the switch still writes

### test_flow_report.lua (1)

- flow report: every tab of every settings page renders with no options-ui-§7 report

### test_confirm_combat.lua (4)

- confirm combat: in combat each press opens no popup, and the library's notice prints once
- confirm combat: an accept that arrives in combat writes nothing
- confirm combat: out of combat each accept runs as before
- confirm combat: a /ct resetall popup accepted in combat still resets

### test_disabled.lua (18)

- disabled 1: enabled, the addon registers something and shows something
- disabled 2+3: disabling through the write seam leaves NO registration behind
- disabled 2+3: /ct disable takes the same route and leaves nothing registered
- disabled 4: no timer, ticker or OnUpdate is left armed, and none re-arms
- disabled 5: every window and lane that was shown is hidden, refused at the source
- disabled 6: every event fired anyway writes nothing, prints nothing, shows nothing
- disabled 7: every verb answers while disabled; a feature verb answers exactly one refusal line
- disabled 8: launcher clicks and the key bindings write nothing and show nothing
- disabled 9: re-enabling restores the set FROM CURRENT STATE, not a snapshot
- disabled 10: releasing ONE hold does not resurrect an addon the other holds down
- disabled: the skin notice's combat retry is canceled by the stand-down and writes nothing
- disabled: after a stand-up the skin notice's combat retry can arm again
- disabled: the skin notice's combat retry claims the notice once combat ends
- disabled: the skin notice's retry is the library's SkinNoticeArm on an AceTimer
- disabled: a next-frame settle armed before the stand-down is canceled and never runs
- disabled: a next-frame settle runs once, a frame later, while standing up
- disabled: no authored file arms a bare C_Timer.After but the panel's drag throttle
- disabled: no authored frame carries a non-unit event registration

### test_surface_parity.lua (21)

- parity: the degraded load is the library-absent load, and it initializes and answers /ct
- parity: the DebugLog stub carries every member this addon calls
- parity: the Perf stub carries every member this addon reads
- parity: the Pool stub carries every member this addon calls
- parity: the Launcher stub carries every member this addon calls
- parity: the Lifecycle stub carries the live latch's surface
- parity: the Slash stub carries every member this addon calls
- parity: the Bus stub carries the record's surface
- parity: the Sim stub carries the seam's surface
- parity: the Core seam carries every member this addon reads
- parity: the Widgets seam carries every member this addon calls
- parity: the Media and Env seams carry every member this addon calls
- parity: the Toast stub carries the live instance's surface
- parity: the Callout stub answers every member a live call-out has (Retail)
- parity: the Options stub carries every Helpers member this addon calls
- parity: the Skin stub carries the library's whole vocabulary and every member this addon calls
- parity: the Schema stub carries every member this addon calls
- parity: NS.Compat answers the same surface with and without the library
- parity: with no Charts major the Insights tab keeps its filters and says so
- parity: with no Stepper major the store's size is counted in the asker's frame
- parity: with no Tooltip major every placer attaches the tooltip above its element

### test_slash.lua (24)

- slash: help lists every verb spec §8 names
- slash: help lists every COMMANDS verb this client has, in order
- slash: an unknown verb says so and prints the help
- slash: bare /ct opens the settings panel
- slash: /ct and /combattrail are both registered on the one dispatcher
- slash: disable and enable write general.enabled through the seam
- slash: a feature verb refuses with the one line while disabled; settings verbs still answer
- slash: disabled, each feature verb answers one refusal line; lane, ignore and dummy still act
- slash: under the perf hold alone a feature verb answers the capture line
- slash: lock and unlock write general.locked
- slash: lock and unlock leave the lanes alone; lanes lock|unlock|toggle move them alone
- slash: the help says lock is the HUD's and the windows' and lanes is the lanes'
- slash: /ct sequence and /ct log reach the one handler, for every sub-verb
- slash: help lists sequence, naming /ct log in its line, and no log row of its own
- slash: with the Combat Sequence off, the verb says so
- slash: test turns test mode on and off
- slash: `debug on`/`off` flip the session flag; bare `debug` toggles only the window
- slash: `resetall` asks first, through the one popup
- slash: a verb whose feature is not built yet says so in one line
- slash: the stub's live-verb set is the library's LIVE_VERBS
- slash: the stub's refusal format is byte-equal to the live library's
- slash: library absent, /ct still answers, and enable/disable still land
- launcher: the menu carries Enabled, Locked, Test mode, Sim mode and Show window
- launcher: the menu's toggles are the slash verbs' handlers

### test_lane_casts.lua (33)

- lane casts: both lanes carry spec §4's defaults
- lane casts: delve and arena exist only on Retail (clients-§4)
- lane casts: the client's seed list is picked once (forever profile uses Forever seed list)
- lane casts: player cast pushes to player lane
- lane casts: pet cast pushes to pet lane
- lane casts: same castGUID twice pushes once
- lane casts: the dedupe memory stays bounded
- lane casts: ignored spellID (6603) does not push
- lane casts: an unignored seed (stored false) pushes again
- lane casts: per-lane ignore list is independent
- lane casts: secret spellID still pushes with texture, no raise
- lane casts: a texture lookup that raises still pushes, with no texture
- lane casts: secret castGUID skips dedupe
- lane casts: interrupted cast that had a start pushes with interrupted=true
- lane casts: a failed cast that had a start pushes with interrupted=true
- lane casts: instant cast failure does not push
- lane casts: a cast that started and succeeded pushes once, not interrupted
- lane casts: a failed press during another cast does not mark the cast in flight
- lane casts: the interrupt mark can be turned off per lane
- lane casts: a secret castGUID's interrupt pushes when a cast was in flight
- lane casts: pet lane with no pet: PetName() is nil and label falls back
- lane casts: a secret pet name reads as no name
- lane casts: both lanes on registers the cast events for player and pet only
- lane casts: a lane turned off drops its unit, both off registers nothing
- lane casts: general.enabled off drops every registration, on rebuilds them
- lane casts: a disabled login registers nothing
- lane casts: a listener hears every cast the lanes' rules keep, whatever each lane shows
- lane casts: the log names each registration rebuild and the stand-down
- lane casts: an event the client refuses is logged once
- lane casts: a cast a guard keeps off a lane is logged once per guard
- lane casts: a secret START then a secret FAILED pushes nothing
- lane casts: a secret START, SUCCEEDED, then INTERRUPTED pushes the cast once, clean
- lane casts: a listener that raises costs neither the lane its push nor the next listener

### test_lane_layout.lua (13)

- lane layout: left puts the newest icon at the right edge (age 0 -> x 452)
- lane layout: left scrolls 40 px a second (age 6 -> x 212)
- lane layout: right puts the newest at the left edge and scrolls right (age 6 -> x 240)
- lane layout: up and down mirror left and right on y (TOPLEFT offsets, down is negative)
- lane layout: an unknown direction reads as left
- lane layout: an icon is expired once it has scrolled the whole lane
- lane layout: a cast close behind the newer one is pushed one icon plus spacing away
- lane layout: alpha is 1 before the fade and 0.5 halfway through it (fade 0.2)
- lane layout: fade 0 keeps every icon opaque until it leaves
- lane layout: TickOffsets with a 1.5 s GCD gives 8 offsets in 60 px steps
- lane layout: TickOffsets with a 1 s step gives 12, and nothing for a step of 0 or nil
- lane layout: TickStep reads the spacing setting and the haste
- lane layout: LaneSize is length by icon, plus the padding, turned for up and down

### test_lane_render.lua (43)

- lane render: a push shows one icon with the cast's texture
- lane render: the pool reuses frames after expiry
- lane render: OnUpdate is armed while icons show and nil once the lane is empty
- lane render: OnUpdate moves the icon and fades it
- lane render: Clear empties the lane and disarms OnUpdate
- lane render: the icons a lane holds stay bounded however fast casts arrive
- lane render: a cast LaneCasts hears reaches the lane over the bus
- lane render: a lane switched off hides and takes no push
- lane render: stand-down clears and hides every lane; stand-up shows them again
- lane render: Apply restyles the border color on live icons
- lane render: icon size and zoom follow Apply
- lane render: an interrupted item shows the ✕ mark, a clean one does not
- lane render: a long base cooldown glows, cached per spellID
- lane render: a secret base cooldown is never compared or cached, and nothing raises
- lane render: glowMinCD sets the bar and glowLongCD off never glows
- lane render: a secret texture goes to SetTexture untouched, and nothing raises
- lane render: the tooltip is wired only while `tooltip` is on
- lane render: stack folds a repeat of the newest cast into one icon with a count
- lane render: showName writes the spell's name under the icon
- lane render: ticks follow the spacing setting and switch off
- lane render: haste-adjusted ticks read UnitSpellHaste out of combat
- lane render: the size follows width, icon size, padding and direction
- lane render: the label reads You, and the pet's name or a dimmed Pet
- lane render: background and now line follow their switches
- lane render: Now line width defaults to 2 px and widens the line whichever way the lane runs
- lane render: Glow thickness defaults to 2 px and moves a live icon's ring out by what it is set to
- lane render: icon levels stay within laneLevel+1..laneLevel+8 after 500 pushes
- lane render: the newest icon has the highest level in the band
- lane render: lane uses its configured strata (default LOW) and Apply moves live icons with it
- lane render: no absolute SetFrameLevel call (every level is the lane's plus a LAYERS offset)
- lane render: the skin draws each color while its companion is on, the swatch once it is off
- lane render: a class color comes before the skin's
- lane render: the label's From skin flags resolve through the skin's outline
- lane render: the label draws the skin's label color while its companion is on
- lane render: a skin switch repaints a live lane
- lane render: the background draws the skin's bar texture while its companion is on (SD-SK-CT.5)
- lane render: the tick and now line colors follow the skin while their companions are on (SD-SK-CT.6)
- lane render: an icon's count and name are HUD text: the skin's outline and text color (SD-SK-CT.7)
- lane render: a skin's border styles draw the edges while their companions are on
- lane render: a skin switch repaints the interrupt mark on a live icon
- lane render: haste ticks keep the last plain haste in combat and never read it there
- lane render: the spell names under the icons use the label's face, the skin's while it is on
- lane render: Count answers a lane's live icons without building it

### test_icon_crop.lua (8)

- icon crop: the addon's crop is the library's ICON_CROP, 0.08
- icon crop: Style.CropIcon crops 0.08 a side, and a class piece inside its own cell
- icon crop: the degraded load crops the same 0.08 by hand, and draws the same markup
- icon crop: a consumable's inline icon is exact 8..92 of 100, through the library
- icon crop: a lane's stored zoom under 0.08 draws at 0.08 and is never rewritten
- icon crop: a lane's zoom over 0.08 stands
- icon crop: the Icon zoom slider starts at 8%
- icon crop: no file of the addon crops game icon art by hand

### test_lane_anchor.lua (34)

- lane anchor: free mode uses saved point
- lane anchor: dock pet under player follows player
- lane anchor: a side-by-side dock puts the gap on the x axis
- lane anchor: a docked lane follows a host docked later in the build order
- lane anchor: dock cycle (player→pet while pet→player) is refused and prints once
- lane anchor: a dock to itself or to a lane switched off falls back to free
- lane anchor: a lane at its fallback place sits on screen, x and y from the CENTER
- lane anchor: leaving dock mode for free moves a TOP under BOTTOM point to CENTER
- lane anchor: dragging a lane at its fallback place keeps its dock point
- lane anchor: the unit frame list names each supported addon, Blizzard's last
- lane anchor: unit-frame mode picks the first existing frame in order
- lane anchor: a frame named by the player wins over the list
- lane anchor: a forbidden frame is skipped
- lane anchor: missing frame falls back to free and prints one diagnostic
- lane anchor: a unit frame missing at login is looked for again on entering the world
- lane anchor: switching to unit-frame mode makes the strata Match host
- lane anchor: leaving free mode moves a CENTER-to-CENTER point to TOP under BOTTOM
- lane anchor: strata follows host when strata="HOST"
- lane anchor: explicit strata (e.g. LOW) overrides the host in unit-frame mode
- lane anchor: level offset adds to the relative base
- lane anchor: a secret host strata or level is never used
- lane anchor: Edit Mode shows each lane's overlay and closing it hides them
- lane anchor: the overlay's label takes the skin's Font outline (SD-SK-CT.8)
- lane anchor: the lanes' own lock keeps Edit Mode from showing the overlay, the HUD's does not
- lane anchor: /ct lanes unlock shows the overlay and /ct lanes lock hides it
- lane anchor: an unlocked lane shows even when its visibility says never
- lane anchor: the overlay is chrome over the icon band, mouse-live at MEDIUM or above
- lane anchor: dragging a free lane saves its place
- lane anchor: Edit Mode closing under a drag still saves the place
- lane anchor: a docked lane is not dragged on its own
- lane anchor: ResetPosition puts both lanes back where they started
- lane anchor: stand-down drops the Edit Mode callbacks and hides the overlay
- lane anchor: a place saved with no schema row builds the table it writes into
- lane anchor: a delve reads as none on WoW Forever, whatever the client says (clients-§4)

### test_lane_visibility.lua (30)

- lane visibility: show always shows in and out of combat
- lane visibility: show never hides everywhere
- lane visibility: show combat shows only in combat
- lane visibility: show combatOrTarget shows in combat or with a target
- lane visibility: an unknown show mode reads as always
- lane visibility: hideAfter keeps a combat lane up for N seconds after combat
- lane visibility: each where key maps its instance type
- lane visibility: a scenario outside a delve counts as the open world
- lane visibility: a delve is its own where key on Retail
- lane visibility: forever: delve/arena keys absent from the defaults the Lanes page reads
- lane visibility: mounted, vehicle, pet battle and resting each hide while their rule is on
- lane visibility: the hide rules' defaults (mounted, vehicle and pet battle on; resting off)
- lane visibility: Alpha follows alphaCombat and alphaOOC
- lane visibility: Context reads the client
- lane visibility: a lane set to never hides, and back to always shows
- lane visibility: a combat lane shows on PLAYER_REGEN_DISABLED and hides hideAfter seconds after
- lane visibility: combatOrTarget follows PLAYER_TARGET_CHANGED
- lane visibility: mounting hides the lane through PLAYER_MOUNT_DISPLAY_CHANGED
- lane visibility: a vehicle hides the lane through UNIT_ENTERED_VEHICLE
- lane visibility: a pet battle hides the lane until it closes
- lane visibility: resting hides the lane once hideResting is on
- lane visibility: a where key switched off hides the lane on ZONE_CHANGED_NEW_AREA
- lane visibility: the lane's alpha follows combat
- lane visibility: a cast on a hidden lane is dropped
- lane visibility: hiding a lane clears its icons and its OnUpdate
- lane visibility: the first cast of a pull shows a combat lane before PLAYER_REGEN_DISABLED
- lane visibility: UNIT_PET refreshes the pet lane's label
- lane visibility: events are registered only while some lane uses their rule
- lane visibility: a lane set to never or switched off needs no event
- lane visibility: stand-down drops every registration and the hide-after timer

### test_lanes_page.lua (29)

- lanes page: all seven tabs exist, General first and Ignored spells last
- lanes page: every lane setting has a row for each lane
- lanes page: switching dropdown rebinds every control to lanes.pet.*
- lanes page: the General tab draws Both lanes first, then Lane, then the acts, and one lock
- lanes page: a pick keeps the open tab
- lanes page: copy from player copies everything but anchor and label
- lanes page: reset lane restores defaults for that lane only
- lanes page: forever profile: no delve or arena rows on the Visibility tab
- lanes page: vehicle and pet battle hides are Retail-only rows
- lanes page: Size and position has Frame strata (BACKGROUND to HIGH, + Match host in unit-frame mode) and Frame level 0-50
- lanes page: the dock gap and the frame name show only in the modes that use them
- lanes page: ignore tab add by ID, by name, remove, reset to seed
- lanes page: slash: /ct lane pet off disables the pet lane
- lanes page: slash: /ct ignore add 2649 pet
- lanes page: the lane and ignore verbs answer while the addon is disabled
- lanes page: the page's Defaults resets both lanes and their ignore lists
- lanes page: preview fills the picked lane with sample casts
- lanes page: a Use class color companion draws the player's class color
- lanes page: the words follow options-ui-§16/§21 and frame-layering-§1
- lanes page: Now line width and Glow thickness run 1 to 6 and gray out with their switch
- lanes page: Label text and Frame by name are text boxes, and Enter saves what was typed
- settings pages: every drawn text row names its choices or its control (options-ui-§36)
- lanes page: every pixel row says (px) (options-ui-§21 Units)
- lanes page: the three texture pickers offer Flat, so the flat default stays pickable
- lanes page: the Frame level tooltip says lanes at one level mix their icons (frame-layering-§3)
- lanes link: off by default; on, the Pet lane reads the Player lane's look but keeps its own place
- lanes link: a linked Pet lane follows the Player lane's Visibility
- lanes link: the Pet lane's tabs show only the rows it keeps while linked, with a note
- lanes link: Copy settings from Player lane gives the Pet lane its own copy and unlinks it

### test_probe.lua (35)

- probe: report runs with no C_DamageMeter
- probe: the enemy view lists each enemy's every field (issue #6's feasibility)
- probe: the spell color curve section says when the client has no curve API
- probe: the spell color curve maps a plain pet ID and a plain other ID to their colors
- probe: each sample runs the formatter trial and the color curve on what the HUD draws
- probe: report lists the 8 functions with mock meter
- probe: a function the client lacks is named
- probe: a meter call that raises is reported, never raised
- probe: secret values reported as <secret>, never tostring'd
- probe: the report is written to the debug console in one chat line
- probe never registers COMBAT_LOG_EVENT_UNFILTERED
- probe: in-combat samples recorded via kit combat toggle
- probe: a second /ct probe after the fight reports without arming again
- probe: start in combat takes the +5 s sample now
- probe: start resets the counts and samples; stop disarms
- probe: an unknown word answers the usage line
- probe: cast secrecy counts, in and out of combat, player and pet
- probe: pet is separate source: yes
- probe: pet is separate source: no while the pet's own source is empty
- probe: pet is separate source: no while the player's source holds the pet's spells
- probe: pet is separate source: unknown with no pet, or while the values are secret
- probe: each sample with a pet out counts the pet's rows in the player's source and their secrecy
- probe: no pet out: the samples carry no pet-rows line
- probe: pace pet-fill anchor check builds hidden bars and reports ok
- probe: pace pet-fill anchor reports a SetPoint that raised
- probe: stand-down drops its registrations; stand-up brings them back while armed
- probe: nothing is registered until the probe is armed
- probe: Disarm and a fresh Arm cancel the samples still pending
- probe: a plain /ct probe in combat schedules the +5 s sample, one per combat
- probe: a function the client lacks reads missing, not raised
- probe: the pet verdict says it cannot see double counting
- probe: forever: the report dumps every talent API's answer and the tree it picks
- probe: forever: missing or secret talent answers never raise
- probe: forever: a talent read that raises prints one line and the rest of the report
- probe: retail: no talent-tree section (clients-§4)

### test_meter.lua (50)

- meter: the stat and session constants come from the client enum
- meter: without the enum, the documented values stand and the enemy view is unread
- meter: PET_SEPARATE is the spec §12 seam, true out of the box
- meter: IsAvailable passes Blizzard's reason through, and answers on a client without the API
- meter: SessionIDs and HasSession track the client's list by plain ID, in combat too
- meter: SessionAfter answers the first session that appeared at or after t
- meter: SessionIDs says whether the read succeeded, so a raise is not a reset
- meter: SessionsAfter answers every session since t, oldest first, from a list already read
- meter: SessionAfter reads IDs mid-combat and forgets a session the client dropped
- meter: a stand-down forgets the baseline; the stand-up primes it again
- meter: ResolvePet answers the pet's GUID, nil with no pet, and remembers the last plain one
- meter: ReadLive returns opaque player and pet tables
- meter: ReadLive with no pet GUID returns pet=nil
- meter: ReadLive with a pet the meter has no source for returns pet=nil (Retail)
- meter: ReadLive reads the Current session, or one session by ID
- meter: ReadLive answers no sources with no session, and nil with no API or a raising client
- meter: the player's live DPS rungs: the source, the local row, the Dps type, else nil
- meter: the rung that served is logged once per fight, under the Meter tag
- meter: ReadFinal merges player+pet totals and marks isPet
- meter: ReadFinal with no pet is the player alone
- meter: ReadFinal reads the pet that fought after it was dismissed
- meter: an opaque pet GUID reaches the client untouched and is never remembered
- meter: ReadFinal returns nil while values are secret
- meter: ReadFinal of a missing session, a raising client or no API answers nil and a reason
- meter: ReadFinal with no damage of the player's is a zero result, not an error
- meter: amountPerSecond nil → dps computed as total/duration in ReadFinal
- meter: an empty pet source falls back to tagging the pet's spells in the player's
- meter: a folded source's rows the meter names a creature on are the pet's, Auto Attack too
- meter: the pet with no cast set yet still splits by creature name
- meter: ReadLive flags a row the meter plainly names a creature on; a secret name says nothing
- meter: a creature name still secret after combat seals the record read
- meter: forever: plain live rows split the pet's figure out of the player's
- meter: forever: a secret live read leaves the merged figure and marks the Pet row's dash
- meter: forever: a plain total with no rate splits the damage and leaves both rates nil
- meter: forever: the cast set names a pet row live; Auto Attack stays the owner's by the set
- meter: forever: a pet out with no rows of its own yet reads a plain 0
- meter: no pet out and no pet rows: no Pet part and no dash, on either client
- meter: forever: the pet gone mid-fight keeps the split, the Pet figure and no dash
- meter: forever: the cast set still names the pet's rows once the pet is gone
- meter: forever: the slices' player series stays the player's part when the pet goes
- meter: forever: an unreadable row refuses the split: a dash, the merged figure
- meter: forever: an unreadable row list refuses the split rather than a confident Pet 0
- meter: retail: the folded rows are never split live (the pet's own source is the figure)
- meter: FOLDS_PET is this client's: WoW Forever folds, Retail does not
- meter: PET_SEPARATE=false path tags by cast set
- meter: ReadEnemies sorts by damage taken
- meter: ReadEnemies is empty with a reason while sealed, missing or without the enum
- meter: modules/Meter.lua is the only file that reads C_DamageMeter
- meter: Call reports a missing function and a raising one without throwing
- meter: ReadFinal keeps the player's part when only the pet's read raises

### test_format.lua (25)

- format: a plain fractional DPS abbreviates in Lua, never through the client formatter
- format: a secret goes to a formatter that passes both checks
- format: a formatter that renders a fraction raw fails the check, and the next constructor answers
- format: a client formatter that is a userdata, not a table, is still used (WoW Forever, 2026-11-11)
- format: a rule formatter refusing the ladder serves whole numbers, never a raw fraction
- format: a secret with no trusted formatter goes to AbbreviateNumbers
- format: a secret with no client formatter at all is handed back untouched
- format: a secret the client formatter answers with a secret string goes to SetText untouched
- format: Secrets.IsPresent answers a secret and a plain value without comparing either
- format: the debug log names the path that served a number, once per change
- format: a refused or failing constructor is skipped
- format: a formatter that passes its checks but raises on a secret says so, once (WoW Forever, 2026-11-11)
- format: the probe's trial runs every path on a value and describes each answer
- format: the trial on a secret never shows its text
- format: a client formatter that raises on a secret is dropped after the first
- format: a secret rate is written whole by FloorToNearestString, never with its decimal tail
- format: a total and a rate drawn in turn log each path once, not a line per redraw
- format: a plain rate abbreviates in Lua; with no helper a secret rate takes Number's chain
- format: a secret goes to AbbreviateNumbers with the ladder's config once it passes the checks
- format: a secret rate takes the ladder's config before FloorToNearestString
- format: a config that draws a fraction raw is never used; the rate takes the client's next path
- format: the probe's trial runs AbbreviateNumbers with the ladder's config
- format: Clock, Length, Pct and SignedPct take plain numbers
- format: RaceClock splits a race into the elapsed and the time left at the same tenth
- format: Seconds signs an offset, and RaceTime reads a race part's length, tail or early end

### test_fight.lua (36)

- fight: the states and the timing constants are the plan's
- fight: normal combat → started, ticks, ended final
- fight: the tick runs at 4 Hz in combat only
- fight: a session that appears after combat entry binds on its first update
- fight: an older session is never bound, and a fight with no session ends lost
- fight: secret update arguments bind through the session list, never compared
- fight: a DPS-type update is not damage and starts no clock
- fight: FD within grace keeps one fight
- fight: FD beyond grace ends the first fight
- fight: re-entry past the grace while updates still land parks the first fight until the settle
- fight: a new session within grace without an encounter is a new fight
- fight: encounter split sessions merge after combat
- fight: an encounter that starts mid-combat with a meter split is its own fight
- fight: an encounter that starts mid-combat without a split names the whole fight
- fight: a wipe and a new pull of the same boss are two fights
- fight: an encounter that ends while idle (the player died out of it) names no later fight
- fight: meter reset mid-fight → lost
- fight: the bound session disappearing → lost; a failed list read is no evidence
- fight: a session gone by the settle read ends lost
- fight: settle waits for quiet
- fight: a still-sealed read retries, then reads
- fight: a read sealed past the retries ends lost
- fight: idle registers only the idle events
- fight: COMBAT_LOG_EVENT_UNFILTERED is never registered
- fight: an event the client rejects costs only itself, and is never unregistered
- fight: disabled addon registers nothing
- fight: a stand-down mid-fight drops the fight, its timers and every registration
- fight: an encounter that starts in combat while idle starts a fight
- fight: COMBAT_ENTERED is sent on the regen edge from idle, on the grace carry-on and on park+begin
- fight: COMBAT_ENTERED is not sent on a meter split, ENCOUNTER_START in combat, or while stood down
- fight: FIGHT_FIRST_HIT is sent once, on the first damage update of a bound session
- fight: Hurry reads a settling fight at once; idle or another fight's id does nothing
- fight: Hurry in combat settles at the combat end with no wait
- fight: Adopt rebuilds a resumed race's fight in combat, with no FIGHT_STARTED; refused while busy
- fight: Adopt out of combat reads the fight on the next timer, without the settle's wait
- fight: ShareSessions lets an unbound fight bind a listed session, marked shared; none by default

### test_identity.lua (48)

- identity: boss fight key e:3176:15
- identity: M+ trash key carries :k12
- identity: a dungeon without a keystone is dungeon content with no qualifier
- identity: delve key carries :d8 (retail)
- identity: a scenario that is no delve is scenario content
- identity: bg key carries bracket
- identity: an arena is arena content on retail, keyed by bracket
- identity: open world key has no qualifier
- identity: a named target with no NPC ID falls back to the name-only key
- identity: the snapshot reads the target's level
- identity: the key is t:<npcID>:<level>:<name>:<difficulty>
- identity: one NPC at two levels is two boards; the same NPC and level share one
- identity: a skull level keys as -1
- identity: the level is taken only when the primary is the snapshot's target
- identity: a boss fight's key ignores the level and the NPC ID, which stay for display
- identity: a world boss keeps its creature key, level aside
- identity: a sealed level or GUID leaves the fields nil and never raises
- identity: where carries the zone and subzone; sealed or raising ones are absent
- identity: the dummy seed is picked once, per client; Forever's is empty by decision
- identity: dummy creature -> content dummy
- identity: a dummy found only by the snapshot's target is still a dummy
- identity: no enemies and no snapshot -> Unknown target, key nil
- identity: an encounter with no readable enemy is named by the encounter and keeps its board
- identity: a battleground fight with no readable target has no board
- identity: a world boss target snapshot makes a boss
- identity: the snapshot reads who and target
- identity: a player target's GUID is no creature
- identity: a secret target in combat leaves its fields absent, never raises
- identity: the fight's snapshot is taken at combat entry
- identity: forever: delve/mplus fields never set
- identity: the content keys follow the client
- identity: two-word Forever names handled
- identity: forever: trees 31/20/0 make the first tree the spec (talent tabs)
- identity: forever: the C_Traits groups stand in when there are no talent tabs
- identity: forever: a tie goes to the first tree
- identity: forever: 0/0/0 or no talent API gives no spec and never raises (Review focus 5)
- identity: forever: the second talent-tab shape (id, name, desc, icon, points) reads too
- identity: forever: sealed points give no trees; the last plain read stands in
- identity: forever: a sealed config ID keeps the last plain read and never raises
- identity: forever: a sealed config info keeps the last plain read and never raises
- identity: forever: a sealed tree list keeps the last plain read and never raises
- identity: forever: a sealed tree ID keeps the last plain read and never raises
- identity: forever: a sealed group list keeps the last plain read and never raises
- identity: forever: a sealed currency row keeps the last plain read and never raises
- identity: forever: Prime reads the trees out of combat, so the session's first sealed read has one
- identity: the stand-up primes the trees (core/CombatTrail.lua RegisterGameEvents)
- identity: retail: the talent trees are absent and the spec is the client's
- identity: WhoLine draws the name alone when there is no spec name yet (CT-REV)

### test_dummies.lua (30)

- dummies: the seed is picked once per client; Forever's is empty by decision
- dummies: Lookup answers the seed by creature ID, with its name and category
- dummies: Lookup answers a copy, so a caller cannot edit the seed
- dummies: five categories in order, each with an enUS label, and Other for no dummy
- dummies: Parse reads entries and hides, ascending, the last of an ID winning
- dummies: Normalize drops a custom entry for a built-in and a hide of a non-built-in
- dummies: the row refuses what does not parse and stores what it normalizes
- dummies: Add marks a creature, Lookup answers it, Remove takes it off
- dummies: a custom dummy added with no category is single target
- dummies: a built-in is switched off and back on, never recategorized
- dummies: Defaults clears the list; a profile switch reads the other profile's
- dummies: a typed category word is a key or its label; auto and nonsense are none
- dummies: a custom dummy makes a fight's content "dummy" on WoW Forever too
- dummies: a built-in switched off is open-world content again
- dummies: test mode's sample dummy keeps its seed name when the player switches it off
- dummies: Read and Capture keep what the game says, by map, and count the captures
- dummies: a sealed field is left out of the read, and a player is no creature
- dummies: Resolve takes an ID or a captured or seeded name
- dummies: a captured custom dummy answers its captured name
- dummies: the Training dummies section is on both clients
- dummies: the row's default empties the list
- dummies: the tab draws Add your target, the list, a box per built-in and Reset list
- dummies: Add your target counts the target as single target, and says so with none
- dummies: Add your target says what the verb says: no creature, and nothing new
- dummy verb: add marks the target, captures it and says what it saved
- dummy verb: add refuses a word that is no category, no target, and a player
- dummy verb: on a built-in, add says so and captures; remove switches it off, add brings it back
- dummy verb: remove takes a typed creature ID or name; show lists yours and the switched-off
- dummy verb: capture saves without marking; an unknown word prints the usage
- dummy verb: answers while the addon is disabled, on both clients

### test_cast_codec.lua (7)

- cast codec: the format is delta deciseconds and the spell ID in base 36, flags after a colon
- cast codec: codec round-trips 0.1 s times and flags
- cast codec: an out-of-order list still round-trips (a negative delta)
- cast codec: Decode skips what does not parse and answers an empty list for nothing
- cast codec: 250 casts packs under 2.5 KB
- codec: the spell list round-trips with the pet flag and a raid-sized total
- codec: the spell list skips a row without an ID or a total, and a token that does not parse

### test_casts.lua (17)

- casts: a fight's casts come from the lanes' capture, timed from its combat entry
- casts: pet casts tagged unit=pet, and the pet's spells make PetSpellSet
- casts: secret spellID cast is dropped from the record, not stored as nil-key
- casts: an interrupted cast is kept with interrupted=true; an instant that fails is not
- casts: the auto-repeat swings and shots are never kept
- casts: the record hears a lane that is off and a spell a lane ignores
- casts: no second UNIT_SPELLCAST_* registration; lanes off still hear both units for the record
- casts: a pre-pull cast within PREPULL is kept at a negative time; an older one is not
- casts: the next fight's pre-pull never reaches into the fight before it
- casts: a fight parked at a late re-entry ends at its combat end
- casts: a lost fight's capture is dropped
- casts: Live reads the fight in progress without ending it; Finish answers once
- casts: Finish answers each spell's base cooldown, known ones only, asked once per spell
- casts: a secret base cooldown is not cached, so the spell's cooldown arrives once readable
- casts: while idle the buffer holds only the pre-pull's worth
- casts: a stand-down drops every capture and the buffer
- casts: IsLong is 29 s or more; Group orders long cooldowns first, then by count

### test_combat_log.lua (40)

- combat log: a fight's casts, auras and death are saved with its record: no hit, heal or boundary line
- combat log: a pre-pull cast is kept at a negative time; an auto attack reaches the ring, never the log
- combat log: the target's lines are only the player's debuffs, and a target change logs nothing
- combat log: the target walk reads HARMFUL alone; the player's both
- combat log: an aura on at the start is known when it falls off
- combat log: debuffs on you and your debuffs on your target are gained and lost
- combat log: a UNIT_AURA with no update info diffs the unit into gains and losses
- combat log: a full update diffs too, on the player and on the same target
- combat log: the diff's order is fixed: gains in walk order, then losses by instance
- combat log: a refresh (updatedAuraInstanceIDs) is no line
- combat log: an incomplete walk writes no line and leaves no false loss or gain after it
- combat log: a sealed aura at the pull leaves the auras after it mapped (a fade logged, no false gain)
- combat log: a full update for a new target before PLAYER_TARGET_CHANGED is silent
- combat log: a target whose GUID cannot be read plain is never diffed
- combat log: a target change is silent, and a new target is no burst of gains
- combat log: a sealed aura and a sealed cast are no line; a sealed instance is never a key
- combat log: the aura tally counts what UNIT_AURA brought and why each aura drew no line
- combat log: the tally counts a sealed unit, tells a sealed full update, and a raise ends the walk
- combat log: a sealed full update's readable added and removed lists are lined; a plain one only diffs
- combat log: after an incomplete silent walk the next complete diff draws no gain, only losses
- combat log: a sealed full update's lists for a new target before the change draw no line
- combat log: one UNIT_AURA reads its update info's access once for the tally and the diff
- combat log: HIT, HEAL, START, END and a target BUFF are retired: no category, never saved or shown
- combat log: past `log.store.lines` only the newest are kept and the record counts the rest
- combat log: heavy unsaved traffic never costs the saved log its lines (each capture keeps its own)
- combat log: the default keeps C.LOG.MAX_PER_FIGHT lines, and a setting is held to its range
- combat log: a category not saved is no line and not counted as dropped
- combat log: saving off keeps no log on the record; the log off registers nothing
- combat log: the settings are frozen at the fight's start
- combat log: the storage keys have their shipped defaults
- combat log: its events are registered only while a fight is open: UNIT_AURA, PLAYER_DEAD, the target change
- combat log: a stand-down mid-fight drops every registration and line
- combat log: a client that refuses PLAYER_DEAD costs only it, and the diagnosis names it
- combat log: the combatLog perf bucket is reached by its events, the diff too
- combat log: the ring holds at most C.LOG.RING lines and reuses its slots
- combat log: a CT_SCHEMA 5 record reads with no log and still opens in the Results
- combat log: a fight's log goes with it when retention purges the fight
- combat log: a fight lost or skipped keeps no log waiting
- combat log: a target swap mid-fight keeps the earlier rows' target, live and saved
- combat log: a log at the cap stays under its stored-size ceiling

### test_usage.lua (11)

- usage: the snapshot reads the on-use slots, the bag consumables and the auras
- usage: an item's class is asked once per session, not on every snapshot
- usage: an unreadable bag stack makes the after counts unknown, never a false drop
- usage: a sealed aura ends the aura walk; a client without the APIs snapshots nothing
- usage: detection stacks casts, the bag drop and the start's auras, in that order
- usage: usage detects potion from cast + bag delta
- usage: of two items with one use spell, a cast is the one whose count dropped
- usage: the candidates are the on-use gear, then every bag consumable by item
- usage: each fight snapshots at its start, and ForFight detects with the counts after it
- usage: a parked fight's end counts are taken as the next fight starts
- usage: food is found by the Well Fed spell ID, or by the client's own name for it

### test_stats.lua (9)

- stats: on WoW Forever Read reads the classic panel's set and never asks the spec
- stats: on WoW Forever the view is the classic panel's two groups, an unread row left out
- stats: Read reads the primary stat, stamina, armor and every rating with its percent
- stats: crit is the highest of melee, ranged and each spell school's
- stats: a secret value is absent, never compared or kept
- stats: a client without the APIs, or one that raises, yields absent fields; nothing readable is nil
- stats: the fight's start read rides the fight; Fill completes it after combat from a fresh read
- stats: Groups lays out Primary, Secondary and Tertiary with each value's text
- stats: deltas against the compared fight, signed, the percent deciding a rated row

### test_loadouts.lua (22)

- loadouts: an item link trims to its item string, and back
- loadouts: Snapshot reads the gear as item strings without the shirt or the tabard, and the talents
- loadouts: a client without the APIs, or one that raises, or a secret, yields absent fields
- loadouts: the snapshot rides the fight from its start
- loadouts: the hash is djb2 as eight hex digits, and pure
- loadouts: loadout dedupes by hash
- loadouts: two loadouts with one hash are told apart; the same one finds its own key
- loadouts: Sweep drops the loadouts no stored fight refers to
- gear sets: one changed slot (an enchant) is a second set; the stored set is a plain copy
- gear sets: two sets with one hash are told apart by their canonical form
- gear sets: a burst of six PLAYER_EQUIPMENT_CHANGED in one frame interns one set
- gear sets: a login with unchanged gear makes no new set
- gear sets: recon runs on PLAYER_ENTERING_WORLD, on the equipment change and on UNIT_INVENTORY_CHANGED
- gear sets: a stand-down drops the events and the pending recon; the stand-up reconciles
- gear sets: the fight takes the set current at combat start, even with a swap pending or in combat
- gear sets: a recon in combat over sealed links is read again once combat ends
- gear sets: a recon the pull runs in combat over a sealed link is read again once combat ends
- gear sets: with no set known yet, the pull reconciles once
- gear sets: GearOf reads the record's set, else an inline gear (sample fights)
- gear sets: Sweep drops the orphaned sets, keeping the referenced and the current one
- gear sets: Sweep mid-fight keeps the live fight's set after a swap in combat
- gear sets: the stored size estimate counts the sets

### test_filters.lua (12)

- filters: the history defaults are the plan's
- filters: the minimum length defaults to 30 s on Retail and 15 s on WoW Forever
- filters: every content kind is saved by default, scenarios too
- filters: the content toggles are exactly this client's content kinds
- filters: retail: the mplus, delve and arena toggles are present and on
- forever: mplus/delve/arena filter keys absent
- filters: a fight under the minimum length is skipped as short
- filters: the minimum length follows the setting
- filters: bossesOnly drops non-encounter
- filters: content toggle drops world
- filters: scenarios are stored by default, a kind without a toggle is dropped
- filters: the short check comes before the content check

### test_bests.lua (21)

- bests: best per character×spec×boardKey
- bests: For with exclude answers the runner-up
- bests: unknown target never a best
- bests: a record with a board key but the unknown flag, or no character, never counts
- bests: one NPC at two levels is two boards; the same NPC and level share one
- bests: a tie goes to the earlier fight
- bests: BestCurve names the best fight's id for a board, a character and a spec
- bests: the boards follow a save and a delete
- bests: the character key carries the client, so boards never mix Retail and Forever
- bests: forever: the predominant tree splits the boards as a spec does (D5)
- bests: a race counts only on its race board, never the dummy's fight board
- bests: race boards split by character, spec, dummy kind and length
- bests: a race's kind is read from the dummy list now, else the stored kind
- bests: a dummy list change redraws the race boards
- bests: a profile change redraws the race boards (its own Training dummies list)
- bests: incomplete and lost races never count; the highest race DPS holds the board
- bests: an incomplete or flagged race never holds the clean board
- bests: Compute's second argument still skips a record; the clean view is its third
- bests: HoldingIDs names the holders of the all and the clean boards
- bests: Before is the best on the board fought before; Delta the verdict against it
- bests: Delta works for fights too, and defaults its list to the store

### test_retention.lua (25)

- retention: only the newest log.store.fights fights keep their log, bests included
- retention: fights are kept for 90 days where nothing was chosen, and a stored choice stays
- retention: purge removes >7 days except bests
- retention: a race holding a best survives the purge
- retention: keepBests off lets an old best go
- retention: days=0 keeps forever
- retention: purge of 600 fights keeps the bests and the newest 500 beside them
- retention: the cap counts only the fights holding no best
- retention: past the cap only the oldest fights holding no best go
- retention: with keepBests off the cap counts every fight
- retention: a cap of 0 keeps any number, bests or not
- retention: maxFights 0 is no cap
- retention: a purge sweeps the loadouts no fight holds any more
- retention: the purge repairs an order that lost step with the store
- retention: a record from a later version is left alone
- retention: the purge runs at login and on a daily timer
- retention: the daily run waits out combat and a fight in progress
- retention: the login and stand-up run waits out combat, then the retry purges
- retention: the stand-down cancels the daily timer, the stand-up arms it again
- retention: /ct purge purges now and says how many went
- retention: EstimateBytes sizes the store as SavedVariables writes it
- retention: the purge refuses while a sim session runs; the daily run waits for it
- retention: the size cache answers the uncached figure, and FIGHTS_CHANGED forgets the counts
- retention: StoreBytes counts a cold store in steps, never in the asker's frame
- retention: a stepped count waits out combat and stops at the stand-down

### test_record.lua (18)

- record: a real fight becomes a stored record with the spec §5 fields
- record: a 10 s fight is skipped as short
- record: a lost fight is skipped as lost
- record: a filtered fight is skipped as filtered
- record: a fight with no readable character is skipped as unknown
- record: a fight with no readable target is stored as Unknown target, with no board key
- record: an unreadable meter duration falls back to the fight's own clock
- record: the fight's casts are packed into the record
- record: the enemies are summed across a merged fight's sessions
- record: the stored fight keeps its targets, summed across sessions (issue #6)
- record: 5-min raid record < 6 KB
- record: All walks newest first; Delete and SetNote edit the store and say so
- record: two fights saved in the same second get distinct ids
- reload mid-fight leaves store valid
- no secret reaches the record
- record: a short fight with no readable character is skipped as short, the filters first
- record: three fights in the same gear share one gear set; a swap between fights is a second
- record: targets merge enemies of one name, highest first, whole, capped

### test_race_record.lua (16)

- race record: a complete race is saved however short
- race record: an incomplete race is saved too, with its endedAt
- race record: a canceled race saves the pull as a plain dummy fight under the normal filters
- race record: a lost race is not a race
- race record: a race still needs a character
- race record: Recorder asks the race to finalize before it judges the fight
- race record: no secret reaches the race part
- race record: Plain answers nil for anything but a table, and copies the spec §6 fields
- race record: Plain keeps the first hit's offset only when it is a plain number (ruling X9)
- race record: FirstHit is the race clock's zero on the fight clock, 0 for no shift
- race record: OnClock answers casts moved onto a later zero, a copy, the list untouched
- race record: IsRace is a record with a race part
- race record: Dps is the race DPS for a race, the fight DPS otherwise
- race record: ScoreDps is the score over the length, over endedAt when incomplete
- race record: Flagged reads the race part's flags and its status
- database: schema 3 records load unchanged under 4

### test_race_scoring.lua (20)

- race scoring: late cast boundaries
- race scoring: QUIET_BEFORE_READ is 2.5s
- race scoring: Dps complete = score / length
- race scoring: Dps incomplete = score / endedAt
- race scoring: Flags order and text
- race scoring: Flags names late-cast spells through an optional resolver
- race scoring: SplitLate keeps the recorded order and splits by the ignore set; a sealed cast always counts
- race scoring: Flags flags only the counted late casts and carries the count, the casts and the ignored
- race scoring: IgnoredText names the ignored casts in one line, nil with none
- race scoring: a clean complete race has no flags; lost stands alone at the end
- race timeline: tail from probe run 4 = 3.03
- race timeline: tail from probe run 6 = 8.49
- race timeline: restart detected after 10s quiet at gap 6
- race timeline: DoT ticks every 2s are not a restart
- race timeline: the quiet stretch starts at the buzzer when the last damage was before it
- race timeline: a gap of exactly the setting counts as a restart
- race timeline: no damage after the buzzer gives tail 0 and no restart
- race timeline: a gap that spans a resume is measured from the resume
- race timeline: an out-of-order or non-number update is handled
- race timeline: two timelines are independent

### test_late_ignore.lua (12)

- late ignore: the hearthstone table holds 59 positive IDs, once each, with 8690, Dalaran and Garrison, never 556
- late ignore: the setting parses sorted and once each, refuses anything else, and joins back
- late ignore: Normalize drops a variant while 8690 is listed and keeps it alone
- late ignore: the default is the profile's, and 8690 stands for every hearthstone in Set only
- late ignore: Resolve takes a number, a link, a hearthstone's name and a default the character does not know
- late ignore: a variant's name resolves to that variant when it is listed on its own, else to 8690
- late ignore: on a degraded load a number, a link and a hearthstone still resolve
- late ignore: the known spells are every late cast's spell, newest race first, then the defaults
- late ignore: a profile switch re-scores the flags by the other profile's list and drops the clean board
- late ignore: an edit of the list alone drops the cached clean board
- late ignore: the menu offers each counted spell once, the undo for each ignored one, nothing for a sealed cast
- late ignore: Label names a spell, the hearthstones' entry and an unknown one

### test_buff_seeds.lua (5)

- buff seeds: the kit profile's client list is picked once
- buff seeds: WoW Forever lists Camp Benefits and Might of Stormwind, Retail neither
- buff seeds: Retail lists its own world buffs
- buff seeds: each client's Well Fed list holds 19705, and Food & Drink is subclass 5
- buff seeds: BuffSeedSet returns a fresh set each call, and no id twice in a list

### test_race.lua (60)

- race: the states, the lengths and the timings are the plan's
- race: arming refuses on WoW Forever and registers nothing there
- race: arm refuses while armed or racing, out of range, in combat, settling, and with the meter unavailable
- race: arm refuses while a fight is still settling
- race: arm refuses while stood down
- race: an arm remembers its length, and the next arm defaults to it
- race: the first hit on a dummy starts the clock, on the fight's firstHitT
- race: an armed race cancels when a non-dummy pull starts, and that pull is a normal fight
- race: a pull with no target cancels the arm
- race: an armed pull that never hits keeps the arm for the next pull
- race: buzzer at start+length moves to stopping and emits RACE_BUZZER, never early
- race: a complete race is read after the settle and saved once, as a race with its score and DPS
- race: the record keeps the first hit's offset from combat entry, the race clock's zero (ruling X9)
- race: the race part is on the fight before Recorder builds it, and RACE_RESULT follows FIGHT_SAVED
- race: a race is saved however short, past the minimum length
- race: combat end before the buzzer -> incomplete with endedAt
- race: Feign Death before the buzzer ends the race as incomplete while the fight carries on
- race: an incomplete race whose fight carries on scores the whole fight over its own race clock
- race: death -> incomplete, died flag
- race: death after the buzzer flags died and the race stays complete
- race: tail and combat end are stored relative to the buzzer
- race: restart after a 10s gap sets flags.restartedAt
- race: updates for another session never move the timeline
- race: a sealed meter type or session ID is taken as the race's own, and nothing secret is kept
- race: cast started 0.5s after buzzer is not late at grace 1.0
- race: cast started 1.4s after buzzer is recorded as late with spellID
- race: a late cast of an ignored spell is still stored raw; the list is read, never applied, at capture
- race: cast that started before buzzer and succeeded after is not late
- race: an empowered cast held across the buzzer is never late
- race: a channel begun after the grace is late once; its stop clears it
- race: an interrupted cast leaves nothing open; a later instant of the same spell is late
- race: a cast matches its own success by castGUID, not by spell
- race: secret spell IDs and castGUIDs are judged without ever being stored
- race: auto-repeat successes after the buzzer are never late casts
- race: a pet's cast is never judged
- race: the grace in force is the race's own, not the profile's
- race: a meter reset while running loses the race; nothing is saved and the buzzer never goes
- race: a meter reset while stopping -> lost
- race: a meter reset while armed forgets the arm-time sessions and keeps the arm
- race: a shared session is flagged and netted against the arm baseline, saved once
- race: a plain fight never binds a session alive before it
- race: a fresh session heard after a shared start replaces the shared one
- race: a split mid-race keeps the race on its first fight
- race: a session bound only on a tick's look at the list flags sessionFromList
- race: Stop Now acts only while stopping
- race: Stop Now after combat ends reads at once
- race: Stop Now in combat waits for combat to end and skips the quiet
- race: Stop Now on a race that ended before the buzzer reads it as incomplete
- race: Cancel while armed stores nothing and arms again
- race: Cancel after the first hit leaves a plain dummy fight
- race: Cancel after the first hit of a short pull saves nothing under the minimum length
- race: cancel on a result dismisses it and keeps the record; race again arms
- race: an arm from a result arms a new race
- race: the arm's snapshots replace the fight's combat-entry reads
- race: a re-pull after the buzzer inside the grace is one fight, saved once, its combat end the last
- race: a new pull past the grace while the race's fight settles is never mixed into the race
- race: a split after a shared start keeps the race's clock and takes the arm's snapshots
- race: inputs in the wrong state change nothing
- race: the watchers register only what the race's state needs
- race: a stand-down drops the armed race silently, with its registrations

### test_race_resume.lua (26)

- resume: the slot is written at the first hit, plain, and nothing reaches the fight store
- resume: the slot is cleared at the result and at a cancel
- resume: arming refuses while this character's slot waits to be resumed
- resume: running past buzzer becomes stopping+reloaded
- resume: a resumed race keeps its first hit's offset; a slot without the combat entry has none
- resume: running before buzzer keeps running with remaining time
- resume: stopping out of combat reads immediately
- resume: stopping in combat waits for the combat end
- resume: an incomplete race waiting for its read stays incomplete
- resume: an incomplete race whose fight carried on keeps its own race clock after a reload
- resume: a carried-on incomplete race read at the resume divides by its last damage, not the reload
- resume: running before the buzzer with combat already over is incomplete and read at once
- resume: session gone becomes lost
- resume: a slot that cannot be raced is cleared, and a new race can be armed
- resume: nothing stored leaves the race idle and touches nothing
- resume: an armed race with no first hit is dropped and the window is idle
- resume: a slot another character left is not resumed here and does not block the arm
- resume: after a restart of the machine the clock comes from the stored date
- resume: a reload that outlasts the restart gap while DoTs tick is not a restart
- resume: the tail and a restart heard before a /reload survive it
- resume: the stamps before a /reload keep a DoT tail across it from looking like a restart
- resume: a shared session resumed is still netted against the arm's baseline, saved once
- resume: a stand-down mid-race whose combat ends unseen never hangs in stopping
- resume: an armed race is dropped by the stand-down and not resumed
- resume: a stood-down login resumes nothing until the addon is enabled
- resume: nothing is resumed on WoW Forever

### test_race_settings.lua (26)

- race mode: the page, its rows and the verb are present on Retail, each declared retail
- race mode: every control and verb is absent on WoW Forever
- race mode: the library-absent dispatcher lists and runs the verb on its own client only
- race mode: the stored paths, types, defaults and ranges are the pinned set
- race mode: the page's tabs are General, End of the race, Callout, Scoring rules and Race window, and it renders quietly
- race mode: each tab's subsections, in order
- race mode: the DPS HUD row sits under auto-show, live whatever auto-show says (W29 decision D4)
- race mode: Match the DPS HUD's height sits on the Race window tab, under the side
- race mode: a new default length forgets the last one armed
- race mode: the page's Defaults brings every race row back, the ignore list too
- race mode: Ignore, Unignore and Reset write the late-cast list through its row
- race verb: arm takes 90, 1:30 and 3m, and refuses 0 and 901 with one line
- race verb: a bare arm takes the remembered length, and a refusal says why
- race verb: a bare arm arms the Race window's pick, and a typed length becomes its pick
- race verb: cancel says what it did in the state it found
- race verb: show, hide and toggle reach the Race window
- race verb: ignore shows, adds, removes and resets the late-cast list
- race verb: disabled, only race ignore answers; every other word is the refusal line
- race verb: under the perf hold alone, race arm answers the capture line
- race mode off: arming refuses and the Race window stays hidden
- race mode off: an armed race is canceled with the switch; a running race runs on
- race mode off: a profile switch to Race mode off cancels an armed race, as the switch does
- race mode: the Race window's width and height are grip-written rows the tab does not draw
- race window grip: shown only while unlocked, at the stored size
- race window grip: matched to the HUD's height it drags the width alone
- race window grip: detached, TOP or BOTTOM, or match-height off, it drags both, never under the least

### test_report_verbs.lua (12)

- report verbs: /ct ignore list writes the lane's list to the console, one spell a line
- report verbs: /ct ignore list with an empty lane is one chat line and writes nothing
- report verbs: a usage line inside /ct ignore stays in chat and writes nothing
- report verbs: /ct dummy (show) writes the training-dummy list to the console
- report verbs: /ct dummy defaults acknowledges in chat, then writes the list as a report
- report verbs: a refusal inside /ct dummy stays in chat and writes nothing
- report verbs: /ct race ignore writes the late-cast list to the console (Retail)
- report verbs: an empty late-cast list is one chat line and writes nothing (Retail)
- report verbs: /ct probe writes its report through D:Report, the armed hint inside it
- report verbs: /ct probe after the sampled fight carries no armed hint
- report verbs: /ct probe start and stop are acknowledgments: chat only, nothing written
- report verbs: library absent, the report streams to chat with no pointer

### test_autoarm.lua (41)

- autoarm: on WoW Forever nothing registers and a dummy target arms and shows nothing
- autoarm: a new profile shows the Race window near a dummy and never arms by itself
- autoarm: both rules off register nothing
- autoarm: each rule registers only what it needs, and turning both off drops it all
- autoshow: a dummy target opens the Race window, and leaving it closes it after the debounce
- autoshow: a dummy's nameplate opens the Race window, with no target at all
- autoshow: nameplates churning inside the debounce never close the window
- autoshow: the hide's fire scans the nameplates again before it closes
- autoshow: a secret GUID is no dummy
- autoshow: the player's close keeps it closed for the rest of the dummy session
- autoshow: a window the player opened is theirs, and never closed by leaving
- autoshow: a race holds the window; its idle edge starts the debounce
- autoshow: turning the rule off closes the window it opened
- autoshow hud: a new profile opens the DPS HUD with the Race window, as an auto open
- autoshow hud: either row opens both windows near a dummy; both off, neither (W29 D4)
- autoshow hud: turning one row off keeps both windows; turning both off closes both
- autoshow hud: the player's close of the HUD holds both windows shut for the rest of the session
- autoshow hud: the close control hides the Race window still wanted; Escape closes both as the player's
- autoshow hud: a HUD the player opened or pinned is never closed by leaving
- autoshow hud: the session's end never closes a live fight's HUD
- autoshow hud: a HUD the dummy opened stays up through the first hit whatever the show mode
- autoshow hud: the same gates as auto-show: an instance and Race mode off
- autoshow hud: a dummy session holds the HUD up through its fade, and its end closes both
- autoarm: targeting a dummy out of combat arms at the Race window's length
- autoarm: with no length from the Race window, the race's own default
- autoarm: a target that is no dummy arms nothing
- autoarm: Race.Arm's refusals hold, silently: in combat, meter unavailable
- autoarm: no arm in test mode
- autoarm: targeting anything else before the pull disarms; another dummy keeps it
- autoarm: a target change in combat never disarms, and a started race is no longer the rule's
- autoarm: a race the player armed is never the rule's to disarm
- autoarm: Cancel works as ever, and the next target change to a dummy arms again
- autoarm: a profile switch re-reads both rows, with no /reload
- autoarm: Race mode off, neither rule registers or acts; on again, both come back
- autoarm: neither rule acts in an instance or a battleground
- autoarm: entering an instance closes the dummy's window
- autoarm: stood down, nothing is registered and nothing acts; the stand-up rebuilds
- autoshow window: InSession is live from the first dummy seen to the session's end
- autoshow window: detach, reattach, open and close by hand, walk away, come back
- autoshow window: the player's open in a session closes on walking away and opens on coming back
- autoshow window: a window the player opened before the session stays theirs

### test_race_window.lua (54)

- race window: absent on WoW Forever, with nothing of it loaded
- race window: present on Retail, with its frame name and its hooks
- race window: the six bodies follow the race, idle to the result card
- race window: combat ending before the buzzer waits for the read
- race window: an early end back in combat counts the time since the race ended, and the hint comes
- race window: idle after a plain fight's settle offers Arm Race again
- race window: idle offers the five lengths and Custom, and Arm Race arms the pick
- race window: a typed length is taken, and one out of range is refused with the length line
- race window: a changed Default race length takes effect over the pick
- race window: in combat Arm Race is disabled and the line under it says why
- race window: the target card names the dummy, its kind and its creature ID
- race window: a target that is no training dummy, or none, is warned about
- race window: Your best is empty before the first race, then the race board's best
- race window: Stop! counts the late casts the ignore list leaves, beside the grace
- race window: the waiting body's hint comes after the hint delay in combat, and Stop Now is taken once
- race window: a damage tail in combat past the hint delay waits, and never goes back to Stop!
- race window: the waiting body keeps the hint's room before the hint shows
- race window: the hint box is sized to its words, never measured
- race window: the result card shows the score, the race DPS and its chips
- race window: a slower second race is behind its best, set against it in Against your best
- race window: New Race goes back to Arm Race at the race's length, the window kept
- race window: Open opens the race in Results, Share prompts, Delete asks first
- race window: a result card whose race is deleted goes back to Arm Race
- race window: closing a result card dismisses it and keeps the race
- race window: a lost race shows dashes and says it could not be read
- race window: the result chips name each flag in a short word, its full text the tip
- race window: the running clocks follow the race clock setting
- race window: the running body sets the race against the race board's best, with no pace bar
- race window: Best by now and each Checkpoint show your damage, kept as the clock passes it
- race window: with no best on the board the running body says so and hides the best's line
- race window: no live boxes, no chart and no spell rows in any body
- race window: it wears the HUD's skin and appearance
- race window: attached, it stands flush beside the HUD on each side and moves with it
- race window: attached with the HUD hidden it stands where the HUD would
- race window: a HUD that drew once, hidden, is placed again for the window beside it
- race window: docked LEFT or RIGHT it takes the DPS HUD's height
- race window: the matched height takes the Combat Log drawer, open, chips hidden and closed, armed and racing
- race window: the log detached, the HUD drops the drawer and the Race window follows it, armed and racing
- race window: the detached log stands at its own place whatever the Race window does
- race window: the matched height follows the HUD's resizes, its parts, the grip and the scale
- race window: a HUD shorter than the window's minimum leaves the minimum
- race window: TOP, BOTTOM, detached or the row off keep the window's own height
- race window: unticking Attach in the settings keeps it where it stands, as Detach does
- race window: detached, it keeps its own place across a reload
- race window: locked, or attached, its title bar drags nothing
- race window: auto-show near a dummy, the debounced close, and the player's close counted
- race window: an arm opens it, and it closes when that race goes back to idle; the player's stays
- race window: with Race mode off it stays hidden
- race window: it has no timer of its own; the race beat redraws it while racing and shown
- race window: a race opens the DPS HUD whatever its own rules say; a plain fight does not
- race window: the buzzer takes the last checkpoint with the DPS HUD's last read, so all four show
- race window: a race ending early takes no checkpoint past its end
- race window pet: with the pet on its own source the pace bars take the best's player-only line
- race window pet: no pet source, or a best with no player-only figure, gives no paceRef

### test_race_window_board.lua (27)

- race window board: Best by now and the Checkpoints read the best's straight line
- race window board: Against your best sets this race beside the best before it
- race window board: an incomplete race's shorter time shows on its chips, not in the table
- race window board: Against your best and Top races stand on one column grid
- race window board: every section heading is the DPS HUD's
- race window board: the countdown turns green to yellow to red over the race
- race window board: Top races ranks the board's races, this one's row under the top three
- race window board: the result card's Top races ranks a race outside the top three
- race window board: the idle body shows Top races only once the board has races
- race window board: every body's stack fits the window's own content height
- race window board: Spread grows the rows, then the gaps, each to its cap
- race window board: a taller window keeps the stack's top, spreads its gaps and keeps the buttons at the foot
- race window board: a taller window spreads the result card's tables down to its buttons
- race window board: Best by now and the Checkpoints draw the best in blue, Current in the body text, labels muted
- race window board: a checkpoint reads time, best, Current, then its mini bar; Best by now's bar sits over its card
- race window board: the mini pace bars take Current through SetValue on plain Bounds; a checkpoint's waits for its capture
- race window board: nothing on the running body is anchored to a bar that took the reading
- race window board: the running body fills every size without clipping or overlap
- race window board: two lines of running chips at the largest clock still clear Cancel
- race window board: the idle body fills every size, its gaps and Top races' rows spread in a taller one
- race window board: the result and Stop! bodies' buttons and chips follow the width
- race window board: the Stop! and waiting bodies add the Checkpoints, all four by the buzzer, when they fit
- race window board: the time bar is the DPS HUD's pace bar's look: no border, its track, height and tick
- race window board: the time bar draws the skin's bar texture under every skin, in the countdown's color
- race window board: Best to beat labels its Damage and DPS muted, a matched pair, the line kept
- race window board: Best by now's figures never run under their labels, at any width
- race window board: a checkpoint's time is a size above its figures, set apart over the best, the bar 90% wide

### test_race_clock.lua (13)

- race clock: absent on WoW Forever
- race clock: no beat outside a race, nor while armed or on a plain fight
- race clock: the beat runs while the race runs and stops, and ends with the result
- race clock: a canceled race and the stand-down stop the beat
- race clock: each fire sends one RACE_CLOCK
- race clock: during a race the HUD's clock moves on the beat, not on FIGHT_TICK
- hud beat: a plain fight reads and redraws 10 times a second by default, FIGHT_TICK leaving it
- hud beat: Damage, DPS, the pace view and the spell rows move on each beat
- hud beat: each rate, and a switch mid-fight
- hud beat: no read in the settle, and it stops with the window and the fight
- race clock: the race beat runs at hud.refreshRate, reads once, and the Race window draws that read
- race clock: the held sample race beats while running, and stops with test mode
- race clock: the sim's race beats from its first hit through Stop!, and stops at its read

### test_perf_nesting.lua (5)

- perf nesting: the descriptor declares each nested bucket's usual parent
- perf nesting: casts and the lane's push note laneCast, the lane's OnUpdate top level
- perf nesting: the HUD's own beat is top level and its read notes hud; the step's read notes slices
- perf nesting: the pull's and the first hit's receivers note fight, the loadout snapshot fightStart
- perf nesting: on the race beat the HUD and the Race window note raceClock; the window's events top level

### test_countdown.lua (43)

- countdown: absent on WoW Forever, the call-out with it
- countdown: one call-out, on the addon's folder, skin and eight shipped voices, Arena John the default
- countdown: the packs the seam offers are the CLAUDE.md sounds line, in order
- countdown: all eight packs ship, each on disk with every line the call-out speaks
- countdown: Text to play offers Countdown 10 to 1 first
- countdown: the profile's call-out table is seeded from its rows: the library's DEFAULTS under Combat Trail's own
- countdown: the stub answers as an idle call-out does
- countdown: the library absent, the seam answers the stub and the countdown counts nothing
- countdown: a countdown the call-out refuses is not reported armed
- countdown: 10..1 show one per second in the last 10 s, then go at the buzzer
- countdown: the call-out is not handed the race until the lead before its window
- countdown: the center number, the Race window's countdown and the HUD's clock agree at the boundaries
- countdown: a new number redraws the Race window in its own frame, off the beat
- countdown: the call-out's frame is FULLSCREEN, never the HUD's or the Race window's, and mouse-free while locked
- countdown: finalCountdown 3 starts at 3
- countdown: finalCountdown 20 starts at 20, said from the call-out's speakFrom
- countdown: finalCountdown takes 3 to 20 and refuses the rest
- countdown: a smaller window mid-countdown takes the number down until it is reached
- countdown: switched off, nothing is counted, shown or said
- countdown: switching it off mid-countdown hides the number at once
- countdown: works with the DPS HUD and the Race window closed
- countdown: the voice says 5 down to 1 and STOP, each once, from the shipped pack
- countdown: a refresh mid-countdown never repeats a number
- countdown: the call-out's voice off keeps the numbers and silences them
- countdown: a cancel at 5 s left hides it and nothing more shows or is said
- countdown: combat ending before the buzzer takes the number down and says FAILED
- countdown: the stand-down suspends the call-out, and nothing re-arms it until the stand-up
- countdown: a /reload with 4 s left resumes at 4 and counts 3, 2, 1
- countdown: a /reload before the window shows nothing until it opens
- countdown: a /reload past the buzzer shows nothing
- countdown: the buzzer shows the call-out's STOP, once, only when enabled
- countdown: a canceled race and a race ending early raise no buzzer
- countdown: the player dying before the buzzer says FAILED; after it, nothing more
- countdown: a real race that is a new best says NEW_BEST at its result; a first or slower one does not
- countdown: NEW_BEST does not ask the toast's switch; Race mode off keeps every word off
- countdown: a real race's FAILED is the stock word, said: no own text or mute is stored
- countdown: one rule for a real race and a sample: EndWord and ResultWord
- countdown: the call-out is handed the race's one endsAt, the value RaceClock and Race read
- countdown: the stand-up re-arms from the race's endsAt and shows the number of the moment
- countdown: a stand-down during the lead-in drops the timer; the stand-up waits again
- countdown: a profile change re-applies the call-out's look and reads the new profile's table
- countdown: a profile that still stores the retired race.countdownCue counts as any other
- countdown: never broadcasts a pull timer, drives Blizzard's TimerTracker or keeps a clock of its own

### test_callout_settings.lua (19)

- callout settings: every SchemaRows row is a Race mode row, declared retail, drawn by the section
- callout settings: absent on WoW Forever, no row, default or writeThrough path
- callout settings: the defaults are seeded from the rows, and the schema validates against them
- callout settings: every instance write goes through NS.SetByPath, under callout.
- callout settings: a drag's point and Reset position are written through NS.SetByPath
- callout settings: /ct set, get and reset reach a call-out row
- callout settings: the glow's rows are reached by /ct set, get and reset
- callout settings: the Race mode page's Defaults and a profile reset put the call-out back
- callout settings: the Race mode page draws one Callout tab after End of the race
- callout settings: the one tab is the library's side layout on the host's route: Preview, Look and Sound
- callout settings: the migration rewrites a stored glow choice, drops the texts and mutes, keeps a voice
- callout settings: a fresh profile is untouched by the migration and speaks with Arena John
- own looks: the options v1.108.0 put on the skin default to the owner's own, row and profile alike
- own looks: the call-out's five meaning colors draw their own hue under every skin
- own looks: picks stored before v1.108.0 draw as picked
- own looks: v4 takes back what the retired skin step wrote, in every profile, once
- callout strip: unlocked, the strip carries ? · settings · close; the X locks it and turns the countdown off
- callout strip: the settings mark opens the Race mode page on its Callout tab
- callout strip: a right-click on the strip or any mark opens what the gear opens (SRC-CTR-01)

### test_toast.lua (22)

- toast: a complete race that beats its board's best toasts once, whatever the windows show
- toast: none for an incomplete or lost race, a race that is no best, or with races off
- toast: a race's payload names the spec and class, its dummy kind and length, the DPS and the gain
- toast: a flagged race may toast, its flags on the last line as the Race window words them
- toast: a real new best's title line carries no mode tag
- toast: a new fight best raises the toast; a board's first fight does not
- toast: each toggle silences its kind
- toast: a kind switched off drops its own toasts, waiting or shown, and keeps the other kind's
- toast: with no previous best to name, the DPS line is the DPS alone in the text color
- toast: two real races, the second faster, toast once on its result
- toast sound: Default plays the shell's alert; another key its file; an unknown key falls back
- toast sound: the list leads with Default, then every LibSharedMedia sound in order
- toast: Test toast queues a sample, and a second click replaces it
- toast: Reset position (Master controls) clears the stored place
- toast: the stand-down takes the toast down and drops what waits; a best while down shows none
- toast: DPS Race's size: 25% larger, the trophy as tall as the three rows
- toast: a real toast never moves; as Test toast's sample it drags
- toast: the class and spec icons sit between New best: and the words
- toast: a class or spec the client cannot draw takes no room
- toast: the rows' text draws larger than the same font unscaled, each row at its font's size
- toast: the History page's New-best toast tab, the races row on Retail only
- toast: the stub answers as an empty toast does

### test_slices.lua (19)

- slices: a 2 s step, at most 60 columns, a column that grows with the fight
- slices: a read copies the handles into each step it is the first read at or after
- slices: a store without Begin takes nothing, and a secret id is never a key
- slices: the store never inspects a value, a secret or a plain one
- slices: the store grows with an open-ended fight and stops at MAX_STEPS
- slices: a 5 minute fight re-buckets into 50 columns of 6 s, each its last step's total
- slices: a column whose last step is a hole takes its latest filled step, and an empty one stays empty
- slices: an expected length sizes the columns before the fight reaches it
- slices: a shift lays the columns from a later zero, each still its latest filled step (ruling X9)
- slices: the views are cached until the next capture
- slices: Tail is the last 60 steps, one column a step
- slices: a closed store takes no more reads, and only KEEP closed stores are held
- slices: Drawable answers only a final record with plain damage and steps this session
- slices: a secret fight is captured once a step, opaque, and its record finds the chart
- slices: a skipped fight's store is held apart for its card, never in a KEEP slot, until the next skip
- slices: no read before a session is bound, and those boundaries become holes
- slices: a lost fight forgets its store, and the stand-down drops an open one
- slices: Seed fills in the step, count and filled a store leaves out
- slices: a saved fight's store keeps its record id, not the fight table

### test_hud_states.lua (32)

- hud: the states and the defaults are the plan's
- hud: Open when a fight starts is a DPS HUD row, on by default; the Combat Sequence's is gone
- hud: Open when a fight starts opens a hidden HUD at the pull, before the first hit
- hud: Open when a fight starts reopens a HUD the player closed in the last fight
- hud: Open when a fight starts off waits for the first hit, and Only when you open it opens nothing
- hud: Open when a fight starts lets go of a HUD the pull opened when the fight never hits
- hud: a no-hit fight leaves a HUD the player opened alone
- hud: Open when a fight starts never moves the Combat Sequence: a closed one stays closed
- hud: auto: hidden -> live on FIGHT_STARTED's first hit
- hud: the live figures are the meter's handles, copied and never inspected
- hud: a fractional secret DPS draws the trusted formatter's text, never a raw decimal
- hud: noBest when Bests.For is nil hides pace; a stored best makes it live with pace
- hud: the live pace key is the stored boardKey, level and NPC ID included (plan A2)
- hud: paceAgainst none is always noBest; last paces against the newest fight on the board
- hud: over card after FIGHT_ENDED final with saved chip
- hud: a faster fight on the board says New best with its gain
- hud: skip reason chip on FIGHT_SKIPPED short
- hud: overCard off: an auto-opened HUD closes with the fight
- hud: fades after hud.fadeAfter unless mouse over or pinned
- hud: a pointer that leaves from a chip still lets the card fade
- hud: fadeAfter 0 keeps the card up until the next fight or a close
- hud: a HUD the player opened never fades
- hud: toggle mode never auto-shows
- hud: Show DPS HUD in combat off: auto opens nothing
- hud: always mode is up at login and after a stand-up, and never fades
- hud: instancesOnly hides in world
- hud: always beats instancesOnly: in the open world it stays up through two fights
- hud: always plus instancesOnly: a player close holds for that fight only
- hud: a HUD the player closed mid-fight stays closed for that fight
- hud: /ct hud show, hide, pin and unpin
- hud: Locked stops the drag; Reset position puts it back
- hud: disabled addon: hidden, no timer, and no fight opens it

### test_hud_pace.lua (12)

- pace: uses the best's slices when present, else its linear pace
- pace: the bounds sit the best's pace in the middle; the range is held to the slider
- pace: split at the tick, red short of it, green past it; a separate pet paces player-only
- pace: a total with no pet source of its own runs against the best's merged pace
- pace: no best, or the layout's pace off, hides the bar
- hud pace: during a race the HUD paces against the race board's best, not the dummy's fight board
- hud pace: with pace against the last fight, a race paces on its race board's newest race
- hud pace: after the race the next plain dummy fight paces on the fight board again
- hud pace: a race canceled mid-pull paces its fight on the dummy's fight board again
- hud pace: a race part that lands after the HUD went live re-paces on RACE_STARTED
- hud pace: a race resumed after a /reload goes live on the HUD and paces on its race board
- hud pace: a race on a shared session draws no pace bar and no chart, live or on the card

### test_hud_chart.lua (12)

- chart cooldown icons for base CD >= 29 s
- chart: unchanged cooldown icons are not laid again on the next ticks
- chart: the cooldowns are picked out and sorted once per cast read, not on every beat (PF-CT-02)
- chart: the HUD and the slices share one live read on a boundary tick
- chart: live columns are the slices, scaled to the best's player damage
- chart: a beat that moves no column lays none again (PF-CT-01)
- chart: with no best the scale is the live total itself, and no line
- chart: hud.chart.columns caps the columns; the layout's chart off hides it
- chart: the pure layout helpers
- chart: columns that hold the pet's damage too are scaled to the merged damage and the best's merged pace
- chart: columns with the pet beside them keep the player's scale
- chart: a stored fight's detail scales merged columns to its merged damage

### test_hud_breakdown.lua (18)

- breakdown never sorts or computes in combat (mock secret values)
- breakdown: pet rows carry paw and pet color
- breakdown: a beat redraws only the rows that changed, and every row's figures (PF-CT-01)
- breakdown: a plain spell ID looks its name up once, a secret one every beat (PF-CT-01)
- breakdown: a folded pet row the meter names a creature on draws as the pet's, live
- hud: forever: plain rows give the Pet figure and the player's part as the main figure
- hud: forever: secret rows show the Pet row with a dash and keep the merged main figure
- hud: forever: the pet gone mid-fight keeps the Pet row and the player's part as Damage
- hud: no pet out and no pet rows: no Pet row live, plain or secret, on either client
- hud: retail: a folded source shows no live Pet row (the pet answers its own source there)
- breakdown: the over card's rows are merged, highest first, with their shares
- breakdown: hud.bars caps the rows and the wheel scrolls past them
- breakdown: the layout's spell rows off hides them
- hud: the live DPS figures are written whole through the rate path; Damage is not
- hud: the DPS box shows your pet's DPS too; your figures share a color, the pet's are muted
- breakdown: every other spell row is faintly tinted, on the HUD and in the fight detail (2026-11-11)
- breakdown: the snapped rows are whole pixels, never taller than the layout's room (2026-11-11)
- breakdown: at a UI scale that is not round, every row and its border sit on whole pixels (2026-11-11)

### test_hud_appearance.lua (9)

- every hud appearance key applies (one assertion per key via Apply)
- appearance: every look key in the defaults has a case
- appearance: the spell bars draw no border out of the box
- appearance: Hud.Apply bumps the stamp, so a part restyles once, not on every tick
- palette: NS.Constants.PALETTE holds the shared bar colors
- palette: the HUD's bar defaults equal the palette entries
- palette: each block's swatch is its own table, never the palette's
- palette: the live HUD draws the palette with no setting touched
- appearance: a backdrop's class color wins over its skin companion (box and window)

### test_figure_boxes.lua (7)

- figure boxes: the HUD's Damage and DPS boxes are the skin's Card, muted label, white figure, live and over
- figure boxes: the player's own box and figure colors win, and the skin's is the Card again after
- figure boxes: the Race window's figures and one-line cards have the look
- figure boxes: the Race window's Stop! boxes have a muted last line under the figure
- figure boxes: the fight detail's four boxes have the look, the Delta's figure its meaning color
- figure boxes: the compare's three boxes have the look, the change its meaning color
- figure boxes: the Insights charts are handed text.muted for a card's caption

### test_hud_page.lua (15)

- hud page: six tabs, Behavior first and Window last
- hud page: every hud.* default has a control
- hud page: every row's default is the profile's (defaults/Profile.lua is the only source)
- hud page: changes apply live via Hud.Apply
- hud page: a drawn control writes through the seam and the HUD follows
- hud page: every tab renders without printing
- hud page: the composed blocks follow the skin with the profile's defaults
- hud page: every color is a ColorPair with its Use class color companion
- hud page: Frame strata offers BACKGROUND to HIGH and never DIALOG (frame-layering-§1)
- hud page: the words follow options-ui-§21: (px), (seconds), never (s)
- hud page: no subsection restates its tab (options-ui-§7) and no row names a Retail-only feature (clients-§4)
- hud page: the value checks refuse what the HUD cannot draw
- hud page: /ct set reaches a hud path, and hud.show always opens the HUD
- hud page: the page's Defaults puts every hud row back
- hud page: Behavior and Spell rows draw their subsections in order, Show DPS HUD in combat after Show the HUD

### test_hud_layout.lua (9)

- hud layout: the live body stacks the top, Damage profile, the pace bar, the plot, Spell breakdown
- hud layout: the fight-over card stacks the same, its chips in the reserved status line
- hud layout: with the plot off the heading stays over the pace bar
- hud layout: with nothing to pace against the pace line stays reserved over the plot (R6-CT-01)
- hud layout: the defaults are DPS Race's sizes, 260 wide (its least, R4-CT-06)
- hud layout: the window is 260 wide on DPS Race's insets, its height the stack's
- hud layout: a spell row is 18 high in a 10 point face, its icon 16
- hud layout: the clock draws DPS Race's 40 in the skin's face
- hud layout: the settings' width floor is the HUD's

### test_hud_sizing.lua (17)

- hud sizing: the defaults are 5 bars and 260 wide; spells.rows, sizeMode and grow are retired
- hud sizing: the fixed height is derived from the bars, the same with 0, 3 or 20 spells
- hud sizing: every part shown with a pet fills the fixed window exactly
- hud sizing: a layout part switched off shrinks the fixed height, the bars stay
- hud sizing: a pet appearing mid-fight keeps the fixed height and the bars
- hud sizing: the fight-over card fits the same window, its chips in the status line, the wheel past the rows
- hud sizing: a grip release stores the width and the rounded bars, and the height snaps
- hud sizing: while the grip is held the rows follow the drag and nothing is stored
- hud sizing: the grip's bounds follow the parts shown
- hud sizing: the grip is hidden while locked, and refuses a drag
- hud sizing: the wheel scrolls the live rows, clamped, and the note counts them
- hud sizing: with every spell in view there is no scroll and no count
- hud sizing: zero spells draws no row and keeps the HUD drawable
- hud sizing: a new fight starts its rows at the top
- hud sizing: a drag stores the top left, so a height change keeps the top in place
- hud sizing: a stored point already on the top edge is kept
- hud sizing: a stored point off the top edge (an older profile) takes the top left at the first show

### test_hud_static.lua (20)

- hud static: the chart stays on the card after a saved fight, the log closed
- hud static: the chart stays on the card after a not saved fight, the log closed
- hud static: the chart stays on the card after a saved fight, the log docked
- hud static: the chart stays on the card after a not saved fight, the log docked
- hud static: the chart stays on the card after a saved fight, the log detached
- hud static: the chart stays on the card after a not saved fight, the log detached
- hud static: a skipped fight's slices are held for its card, and the next skip lets them go
- hud static: the default window is 260 wide and exactly tall enough for 5 bars and 5 sequence rows
- hud static: a height handed back a hair short of 5/5 (pixel snapping) still holds 5 and 5
- hud static: a grip released a hair short of a pair keeps that pair
- hud static: the HUD's own size echoed back is no drag, so Rows shown resizes the window at once
- hud static: a rows setting wins over a size the grip dragged earlier; the grip still sizes it after
- hud static: the status line is reserved, so the card's chips never move Damage profile
- hud static: only the log's open and close, a rows setting or the grip move the height
- hud static: Hud.SplitFor shrinks the larger side first, the sequence on a tie, never under 3 a side
- hud static: Hud.SplitFor grows the smaller side, the spells on a tie, to 15 spells then 20 rows
- hud static: docked open, the grip moves both, from 3/3 to 15/20, and its release writes both counts
- hud static: closed or detached, the grip moves only the spell rows, never under 3
- hud static: with Spell breakdown off the grip moves only the sequence's rows
- hud static: a whole fight with the log open, saved, then skipped, never moves the window

### test_hud_idle_layout.lua (7)

- hud idle layout: with no fight the stack sits where the paced live fight with a pet puts it
- hud idle layout: the fight-over card lines up with the live body and the idle one
- hud idle layout: a live fight with no pet and nothing to pace against keeps the same slots
- hud idle layout: the idle placeholders are muted and say what is missing
- hud idle layout: a fight that starts takes its placeholders away
- hud idle layout: a part switched off stays off in both states, and both still line up
- hud idle layout: the idle stack is the window's fixed stack exactly

### test_hud_race_button.lua (31)

- hud race button: absent on WoW Forever
- hud race button: built and shown on Retail with Race mode on, the plain flag
- hud race button: Results, Log, Race, Lock, Minimize, Settings, Close left to right; off, the strip closes up
- hud race button: the title bar can no longer hide it
- hud race button: a click toggles the Race window as /ct race toggle does
- hud race button: lit only under the pointer, never for the Race window being open
- hud toggle: closing the HUD closes an open Race window with it, each a player's close
- hud toggle: opening the HUD opens the HUD alone, never the Race window
- hud toggle: closing the HUD with the Race window shut counts no Race window close
- hud toggle: the key and the launcher's Show window run the same rule
- hud toggle: /ct hud toggle and /ct hud hide close both; /ct hud show opens the HUD alone
- hud toggle: the Race window's toggle closes it alone; opened with the HUD shut it opens both (W29 #3)
- hud toggle: on WoW Forever, with no Race window, it closes and opens the HUD
- header art: every measured box is the vendored art's
- header art: every title-bar mark of the DPS HUD and the Race window is one size, the close too
- hud toggle: in a dummy session the opening toggle opens the Race window too, tied to the session
- hud toggle: it opens the Race window even when the player closed it in the session
- hud toggle: with auto-show off, or Race mode off, the opening toggle opens the HUD alone
- hud toggle: away from a dummy the opening toggle opens the HUD alone
- hud race armed: the HUD drops the last fight and goes back to its look before any fight
- hud race armed: an arm with the HUD closed opens both windows, the HUD showing no old fight
- w29 #1: the HUD's fade takes the Race window with it; the next fight's HUD brings it back
- w29 #1: hud.overCard off closes the HUD at the fight's end, the Race window with it
- w29 #2: the HUD's close control hides the Race window, still wanted, back with the HUD
- w29 #2: Escape closes both, each as the player's close, whichever the close list reaches first
- w29 #4: a result with the HUD closed by the player opens both windows
- w29 #5: the stand-up brings the player's Race window back with the HUD first
- w29 #5: Race mode back on brings a wanted Race window back with the HUD first
- w29 D2: no fade while the race holds the HUD; the race's idle edge starts it, and both go
- w29 D2: a fade running when a race is armed is dropped; a HUD the race opened closes with it
- w29 #7: a profile switch to one whose HUD is always up opens it

### test_log_table.lua (36)

- log table: a cast is a plain row with its spell, and no cell names a source or a target
- log table: a long-cooldown cast wears the gold wash; washes off takes it away
- log table: buffs green (off dimmed), a debuff you put on orange with its wash, on the target
- log table: a death is red with a blank spell; Info reads Interrupted and nothing else
- log table: a pet's cast carries the paw and the pet color; the player's neither
- hud log: a pet's row shows the paw after the icon and its name after the paw, in the pet color
- log table: the six tags and their colors; a wash only on DEBUFF+ and a long-cooldown CAST
- log table: the time column from the pull, past a minute and before it, or the clock
- log table: an old saved HIT, HEAL, boundary or target BUFF line draws no tag and never shows
- log table: the categories and the auto attacks decide what shows; no amount test
- log table: the chips are four, in order, with their categories and tips
- log table: on WoW Forever the Buffs and Debuffs chips say what the client hides; Retail's say nothing
- log page: on WoW Forever the aura settings' tooltips hold the note before the default; Retail's do not
- log table: smoke row R5-CT-SM5 quotes the WoW Forever aura note as shipped
- log table feed: instant reveals every line, newest first; a scroll pauses and Resume follows
- log table feed: the view's count moves on with the ring and always equals a full walk
- log table feed: every N ms shows at most one line each N ms; batch shows them together
- log table feed: the display throttle never drops a line from the saved log
- log table feed: each pull clears the live view to the new fight, keeping its pre-pull floor
- log table columns: Time, Event, Spell and Info where there is room; no Source, Target or Amount
- log table columns: every column is left-aligned, its header and its cells, in every home (round 4)
- log table columns: the icon is part of the Spell column, its name one character after it (round 4)
- log table header: LootHistory's header band, 20 px, in every home (round 4)
- log table header: the Time sort triangle is the skin's arrow, rebuilt on a skin change (round 4)
- hud log: the title bar's Log control opens the drawer and the HUD grows by its height
- hud log: the rows setting, 3 to 20, sizes the drawer
- hud log: the drawer paints the newest fight's lines, newest at the top, and the Time header flips it
- hud log: the chips are hidden by default; the filter mark shows them, the HUD growing; a chip filters the drawer alone
- hud log: the wheel pauses it, Resume follows again
- hud log: the rows carry Spell breakdown's scroll indicator; the wheel moves it a line a notch
- hud log: no fold: no chevron, no folded line, no key, no verb (item 14)
- hud log: the drawer is a section like Spell breakdown: its heading, its count and marks, no seam (items 17, 18)
- hud log: it hides and stops with the HUD, and comes back with it
- hud log: a fight's start leaves a closed drawer closed (LG22: the open at the pull is the HUD's)
- hud log: /ct sequence toggles it and opens the HUD with it
- hud log: with the Combat Log off there is no control and no drawer

### test_log_window.lua (19)

- log window: the drawer's detach mark moves the log into its own window, and the HUD gives the drawer's height back
- log window: the old export and arrow-left marks leave the icon declaration and the vendored folder (R4-CT-05)
- log window: the dock mark sends it back to the HUD, still open
- log window: wider than the drawer, with the Info column
- log window: a standalone window, up whether or not the HUD is; no pin verb
- log window: Escape and its close mark close the log; the HUD's hide does not
- log window: at its own place, scale and height by default, never beside the HUD
- log window: Master controls' Reset position puts it back at its shipped place; /ct lock locks it
- log window: its rows fill the height it has
- log window: with fill off its rows are the rows setting, and the window is as tall as they are
- log window: a grip drag lays out cheaply and repaints nothing until its release, then stores the size
- log window: it paints the newest fight's lines with their Info; the wheel pauses it, Resume follows
- log window: its rows carry Spell breakdown's scroll indicator, a line a notch (owner feedback item 6)
- log window: its chips filter what it shows, for the session, seeded from What to show
- log window: the chips take their room above the table, wrapping when narrow
- log window: the chips are hidden by default; the title bar's eye shows them, the table moving under them (round 4)
- log window: /ct sequence detach and dock move it; the HUD's Log control opens and closes it
- log window: with the Combat Log off it never shows
- log window: on WoW Forever there is no Race window, and it stands at its own place the same way

### test_log_page.lua (17)

- log page: seven tabs, General first and Results window last
- log page: each tab's subsections, in order
- log page: the page key is sequence, under the Combat Sequence title and its own panel name
- log page: no row for a key the Combat Sequence retired, and the six categories' labels
- log page: every sequence.* default but the window's geometry has a control
- log page: every row's default is the profile's (defaults/Profile.lua is the only source)
- log page: no log.* key is left on the write-through list; the log's own controls write rows
- log page: the value checks refuse what the log cannot draw
- log page: the dependent rows gray out on what they need, and no color row ever does
- log page: every tab renders without printing
- log page: the row height sizes the drawer, the HUD grows with it, and each row takes it
- log page: the text size sets the rows' face, widens the fixed columns and the icon
- log page: the detached window's rows follow the row height
- log page: the who colors are gone, their rows, their reader and their skin tokens (LG27)
- log page: the detached window's gear opens the settings on this page
- log page: /ct set reaches a sequence path
- log page: the page's Defaults puts every log row back and leaves the geometry

### test_sizing.lua (7)

- sizing: a size change the grip did not start redraws at once
- sizing: while the grip is held, one cheap layout a frame; one redraw on release
- sizing: changes inside one frame coalesce into one layout now and one next frame
- sizing: a right press or a refused gate starts no drag
- sizing: a hide while the grip is held ends the drag as a release would
- results sizing: a 30-frame drag rebinds no row until the release, then stores the size
- results sizing: a drag keeps the minimum and shrinks the list without a rebind

### test_results_table.lua (54)

- results: default view: current character, last 7 days, grouped by date and character
- results: the date range and the character filter
- results: bossesOnly filter
- results: the filters are faceted: each list reads the fights the other filters pass
- results: the Spec dropdown and grouping are on both clients; Forever names a talent tree (D5, D11)
- results: forever: the predominant tree is the row's second icon, the Spec filter and the grouping
- results: forever: content facet lacks mplus/delve/arena
- results: delta vs group best
- results: the leader of a group is the earlier fight on a DPS tie
- results: the table's columns are the plan's
- results: table builds 500 rows via pooled rows
- results: a header click sorts, a second flips it, and a saved view keeps the sort
- results: Save persists results.view; Clear goes back to it; Reset deletes it
- results: right-click menu has Note, Share, Compare With This Fight, Delete
- results: the window is a toplevel HIGH browser in the close stack
- results: ShowFight opens the window on the fight; Toggle closes and opens it
- results: the HUD's Results control reaches the window
- results: the verb, Reset position and the Locked row
- results: the drag stores the window's place
- results: the sample source lists its fights, refuses Save view, and gives the store back
- results: the stand-down hides the window and the stand-up brings it back
- results: a saved fight redraws a shown list, one frame later
- results: every cell and header has a tooltip
- results: entering combat closes the window when Close when combat starts is on, and not when off
- results: a window reopened mid-combat stays open through a split or an encounter start
- results: the fold arrow shows chevron-right collapsed and chevron-left expanded
- results: Character is a fixed 104 px column and the target column takes the rest
- results: the window opens at its least width, which no shipped number overrides
- results: a stored Character width wins, within the room the target column leaves
- results: dragging the Character header's edge resizes it and stores the width on release
- results: a window hidden while the Character edge is held ends the drag and stores the width
- results: a profile switch lays the columns out at the new profile's widths, shown or hidden
- results: no spec: the row draws its class icon and no second icon
- results: no Status column; the best is only compared against (owner, 2026-11-10)
- results: the Used column lists the fight's usage as icons, +n past what fits, a dash for none
- results: the Note column shows the note cut to ten characters, the whole of it on hover
- results: a note is added, edited and cleared from the note box, and a reload keeps it
- results: a note's escape codes and control characters are neutralized
- results: the Damage and DPS bars are the palette's blue, not the class color, under every skin
- results: the list's rows are striped on a white background, every other one tinted
- results: under the date groupings Delta still measures each fight against its encounter
- results: the bar holds Save, Reset and Clear, right to left Clear last
- results: the Character menu's selected row stands off the plain rows and the class color, every skin
- results: Save view and Reset view each refuse with their line while test mode's sample shows
- results: Fights.Facets answers each facet exactly as Fights.Filter skipping that key does
- results: the options and the filtered list are kept until the cache key moves
- results: a fight's group key is worked out once until the change sequence moves
- results: the table keeps its sorted list and its measure; a sort reads each value once
- results: a re-open and a tab switch back with nothing moved repaint nothing
- results: the open and the transitions are timed for the debug console's [TIMING] lines
- results: a Group by change under a Delta sort orders the rows by the new deltas
- results: a row click between a save and its redraw never hides the saved fight
- results: the paint key exports MarkPainted only (MarkDirty retired, no caller)
- results: test mode over an open window swaps the list and Insights to the samples in place, and back

### test_results_detail.lua (21)

- detail: the header meta is three lines: where and who, what, the stamp (plan A2)
- detail: an open-world fight names its zone, not the continent, and the target's level
- detail: shows Leads by on best
- detail: a fight the filters leave out falls back to its board
- detail: a fight with no chart this session has no Damage profile section
- detail: pet spells tagged
- detail: gear in the character frame's order, talents with View Talents and no Copy (C3)
- detail: forever: the talents line names the class and its points per tree (C3)
- detail: a sample fight's loadout draws its talents, and nothing reaches db.global.loadouts
- detail: usage rows, and Edit for a fight with a usage record
- detail: the buttons and their seams
- detail: the footer in DPS Race's order: Add Note, Share, Timeline, Compare, Delete at the right (C3)
- detail: delete asks to confirm, then FIGHTS_CHANGED
- detail: collapsed puts the detail in the list's place; the fold arrow sets it beside
- detail: ShowFight on a fight the view filters out shows its detail
- detail: the popups the window opened close with it
- detail: the window steps aside for the talent tree and comes back
- detail: forever: the header's second icon is the predominant tree's, hidden with none (D5)
- detail: the Targets section lists each enemy with its amount and share
- detail: a fight with no targets (an older record) has no Targets section
- detail: Targets rows skip a malformed entry and share out of what is listed

### test_results_log.lua (19)

- results log: the detail has no tab strip, only the one scrolling page
- results log: Combat Sequence is a folding section under Targets, open by default
- results log: the footer's Timeline button opens the timeline, grayed with no casts
- results log: no Damage by spell, Overview's Spell breakdown the one spell list (owner feedback item 20)
- results log: the saved log in the table, newest first, with the Info column
- results log: the caption counts the lines the cap dropped
- results log: the chips carry their counts and filter what is shown
- results log: each fight opens on log.results.chips, the same fight drawn again keeps them
- results log: the pure halves: counts, the order, the page; retired lines never counted
- results log: the Time header flips the sort, oldest first starting at the first event
- results log: the wheel scrolls the list and stays on it
- results log: the rows carry Spell breakdown's scroll indicator, a line a notch (owner feedback item 6)
- results log: the table takes the section's width less the scroll's gutter, a page of the view
- results log: a click on a CAST row opens the timeline at that cast
- results log: log.results.jumpToCast off, a cast row's click does nothing
- results log: the timeline's focus math keeps the view on the axis
- results log: a fight saved before the log says No combat sequence was saved for this fight
- results log: a fight whose saved log holds only retired lines says No combat sequence too
- results log: a Combat Log setting redraws an open Log section

### test_target_level.lua (12)

- target level (retail): a level reads "<name> (L<level>)"
- target level (retail): a skull reads "(L??)", red where colored
- target level (retail): no level shows the name alone, never (Lnil)
- target level (retail): a boss keeps the suffix (owner, 2026-11-25)
- target level (forever): a level reads "<name> (L<level>)"
- target level (forever): a skull reads "(L??)", red where colored
- target level (forever): no level shows the name alone, never (Lnil)
- target level (forever): a boss keeps the suffix (owner, 2026-11-25)
- target level: the column sorts by name, then level (none, low to high, a skull last)
- target level: the cell's tooltip, the board label and the Insights tab read the same
- target level: the detail's meta reads "<name> · level <n>"
- target level: the Targets section's primary row carries the level, the others their name

### test_results_sections.lua (5)

- sections: every heading has an arrow, open (chevron-down) by default, its text after it
- sections: the arrow folds a section, hides its body, stores it, and moves the next heading up
- sections: a left click on the heading's text folds it; a right click does not
- sections: a rebuilt pane reads the folds back; Reset position keeps them
- sections: the Note's arrow shows with a note only; Add Note opens a folded Note

### test_results_races.lua (27)

- results: Races shows only races, Fights only fights, All both
- results: under Races the length, dummy kind, Hide flagged and Include incomplete filters apply
- results: only bests keeps each board's best
- results: a race row shows its race DPS, length chip and flags
- results: the race lengths take DPS Race's colors, and any other length a neutral gray
- results: an incomplete race is compared but never leads its group
- results: group by length, by target and length, and by spec, target and length
- results: under the date groupings a race is measured on its race board, not the dummy's fights
- results: a race's chart runs on the race clock, with the buzzer line at its length (ruling X9)
- results: a shared-session race has no chart in its detail, as on the HUD
- results: a race's Timeline runs on the race clock and draws the buzzer line (ruling X9)
- results: the race detail has Timing and Flags
- results: the timing strip places the buzzer, grace, tail, late casts and combat end
- results: the detail's figures are the race's: score, race DPS, DPS · Incomplete
- results: the Delta box's runner-up reads its race DPS
- results: the Compare and the DPS tip read the race DPS
- results: a carried-on incomplete race's DPS tip names the span it divides by (ruling X16)
- results: the row menu offers Ignore for late casts only for a race with a late cast
- results: an ignore-list edit re-scores Hide flagged in the list
- results: /ct results races opens the list on the Races filter
- results: saved races list on WoW Forever with no race control
- results: Race mode off still lists saved races
- results: the Races bar fits the window's least width
- results: switching to Races shows the race filters and hides Bosses only
- results: a race row's chips and target text follow a column drag
- results: an incomplete race's Delta is shown muted, compared but never the best
- results: the sample history's clean board drops on an ignore-list edit

### test_insights_data.lua (18)

- insights: Filter opens wide; on Retail Include incomplete and Clean only judge the races
- insights: Options lists each facet's values among the fights every other filter passes, with counts
- insights: a closed dropdown names its choices on the All head, and a pick by its name alone
- insights: Normalize sets a selection with no fights back, never the one just changed, in bar order
- insights: Normalize's passed fights are Filter's under the view it answers
- insights: Compute on no fights returns zero cards and empty sections
- insights: the general sections run on all fights
- insights: a race contributes its race DPS, never its fight's
- insights: mixed boards compare by percent of each board's best
- insights: board tabs, the races' kind x length first in the catalog's order, then the fight boards
- insights: new bests beat an earlier best on their board, in date order; a board's first never counts
- insights: counts by character, dummy kind, race length and day, gap days included
- insights: the heatmap counts fights by weekday and local hour
- insights: Compute buckets the damage tail, the 25 s outlier in 20+
- insights: Compute lists late casts by spell, ignored apart, a sealed one as Unknown
- insights: on WoW Forever there is no Races filter and no race-only section
- insights: worked out in steps, the options and every figure equal the one-pass answer
- insights: a step that raises passes its error on, and leaves a one-frame call whole

### test_insights.lua (35)

- insights tab: built on its first show, its label lit while it shows; /ct results insights opens it
- insights tab: the dropdowns list the stored fights with their counts, led by All
- insights tab: a filter redraws the cards and narrows the other dropdowns
- insights tab: the cards state their figures, each hover naming its value
- insights tab: CardGrid packs four a row, and every short row is shared out, none half empty
- insights tab: above 60 fights the progression is one column a day, a day keyed with its year
- insights tab: Consistency on a board tab is a worst-to-best range per spec, the average marked
- insights tab: the wheel scrolls the content, clamped to it
- insights: the Clean races card counts races only, under Races and All, never under Fights
- insights: the race-only sections show under the Races filter only
- insights tab: When You Fight maps the week by hour under every filter, whatever the board tab
- insights tab: When You Fight names its days, hours and counts, a race a fight too
- insights tab: no line is drawn under the board tabs
- insights tab: a tab per board, Overall first, the sections under it read the tab picked
- insights tab: a Recent New Bests row opens its fight on the Fights tab; a right-click its row menu
- insights tab: Late Casts lists the counted spells, then the ignored ones dimmed; a right-click ignores
- insights tab: Late Casts keeps room for the ignored spells when the counted ones pass ten
- insights tab: with no fight the empty state shows, and every card and section hides
- insights tab: Save, Clear and Reset keep the view at results.insights
- insights tab: the sample history fills the tab; Save refuses, and the player's view comes back
- insights tab: Resize re-plans the bar and the scroll frame and rebinds nothing
- insights tab: the bar fits the window's least width, and takes one row in the expanded view
- insights tab: a load with no library keeps the tab and says why there are no charts
- insights charts: the host pools through NS.Pool and draws in the window's look
- insights charts: every bar of data draws the skin's bar texture, under this addon's skin
- insights charts: the damage tail after the buzzer draws in the chart's bar color, not a best's blue
- insights tab: a switch back with nothing moved computes and lays out nothing
- insights in steps: a filter shows at once, the last figures stay under the loading sign
- insights in steps: the first show waits under the sign, never the empty state
- insights in steps: a second filter and a saved fight each start the pass again, one result drawn
- insights in steps: hidden, the pass stops; shown again, it runs
- insights in steps: the stand-down cancels the pass, and it runs in combat
- insights in steps: a board tab's own figures are worked out in steps too
- insights in steps: with no LibKa0s the figures come in the click's frame
- insights in steps: test mode over a pass under way lands the samples alone, and its end the player's own

### test_share.lua (17)

- share: line format and length <= 255
- share: talents link appended when enabled
- share: send goes out of combat only, and the menu grays the channels the player is not in
- share: a line too long for one chat message is refused with one line, nothing sent
- share: a sender that raises fails the send with one printed line, and the addon runs on
- share: a send under the chat lockdown is refused with a printed reason
- share: under test mode the line is printed and the sender is never called
- share: the row menu's Share is live for a stored fight
- share: the whisper box offers the target as the client addresses them (realm on Retail, full regional name on Forever)
- share: forever: the line names the predominant talent tree (D5)
- share: a race's line names its race length and race DPS, and an incomplete race says so
- share: arming prints the armed line with the length and the target
- share: a result prints the score line with the delta, the flags and the tail
- share: the score line counts only the late casts the ignore list leaves
- share: the race's own result is printed once, when it resolves
- share: a lost race prints that it could not be read, and has no score line
- share: on WoW Forever a saved race still shares, and no race line is printed

### test_timeline.lua (19)

- timeline: rows order long CDs first
- timeline: decodes packed casts
- timeline: pet toggle hides pet rows
- timeline: compare lanes align to their own fight start
- timeline: a race runs on the race clock, from its first hit, with its buzzer (ruling X9)
- timeline: a race's axis reaches its last cast after the buzzer
- timeline: the compare target is the pick, else the best, else the runner-up
- timeline: the axis, the zoom and the stacking arithmetic
- timeline: opens from the detail over the Results window, under its cover
- timeline: pet toggle hides pet rows in the window, the zoom kept
- timeline: zoom, pan and the wheel
- timeline: Escape goes to it first, and it closes with the Results window
- timeline: the empty cases
- timeline: a stand-down refuses the open
- timeline: no authored file gives SetFrameLevel a bare number
- timeline: a re-open of the same pair builds and lays out nothing; the pet toggle rebuilds
- timeline: every control on the Casts line draws its mark from the shared catalog
- timeline: with no library the Casts line falls back to the typed characters
- window titles: every view's window reads the addon's name, a middle dot and the view

### test_timeline_marks.lua (11)

- timeline marks: the fights' colors are the palette's text hues under this kit profile
- timeline marks: the caster colors are the palette's lines, and the row defaults to icons
- timeline marks: by default every cast in By ability is its ability's icon on the lanes' layer
- timeline marks: a lane icon's tooltip is the Casts icon's for the same cast
- timeline marks: a pre-pull cast's icon sits whole inside the lanes' padded clip
- timeline marks: a player's cast is edged PLAYER_LINE and a pet's PET_LINE, in the lanes and the Casts strips
- timeline marks: in tick mode a pet's tick is PET_LINE and a player's PLAYER_LINE in both lanes
- timeline marks: the setting written while the window is open redraws it as ticks, keeping the zoom
- timeline marks: a profile switch redraws an open window in the new profile's mode
- timeline marks: the two words on the By ability heading line switch the marks
- timeline marks: zoomed in, the icons follow the zoomed axis; a drag of the grip moves them without re-pooling

### test_compare.lua (13)

- compare: vs best, runner-up when best
- compare: session pick overrides until cleared
- compare: spells side by side, matched by spell and caster
- compare: different loadout mark
- compare: the window opens over the Results window, follows the detail and closes with it
- compare: an upgraded item is on the gear line
- compare: the gear line reads stored sets, a sample's inline gear, and one set on both says no change
- compare: Escape closes the compare first and the Results window stays
- compare: the Compare button's tooltip names the fight it compares with
- compare: this fight is yellow and the other blue, in the best and the runner-up cases alike
- compare: trinkets and consumables used by both fights, side by side
- compare: the Different loadout tooltip writes a Forever fight's talent points
- compare: the default target and the Delta read boards kept per change sequence

### test_gear.lua (6)

- gear: the stored item strings parsed for their enchant and gems
- gear: gear changed slots detected
- gear: a stored gear set and a sample's inline gear read alike through Loadouts.GearOf
- gear: the character panel's layout and its size
- gear: the window opens from the detail, marks the changes and closes with the Results window
- gear: a stand-down refuses the open, a deleted fight closes it

### test_bar_textures.lua (18)

- bar textures: the two skins under test name different bar textures
- bar textures: the HUD's spell row draws the skin's texture under Ka0s Default and Obsidian
- bar textures: the HUD's chart column draws the skin's texture under Ka0s Default and Obsidian
- bar textures: the HUD's pace bar, ahead draws the skin's texture under Ka0s Default and Obsidian
- bar textures: the HUD's pace bar, behind draws the skin's texture under Ka0s Default and Obsidian
- bar textures: the HUD's pace bar, the red shortfall draws the skin's texture under Ka0s Default and Obsidian
- bar textures: the Results table's Damage bar draws the skin's texture under Ka0s Default and Obsidian
- bar textures: the Results table's DPS bar draws the skin's texture under Ka0s Default and Obsidian
- bar textures: the detail's spell breakdown row draws the skin's texture under Ka0s Default and Obsidian
- bar textures: the detail's damage profile column draws the skin's texture under Ka0s Default and Obsidian
- bar textures: the detail's Targets bar draws the skin's texture under Ka0s Default and Obsidian
- bar textures: the compare's this-fight bar draws the skin's texture under Ka0s Default and Obsidian
- bar textures: the compare's other-fight bar draws the skin's texture under Ka0s Default and Obsidian
- bar textures: an Insights bar draws the skin's texture under Ka0s Default and Obsidian
- bar textures: a texture the player picked for the HUD's spell rows wins over the skin's
- bar textures: the Results bars keep the palette's blue in the skin's texture
- bar textures: three HUD look changes in one frame redraw the Results detail once
- bar textures: a skin switch runs HudAppearance.Changed once

### test_title_bar.lua (14)

- title bar: a second skin differs from Ka0s Default in every title-bar token
- title bar: the DPS HUD's controls, the close among them
- title bar: the Race window's controls (Retail)
- title bar: the Results window's controls, the view toggle in both views
- title bar: the compare's close, its one control
- title bar: the gear view's close, its one control
- title bar: the ability timeline's close, its one control
- header strip: the DPS HUD reads Results, Log, Race, Lock, Minimize, Settings, Close; Race off, it closes up
- header strip: the HUD's settings mark opens the settings panel and leaves the HUD up
- header strip: the Race window reads Lock, Attach, Settings, Close; settings opens Race mode (Retail)
- header strip: the Results window reads the view toggle, Minimize, Settings, Close; settings opens the panel
- header strip: the compare is a companion: the close alone, no settings mark
- header strip: the gear view is a companion: the close alone, no settings mark
- header strip: the ability timeline is a companion: the close alone, no settings mark

### test_tooltip_place.lua (22)

- tooltip seam: a body tooltip opens right of its window, level with the row, 2 px off
- tooltip seam: a body tooltip with no room on the right opens left of the window
- tooltip seam: a chrome tooltip is centered 2 px above its control, below only at the top
- tooltip seam: unreadable geometry attaches the tooltip above the element, never the cursor
- tooltip seam: the HUD and the attached Race window are one group, the HUD its main frame
- tooltip seam: an attached Race window on the HUD's left opens its row tooltips on its left
- tooltip seam: with no Race window (WoW Forever), the HUD is a group of one
- tooltip seam: a lane docked beside the other lane joins its group, so a lane icon's tooltip covers neither
- tooltip seam: the default dock (Pet under Player) is one group; a free Pet lane is its own
- tooltip sweep: every hover on every window is owned at ANCHOR_NONE and placed, never by the cursor
- tooltip surfaces: body elements open beside their window, chrome controls above themselves
- tooltip surfaces: a Race window body button opens beside the HUD and the attached Race window
- tooltip surfaces: the Insights charts place through the context's PlaceTip, beside the window
- tooltip surfaces: the Combat Sequence drawer's marks, Resume, chips and rows open beside the HUD
- tooltip surfaces: the Combat Sequence window's filter bar is chrome, above; its rows open beside it
- tooltip surfaces: a chrome chip's tooltip is centered 2 px above it on the fake screen
- tooltip surfaces: the Results Combat Sequence section's chips and rows open beside the Results window
- tooltip growth: placed once and not followed, a tooltip that grows keeps its first point
- tooltip growth: followed, a tooltip that grows past the screen re-places to the window's left
- tooltip growth: with a version 1 Tooltip copy, or no library, Style.FollowTip does nothing
- tooltip growth: the item hovers follow GameTooltip by the hovered element after placing it
- tooltip guard: the addon's own code names no cursor or corner anchor

### test_window_chrome.lua (15)

- window chrome: the footer height is the library's FOOTER.HEIGHT, 24
- window chrome: the DPS HUD's footer is W.Footer, the content FOOTER.HEIGHT + 8 above the bottom
- window chrome: the HUD footer's right line clears the grip while the grip shows
- window chrome: the Results footer is W.Footer with the grip's corner, the body over it
- window chrome: the Race window's footer is W.Footer, the content FOOTER.HEIGHT + 8 above the bottom
- window chrome: the HUD's strip is docked under the title bar, the content below it
- window chrome: the HUD's sim strip is docked under the title bar too
- window chrome: the Results strip sits under the title bar, above the tabs, which move down
- window chrome: the Results window draws no line under its tabs
- window chrome: the Race window's test strip docks under its title bar for the sample race, the body below it
- window chrome: a sim race-* scenario docks the Race window's sim strip, never the test strip
- window chrome: the detached Combat Sequence's strips stay under the title bar with a stale Show title bar off
- window chrome: with no library the footers are the bare stand-in, FOOTER_HEIGHT (24) tall
- window chrome: with no library the HUD and Results titles carry the test word, no strip
- window chrome: with no library the Race window's title carries the sample word, no strip

### test_minimize.lua (19)

- minimize characterization: the DPS HUD shows its body, footer and grip at its one static height
- minimize characterization: the Results window shows its tabs, body, footer and grip at its saved size
- minimize characterization: the detached Combat Sequence shows its body, footer and grip, its timer running
- minimize characterization: the Race window, attached, shows its body at the DPS HUD's height (Retail)
- minimize: the DPS HUD's mark sits inward of Settings, the stock face, and folds the HUD to its title band
- minimize: the DPS HUD keeps the grip hidden expanded while locked
- minimize: the docked Combat Sequence drawer hides with the HUD's body and its repaint stops
- minimize: a profile stored folded opens folded; one with no key opens expanded
- minimize: no adopting window hosts a secure child, so each folds in combat
- minimize: the Race window follows the DPS HUD while attached; its own mark hides (Retail)
- minimize: the detached Race window folds on its own, its size and place never written (Retail)
- minimize: the Results window folds to its band; its saved size, place and view stay
- minimize: the Results view arrow's tooltips say Hide and Show the detail, never fold
- minimize: the detached Combat Sequence folds; its timer stops, the log stays open and its size is kept
- minimize: a folded window in test mode hides its strip and the fold's marker names the mode
- minimize: folded, each window's marker names its mode, TEST in test mode and SIM in a sim
- minimize: folded with Show title off, the fold's marker still names the mode
- minimize: the fold's marker wears the strip's color, amber in test mode and cyan in a sim
- minimize: the Fight Timeline companion carries no minimize mark (ruling D7)

### test_grip_lock.lua (8)

- grip lock characterization: each lockable window's grip hides while locked and refuses a press
- grip lock characterization: a fold and expand while locked keeps each grip hidden
- grip lock characterization: locked while hidden, each window shows with no grip
- grip lock: each lockable window's grip answers the lock itself (isLocked), and Sync re-hides it
- grip lock: the Combat Sequence's own lock hides its grip through the library too
- grip lock: no window writes its footer's grip inset by hand; each footer follows its grip
- grip lock: the Results window has no lock, and its grip ignores it
- grip lock: Sizing hands isLocked to the library; a locked press starts no drag and the grip hides

### test_fade.lua (25)

- fade: General > Window carries the library's three rows, on, 0.2 s and 0.2 s, 0 to 1 in 0.05
- window tab: the fade rows' labels and tooltips are the library's own words
- window tab: Tool window scale is the fourth row, 0.5 to 2, default 1
- window tab: Tool window scale's tooltip names this addon's own tool windows and Master scale
- window tab: a new Tool window scale reaches the open debug console at once
- window tab: a composed row's tooltip says its default once
- fade: the fader reads the profile's Window rows, a write at once
- fade: the DPS HUD fades in, out, and a show during its fade-out turns it back
- fade: the HUD's toggle during a fade-out opens it again
- fade: the HUD hidden by General visibility comes back once it allows; the fade's Hide is not a close
- fade: Escape during the HUD's fade-in is still the player's close
- fade: the Results window fades in, out, and turns back
- fade: the detached Combat Sequence fades in, out, and turns back
- fade: the Combat Sequence hidden by General visibility keeps the log open
- fade: the Race window fades in, out, and turns back (Retail)
- fade: the compare fades in, out, and turns back
- fade: the gear view fades in, out, and turns back
- fade: the timeline fades in, out, and turns back
- fade: a cast lane fades in, out, and turns back
- fade: a lane fades in to its own opacity
- fade: a cast on a lane fading out is dropped
- fade: the HUD, the Results window and the Combat Sequence fade in to their opacity after a change
- fade: 0 s hides at once, and with the fade off windows show and hide at once
- fade: test mode fades its windows and lanes in and out, and a second /ct test inside the fade-out turns them back
- fade: a sim's windows fade in at their steps and out when it stops; Escape during the Results window's fade-in is still the player's close

### test_master.lua (8)

- master: Master controls carries General visibility, Master scale and Master opacity
- master: Master scale multiplies every window's own scale
- master: Master opacity multiplies every window's own opacity
- master: General visibility Never hides the displays and Always brings them back
- master: Only in combat and Only out of combat follow PLAYER_REGEN_*
- master: the combat events are registered only for a combat mode, and never while stood down
- master: test mode shows the displays whatever General visibility says
- master: a profile switch re-syncs the combat edges and re-applies the new profile's scale

### test_usage_edit.lua (4)

- usage edit: the pure rows, ticks and saves
- usage edit: save persists
- usage edit: never-show list hides
- usage edit: a sample fight changes in memory only

### test_usage_buffs.lua (15)

- usage buffs: the active client's seeded buffs at the start are listed under their spell IDs
- usage buffs: the other client's buffs are not listed
- usage buffs: a sealed aura ends the walk, and a buff after it never produces an entry
- usage buffs: plain food eaten at the pull lists nothing (aura up, a pre-pull cast, count dropped)
- usage buffs: Well Fed lists the food once, never its Eat aura
- usage buffs: a potion is still listed as before
- usage buffs: an Other consumable whose use spell is an Eat or Drink aura is plain food too
- usage buffs: buff food under another name lists the food once (Dirge's Increased Stamina)
- usage buffs: an item first read under sealing is asked again, so plain food stays unlisted
- usage buffs: the section and the Used column show a buff with its spell's icon and name
- usage buffs: the edit unticks a buff, keeps its row, and ticks it back as detected
- usage buffs: never show hides a buff by its spell ID, stored beside the hidden items
- usage buffs: the hidden buffs row validates and normalizes like the hidden items
- usage buffs: Compare matches a buff across two fights by its spell
- usage buffs: a CT_SCHEMA 4 record's v 1 usage still renders, its plain food left out

### test_history_page.lua (19)

- history page: six tabs, Recording filters first and New-best toast last
- history page: every history.* key, the Results window's settings and the hidden list have a row
- history page: the rows sit on their tabs, the hidden list on Usage
- history page: every row's default is the shipped one (defaults/Profile.lua is the only source)
- history page: forever: no delve/arena/mplus rows
- history page: a content row stores its kind and the filter follows
- history page: the History tab shows the stored count and size
- history page: a cold store reads counting…, and the size lands a few frames later
- history page: purge now confirm
- history page: the Usage tab draws the hidden items as the ID list
- history page: Window scale reaches the Results window and every follower
- history page: Row height reaches the Results list
- history page: the words follow options-ui-§21 and no subsection restates its tab (options-ui-§7)
- history page: the minimum length tooltip names this client's default
- history page: every tab renders without printing
- history page: the page's Defaults puts every row back and leaves the fights
- history page: /ct set reaches a history path
- history page: the keep-bests tooltip names the board's spec, a talent tree on Forever (D5, D11)
- history page: the Results window tab is Size, Behavior and Ability timeline, and Defaults names the hidden buffs

### test_flush_notes.lua (3)

- flush notes: the History page's notes keep the row gap above the controls under them
- flush notes: the Lanes page's notes keep the row gap, the linked Pet lane's note included
- flush notes: the Race mode page's notes keep the row gap (Retail)

### test_settings_words.lua (37)

- settings words: Lanes > General: every row says its default and fits its label
- settings words: Lanes > Size and position: every row says its default and fits its label
- settings words: Lanes > Icons: every row says its default and fits its label
- settings words: Lanes > Background and border: every row says its default and fits its label
- settings words: Lanes > Ticks and labels: every row says its default and fits its label
- settings words: Lanes > Visibility: every row says its default and fits its label
- settings words: DPS HUD > Behavior: every row says its default and fits its label
- settings words: DPS HUD > Layout: every row says its default and fits its label
- settings words: DPS HUD > Clock and figures: every row says its default and fits its label
- settings words: DPS HUD > Damage chart: every row says its default and fits its label
- settings words: DPS HUD > Spell rows: every row says its default and fits its label
- settings words: DPS HUD > Window: every row says its default and fits its label
- settings words: Combat Sequence > General: every row says its default and fits its label
- settings words: Combat Sequence > Docked drawer: every row says its default and fits its label
- settings words: Combat Sequence > Detached window: every row says its default and fits its label
- settings words: Combat Sequence > Order and display: every row says its default and fits its label
- settings words: Combat Sequence > What to show: every row says its default and fits its label
- settings words: Combat Sequence > Storage: every row says its default and fits its label
- settings words: Combat Sequence > Results window: every row says its default and fits its label
- settings words: History > Recording filters: every row says its default and fits its label
- settings words: History > History: every row says its default and fits its label
- settings words: History > Results window: every row says its default and fits its label
- settings words: History > New-best toast: every row says its default and fits its label
- settings words: Race mode > General: every row says its default and fits its label
- settings words: Race mode > End of the race: every row says its default and fits its label
- settings words: Race mode > Scoring rules: every row says its default and fits its label
- settings words: Race mode > Race window: every row says its default and fits its label
- settings words: Lanes: a row that needs another is gray without it
- settings words: DPS HUD: a row that needs another is gray without it
- settings words: Combat Sequence: a row that needs another is gray without it
- settings words: History: a row that needs another is gray without it
- settings words: Race mode: a row that needs another is gray without it
- settings words: Lanes: the names the review gave
- settings words: DPS HUD: the names the review gave
- settings words: Combat Sequence: the names the review gave
- settings words: History: the names the review gave
- settings words: Race mode: the names the review gave

### test_preview.lua (24)

- preview: test mode fills lanes, HUD and Results with sample strip, nothing written to db
- preview: entering combat ends test mode
- preview: refused in combat; a window the player opened stays
- preview: Reset all settings and the stand-down end test mode
- preview: Reset all settings ends test mode through the Test mode row's own set
- preview: the Test mode row set to false leaves a running sim alone and says nothing while off
- preview: one sample note is at the note limit
- preview: the sample history spans the client's content kinds (clients-§4)
- preview: a sample fight is the same each time, and its parts agree
- preview: the sample history is built once a session, and each ask gets its own copy
- preview: on WoW Forever, /ct test notree holds a fight read with no talent tree, and the footer names the hunter alone
- preview: /ct test merged holds a fight with the pet's damage folded in, its chart and pace on the merged scale
- preview: the first-run skin picker shows the HUD's sample in the skin, and its close puts it back
- preview: the first-run skin picker closed with no choice leaves the client's default skin
- preview: a sample record carries a Combat Sequence: every plan cast, and made-up buffs and debuffs
- preview: a sample sequence carries a debuff on the player, gained and lost
- preview: a long sample fight keeps the newest lines a saved fight keeps, and counts the rest
- preview: test mode's history has a sequence on every fight
- preview: test mode shows the sample sequence in the HUD drawer, and none of it reaches the real ring
- preview: test mode shows the sample sequence in the detached window too
- preview: a real fight's capture never takes a sample line
- preview: the Results window's Combat Sequence section draws a sample fight's sequence
- preview: test mode puts a strip on each free lane, and the sim its cyan one; a docked lane carries none
- preview: the detached Combat Sequence window carries the test strip, and the sim's in a sim

### test_sim.lua (23)

- sim newbest ends with New best chip
- sim short ends Not saved
- sim: behind saves under the best; first has no pace; lost is not saved
- sim: the fight is 15 s, under Retail's minimum length, and still saves
- sim short is judged by the player's own minimum length
- sim: the verb starts it through the step session, and stop ends it
- sim: combat ends it; a refused start leaves nothing on
- sim: the bare /ct sim (idle, nothing started) shows the step window
- sim: /ct sim start <scenario> shows the step window
- sim: the bare scenario word, /ct sim <scenario> shows the step window
- sim: the Master controls Sim mode box and the launcher's entry (NS.ToggleSim) shows the step window
- sim: the preview's sim start (Preview.Start, mode sim) shows the step window
- sim: the session's own start (Sim.Open without arm) shows the step window
- sim: the window's own Start, a typed start after a close and a restart show the step window
- sim: the fight plays a sample Combat Sequence as it goes, and its end leaves the real ring alone
- sim: a fight played under a folded HUD and Combat Sequence window catches up on expand
- sim: the idle window's show and hide each repaint the settings once
- sim: the window's shown edge comes from the descriptor's panel.onShown, not a wrapped ShowPanel
- sim: refused in test mode, in an instance and in a group; test mode refused during a sim
- sim: the seam wraps every Compat member: Unwrapped() is empty after load
- sim: a whole newbest session leaves CombatTrailDB byte for byte as it was
- sim: a whole session with the HUD, the Results window and the Combat Sequence folded leaves CombatTrailDB byte for byte, and the Results step opens the window folded
- sim: the stand-down stops a running session with reason standDown

### test_race_preview.lua (10)

- race preview: /ct test race holds the sample race running on the Race window and the HUD
- race preview: each state word holds its body, and in test mode switches it in place
- race preview: an unknown word prints the usage; Race mode off refuses the race word
- race preview: the idle word holds the idle body with the sample board's best and Top races
- race preview: arming a real race ends test mode and hands it the Race window
- race preview: a start during a real race is refused
- race preview: the sample card's acts never touch the real race
- race preview: the sample history holds races beside the fights, every status, kind and length
- race preview: each held state word draws under a folded Race window, its fold's marker reading TEST
- race preview: on WoW Forever there is no sample race, no race word and no race in the history

### test_sim_race.lua (17)

- sim race: race-newbest arms, races on its clock, buzzes, reads after the quiet; nothing on the bus
- sim race: the running body's Current and Checkpoints come from the sample's plan, never the meter
- sim race: race-behind reads behind the best on its board: no new best, no toast
- sim race: incomplete and died end before the buzzer, with no buzzer, and read out of combat
- sim race: race-died's sequence ends with the player's death
- sim race: a whole race-newbest session leaves CombatTrailDB byte for byte as it was
- sim race: race-flagged's late cast flags the card; race-shared has no pace
- sim race: race-sticky's wait says combat holds on, the hint shows after its delay
- sim race: the gate holds the race, the read, then the card; Stop Now reads at the combat end
- sim race: the eight follow the fight scenarios; Race mode off refuses them
- sim race: the sim window docks right of the HUD in a fight scenario (characterization)
- sim race: with the Race window up the sim window docks beside it, then back beside the HUD
- sim race: attached LEFT the Race window is left of the HUD, so the sim window docks beside the HUD
- sim race: attached TOP or BOTTOM the sim window docks beside the frame reaching further right
- sim race: the Race window's show and hide never show a hidden sim window, nor move a dragged one
- sim race: race-newbest plays to its result card under a folded HUD with the Race window attached, and under a folded detached Race window
- sim race: WoW Forever has no race scenario

### test_showcase.lua (23)

- showcase: every sample record adds up: rows to the damage, player plus pet, DPS over its length
- showcase: every WoW Forever sample spell row is one the client names; Multi-Shot is rank 1
- showcase: one fixed set, the same for every character (the sample realm, not the player's)
- showcase: the main hunter is the library's sample protagonist, Sim.Sample()[1]
- showcase: every sample name follows the convention (Sample or Mock, a fixed sample realm)
- showcase: the alt hunter and the player targets are the library's seeded crowd
- showcase: on WoW Forever every sample person is First Surname, as the client names one
- showcase: on WoW Forever every sample board is Forever content
- showcase: test mode's held lane window and each 15 s scenario show an interrupted cast
- showcase: library absent, no sample person is named, and nothing raises
- showcase: test mode's HUD agrees with itself: live DPS over the clock, the pet named, cooldown marks, the pace
- showcase: /ct test stays the HUD's alone: no toast, no call-out
- showcase: test race running: two checkpoints passed, the third next, on the best's line
- showcase: test race result: the new-best toast and NEW_BEST; both go when test mode stops
- showcase: sim race-newbest: countdown to the sample's endsAt, STOP, then NEW_BEST and the toast
- showcase: sim race-incomplete and race-died say FAILED as they end; race-behind earns nothing
- showcase: Race mode off keeps the samples' words off
- showcase: sim newbest toasts the fight (toast.fights) and says NEW_BEST on Retail; stop clears both
- showcase: a real toast outlives the samples' cleanup
- showcase: every Retail sample gear, trinket and potion id is the release season's
- showcase: every Retail sample board names the map and the encounter its IDs are
- showcase: the sample history reaches back through the 90 days kept, and its heatmap has a busy hour
- showcase: test mode's lane shows a long-cooldown cast from the start

### test_sample_names.lua (2)

- sample names: the matcher sees the convention's names and nothing else
- sample names: no Sample*/Mock* name lives outside tests/ (LibKa0s#104)

### test_real_name.lua (5)

- real name: the check sees the live DPS HUD's footer, which names the player
- real name: test mode draws no real name in any view, the Test toast included
- real name: test mode's notree state draws no real name (WoW Forever)
- real name: test mode's sample race draws no real name in any state (Retail)
- real name: every sim scenario draws no real name, through its card and the Results window

### test_bindings.lua (14)

- bindings: NS.BINDINGS is the bindings file's order, Show window first, each with a tooltip
- bindings: this client's bindings file is the addon's own category, no header, no default, labeled
- bindings: the pair in step: Bindings_Mainline.xml is Bindings.xml with the Race key after Results
- bindings: on WoW Forever no Race key: no button, no row, no label
- bindings: the Race key runs /ct race toggle's handler (Retail)
- bindings: the General page ends in the Keybindings tab, after Master controls
- bindings: the tab's rows are NS.BINDINGS in order, labeled as the client labels them
- bindings: a key bound in the tab is the client's key
- bindings: each button is plain, named, hidden and down-edge only
- bindings: the HUD key runs the launcher's Show window handler
- bindings: the Results key shows and hides the Results window
- bindings: the lanes key turns the lanes off and back on as they were
- bindings: stood down, each key answers the refusal line and changes nothing
- bindings: the General Defaults tooltip says it leaves key bindings alone

### test_diagnostics.lua (11)

- diagnostics: the report carries every section of this addon's own
- diagnostics: the fight section names the Combat Sequence's capture and the events the client refused
- diagnostics: the fight section prints the Combat Sequence's aura tally
- diagnostics: a setting off its default is listed with its default
- diagnostics: test mode shows in the preview line
- diagnostics: Retail's race section names the race, the pending races, the boards and its windows
- diagnostics: the race line counts a real race's pending slot while it runs, then its race board
- diagnostics: test mode's held sample race shows in the preview and race lines
- diagnostics: stood down, the runtime sections say so and the stored ones still print
- diagnostics: the report arms no timer and registers no event
- diagnostics: a rejected event is listed

### test_debug_coverage.lua (23)

- debug coverage: DC-1 no debug call builds its text before the console's gate
- debug coverage: DC-1 a secret error from the client is logged as <secret>
- debug coverage: DC-18 a meter or identity call that raises is one line for each different error
- debug coverage: DC-2 an upgraded store says its versions once logging is on, a current or new one says nothing
- debug coverage: DC-3 a deleted profile is one line
- debug coverage: DC-4 the fights a login purges are said once logging is on, once
- debug coverage: DC-4 a login purge that waits says so once, and its lines are held too
- debug coverage: DC-4 the purge names a fight, a sim, and what /ct purge found
- debug coverage: DC-5 a fight deleted, its note and its used items edited are a line each, never the note's words
- debug coverage: DC-8 a fight the filters stop names the filter and its value
- debug coverage: DC-11 enemies that could not be read say why, once a session, and a good read says nothing
- debug coverage: DC-6 a hidden lane says which rule hid it, on change, and so does the report
- debug coverage: DC-19 the lanes' sync says which lanes are on, and only when that changes
- debug coverage: DC-7 a fight that finds the HUD closed says which rule keeps it so
- debug coverage: DC-7 each open and close of the HUD is one line with its cause
- debug coverage: DC-17 the report says the list's view, what opened and closed the HUD, and why the meter is off
- debug coverage: DC-9 combat's end, an encounter's end and a parked fight are one line each
- debug coverage: DC-10 a pet's own source is named by its creature number
- debug coverage: DC-13 a race's quiet ends say what happened
- debug coverage: DC-12 a stored fight or race with no toast says why
- debug coverage: DC-14 a lane's ignore list writes a line for each change
- debug coverage: DC-15 test mode, the sim and a share say what refused them
- debug coverage: DC-16 the skin picker held, shown and closed are one line each

### test_skin_surfaces.lua (5)

- skin surfaces: every window has a declared surface
- skin surfaces: the runner hands the kit this declaration
- skin surfaces: every lane companion is a row on the Lanes page, on by default
- skin surfaces: the lane label's Font flags lead with From skin, its default
- skin surfaces: each declared companion is a bool schema row

### test_skin_escape.lua (5)

- skin escape: with the library, NS.SkinEscape is the facade's Skin.Escape
- skin escape: the library-absent stub writes the library's wrapped shape
- skin escape: a token the skin leaves alone answers the bare text on both loads
- skin escape: the row menu's Delete is Skin.Escape of sem.danger
- skin escape: a fight group header's count is Skin.Escape of text.disabled

### test_docs.lua (15)

- docs: README opens on its H1 and keeps the canonical section order
- docs: README badge row tracks the TOC and the case inventory
- docs: README names every slash verb
- docs: README carries the fixed bug-report body and the first version row
- docs: README has no numbered list, no placeholder, no logo and no library list
- docs: the root holds README, CLAUDE and DEPENDENCIES, and no CHANGELOG or TODO
- docs: every doc CLAUDE.md and DEPENDENCIES.md point at exists
- docs: ARCHITECTURE carries the ten mandated sections and the over-cap census under the register
- docs: ARCHITECTURE carries the per-client feature table
- docs: every TOC file is in the module map and the hub
- docs: every bus message and slash verb is documented
- docs: settings-panel.md has a Row | Key line for every drawn schema row
- docs: the Documentation map registers every doc under docs/, each once, each on disk
- docs: every smoke check names its client
- docs: the smoke suite carries the in-game verification list and the probe steps

### test_eol.lua (2)

- eol: every tracked file carries the terminator .gitattributes declares for it
- eol: .gitattributes is line-endings-§5's canonical body for this repo kind

### test_prose.lua (16)

- prose: no authored file carries a British spelling from localization-§5's published list
- prose: the gate carries localization-§5's two lists whole, and nothing of its own
- prose self-test: the carve-out suppresses the named generated folder, and only it
- prose self-test: a path the carve-out does not name is not covered by one that looks like it
- prose self-test: a carve-out that is not a set of path strings is a failure, not a silence
- prose self-test: a TOC's file lines are read as paths, and its directives and comments are not
- prose self-test: a .pkgmeta's ignore block is read, and the keys around it are not
- prose self-test: an ignore entry covers a path exactly, by folder, and by wildcard
- prose self-test: the carve-out admits a generated dump and refuses a file the TOC loads
- prose self-test: a waiver-file exclusion meets the same two refusals as the carve-out
- prose self-test: each list is refused on the matching rule its own scan uses
- prose self-test: the scan and the refusals read the added exclusions through one reader
- prose self-test: a narrowing is refused by what it suppresses, not by how it is written
- prose self-test: the disclosure names what each entry suppressed, and says when it is bounded
- prose self-test: the seed-research, test-sim and settings-rework bundles are skipped, docs/testing.md is not
- prose self-test: a malformed waived is a failure, not a silence

### test_layout_cap.lua (13)

- layoutcap: every authored file over the 1500-line cap is named in the census
- layoutcap: no census row outlives the breach it records
- layoutcap: every over-cap census row carries one of layout-§1's three terminal states
- layoutcap: the census and the exempt set agree about which paths were exempted
- layoutcap: an empty census is written as a result rather than left standing empty
- layoutcap self-test: the parser reads the census nested under the register, and stops there
- layoutcap self-test: a census outside its register, or at the wrong level, is not read
- layoutcap self-test: an over-cap file missing from the census is reported, and an exempt one is not
- layoutcap self-test: a census row that outlives its breach is reported
- layoutcap self-test: an over-cap row that names no terminal state is reported
- layoutcap self-test: the census and the exempt set are held to naming the same paths
- layoutcap self-test: a census that states nothing is told apart from one that states none
- layoutcap self-test: the exempt set takes folders as well as paths

### test_lizard_sighted.lua (9)

- lizard sighted: every hazard lizard loses a function over is neutralized
- lizard sighted: fields, strings, comments and look-alike names come through unchanged
- lizard sighted: a method definition is rewritten to its dot form with self
- lizard sighted: no line is added or removed, CRLF included
- lizard sighted: a multi-line loop header keeps its line count
- lizard sighted: countFunctions counts the keyword, not strings, comments or longer names
- lizard sighted: listedCounts reads the per-file table, once per file
- lizard sighted: parity names every file whose counts differ, and only those
- lizard sighted: lizard lists every function of a hazard fixture once it is sanitized

### test_client_globals.lua (3)

- client globals: no call of a global a client lacks
- client globals: every allowlist row has a reason and a finding to excuse
- client globals: the check is falsifiable, a planted bare call is flagged for both clients

### test_toc_paths.lua (2)

- toc paths: every core/modules/settings path a TOC comment names exists
- toc paths: the check is falsifiable, a planted stale path fails and a live one passes

### test_diagnostics_contract.lua (9)

- diagnostics contract: both forms run the report
- diagnostics contract: the debug word is matched in any case
- diagnostics contract: both markers carry the brand and the end counts the report
- diagnostics contract: the report appends after what the console already holds
- diagnostics contract: the report lands with logging off and turns it on for the session
- diagnostics contract: an addon that opts out lands the report and leaves logging off (skipped: this addon keeps the default (Kit.diagnostics.enablesLogging is not false), so its report turns logging on; the case above holds it)
- diagnostics contract: with logging already on, the report writes no second enable line
- diagnostics contract: both forms run while the addon is disabled
- diagnostics contract: no other name runs the report

### test_skin_switch.lua (71)

- skin switch: the check is falsifiable, a surface that redraws a literal is reported
- skin switch: the check is falsifiable, a bar whose texture never moves is reported
- skin switch: the HUD's window shell changes
- skin switch: the HUD's window shell changes with the Scope ignored
- skin switch: the HUD's footer changes
- skin switch: the HUD's footer changes with the Scope ignored
- skin switch: the HUD's test strip changes
- skin switch: the HUD's test strip changes with the Scope ignored
- skin switch: the live figures' text changes
- skin switch: the target line changes
- skin switch: the target line changes with the Scope ignored
- skin switch: the fight clock changes
- skin switch: a damage chart column changes
- skin switch: a damage chart column changes with the Scope ignored
- skin switch: a spell row's bar changes
- skin switch: a spell row's bar changes with the Scope ignored
- skin switch: the pace bar's ahead half changes
- skin switch: the pace bar's ahead half changes with the Scope ignored
- skin switch: the damage chart's pace line changes
- skin switch: a spell row's paw changes
- skin switch: a spell row's paw changes with the Scope ignored
- skin switch: the Results window's shell changes
- skin switch: the Results window's shell changes with the Scope ignored
- skin switch: the Results footer changes
- skin switch: the Results footer changes with the Scope ignored
- skin switch: the Results test strip changes
- skin switch: the Results test strip changes with the Scope ignored
- skin switch: the fight detail's name changes
- skin switch: the fight detail's name changes with the Scope ignored
- skin switch: the fight detail's Delete button changes
- skin switch: the fight detail's Delete button changes with the Scope ignored
- skin switch: a Results row's Damage bar changes
- skin switch: a Results row's Damage bar changes with the Scope ignored
- skin switch: an Insights bar changes
- skin switch: an Insights bar changes with the Scope ignored
- skin switch: the ability timeline's shell changes
- skin switch: the ability timeline's shell changes with the Scope ignored
- skin switch: the dim cover changes
- skin switch: the dim cover changes with the Scope ignored
- skin switch: the compare's shell changes
- skin switch: the compare's shell changes with the Scope ignored
- skin switch: the compare's spell header changes
- skin switch: the compare's spell header changes with the Scope ignored
- skin switch: the compare's usage heading changes
- skin switch: the compare's usage heading changes with the Scope ignored
- skin switch: a compare row's bar changes
- skin switch: a compare row's bar changes with the Scope ignored
- skin switch: the gear view's shell changes
- skin switch: the gear view's shell changes with the Scope ignored
- skin switch: the gear view's legend changes
- skin switch: a lane's background changes
- skin switch: a lane's label changes
- skin switch: a lane icon's border changes
- skin switch: an interrupted cast's mark changes
- skin switch: an interrupted cast's mark changes with the Scope ignored
- skin switch: a lane's edit overlay changes
- skin switch: a lane's edit overlay changes with the Scope ignored
- skin switch: a lane icon's count changes
- skin switch: a lane icon's count changes with the Scope ignored
- skin switch: a lane's GCD tick changes
- skin switch: a lane's now line changes
- skin switch: the Race window's shell changes
- skin switch: the Race window's shell changes with the Scope ignored
- skin switch: the Race window's footer changes
- skin switch: the Race window's footer changes with the Scope ignored
- skin switch: the Race window's target card changes
- skin switch: the Race window's target card changes with the Scope ignored
- skin switch: the Race window's Arm Race button changes
- skin switch: the Race window's Arm Race button changes with the Scope ignored
- skin switch: the Race window's time bar changes
- skin switch: the Race window's time bar changes with the Scope ignored

### test_skin_values.lua (3)

- skin values: every host row carries its file, substring, why and a cause id or kit row category
- skin values: no typed value outside the kit's categories and the host's rows
- skin values: the check is falsifiable, a planted value of each shape is reported

### test_foreverdb_loads.lua (3)

- foreverdb loads: no addon code loads ForeverDB, ForeverDB_Full or ForeverDB_Locales itself
- foreverdb loads: every allowlist row has a path, a reason and a load to excuse
- foreverdb loads: the check is falsifiable, a planted load is flagged and a comment is not

## Totals

| Suite | Cases |
|-------|------:|
| test_load.lua | 26 |
| test_loadorder.lua | 5 |
| test_locale.lua | 7 |
| test_vendor_sync.lua | 3 |
| test_settings.lua | 19 |
| test_flow_report.lua | 1 |
| test_confirm_combat.lua | 4 |
| test_disabled.lua | 18 |
| test_surface_parity.lua | 21 |
| test_slash.lua | 24 |
| test_lane_casts.lua | 33 |
| test_lane_layout.lua | 13 |
| test_lane_render.lua | 43 |
| test_icon_crop.lua | 8 |
| test_lane_anchor.lua | 34 |
| test_lane_visibility.lua | 30 |
| test_lanes_page.lua | 29 |
| test_probe.lua | 35 |
| test_meter.lua | 50 |
| test_format.lua | 25 |
| test_fight.lua | 36 |
| test_identity.lua | 48 |
| test_dummies.lua | 30 |
| test_cast_codec.lua | 7 |
| test_casts.lua | 17 |
| test_combat_log.lua | 40 |
| test_usage.lua | 11 |
| test_stats.lua | 9 |
| test_loadouts.lua | 22 |
| test_filters.lua | 12 |
| test_bests.lua | 21 |
| test_retention.lua | 25 |
| test_record.lua | 18 |
| test_race_record.lua | 16 |
| test_race_scoring.lua | 20 |
| test_late_ignore.lua | 12 |
| test_buff_seeds.lua | 5 |
| test_race.lua | 60 |
| test_race_resume.lua | 26 |
| test_race_settings.lua | 26 |
| test_report_verbs.lua | 12 |
| test_autoarm.lua | 41 |
| test_race_window.lua | 54 |
| test_race_window_board.lua | 27 |
| test_race_clock.lua | 13 |
| test_perf_nesting.lua | 5 |
| test_countdown.lua | 43 |
| test_callout_settings.lua | 19 |
| test_toast.lua | 22 |
| test_slices.lua | 19 |
| test_hud_states.lua | 32 |
| test_hud_pace.lua | 12 |
| test_hud_chart.lua | 12 |
| test_hud_breakdown.lua | 18 |
| test_hud_appearance.lua | 9 |
| test_figure_boxes.lua | 7 |
| test_hud_page.lua | 15 |
| test_hud_layout.lua | 9 |
| test_hud_sizing.lua | 17 |
| test_hud_static.lua | 20 |
| test_hud_idle_layout.lua | 7 |
| test_hud_race_button.lua | 31 |
| test_log_table.lua | 36 |
| test_log_window.lua | 19 |
| test_log_page.lua | 17 |
| test_sizing.lua | 7 |
| test_results_table.lua | 54 |
| test_results_detail.lua | 21 |
| test_results_log.lua | 19 |
| test_target_level.lua | 12 |
| test_results_sections.lua | 5 |
| test_results_races.lua | 27 |
| test_insights_data.lua | 18 |
| test_insights.lua | 35 |
| test_share.lua | 17 |
| test_timeline.lua | 19 |
| test_timeline_marks.lua | 11 |
| test_compare.lua | 13 |
| test_gear.lua | 6 |
| test_bar_textures.lua | 18 |
| test_title_bar.lua | 14 |
| test_tooltip_place.lua | 22 |
| test_window_chrome.lua | 15 |
| test_minimize.lua | 19 |
| test_grip_lock.lua | 8 |
| test_fade.lua | 25 |
| test_master.lua | 8 |
| test_usage_edit.lua | 4 |
| test_usage_buffs.lua | 15 |
| test_history_page.lua | 19 |
| test_flush_notes.lua | 3 |
| test_settings_words.lua | 37 |
| test_preview.lua | 24 |
| test_sim.lua | 23 |
| test_race_preview.lua | 10 |
| test_sim_race.lua | 17 |
| test_showcase.lua | 23 |
| test_sample_names.lua | 2 |
| test_real_name.lua | 5 |
| test_bindings.lua | 14 |
| test_diagnostics.lua | 11 |
| test_debug_coverage.lua | 23 |
| test_skin_surfaces.lua | 5 |
| test_skin_escape.lua | 5 |
| test_docs.lua | 15 |
| test_eol.lua | 2 |
| test_prose.lua | 16 |
| test_layout_cap.lua | 13 |
| test_lizard_sighted.lua | 9 |
| test_client_globals.lua | 3 |
| test_toc_paths.lua | 2 |
| test_diagnostics_contract.lua | 8 |
| test_skin_switch.lua | 71 |
| test_skin_values.lua | 3 |
| test_foreverdb_loads.lua | 3 |
| Skipped | 1 |
| **Total** | **2183** |
