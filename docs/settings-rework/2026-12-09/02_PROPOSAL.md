# Settings rework 2026-12-09 — 02 Proposal (Ka0s Combat Trail)

Phase 2a of `/dev-copilot:wow-settings-rework`, against the Ka0s WoW Addon Standard v2.128.0 and
LibKa0s v1.129.0. The evidence is in `01_INVENTORY.md`. Nothing here has been carried out: Phase 2b
waits for the owner's approval and the answers to the open decisions at the end.

**What the rework changes.** Only `page`, `group`, `subgroup`, `solo` and declaration order move.
**No schema path moves, so no stored value or profile needs a migration** (savedvariables). Every
internal page key (`general`, `lanes`, `hud`, `sequence`, `history`, `race`) and every tab key in the
`*_TAB_ORDER` tables stays. Where a tab is renamed, only its label changes.

## 1. What is confusing now

| # | What the player meets | Row and where it sits | The surface it really changes |
|---|---|---|---|
| D1 | "Why didn't the HUD open?" has four inputs: three on DPS HUD > Behavior, one on General | *Show DPS HUD in combat* (`general.hudInCombat`), General > Master controls, as an `extra` | The DPS HUD's auto-open decision, read beside `hud.show`, `hud.instancesOnly` and `hud.openOnPull` (`modules/Hud.lua:256-265`) |
| D2 | Two lane-lock controls on two pages, with opposite senses and different storage | *Lock the lanes* (`general.lanesLocked`, General > Master controls) and *Unlock the lanes* (session, not a schema row, Lanes > General) | The same edit overlay (`modules/LaneAnchor.lua:313-316`, `:435-443`). The Lanes row's tooltip names `/ct lanes unlock`, which also writes the stored lock |
| D3 | Two feature pages whose first tab repeats the page name | Combat Sequence > *Combat Sequence*; Race mode > *Race* | Each holds the page's switch, which options-ui-§13 puts on a *General* tab |
| D4 | Four subsections that repeat their own tab label | *Combat Sequence*, *Docked drawer*, *Storage* (Combat Sequence page); *Icons* (Lanes > Icons) | — (options-ui-§7, MUST) |
| D5 | A Race window row and the scoring rules sit on the Race tab, away from their own subjects | *Race clock* (`race.clock`) on Race mode > Race; *Late-cast grace* and *Damage-restart gap* on Race mode > Race, while the late-cast list is its own tab | The Race window's clock; the "is this race flagged?" decision |
| D6 | A one-row tab, and one-row subsections whose heading adds nothing | Combat Sequence > *Colors*; the subsections *Filter chips*, *Place*, *Time*, *Filters*, *Behavior*, *Sharing*, *Length*, *Clock* and DPS HUD > Spell rows > *Size* | — (options-ui-§13 U-06a, options-ui-§7 U-05c, both SHOULD) |
| D7 | Two tabs for one window, under different labels | History > *Results window* and Combat Sequence > *Results* | The Results window |
| D8 | Resetting the Results window's scale also empties the training-dummy list and both Usage lists | History page Defaults | Cheap looks and costly user data under one button. The tooltip leaves out the hidden buffs |

## 2. The proposed layout

Notation: **moved** = the row changes tab or page; **renamed** = a tab or subsection label changes;
*(unheaded)* = a leading master switch with no heading (options-ui-§7). Rows not listed keep their
place.

### Landing page — unchanged (options-ui-§5)

### General — 3 tabs, unchanged strip

1. **Master controls**: the canonical set in canonical order, composed (options-ui-§15). **The two
   extras leave:** *Show DPS HUD in combat* goes to DPS HUD > Behavior (D1), and *Lock the lanes*
   goes to Lanes > General (D2). The composer gains
   `notes.locked = "It leaves the lanes alone: Lanes > General > Lock the lanes locks them."`, so
   *Lock frame* says which frames it covers (options-ui-§15, *Lock frame stays singular*).
2. **Skin**: unchanged (skinning-§3). *Global font scale* stays (see side finding S1).
3. **Keybindings**: unchanged, last (options-ui-§20).

Defaults tooltip: unchanged. It names "Master controls and the skin", and neither moved row was named.

### Lanes — 7 tabs, unchanged strip

1. **General**
   - *Lane*: Enable this lane, Link to Player lane (Pet lane only).
   - **new subsection *Both lanes*:** **Lock the lanes** (`general.lanesLocked`, **moved** from
     General > Master controls and restamped to `page = "lanes"`. Its `onChange` stays
     `NS.ApplyLanesLocked`, so unticking shows the move boxes at once, exactly as `/ct lanes unlock`
     does.) This is a one-row subsection on purpose: the heading tells the player that this row
     ignores the band's lane picker, which the label does not.
   - **Removed:** the session *Unlock the lanes* checkbox (`settings/Lanes.lua:536-541`, `:548`).
     Its tooltip names a slash verb whose behavior it does not match.
   - The acts (Copy from …, Reset lane…, Preview lane) stay on this tab, unchanged
     (options-ui-§14's General escape).
2. Size and position: unchanged (but see gap G1).
3. **Icons**: subsection *Icons* is **renamed** *Display*. The rows are zoom, fade, interrupted mark,
   stack, tooltip and name. *Border* and *Glow* are unchanged.
4. Background and border, 5. Ticks and labels, 6. Visibility, 7. Ignored spells: unchanged.

Defaults tooltip, rewritten: "Restore every setting of both lanes on this profile to its addon
default, their ignore lists and Lock the lanes included." *Reset lane…* and *Copy from …* still skip
the row: it carries no `lane` stamp (`settings/Lanes.lua:379-385`).

### DPS HUD — 6 tabs, unchanged strip

1. **Behavior**
   - *When it shows*: Show the HUD, then **Show DPS HUD in combat** (`general.hudInCombat`,
     **moved** from General > Master controls and restamped to `page = "hud"`), then Open when a
     fight starts, Only in instances, Fade after the fight, Stay open while the mouse is over it.
     The moved row's tooltip gains the dependent-row tail "Needs Show the HUD: On each fight's
     first hit." (options-ui-§21).
   - *Pace*, *Fight-over card* and *Refresh*: unchanged (see the trade-offs on *Refresh*).
2. Layout, 3. Clock and figures, 4. Damage chart: unchanged.
5. **Spell rows**: *Size* (Row height) and *Icons* (Show spell icons, Show pet paw) **merge** into
   one subsection, *Height and icons*. *Player bars*, *Pet bars*, *Bar border* and *Row font* are
   unchanged. Row height's tooltip location becomes "DPS HUD > Layout > Spell bars".
6. Window: unchanged.

Defaults tooltip: unchanged. "Every DPS HUD setting" now includes the moved row, which is drawn here.

### Combat Sequence — 7 tabs (was 8)

1. **General** (**renamed** from *Combat Sequence*; the key stays `sequence`)
   - *(unheaded)* Enable the Combat Sequence.
   - *Showing it* (**renamed** from *Combat Sequence*): Show the Combat Sequence; then *Where the
     Combat Sequence lives* (**moved** in from the *Where it lives* subsection, which goes away).
2. **Docked drawer**: its repeated subsection *Docked drawer* is **dropped**. The tab holds one
   subject: Show the filter chips, Rows shown.
3. **Detached window**: two subsections instead of four.
   - *Rows*: Show the filter chips (from *Filter chips*), Fill the window with rows, Rows shown.
   - *Lock, scale and opacity*: Lock the window (from *Place*), Window scale, Window opacity (from
     *Look*).
   - Lock the window's tooltip location becomes "the General page > Master controls".
4. **Order and display**
   - *Order*: unchanged.
   - *Size*: unchanged.
   - *Columns*: Time (**moved** in from the one-row *Time*), Show the Info column, Show the Spell
     column.
   - *Color-blind safety*: Row washes (**moved** from the *Colors* tab, which is removed). The heading
     says why the row exists, so the one-row subsection stays (options-ui-§7).
5. **What to show**: one subject, with no subsections. The six categories, then Show auto attacks
   (from the one-row *Filters*).
6. **Storage**
   - *(unheaded)* Save a sequence with each fight. It is the tab's master switch, and its repeated
     heading *Storage* goes.
   - *Limits*: Lines kept per fight, Fights that keep their sequence.
   - *Saved*: unchanged.
7. **Results window** (**renamed** from *Results*, so it reads as the same window History >
   Results window sets): *Combat Sequence section* and *Chips each fight opens on* are unchanged.

Defaults tooltip: unchanged.

### History — 6 tabs, unchanged strip

1. Recording filters, 2. History, 4. Usage, 5. Training dummies, 6. New-best toast: unchanged.
3. **Results window**: *Size* is unchanged; *Behavior* now holds *Close when combat starts* and
   *Include talents link when sharing* (the one-row *Sharing* **merges** into it); *Ability timeline*
   is unchanged (its heading names the timeline, which the row label does not).

*Test toast*'s tooltip location becomes "the General page > Master controls". The Defaults tooltip,
rewritten, now names the hidden buffs: "Restore every History setting on this profile to its addon
default, your training dummies among them, and empty the account-wide hidden items and hidden buffs.
Stored fights are not touched." The page's blast radius itself is open decision Q4.

### Race mode (Retail only) — 5 tabs (was 4)

1. **General** (**renamed** from *Race*; key `race`)
   - The page's history note stays first.
   - *(unheaded)* Race mode. Its one-row heading *Race mode* goes.
   - *Starting a race*: Default race length (from the one-row *Length*), Arm on a training dummy.
   - *Near a training dummy*: Show the Race window near a training dummy, Show the DPS HUD near a
     training dummy.
2. **End of the race** (**new** tab, key `finish`)
   - *Countdown*: Center-screen countdown, Center countdown from (seconds).
   - *At the buzzer*: STOP at the buzzer, Sticky-combat hint after (seconds).
   - All four **moved** from the Race tab. The chat route line becomes "Race mode > End of the race
     > Countdown" (`core/CalloutSetup.lua:71`).
3. **Callout**: the library's tab, unchanged in place and words. It still follows the race's
   timing rows, as it did.
4. **Scoring rules** (**renamed** from *Late-cast ignore list*; key `late`)
   - *When a race is flagged*: Late-cast grace, Damage-restart gap (**moved** from the Race tab).
   - *Late-cast ignore list*: the heading is declared by the `race.lateIgnore` row (skipRender; its
     subgroup draws the heading, `libs/LibKa0s/OptionsFlow.lua:366-370`). Under it, the `afterGroup`
     hook draws the blurb, the ID list and *Reset list*, as now. No builder draws a heading
     (options-ui-§7, U-05e).
5. **Race window**
   - *Clock*: Race clock (**moved** from the Race tab). The window's help tip becomes "Race mode >
     Race window > Race clock picks what shows here." (`modules/RaceWindow_States.lua:146`).
   - *Place*: Attach to the DPS HUD, Side of the DPS HUD, Match the DPS HUD's height. The width and
     height rows stay skipRender.

Defaults tooltip: unchanged. The page holds the same rows.

### Profiles — unchanged (options-ui-§3)

## 3. Why it stays inside the standard

| Check | Rule | Result |
|---|---|---|
| Landing page | options-ui-§5 | Not touched |
| General page, first tab, canonical set | options-ui-§15; anti-pattern #68, #106 | *Master controls* stays first. The set and its order are the composer's. The extras go from two to none (the slot is a MAY). `notes.locked` is the composer's own sentence slot, not a label rewrite |
| Keybindings tab | options-ui-§20; anti-pattern #98 | Unchanged, the General page's last tab, with the library's intro sentence |
| Profiles page | options-ui-§3 | Not touched; still vetoed from the global reset |
| Tab strip | options-ui-§13; anti-pattern #69 | Tab counts: General 3, Lanes 7, DPS HUD 6, Combat Sequence 7 (was 8), History 6, Race mode 5 (was 4), all within eight. Every row still carries a `group`. Every new tab holds two lines or more. The Defaults buttons stay page-wide, and every tooltip whose set changed (Lanes, History) is rewritten in the same change. Tab state stays session state |
| First tab of a feature page | options-ui-§13 (*Tab names*) | Combat Sequence and Race mode open on *General*, as Lanes already does (see gap G2 on whether this binds without a rail) |
| Subsection headings | options-ui-§7; anti-pattern #71 | The four repeated-name subsections go (D4). The unheaded master switches are the tab's one leading switch (Combat Sequence > General, Storage, Race mode > General). The one-row subsections that remain are *Both lanes*, *Color-blind safety*, *Ability timeline*, *Combat Sequence section*, *Clock*, *Refresh* and *Fight-over card*: each heading says something its row does not, or is argued in the trade-offs. Every heading is still declared by a row |
| Row stamped to the page that draws it | options-ui-§14 (*A row is stamped to the page that draws it*) | `general.lanesLocked` → `lanes`, `general.hudInCombat` → `hud`. Each is reset by the Defaults of the page it is drawn on |
| Sub-page count | options-ui-§4 | Unchanged at 7 on Retail (Profiles counted), 6 on WoW Forever. Already over the SHOULD threshold before the rework (side finding S2) |
| Labels and location strings | options-ui-§21 | New tab labels are sentence case (*End of the race*, *Scoring rules*, *Results window*). The rework adds two more *General* tabs, so every location string meaning the General page reads "the General page > …": the two in `locales/enUS.lua:1254`, `:1354` are rewritten. Moved rows' location strings are rewritten (`core/CalloutSetup.lua:71`, `modules/RaceWindow_States.lua:146`, `locales/enUS.lua:512`). *Show DPS HUD in combat* gains its *Needs* tail |
| Hidden sections | options-ui-§22 | No `shownWhen` or `disabledIf` changes |
| Color swatches | options-ui-§17 | No swatch or companion moves |
| Ordered lists | options-ui-§18; anti-pattern #75 | None on the panel |
| Skin tab | skinning-§3 | Unchanged |
| Test mode and Sim mode switches | preview-mode; options-ui-§15 | Unchanged, composed |
| Default keys, minimap row | launcher-§3, launcher-§6 | Unchanged |
| Defaults and stored paths | savedvariables | No path, default or migration changes. `general.lanesLocked` stays on the schema's `writeThrough` list (`settings/Schema.lua:141`) |
| Case inventory and badge | testing | New strip-order cases change the count; `docs/test-cases.md` and the README badge are regenerated |
| Doc homes | documentation | `docs/settings-panel.md` (the page table and every changed tab), `docs/schema.md` (the drawing-page column for the two moved rows), `docs/testing.md`, `docs/smoke-tests.md`, `docs/common-tasks.md`, and the header comments of `settings/General.lua`, `Lanes.lua`, `Hud.lua`, `Log.lua`, `History.lua`, `Race.lua` |

No change here needs a deviation row.

## 4. Trade-offs

- **Page count against the load-on-demand threshold.** No page is added. D7 and D8 could each be
  solved with a new *Results window* page, which would make 8 on Retail and push options-ui-§4 further
  over. Tabs and renames do the job instead.
- **What each Defaults button resets.**
  - *Show DPS HUD in combat* moves out of the General Defaults into the DPS HUD Defaults.
  - *Lock the lanes* moves into the Lanes Defaults, and the Lanes tooltip names it.
  - Neither is costly user data. The global reset still reaches both.
  - The History page keeps the costly lists beside cheap looks, which is open decision Q4.
- **Cross-addon consistency.** The Lanes, Combat Sequence and Race mode pages now all open on
  *General*. That matches KickCD's feature-page shape. The Callout tab keeps the library's label,
  shared with every addon that adopts LibKa0s-Callout-1.0.
- **Library-owned words.** None are overridden. The Callout tab, Master controls' composed rows
  and the Skin tab keep the library's words. `notes.locked` is the composer's own slot.
- **Tabs against subsections.**
  - Race mode gains one tab (5) so its first tab stops covering six subjects.
  - Combat Sequence loses one (7) by folding a one-row tab into a subsection.
  - DPS HUD > Behavior keeps *Refresh* as a one-row subsection. Merging *HUD refresh rate* under
    *When it shows* or *Pace* would file it under a subject it is not about. Moving it to a General
    page *Behavior* tab would create a one-row tab, which options-ui-§13 also advises against.
- **Test churn.** These cases pin the current layout and move with it:
  - `tests/test_log_page.lua:39-41` (tab order and labels; `colors` leaves the order) and `:171-173`
    (every tab selected).
  - `tests/test_flush_notes.lua:79` (the Race mode tab list).
  - `tests/test_race_settings.lua:180` (the dummy rows' subgroup) and `:193`, `:495` (the Race window
    group).
  - `tests/test_settings.lua:62-75` (the extras count, which falls to zero and stays green).
  - `tests/test_slash.lua:171-187` (the `general.lanesLocked` row, whose path is unchanged).
  - `tests/test_lanes_page.lua`, where the General tab renders without the session row.
  - None of these only ever exercised a first tab. The cases that draw a host widget select its tab
    first (`tests/test_lanes_page.lua:107`, `:210`, `:226`, `:432`).
  - One strip-order case is added per changed page (Lanes General's rows, DPS HUD Behavior,
    Combat Sequence, History Results window, Race mode), each with a `-- red under:` comment.
- **Smoke records.** Signed-off rows keep their sign-off and get new step paths:
  - `docs/smoke-tests.md:119` (*Lock the lanes*), `:205`/`:260` (*Row washes*, Colors → Order and
    display), `:259` (Combat Sequence → Combat Sequence → General), `:450` (*Show DPS HUD in
    combat*).
  - The Race mode rows `:383`, `:441`, `:520`, `:538`, `:571-583` (Race → General, End of the race,
    Scoring rules or Race window, as each row's control moves) and `:461` (Late-cast ignore list →
    Scoring rules).
  - The layout row each page owes (the page's tab list) is rewritten and needs a new sign-off.
    Phase 2b never fills a *Result*.

## 5. Side findings (reported separately; changed only on the owner's word)

| # | Finding | Evidence |
|---|---|---|
| S1 | *Global font scale* (`general.fontScale`) has no reader. The tooltip promises it scales every text in the lanes, the HUD and the Results window, and no module has ever read the key | `settings/General.lua:216-219`; `git log -S fontScale -- modules core` is empty |
| S2 | 7 sub-pages on Retail, 6 on WoW Forever, against options-ui-§4's load-on-demand SHOULD at 5. There is no register row | `settings/Schema.lua:215` |
| S3 | Per-window scale and opacity tooltips lack options-ui-§21's "Multiplied by Master scale/opacity on the General page > Master controls." tail. The detached window's opacity tooltip names the HUD's opacity, while the code multiplies Master opacity | `settings/Hud.lua:200,292`, `settings/Log.lua:116-121`, `settings/History.lua:132`, `settings/Lanes.lua:203,342-345`; `modules/LogWindow.lua:347` |

### Gaps filed for P4 (the standard is silent or contradicts itself)

Appended to `Ka0sAddonsCommonTasks/docs/2026-12-09-ADDON_POLISH/plan-data/gaps/CombatTrail.md`:

- **G1.** options-ui-§7 forbids a subsection that restates its tab "stems included". options-ui-§21
  joins two subjects in a tab label with "and". It does not say whether *Size and position* may hold
  *Size* and *Position* subsections. This proposal leaves the Lanes tabs as they are.
- **G2.** options-ui-§13's *Tab names under a rail* bullet says "the first tab of a feature page or
  rail entry … is *General*". Its heading reads as rail-only. It does not say whether a page with
  no nav rail is bound. This proposal treats it as binding.

## 6. Open decisions (each with a recommendation; everything else is decided above)

| # | Question | Options | Recommendation |
|---|---|---|---|
| Q1 | Where does the lanes' lock live? | **A.** Move *Lock the lanes* to Lanes > General > *Both lanes*, drop the session *Unlock the lanes* row. **B.** Keep it on Master controls, drop the Lanes row, and leave a one-line note on Lanes > General. **C.** Keep both as they are | **A.** The player who is placing the lanes is on the Lanes page. One stored control matches `/ct lanes lock\|unlock`, and *Lock frame*'s note points to it |
| Q2 | *Show DPS HUD in combat* | **A.** Move it to DPS HUD > Behavior > *When it shows* (path kept). **B.** Leave it on Master controls. **C.** Retire it: unticked it equals *Show the HUD: Only when you open it*, but retiring it is a savedvariables migration, outside this command | **A** now. Raise C separately if the owner wants one fewer input |
| Q3 | The Results window's Combat Sequence rows | **A.** Keep them on the Combat Sequence page and rename the tab *Results window*. **B.** Move them to History > Results window, where the History Defaults (with its costly lists) would reset them. **C.** Leave as is | **A.** It is the cheapest rename that makes the two tabs read as one window |
| Q4 | The History Defaults resets looks along with the training dummies and the Usage lists | **A.** Keep the layout; the tooltip names everything it empties (hidden buffs added). **B.** Move the Results window and New-best toast tabs to a new *Results window* page (8 sub-pages on Retail) | **A.** A page added for this pushes options-ui-§4 further over; the tooltip warns before the click |
| Q5 | Side finding S1, the unread *Global font scale* | **A.** Leave it out of this rework and file an issue. **B.** Wire it in a separate change. **C.** Retire it (a savedvariables migration) | **A** |
