# Execution plan

One commit, RV-CT.

1. The payload whole, the provenance line (and the archive line above it in `CLAUDE.md`, which still named v1.142.0), the
   prunes by `tools/prune-icons.lua`.
2. The suites on the payload alone: nothing turned red, so no pin moved.
3. Tests first, red without the row: `tests/test_fade.lua` (the fourth row, its default, a write through the addon's
   seam, `W.ToolScale`, an open console resized at once, and a composed row saying its default once).
4. `toolScale = true` in `settings/General.lua` with the two words in `locales/enUS.lua`, `toolScale = 1` in
   `defaults/Profile.lua`. An added key, so no schema step.
5. Docs, and smoke rows SM-CT-FD13 and SM-CT-FD14.
