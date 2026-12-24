Delta: LibKa0s v1.141.0 -> v1.142.0

Item PRR2-LK of the pre-release remediation run, round 2 (Ka0sAddonsCommonTasks, branch
`feat/2026-12-25-pre-release-remediation-2`): the re-vendor that brings Combat Trail to the newest LibKa0s tag
before release. The range is the library's settings coverage build (SC-2, SC-4..SC-6, SC-50 and the feed and
waypoint arrow opacity items): opacity, tag line size, fade-out and sound-channel settings on the call-out, the
toast, the waypoint arrow and the feed. The owner pre-approved the run's recommendations; this run adopts no new
surface (the run's brief), so every adoption candidate is deferred to the addon's next settings coverage pass.

## Step 0: the newest bundle's base

`docs/revendor/2026-12-24-v1.141.0/01_DELTA.md` line 1 states `v1.140.1 -> v1.141.0`; the provenance line at the
parent of the v1.141.0 re-vendor (`git show 3b1ec54^:CLAUDE.md | grep Bundles`) named v1.140.1. Result: `ok`. No
base correction.

## 3a. Claimed version, and the base

    grep -n '[Bb]undles' CLAUDE.md
    -> 65:Bundles [LibKa0s](https://github.com/tusharsaxena/LibKa0s) v1.141.0 (MIT).

The last payload commit (`git log -1 -- libs/LibKa0s tests/_kit` -> `1763c97`, v1.140.1) predates the line's roll
to v1.141.0 in `3b1ec54`, a provenance-only roll (the v1.141.0 range was Forever data this addon prunes, so its
pruned payload was byte-identical). The v1.141.0 bundle records that, and the vendor-sync gate was green at
v1.141.0 before the copy. Base: **v1.141.0**.

    git -C ../LibKa0s log --oneline v1.141.0..v1.142.0
    -> 5c3c73b7 PIL-BLD-LK: v1.142.0 release gate line (20261225-024038, owner ruling)
       ... (release records, review fixes PBR-LK-1..6)
       c92eb69c PIL-BLD-LK: release v1.142.0 (settings coverage)
       256e544a PIL-BLD-LK: the fixed-by-design register
       9b62f339 PIL-BLD-LK: the feed's opacity
       25bbd0c8 PIL-BLD-LK: the toast's opacity and sound channel
       db0f4b4c PIL-BLD-LK: the waypoint arrow's opacity
       592718af PIL-BLD-LK: the call-out's opacity, tag line size and fade-out duration
       cc7a0e04 PIL-BLD-LK: record the owner's rulings
       c5579668 / 723da3cb PIL-COV-LK: settings coverage report

    git -C ../LibKa0s diff --stat v1.141.0 v1.142.0 -- LibKa0s testkit tools
    -> LibKa0s/Callout.lua 53, CalloutSettings.lua 22, Feed.lua 8, FeedInput.lua 12, FeedModel.lua 7,
       Toast.lua 59, WaypointArrow.lua 25, WaypointArrowSettings.lua 17 (8 files, +177 -26); testkit and tools
       unchanged.

Tag `v1.142.0` is pushed (`git ls-remote --tags origin v1.142.0` -> `fbbd6953`, the annotated tag object),
commit `5c3c73b75b9fca075b2b14e2a66ac6c124084aa5`.

## 3b. Actual version

The vendored minors before the copy were v1.141.0's (the `old` column below). Line and bytes agreed.

## 3c. Per-file minor delta

Loop over the tag's `LibKa0s/LibKa0s.xml` (3c's command); only the files that moved:

| File | old | new |
|---|---|---|
| Callout.lua | `LibKa0s-Callout-1.0`, 8 | 9 |
| CalloutSettings.lua | `SETTINGS_MINOR = 7` | 8 |
| Toast.lua | `LibKa0s-Toast-1.0`, 5 | 6 |
| Feed.lua | `LibKa0s-Feed-1.0`, 5 | 6 |
| FeedModel.lua | `MODEL_MINOR = 9` | 10 |
| FeedInput.lua | `INPUT_MINOR = 3` | 4 |
| WaypointArrow.lua | `LibKa0s-WaypointArrow-1.0`, 5 | 6 |
| WaypointArrowSettings.lua | `SETTINGS_MINOR = 3` | 4 |

No file is new in this range. No cross-major skew: both payloads were copied whole.

## 3d. Diffs

After the whole-folder copy both payloads matched the extract with no difference, content and bytes
(`diff -rq --strip-trailing-cr` and `diff -rq`, both exit 0, for `libs/LibKa0s` and `tests/_kit`). The tag's
`tools/prune-icons.lua` then removed exactly what the copy brought back: 5809 undeclared icon files (33 kept),
0 sound files (362 kept) and the 8 Forever files (`ForeverDB.lua`, `ForeverDBCreatures.lua`, `ForeverDBLoad.lua`,
`ForeverDBSpots.lua`, `GatherNodes.lua`, `LibKa0sForever.xml`, `Recipes.lua`, `RecipesForever.lua`). `git status`
afterwards shows only the eight files above changed under `libs/`, and nothing under `tests/_kit/`.

## 3e. Consumption

    grep -rnoE 'LibKa0s-(Toast|Feed|Callout|WaypointArrow)-1\.0' --include='*.lua' --exclude-dir=libs --exclude-dir=_kit .

- `LibKa0s-Callout-1.0`: `core/CalloutSetup.lua` (the seam), read by `modules/Countdown.lua`, `core/Database.lua`,
  `settings/Race.lua`, `settings/Schema.lua`, `defaults/Profile.lua`. The host registers the instance's
  `SchemaRows("callout.", { texts = false })` and seeds its `callout.` defaults from the rows.
- `LibKa0s-Toast-1.0`: `core/ToastSetup.lua` (the seam), read by `modules/BestToast.lua` (the new-best toast).
- `LibKa0s-Feed-1.0`, `LibKa0s-WaypointArrow-1.0`: no lookup. Not consumed.

## 3f. Kit revision

`Kit.VERSION = 81` at both tags (`tests/_kit/framework.lua:20`; the testkit did not move). The payloads move
together anyway, by construction.

## 3g. Contract delta, and the blockers

Read from `docs/api/Callout/version-9.1.1.8-docs.md` and `docs/api/Toast/version-6-docs.md` against their
predecessors. Two things the bytes changed under surfaces this addon already uses, both fixed in this commit:

1. **The call-out's `SchemaRows` answers three more rows** (`alpha`, `tagScale`, `fade`;
   `Callout/version-9.1.1.8-docs.md`, *What a consumer owes at its re-vendor*: "a suite that counts Look's rows
   counts 12"). `tests/test_callout_settings.lua:55` counted 25 scalars and went red (expected 33, got 36).
   Re-counted to 28 with the reason in the comment. Because the host registers `SchemaRows` and seeds its defaults
   from the rows, the three rows (Opacity, Tag line scale, Fade-out duration) reach the Race mode Callout tab with
   no addon code change, each defaulting to minor 8's literal (1, 0.45, 0.25 s), so nothing a player sees
   changes until a value is stored. No migration: the keys are new.
2. **The toast instance gained `SetAlpha`** (`Toast/version-6-docs.md`, *What changed at this version*).
   `tests/test_surface_parity.lua:128` holds `NS.ToastStub` (`core/ToastSetup.lua`, the library-absent stub) to
   the live instance's methods and went red (`stub SetAlpha is nil`). The stub gains `SetAlpha` answering 1, the
   opacity a stub toast would be in force at. That is the degradation stub keeping parity, not an adoption: the
   addon still never calls `SetAlpha`.

**Blockers:** the two above, both resolved in this commit. No other contract sentence moved under a consumed
surface.

## 3h. Unrecorded tags

None: every tag the addon vendored since the store's horizon (2026-11-13) has a bundle.

## 3i / 3j / 3k. Declarations and whole-folder tests

`LibKa0s icons:`, `LibKa0s sounds:` and `LibKa0s forever: no.` kept as they stand; the prune accepted all three.
No suite assumes the whole icon folder. The addon still reads no ForeverDB or Recipes data, so `no` stands. The TOC
lists only `libs\LibKa0s\LibKa0s.xml`, unchanged. README credits unchanged (the same Open Iconic and Phosphor sets
ship). No README provenance line, no dead stub mirror, no provenance split.
