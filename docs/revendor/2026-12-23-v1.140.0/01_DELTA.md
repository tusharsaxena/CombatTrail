Delta: LibKa0s v1.139.1 -> v1.140.0

Item LN-RV-CombatTrail of Ka0sAddonsCommonTasks `docs/2026-12-23-LOAD_NOTICES/`: re-vendor only. The
load-time announcer is adopted by four named addons (Item Search, TradeCraft, Loot History, Drop Watcher), and
Combat Trail is not one of them. A non-interactive run: no interview, no issue filed.

## Step 0: the newest bundle's base

`docs/revendor/2026-12-22-v1.139.1/01_DELTA.md` line 1 states `v1.139.0 -> v1.139.1`, which matches the
provenance line before the v1.139.1 re-vendor. Result: `ok`. No base correction.

## 3a. Claimed version, and the base

    grep -n '[Bb]undles' CLAUDE.md
    -> 65:Bundles [LibKa0s](https://github.com/tusharsaxena/LibKa0s) v1.139.1 (MIT).

The last payload commit's CLAUDE.md names v1.139.1 too. Base: **v1.139.1**. The prose paragraph above the line
(`git -C ../LibKa0s archive v1.139.1`, commit `b3686ebf...`) is rolled with it to v1.140.0, commit
`2aebed8ffe62b762e758cce394b3fc19b92b64ef`.

    git -C ../LibKa0s log --oneline v1.139.1..v1.140.0
    -> 2aebed8f LN-LK-REC: v1.140.0's release record (...)
       afe69995 LN-LK-REL: v1.140.0
       2025ef26 LN-LK-01: the load-time announcer (Stepper 2, ForeverDBLoad 3, ForeverDBCreatures 4, Recipes 4)
       72fe34e7 Merge branch 'feat/2026-12-22-ir-followups' (...)
       d82d0b14 SD-FU: sync docs with the IR follow-ups (...)
    git -C ../LibKa0s diff --stat v1.139.1 v1.140.0 -- LibKa0s testkit
    -> LibKa0s/ForeverDBCreatures.lua, LibKa0s/ForeverDBLoad.lua, LibKa0s/Recipes.lua, LibKa0s/Stepper.lua

The tag is local only (`v1.140.0`, commit `2aebed8f`; not pushed).

## 3b. Actual version

Vendored Stepper minor before the copy: 1 (v1.139.1's). Line and bytes agreed.

## 3c. Per-file minor delta

| File | old | new |
|---|---|---|
| `Stepper.lua` | `MINOR = 1` | `MINOR = 2` |
| `ForeverDBCreatures.lua` | (pruned: `LibKa0s forever: no.`) | `CREATURES_MINOR = 4` (pruned) |
| `ForeverDBLoad.lua` | (pruned) | `LOAD_MINOR = 3` (pruned) |
| `Recipes.lua` | (pruned) | `MINOR = 4` (pruned) |

Every other shipped file is byte-identical. No cross-major skew.

## 3d. Diffs

Before the prune, `diff -rq --strip-trailing-cr` of both payloads against the extract: empty. The prune
removed what the copy brought back (undeclared icons and sounds, the seven Forever data files). After it the
only lines are `Only in <extract>/...`; `git status` shows only `libs/LibKa0s/Stepper.lua` and `CLAUDE.md`.

## 3e. Consumption

The addon's own Stepper lookup is `modules/Retention.lua:45`. No suite pins Stepper 1 and no Stepper stub is
checked by `Kit.assertSurfaceParity`.

## 3f. Kit revision

81 at both tags; the payloads move together.

## 3g. Contract delta

Stepper 2 (`docs/api/Stepper/version-2-docs.md`) adds `Announce`, `ANNOUNCE_*` and the optional descriptor
fields `announce` and `host`; `st:Stats()` gains `paused`. A descriptor without `announce` behaves as minor 1,
so the Retention stepper is unchanged. **Blockers:** none.

## 3h. Span

Every vendored tag since the store's horizon has a bundle. Nothing to write.

## 3i. Declarations

`LibKa0s icons:` (30 names), `LibKa0s sounds:` (8 callout voices) and `LibKa0s forever: no.` kept unchanged.

## 3j. Whole-catalog icon tests

None affected (the copy changed no icon).
