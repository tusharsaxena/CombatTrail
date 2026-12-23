# CLAUDE.md — Ka0s Combat Trail

**Ka0s WoW addon.** Adheres to the **Ka0s WoW Addon Standard** —
https://github.com/tusharsaxena/WowAddonStandards

## Standards compliance (read first)

This repo is built to the **Ka0s WoW Addon Standard** (URL above). All development here — features,
refactors, doc changes — MUST conform to it. The standard is the source of truth for layout, TOC
shape, the Ace substrate, schema-driven settings, slash/prefix conventions, locales, Compat,
tests/lint, and doc structure.

**If a change would deviate from the standard, STOP and flag the deviation explicitly.** Do not
silently deviate and do not silently "fix" to match. Surface it and let the user decide which of
two things it is:

1. **An accepted deviation** — this addon intentionally differs; record it as a row in
   `docs/ARCHITECTURE.md` -> `## Documented deviations`, shaped
   `| Rule | What differs | Why | Decided | Re-check trigger |`, where Rule is the `filename-§N`
   reference. That register is the single home: the reasoning may live in the issue-audit GitHub
   issue or an audit bundle and the row cites it, but a deviation not in the register is not ratified.
2. **A change to the standard itself** — the standard's definition should evolve; the update
   belongs upstream in the WowAddonStandards repo, after which this addon conforms to the new rule.

When in doubt, treat standard conformance as a hard requirement and ask.

Start here, then read the docs:

- **`docs/ARCHITECTURE.md`** — the hub: the module map, the per-client feature table, the bus
  messages, the event wiring per state, the secret-value invariants, the Documentation map and the
  deviation register. **`docs/module-map.md`** lists every file and the load order.
- **`docs/testing.md`** — how to verify: both kit profiles, lint, complexity, the commit gate, suite
  order and `--jobs`.
- **`docs/smoke-tests.md`** — the in-game suite and the `/ct probe` steps the owner runs.
- Then the topic docs the hub's Documentation map lists: `docs/scope.md`, `docs/schema.md`,
  `docs/settings-panel.md`, `docs/data-flow.md`, `docs/common-tasks.md`, `docs/slash-dispatch.md`,
  `docs/compat-layer.md`, `docs/message-bus.md`, `docs/profiles.md`, `docs/debug.md`,
  `docs/known-limitations.md`, `docs/midnight-quirks.md`, `docs/forever-quirks.md`,
  `docs/forever-probes.md`, `docs/tooltips.md`, `docs/validate-seeds.md`, `docs/performance.md` and
  `docs/test-cases.md` (generated: the authoritative case inventory).
- **`docs/superpowers/specs/2026-11-10-combat-trail-design.md`** — the v0.1.0 design: Player and Pet
  cast lanes, the live DPS HUD and the fight history. Damage comes only from `C_DamageMeter`, and a
  secret value is only ever copied into a C-side widget, never inspected (spec §3).
- **`docs/superpowers/plans/2026-11-10-combat-trail-v0.1.0.md`** — the build plan and its status
  ledger. A resumed session continues from the first row that is not `done`.

Green gate before every commit: `lua tests/run.lua`, `KA0S_KIT_CLIENT=forever lua tests/run.lua` (the
addon serves Retail and WoW Forever, so the suite runs under both kit profiles, clients-§6), the same
two with `--jobs auto` (every suite stands on its own; `docs/testing.md`, *Suite order and `--jobs`*) and
`~/.claude/dev-copilot/bin/ka0s-bounded luacheck .` (0/0; the kit bounds the suite on load, and
`luacheck` loads no kit, so it runs through the bounded runner, testing-§15), plus the seed tool's
tests, `python3 -m pytest -q -p no:cacheprovider tools/seeds` (the seed contract,
`docs/validate-seeds.md`, which supersedes DPS Race's). Never
auto-stage/commit/push and never bump the version without an explicit instruction.

This addon vendors **[LibKa0s](https://github.com/tusharsaxena/LibKa0s)** into `libs/LibKa0s/` and
its test kit into `tests/_kit/`, both copied whole from the tag below (`git -C ../LibKa0s archive
v1.140.0`, commit 2aebed8ffe62b762e758cce394b3fc19b92b64ef), with `libs/LibKa0s/media/icons/` and
`libs/LibKa0s/media/sounds/` pruned to their declarations by the tag's own `tools/prune-icons.lua`.
**Never edit anything under `libs/` or `tests/_kit/`**: a library problem is filed on LibKa0s and
re-vendored back, because the next re-vendor silently reverts a local edit. The Ace3,
LibSharedMedia, LibDataBroker and LibDBIcon copies are Panel Master's (the set that loads on both
clients).

Bundles [LibKa0s](https://github.com/tusharsaxena/LibKa0s) v1.140.0 (MIT).
LibKa0s icons: chart, chevron-down, chevron-left, chevron-right, chevron-up, clear, close, confirm, copy, expand, eye, flag, info, lock, minimise, move, ph:check, ph:flag, ph:ghost, ph:list-bullets, ph:paw-print, ph:skull, ph:trophy, ph:x, reset, settings, sort-down, sort-up, unlock, volume-high.
LibKa0s sounds: callout/male-arena-john, callout/female-kathleen, callout/female-kristin, callout/female-cori, callout/female-bella, callout/male-joe, callout/male-john, callout/male-norman.
LibKa0s forever: no.

The first of those four lines is the **provenance line**: `tests/test_vendor_sync.lua` reads it and
compares both vendored payloads against that tag in the sibling checkout, so it moves in the same
commit as the vendored bytes. The second is the **icon declaration** (`library-stack-§7`): the same
gate holds `libs/LibKa0s/media/icons/` to exactly those names. They are the marks the library draws
for this addon (the debug console's copy, clear, minimise, expand and close, the skin picker's settings gear and eye,
and the small marks beside skinned controls) plus the ones the HUD and the Results window draw as
they arrive from DPS Race, the paw on pet spell rows, and the flag on the HUD's Race button. The
third is the **sound declaration** (`library-stack-§7`, *The sound subset*): the same gate holds
`libs/LibKa0s/media/sounds/` to exactly those voice packs, each folder whole with its license and
credits. They are the eight voices `LibKa0s-Callout-1.0` offers for the race countdown, in the
library's `PACKS` order (Arena John, the default, first); with no line the gate would hold the folder
empty. The fourth is the **Forever declaration** (`library-stack-§7`, *The Forever data opt-in*):
`no.`, because this addon reads neither `LibKa0s-ForeverDB-1.0` nor `LibKa0s-Recipes-1.0`, so the
copy carries neither `LibKa0sForever.xml` nor the files it lists, and the TOC lists only
`libs\LibKa0s\LibKa0s.xml`.
