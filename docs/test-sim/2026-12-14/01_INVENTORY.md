# Test and sim mode re-look 2026-12-14 — 01 Inventory (Ka0s Combat Trail)

Phase 1 of `/dev-copilot:wow-test-sim-mode-data` (dev-copilot 2.30.0), read-only on addon code, run on
branch `feat/2026-12-14-test-sim` at `52b5a5a`.

**Focus area.** This re-look covers the features the 2026-12-13 issue batch added, merged 2026-12-14:

- **MIN-CT** (`ef19d76`, WowAddonStandards#31): the stock minimize mark folds the DPS HUD, the Race
  window (Retail), the Results window and the detached Combat Sequence window to their title bands.
- **TB-CT** (`755c767`, owner ruling D3): the title bar can no longer be hidden. `hud.window.titleBar`
  is retired, and schema step 14 drops it.
- **CT-REV** (`9f80795`): `Identity.WhoLine` draws the name alone when there is no spec name, so the
  footer names a WoW Forever character that has no talent tree read.

The standards check and the inventory still cover the whole addon. The 2026-12-09 bundle
(`docs/test-sim/2026-12-09/`) is the last whole-addon re-look. This bundle does not redo it: it
re-reads only what changed since, plus every surface the focus features reach.

## Sources

- **Standard:** v2.132.0 (2026-12-14). Read from the sibling `../WowAddonStandards` checkout, which is
  clean, on `master`, and whose HEAD `8980ee5` equals `git ls-remote origin master`, so it may stand
  in for the raw fetch. Every section file was found by following the Sections list in
  `standards/STANDARDS.md`. `preview-mode` and `standalone-windows` (*The minimize mark*, *Window
  chrome geometry*) were read whole. Their neighbors were read for the rules the focus rows touch:
  `options-ui`, `launcher`, `slash-commands`, `skinning`, `frame-layering`, `compat`, `clients`,
  `client-quirks`, `forever-quirks`, `events-frames-taint`, `localization`, `savedvariables`,
  `library-stack`, `testing`, `automated-tests`, `documentation` and `anti-patterns` (#97, #118,
  #126, #128, #133).
- **Library:** LibKa0s v1.133.0 (root `CLAUDE.md:63`). The vendored `libs/LibKa0s/Sim.lua` is
  `LibKa0s-Sim-1.0` minor 9, `SimPanel.lua` 13, `SimTimeline.lua` 3 and `SimPanelRender.lua` 7. The
  Sim document read is `git -C ../LibKa0s show v1.133.0:docs/api/Sim/version-9.3.13.7-docs.md`. The
  parts used are *The host contract (H1–H10)* (H4, H5 and H8 above all), *What the library enforces,
  and what it only documents*, the descriptor table and *Sample characters* (minor 9 adds the sample
  "you", LibKa0s#138). The fold is `LibKa0s-Widgets-1.0`'s `Fold` and WidgetsHeader minor 5's
  `spec.minimize`.
- **Clients:** `retail+forever` (`scripts/roster_clients.py CombatTrail`). Every matrix carries a
  Retail and a Forever column.
- **Documented deviations** (`docs/ARCHITECTURE.md:375`): three rows, for the `/ct` slash, the
  Retail-only `Bindings_Mainline.xml` and the owner-look option defaults. None touches test mode, the
  simulator, the fold or the title bar.
- **Earlier answers:**
  - `docs/automated-tests/20261210-233338/ANALYSIS.md:98` answers *Refreshed*, citing the 2026-12-09
    re-look.
  - The 2026-12-09 bundle deferred two rows, carried forward in 03: **TS-10** (no `race-canceled` or
    `race-restart` scenario, and no TIME_UP) and **TS-15** (Retail's sample gear, trinket and potion
    are The War Within Season 1 items; `modules/MockFights.lua:64` still names 212000 to 212454).
- **Fresh audit:** no audit or review bundle is newer than the batch (`docs/audits/2026-12-08`,
  `docs/reviews/2026-12-08`), so none grades the fold or the title bar.

## 1.1 What the focus features draw

### The minimize mark (MIN-CT)

Each adopting window carries `W.HeaderButtons`' `spec.minimize` and one `W.Fold` built by
`NS.MakeFold` (`core/WidgetsSetup.lua:278-300`) with `resize = false`. Folded, the window draws at
`NS.FoldHeight()`, and the fold never writes the saved size or place.

| Window | Folded state (stored in the profile) | Folded, what hides | Code |
|---|---|---|---|
| DPS HUD | `hud.window.folded` (skipRender row) | the bodies, the footer, the grip, the docked Combat Sequence drawer (its repaint stops), the strip | `modules/Hud_Chrome.lua:65-86`, `modules/Hud.lua:622-633`, `:810-816`, `:990-998`, `modules/Hud_Log.lua:237-241` |
| Race window (Retail) | attached: the HUD's fold; detached: `raceWindow.folded` | the body, the footer, the strip, the grip; attached, its own mark hides | `modules/RaceWindow.lua:111-117`, `:233-240`, `:303-304`, `:374-384`, `:430-440`, `:1102-1111` |
| Results window | `results.window.folded` (raw, kept by Reset position) | the tabs, their rule, the body, the footer, the grip, the strip | `modules/Results.lua:26-31`, `:123-129`, `:353-364`, `:501-524`, `:642-654`, `:923-926` |
| Detached Combat Sequence | `sequence.window.folded` (skipRender row) | the body, the footer, the strip, the grip; its repaint timer stops | `modules/LogWindow.lua:60-66`, `:119-121`, `:341-350`, `:530-553` |

**The mode marker while folded.** Every window hides its strip when folded and writes a word into its
title instead:

| Window | Folded title in test mode | Folded title in a sim | Code |
|---|---|---|---|
| DPS HUD | *Combat Trail (sample)* | *Combat Trail (sample)* | `modules/Hud.lua:632` |
| Race window | *Race (sample)* | *Race (sample)* | `modules/RaceWindow.lua:439` |
| Results window | *Combat Trail — Results · Test* | *Combat Trail — Results · Test* | `modules/Results.lua:651-653` |
| Detached Combat Sequence | *Combat Trail · Combat Sequence (sample)* | the same | `modules/LogWindow.lua:544-546` |

Three of the four windows also hide that title text whenever *Show title* (`hud.window.title`) is off:
`modules/Hud.lua:644`, `modules/RaceWindow.lua:451` and `modules/LogWindow.lua:361` call
`f.title:SetShown(A.On("hud.window.title"))`. The Results window has no *Show title* option. The
addon already has the mode's localized tag, `Preview.ModeTag()` (`modules/Preview.lua:97`), which
answers `L["SIM"]` in a sim and `L["TEST"]` otherwise. The toast and the call-out use it; the folded
titles do not.

**States.** Folded and expanded; folded across `/reload` and a profile switch; folded with test mode
on, with a sim running, and with neither; folded with *Show title* off; the Race window attached
(following the HUD) or detached (its own); a fold in combat (no adopting window hosts a secure child,
so each folds in combat); expanding after a sim's beats (the drawer and the detached window catch up
with the lines added while folded); the sim's *Results window* step opening a folded Results window.

**Event-driven, in the player's words.**

1. *I fold the HUD mid-fight and expand it after: the Combat Sequence catches up.*
2. *I fold the HUD while racing (Retail): the Race window folds beside it, and the race still ends.*
3. *A fight ends while the Results window is folded: it stays folded.*

### The title bar always shows (TB-CT)

The DPS HUD, the Race window and the detached Combat Sequence lost every path that hid their title
bar, and each still docks its strip under that bar (`dock = "title"`). A stale stored
`hud.window.titleBar = false` hides nothing (`modules/Hud.lua:644`, `modules/RaceWindow.lua:392-397`,
`modules/LogWindow.lua:151`). Schema step 14 drops the key (`core/Database.lua:175-178`, `:326-332`).
The Results window never had the option.

### The footer with no spec name (CT-REV)

`Identity.WhoLine` (`modules/Identity.lua:304-312`) now adds each part on its own. The DPS HUD's
footer (`modules/Hud_Chrome.lua:102-113`) and the Race window's (`modules/RaceWindow.lua:826`) draw
it. A real WoW Forever `who` has no `specName` when no talent point is spent: below level 10, or
after a talent reset (`readTrees`, `modules/Identity.lua:164-176`, `:196-207`). A Retail `who` has a
spec at every level test mode draws.

**States:** *<spec> · <name>* (the usual), *<name>* alone (no spec name: WoW Forever), and empty (a
`who` with neither, which no live read produces).

## 1.2 The inventory of test and sim data

Discovery ran both of the playbook's commands. The name list is the same as on 2026-12-09. The switch
grep adds no new file; the batch added only the fold's and the strip's branches inside the files
already listed. Groups A to H below record only what the batch changed or what the focus rows read.
Everything else stands as `docs/test-sim/2026-12-09/01_INVENTORY.md` recorded it, plus that bundle's
Phase 2 commits (its `04_PLAN.md` ledger).

### A. Test mode

- **Switch and handler:** unchanged. `Preview.Start`/`Stop` go through `NS.ToggleTestMode`. The
  surfaces are the `test` verb (`settings/Slash.lua:312-318`), the Master-controls row, the launcher
  and the skin picker's eye.
- **State words:** Retail only, `/ct test race [idle|armed|running|result]` (`modules/Preview.lua:71`,
  `:452-478`). `doTest` routes only the word `race`. Any other word is ignored and toggles plain test
  mode (`settings/Slash.lua:315-317`).
- **The held fight:** `holdFight` (`modules/Preview.lua:248-253`) builds the HUD's sample through
  `MockFights.Sample`. Its `who` is `MockFights.Character("me")` (`modules/MockFights.lua:259-266`,
  `:728-739`), which always carries `specID`, `specName` and, on WoW Forever, `specIcon` and
  `trees = { 31, 20, 0 }` (`:53-57`).
- **Fold and title bar:** test mode reads no fold key and writes none. The fold is the player's: they
  fold any of the four windows with its mark while test mode is on, and the strip and title then
  follow (the table in 1.1). Test mode never sets `hud.window.titleBar`. No data set, step or
  showcase names the retired key: the grep over shipped files outside `libs/`, `tests/` and the
  frozen stores finds it only in the migration and in comments.
- **No held state draws the footer with no spec name.** Every sample `who` carries a spec name on
  both clients.

### B. The unlock preview

None. Combat Trail has an explicit test mode, so the exception in preview-mode does not apply.

### C. The simulator

- **Setup, descriptor and scenarios:** unchanged since 2026-12-09. They are `core/SimSetup.lua`,
  `modules/Sim.lua:331-358` (the descriptor) and `:49-60` (the five fight scenarios), plus Retail's
  eight race scenarios (`modules/SimRace.lua`).
- **The fold under a sim:** no step folds or expands a window, and none can. The fold is a stored
  profile key (standalone-windows, *The minimize mark*: stored like the lock), and a simulated event
  never writes SavedVariables (preview-mode, *The in-game simulator*, MUST NOT; the Sim document's
  H4). A sim therefore respects whatever the player folded:
  - The fight's beats still run while the HUD is folded. The drawer's sample lines are added through
    CombatLog's sample seam, and the drawer repaints them on expand.
  - The *Fight-over card* step draws into a folded body.
  - The *Results window* step (`Preview.OpenResults`, `modules/Preview.lua:111-116`) opens the
    Results window folded if it was left folded. Its title then reads *… Results · Test* during a sim
    (1.1).
- **The step panel** docks beside `dockFrame()` (`modules/Sim.lua:303-313`), which is the HUD or the
  Race window, folded or not. It stays on screen for the whole session (H8), so a sim with every
  window folded is still marked.

### D. One-shot previews and showcases

Unchanged. No showcase step names the fold or the title bar.

### E. Sample people

Unchanged. Every person comes from `Sim.Sample` and `Sim.SampleCrowd` (`modules/MockFights.lua:69-111`).
The `notree` state proposed in 03 (TS-3) keeps the library's person and drops only the fight
snapshot's talent read. A Forever character's identity is still *First Surname* with no realm shown,
so rule 3 of *Sample characters* is kept: the person has a tree, and that fight's read simply has
none, which is the live state CT-REV fixed.

### F. Suites

Counts: `tests/test_minimize.lua` 16, `test_preview.lua` 21, `test_sim.lua` 15, `test_sim_race.lua`
16, `test_race_preview.lua` 9, `test_real_name.lua` 4 and `test_identity.lua` 48 (one case is
CT-REV's).

- **Fold × mode:** one case, `test_minimize` "a folded window in test mode hides its strip and names
  the mode in its title" (`tests/test_minimize.lua:311-322`). It covers the DPS HUD in test mode
  only. No case folds the Race window, the Results window or the detached Combat Sequence under
  test mode or a sim. No case folds anything during a sim, and none folds with *Show title* off.
- **Fold and SavedVariables:** `test_sim` "a whole newbest session leaves CombatTrailDB byte for
  byte as it was" (`tests/test_sim.lua:420`) plays with every window expanded. No case plays a session
  with a window folded, which is the one state in which the sim reaches a fold's code path.
- **Title bar:** the stale-value cases cover the HUD's strip (`tests/test_window_chrome.lua:137-143`)
  and the Race window's (`:232-237`), and `tests/test_race_window.lua:730-737` covers the Race
  window's chrome. The detached Combat Sequence's strip has no stale-value case.
- **Footer:** `test_identity` "WhoLine draws the name alone when there is no spec name yet"
  (`tests/test_identity.lua:739`) and `tests/test_hud_idle_layout.lua:174-181` (WoW Forever's live
  mock reads no tree) are both `K`: neither runs test mode or the sim. `test_real_name` "the check sees
  the live DPS HUD's footer" now runs on both profiles.

Each of these cases drives the real window and asserts the frame's own state, so it would go red if
the behavior stopped reaching the renderer.

### G. Smoke rows

| Row | Client | Covers | Signed off |
|---|---|---|---|
| SM-CT-MN1 to MN7 | Both (MN3, MN4 Retail) | the fold on each window, live | no (`docs/smoke-tests.md:31`) |
| SM-CT-MN8 | Both | fold the HUD, the Results window and the detached Combat Sequence, then `/ct test` and `/ct sim newbest` | no. Its expectation for the sim pins *Combat Trail — Results · Test* (`:315`) |
| SM-CT-MN9 | Both | the companions carry no mark | no |
| SM-CT-S22 | Both | a stale *Show title bar* off is dropped | no |
| SM-CT-H8, M11, RM94 | Both, Both, Retail | the strips under the title bar in test mode and the sim (amended for TB-CT) | no (amended, re-owed) |
| SM-CT-H26 | Forever | the footer with no talent tree, live | no (`:30`) |
| SM-CT-M19 | Both | no real name in test mode or the sim | no |

No row folds the Race window under test mode or a sim, and none folds anything mid-sim and expands
after it. No row reads the footer with no spec name in test mode.

### H. Docs

- `docs/slash-dispatch.md:62` is the `test` row (the race words only). `:85-95` are the refusals and
  `:96-114` *What the sim does not play, and why*. The fold is not in that list.
- `README.md:133-138`, the usage lines for test mode and the sim, which say nothing of the fold.
- `docs/smoke-tests.md:300-316`, the minimize section.
- The module headers of `modules/Preview.lua` (the state words) and `modules/Sim.lua`.
- `docs/ARCHITECTURE.md`'s Documentation map already registers `docs/test-sim/` as a repo-own frozen
  store (the 2026-12-09 run).

## 1.4 The client split

- **The fold:** on both clients for the DPS HUD, the Results window and the detached Combat Sequence.
  The Race window is Retail only, so its rows are `n/a` on WoW Forever, where `modules/RaceWindow.lua`
  draws nothing.
- **The title bar:** on both clients. The Race window's rows are Retail only.
- **The footer with no spec name:** WoW Forever only. On Retail every `who` test mode or the sim
  draws carries a spec, and rule 3 of *Sample characters* asks a Retail sample for one, so the Retail
  cell is `n/a`. The Race window's footer is Retail only and is `n/a` for this row on both clients.
- **Currency:** the focus features name no game content (no item, spell, encounter or instance id),
  so they add nothing to check per client. TS-15's Retail gear carries over (03).

## 1.5 Secret values and combat

- **The fold in combat:** no adopting window hosts a secure child (`tests/test_minimize.lua:200`), so
  each window folds in combat. Neither mode reaches combat (test mode ends on it, and the sim refuses
  it), so this is `K` plus the live rows SM-CT-MN1 and MN7.
- **Secret values:** the fold reads and writes only its own profile key and frame geometry. No secret
  value reaches it. The footer's parts go through `Secrets.PlainString` (`modules/Identity.lua:308`),
  so a secret spec name is dropped like a missing one. That path is covered by `K` in
  `tests/test_identity.lua` only. The kit's secret simulator is not used there, since `PlainString`'s
  own cases in `tests/test_secrets.lua` cover it.
- **The combat transition:** unchanged since 2026-12-09 (test mode ends on combat and the sim
  refuses it).

## 1.7 The baseline

Run from the repo root on 2026-12-14 at `52b5a5a`, with the output in the session scratchpad.

| Gate | Result |
|---|---|
| `~/.claude/dev-copilot/bin/ka0s-bounded luacheck .` | 0 warnings / 0 errors in 232 files |
| `~/.claude/dev-copilot/bin/ka0s-bounded lua tests/run.lua` (Retail) | 1992 passed, 0 failed, 1 skipped (1993) |
| `KA0S_KIT_CLIENT=forever ~/.claude/dev-copilot/bin/ka0s-bounded lua tests/run.lua` | 1982 passed, 0 failed, 1 skipped (1983) |

The baseline is green under both profiles, so Phase 2 does not wait on it.
