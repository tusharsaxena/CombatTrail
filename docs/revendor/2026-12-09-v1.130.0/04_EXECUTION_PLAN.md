# 04 Execution plan

One commit per adopted candidate, after the re-vendor commit (`3050751`), in this order. Before every
commit the gate runs in the foreground: `ka0s-bounded luacheck .` at 0/0, `ka0s-bounded lua
tests/run.lua` and `KA0S_KIT_CLIENT=forever` green, and `tools/seeds` pytest. It also checks the
1500-line cap and the terminators `git check-attr eol` declares, and regenerates
`docs/test-cases.md`, the README badge and the `docs/testing.md` counts whenever the count moves. A
characterization test is written before any untested code is touched. Each assertion checks what the
player sees or what gets written, not only that the code still runs.

| Id | Files | Test first | The assertion that proves it | Commit |
|---|---|---|---|---|
| B-2 | `settings/General.lua`, `settings/History.lua`, `settings/Lanes.lua`, `settings/OptionsSetup.lua` (the library-absent stub owes `RefuseInCombat`), new `tests/test_confirm_combat.lua` (the stub member is held by `tests/test_surface_parity.lua`'s grep-derived Options case) | In combat: each press opens no popup, and each `OnAccept` writes nothing, prints the library's one gray notice per combat and no sentence of its own. Out of combat: the act runs as before. A `/ct resetall` popup accepted in combat still resets (the slash verb keeps its own rule) | A planted value survives a refused accept (no profile reset, no purge, no lane reset); the notice is `COMBAT_LOCKED_NOTICE`, printed once over two refusals | `LG: refuse the settings pages' own confirmations in combat` (`9b32163`) |
| B-1 | `core/CombatTrail.lua`, `tests/test_preview.lua` | With test mode on, Reset all settings (the popup's accept) ends it. While a simulation runs, `general.testMode` set to false leaves the simulation running. Off, set(false) prints nothing | `NS.IsTestMode()` false after the reset; `NS.Sim.IsOn()` still true after set(false); no new print | `LG: Reset all settings ends test mode, and the Test mode row's set takes a value` (`8e12106`) |
| B-3 | `modules/Countdown.lua`, `locales/enUS.lua`, `tests/test_countdown.lua`, `tests/test_showcase.lua` | The call-out's `Stats().tag` reads `TEST` for test mode's word, `SIM` for the sim's, and nil for a real race's. The voice stays the stock key's | `Stats().tag` and the shown text, per mode; a real race's numbers, STOP and word carry no tag | `LG: the call-out's test and sim words carry the mode's tag` (`63fb791`) |
| B-4 | `modules/BestToast.lua`, `modules/Preview.lua` (`Preview.ModeTag`, the one home of the tag, which B-3's call-out reads too), `tests/test_toast.lua`, `tests/test_showcase.lua` | The title line of *Test toast*, test mode's sample race toast and the sim's toast reads `New best:` plus the tag. A real toast's reads `New best:` alone | The built title FontString's text | `LG: a sample's new-best toast carries the mode's tag` (`3a140a7`) |
| B-5 | `tests/run.lua` | The whole suite, which uses `T.secret`, `T.reveal`, `T.isSecret` and `T.installSecretValue` throughout | Same count, all green | `LG: the runner takes the secret simulator from Kit.expose` (`19e4ba0`) |

All five landed as planned, each green at its own gate (05). One deviation from the plan: B-3 first
shipped its own `Countdown.SampleTag`, and B-4 folded it into `Preview.ModeTag` so the call-out and the
toast read one helper.
