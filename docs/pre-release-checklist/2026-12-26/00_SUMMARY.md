# CombatTrail: pre-release check, 2026-12-26

Standard v2.142.0 (WowAddonStandards master 10ff37b, read from the clean sibling checkout, equal to `git ls-remote origin master`). HEAD d3b4a3f on master when checked; the bump's Step 2 then added 9e9587d (REL: complexity: split Fights.Facets and Retention.StoreBytes under CCN 15), the commit the release battery measured. Last tag 2.1.0-release (2026-12-17), 46 commits since. Run as `/dev-copilot:bump-version`'s Step 0b (B4, B12, B15 owed to its later steps, B14 owed until after the bump; never `commit`). Retail interface 120107 confirmed by the owner (`interface=120107`).

Verdict: ready (B4's battery, B12, B14 and B15 owed)

Proposed version: 2.2.0 (minor, set by d8ebe00 "PRR2-LK: re-vendor LibKa0s v1.142.0", new Callout settings rows a player can use), the owner confirms it.

Next: releasing-§4 step 4, `/dev-copilot:bump-version 2.2.0 interface=120107`

Blockers: 10 passed / 0 blocking / 4 owed / 2 n/a / 0 not evaluated. Warnings raised: 3 (W1, W2, W3).
