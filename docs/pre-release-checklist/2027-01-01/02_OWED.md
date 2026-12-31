# CombatTrail: what is owed, 2027-01-01

## The owner, in game

**B7, the load check.** SM-CT-L13 `docs/smoke-tests.md:121`, one new dated result for Retail and one for Forever. The last ones are
from 2026-12-25, before the tag.

**B11, a capture** by performance-§7, recorded with `/dev-copilot:wow-perf-analysis`. The files and handlers:
`modules/LaneCasts.lua` (the `UNIT_SPELLCAST_*` handler), `modules/LaneRender.lua` (`styleIcon`, on each cast pushed) and
`modules/Race.lua` (`judge`). The owner may waive this row instead, with a reason.

**B8, 50 smoke checks**, all blank:

| Check | Where | Client | Why | State |
|---|---|---|---|---|
| SM-CT-L9 | `docs/smoke-tests.md:117` | Both | its line changed since the tag | blank |
| SM-CT-L14 | `docs/smoke-tests.md:122` | Both | new since the tag | blank |
| SM-CT-L15 | `docs/smoke-tests.md:123` | Retail | new since the tag | blank |
| SM-CT-N15 | `docs/smoke-tests.md:143` | Both | its line changed since the tag | blank |
| SM-CT-N28 | `docs/smoke-tests.md:156` | Both | new since the tag | blank |
| SM-CT-N29 | `docs/smoke-tests.md:157` | Both | new since the tag | blank |
| SM-CT-H16 | `docs/smoke-tests.md:203` | Both | its line changed since the tag | blank |
| SM-CT-FD15 | `docs/smoke-tests.md:372` | Both | new since the tag | blank |
| SM-CT-FD16 | `docs/smoke-tests.md:373` | Both | new since the tag | blank |
| SM-CT-R46 | `docs/smoke-tests.md:438` | Both | new since the tag | blank |
| SM-CT-R48 | `docs/smoke-tests.md:440` | Retail | new since the tag | blank |
| SM-CT-R49 | `docs/smoke-tests.md:441` | Retail | new since the tag | blank |
| SM-CT-R50 | `docs/smoke-tests.md:442` | Retail | new since the tag | blank |
| SM-CT-R51 | `docs/smoke-tests.md:443` | Forever | new since the tag | blank |
| SM-CT-R52 | `docs/smoke-tests.md:444` | Forever | new since the tag | blank |
| SM-CT-T18 | `docs/smoke-tests.md:467` | Both | new since the tag | blank |
| SM-CT-S25 | `docs/smoke-tests.md:514` | Both | new since the tag | blank |
| SM-CT-S26 | `docs/smoke-tests.md:515` | Both | new since the tag | blank |
| SM-CT-S27 | `docs/smoke-tests.md:516` | Both | new since the tag | blank |
| SM-CT-S28 | `docs/smoke-tests.md:517` | Both | new since the tag | blank |
| SM-CT-S29 | `docs/smoke-tests.md:518` | Retail | new since the tag | blank |
| SM-CT-S30 | `docs/smoke-tests.md:519` | Both | new since the tag | blank |
| SM-CT-M23 | `docs/smoke-tests.md:547` | Retail | its line changed since the tag | blank |
| SM-CT-M27 | `docs/smoke-tests.md:551` | Both | new since the tag | blank |
| SM-CT-M28 | `docs/smoke-tests.md:552` | Both | new since the tag | blank |
| SM-CT-M29 | `docs/smoke-tests.md:553` | Both | new since the tag | blank |
| SM-CT-M30 | `docs/smoke-tests.md:554` | Retail | new since the tag | blank |
| SM-CT-M31 | `docs/smoke-tests.md:555` | Both | new since the tag | blank |
| SM-CT-RM52 | `docs/smoke-tests.md:682` | Retail | its line changed since the tag | blank |
| SM-CT-RM71 | `docs/smoke-tests.md:701` | Retail | its line changed since the tag | blank |
| SM-CT-PL12 | `docs/smoke-tests.md:768` | Both | new since the tag | blank |
| SM-CT-FB1 | `docs/smoke-tests.md:794` | Both | new since the tag | blank |
| SM-CT-FB2 | `docs/smoke-tests.md:795` | Both | new since the tag | blank |
| SM-CT-FB3 | `docs/smoke-tests.md:796` | Both | new since the tag | blank |
| SM-CT-FB4 | `docs/smoke-tests.md:797` | Both | new since the tag | blank |
| SM-CT-FB5 | `docs/smoke-tests.md:798` | Retail | new since the tag | blank |
| SM-CT-FB6 | `docs/smoke-tests.md:799` | Both | new since the tag | blank |
| SM-CT-FB7 | `docs/smoke-tests.md:800` | Both | new since the tag | blank |
| SM-CT-DL1 | `docs/smoke-tests.md:808` | Both | new since the tag | blank |
| SM-CT-DL2 | `docs/smoke-tests.md:809` | Both | new since the tag | blank |
| SM-CT-DL3 | `docs/smoke-tests.md:810` | Both | new since the tag | blank |
| SM-CT-DL4 | `docs/smoke-tests.md:811` | Both | new since the tag | blank |
| SM-CT-DL5 | `docs/smoke-tests.md:812` | Both | new since the tag | blank |
| SM-CT-DL6 | `docs/smoke-tests.md:813` | Both | new since the tag | blank |
| SM-CT-DL7 | `docs/smoke-tests.md:814` | Both | new since the tag | blank |
| SM-CT-DL8 | `docs/smoke-tests.md:815` | Both | new since the tag | blank |
| SM-CT-DL9 | `docs/smoke-tests.md:816` | Retail | new since the tag | blank |
| SM-CT-DL10 | `docs/smoke-tests.md:817` | Both | new since the tag | blank |
| SM-CT-DL11 | `docs/smoke-tests.md:818` | Both | new since the tag | blank |
| SM-CT-DL12 | `docs/smoke-tests.md:819` | Both | new since the tag | blank |

## The owner, a decision

- The version: 2.3.0, to confirm.
- B11: a capture, or a waiver.
- The warnings to read: W1, W2, W3 and W5 (`01_CHECKLIST.md`).
- The Interface numbers, 120107 and 16001, were found by command. They are not in question.

No question is open in the attempt file.

## A command

- B17, CT-26: the fix is in (35fb6b3), so no code is left to write. It needs a commit after the audit whose subject starts with
  `CT-26: ` (`/dev-copilot:wow-apply-fixes CT-26`). A waiver of CT-26 by the owner would also close it.
- W5, not blocking: `/dev-copilot:wow-validate-seeds` for Forever, against ForeverDB v2026.12.31.378.
- W3, not blocking: `/dev-copilot:wow-screenshot-showcase`.

A commit that changes any file outside the docs makes the battery run again (B4).

## The bump

- B12: `/dev-copilot:bump-version 2.3.0`, once this record is ready.

## After the bump is merged and pushed

- B14: `/dev-copilot:wow-update-curseforge-project apply`, then `/dev-copilot:wow-release-checklist after-bump`.
