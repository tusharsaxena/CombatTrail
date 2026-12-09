# Settings rework 2026-12-09 — Approval (Ka0s Combat Trail)

**Decision: approve-amended.** Given by the run lead's delegate on the owner's behalf (owner ruling),
against `02_PROPOSAL.md` as committed in `044f477`, the Ka0s WoW Addon Standard v2.128.0 and LibKa0s
v1.129.0. Phase 2b may run with the amendments below. Everything in the proposal not amended here is
approved as written.

The proposal is sound in its core: no schema path moves, the two Master controls extras fail
options-ui-§15's own terms ("It **MUST** be addon-wide. A setting of one instance stays on that
instance's page"), and the duplicated lane lock is a real defect (the Lanes row's tooltip promises
`/ct lanes unlock` behavior it does not have, `settings/Slash.lua:306-309` against
`settings/Lanes.lua:536-541`). The amendments fix what the proposal left loose: where the moved rows
are declared, a note row the new subsection would orphan, two tooltips that are wrong today and
would stay wrong, a test that would turn vacuous, and a cheap SHOULD left on the table.

## Open decisions

| # | Ruling | Reason |
|---|---|---|
| Q1 | **A**, amended (amendments 1 and 2) | options-ui-§15 forbids a one-instance-type setting as an extra, and options-ui-§14 puts a page's lock among its acts on the `General` escape. One stored control matches `/ct lanes lock\|unlock`. Dropping the session row loses nothing: unticking the stored row runs `NS.ApplyLanesLocked(false)`, which calls `LaneAnchor.SetUnlocked(true)` and shows the boxes at once (`modules/LaneAnchor.lua:439-443`). `NS.SchemaForPage` keeps a row with no `lane` stamp for either lane (`settings/Schema.lua:194`) and `LanesPage.ShownRows` keeps it while the Pet lane is linked (`settings/Lanes.lua:413`), so the row draws on both lanes; `LanesPage.Rows` still skips it for *Copy from* and *Reset lane…* (`settings/Lanes.lua:382`) |
| Q2 | **A**, amended (amendment 3) | It is one of four inputs of one HUD decision (`modules/Hud.lua:256-265`), not an addon-wide switch. C (retire) is the better end state and is recorded as side finding S-4; it is a savedvariables migration and stays out of this command |
| Q3 | **A** | Same window, same label on both pages, no page added, no costly list put behind the History Defaults. B would make a look setting resettable only alongside the training dummies and Usage lists, which is D8 made worse |
| Q4 | **A** | A new page pushes options-ui-§4 further over to fix a tooltip-sized problem; options-ui-§13 requires the tooltip to say what it resets, and the rewritten one does, hidden buffs included. Keep the costly items named first in the sentence as proposed |
| Q5 | **A, recorded as a side finding, not an issue** | Per ruling (b) it is written to the polish run's side-findings file (S-1), not GitHub. Lead's call there: retire it by migration rather than wire it. It is out of this rework because retiring is a migration and the row is otherwise untouched |

## Diagnoses D1 to D8

| # | Ruling |
|---|---|
| D1 | Accepted; fixed by Q2 A and amendment 3 |
| D2 | Accepted; fixed by Q1 A and amendments 1 and 2 |
| D3 | Accepted; *General* first tab on Combat Sequence and Race mode (see G2) |
| D4 | Accepted as a MUST; all four repeated subsections go as proposed |
| D5 | Accepted; the Race tab split into *General*, *End of the race*, *Scoring rules*, *Race window* as proposed. *Arm on a training dummy* under *Starting a race* is accepted: arming starts a race, and it spares a one-row *Length* subsection |
| D6 | Accepted, with the proposal's kept one-row subsections (*Both lanes*, *Color-blind safety*, *Ability timeline*, *Combat Sequence section*, *Clock*, *Refresh*, *Fight-over card*) ratified: each heading says what its row does not |
| D7 | Accepted; fixed by Q3 A |
| D8 | Accepted; fixed by Q4 A |

*Refresh* on DPS HUD > Behavior is accepted where it is. options-ui-§15 sends a performance knob to a General-page *Behavior* tab only as the alternative to making it an extra; `hud.refreshRate` was never an extra, and a one-row General tab would break options-ui-§13's two-line SHOULD.

## Side findings and gaps

| # | Ruling |
|---|---|
| S1 | Side-findings file (S-1). Retire by migration, separately. Not in this rework |
| S2 | Side-findings file (S-2). No register row and no LoadOnDemand split: options-ui-§4's own text says no current Ka0s addon needs it, so the bullet contradicts its threshold and is the standard's to settle (P4) |
| S3 | **Folded into Phase 2b** (amendment 5). It is tooltip text only, on rows the rework already re-tabs or re-heads, and one tooltip is factually wrong today (`settings/Log.lua:121` names the DPS HUD's opacity while `modules/LogWindow.lua:347` multiplies Master opacity) |
| G1 | Agreed: leave the Lanes two-subject tabs as they are; the gap stays filed for P4 |
| G2 | Treat as binding. The bullet's text names "a feature page or rail entry" explicitly; only its heading reads rail-only, and the Lanes page already follows it |
| New | S-4 (retire `general.hudInCombat` into `hud.show`), from Q2 C, written to the side-findings file |

Side findings are recorded in
`Ka0sAddonsCommonTasks/docs/2026-12-09-ADDON_POLISH/plan-data/side-findings/CombatTrail.md`
(S-1, S-2, S-4). No GitHub issue is opened for any of them.

## Amendments

1. **Lanes > General: *Both lanes* goes first, and the row is declared in `settings/Lanes.lua`.**
   Order on the tab: *Both lanes* (Lock the lanes) → *Lane* (Enable this lane, Link to Player
   lane) → the linked hint → the acts. The proposal put *Both lanes* after *Lane*, which would leave
   the "Linked to the Player lane…" hint under the *Both lanes* heading, away from its switch
   (options-ui-§14, linked vocabulary: the hint sits directly under *Link to <Source>*; options-ui-§7:
   a note sits under the heading of the subject it explains), and would split the per-lane acts from
   the per-lane rows. Remove the row from `MasterControls{ extra }` (`settings/General.lua:87-91`) and
   declare it once in `settings/Lanes.lua` with `page = "lanes"`, the General group, `subgroup =
   L["Both lanes"]`, no `lane` stamp, `default = G.lanesLocked`, `onChange = NS.ApplyLanesLocked`,
   and an explicit `order` that sorts it before the lane rows (01_INVENTORY.md 1.2: a file numbers its
   own rows). `general.lanesLocked` stays on `WRITE_THROUGH` (`settings/Schema.lua:141`).
2. **Lock the lanes' tooltip is rewritten.** Today's "…Locked above leaves the lanes alone" is
   false on the Lanes page. New text, to this effect: "Keep Edit Mode from showing the move boxes of
   both lanes. Untick to show them now, as /ct lanes unlock does; /ct lanes lock and /ct lanes unlock
   set this box." Every new or rewritten location string in this change follows options-ui-§21
   exactly: the path ends at a page, tab or subsection, and the control is quoted by its own label
   beside it, never as a path step. So `notes.locked` reads "It leaves the lanes alone: Lock the lanes,
   on Lanes > General > Both lanes, locks them.", and the Race window help tip
   (`modules/RaceWindow_States.lua:146`) reads "Race clock, on Race mode > Race window > Clock, picks
   what shows here."
3. **Show DPS HUD in combat is declared in `settings/Hud.lua` and its tooltip is corrected.** Remove
   it from the extras (`settings/General.lua:83-86`) and declare it directly after `hud.show` in
   *When it shows*, with `page = "hud"`. Today's tooltip ("Open the DPS HUD whenever you enter
   combat. Off, it opens only when you show it.") is wrong twice: it opens on the first hit, not on
   entering combat, and a race's fight opens it either way (`modules/Hud.lua:257`). New text, to this
   effect: "Let the DPS HUD open itself on each fight. Off, it opens only when you show it, or for a
   race. Needs Show the HUD: On each fight's first hit."
4. **No case may go vacuous.** `tests/test_settings.lua:62-75` (the extras count) must not be left
   "falling to zero and staying green". Rewrite it to pin the new shape: the composer is given no
   `extra`, `general.lanesLocked` is stamped `lanes` under *Both lanes* and drawn first on the Lanes
   General tab, `general.hudInCombat` is stamped `hud` and drawn directly after `hud.show`, each with
   a `-- red under:` comment naming the mutation it dies under (restoring either extra; moving
   *Both lanes* after *Lane*).
5. **S3 lands in Phase 2b, strings only.** Every per-window scale and opacity tooltip listed in S3
   (`settings/Hud.lua:200,292`, `settings/Log.lua:116-121`, `settings/History.lua:132`,
   `settings/Lanes.lua:203,342-345`) ends with options-ui-§21's tail, "Multiplied by Master scale on
   the General page > Master controls." or the opacity form, and the detached window's *Window
   opacity* stops naming the DPS HUD's opacity. No reader changes.
6. **Combat Sequence > General: the subsection is *Where it shows*, not *Showing it*.** It holds
   *Show the Combat Sequence* and *Where the Combat Sequence lives*; "it" in a heading names nothing,
   and the old *Where it lives* stem is the subject both rows share.

Docs, smoke rows, the case inventory and the README badge follow the proposal's §3 and §4 lists,
with the amended orders and strings. Phase 2b never fills a smoke *Result*.
