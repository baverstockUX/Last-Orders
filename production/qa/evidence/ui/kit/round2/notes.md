# UI kit lane, round 2: evidence notes

Date: 2026-12-06. Godot 4.7.2, Compatibility renderer. Screens are captured
at 1920x1080, the game's own 3x of the 640x360 grid, with nothing rescaled
after capture (the same convention as round 1). Contact sheets are drawn at
1x and 4x.

This round reworks the kit's own art against both critic verdicts
(`production/qa/evidence/art/critic-ui_kit-wave1-r1-A.md` and `-B.md`).
Putting the kit on the real screens belongs to the Screens, Combat HUD and
Events lanes; the `autoplay_*` shots here show where that work stood when
this folder was made.

## Critic fixes

Verdict A, must fix:

| # | Fix | State |
|:-|:-|:-|
| 1 | Put the kit on the real screens | Not this lane (Screens, Combat HUD). Kit pieces and theme variations for it are ready, see "For other lanes". |
| 2 | Boss card value: N6 top light, N4 body, N3 underside, F3 pinstripe inside the Ink, hairline spikes removed; curse thorn hairlines removed, x lattice made one cross | Done. Boss trim is now Pewter over Dusk over Umbra with an Ember red pinstripe (Pewter is 5.5:1 on Soot). The corner is the claw from B8. Curse corners are an Ink plate holding one F3 cross plus two short thorns (a 2 px Blood core in an Ink outline) where the straight nail strokes were. The cross is 4x4 rather than 3x3 so it stays symmetric about the plate. |
| 3 | Parchment fibres, H6 specks gone, the bible's 2 px torn edge, same on the small note | Done. Centre tile holds W5 fibre strokes and one 3x2 Honey foxing spot (1.2% of the tile, test bound 0.5% to 4%), no Hearthlight pixels. The edge is tear segments 3 to 6 px long at depth 0, 1 or 2, stepping 1 px at a time (also across the tile seam), Ink outside with a W5 or W4 under-lip and no lone nubs; the small note uses the same edge. The page grew from 64x64 to 96x96 (same 12 px margins) so the 72 px tile has no visible repeat on full pages. |
| 4 | Hover keeps the Ink outer edge, Candle on the inner ring; grain on Primary and Danger | Done. All three hover files: Ink outer ring, Candle inner ring. Primary grain H3 (H4 on hover), Danger grain F1 (F2 on hover, H1 pressed). |
| 5 | Radio: 12 px circle, runs 4, 2, 1, 1, uniform F5 band, F6 arc top left, 6 px well | Done. Rows 4, 8, 10, 10, 12, 12, 12, 12, 10, 10, 8, 4; Ink outline, one F5 band (F6 arc on the upper left, H3 on the lower right), Ink inner ring, 6 px Soot well; the pip is a 4x4 Spark dot. Symmetric on both axes in all four files. |
| 6 | Felt nap: irregular 2 px clusters about 3%, no regular period | Done. Velvet and moss carry scattered 2 px nap strokes at 3.0% with no lone pixels and no grid. Wiring the velvet into the Fortune Roll is the Screens lane's (it is wired in `autoplay_005_tavern_fortune.png`). |

Verdict A, nice to have:

| Fix | State |
|:-|:-|
| 2 px chamfer on oak, inset and buttons | Done (also cards' corner brackets, tag, tabs and felts). |
| Uncommon in Frost (C5 body, C6 light, C4 underside) | Done. |
| Common is plain iron (N7 over N5 rivets) | Done. |
| XP as a 2 px Honey line | Done: `ui_bar-frame_xp-line_24x4` and `ui_bar-fill_xp-line_24x4`, theme variation `BarXpLine`. |
| Divider with a centre ornament | Done: `widgets/ui_divider-knot_15x7.png` and `UiKit.divider()`. |
| Switch reads "I II" | Done: the thumb grip is gone, gold against grey carries the state. |
| Bible drift to record | Not this lane: listed under "For the art bible" below. |

Verdict B, must fix:

| # | Fix | State |
|:-|:-|:-|
| 1, 2, 4 | Card frames on reward screens, results page from kit pieces, hub, HUD and toasts on the kit | Not this lane (Screens, Combat HUD). |
| 3 | Focus ring: H5 outer band, H3 inner band, H6 glints | Done exactly as specified. No Gold, Spark or Candle left in the ring. |
| 5 | Primary and Danger grain | Done (see A4). The grain runs in long sparse streaks under the lit row and over the underside; the buttons are now 96x24 with an 84 px tiled centre so the streaks never read as a dashed rhythm. |
| 6 | Layout faults (abandon text under the close disc, hearth status lines, run map labels) | Not this lane. The abandon overlap is still visible in `screen_abandon.png`. |
| 7 | Hover keeps Ink on parchment | Done (see A4). |
| 8 | Curse nail strokes deleted; boss jewel becomes a 2 px gold claw holding a 2x2 F3 gem with an F6 glint | Done. |
| 9 | Parchment H6 specks to W6; felt grid to irregular nap | Done (see A3 and A6). |
| 10 | Typography | Not this lane (fonts unchanged as briefed). |

Verdict B, nice to have:

| Fix | State |
|:-|:-|
| HP fill row 7 F1 to F2 | Done. The N2 track was not taken: the bible names a Wine track. |
| Hearthlight ribbon for LEVEL | Done: `ui_ribbon_hearth_96x32`, H2 cloth, H3 crest, H4 seams, theme variation `PanelRibbonHearth`. Straw heading text is 7.7:1 on it. |
| Common studs in pewter | Done. |
| Rare gem glint N8 to A3 | Done (the rare file no longer holds the trio). |
| Parchment body flecks and a tiled centre | Done (see A3). |
| Naming: tabs `hover` and `normal` | Done: `ui_tab_hover_24x24`, `ui_tab_normal_24x24`. The old piece names `tab_hovered` and `tab_unselected` still resolve through `UiKit.ALIASES`, and the theme's TabBar stylebox names are unchanged. The `widgets/` folder stays; see "For the art bible". |
| Roll panels' empty space | Not this lane (Screens). |

## API added (no names removed)

- Theme variations: `PanelParchmentBurnt` (charred rim for the run results),
  `PanelRibbonHearth`, `BarXpLine`.
- `UiKit.ribbon_type(&"blood" | &"hearth")`, `UiKit.bar_type(&"xp_line")`,
  `UiKit.divider(ornament := true, min_width := 48.0)` (a Control that draws
  the groove and the centre knot), `UiKit.ALIASES`.
- `UiPalette.HEARTH_1` and `HEARTH_2` constants (the ramps used by
  `readable_on` are unchanged).

## Files in this folder

- `gallery_kit.png`: every control in every state, the shared divider, both
  ribbons and the XP line.
- `gallery_kit_cards.png`: six rarity frames, lit, disabled and focused;
  velvet and moss felt with dice.
- `gallery_kit_focus.png`: the hearth-amber focus ring on oak, parchment, a
  card, Primary and Danger, over scene art, and live.
- `gallery_kit_pages.png`: an event-sized parchment page (Hearthlight
  ribbon, divider with knot, a focused button, Primary and plain buttons) and
  the burnt results page (Blood ribbon, plain divider, inset, Primary).
- `screen_*.png`: real screens from the gallery with the new theme:
  settings with a focused row and switches on (gameplay, display with
  Colour-blind palette and Reduce motion on, audio), title, pause, abandon,
  toasts, roll, roll offer, rebind, errors.
- `autoplay_*.png`: a 160 s autoplay run (title, tavern, Ledger of Tales,
  Fortune Roll on velvet felt, run map, level-up perk and training cards,
  event page, treasure, elite and boss fights, hearth, run results on the
  burnt page).
- `sheet_kit_1x.png`, `sheet_kit_4x.png`: every kit PNG (76) at 1x and 4x.
- `sheet_before_after_4x.png`: 71 pieces, round 1 against round 2, matched by
  name and state.
- `palette_census.md`: the census table for every kit PNG.

The sheets and census are made by `assets/art/ui/_source/kit_sheet.py` and
`assets/art/ui/_source/kit_census.py`; the art by
`assets/art/ui/_source/paint_ui_kit.py`.

## Checks run

- Census: 76 files, all on the master 32 plus at most one accent ramp, binary
  alpha, no orphans, canvas matches the name, none holds Gold, Spark and
  Candle together.
- `tests/unit/ui/ui_kit_test.gd`: 33 tests pass (14 new: old tab names
  resolve, ribbon and XP line types, the divider, Ink outer edge on every
  button and the focus ring, Candle inner ring on hover, Primary and Danger
  grain, focus ring colours and contrast, no trio and one accent ramp per
  piece, radio shape and symmetry, felt nap with no lone pixels, the torn
  edge rules, parchment fibre coverage, ribbon cloth and heading contrast,
  boss trim contrast and pinstripe).
- Full suite: 1181 test cases in 123 suites, 0 failures.
- Pad bot (one run, gamepad only, theme changes touch every screen): reached
  the run results and back to the tavern with fails=0, rescues=0,
  warnings=0 (title, tavern, run map, combat, event, merchant, treasure,
  hearth, boss, results).
- Painter is deterministic: a second run writes byte-identical PNGs.

## For other lanes

- Screens: `PanelParchmentBurnt` plus `ButtonPrimary` for the results page
  (already in `autoplay_031_run_results.png`); `UiKit.ribbon_type(&"hearth")`
  for LEVEL and `&"blood"` for SPOILS and boss rewards (the level-up shot
  still uses the Blood ribbon); `UiKit.divider()` for the pause page (still a
  plain line in `screen_pause.png`).
- Events: `UiKit.divider()` gives the event page the same rule as the
  results page.
- Combat HUD: `BarXpLine` is the bible's slim XP bar.

## For the art bible

Record: panel sources 64x64 (oak) and 96x96 (parchment) with 12 px margins,
buttons 96x24 with 6 px margins, the `ui/widgets/` folder, the Boss, Boon and
Curse card tiers, the Hearthlight ribbon, the 2 px XP line and the burnt
parchment, and the focus ring now in Hearthlight (H5 and H3 between Ink).
