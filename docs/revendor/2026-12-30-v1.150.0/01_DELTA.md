Delta: LibKa0s v1.149.0 -> v1.150.0

Step `libka0s` of the pre-release chain, 2026-12-30.

## Base

`grep -n '[Bb]undles' CLAUDE.md` named v1.149.0, and so did the line at the last commit that touched either payload:
`git log -1 --format=%h -- libs/LibKa0s tests/_kit` is `86cb759`, whose own `CLAUDE.md` says v1.149.0. The newest bundle
(`2026-12-29-v1.149.0`) states base v1.148.0, and `86cb759^` carried v1.148.0, so no correction is owed.

Every tag this addon vendored since the store's first bundle is recorded (36 of 36), so no span bundle is owed.

## Payload before the copy

`git -C ../LibKa0s archive v1.149.0 LibKa0s testkit tools`, then `diff -rq` against `libs/LibKa0s/` and `tests/_kit/`:
only the undeclared icons and sounds and the ten Forever files are missing here. Nothing had forked.

## What moved

`git -C ../LibKa0s diff --stat v1.149.0 v1.150.0 -- LibKa0s testkit` names three files:

| File | Old | New | Here |
|---|---|---|---|
| `LibKa0s/ForeverDBCreatures.lua` | minor 5 | minor 6 | Pruned (`forever: no`) |
| `testkit/framework.lua` | revision 83 | revision 84 | Copied |
| `testkit/degradation.lua` | | knows `RecipeTaught` | Copied |

Every other library file is byte-identical at both tags, so no minor this addon loads moved.

## Contract changes under the majors this addon looks up

None. `grep -rnoE 'LibStub\("LibKa0s-[A-Za-z]+-1\.0", true\)'` over `core`, `modules` and `settings` finds no ForeverDB
lookup, and ForeverDB is the only major that moved.

## Blockers

None. No suite pins `KIT_VERSION` or `ForeverDBCreatures`, and no stub stands in for ForeverDB.

## Declarations

- **Icons and sounds:** kept. No line of addon code that names an icon changed since the last re-vendor (`86cb759`).
- **Forever:** `no.` kept. The only mentions of ForeverDB in the addon's own Lua are comments and the harness's idle-frame
  lists (`tests/run.lua:79`, `tests/perf.lua:136`). `CombatTrail.toc:29` lists `libs\LibKa0s\LibKa0s.xml` alone.
