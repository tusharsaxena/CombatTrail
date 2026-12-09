# Settings rework 2026-12-09 — 03 Plan (Ka0s Combat Trail)

Phase 2b of `/dev-copilot:wow-settings-rework`, run from `02_PROPOSAL.md` (committed in `044f477`) as
`APPROVAL.md` amends it (decision approve-amended, committed in `5a47995`), against the Ka0s WoW Addon
Standard v2.128.0 and LibKa0s v1.129.0. `01_INVENTORY.md`, `02_PROPOSAL.md` and `APPROVAL.md` are
frozen from approval on; only the ledger below moves.

**Branch.** The run lead's fence keeps this work on `feat/2026-12-09-addon-polish`, which was already
checked out, instead of the command's own `feat/<date>-settings-rework`. No branch was created.

## The approved layout

Every schema path, internal page key and `*_TAB_ORDER` key stays. Only `page`, `group`, `subgroup` and
declaration order moved, plus the words.

| Page | Tabs, in strip order | What changed |
|---|---|---|
| General | Master controls, Skin, Keybindings | The two extras left (none remain). *Lock frame* gains the composer's `notes.locked`: "It leaves the lanes alone: Lock the lanes, on Lanes > General > Both lanes, locks them." |
| Lanes | General, Size and position, Icons, Background and border, Ticks and labels, Visibility, Ignored spells | General: *Both lanes* (Lock the lanes, `general.lanesLocked`, stamped `lanes`, no `lane` stamp, `order = 0`) first, then *Lane*, the linked hint, the acts. The session *Unlock the lanes* row is gone. Icons' first subsection *Icons* is now *Display*. Defaults tooltip names Lock the lanes |
| DPS HUD | Behavior, Layout, Clock and figures, Damage chart, Spell rows, Window | *Show DPS HUD in combat* (`general.hudInCombat`, stamped `hud`) directly after *Show the HUD* in *When it shows*, tooltip corrected. Spell rows: *Size* and *Icons* merge into *Height and icons* |
| Combat Sequence | General, Docked drawer, Detached window, Order and display, What to show, Storage, Results window (was 8 tabs) | First tab renamed *General* (key `sequence`): the switch unheaded, then *Where it shows*. Docked drawer and What to show lose their subsections. Detached window: *Rows*, *Lock, scale and opacity*. Order and display: *Order*, *Size*, *Columns* (Time moved in), *Color-blind safety* (Row washes, from the retired *Colors* tab). Storage: the switch unheaded, *Limits*, *Saved*. Last tab renamed *Results window* (key `results`) |
| History | Recording filters, History, Results window, Usage, Training dummies, New-best toast | Results window: *Sharing* merges into *Behavior*. Defaults tooltip names the hidden buffs |
| Race mode | General, End of the race, Callout, Scoring rules, Race window (was 4 tabs) | General (key `race`): the note, the switch unheaded, *Starting a race* (length, Arm on a training dummy), *Near a training dummy*. End of the race (new key `finish`): *Countdown*, *At the buzzer*. Scoring rules (key `late`, was *Late-cast ignore list*): *When a race is flagged* (grace, restart gap), then *Late-cast ignore list* over the hook-drawn list. Race window: *Clock* (Race clock), *Place* |
| Landing, Profiles | | Unchanged |

## The owner's answers (APPROVAL.md, given by the run lead on the owner's behalf)

| # | Answer |
|---|---|
| Q1 | A, amended: Lock the lanes on Lanes > General > Both lanes, declared once in `settings/Lanes.lua`; the session Unlock row dropped |
| Q2 | A, amended: Show DPS HUD in combat on DPS HUD > Behavior > When it shows, directly after Show the HUD, declared in `settings/Hud.lua`. Retiring it is side finding S-4 |
| Q3 | A: the Combat Sequence page's last tab is *Results window* |
| Q4 | A: no new page; the History Defaults tooltip names everything it empties, the hidden buffs included |
| Q5 | A, as side finding S-1 (retire `general.fontScale` by migration), not in this rework |
| D1 to D8 | All accepted; the kept one-row subsections ratified (*Both lanes*, *Color-blind safety*, *Ability timeline*, *Combat Sequence section*, *Clock*, *Refresh*, *Fight-over card*). *Refresh* stays on DPS HUD > Behavior |
| S1, S2 | Side findings S-1 and S-2, in the polish run's side-findings file; not in this rework |
| S3 | Folded in, strings only (amendment 5) |
| G1, G2 | G1: the Lanes two-subject tabs stay. G2: binding (General first tabs). Both stay filed in the polish run's gaps file for P4 |
| Amendments 1 to 6 | All applied: the Lanes General order and declaration; the Lock the lanes tooltip and every new location string in options-ui-§21's form; Show DPS HUD in combat declared in `settings/Hud.lua` with its corrected tooltip; the extras case rewritten to pin the new shape; S3's Master tails and the detached window's opacity tooltip; *Where it shows* |

## Claude's calls

- **`order = 0` on Lock the lanes.** Every lane row numbers from 1 in its own file, so 0 sorts the
  unstamped row first on either lane's General tab with no change to `laneRows`.
- **The Lanes General tab keeps `noHeadings`.** It suppresses the group heading only; the *Both lanes*
  and *Lane* subsection headings draw (`libs/LibKa0s/OptionsFlow.lua`, `startSubgroup`), so the host tab
  now hands its rows straight to `RenderRows`.
- **Preview lane's hidden-lane line** read "Unlock the lanes to see it", naming the removed box. It now
  reads "Untick Lock the lanes to see it." (the row is on the same tab, so no location tail).
- **Row height's tooltip** (DPS HUD > Spell rows) reads "Spell bars, on DPS HUD > Layout > Size, sets how
  many rows show." The proposal's "DPS HUD > Layout > Spell bars" put a control in the path, which
  amendment 2 rules out.
- **Test toast and Lock the window** name their General page control as "Reset position, on the General
  page > Master controls" and "Lock frame, on the General page > Master controls", the form amendment 2
  sets. The Race window's *Attach to the DPS HUD* already said "Lock frame on the General page" and was
  left as it was.
- **`L["Race"]` stays in the locale**: the Race window's title still reads it.
- **Strip-order cases.** One per changed page, each with a `-- red under:` comment:
  `tests/test_settings.lua` (no extras; both moved rows pinned, amendment 4), `tests/test_lanes_page.lua`
  (the drawn General tab, headings included, and no Unlock box), `tests/test_hud_page.lua` (Behavior and
  Spell rows), `tests/test_log_page.lua` (every tab's subsections), `tests/test_history_page.lua`
  (Results window and the Defaults tooltip) and `tests/test_race_settings.lua` (every own tab's
  subsections). The Both-lanes-after-Lane mutation was run: it turns two cases red.

## Side findings left alone

Recorded by the run lead in `Ka0sAddonsCommonTasks/docs/2026-12-09-ADDON_POLISH/plan-data/side-findings/CombatTrail.md`:
S-1 (`general.fontScale` has no reader; retire by migration), S-2 (7 sub-pages against options-ui-§4's
threshold, which contradicts its own text), S-4 (retire `general.hudInCombat` into `hud.show` by
migration). Gaps G1 and G2 stay in the gaps file for P4. Nothing else was found along the way.

## Ledger

| # | Step | Status | Commit |
|---|---|---|---|
| 1 | Plan: this file (no branch: the run lead's fence) | done | `641cbb2` |
| 2 | Rows: page, group, subgroup and order on General, Lanes, DPS HUD, Combat Sequence, History and Race mode; the extras removed; the two moved rows declared on their pages | done | `641cbb2` |
| 3 | Hooks: Race mode's `afterGroup` stays keyed by `TAB.late` and fires after the list's skipRender row; `beforeGroup` stays on the first tab | done (no hook moved) | `641cbb2` |
| 4 | Duplicates: the session *Unlock the lanes* row and its helper removed | done | `641cbb2` |
| 5 | Words: locale keys added, renamed and removed in place (`locales/enUS.lua`, `locales/enUS_Race.lua`); the location strings in `core/CalloutSetup.lua` and `modules/RaceWindow_States.lua`; S3's Master tails; the Lanes and History Defaults tooltips; `notes.locked` | done | `641cbb2` |
| 6 | Tests: the layout cases updated, six strip-order cases added, `docs/test-cases.md` regenerated (1934 Retail, 1924 WoW Forever) and the README badge | done | `641cbb2` |
| 7 | Docs: `docs/settings-panel.md`, `docs/schema.md`, `docs/module-map.md`, `docs/testing.md`, `docs/smoke-tests.md` (new layout row SM-CT-S18; step paths in fifteen rows), the settings files' header comments | done | `641cbb2` |
| 8 | Gate: luacheck 0/0; `lua tests/run.lua` 1934 passed, 0 failed, 1 skipped; `KA0S_KIT_CLIENT=forever` 1924 passed, 0 failed, 1 skipped; `pytest tools/seeds` | done | `641cbb2` |
| 9 | Finish: one commit for the rework (`641cbb2`), then this ledger's hashes | done | this ledger commit |

Smoke rows owed: SM-CT-S18 (the layout row) needs the owner's sign-off. The fifteen rows whose step
paths moved keep their sign-offs. Phase 2b fills no smoke Result.
| 10 | G1 and G2, closed by standard v2.129.0 (the polish run's GAPS G-06 and G-31). options-ui-§7 lets a two-subject tab head its subjects by name, so Lanes > Size and position (*Size*, *Position*, then *Layer*) and Background and border (*Background*, *Border*) comply as they stand, and Ticks and labels heads *Ticks* and *Label* in the label's order, with *Now line* and *Label font* naming parts. options-ui-§13 puts *General* first on a feature page rail or no rail, and options-ui-§14 gives a plain feature page no band, so Combat Sequence and Race mode comply as they stand. No code change; the standards reference re-vendored to v2.129.0 | done | this ledger commit |
| 11 | GAPS G-37 and G-11, after LibKa0s v1.130.0: the settings pages' own confirmations (General, History, Lanes) refuse in combat through `O.RefuseInCombat`, and Reset all settings ends test mode through a value-based set | done | 9b32163, 8e12106 |
| 12 | GAPS G-24 (declined upstream, no History-family maker) and side finding S-2. Nothing owed: History > Retention already draws its storage readout and *Purge history…* from `O.TextRow` and `O.InlineButtonPair` (`settings/History.lua`); options-ui-§4 v2.129.0 retires the five-sub-panel SHOULD (GAPS G-01), so S-2's seven sub-pages owe no LoadOnDemand split and no register row | nothing owed | — |
