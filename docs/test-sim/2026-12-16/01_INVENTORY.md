# Test and sim mode re-look 2026-12-16 — 01 Inventory (Ka0s Combat Trail)

Phase 1 of `/dev-copilot:wow-test-sim-mode-data` (dev-copilot 2.31.2), read-only on addon code, run on
branch `feat/2026-12-16-pre-release` at `29f90b6`.

**Why now.** The owner asked, on 2026-12-16: "update test/sim mode data (we'll be releasing changes
soon) for all addons that support it". The coming release carries everything on `master` since the
`2.0.0-release` tag. That is `git log 2.0.0-release..HEAD`:

| Commit(s) | What the player meets | Re-looked |
|---|---|---|
| `5f72a7f`, `0c3e00f` (RV-CT) | No real name in test mode or the sim (LibKa0s#138); *Global font scale* retired (schema step 13); the chips default fixed in the docs | 2026-12-14 bundle (C10, SM-CT-M19), re-checked here (fidelity) |
| `9f80795` (CT-REV) | The footer names a character with no spec name | 2026-12-14 TS-3 (`/ct test notree`) |
| `36d8919`, `64e1979`, `ef19d76` (MIN-CT) | The minimize mark folds the DPS HUD, the Race window, the Results window and the detached Combat Sequence | 2026-12-14 TS-1, TS-2, TS-4 to TS-7 |
| `755c767` (TB-CT) | The title bar can no longer be hidden | 2026-12-14 TS-8 |
| `c53d1e7` to `7286e4d` (TS-0 to TS-8) | The 2026-12-14 test/sim fixes themselves | their own ledger |
| `2790703`, `939e69e`, `799b65a` (FF-1, FF-2, FF-REV) | **New since the last re-look.** Every window and both cast lanes fade in and out; General gains a Window tab (*Fade windows and displays*, *Fade-in duration (s)*, *Fade-out duration (s)*) | **this bundle** |
| `eaafd1b` (FF-3) | **New since the last re-look.** A folded window's mode word is the fold's own marker (TEST or SIM in the strip's color after the title), replacing the 2026-12-14 title suffix | **this bundle** |
| `82a4947`, `d379811` (R8B-RV1, R8B-GRIP) | **New since the last re-look.** A locked window hides its resize grip, through the library (LibKa0s Core 22) | **this bundle** |
| `fa0af5b` (R9-SMOKE) | Smoke sign-offs only | n/a |

The 2026-12-14 bundle (`docs/test-sim/2026-12-14/`) re-looked the first four rows and its Phase 2 closed
every gap it found (its `04_PLAN.md` ledger, TS-1 to TS-8 done). This bundle re-reads only what landed
after it, plus the surfaces those features reach, and re-checks the earlier rows' coverage still holds
against today's code. The 2026-12-09 bundle remains the last whole-addon re-look. The standards check
(02) still covers the whole addon's preview and sim surfaces.

## Sources

- **Standard:** v2.134.0 (2026-12-16). Read from the sibling `../WowAddonStandards` checkout, which is
  clean, on `master`, and whose HEAD `4d318fe` equals `git ls-remote origin master`, so it stands in for
  the raw fetch. Every section file was found by following the Sections list in `standards/STANDARDS.md`.
  `preview-mode` was read whole, and `standalone-windows`' *Locking* and *Fading in and out* sections.
  Neighbors read for the rules the rows touch: `options-ui` (§24, the Window tab), `launcher`,
  `slash-commands`, `skinning`, `frame-layering`, `compat`, `clients`, `client-quirks`,
  `forever-quirks`, `events-frames-taint`, `localization`, `savedvariables`, `library-stack`, `testing`
  (§12), `automated-tests`, `documentation` and `anti-patterns` (#97, #112, #118, #126, #128, #134,
  #135).
- **Library:** LibKa0s v1.135.0 (root `CLAUDE.md:63`). The vendored Sim files are `SimPanel.lua` minor
  13, `SimPanelRender.lua` 8 and `SimTimeline.lua` 3, so the Sim document read is
  `git -C ../LibKa0s show v1.135.0:docs/api/Sim/version-9.3.13.8-docs.md` (its newest change: the step
  panel fades, LK-FADE). The parts used are *The host contract (H1–H10)* (H4, H5, H8), the descriptor
  table and *Sample characters*. The fade is `LibKa0s-Widgets-1.0`'s `WidgetsFade` 1; the fold's marker
  is WidgetsHeader 6 (`spec.marker`) and 7 (a locked grip stays hidden on expand); the grip is Core 22's
  `MakeResizable` `isLocked`.
- **Clients:** `retail+forever` (`scripts/roster_clients.py CombatTrail`). Every matrix carries a
  Retail and a Forever column.
- **Documented deviations** (`docs/ARCHITECTURE.md:375-381`): three rows (the `/ct` slash, the
  Retail-only `Bindings_Mainline.xml`, the owner-look option defaults). None touches test mode, the
  sim, the fade, the fold's marker or the grip.
- **Earlier answers:** `docs/automated-tests/20261210-233338/ANALYSIS.md` is the newest with
  `## Preview and simulation data` (*Refreshed*, citing 2026-12-09). The 2026-12-14 bundle carried two
  deferred rows forward, 2026-12-09 **TS-10** and **TS-15**; both are carried again in 03.
- **Fresh audit:** none newer than the features (`docs/audits/2026-12-08`, `docs/reviews/2026-12-08`).
- **Re-vendor bundles:** `docs/revendor/2026-12-15-v1.134.0/` (the fade, the marker, the step panel
  now fading) and `docs/revendor/2026-12-16-v1.135.0/` (Core 22, WidgetsHeader 7: `NS.FoldMarker`
  passes no `font`, so the marker-font change moves nothing here).

## 1.1 What the new features draw

### The fade (FF-2, FF-REV; LibKa0s#98)

The seam is `core/WidgetsSetup.lua:315-385`: `NS.FadeShow`, `NS.FadeHide`, `NS.FadeShown` (the
logical state), `NS.FadeEnded` (the fade's own end-of-fade `Hide`, never the player's close) and
`NS.FadeAlpha` (the resting alpha). The config is `general.fade`, `general.fadeIn` and
`general.fadeOut` (`settings/General.lua`, the Window tab; defaults on, 0.2 s, 0.2 s), registered once
with `W.RegisterFade`.

| Surface | Show / hide through the fader | "Is it up" (logical) | Resting alpha |
|---|---|---|---|
| DPS HUD | `modules/Hud.lua:897`, `:837-843`, `:1400` | `:356-358` | `modules/Hud_Appearance.lua:347` |
| Race window (Retail) | `modules/RaceWindow.lua:966`, `:903`, `:1298` | `:217-218` | its appearance |
| Results window | `modules/Results.lua:749`, `:847`, `:675` | `:601-602` | `:825` |
| Compare, gear view, Fight Timeline | `modules/Results_Compare.lua:844`, `Results_Gear.lua:694`, `Results_Timeline.lua:935` | each `:870`, `:719`, `:982` | each Master opacity |
| Detached Combat Sequence | `modules/LogWindow.lua:586`, `:560` | `:98-99` | `:380` |
| Player and Pet lanes | `modules/LaneRender.lua:698-704`, `:665`, `:773` | `:749-751` | `:698` |
| Library windows (debug console, perf panel, **sim step panel**, copy window) | the library | the library | the library |

The docked Combat Sequence drawer is part of the HUD and fades with it (FF-2's decision). Icons on a
lane never fade (C8). Each window's `OnHide` skips the fade's own `Hide` (`NS.FadeEnded`), so Escape is
still the player's close and closes at once.

**States:** fade on and off; each duration at 0 and at 1 s; a show, a hide, a second press during a
fade-out (reverses from where it stood); Escape during a fade-in; a window's opacity, Master opacity
and a lane's in- and out-of-combat alpha as the resting alpha; a profile switch with other durations;
General visibility hiding and returning a window.

**How the two modes reach it** (the rows this bundle exists for):

- **Test mode opens and lets go of windows.** `Preview.Start` notes whether the HUD was closed
  (`opened = not NS.Hud.IsShown()`, `modules/Preview.lua:441`) and the held view's `Hud.Refresh` shows
  it through `NS.FadeShow`. It opens the Results window through `Preview.OpenResults`
  (`modules/Preview.lua:146-151`, `resultsOpened`). On Retail `/ct test race <state>` shows the Race
  window (`modules/Preview.lua:330`). `Preview.Stop` and `release` (`:534-540`) hide what the preview
  opened, through `NS.FadeHide`. A stop for combat (`Preview.Stop("combat")`) does the same; no window
  here is secure (`tests/test_minimize.lua:200`), so each fades out in combat, which the fade section
  allows for a non-secure frame.
- **Every lane shows while either mode is on** at full opacity (`modules/LaneVisibility.lua:165-166`),
  so a lane set to *In combat* fades in when test mode starts and out when it stops.
- **The sim** opens the HUD at *Combat starts* and the Results window at its *Results window* step
  (`modules/Sim.lua:234-238`, through `Preview.OpenResults`); the race scenarios (Retail) open the Race
  window. The step panel itself is the library's and fades with this addon's config (FD10).
- **A press of `/ct test` during the HUD's fade-out** starts test mode again with `opened` re-noted
  from the logical state, so the HUD turns back from where it stood.

### The fold's own mode marker (FF-3)

`NS.FoldMarker(mode)` (`core/WidgetsSetup.lua:302-312`) is passed as `spec.marker` by all four folding
windows: `modules/Hud_Chrome.lua:87`, `modules/RaceWindow.lua:383`, `modules/Results.lua:364`,
`modules/LogWindow.lua:349`. Folded in test mode or a sim, the fold writes TEST or SIM after the title
in the skin's `strip.test` or `strip.sim` color at full strength. Each window's strip logic calls
`fold:RefreshMarker()` when its mode moves (`modules/Hud.lua:631`, `modules/RaceWindow.lua:442`,
`modules/Results.lua:656`, `modules/LogWindow.lua:548`). The 2026-12-14 title suffix is gone; titles
keep their own words. `Preview.TitleText`/`WriteTitle` (`modules/Preview.lua:105-132`, `TitleText` at `:114`, `WriteTitle` at `:128`) remain only for
an install with no Widgets library (no strip, no fold). `strips` is not passed (FF-3's decision: each
window's strip logic hides its strip while folded).

**States:** folded in test mode, in each race state word (Retail), in `notree` (WoW Forever), in a sim
and a race sim; expanded (marker gone, strip back); the mode ending while folded; *Show title* off
(title hidden and empty, the marker where the title starts); every skin (amber and cyan per skin); no
Widgets library (the title carries the tag).

### The locked grip (R8B-GRIP)

`modules/Sizing.lua` passes `isLocked` to `NS.MakeResizable` and offers `Sizing.SyncGrip`, called from
every lock route. The DPS HUD, the Race window (Retail) and the detached Combat Sequence hide their
grip while locked, refuse a locked press, and keep it hidden on an expand while locked. The Results
window and the Fight Timeline have no lock and keep their grip.

**States:** locked, unlocked, locked while folded then expanded, locked while hidden then shown, each
lock route (`/ct lock`, the row, the launcher, the title bar's mark, the Combat Sequence's own lock, a
profile switch, Reset all). None of it reads test mode or the sim: the lock is the player's stored
`general.locked` (and `sequence.window.locked`) in every mode.

### Event-driven, in the player's words

1. *I turn test mode on and the HUD, the Results window and my lanes fade in; I turn it off and they
   fade out.*
2. *I press `/ct test` twice quickly: the windows turn back rather than blink.*
3. *The sim's last step opens the Results window and it fades in; when I stop the sim it fades out.*
4. *A window I folded says TEST or SIM in its title band, in the strip's color.*
5. *I lock the frames and the HUD's corner grip disappears, in test mode or out of it.*

## 1.2 The inventory of test and sim data

Both discovery commands were run. The name list is unchanged since 2026-12-14 (no new `Mock*`,
`*Sample*`, `*Preview*` or `*Sim*` file). The switch grep adds no new file: the features since then
changed branches inside the files already listed. Groups A to H record only what changed or what the
new rows read; everything else stands as the 2026-12-09 and 2026-12-14 inventories recorded it.

### A. Test mode

- **Switch and handler:** unchanged (`NS.ToggleTestMode`; the `test` verb, the Master-controls row,
  the launcher and the skin picker's eye).
- **State words:** Retail `race [idle|armed|running|result]`; WoW Forever `notree`
  (`modules/Preview.lua:494`, `:517`). Nothing new since 2026-12-14.
- **Data sets:** unchanged. The held fight (`MockFights.Sample`), the sample history
  (`MockFights.Dataset`), the sample rotation on the lanes, the sample race (Retail). All seeded,
  session-only.
- **What turns it off:** combat (`FIGHT_STARTED`), a real race's arm (Retail), its own switch, Reset
  all settings, the stand-down. Unchanged.
- **New reach:** every window and lane test mode opens or lets go now fades (1.1). Test mode writes
  no `general.fade*` key and no lock key.

### B. The unlock preview

None. Combat Trail has an explicit test mode.

### C. The simulator

Unchanged since 2026-12-09: `core/SimSetup.lua`, the descriptor in `modules/Sim.lua`, five fight
scenarios (`modules/Sim.lua:53-61`, each five steps, `:234-238`) and Retail's eight race scenarios
(`modules/SimRace.lua`). New reach: the HUD at *Combat starts*, the Results window at *Results window*
and the Race window in a race scenario open through the fader, and the step panel fades (library).
No step folds, locks or changes a fade setting: each is a stored profile key, and a sim never writes
SavedVariables (H4). `docs/slash-dispatch.md:96-123` lists the fold among what the sim does not play;
it does not list the lock or the fade settings.

### D. One-shot previews and showcases

Unchanged (the Test toast, the new-best toast's preview, the call-out sample). None names the fade,
the marker or the grip.

### E. Sample people

Unchanged. Every person comes from `Sim.Sample` and `Sim.SampleCrowd` (`modules/MockFights.lua`), and
`tests/test_real_name.lua` holds every view of test mode and every scenario to no real name. The new
features draw no person.

### F. Suites

- **Fade:** `tests/test_fade.lua`, 15 `test(` blocks, one of them looped over the Results window's
  three companions. Each drives the real window under `W.FadeMode("live")` and steps it. Every case
  opens and closes windows by their live verbs and toggles (`NS.Hud.Show`, the toggle keys, General
  visibility, a lane's *Show* rule). **No case turns test mode or a sim on**: the windows the preview
  opens and lets go, the lanes it forces on, the sim's *Results window* step and a `/ct test` pressed
  again inside a fade-out are reached only with the kit's instant fade (`LIBKA0S_FADE_MODE =
  "instant"`), where every fade ends inside its call and the fade path is not observed.
- **The fold's marker:** `tests/test_minimize.lua:320` (the HUD in test mode, marker on, title its own,
  gone on expand), `:368` (all four windows, TEST in test mode and SIM in a sim, gone when the mode
  ends), `:405` (*Show title* off), `:445` (the paint, amber and cyan); `tests/test_sim.lua:507` (the
  Results step opens folded, its band marked); `tests/test_sim_race.lua:538-550` (the Race window under
  a race scenario); `tests/test_race_preview.lua:303-307` (each race word under a folded Race window).
  `tests/test_window_chrome.lua` pins the no-library title tag. Each asserts the fold's own marker
  (`fold:MarkerShown()`, `fold:Marker():GetText()`), so each goes red if the marker stops reaching it.
- **The grip:** `tests/test_grip_lock.lua`, 8 cases (three characterization, four library, the
  Results no-lock pin). None runs a mode, and none needs to: no grip path reads the preview.
- **The earlier rows:** the 2026-12-14 cases (TS-1 to TS-8) are all present and green in today's
  baseline; FF-3 rewrote the folded-word ones to the marker.

### G. Smoke rows

| Row | Client | Covers | Signed off |
|---|---|---|---|
| SM-CT-FD1 to FD12 | Both (FD6 Retail) | the fade, live: the Window tab, each window and lane, double presses, opacity, 0 and 1 s, fade off (FD10 includes the sim step panel), General visibility, a profile switch | yes, owner-marked 2026-12-16 (`docs/smoke-tests.md:33`) |
| SM-CT-MN8, MN10, M20, M22, M23 | Both (M23 Retail) | the fold's marker in test mode and the sim, *Show title* off, the skins | yes, owner-marked |
| SM-CT-GL1 to GL4 | Both (GL3 Retail) | the locked grip, live | yes, owner-marked (`:34`) |
| SM-CT-M1 to M23 | per row | test mode and the sim | per the sign-off table |

**No row fades a window by turning test mode or a sim on or off.** FD10 opens the sim's step panel,
not the windows the sim opens. No row presses `/ct test` twice inside a fade-out.

### H. Docs

- `docs/slash-dispatch.md:62-63` (the `test` and `sim` rows), `:84-94` (the refusals), `:96-123`
  (*What the sim does not play, and why*). Its first bullet, *The HUD opens on the pull and fades N s
  after*, uses "fades" for the HUD's older auto-hide after a fight (`Hud.LEAVE_DELAY`), not the window
  fade; neither the fade nor the lock is in the list.
- `README.md:134-136` (test mode and the sim) and `:145-146` (the fade).
- `docs/smoke-tests.md:303-355` (the minimize, fade and locked-grip sections) and `:456-482`
  (section 8, test mode and the sim, ending at SM-CT-M23).
- `docs/ARCHITECTURE.md:327` registers `docs/test-sim/<date>/` as a repo-own frozen store.

## 1.4 The client split

- **The fade:** both clients for the HUD, the Results window and its companions, the detached Combat
  Sequence and both lanes. The Race window is Retail only (`n/a` on WoW Forever).
- **The fold's marker:** both clients for three windows; the Race window's rows Retail only. The
  `notree` word (WoW Forever) folds like plain test mode.
- **The grip:** both clients; the Race window's row Retail only.
- **Currency:** the three features name no game content (no item, spell, encounter or instance id).
  The 2026-12-09 TS-15 Retail sample gear carries over: `modules/MockFights.lua:65` still names 212000,
  212002, 212004, 212454 and 212395, and `modules/MockRotations.lua:51` the trinket 212454.

## 1.5 Secret values and combat

- **The fade in combat:** none of the routed frames is secure or protected (`tests/test_minimize.lua:200`
  holds that no folding window hosts a secure child; the lanes are plain frames), so a fade-out may run
  in combat. Test mode ending on combat fades its windows out then. The library finishes every fade-out
  under way at combat start (standalone-windows, *Fading in and out*). Neither mode reaches combat
  (test mode ends on it, the sim refuses it), so the combat end of test mode is `K` (the 2026-12-09
  combat-end cases, run with the instant fade) and `M:SM-CT-M2`.
- **Secret values:** the fade reads only its own profile keys and frame alpha; the resting alpha is
  built from `Secrets.PlainNumber` on the opacity settings (`modules/LogWindow.lua:380`). The marker
  reads the preview's mode and the skin. The grip reads the lock. No secret value reaches any of them.
- **The combat transition:** unchanged since 2026-12-09.

## 1.7 The baseline

Run from the repo root on 2026-12-16 at `29f90b6`, output in the session scratchpad.

| Gate | Result |
|---|---|
| `~/.claude/dev-copilot/bin/ka0s-bounded luacheck .` | 0 warnings / 0 errors in 234 files |
| `~/.claude/dev-copilot/bin/ka0s-bounded lua tests/run.lua` (Retail) | 2028 passed, 0 failed, 1 skipped (2029) |
| `KA0S_KIT_CLIENT=forever ~/.claude/dev-copilot/bin/ka0s-bounded lua tests/run.lua` | 2018 passed, 0 failed, 1 skipped (2019) |

The baseline is green under both profiles, so Phase 2 does not wait on it.
