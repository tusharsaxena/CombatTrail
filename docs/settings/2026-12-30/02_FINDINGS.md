# Settings review 2026-12-30: findings

## Coverage now

67 lines of elements and knobs:

| Mark | Lines |
|---|---|
| R | 26 |
| T | 1 |
| L | 3 |
| F | 1 |
| — | 36 |

There is no `## Fixed by design` section in `docs/settings-panel.md`, so only the title bar, ruled earlier, carries `F`. No line is
slash-only. Of the 36 open lines, 2 are proposed as settings (one decision) and the rest are drafted for the register.

## Missing (SC)

| Id | Priority | What | Where | Value today | Rule | Decision |
|---|---|---|---|---|---|---|
| SC-1 | P2 | Lanes: Now line's width | `modules/LaneRender.lua:66` | 2 px | options-ui-§25 | D-1 |
| SC-2 | P2 | Lanes: Glow's thickness | `modules/LaneRender.lua:67` | 2 px | options-ui-§25 | D-1 |
| SC-3 | P3 | Lanes: Stack count and spell name size | `modules/LaneRender.lua:397` | 40% and 35% of the icon, at least 8 pt | options-ui-§27 | D-2 |
| SC-4 | P3 | Lanes: Gap between a lane and its label | `modules/LaneRender.lua:566` | 4 px beside, 2 px above or below | options-ui-§27 | D-2 |
| SC-5 | P3 | Lanes: Pet label dimmed with no pet out | `modules/LaneRender.lua:65` | half | options-ui-§27 | D-2 |
| SC-6 | P3 | Lanes: Most icons on one lane | `modules/LaneRender.lua:60` | 64 | options-ui-§27 | D-2 |
| SC-7 | P3 | DPS HUD: Smallest and largest width, and spell rows | `modules/Hud.lua:162` | 260 to 600 px, 3 to 15 rows | options-ui-§27 | D-2 |
| SC-8 | P3 | DPS HUD: Closing delay when the fight-over card is off, and after the mouse leaves | `modules/Hud.lua:167` | 2 s | options-ui-§27 | D-2 |
| SC-9 | P3 | DPS HUD: Clock drawn larger than its Font size | `modules/Hud_States.lua:82` | about 1.5 times | options-ui-§27 | D-2 |
| SC-10 | P3 | DPS HUD: Share's size and column | `modules/Hud_Breakdown.lua:47` | 2 pt under the amount, 44 px | options-ui-§27 | D-2 |
| SC-11 | P3 | DPS HUD: Gap between spell rows | `modules/Hud_Breakdown.lua:44` | 2 px | options-ui-§27 | D-2 |
| SC-12 | P3 | DPS HUD: Pace line's width and the chart's icon size | `modules/Hud_Chart.lua:60` | 2 px, 12 px | options-ui-§27 | D-2 |
| SC-13 | P3 | DPS HUD: Room above the best on the chart | `modules/Hud_Chart.lua:55` | 15% | options-ui-§27 | D-2 |
| SC-14 | P3 | DPS HUD: Pace bar's height | `modules/Hud_Chart.lua:64` | 8 px | options-ui-§27 | D-2 |
| SC-15 | P3 | Fight: How long a fight survives Feign Death or Vanish | `core/Constants.lua:66` | 4 s, then 2 s of quiet | options-ui-§27 | D-2 |
| SC-16 | P3 | Fight: Casts counted before the pull | `modules/Casts.lua:41` | 10 s | options-ui-§27 | D-2 |
| SC-17 | P3 | Fight: What counts as a long cooldown in the timeline and the Combat Sequence | `modules/Casts.lua:43` | 29 s | options-ui-§27 | D-2 |
| SC-18 | P3 | Fight: Targets kept per fight, note length | `modules/Recorder.lua:64` | 10, 200 characters | options-ui-§27 | D-2 |
| SC-19 | P3 | Combat Sequence: Lines held in memory | `core/Constants.lua:77` | 2000 | options-ui-§27 | D-2 |
| SC-20 | P3 | Results window: Smallest size and detail width | `modules/Results.lua:50` | 360 px high, detail 440 px | options-ui-§27 | D-2 |
| SC-21 | P3 | Results window: Opacity | `modules/Results.lua:853` | Master opacity only | options-ui-§27 | D-2 |
| SC-22 | P3 | Results window: Columns and their order | `modules/Results_Fights.lua:52` | fixed | options-ui-§27 | D-2 |
| SC-23 | P3 | Results window: Rows a wheel notch moves | `modules/Results_Table.lua:37` | 3 | options-ui-§27 | D-2 |
| SC-24 | P3 | Results window: Zoom steps and pan of the timeline | `modules/Results_TimelineData.lua:62` | 1 to 8 times, a quarter at a time | options-ui-§27 | D-2 |
| SC-25 | P3 | Results window: Green and red limits of an Insights share | `modules/Results_Insights.lua:246` | 90% and 70% | options-ui-§27 | D-2 |
| SC-26 | P3 | Results window: Fights before Insights rates consistency | `modules/Results_InsightsData.lua:56` | 3 | options-ui-§27 | D-2 |
| SC-27 | P3 | Share to chat: What a shared line says | `modules/Share.lua:38` | target, length, DPS, spec, item level, top 2 spells | options-ui-§27 | D-2 |
| SC-28 | P3 | New-best toast: Its size and what it says | `modules/BestToast.lua:73` | 355 px of text | options-ui-§27 | D-2 |
| SC-29 | P3 | Race mode: Races listed under Top races | `modules/RaceWindow_Board.lua:73` | 3 | options-ui-§27 | D-2 |
| SC-30 | P3 | Race mode: Sections of the Race window | `modules/RaceWindow_Board.lua:57` | all shown | options-ui-§27 | D-2 |
| SC-31 | P3 | Race mode: Scale and opacity of the Race window | `modules/RaceWindow.lua:257` | the DPS HUD's | options-ui-§27 | D-2 |
| SC-32 | P3 | Race mode: Clock color through a race | `modules/RaceWindow_Board.lua:79` | green for half, red for the last 10 s | options-ui-§27 | D-2 |
| SC-33 | P3 | Race mode: Race lengths offered | `modules/Race.lua:81` | 0:30 to 5:00, or 10 to 900 s typed | options-ui-§27 | D-2 |
| SC-34 | P3 | Race mode: How long the windows stay after the last dummy | `modules/AutoArm.lua:64` | 3 s | options-ui-§27 | D-2 |
| SC-35 | P3 | History: When old fights are removed | `modules/Retention.lua:38` | at login and once a day | options-ui-§27 | D-2 |
| SC-36 | P3 | First run: When the skin picker opens | `core/CombatTrail.lua:38` | 2 s after login, once | options-ui-§27 | D-2 |

SC for the look: none. Every color, font and texture a player sees comes from a row, a skin token or a listed exception, and
every look row with a skin value has its *Use the skin's ...* companion.

## Misplaced (SL)

None. The 2026-12-09 rework arranged this panel, every tab passes the density rules, and the one-row sections (*Both lanes*,
*Refresh*, *Color-blind safety*, *Ability timeline*, *Clock*) were ratified there.

## Badly worded (SR)

**Across the panel.** 181 of the 182 rows this addon writes itself (one lane counted) never say what the
row starts at (options-ui-§32). They are counted in their own tab below and not repeated.
"Stays live" below means the row can be changed while it has no effect; options-ui asks for it to gray out and to say what
it needs.

| Id | Tab | Severity | What reads badly | Rows re-worded | Decision |
|---|---|---|---|---|---|
| SR-1 | Lanes > General | Low | *Copy from* is not in the glossary's words (*Copy settings from*), and its tooltip leaves out that it unlinks the Pet lane. *Lock the lanes* names two commands where one clause does. | 4 | D-3 |
| SR-2 | Lanes > Size and position | Low | *Direction*, *Gap (px)*, *Point* and a bare *Scale* are words the glossary rules out. *Gap* does nothing on a Free lane and *Frame by name* nothing off a unit frame; both stay live and do not say so. | 13 | D-4 |
| SR-3 | Lanes > Icons | Low | *Long cooldown (seconds)* does nothing while Glow long cooldowns is off, stays live and does not say so. *Border style* says that empty draws it flat, but the value on screen is Flat. The two *Use the skin's color* rows say "Draw this" and "the swatch". | 11 | D-5 |
| SR-4 | Lanes > Background and border | Low | *Background texture* and *Border style* describe an empty value, and the value on screen is Flat. The texture rows do nothing while Show background is off and stay live. | 7 | D-6 |
| SR-5 | Lanes > Ticks and labels | Low | Four rows do nothing while their Show row is off, stay live and do not say so. | 9 | D-7 |
| SR-6 | Lanes > Visibility | Medium | *Hide after combat* says it applies "when it shows in combat only", and it also applies to In combat or with a target. It does nothing on Always, the default, and stays live. Six rows share one tooltip that never names the place. *In combat only* is Only in combat on General. | 14 | D-8 |
| SR-7 | DPS HUD > Behavior | Medium | *Show the HUD* explains another row's default inside its own value. Six rows depend on another one; four of them do not say so in the usual words, and none grays out. *Fade after the fight* is 41 characters, one over the budget, and *refresh rate* is a word the glossary rules out. | 11 | D-9 |
| SR-8 | DPS HUD > Layout | Low | *Spell bars* are called spell rows on every other row, and its tooltip explains how the HUD shares its height. | 9 | D-10 |
| SR-9 | DPS HUD > Clock and figures | Low | The clock's *Font size* explains itself by a retired addon (*as DPS Race's clock does*). *Same color as Damage* says it colors your DPS live as well, and the swatch it turns off is only read on the fight-over card (`modules/Hud_States.lua:324`). The seven companions say "this text" and "the swatch" instead of naming the thing and the row. | 8 | D-11 |
| SR-10 | DPS HUD > Damage chart | Low | *Shortest cooldown* says it needs Show cooldown icons and stays live. The same idea on the Lanes page has another name. | 5 | D-12 |
| SR-11 | DPS HUD > Spell rows | Low | *Row height* names the row *Spell bars*, which the Layout decision renames; the rest lack their default. | 6 | D-13 |
| SR-12 | DPS HUD > Window | Medium | *Show title* and *Show footer* also change the Race window and the Combat Sequence window (`modules/RaceWindow.lua`, `modules/LogWindow.lua`), and the tooltips speak of the HUD alone. *Point* is the glossary's Anchor point. | 8 | D-14 |
| SR-13 | Combat Sequence > General | Low | Both rows under the switch do nothing while it is off and stay live. *Where the Combat Sequence lives* is a sentence, not a name. | 3 | D-15 |
| SR-14 | Combat Sequence > Docked drawer | Low | *Rows shown* explains how the HUD keeps its height. | 2 | D-16 |
| SR-15 | Combat Sequence > Detached window | Low | *Lock the window* is *Lock this window* in the glossary, and the scale and opacity texts do not follow the pattern. | 6 | D-17 |
| SR-16 | Combat Sequence > Order and display | Medium | A setting is called *N (ms)*, which means nothing on its own. *Text size* is Font size in the glossary, *Time* and *Row washes* do not say what they do. | 9 | D-18 |
| SR-17 | Combat Sequence > What to show | Low | *Buffs gained / lost on you* uses a slash for or. None says its default. | 7 | D-19 |
| SR-18 | Combat Sequence > Storage | Medium | Seven rows do nothing while *Save a sequence with each fight* is off, stay live and do not say so. The six saved kinds share one tooltip. *Fights that keep their sequence (0 = all)* is 41 characters, one over the budget. | 9 | D-20 |
| SR-19 | Combat Sequence > Results window | Low | Four chips share one tooltip that never names the chip. | 5 | D-21 |
| SR-20 | History > Recording filters | Medium | Nine rows share one tooltip that never names the content. *Minimum fight length* says its default in other words than every other row. | 11 | D-22 |
| SR-21 | History > History | Low | None says its default, and *Maximum stored fights* takes four sentences. | 3 | D-23 |
| SR-22 | History > Results window | Low | *Window scale* does not follow the pattern, and none says its default. | 5 | D-24 |
| SR-23 | History > New-best toast | Low | Two tooltips repeat the slider's range, *Toast scale* is the one scale not shown in percent, and *Toast sound* does nothing while Play a sound is off and stays live. The code keeps it live on purpose (`settings/History.lua:202`); no ruling records that. | 6 | D-25 |
| SR-24 | Race mode > General | Medium | The switch is called *Race mode*, not Enable Race mode. *Show the Race window near a training dummy* is 42 characters, two over the budget, and the text of the row under it runs to four sentences. | 5 | D-26 |
| SR-25 | Race mode > End of the race | Low | *Center countdown from* does nothing while the countdown is off and stays live. *Sticky-combat hint* and *the buzzer* are the addon's own words, and three tooltips repeat a slider's range or the pull-timer comparison. | 4 | D-27 |
| SR-26 | Race mode > Scoring rules | Low | Both tooltips repeat the slider's range and explain how a saved race keeps its value. | 2 | D-28 |
| SR-27 | Race mode > Race window | Low | *Side of the DPS HUD* and *Match the DPS HUD's height* do nothing on a detached window, stay live and do not say so. | 4 | D-29 |

## Upstream items

All four are the library's, and the KickCD, PanelMaster and AuraMaster reviews of the same day already raised them. They are not
asked again here.

- The color swatches open with "The background color." and the like, and *Bar opacity* with "How opaque the bar's fill is."
  (`libs/LibKa0s/OptionsCompose.lua:751`).
- The rows of the Skin tab do not say their default (`libs/LibKa0s/OptionsAppearance.lua:123`).
- *Minimap button* is stored for the whole account and does not say so (`libs/LibKa0s/OptionsComposeMaster.lua:149`).
- A composed border's style and thickness stay live while *Show border* is off. The library has no field to gray them
  (`libs/LibKa0s/OptionsCompose.lua`).

## Side findings

Noticed on the way. Changed only if the owner says so; `/dev-copilot:review` is their home.

- *Show DPS HUD in combat* off is the same as *Show the HUD: Only when you open it*, except for races. The 2026-12-09 rework
  recorded folding it into *Show the HUD* as its side finding S-4. It is still open.
- `defaults/Profile.lua` and some comments still speak of the retired global font scale.
- *Font size* of the clock is drawn about one and a half times as large (`modules/Hud_States.lua:82`). D-11 fixes the words;
  storing the drawn size would need a migration.

## Taste notes

- *Anchor* names a mode and *Anchor point* a point, on the same section.
- *Seconds shown* and *Fade portion* are the addon's own words. Both read well enough.
- *Show the filter chips* and *Rows shown* appear on two tabs, once for each home of the Combat Sequence.

## For another part

All three parts ran, so nothing is handed over.

## Carried forward

There is no earlier bundle under `docs/settings/`. From `docs/settings-rework/2026-12-09/`: S-2, six pages where options-ui-§4
prefers five, was left to the standard and is not asked again. The audit's open rows are the audit's; CT-21 already covers
the words of General > Window.
