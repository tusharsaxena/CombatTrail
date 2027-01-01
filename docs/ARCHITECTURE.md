# Ka0s Combat Trail — architecture

The engineer-context hub (documentation-§3). Each section summarizes and links its topic doc; the
design is [`superpowers/specs/2026-11-10-combat-trail-design.md`](superpowers/specs/2026-11-10-combat-trail-design.md)
(cited below as "spec §N") and the build order is
[`superpowers/plans/2026-11-10-combat-trail-v0.1.0.md`](superpowers/plans/2026-11-10-combat-trail-v0.1.0.md); the first
in-game feedback batch is [`superpowers/plans/2026-11-10-combat-trail-v0.2-feedback.md`](superpowers/plans/2026-11-10-combat-trail-v0.2-feedback.md)
(cited as "v0.2 plan" or "v0.2 Task N").

## Overview

An Ace3 addon in the Ka0s modular layout (`core/ defaults/ modules/ settings/ locales/`), built on
the vendored LibKa0s (the provenance line is in root `CLAUDE.md`). It does three things, and on
Retail a fourth:

- **The trail.** Two fixed cast lanes, Player and Pet, fed by `UNIT_SPELLCAST_*` for `player` and
  `pet` (spec §4).
- **The live HUD.** A DPS window on every fight, fed only by `C_DamageMeter` (spec §6).
- **The history.** Every fight that passes the recording filters stored account-wide in
  `CombatTrailDB.global.fights`, read back by the Results window, the timeline, the compare and the
  gear view (spec §5, §7).
- **Race mode (Retail).** DPS Race, retired as an addon and rebuilt here: a fight on a training dummy
  timed against a set length, with its own Race window, a spoken center countdown and buzzer, race boards and a
  `race` part on the fight record (the Race mode spec,
  [`superpowers/specs/2026-11-11-race-mode-design.md`](superpowers/specs/2026-11-11-race-mode-design.md),
  and its plan, [`superpowers/plans/2026-11-11-race-mode.md`](superpowers/plans/2026-11-11-race-mode.md),
  whose rulings are cited as "ruling Xn"). A race is a Combat Trail fight that happens to be timed:
  `Race` rides the fight pipeline and `Recorder` saves it. The Race window's redesign, which makes the
  DPS HUD and the Race window one panel near a dummy, is
  [`superpowers/plans/2026-11-13-race-window-redesign.md`](superpowers/plans/2026-11-13-race-window-redesign.md)
  (its rulings cited as "ruling On"). The center countdown runs on LibKa0s-Callout-1.0; its adoption is
  [`superpowers/plans/2026-11-13-callout-adoption.md`](superpowers/plans/2026-11-13-callout-adoption.md).

Core, meter, HUD and Results code is adapted from DPS Race @045f479 with every race concept removed;
Race mode then ports DPS Race @f8078c7's race layer back on top of it. The lanes are new code grown
from the owner's CastTrail. One codebase serves **Retail and WoW Forever** (`## Interface: 120107,
16001`); every client check goes through `NS.Compat` (clients-§3).

### Per-client features (clients-§4)

A feature a client cannot have is **absent** there: no row, no menu entry, no filter, no stored key.

| Feature | Retail | WoW Forever |
|---|---|---|
| Delves (lane visibility, the delve tier on the board key, the recording filter) | present | absent |
| Arenas (lane visibility, the recording filter) | present | absent |
| Mythic+ (the keystone level on the board key, the recording filter) | present | absent |
| Vehicles and pet battles (lane visibility's "Hide when" rows and their events) | present | absent |
| Training dummies (Identity's dummy content) | the measured seed in `defaults/Dummies.lua`, plus the player's own list (`modules/Dummies.lua`, History > Training dummies, `/ct dummy`) | no seed, empty by decision until one is measured; the player's own list works as on Retail |
| Ignore and buff seeds (`defaults/IgnoreSeeds.lua`; `defaults/BuffSeeds.lua`: the Used column's buffs, the Well Fed auras, the Food & Drink subclass) | its own lists, picked once; the buff lists derived from the Retail build | its own lists, picked once (the same ignore IDs today); the buff lists derived from the WoW Forever build, Camp Benefits and Might of Stormwind among them |
| Default skin | Ka0s Default | WoW Forever |
| Recording filters' default minimum length (`history.minLength`) | 30 s | 15 s (Race mode spec §3) |
| Spec in Results (the column's second icon, the dropdown, the Spec grouping, the bests' board, the Share line) | the specialization | the predominant talent tree (most points, a tie to the first) stands in, worded "talent tree" (v0.2 plan A4, D5 and D11); none with no points or no talent API, so the class icon never shows twice |
| The talent-tree section of `/ct probe` | absent | every talent API's answer and the tree picked |
| Race mode's engine (`modules/Race.lua`: its bus receivers and `Race.Arm`; `modules/RaceWatchers.lua`: its events), gated with `NS.Compat.ForClient({ "retail" })` | present | absent: `Race.Arm` refuses (`"client"`), nothing registers; a saved race still lists and re-scores (`modules/LateIgnore.lua`, both clients) |
| The Race mode page (`settings/Race.lua`: the page declared `clients = { "retail" }`, its rows registered on Retail only and each declared retail; the keys `race.enabled`, `autoShow`, `autoShowHud`, `autoArm`, `clock`, the countdown's and the buzzer's and `raceWindow` built under `ForClient` in `defaults/Profile.lua`; the call-out's `callout.*` rows, the instance's `SchemaRows("callout.", { texts = false })` (no stock-text or mute row: the words are the addon's), registered and seeded into `profile.callout` by `settings/Race.lua` on Retail alone, drawn as the page's one Callout tab (a Preview block over the Look and Sound side tabs) by the library's settings section, and `callout.point` in the schema's `writeThrough` on Retail alone, schema.md) | present | absent: no page, no row, no stored key, no `callout` table |
| The `/ct race` verb (`settings/Slash.lua`: the triple declared `clients = { "retail" }`, gated by the library and, degraded, by the stub and `NS.RunVerb`) | present | absent: not in the help, typing it is an unknown verb |
| Auto-show and auto-arm (`modules/AutoArm.lua`: its bus receivers under `ForClient`, its events only while `NS.RaceMode.On()`): near a training dummy the Race window opens, and the DPS HUD with it (either `race.autoShow` or `race.autoShowHud` on: the Race window never stands without the HUD); a Race window the player opens while that dummy session is live is tied to it (`AutoArm.InSession`), so walking away closes it and the next session opens it again | present | absent: nothing registers, the HUD never opens for a dummy |
| The Race window (`modules/RaceWindow.lua`, `RaceWindow_States.lua`, `RaceWindow_Best.lua`, `RaceWindow_Board.lua`: each returns at once off Retail, so `NS.RaceWindow` is nil): an extension of the DPS HUD, never on screen while the HUD is hidden (`RaceWindow.IsShown` asks `Hud.IsShown`, and every `Hud.Refresh` ends in `RaceWindow.FollowHud`), hiding with the HUD still wanted and back with it, its every open opening the HUD first, and the HUD never fading while a race holds it (race window redesign plan W29); docked flush beside the DPS HUD, at its height on the left or right (`raceWindow.matchHud`), and sized by its grip while unlocked (`raceWindow.width`, `raceWindow.height`); its screens carry no full pace bar (the HUD's is the race's) and draw stored records and the race clock, plus one live figure, the player's damage (*Current*) beside the best's on the running screen and in the Stop! and waiting screens' Checkpoints (the DPS HUD's last read, `Hud.LiveDamage`), as text and on two thin mini pace bars | present | absent: nothing loads, the toggle refuses |
| The DPS HUD's Race button (the flag on its title bar, Open Iconic's `flag`, each header icon cropped and scaled to one size by `Style.FitControlArt`, between the Combat Sequence mark and Lock (Results, Combat Sequence, Race, Lock, Minimize, Settings, Close), in the skin's link color only under the pointer like every title-bar control; `modules/Hud_Chrome.lua` builds it under `ForClient`) | present while Race mode is on | absent: not built, the title bar keeps Results, Combat Sequence, Lock, Minimize, Settings and Close |
| The *Toggle Race window* key binding (`Bindings_Mainline.xml`, Retail's bindings file; the button `CombatTrailToggleRace`, its `NS.BINDINGS` row and its label built under `ForClient` in `core/LauncherSetup.lua`) | present, after *Toggle Results window* | absent: `Bindings.xml` keeps the three shared keys, no button, no row |
| The race beat (`modules/RaceClock.lua`, returns at once off Retail): one AceTimer at `Hud.RefreshInterval()` (1 / `hud.refreshRate`, default 0.1 s) while a race runs or stops; each fire calls `Hud.OnRaceClock()` (one meter read and the HUD's whole redraw), then sends `RACE_CLOCK`, on which the Race window redraws from that same read; outside a race the HUD's own beat (`Hud.SyncBeat`) at the same rate | present | absent: the HUD is always on its own beat (`hud.refreshRate`, both clients) |
| The race's countdown and buzzer (`modules/Countdown.lua`, returns at once off Retail) on the addon's one center call-out, `NS.Callout` (LibKa0s-Callout-1.0 through the `core/CalloutSetup.lua` seam, which loads on both clients and answers `NS.CalloutStub` without the library): the last `race.finalCountdown` seconds as big numbers counted to `RaceClock.EndsAt()`, the same endsAt the Race window's countdown reads, each new number running one race beat at once (`RaceClock.Kick`), the last five spoken in a shipped voice pack (eight, Arena John the default), STOP at the buzzer, FAILED as a race ends before its buzzer and NEW_BEST at a new best's result (callout plan row C9: `Countdown.EndWord` and `Countdown.ResultWord`, the one rule the samples ask too); every write the call-out makes (its settings, colors, the drag's point, Reset position) goes through `NS.SetByPath` under `callout.` (the library's host write route, Callout 4.5 since LibKa0s v1.102.0); and its chat lines on the arm and at the result (`modules/Share.lua`'s receivers under `ForClient`) | present | absent: nothing loads or registers, no `NS.Callout`; the seam's file loads and builds nothing; a saved race still shares |
| The new-best toast (`modules/BestToast.lua`, History > New-best toast) | a fight's (`toast.fights`) and a race's (`toast.races`) | a fight's only: no `toast.races` key, row or receiver |
| Races in the Results window (`modules/Results_Races.lua`, `Results_RaceDetail.lua`: the Fights / Races / All filter, the race filters, the race groupings, a race row's length and flag chips, the detail's Timing and Flags, the late-cast right-click, `/ct results races`; each asks `NS.ResultsRaces.On()`, `ForClient({ "retail" })`) | present, whether Race mode is on or off (the filter reads the record) | absent: a saved race lists as a fight, with its race DPS, score and time raced, and no race control |
| The Insights tab (`modules/Results_Insights.lua`, `Results_InsightsData.lua`, `/ct results insights`): the cards, DPS Progression, the board tabs with Spec Comparison and Consistency, By Character, By Character x Content, When You Fight (the week by hour, CT-169), Recent New Bests over every saved fight | present, plus the Fights / Races / All filter, Clean only and Include incomplete, the Clean races card, and under Races the race length and dummy kind filters and the race-only sections (Races By Character x Length, Late Casts, Races Per Day, Damage Tail After The Buzzer; ruling X12) | present with no race control: a saved race counts as a fight, with its race DPS |
| The DPS HUD opening for a race whatever `hud.show`, `hud.instancesOnly` and `general.hudInCombat` say (ruling X7) | present | absent: there is no race |
| Race mode's samples (`modules/MockRaces.lua`, `RaceSample.lua`, `SimRace.lua`: each returns at once off Retail): `/ct test race [idle\|armed\|running\|result]`, the sim's eight `race-` scenarios, and the `race` section of `/ct diagnostics` | present | absent: `test race` is plain `test`, the sim lists no race scenario, the report has no race section |
| The samples' alerts (callout plan row C6): the new-best toast for a sim fight's new best (`toast.fights`), and on Retail the toast's preview on `/ct test race result` and a sim race's new best (`toast.races`), with the call-out's words a sample earns by a real race's rule (`Countdown.SampleSay` of `Countdown.EndWord` / `ResultWord`: NEW_BEST, FAILED; Race mode on), each sample word, a sample race's numbers and its STOP carrying the mode's tag, TEST or SIM, on the call-out's tag line (`Preview.ModeTag`, LibKa0s-Callout-1.0 minor 8, preview-mode; the samples' new-best toasts lead their title line with the same tag), all taken down by the preview's stop and switch (`Countdown.EndSample`, `BestToast.EndSample`) | present | the sim fight's toast only: no call-out, no race |
| Sample history (test mode and the sim; the main hunter is `Sim.Sample()[1]` for the client, the alt and the player targets the library's seeded `Sim.SampleCrowd`, LibKa0s#87, #104, data-flow.md §5) | 51 fights and 16 races | 32 fights (no Mythic+, delve, arena, dummy or Mythic raid boards) |
| The DPS HUD's live Pet figure (`Meter.ReadLive`; `Meter.FOLDS_PET` is `NS.Compat.IsForever()`) | the pet's own meter source; no Pet row until that source has rows | the meter folds the pet into the player's source, so the figure is split out of the player's rows by the after-combat rule (a creature name, else the cast set) when every value it reads is plain, and the main Damage and DPS are then the player's part, as on Retail; with any of them secret the Pet row shows a dash and the main figures stay merged; the row is up whenever a pet is out (callout plan row C7) |
| Everything else (lanes, HUD, Results, probe, sim) | present | present |

Race mode has no launcher entry: LibKa0s-Launcher's menu is fixed (launcher-§2), so the minimap menu
stays Enabled, Locked, Test mode, Sim mode, Show window and the skin picker (ruling X17), a dropped spec item and not a
deviation. It has one key binding, *Toggle Race window*, on Retail only (the owner's decision of
2026-11-13, superseding ruling X18's deferral): one static `Bindings.xml` would show it on WoW Forever
(clients-§4), so Retail reads its own `Bindings_Mainline.xml` (the three shared keys plus the Race key
after Results) and WoW Forever reads `Bindings.xml` (the three), and `core/LauncherSetup.lua` builds the
Race key's button, its `NS.BINDINGS` row and its label under `ForClient({ "retail" })`. The per-flavor
file is a documented deviation (below). `/ct race show`, `/ct race toggle` and `/ct race arm` work in a
macro too.

### Secret-value invariants (spec §3)

- `core/Secrets.lua` is the only file that inspects a value that may be secret; everything else asks
  `NS.Secrets` (`IsSecret`, `IsPresent`, `PlainNumber`, `PlainString`, `CanAccessTable`, `SafeIterate`).
  A client answer that may itself be secret, such as a formatter's secret string, is tested for
  presence with `Secrets.IsPresent`, never compared to nil (v0.2 Task F1a).
- `modules/Meter.lua` is the only reader of `C_DamageMeter` (the probe reads it raw through
  `Meter.Api` / `Meter.Call`). In combat its live read is opaque and goes only into C-side widgets:
  `StatusBar:SetMinMaxValues/SetValue`, `SetTexture`, and the secret-safe number formatter.
- No arithmetic, comparison, truth test, `tostring` or table key on a value that may be secret. A
  secret spell ID or castGUID still pushes a lane icon (through the texture) and skips the dedupe.
- Nothing secret is persisted. A record's fields come from the after-combat plain read; a field that
  came back secret is left absent. The in-combat damage curve (`modules/Slices.lua`) lives in memory
  for the session only.
- `COMBAT_LOG_EVENT_UNFILTERED` is never registered (protected for addons on both clients), nor is `UNIT_COMBAT` (CSEQ-1).
- No geometry is read back off a frame that has displayed a meter value: every layout is worked out
  from configuration and plain counts. The one exception is the DPS HUD's shell frame, which never
  displays a value itself: its anchor (`GetPoint`), `GetLeft` and `GetTop` (to re-anchor it on its top
  left) are read after a drag, each only as a plain number, the grip's sizes are the ones `OnSizeChanged`
  hands the shell, and its height is `Hud.FixedHeight()`, from the configuration (feedback item 12).
- The live folded pet split (WoW Forever, `Meter.ReadLive`'s `liveFolded`, callout plan row C7) is the
  one live read that does arithmetic, and only on values `NS.Secrets` proved plain first: each row's
  `creatureName` (`IsSealed`, then `NamesCreature`), the spell ID the cast set is asked of
  (`PlainNumber`), every pet row's amount and rate and the player's total and rate. One value that is
  not plain, or a row (or the row list) the live part had to skip (its plain `sealedRows` flag), ends
  it before any number is touched: the pet part stays nil, the player's part stays the merged opaque
  figure and, with a pet out, the plain flag `petDash` puts the Pet row up with a dash. The split
  does not ask whether a pet is out (callout row C9): a pet that dies mid-fight leaves its rows in
  the player's source, so the main figures and the slices' player series stay the player's part for
  the whole fight. Split, the
  player's part is the total less the pet's, so `live.pet` is set exactly when `live.player` is the
  player's alone, which is what the pace bar's `playerOnly` (`HudBest.LiveView`) and the Race
  window's `Hud.LiveDamage` read.
- The Race window's one live figure, the player's damage beside Best by now and in each Checkpoint
  (Retail), is the DPS HUD's last read handed in (`Hud.LiveDamage`, no second meter read). It reaches
  two C-side sinks: a label through `NS.Format.Number`, and the mini pace bars'
  `StatusBar:SetValue`, whose range is plain (`NS.HudBest.Bounds` around the best's figure there).
  It is never compared, computed on, keyed or tested, with a plain flag beside it saying whether there
  is one. A checkpoint's reading is held in memory for that race alone; no region is anchored to a
  label or a bar that may hold a secret, and each bar stands on a plain frame (the body's content, a
  checkpoint's cell).
- The center call-out (Retail, `modules/Countdown.lua` on LibKa0s-Callout-1.0) never carries a figure:
  it is handed a `GetTime()` endsAt, a window of whole seconds and stock keys (`STOP`, `NEW_BEST`
  and `FAILED`, for a real race and a sample alike), so what it shows and says is a number of
  seconds or a stock word, never a meter value. FAILED reads the race part's plain `endedAt`;
  whether a race earns NEW_BEST is decided on plain stored records (`BestToast.Earns`, the sample
  history's for a sample). It says the library's stock words in its own voice: no per-word text or
  mute is stored (callout plan row C11). Its settings are plain schema rows
  (`callout.*`), written through `NS.SetByPath` like every other row.

### Window chrome (standalone-windows, *Window chrome geometry*)

The DPS HUD, the Race window (Retail) and the Results window stack their chrome in the standard's
order: the title bar, the test or sim strip while one shows, then the window's own tabs (Results)
and body, and the footer. The strip, the footer and the title-bar marks are LibKa0s-Widgets-1.0's,
through the `core/WidgetsSetup.lua` seam (LibKa0s#88, #89 and #86, items AD-88-CT, AD-89-CT and
AD-86-CT):

- **The strip is docked by the library** (`NS.MakeTestStrip` / `NS.MakeSimStrip` with a
  `{ titleBar, window }` dock, `dock = "title"`): directly under the title band, full width (the title bar can
  no longer be hidden: owner ruling D3, TB-CT, schema step 14). The host never anchors it. Everything below
  the title bar moves down by the strip's `BodyOffset()`: the HUD's content, the Race window's body
  (whose least height grows by it), and the Results window's tabs and body. The Race window
  wears its own strip while it draws the sample race (`RaceWindow.ShowSample`: `/ct test race`, the
  sim's race-* scenarios), attached or not. The DPS HUD has a title bar, a background and a footer, so it is a window
  in preview-mode's sense, not a HUD display, and its strip docks under its title bar like the
  Results window's. The title carries the mode word only where no strip could be built (no library); folded, the fold's own marker carries it (below).
- **The footer is the library's `W.Footer`** (`NS.MakeFooter`), `NS.FOOTER_HEIGHT` (the library's
  `FOOTER.HEIGHT`, 24) tall under every skin: no fill, a hairline in the skin's `divider`, the left
  and right lines in `text.muted`. The host writes the lines (the HUD's and the Race window's spec and
  name, the refresh rate, *Result pending*; the Results window's count, hint and retention) and shows
  or hides the footer whole (`hud.window.footer`). The right line clears the resize grip's corner
  while the grip shows (`foot.grip`, handed by `modules/Sizing.lua`; LibKa0s Widgets 33). The body ends `NS.FOOTER_HEIGHT` + 8 above the window's
  bottom edge (the Results body `NS.FOOTER_HEIGHT` + 1), and gets it back while the footer is hidden.
- **The title-bar marks are the library's `W.HeaderButtons`** (`NS.MakeHeader`, LibKa0s#86, item
  AD-86-CT; standalone-windows, *Title-bar controls*): on every window this addon owns, right-aligned,
  left to right the window's extras, then the minimize mark where the window folds, then a settings mark, then the close, one 18 px slot with 12 px
  art, `HEADER.PAD` (6) from the corner and `HEADER.GAP` (6) apart (`Style.CONTROL_PITCH`, 24, was 22
  by hand). The close is still built through `NS.MakeCloseButton` (passed as `makeClose`). The marks
  are built unplaced and `Style.Header` lays them through the skin's `S.Header` at those offsets, so
  the HUD's strip closes up when its Race mark hides. Each mark's art is fitted by
  `Style.FitControlArt`, and a state mark swaps its art with `Style.SetControlIcon` (the lock, the Race
  window's attach mark, the Results view toggle). Every mark rests in `icon.tint`, lights `text.link`
  under the pointer (the close `close.hot`) and shows its tooltip above it, painted by the library.

  | Window | Marks, left to right | Settings opens |
  |---|---|---|
  | DPS HUD | Results, Combat Sequence (while `sequence.enabled` is on, `HudLog.ControlShown`), Race (Retail), Lock, Minimize, Settings, Close | the launcher's registered opener (`NS.OpenSettings`); the HUD (MEDIUM) stays up |
  | Race window (Retail) | Lock, Attach, Minimize (detached only, ruling D2), Settings, Close | its own opener, the Race mode page (`Act.settings`); it stays up |
  | Combat Sequence window ("Combat Trail · Combat Sequence") | Dock, the eye (the filter chips, `LW.ToggleChipsRow`), Minimize, Settings, Close (the Attach mark went with the attached state, owner feedback item 11) | its own opener, the Combat Sequence page (`Act.settings`, modules/LogWindow.lua); it stays up |
  | Results | the view toggle, Minimize, Settings, Close | the registered opener; the window (HIGH) stays beside the panel |
  | Compare, gear view, timeline | Close | none: each is a companion of the Results window (`companion = true`, FB-CTR-02, standalone-windows v2.119.0): it opens only from the Results detail, shows its fight and keeps no position |

  No other window goes without the settings mark. The addon builds no LibKa0s `DragHandle`, so the drag strip's settings mark has nothing to turn on.
- **The minimize mark and the fold** (WowAddonStandards#31, MIN-CT; LibKa0s WidgetsHeader 5 and `W.Fold`): the DPS HUD, the Race window (detached only, ruling D2), the Results window and the detached Combat Sequence carry the stock `spec.minimize` mark (`NS.MakeHeader`'s `minimize`) and one `W.Fold` each (`NS.MakeFold`, `core/WidgetsSetup.lua`) over the body, footer or tabs and grip, with `resize = false`: the host lays `NS.FoldHeight()` (the title band) while folded and its saved size otherwise, so a fold never writes a size or a place; the marks are not `fold:Attach`ed, `onFold` turns the face only on a change. The state is a profile key like the lock ([`schema.md`](schema.md)). The HUD's fold hides the docked Combat Sequence (its timer stops) and folds an attached Race window beside it (ruling D4); the detached windows pin their top left first so the band stays put. No secure child, so each folds in combat; folded, a test or sim strip hides and the fold's marker (`spec.marker` from `NS.FoldMarker`, WidgetsHeader 6, FF-3) writes TEST or SIM after the title in the strip's color; each window's strip logic calls `fold:RefreshMarker()` when its mode moves, and the title keeps its own words (with *Show title* off it is hidden and empty, so the word sits where it starts). The Fight Timeline, Compare, gear view and the cast lanes carry no mark (ruling D7). **The fade** (LibKa0s#98, FF-2; LibKa0s WidgetsFade 1, standalone-windows v2.133.0): every window above and the two cast lanes show through `NS.FadeShow` and hide through `NS.FadeHide` (`core/WidgetsSetup.lua`), so they fade in and out by General > Window (`general.fade`, `general.fadeIn`, `general.fadeOut`; on, 0.2 s, 0.2 s), which the seam registers with the fader for the library's own windows too. Each window's "is it up" (`windowShown`, a companion's `IsShown`, a lane's push gate) reads `NS.FadeShown`, the logical state, so a show during a fade-out turns it back and a toggle's second press reopens. A fade-out ends in a real Hide some frames later: `NS.FadeHide` marks the frame and each window's OnHide script asks `NS.FadeEnded` first, so that Hide is never taken for the player's Escape (which still hides at once and counts as a close). Opacity goes through `NS.FadeAlpha` (the fader's resting alpha), never a bare `SetAlpha`. No frame here is secure, and the icons, rows and bars inside a window or lane never fade (C8). **A locked window hides its resize grip** (owner ruling 2026-12-16, R8B-GRIP; LibKa0s Core 22, standalone-windows *Locking*): the DPS HUD, the Race window and the detached Combat Sequence hand their lock (`general.locked`, and `sequence.window.locked` for the Combat Sequence: the same `locked` their title-bar drag reads) to the library's grip as `isLocked` through `modules/Sizing.lua`; the library hides the grip and refuses its press while locked, keeps it hidden on a fold's expand (WidgetsHeader 7, no `gripShown`) and re-reads the lock on the window's show, and each window's `applyGrip` calls `Sizing.SyncGrip` from every lock route (its `SetLocked` and its Refresh: the lock rows, `/ct lock`, the launcher's Locked, a profile switch, Reset all). The Results window and the Fight Timeline have no lock; their grips always show.
- **Icon art** (skinning-§11; the owner's R10 and R11 of Ka0sAddonsCommonTasks `docs/2026-12-21-IS_REDESIGN_LK140/`, IR-R-CombatTrail): every game icon (spell, item, enchant, gem, spec, class or consumable) is cropped LibKa0s's `ICON_CROP`, 0.08 a side, through the seam: `NS.ICON_CROP`, `NS.CropIcon` (with `coords` for the Results class icon's cell of the sheet) and `NS.IconFloor` from `core/CoreSetup.lua`, and `NS.IconText` (inline `|T` markup, exactly 8..92 of 100: the Usage tooltip lines, the Race window's consumables) from `core/WidgetsSetup.lua`. `Style.CropIcon`, `Style.EdgeIcon` and `Style.IconEdge` crop through it, and `S.IconBorder`'s own zoom is the same crop and only tightens. A lane's *Icon zoom* is floored at the crop when it draws (a stored value under 0.08 draws at 0.08 and is never rewritten; the slider starts at 8%). Without the library the seam draws the same 0.08 by hand, the one hand crop left; `tests/test_icon_crop.lua` holds every other file to none (anti-pattern #140). Catalog marks, the title-bar marks' ink-box crop (`Style.FitControlArt`), the logo and swatches are never cropped. **Figure boxes** (skinning-§12): the skin's Card with no slot remapped, a muted label over a white figure; which boxes, and what is not one, in [`common-tasks.md`](common-tasks.md#add-a-figure-box).

### Tooltip placement (standalone-windows, *Tooltip placement*)

Every tooltip the addon places is owned at `ANCHOR_NONE` and placed by `modules/Style.lua`'s seam onto
`LibKa0s-Tooltip-1.0` (LibKa0s#92, AD-92-CT): a body element beside its window group, right then
left, level with the element (`Style.PlaceBody`); a chrome control 2 px above it (`Style.PlaceChrome`);
never the cursor or a corner ([`tooltips.md`](tooltips.md), with the groups: HUD and attached Race
window, docked lanes). An item tooltip the client fills after Show stays placed as it grows (`Style.FollowTip`, the library's `FollowGrowth`, LibKa0s v1.124.0, RV124A-CT) on the four item hovers: gear view slots, Gear and Talents cells, Usage rows and compare used-item lines. Left as they are (*What it does not bind*): settings pages (the canvas), the
launcher's menu (`MenuUtil`), a broker display's tooltip (the display), and the library's windows, widgets, menus, marks and minimap tooltip (the library).

## Module Map

Load order is the TOC's: libraries, the locale, `core/` in dependency order, `defaults/`,
`modules/`, then `settings/` last, every LOAD-BEARING note in the TOC saying what resolves at file
scope. The full file-by-file table is [`module-map.md`](module-map.md). By area:

- **Core:** Namespace, MediaSetup, Constants, State, EnvSetup, CoreSetup, SkinSetup, Compat,
  SimSetup, Secrets, Bus, PoolSetup, WidgetsSetup, ToastSetup, CalloutSetup, ChartsSetup, LifecycleSetup, PerfSetup, DebugLogSetup, LauncherSetup, CombatTrail, Database.
- **Defaults and locale:** IgnoreSeeds, Profile, Dummies, Hearthstones, BuffSeeds; enUS, enUS_Race, enUS_Insights, enUS_Lanes.
- **Lanes:** LaneCasts, LaneLayout, LaneRender, LaneAnchor, LaneVisibility, LaneIgnore.
- **Fights:** Meter, ProbeCurve, Probe, Dummies, Identity, Fight, Watchers, CastCodec, Casts, CombatLog, Usage, Stats, Loadouts,
  Filters, RaceRecord, Bests, Recorder, Retention, Slices.
- **Race mode (Retail):** RaceTimeline, LateIgnore, RaceScoring, Race, RaceWatchers, RaceClock, AutoArm, RaceVerb.
- **HUD:** Format, Style, Hud_Appearance, Hud_Tips, Hud_Best, Hud_Breakdown, Hud_Chart, Hud_States, LogTable, LogTable_View, Hud_Log, Hud_Split, LogWindow, Hud_Chrome, Hud, Hud_Wiring.
- **Race window (Retail):** RaceWindow_Best, RaceWindow_Board, RaceWindow_States, RaceWindow, Countdown (the center call-out,
  through the CalloutSetup seam); and BestToast (the new-best toast, a fight's on both clients, a race's on Retail).
- **Results:** Sizing, Results_Source, Results_Table, Results_Tips, Results_Fights, Results_Races, Results_Loadout,
  Results_Usage, Results_Targets, Results_RaceDetail, Results_Log, Results_Detail, Share, Results_TimelineData, Results_Timeline, Results_TimelineMarks,
  Results_Gear, Results_Compare, Results_InsightsData, Results_Insights, Results.
- **Preview and support:** MockRotations, MockFights, MockRaces and RaceSample (Retail), Preview, SimRace
  (Retail), Sim, Diagnostics.
- **Settings:** Schema, Slash, OptionsSetup, General, Lanes, Hud, Log (the Combat Sequence page, key `sequence`), History, Race (Race mode, Retail), Profiles.

## Settings Schema

The profile tree is `defaults/Profile.lua` (the only place a default is written): `general`,
`lanes.player` / `lanes.pet`, `hud`, `sequence` (the Combat Sequence; `log` until schema step 9), `history`, `results`, `dummies`, `race`, `raceWindow` (Retail),
`toast` and `skin`, plus `callout` (Retail), seeded by `settings/Race.lua` from the call-out's schema
rows. The global tree holds the fight store (`fights`, `fightOrder`), the interned talent loadouts
(`loadouts`) and equipment sets (`gearSets`), the Usage hidden lists (items and buffs), the dummy captures
(`dummies.captures`), the race under way (`pendingRaces`), the minimap table and `schemaVersion`,
migrated by `core/Database.lua`'s runner to `NS.SCHEMA_VERSION`.
Every row registers into `NS.Schema` through `NS.RegisterSchemaRows`, and every write goes through
`NS.SetByPath`. The storage keys, the registry writer and its load pass, and every piece of named
non-setting state with its owner and writers are in [`schema.md`](schema.md).

## Message Bus

Every name is declared once in `core/Bus.lua` (`NS.MSG`) and sent with `NS.SendBus`; wire names are
`Ka0s_CombatTrail_<Event>`. Seventeen messages, so the table, the payloads, the consumers and the
order rules are in [`message-bus.md`](message-bus.md). By sender:

- **Settings:** `SETTINGS_CHANGED`. **Lanes:** `LANE_PUSH`.
- **Fight:** `COMBAT_ENTERED`, `FIGHT_STARTED`, `FIGHT_FIRST_HIT`, `FIGHT_TICK`, `FIGHT_ENDED`.
- **Recorder, Retention and Usage:** `FIGHT_SAVED`, `FIGHT_SKIPPED`, `FIGHTS_CHANGED` (Usage sends
  only `FIGHTS_CHANGED`, on the detail's Usage edit).
- **Race (Retail):** `RACE_STATE_CHANGED`, `RACE_ARMED`, `RACE_STARTED`, `RACE_BUZZER`, `RACE_RESULT`,
  `RACE_CANCELED`; and `RACE_CLOCK`, the race beat (modules/RaceClock.lua), which the Race window hears
  (the HUD is called directly before the send, not through the bus). The HUD hears `RACE_ARMED` too
  (it resets to its pre-fight look).

The bus gives no receiver order: Recorder pulls `Race.Finalize` before it judges a fight (ruling X1).
A race under way is the one thing written before its read: `db.global.pendingRaces[charKey]` from its
first hit, so `Race.Resume` (OnEnable and the stand-up) carries it on after a `/reload` through
`Fight.Adopt`, which rebinds the fight to the race's kept sessions.

## Slash Commands

`/ct` and `/combattrail` reach one LibKa0s-Slash-1.0 dispatcher over the ordered `NS.COMMANDS` in
`settings/Slash.lua`: the thirteen reserved verbs plus `skin`, then the feature verbs `results`,
`hud`, `sequence` (`/ct log` is its alias), `lock`, `unlock`, `test`, `sim`, `purge`, `probe`, `lane`, `lanes`, `ignore` and `dummy`, and `race` on
Retail only (declared `clients = { "retail" }`). Feature verbs refuse while stood down; `lane`,
`ignore` and `dummy` stay live, and `race` stays live for its `ignore` word alone (ruling X10). The list read-outs (`ignore list`, `dummy show`, `race ignore show`) and the `probe` report are reports on the library's `D:Report` (LibKa0s#79): the debug console, ungated, with one chat pointer ([`debug.md`](debug.md), *Reports*). The full table and the dispatch rules are in
[`slash-dispatch.md`](slash-dispatch.md).

## Event Subscriptions

`NS.RegisterGameEvents` (core/CombatTrail.lua) rebuilds every module's set from current settings at
enable and at each stand-up; the stand-down drops all of them (core/LifecycleSetup.lua's `MODULES`). Every timer is cancelable at the stand-down (slash-commands-§7): the addon object's AceTimers go with `CancelAllTimers` (the skin notice's combat retry among them, armed through LibKa0s-Options' `O.SkinNoticeArm` on an AceTimer and dropped by `NS.CancelSkinNoticeRetry`), and a one-frame deferral (the Results windows' close-stack settles, the detail's restyle, the grip's next-frame layout) is armed through `NS.NextFrame`, whose handles `NS.CancelNextFrames` cancels. The two LibKa0s-Stepper-1.0 passes (the store's size in `modules/Retention.lua`, the Insights figures in `modules/Results_Insights.lua`) are canceled in `Retention.Suspend` and `Results.Suspend`, and neither starts while `NS.lifecycle` is down. The one bare `C_Timer.After` left is the settings panel's drag throttle (settings/OptionsSetup.lua), which must outlive a stand-down; `tests/test_disabled.lua` holds the authored source to that. A private `CreateFrame` frame carries only `RegisterUnitEvent` names (events-frames-taint-§1); every non-unit name LaneVisibility, Loadouts, LaneAnchor, Probe, CombatLog and `NS.Master` hear is on an AceEvent target (`LibStub("AceEvent-3.0"):Embed({})`, as Watchers does), dropped in each `Suspend`, and `tests/test_disabled.lua` asserts no frame holds a raw registration.

- **Lanes:** `UNIT_SPELLCAST_START`, `_SUCCEEDED`, `_INTERRUPTED`, `_FAILED`, `_EMPOWER_START` for
  the lanes switched on (LaneCasts); the visibility rules' events (LaneVisibility) and Edit Mode's
  callbacks (LaneAnchor); both regen edges for General visibility's combat modes (`NS.Master`).
- **Fights, by state (Watchers):** idle hears `PLAYER_REGEN_DISABLED` and `ENCOUNTER_START`
  (plus `ENCOUNTER_END` while an encounter is active); combat and settling add `PLAYER_REGEN_ENABLED`,
  `ENCOUNTER_END` and the meter's `DAMAGE_METER_COMBAT_SESSION_UPDATED`, `_CURRENT_SESSION_UPDATED`
  and `_RESET`; stood down hears nothing.
- **Race, by state (RaceWatchers, Retail only):** idle and result hear nothing; armed hears
  `DAMAGE_METER_RESET`; running and stopping hear both regen edges, `PLAYER_DEAD`,
  `DAMAGE_METER_COMBAT_SESSION_UPDATED` and, on a frame filtered to `player`, `UNIT_SPELLCAST_START`,
  `_EMPOWER_START`, `_CHANNEL_START`, `_SUCCEEDED`, `_INTERRUPTED` and `_CHANNEL_STOP`.
- **Auto-show and auto-arm (AutoArm, Retail only, Race mode on):** with either rule on,
  `PLAYER_TARGET_CHANGED` and `PLAYER_ENTERING_WORLD`; with auto-show on, `NAME_PLATE_UNIT_ADDED` and
  `_REMOVED` too; both off, Race mode off or stood down, nothing.
- **The countdown (Countdown, Retail only):** no game events. It hears `RACE_STATE_CHANGED` (out of
  running with no buzzer: FAILED), `RACE_BUZZER`, `RACE_RESULT` (a new best: NEW_BEST) and
  `SETTINGS_CHANGED`; while a race runs, one AceTimer waits until a second before
  the countdown's window, and the call-out's own OnUpdate runs from then to the buzzer and through
  STOP's hold, never longer. The stand-down cancels the timer and suspends the call-out.
- **Probe:** nothing until armed; then `UNIT_SPELLCAST_SUCCEEDED` and both regen edges. **Combat Sequence (CombatLog):** in a fight, `UNIT_AURA` (player and target), `PLAYER_DEAD`, `PLAYER_TARGET_CHANGED`; never `UNIT_COMBAT` (the hit and heal rows went, CSEQ-1); `PLAYER_REGEN_ENABLED` went with the END line (owner feedback item 10), and the pull is time 0.0 with no PULL line.
- **Equipment recon (Loadouts):** `PLAYER_ENTERING_WORLD`, `PLAYER_EQUIPMENT_CHANGED` and
  `UNIT_INVENTORY_CHANGED` for `player` while standing, each asking for one coalesced recon on an
  AceTimer (`Loadouts.RECON_DELAY`, 0.5 s), so a set swap interns one set; the stand-up asks for one
  too. `PLAYER_REGEN_ENABLED` asks for one only after a recon ran in combat, where a sealed link is
  left out of the set. The stand-down drops the events and the timer.
- **The Race window (RaceWindow, Retail only):** while shown on its idle or armed body (not racing,
  not stood down), `PLAYER_TARGET_CHANGED`, both regen edges and `PLAYER_SPECIALIZATION_CHANGED`, each
  redrawing the body; hidden, racing or stood down, nothing. Its race redraws come from the bus.
- **HUD and Results:** no game events; they hear the bus. The HUD hears the fight messages and, on
  Retail, `RACE_ARMED` (a fight still on screen goes and the pre-fight look is drawn; a live fight
  stays), `RACE_STARTED`, `RACE_CANCELED` and `RACE_STATE_CHANGED`; it no longer hears `RACE_CLOCK`.
  Every live part of it (the clock, Damage and DPS, the pace bar, the chart, the spell rows) reads
  and redraws on one beat at a time at `hud.refreshRate` (4, 5, 10 or 20 a second, default 10): the
  race beat's direct call (`Hud.OnRaceClock`) during a race, else its own AceTimer (`Hud.SyncBeat`).
  Each beat is one `Meter.ReadLive`, taken only while Fight holds the real fight in combat.
  `FIGHT_TICK` (4 Hz) stays for the slices and Fight's scan; the HUD uses it only to bring a fight
  live, or to redraw while no beat runs. This supersedes ruling O5 again (round 5, owner 2026-11-13).
  Results closes on `COMBAT_ENTERED`, the Fight's regen edge, never on
  a game event of its own.

Every registration goes through `NS.SafeRegisterEvent`, so a name a client does not know costs only
itself. The pipeline from event to screen is [`data-flow.md`](data-flow.md).

## Taint Notes

- No secure template, no protected call, no `hooksecurefunc`. The key bindings are `CLICK` bindings
  on plain hidden buttons (core/LauncherSetup.lua).
- A lane anchored to a unit frame anchors **its own** frame to the host; it never touches the host's
  points, so a secure unit button is read, not written.
- The settings panel refuses to open in combat (LibKa0s-Options). Share refuses in combat
  (`modules/Share.lua`), as chat sends are locked there.
- The haste-adjusted tick spacing is read only out of combat and cached (LaneRender).
- `COMBAT_LOG_EVENT_UNFILTERED` is never registered (Secret-value invariants above).

## Known Limitations

The in-combat chart is session-only, the HUD has no live percentage or delta, the pet split rests on
the meter exposing the pet as its own source (on WoW Forever, where it does not, the live Pet figure
is a dash whenever the meter's values are secret in combat), and a set of client behaviors still waits for the
owner's in-game checks. Race mode reads on Combat Trail's settle, scores the pet's damage with the
player's, ends a race at the first combat end before the buzzer, and resumes after a `/reload` without
the casts or chart from before it. The center call-out's eight voice packs, its one settings tab and its glow wait for
an in-game check. The full list is [`known-limitations.md`](known-limitations.md); the checks
are in [`smoke-tests.md`](smoke-tests.md).

## Documentation map

Out of scope, named once as directories: `docs/superpowers/`, `docs/audits/`, `docs/reviews/`, `docs/investigations/`, `docs/automated-tests/<run>/`, `docs/perf-analysis/<run>/`, `docs/revendor/<date>-v<tag>/`, `docs/seed-research/<date>-<flavor>/`, `docs/settings-rework/<date>/`, `docs/settings/<date>/`, `docs/debug-coverage/<date>/`, `docs/test-sim/<date>/` and `docs/pre-release-checklist/<date>/`.

### Required (documentation-§3, Tier 1)

| Doc | Covers |
|---|---|
| `scope.md` | What Combat Trail does, and what it deliberately leaves out |
| `module-map.md` | Every non-vendored file, its job, and the load order |
| `schema.md` | The SavedVariables shape, the defaults, the fight record and the migrations |
| `settings-panel.md` | The Page and Covers table, then page, tab and row |
| `data-flow.md` | From the cast and meter events to the lanes, the HUD and the store |
| `common-tasks.md` | Recipes for the changes made most often here |

### Conditional (documentation-§3, Tier 2)

| Doc | Status | Trigger |
|---|---|---|
| `perf-analysis/README.md` | Present | The performance harness is wired (core/PerfSetup.lua) |
| `slash-dispatch.md` | Present | `NS.COMMANDS` carries eight or more commands |
| `midnight-quirks.md` | Present | Always, from v2.102.0 of the standard; from v2.117.0, Clients includes Retail (client-quirks-§1) |
| `forever-quirks.md` | Present | Clients includes Forever (`Retail · Forever`, forever-quirks-§1), from v2.117.0 of the standard |
| `forever-probes.md` | Present | Clients includes Forever and one WoW Forever probe is unanswered (P1, the pet as its own meter source in combat), from v2.127.0 of the standard |
| `compat-layer.md` | Present | `core/Compat.lua` publishes three or more addon-specific shims |
| `message-bus.md` | Present | Seventeen messages, more than ten |
| `profiles.md` | Present | The Profiles page ships in the options UI |
| `known-limitations.md` | Present | The Known Limitations material passes sixty lines |
| `taint.md` | Not applicable | Taint Notes stays under sixty lines |
| `debug.md` | Present | The diagnostics dump ships (every addon) |

### Verification and record (documentation-§3)

| Doc | Covers |
|---|---|
| `testing.md` | How to run the harness and lint; the green commit gate; suite order and `--jobs` |
| `smoke-tests.md` | The in-game smoke-test suite and the in-game verification list |
| `test-cases.md` | The generated case inventory (authoritative pass count) |
| `performance.md` | The addon performance page; the frame budgets and the Results caches that hold them, keyed on `ResultsSource.Seq()` (*How the budgets are held*), and the `[TIMING]` lines |
| `automated-tests/README.md` | What the automated-test record is and how to produce it |
| `automated-tests/RESULTS.md` | One row per run; generated by the runner, never hand-edited apart from the watch list's `Disposition` column |

### Addon-specific (documentation-§3, Tier 3)

| Doc | Covers |
|---|---|
| `curseforge.json` | The CurseForge-only project settings (categories, flags, relations, logo hash) that `/dev-copilot:wow-update-curseforge-project` manages; absent keys are unmanaged |
| `tooltips.md` | Where each tooltip opens: the body and chrome elements per window, the window group, late growth, the fallback, and the tooltips left to the client and the library |
| `validate-seeds.md` | The seed-validation contract (`/dev-copilot:wow-validate-seeds`): the hearthstone, ignore-seed, dummy and buff lists per client, the tool and its rulings |

## Documented deviations

| Rule | What differs | Why | Decided | Re-check trigger |
|---|---|---|---|---|
| slash-commands-§2 | The primary slash is `/ct`, which CTMod has long used (it opens CTMod's settings panel), against the MUST NOT on colliding with a well-known addon's slash. `/combattrail` is the long alias. If both addons load, whichever registers `/ct` last owns it. | Owner's choice: "No one uses ctmod nowadays". | 2026-11-10, owner | CTMod (or another addon using `/ct`) is reported in use alongside Combat Trail |
| toc-file-§3, layout-§1, launcher-§6 | The Race window key ships in a Retail-only `Bindings_Mainline.xml`, a file the client loads per flavor, holding all four bindings (Toggle DPS HUD, Toggle Results window, Toggle Race window, Toggle lanes); `Bindings.xml` keeps the three shared ones for WoW Forever. The client prefers the flavor-suffixed file and reads only one, so on Retail the bindings do not come from `Bindings.xml`. The pair is held in step by `tests/test_bindings.lua`. | The owner wants a Race window key, and Race mode is Retail only: clients-§4 forbids an inert binding on WoW Forever, which one static `Bindings.xml` cannot avoid. | 2026-11-13, owner | The WoW Forever in-game check that its key list shows no Race key (if Forever reads `Bindings_Mainline.xml`, a Forever-specific file name is the fallback), or the standard gaining a per-flavor bindings rule |
| skinning-§9 (*Every option default follows the skin*), options-ui (*A row that can follow the skin starts on it*) | These options default to the owner's own look: the HUD clock's Font flags (none); the spell rows' border style and color, the Pace line color, each lane's background texture, tick color and now line color (each companion off); and the race call-out's face (Oxanium), outline (thick), shadow, number color, five meaning colors and glow color (`NS.CALLOUT_DEFAULTS`, settings/Race.lua). The five hues sit one 8-bit step off the v1.107.0 ones, because LibKa0s-Callout draws an exact old default as `sem.*` and offers no opt-out. | The R-2 pass of 2026-11-20 all but hid the GCD ticks on WoW Forever, recolored the call-out and drew the skin's over picked borders, colors and shadows. The owner restored the looks on 2026-11-23, over R-2, U-1, U-2 and U-14; SD-CT-DEF's glow of 2026-11-20 stands. v4 takes back what the retired step wrote. | 2026-11-23, owner | The owner names these options, or the Callout library gives a host an opt-out for its meaning colors (the nudge then goes). A collection-wide follow-the-skin sweep or audit is not a trigger |

Three deviations, above, all ratified by the owner. The call-out strip's missing close (LibKa0s#100) was another until LibKa0s v1.108.0 passed `onClose` and `onSettings` through (SD-CT-100). The plan's Task 5.3 listed a root `CHANGELOG.md`; documentation-§1 forbids one in an
addon, so the history is the README's `## Version History` alone (a plan correction, not a deviation).

### Files over the 1500-line cap

`layout-§1` caps every **authored** `.lua` file this repository tracks at 1500 lines, `tests/`
included, with vendored code (`libs/`, `tests/_kit/`) the only carve-out that reaches anything here.
Nothing here is generated non-shipping data, so `tests/run.lua` sets no `Kit.layoutCap`. A file over
the cap has three terminal states and no others: peeled, an open issue naming the seam a peel would
follow, or a ratified row in the register above carrying a re-check trigger. The kit's gate, `tests/_kit/test_layout_cap.lua`, reads this census from here.

**Nothing is over the cap today.** Measure it with

```
git ls-files '*.lua' | grep -v '^libs/' | grep -v '^tests/_kit/' | xargs wc -l | sort -rn
```
