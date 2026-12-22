# 02 Candidates

Sources: the tag's `CHANGELOG.md` v1.139.0 block (*What a consumer owes* per item) and the `docs/api/`
documents it links, read against this addon's consumption map (`01_DELTA.md`, 3e). The run's spec
(Ka0sAddonsCommonTasks `docs/2026-12-22-IR_FOLLOWUPS/03_SPEC.md` section 2) names no adoption for this
addon, so nothing is interviewed (`03_DECISIONS.md`).

## A. Delivered on the re-vendor alone

- **WidgetsVirtualBand 2** (FU-LK-VB): a band is never redrawn inside its own pass. Not drawn here.
- **OptionsTabbed 6** (FU-LK-KEEP, and the FU-LK-REV `part` fix): a host that calls neither new member
  sees minor 5 exactly; the addon's tabbed pages are unchanged.
- **Kit**: unchanged at revision 81.

## B. Host change required

| Candidate | Evidence | Files here | Recommendation | Blast radius |
|---|---|---|---|---|
| `O.KeepOwn` / `O.KeepDefer` for a kept tab body | CHANGELOG v1.139.0, OptionsTabbed minor 6 | none: no tab hangs its own objects or a late fill | not needed | additive |
| Pooled reorder list kinds, heights, headings, stepped build (`WidgetsReorderPool` 2), `RowBox` | CHANGELOG v1.139.0, WidgetsReorder 9 / WidgetsReorderPool 2 | none: the addon draws no reorder list | not needed | additive |

## C. Whole-module adoption

- `LibKa0s-Export-1.0` (ExportWindow 4, ExportChat 1, the print-to-chat window): not consumed.
- `LibKa0s-TooltipBlock-1.0` (minor 5, role fonts kept under another addon's `OnShow`): not consumed.
- `LibKa0s-ForeverDB-1.0`, `LibKa0s-Recipes-1.0`: not consumed (`LibKa0s forever: no.`); nothing in this
  range changes the premise.
