# CombatTrail: version, 2027-01-02

- Base: 2.2.0
- Released as: **2.3.0** (minor), in 3bd663f8. The owner confirmed it on 2027-01-02.
- Set by:
  - 8f4d8c0 SET-1: Now line width and Glow thickness, per lane
  - bdffa36 RV-CT: re-vendor LibKa0s v1.148.0 and add Tool window scale
  - a0c9d3e CT-169: Insights shows when you fight
  - c1ff2bc feat(test-sim): 90 days of samples, /ct test merged, and boards on their own IDs

The whole proposal is in the ready record: `git show 3bd663f8^:docs/pre-release-checklist/2027-01-02/03_VERSION.md`.

## Release notes, as they stand in the README

- Fights are now kept for 90 days by default, up from 7, and a fight that holds a best no longer counts toward the saved fight limit
- Added a When You Fight chart to Insights, showing the days and hours you fight, and changing an Insights filter no longer freezes the game for a moment when you have hundreds of saved fights
- Added sliders for each cast lane's now line width and glow thickness, and a Tool window scale setting for the debug console, the simulator and the other tool windows
- Fixed Label text and Frame by name in the lane settings: both showed an empty dropdown, and you can now type in them
- Fixed the live DPS showing a long tail of decimals, and the HUD's damage chart filling up too early for pet classes
