# 03 Decisions

No interview. The run's plan settles this addon's candidates (Ka0sAddonsCommonTasks
`docs/2026-12-08-COLLECTION_SWEEP/00_PLAN.md`, *Owner rulings*, and `01_SPEC.md` §6):

- **Mandated adoptions:** `SkinNoticeArm` in every addon with `NOTICE_RETRY`, and the #127 `gapBelow` sites.
  No `LIB-*` finding names Combat Trail, and no repo-specific mandate names it.
- **Re-vendor adoptions (owner ruling):** the lead decides; adopt the clear wins (retires host code or a
  deviation, no behavior regression, testable headless), each with a characterization test first.
- **Declines (owner ruling, mid-run):** no GitHub issue. Each is a row in the run register,
  Ka0sAddonsCommonTasks `docs/2026-12-08-COLLECTION_SWEEP/plan-data/declines/CombatTrail.md`, collated into
  `DECLINES.md` for the owner's review.

| Id | Decision | Commit | Reason |
|---|---|---|---|
| skinnoticearm | **Adopted** (mandated) | `12c32be` | Retires the hand-rolled `NOTICE_RETRY` block; same retry, same stand-down cancel |
| gapbelow | **Adopted** (mandated) | `d39856f` | Nine notes sat flush on the control under them; `T.flushNotes` red before, green after |
| onshown | **Adopted** (lead) | `26c09bf` | Retires the `ShowPanel` / `HidePanel` wrappers and the frame hooked by its global name |
| perfheld | Declined | register row | Would refuse `race ignore` under the perf hold (ruling X10); retires nothing the launcher does not still need |
| simclose | Declined | register row | Not applicable: no pinned window |
| unchangedsuffix | Declined | register row | Not applicable: no counted gate |
| skinescape | **Adopted** (review fix) | see `05_SUMMARY.md` | Retires the hand-built escape body: `NS.SkinEscape(name, text)` is the facade's `Skin.Escape` and keeps its body as the library-absent stub; both call sites pass their text through it. First declined on false evidence ("no `SkinEscape`"); the run's review rejected the decline (RV-CombatTrail-skinescape) |
| pixelstop | Declined | register row | Hardening for foreign frames; every window is the addon's own |
| placewidth | Declined | register row | Not applicable: no `spec.place` |
| gapabove | Declined | register row | Not applicable: no copied section gap |
| tooltipfn | Declined | register row | Every tooltip is fixed at registration |
| mediapicker | Declined | register row | Not applicable: no host-built picker |
| iconbrowser | Declined | register row | Not applicable: no IconBrowser lookup |
| resttint | Declined | register row | The library marks rest as wanted |
| kithooks | Declined | register row | No suite records or fires hooks by hand |
| export | Declined | register row | New capability, nothing to retire |
| recipes | Declined | register row | No use in this addon |

Thirteen register rows in all (fourteen until the review moved `skinescape` to an adoption and its row was deleted).
