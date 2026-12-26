# CombatTrail: owed before the release, 2026-12-26

## The owner, a decision

- Confirm the version: 2.2.0 (minor), see `03_VERSION.md`.
- W1: 317 older blank smoke rows (themes in `01_CHECKLIST.md`).
- W2: #14 (medium bug), enhancements #8, #1.
- W3: screenshots predate the icon crop, the title change and the v1.138.0/v1.142.0 looks: `/dev-copilot:wow-screenshot-showcase`.

## The bump

- B4 (battery, Step 2), B12 (version everywhere, Step 4), B15 (test and sim re-look, Step 1b): `/dev-copilot:bump-version 2.2.0 interface=120107`.

## After the bump is merged and pushed

- B14: `/dev-copilot:wow-update-curseforge-project apply` once the bump commit is on master and pushed (releasing-§4 step 6), then a re-run of `/dev-copilot:wow-pre-release-check commit`.
