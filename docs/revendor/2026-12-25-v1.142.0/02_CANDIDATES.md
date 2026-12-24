# Candidates: LibKa0s v1.141.0 -> v1.142.0

**Class A (delivered on the copy):**

- **The call-out's Opacity, Tag line scale and Fade-out duration rows** (`Callout` 9 / `CalloutSettings` 8,
  `docs/api/Callout/version-9.1.1.8-docs.md`, *What changed at this version*). The host registers `SchemaRows`
  and seeds defaults from the rows, so the three rows appear in the Race mode Callout tab's Look section and are
  stored under `callout.alpha`, `callout.tagScale` and `callout.fade`, with today's look as their defaults. The
  library asks each consumer for a smoke row per setting with a blank Result (options-ui-§28); those rows are added
  by this run's PRR2-SMOKE commit, not here.

**Class B (host change), all deferred to the addon's next settings coverage pass:**

- **Toast opacity** (`d.alpha` as a getter of a new `toast.alpha` key, an Opacity row on the new-best toast's
  settings, `SetAlpha` from its `onChange`; `docs/api/Toast/version-6-docs.md`). Would let a player fade the
  new-best toast (`modules/BestToast.lua`).
- **Toast sound channel** (`d.channel` as a getter, a row whose choices read `Toast.CHANNELS`; same doc). Would let
  the new-best alert follow the SFX or Dialog slider instead of Master. The addon's own toast sound rows
  (`toast.sound`, `toast.soundKey`) would sit beside it.

**Class C (no candidate):**

- `LibKa0s-Feed-1.0` and `LibKa0s-WaypointArrow-1.0` moved (feed opacity, arrow opacity) but this addon looks up
  neither major.

No GitHub issue is filed for the deferred items (the run's brief): they are inputs to the next
`/dev-copilot:wow-settings-coverage` pass on Combat Trail.
