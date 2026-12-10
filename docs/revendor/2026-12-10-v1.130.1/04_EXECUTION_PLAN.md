# 04 Execution plan

No candidate was adopted (03), so there is no implementation work and no candidate commit. The run is
the re-vendor commit alone, followed by the commit that adds this bundle.

Before each commit the gate runs in the foreground: `~/.claude/dev-copilot/bin/ka0s-bounded luacheck .`
at 0/0, `~/.claude/dev-copilot/bin/ka0s-bounded lua tests/run.lua` and the same with
`KA0S_KIT_CLIENT=forever` green (CLAUDE.md names both kit profiles), the 1500-line cap, and the
terminators `git check-attr eol` declares. `docs/test-cases.md` and the README badge move only if the
case count moves.
