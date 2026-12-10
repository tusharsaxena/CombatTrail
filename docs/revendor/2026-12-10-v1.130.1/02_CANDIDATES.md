# 02 Candidates

The candidates come from three sources: `git -C ../LibKa0s log --oneline v1.130.0..v1.130.1` (three
commits: `67f4cb8f`, `8fbfb952`, `0fb3ee3e`), the tag's `CHANGELOG.md` v1.130.1 block, and the `Since`
markers of every major whose minor moved. No major moved a minor (01, 3c), so there is no library API
document to diff. The one changed contract is the test kit's, `docs/api/testkit/version-74-docs.md`
("K74"). No 3g contract change was a blocker (01), so none is listed here.

## Class A: reached the addon on the re-vendor alone

| Id | What arrived | Evidence |
|---|---|---|
| A-1 | Kit revision 74: the automated-test runner's perf suite counts and tables scenario rows wider than five columns (KC-AT-1) | K74, *What changed*; `CHANGELOG.md` v1.130.1 block, "What a consumer owes: the whole-folder re-vendor of `tests/_kit/`". Combat Trail's `tests/perf.lua` prints five columns, and a five-column table "renders byte for byte as it did through revision 73" (K74), so its next run records the same 9 scenarios and the same table |

## Class B: host change required

None. K74 says "no public member moves" and "No `NEEDS_*` floor rises", and the CHANGELOG block says
"No payload file changes, no major is new". A host whose `tests/perf.lua` prints more than five columns
gains its table with nothing to change; Combat Trail prints five.

## Class C: whole-module adoption

None new. The one major in the payload this addon does not look up is WaypointArrow, whose minor did not
move. Its decline is settled in `docs/revendor/2026-12-09-v1.130.0/03_DECISIONS.md` (C-1, no waypoint
use) and the premise has not moved.
