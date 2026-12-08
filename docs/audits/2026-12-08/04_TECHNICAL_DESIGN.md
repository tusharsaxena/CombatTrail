# 04 — Technical design: Ka0s Combat Trail

Each item below is keyed to an ID in `02_DEVIATIONS.md`. This is a design, not code. Executing it
is a separate engagement.

## D-1. The disabled-state conformance suite (CT-01)

`tests/test_disabled.lua` should be written against the existing latch. No addon code needs to
change for the suite to exist. It should go red today only on CT-02, which is the point of having
it.

1. **Step 1.** Snapshot `R_on`, `T_on` and `F_on` from the kit's mock registries after a full load,
   with the lanes, HUD and Results shown. Assert `R_on` is non-empty.
2. **Step 2.** Disable through `NS.SetByPath("general.enabled", false)`, which is the row seam that
   reaches `NS.ApplyEnabled`. Do not call `standDown` directly.
3. **Steps 3 to 5.**
   - The registration set is empty by count and by name, read from the mock's registry.
   - The registry must cover the private frames in CT-08 and the bus record's targets as well as
     the addon object.
   - No AceTimer or ticker is armed, and no frame from `F_on` is shown.
   - Add a `C_Timer.After` pending-count assertion; the kit records those.
4. **Step 6.** Fire every event in `R_on`, `PLAYER_REGEN_DISABLED` among them, through
   `__fireUnconditional`.
   - Assert a reach of at least 1 for each event.
   - Assert zero SavedVariables writes (a write-proxy on `CombatTrailDB`), zero `NS.Print` calls and
     zero frame shows.
5. **Step 7.** Pin the live list:
   - Every reserved verb, `skin`, the bare `/ct`, `get`/`set`/`list`/`reset`/`resetall`.
   - The `HOST_LIVE_VERBS` choice: `lane`, `ignore`, `dummy` and Retail `race` answer.
   - The other feature verbs print the one refusal line.
6. **Step 8.** The launcher:
   - `OnClick("LeftButton")` calls the panel opener with zero writes.
   - `"RightButton"` goes through the menu mock, with *Enabled* live and the rest grayed.
7. **Step 9.** Re-enable restores `R_on`. Change a lane's visibility while disabled and assert the
   rebuilt set reflects it.
8. **Step 10.** Take the `perf` and `disabled` holds in both orders. Reuse the setup from
   `test_slash.lua:141-150`.

Steps 3, 6 and 10 each carry a `-- red under:` comment naming the mutation that turns them red, for
example "red under: drop `NS.BusStandDown()` from standDown".

## D-2. Latch-owned deferrals (CT-02, CT-02a)

- **Skin notice retry.** Replace the `C_Timer.After` retry with `NS.addon:ScheduleTimer(fn, NOTICE_RETRY)`.
  `standDown` already calls `CancelAllTimers` on it, so the retry dies with the stand-down. Even
  simpler: register `PLAYER_REGEN_ENABLED` on the addon object for the retry, since the combat
  refusal is the only trigger, and drop it on firing.
- **Stood-down branch.** Make the branch at `core/SkinSetup.lua:553-556` read the seen record
  without writing. That means passing a read-only store, or skipping the `O.SkinNotice` call.
- **Zero-delay settles.** For the six `C_Timer.After(0, …)` sites, add a one-line guard at the top
  of each callback: `if NS.IsStoodDown() then return end`. A layout settle that runs one frame
  after stand-down on a hidden frame is harmless. The guard documents that and keeps step 4 of D-1
  honest. Moving them to AceTimer is not advised: `OptionsSetup.lua:60` gives the reason, and the
  settles must outlive a perf hold the same way.

## D-3. Stub-surface parity (CT-03)

Write `tests/test_surface_parity.lua` with one case per adopted major, twenty in all:

- Each case declares the members reached, derived by
  `grep -rnoE "NS\.(Slash|Options|…)[:.][A-Za-z]+" core/ modules/ settings/`. The grep goes in the
  case comment.
- It asserts presence on the live instance, and on the stub produced by loading with that module's
  files removed from the loader list. `test_load.lua:79` already builds the library-absent loader,
  so generalize it to a per-module omit.
- Use `Kit.assertSurfaceParity` so every divergence reports in one message.

## D-4. Master controls and skin tab (CT-04, CT-05, CT-06)

These are the **adoption declines**. The default fix below adopts the library shape. Equally, the
owner may choose to ratify a register row, which is why they are collated in `05` for review rather
than filed as issues.

- **CT-04.** Remove `omit`. The composer then draws General visibility, Master scale and Master
  opacity over every positionable display. Per-instance scale on the lane pages stays, because the
  rule keeps per-instance controls on their instance pages.
- **CT-05.** Drop the `general.debug` extra. The debug console row already toggles the developer
  log. *Show DPS HUD in combat* and *Lock the lanes* remain the two extras.
- **CT-06.**
  - Delete `TAB_LABEL` from `strings` and let the library draw `Skin`.
  - Change `NS.SKIN_TAB_KEY` to `"Appearance"`.
  - Add a migration step (stamp 13) that rewrites a stored active-tab value of `"Look and skin"`
    to `"Appearance"`.
  - Update `docs/settings-panel.md` and the smoke tests.

## D-5. Event traffic on AceEvent (CT-08)

For each of the five modules, keep the frame only for `RegisterUnitEvent` calls with a single
`OnEvent`. Move the non-unit names to a module-owned `LibStub("AceEvent-3.0"):Embed({})` target, as
`Watchers.lua:80` does.

`NS.SafeRegisterEvent`'s rejection handling can wrap the AceEvent call the same way. For each
module this means:

- Its `Suspend` calls `target:UnregisterAllEvents()`.
- The target is held on the module.

Probe and LaneAnchor's world-entry watcher are the smallest changes, so do them first.

## D-6. Small fixes (CT-07, CT-09, CT-10, CT-11, CT-16)

- **CT-07.** Rewrite `docs/testing.md`'s commit-gate table to two rows, luacheck and the harness.
  pytest stays as the `tools/` gate if the repo wants it. Put the sighted complexity run under a
  *Release* heading.
- **CT-09.** Add `LEVEL.TIMELINE_MARK = 10` (name to taste) to `core/Constants.lua:78`, use it at
  the two sites, and add the entry to the stack comment.
- **CT-10.**
  - Replace the `:sub()` fallback with `return nil, "toolong"`, and have `Share.Prompt` print a
    tagged line.
  - On a raising sender, print one tagged "could not share" line.
  - Add test cases for the raising stub, the over-255 refusal and the mock-source refusal.
- **CT-11.** Create `docs/forever-probes.md`, one row per unanswered probe: SM-CT-P4's in-combat
  pet line, and any other *unmeasured* entry in `forever-quirks.md`'s own section. Register it in
  the Conditional table against "a Forever port carries an unanswered probe".
- **CT-16.** Add `Race.ForgetLength` to `docs/schema.md:131`.

## D-7. Release-time record (CT-13, CT-12)

At 0.1.0 release prep, work through the ten warned functions:

- `Meter.ReadLive` (25) and `Strip.Draw` (19) are genuine branching, so split them by named step.
- `geometry` (30) is a test helper: table-drive the cases.
- `Style.TipGroup`, `onSettings` and `placeProfile` need reading to classify them as defaulting or
  tangled before acting.
- Pin each refactor with a characterization test first (anti-patterns #52, #43 and #54 apply).

Then run the full bundle and re-decide the watch list's band dispositions for all 14 band files.

## D-8. Info items (CT-17, CT-18, CT-19)

- **CT-17.** Relabel issue #2 `state:done` and refresh #4.
- **CT-19.** Re-vendor to v1.128.0 when convenient, through `/dev-copilot:wow-revendor-libka0s`.
- **CT-18** needs nothing.
