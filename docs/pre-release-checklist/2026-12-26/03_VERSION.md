# CombatTrail: version proposal, 2026-12-26

Base: 2.1.0 (TOC `## Version:` at 2.1.0-release).

Proposed: **2.2.0 (minor)**, the owner confirms it. The bump (c8b9cfb "Release 2.2.0") wrote 2.2.0.

**Owner ruling (2026-12-26):** every roster addon is released as 2.2.0 ("for all of the addons, make them a minor version increase - so they should all be on 2.2.0 now"; Ka0sAddonsCommonTasks `docs/2026-12-26-RELEASE/00_PLAN.md`, *Later rulings*). For CombatTrail the releasing-§3 reading below gives the same number, so the ruling changes nothing here.

- **Set by d8ebe00** "PRR2-LK: re-vendor LibKa0s v1.142.0": the re-vendor delivers three new Callout settings rows a player can use (Opacity, Tag line scale, Fade-out duration; `docs/settings-panel.md` rows added in 5cf9f83). Minor.
- The helper ranked 91f657e "README: Usage in feature sub-sections" and 5cf9f83 "PRR2-DOC: ..." minor from their words; lowered: 91f657e restructures README prose, 5cf9f83 removes dead exports and documents the rows d8ebe00 brought. Neither adds a surface itself.
- Everything else is patch (icon crop 10b3f82, title text ef702b7, Results/Retention caches PL-R-*, re-vendors v1.137.0 to v1.140.1, the 12.1.7 sample loadout and test-mode swap in 3c95b1a, the complexity split 9e9587d with behavior unchanged, fixes) or none (docs, smoke records, the bump c8b9cfb, the record 9133974).
- No major: no stored setting removed or renamed, no slash verb removed, no `NS.API.v1` change. `proposal.flags`: none.
