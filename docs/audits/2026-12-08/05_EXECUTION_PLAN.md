# 05 — Execution plan: Ka0s Combat Trail

The plan is ordered by risk, then by dependency. Each step runs luacheck and the harness under both
kit profiles, through `ka0s-bounded`, before it commits. Figures match `02_DEVIATIONS.md`:

| Basis | Total | Medium | Low | Info | MUST |
|---|---|---|---|---|---|
| Headline (roots) | 18 | 1 | 14 | 3 | 13 |
| Including dependents | 20 | 1 | 16 | 3 | 14 |

## Phase 1: the disabled state (the only Medium)

| Step | IDs | Work | Done when |
|---|---|---|---|
| 1.1 | CT-01 | Write `tests/test_disabled.lua` (D-1) and declare it in `tests/run.lua`. Expect red on CT-02. | All ten steps assert. Steps 3, 6 and 10 carry `red under` comments. |
| 1.2 | CT-02 | Move the skin-notice retry onto the addon's AceTimer or `PLAYER_REGEN_ENABLED`, and make the stood-down branch write nothing (D-2). | 1.1 goes green, and a direct case pins "disable within 5 s of a combat-refused notice writes nothing". |
| 1.3 | CT-02a | Add the `IsStoodDown` guards to the six zero-delay settles. | 1.1 step 4 stays green with the `C_Timer` pending count asserted. |
| 1.4 | CT-08 | Move non-unit events off the private frames (D-5). Do Probe and LaneAnchor first, then Loadouts, LaneVisibility and CombatLog. | 1.1 step 3 reads the AceEvent targets, and the suites pass on both clients. |

## Phase 2: the gates

| Step | IDs | Work | Done when |
|---|---|---|---|
| 2.1 | CT-03 | Write `tests/test_surface_parity.lua` (D-3). | One case per adopted major, with the grep in each comment. |
| 2.2 | CT-07 | Correct `docs/testing.md`'s commit gate. | Lizard appears only under Release, as the sighted runner. |

## Phase 3: owner decisions, then settings

See *Adoption declines for owner review* below. Wait for the owner's call on each item, then
either execute it or file a register row.

| Step | IDs | Work |
|---|---|---|
| 3.1 | CT-04 | Drop `omit` (D-4), or file a row. |
| 3.2 | CT-05 | Remove the *Debug logging* extra. This is not a decline candidate: the rule names the developer knob outright. |
| 3.3 | CT-06 | Adopt `Skin` / `Appearance` with migration stamp 13, or file a row. |

## Phase 4: small fixes

| Step | IDs | Work |
|---|---|---|
| 4.1 | CT-09 | Add the `LEVEL` member and use it at both sites. |
| 4.2 | CT-10 | Make the Share refusals print, and add the conformance cases. |
| 4.3 | CT-11 | Add `docs/forever-probes.md` and its map row. |
| 4.4 | CT-16 | Add the missing writer to the schema row. |
| 4.5 | CT-17 | Fix the issue labels and wording. |
| 4.6 | CT-14, CT-15 | Screenshots before publishing. Same-stem pairs going forward. |

## Phase 5: release prep (before tagging 0.1.0)

| Step | IDs | Work |
|---|---|---|
| 5.1 | CT-13 | Reduce the ten warned functions or record each (D-7). Then run `run-automated-tests.sh` in full and commit the bundle and `RESULTS.md`. |
| 5.2 | CT-12 | Re-decide the dispositions for every band file. |
| 5.3 | CT-19 | Re-vendor LibKa0s if a newer tag is wanted for the release. |

## Adoption declines for owner review

The owner asked that adoption declines not be filed as issues, and that they be collated in one
place for later review. No GitHub issue was filed by this audit. These are the places where
CombatTrail currently does not take a shape the library or standard provides.

| # | ID | What is declined | Current state | Owner's choice |
|---|---|---|---|---|
| 1 | CT-04 | Master controls' **General visibility**, **Master scale** and **Master opacity** rows | `settings/General.lua:58` omits them. The addon has eight movable windows, so options-ui-§15 requires them. | Adopt (drop `omit`), or ratify with a register row giving the reason. |
| 2 | CT-06 | The library's skin tab label **`Skin`** and key **`Appearance`** | The tab is relabeled and re-keyed *Look and skin* (`settings/General.lua:146`, `core/SkinSetup.lua:471`). | Adopt (needs a stored-tab migration), or ratify with a row. |
| 3 | CT-08 | AceEvent for non-unit event traffic | Five modules carry non-unit events on private frames, apparently to keep `SafeRegisterEvent`'s per-name refusal record. | Adopt AceEvent targets, or ratify the refusal-record reason with a row. |
| 4 | — | slash-commands-§2 feature-verb refusal (SHOULD) for `lane`, `ignore`, `dummy`, `race` | These verbs stay live while disabled (`settings/Slash.lua:123-124`). | A permitted decline that owes no row. Listed for awareness only. |
| 5 | — | Per-client bindings (`Bindings_Mainline.xml`) | Already ratified at `docs/ARCHITECTURE.md:380`. The SM-CT-RM58 Forever check and `open-evolutions` per-flavor bindings item are both still open. | Review when either closes. |
| 6 | CT-19 | LibKa0s releases after v1.124.1 (latest v1.128.0) | Pinned. Both diffs are empty at the pin. | Re-vendor when convenient. |

**Reminder for the owner:** review this table and decide items 1 to 3 before Phase 3 runs.
