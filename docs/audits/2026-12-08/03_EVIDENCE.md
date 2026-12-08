# 03 — Evidence: Ka0s Combat Trail

Commit `1ef1141`, standard v2.127.0 read from the sibling checkout `969d90b`. Each `file:line` below
was re-read on 2026-12-08 before it was written, and the quoted text is what is actually on that
line. Every count gives the command that produced it and that command's scope.

**Scopes used:**

| Name | Command | Size |
|---|---|---|
| **Default** | `git ls-files '*.lua' \| grep -vE '^(libs/\|tests/_kit/)'` | 221 files |
| **Load list** | the TOC-derived `loadlist` from the agent prompt | 123 authored `.lua` files |
| **Whole tracked set** | `git ls-files -z` | every tracked file |

## E-1 Standard source

```
git -C ../WowAddonStandards status --porcelain          -> (empty)
git -C ../WowAddonStandards rev-parse HEAD              -> 969d90b85ff0d81d1f0e1d3cd3eb2d8ef96cd27f
git -C ../WowAddonStandards ls-remote origin refs/heads/master -> 969d90b85ff0d81d1f0e1d3cd3eb2d8ef96cd27f
```

`dev-copilot-profile` returned `profile=wow kind=addon reason=toc:## Interface`.

## E-2 LOC census

**Scope:** default. Covers `tests/`. Excludes `libs/` and `tests/_kit/`, which are vendored, and
every non-Lua file.

```
git ls-files '*.lua' | grep -vE '^(libs/|tests/_kit/)' | xargs wc -l | sort -n | awk '$1>=1000'
   1019 tests/test_results_table.lua
   1033 modules/Style.lua
   1035 tests/test_race.lua
   1080 tests/test_combat_log.lua
   1100 modules/Results_Insights.lua
   1128 modules/Results_Timeline.lua
   1135 modules/Results_Fights.lua
   1161 modules/Results.lua
   1248 modules/Results_Table.lua
   1290 modules/RaceWindow.lua
   1291 modules/RaceWindow_States.lua
   1293 tests/test_race_window.lua
   1418 locales/enUS.lua
   1499 modules/Hud.lua
  88876 total
... | wc -l  -> 221
```

- **Over 1500:** 0.
- **Band (1000–1500):** 14 files, of which 3 are `tests/`.
- The load list (`wc -l loadlist.txt`) is 123 files.

## E-3 Lint and harness (all bounded)

```
~/.claude/dev-copilot/bin/ka0s-bounded luacheck .
  Total: 0 warnings / 0 errors in 221 files            (exit 0)
~/.claude/dev-copilot/bin/ka0s-bounded lua tests/run.lua
  1871 passed, 0 failed, 1 skipped (1872 total)         (exit 0)
KA0S_KIT_CLIENT=forever ~/.claude/dev-copilot/bin/ka0s-bounded lua tests/run.lua
  1861 passed, 0 failed, 1 skipped (1862 total)         (exit 0)
```

The one skip in each profile is `test_diagnostics_contract`'s opt-out case. This addon does not opt
out, so the skip is expected.

## E-4 Line endings

**Scope:** whole tracked set.

- `.gitattributes:26` reads `* text=auto eol=crlf`.
- The carve-outs `*.sh text eol=lf` and `*.py text eol=lf` are at `:36-37`.
- Lines 1-84 diff empty against `line-endings-§5`'s client body (`line-endings.md:164-247`), and
  nothing follows line 84.
- Check (e), run verbatim from the agent prompt, printed **`0`**.

## E-5 TOC and logo

- `CombatTrail.toc:29` reads `libs\LibKa0s\LibKa0s.xml`, its only LibKa0s line.
- The `## Interface:` line reads `120105, 16001`.
- Logo header bytes (`od -An -tu1 -N18 media/logos/combattrail.logo.128.tga`) are
  `0 0 2 0 0 0 0 0 0 0 0 0 128 0 128 0 32 8`: type 2, 128×128, 32 bpp.

## E-6 Vendored payload drift

The comparison is pinned to the tag the provenance line names, not to the sibling's `HEAD`.

- `grep -n 'Bundles \[LibKa0s\]' CLAUDE.md` printed:
  `61:Bundles [LibKa0s](https://github.com/tusharsaxena/LibKa0s) v1.124.1 (MIT).`
  The same grep on `README.md` printed nothing. So did the libraries-heading grep on `README.md`.
- `grep -n 'WoW_Addon_Standard' README.md` printed `5:![Standard](...)`, the bare badge form.
- `../LibKa0s` was archived at tag `v1.124.1` into the scratchpad, then:
  - `diff -r <tag>/LibKa0s libs/LibKa0s`: no `differ` lines. 1,632 `Only in <tag>/LibKa0s/media/{icons,sounds}`
    lines, every one an icon or sound the `CLAUDE.md:62-63` declarations do not list. No
    `Only in libs/...` lines.
  - `diff -r <tag>/testkit tests/_kit`: empty.
- `Kit.VERSION` reads 68.

## E-7 Disabled state (slash-commands-§7)

**Scope:** load list.

Census commands:

```
loadlist | xargs grep -nE 'Register(Unit)?Event|RegisterMessage|RegisterBucketEvent' | (code lines) | wc -l  -> 99
loadlist | xargs grep -nE 'Unregister(All)?Events?|UnregisterMessage|UnregisterBucket|CancelTimer|CancelAllTimers|:Cancel\(|SetScript\("OnUpdate", *nil\)' | (code lines) | wc -l  -> 50
loadlist | xargs grep -lE 'function [A-Za-z_.]+\.Suspend\b|\.Suspend *= *function' | wc -l  -> 26
```

Twenty-six `Suspend` implementations match the 26 names in `core/LifecycleSetup.lua:14-16`, which
reads `local MODULES = { "Preview", "LaneCasts", … "BestToast", "Results" }`. I did not read every
`Suspend` body (stated in `01`).

- **The latch.** `core/LifecycleSetup.lua:50-52` reads
  `if Lifecycle then / NS.lifecycle = Lifecycle:New({ / name = addonName,`. Line `:99` is inside
  `NS.ApplyEnabled` and reads `return NS.lifecycle:Set(NS.HOLD_DISABLED, enabled == false)`.
- **The write seam.** `settings/General.lua:118` reads
  `["general.enabled"] = function(v) NS.ApplyEnabled(v) end,`. `settings/Slash.lua:46-47` read
  `{ "enable", … function() doEnabled(true) end }` and `{ "disable", … doEnabled(false) end }`.
- **EditMode callbacks are undone.** `modules/LaneAnchor.lua:498-499` read
  `reg:UnregisterCallback("EditMode.Enter", LaneAnchor)` and `…("EditMode.Exit", LaneAnchor)`.
- **The picker deferral is dropped.** `core/SkinSetup.lua:483-484` read `local function dropPickerDeferral()`
  and `if pickerTarget then pickerTarget:UnregisterAllEvents(); pickerTarget = nil end`. Line `:498`
  calls it from `NS.HideSkinPicker`.

**CT-02, the notice retry:**

| Line | Text |
|---|---|
| `core/SkinSetup.lua:547` | `set = function(v) local g = noticeGlobal(); if g then g.skinNotice = v end end,` |
| `:553` | `if NS.IsStoodDown and NS.IsStoodDown() then` |
| `:555` | `O.SkinNotice(nil, noticeStore, true)` |
| `:560` | `if why == "combat" and not noticeWaiting and type(_G.C_Timer) == "table" and _G.C_Timer.After then` |
| `:562` | `_G.C_Timer.After(NOTICE_RETRY, function()` |
| `:564` | `NS.MaybeShowSkinNotice()` |

A `C_Timer.After` callback has no handle, so `standDown`'s `CancelAllTimers` on the AceTimer mixin
cannot reach it.

**CT-02a, other `C_Timer.After` sites.** Command: `loadlist | xargs grep -n 'C_Timer.After'`. The
code hits:

- `modules/Results.lua:696`: `… C_Timer.After(0, reopenUnderTree) end`
- `modules/Results.lua:1100`: `C_Timer.After(0, restyleNow)`
- `modules/Results_Compare.lua:548`, `modules/Results_Gear.lua:416` and
  `modules/Results_Timeline.lua:402`: `if C_Timer and C_Timer.After then C_Timer.After(0, settle) else settle() end`
- `modules/Sizing.lua:52`: `C_Timer.After(0, function()`

`settings/OptionsSetup.lua:63` (`scheduleTimer = function(fn, delay) C_Timer.After(delay, fn) end,`)
is deliberate, and the reason is written at `:60`: "C_Timer.After, NOT the addon's AceTimer:
stand-down's CancelAllTimers would cancel a pending …". It is not a finding.

**CT-01, the missing suite.** `ls tests/test_disabled.lua` printed "No such file or directory".
`git log --all --oneline -- tests/test_disabled.lua` printed nothing. `grep -n test_disabled tests/run.lua`
printed nothing. With the file absent, all ten steps are absent. The scattered partial coverage is
at `tests/test_slash.lua:141`, `:150` (perf hold) and the `__fireUnconditional` reach assertions at
`tests/test_lane_casts.lua:345` and `tests/test_lane_visibility.lua:402`.

## E-8 Settings and skin

- **CT-04.** `settings/General.lua:58` reads `omit = { visibility = true, scale = true, alpha = true },`.
- **Movable windows.** `grep -c 'SetMovable(true)'` returns 1 in each of `modules/Hud.lua`,
  `LaneAnchor.lua`, `LogWindow.lua`, `RaceWindow.lua`, `Results.lua`, `Results_Compare.lua`,
  `Results_Gear.lua` and `Results_Timeline.lua`.
- **CT-05.** The extras are at `settings/General.lua:78` (`{ path = "general.hudInCombat", …`),
  `:83` (`{ path = "general.lanesLocked", …`) and `:87` (`{ path = "general.debug", type = "bool", sessionOnly = true, default = false,`),
  with `:88` reading `label = L["Debug logging"],`.
  - The rule is `options-ui.md:435`: "there are at most two … A simulator or developer knob is never an extra".
- **CT-06.** `settings/General.lua:146` reads `strings = { TAB_LABEL = L["Look and skin"] },`, and
  `core/SkinSetup.lua:471` reads `NS.SKIN_TAB_KEY = "Look and skin"`.
  - The rule is `skinning.md:46`: "labeled exactly **`Skin`** (its key … stays `Appearance`)".

## E-9 Docs

- **Tier presence.** `ls docs/` was compared against `documentation-§3`'s list. All six Tier 1
  files are present, as are nine Tier 2 files. `taint.md` has its *Not applicable* row.
- **CT-11.** `ls docs/forever-probes.md` printed "No such file or directory", and
  `grep -n forever-probes docs/ARCHITECTURE.md` printed nothing. The trigger evidence is
  `docs/forever-quirks.md:344-345`: "… In combat is / unmeasured: the probe's "pet is separate source"
  line in combat (SM-CT-P4 on Forever) settles it."
- **CT-07.** `docs/testing.md:16` reads
  ``| `~/.claude/dev-copilot/bin/ka0s-bounded lizard -C 15 -x "./libs/*" -x "./tests/_kit/*" .` | Complexity: no function above CCN 15 |``.
  `:30` reads ``- `lizard -C 15` over the authored tree with no warning;``.
- **CT-16.** `docs/schema.md:131` names ``| `Race.Arm` (a successful arm); …`` as the writer, while
  `modules/Race.lua:217` reads `function Race.ForgetLength()` and `:220` reads
  `db.profile.race.lastLength = nil`.
- **The re-vendor store** check (`AUDIT.md`'s recorded-tag sweep, horizon 2026-11-13) printed no
  unrecorded tag. Its eleven bundles match the vendored tags.
- **Citations.** A sweep for in-repo `path:line` citations over the 25 live docs (excluding the
  frozen stores) found 0.
- **Map coverage.** Each of the 24 `.md` files under `docs/`, excluding the frozen stores and the
  hub, has exactly one map row. No row points at a missing file.

## E-10 Layers, private frames, Share

- **CT-09.**
  - `modules/Results_Timeline.lua:264` reads `b:SetFrameLevel(ui.content:GetFrameLevel() + 10)`.
  - `modules/Results_TimelineMarks.lua:214` reads `b:SetFrameLevel(u.content:GetFrameLevel() + 10)`.
  - `core/Constants.lua:78` reads `LEVEL = { LANE = 1, DETAIL = 2, CHART_OVERLAY = 2, COVER = 30, ICON_BAND = 8, LANE_EDIT = 10 },`.
    None of those members is used at the two sites.
- **CT-08.**

  | Line | Text |
  |---|---|
  | `modules/LaneVisibility.lua:308` | `NS.SafeRegisterEvent(f, event, nil, NS.rejectedEvents)` |
  | `modules/Loadouts.lua:401` | `eventFrame = CreateFrame("Frame")` |
  | `modules/Loadouts.lua:406` | `NS.SafeRegisterEvent(eventFrame, event, nil, NS.rejectedEvents)` |
  | `modules/LaneAnchor.lua:539` | `NS.SafeRegisterEvent(eventFrame, "PLAYER_ENTERING_WORLD", nil, NS.rejectedEvents)` |
  | `modules/Probe.lua:726-727` | `NS.SafeRegisterEvent(frame, "PLAYER_REGEN_DISABLED", …)` and `"PLAYER_REGEN_ENABLED"` |
  | `modules/CombatLog.lua:635` | `if not refused[event] and not NS.SafeRegisterEvent(frame, event, nil, NS.rejectedEvents) then` |

  For contrast, `modules/Watchers.lua:80` reads `target = LibStub("AceEvent-3.0"):Embed({})`, which
  is the compliant route.
- **CT-10.**

  | Line | Text |
  |---|---|
  | `modules/Share.lua:35` | `Share.MAX_CHAT = 255` |
  | `:136` | `return lineWith(record, 0):sub(1, Share.MAX_CHAT)` |
  | `:212` | `local ok, err = pcall(send, text, channel, nil, target)` |
  | `:214` | `if NS.Debug then NS.Debug("Share", "send to %s failed: %s", channel, tostring(err)) end` |
  | `:215` | `return false` |
  | `modules/Results.lua:276` | `return NS.Share ~= nil and type(NS.Share.FillMenu) == "function" and not Source.IsMock()` |

## E-11 Complexity (bounded, sighted runner)

**Scope:** what the vendored runner sweeps, which is authored Lua excluding `libs/` and `tests/_kit/`.

```
~/.claude/dev-copilot/bin/ka0s-bounded bash tests/_kit/run-automated-tests.sh --suite complexity --no-bundle
  complexity: pass  warnings=10 maxCCN=30 functions=7935 blindFiles=0 crashedFiles=0
```

The function list came from a bundle run in a scratch clone, never written into this repo:

| Function | CCN | File |
|---|---|---|
| `liveFolded` | 16 | modules/Meter.lua |
| `Meter.ReadLive` | 25 | modules/Meter.lua |
| `Format.Trial` | 16 | modules/Format.lua |
| `mapped` | 16 | modules/CombatLog.lua |
| `Style.TipGroup` | 18 | modules/Style.lua |
| `onSettings` | 18 | modules/RaceWindow.lua |
| `placeProfile` | 17 | modules/Hud_States.lua |
| `footer` | 16 | modules/Hud.lua |
| `Strip.Draw` | 19 | modules/Hud_Chart.lua |
| `geometry` | 30 | tests/test_hud_idle_layout.lua |

- **Record drift.** `git log --oneline d8ce97c..HEAD | wc -l` printed `290`, and `git tag | wc -l`
  printed `0`.
- **The watch list** in `docs/automated-tests/RESULTS.md`:
  - `:88` reads ``| 1000–1500 (on notice) | `locales/enUS.lua` | 1058 | accepted: a flat string table, …``.
  - `:89` reads ``| 1000–1500 (on notice) | `modules/Results_Timeline.lua` | 1103 | accepted for v0.1.0: …``.
  - Both carry one recorded run. The band now holds 14 files, and `Results_Timeline.lua` is now 1128.

## E-12 Register and issues

- `docs/ARCHITECTURE.md:379-381` hold the three register rows (`01` table).
- `gh issue list --state all --limit 200 --json number,title,state,labels` returned 13 issues.
  - #7 is CLOSED `state:will-not-do`, a feature request decline.
  - #2 is CLOSED but labeled `state:triaged` (CT-17).
  - The open issues are #1, #4, #6, #8, #9 and #13.
- `grep -n 'forever\|per-flavor' ../WowAddonStandards/standards/standards/open-evolutions.md` showed
  the per-flavor bindings item at `:379`, still open.
- `docs/smoke-tests.md:524` reads `| SM-CT-RM58 | Forever | Options → Keybindings …`, an unchecked
  manual case.
