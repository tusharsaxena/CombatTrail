# 03 Decisions

There was no interview. The run lead's rulings settle this addon's candidates (the task that launched
this re-vendor, Ka0sAddonsCommonTasks `docs/2026-12-09-ADDON_POLISH/`):

- **Adopt** every candidate `GAPS.md` names for Combat Trail in a consumer list, plus any other
  candidate whose value clearly beats its cost.
- **Decline** the rest with a reason in this bundle. A decline gets a row in Ka0sAddonsCommonTasks
  `docs/2026-12-09-ADDON_POLISH/plan-data/side-findings/CombatTrail.md` only if it is worth tracking.
  The run makes no GitHub writes, so no decline is filed as an issue.
- **Contract changes under an unchanged signature** are blockers, resolved in the re-vendor commit.
  None was found (01, 3g).

Each decision was written here as it landed, in interview order: live defects first, then recorded
gaps, then new capability, and the smallest blast radius first within each.

| Id | Decision | Commit | Reason |
|---|---|---|---|
| B-2 | **Adopted** (named, G-37) | `9b32163` | A popup accepted mid-pull writes past the combat cover. options-ui-§2 makes the refusal a MUST from this re-vendor (anti-pattern #132) |
| B-1 | **Adopted** (named, G-11) | `8e12106` | `/ct set general.testMode false` (and so any set(false)) ends a running simulation while test mode reads off. The reset now reaches the row, so the case the gap asks for is owed |
| B-3 | **Adopted** (named, G-16) | `63fb791` | Closes test-sim C5: the sample's words, the sample race's STOP and its numbers say TEST or SIM, and keep their voice |
| B-4 | **Adopted** (named, G-16) | `3a140a7` | Closes test-sim B3: a toast drawn from sample data says TEST or SIM in its title line |
| B-5 | **Adopted** (named, G-22) | `19e4ba0` | Four runner lines restate what `Kit.expose` now publishes. The same functions, no behavior change |
| B-6 | Declined | — | No composed group sits under a feature switch on its own tab (02) |
| B-7 | Declined | — | Not applicable: no `PageHeader` |
| B-8 | Declined | — | Not applicable: no bespoke editor |
| B-9 | Declined | — | A sim strip is certain to stay up on the lanes, which have no close mark (02) |
| B-10 | Declined | — | No hand-written `type` shadow to retire (02) |
| C-1 | Declined | — | No waypoint use (02) |

None of the declines is worth a side-findings row: each says the surface has nothing to do here, and
none leaves the addon short of a rule.
