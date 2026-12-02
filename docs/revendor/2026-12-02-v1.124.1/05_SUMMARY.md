# 05 Summary

**Combat Trail: LibKa0s v1.124.0 -> v1.124.1**, test kit revision 68 -> 68, on
`fix/2026-12-02-libka0s-v1-124-1`, item `RV1241-CT`. Tag `v1.124.1`, commit
`2189d2e0ed6431f7a6faa9a2aa25d70d84530635`. The base comes from the provenance line. No span bundle was
owed and no base correction was owed.

## Minors

WidgetsDragPlace 1 -> 2, Feed 3 -> 4, FeedModel 5 -> 6, FeedRow 4 -> 5, FeedRowFit 1 -> 2, FeedInput 2 -> 3,
FeedPreview 1 -> 2, Callout 6 -> 7. Version keys: Widgets `31.4.7.18.3.8.8.7.3.2.2`, Feed `4.6.5.2.3.2`,
Callout `7.1.1.6`. No file added or removed, no floor raised.

## What reached the addon for free

Every payload `finite` reader now asks `issecretvalue` before it compares a number. Combat Trail reaches
the Callout one through the race call-out's validators and carries the place spec and Feed files without
calling them.

## What landed in the copy commit

- Both payloads whole from the tag. Content and byte diffs against the extract were empty before the
  prune, and nothing was `Only in` the addon. `tools/prune-icons.lua` kept the 28 declared icons (31
  files) and removed 5811 files. It kept the 8 declared voice packs (362 files) and removed none.
- `CLAUDE.md`: the provenance line and the archive sentence move to v1.124.1 (`2189d2e0`). The icon and
  sound declarations are unchanged. The README credits are unchanged because the same icon sets ship.

## Blockers, candidates, re-pins

- Contract blockers: none. The Callout and Widgets documents say a consumer owes nothing.
- Candidates: none, because the release adds no surface. Nothing was adopted or declined, and no issue
  was filed.
- Re-pins: none in tests. No dead stub mirrors.

## Gate

- `~/.claude/dev-copilot/bin/ka0s-bounded luacheck .`: 0 warnings / 0 errors in 221 files.
- `~/.claude/dev-copilot/bin/ka0s-bounded lua tests/run.lua`: 1871 passed, 0 failed, 1 skipped, 1872 total.
- `KA0S_KIT_CLIENT=forever ~/.claude/dev-copilot/bin/ka0s-bounded lua tests/run.lua`: 1861 passed, 0
  failed, 1 skipped, 1862 total.
- `python3 -m pytest -q -p no:cacheprovider tools/seeds`: 37 passed.
- 1500-line cap: the largest addon file is `modules/Hud.lua` at 1499 lines.

The totals did not change, so `docs/test-cases.md` and the README badge were not regenerated.
