Delta: LibKa0s v1.140.1 -> v1.141.0

Item PRR-LK of the pre-release remediation run (Ka0sAddonsCommonTasks, branch `feat/2026-12-24-pre-release-remediation`):
the re-vendor that brings Combat Trail to the newest LibKa0s tag before release. Every change in this range is
Forever data (ForeverDB 11 with `IsToy`, the new `ForeverDBSpots.lua`), which this addon does not load
(`LibKa0s forever: no.`), so the shipped payload is unchanged and only the provenance line moves.

## Step 0: the newest bundle's base

`docs/revendor/2026-12-23-v1.140.1/01_DELTA.md` line 1 states `v1.140.0 -> v1.140.1`; the provenance line at the
parent of the v1.140.1 re-vendor (`1763c97^`, `git show 1763c97^:CLAUDE.md | grep Bundles`) named v1.140.0.
Result: `ok`. No base correction.

## 3a. Claimed version, and the base

    grep -n '[Bb]undles' CLAUDE.md
    -> 65:Bundles [LibKa0s](https://github.com/tusharsaxena/LibKa0s) v1.140.1 (MIT).

The last payload commit (`git log -1 -- libs/LibKa0s tests/_kit` -> `1763c97`) leaves the line at v1.140.1. Base:
**v1.140.1**. The v1.140.1 extract matches the vendored payload apart from the declared prunes (undeclared icons and
the Forever-only files).

    git -C ../LibKa0s log --oneline v1.140.1..v1.141.0
    -> 93ce128f LK-TOY-REC: v1.141.0's release record (...)
       e26471e9 LK-TOY-REL: v1.141.0
       efb3c099 LK-TOY-1: ForeverDB.IsToy (ForeverDB 11), with the world-to-map peel its band trigger named (ForeverDBSpots 1, key 11.4.3.1)
       df4c0da9 Merge branch 'feat/2026-12-23-load-notices' (...)

Tag `v1.141.0` is pushed (`git ls-remote --tags origin v1.141.0` -> `10822a12`), commit `93ce128f`.

## 3b. Actual version

The vendored minors before the copy were v1.140.1's. Line and bytes agreed.

## 3c. Per-file minor delta

Loop over the tag's `LibKa0s/LibKa0s.xml`: **no file moved a minor.** `git -C ../LibKa0s diff --stat v1.140.1 v1.141.0
-- LibKa0s testkit` names only `LibKa0s/ForeverDB.lua` (ForeverDB 10 -> 11), the new `LibKa0s/ForeverDBSpots.lua`
and `LibKa0s/LibKa0sForever.xml`, all on the Forever list. No cross-major skew.

## 3d. Diffs

After the whole-folder copy both payloads matched the extract with no difference, content and bytes (`diff -r`,
`diff -r --strip-trailing-cr`). The tag's `tools/prune-icons.lua` then removed exactly what the copy brought back:
5809 undeclared icon files (33 kept), 0 sound files (362 kept) and the 8 Forever files (`ForeverDB.lua`,
`ForeverDBCreatures.lua`, `ForeverDBLoad.lua`, `ForeverDBSpots.lua`, `GatherNodes.lua`, `LibKa0sForever.xml`,
`Recipes.lua`, `RecipesForever.lua`). `git status` afterwards shows no change under `libs/` or `tests/_kit/`.

## 3e. Consumption

No lookup of `LibKa0s-ForeverDB-1.0` outside the library (the only hit is the library's own optional probe in
`DebugLogDiagnostics.lua`). Nothing this addon looks up moved.

## 3f. Kit revision

81 at both tags (the testkit did not move); the payloads move together.

## 3g. Contract delta

No consumed major moved a minor, so there is no contract to read. **Blockers: none.**

## 3h. Unrecorded tags

None: every tag the addon vendored since the store's horizon (2026-11-13) has a bundle.

## 3i / 3j / 3k. Declarations and whole-folder tests

`LibKa0s icons:`, `LibKa0s sounds:` and `LibKa0s forever: no.` kept as they stand. No suite assumes the whole icon
folder. `grep -rnE 'ForeverDB|Recipes|GatherNodes' --exclude-dir=libs --exclude-dir=_kit` finds only comments and the
test runner's idle-frame guard, which tolerates an absent major, so `no` stands. The TOC lists only
`libs\LibKa0s\LibKa0s.xml`, unchanged.
