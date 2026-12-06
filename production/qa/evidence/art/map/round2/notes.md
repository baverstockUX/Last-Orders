# Run map (cellar cutaway), round 2: evidence notes

All map art is still hand-placed in Python (`assets/art/map/_src/gen_map_art.py`
and its modules); no AI images were used. Screenshots are 1920 x 1080 (3x);
each has a `_1x` copy at the game's 640 x 360 grid (nearest neighbour).

## Files here

| File | What it shows |
|---|---|
| `map_act1.png`, `map_act2.png`, `map_act3.png` (+ `_1x`) | Each act after the intro card has gone (Act 2 is a clean shot) |
| `map_act{1,2,3}_top_sign.png` (+ `_1x`) | The carved act sign and the room above |
| `map_act3_intro_card.png` (+ `_1x`) | The title card centred on the cutaway, clear of the side card |
| `map_act1_lair_lit_braziers.png`, `map_act3_lair_lit_braziers.png` (+ `_1x`) | The lair row with both braziers burning |
| `map_act3_final_hand_vault.png` (+ `_1x`) | Hero in the lair, the Final Hand vault lit and selected |
| `map_act1_walk_down_the_stairs_3x.png` | Two frames of the 1x hero walking the stairs |
| `before_act2_passages_through_props.png` | Same Act 2 view before the lane layout (new art, old placement) |
| `side_cards_all_acts_1x.png`, `side_cards_act{1,2,3}_3x.png` | Every side card (9 types) in every act |
| `sheet_chambers_4x.png` | Every chamber kind and state, per act, the lairs and the vault |
| `sheet_flames_4x.png` | Campfire, brazier and candle frames |
| `sheet_hero_map_figure_4x.png` | The 1x map figure: idle, run, fall |
| `sheet_legend_and_pips_6x.png` | Legend icons and reward pips |
| `sheet_lair_and_vault.png` | Lairs (2x) and the Final Hand vault (4x), all looks |
| `sheet_signs_and_cards_2x.png`, `sheet_card_vignettes_2x.png` | Signs, title cards and the card vignettes per act |
| `palette_census.txt` | Colours, off-palette, soft alpha and orphans per shipped PNG; colours per legend icon and pip |

## Critic fixes

| Fix (A = critic A, B = critic B) | Status | Where |
|---|---|---|
| Act 3 card vignettes in the Velvet ramp, Act 2 moved to teal (A1, B2) | Done | `ui_art.py`: per-act room, dressing (mould, drips, velvet swag and chandelier glint) |
| Per-act props follow their act's colour and shape rules (A2) | Done | `props.py`: heater shields (acts 1, 2) and gold-pointed diamond shield (act 3); round, tall and pointed arch heads; drips in Act 2; velvet cloth, diamond lock plates and finials in Act 3 |
| Hero on the map at 1x, nothing over him (A3, B5) | Done | New 32 x 36 map figure (`hero.py`, `char_newcomer-map_*`), drawn unscaled; lantern behind him; footprints skip his spot |
| Flames: brazier volume, campfire seam and core, candle frames, no hostile red on the Hearth (A4, B9) | Done | `fx.py` |
| Final Hand dice and disc (A7, B1) | Done | `props.final`: domed disc, three pip-five dice with drop shadows, studs, handle wheel |
| Boss vignette crop (A5, B3) | Done | The card uses a full-height lair drawn for the card |
| Ladders, ropes and footprints off the props (B4) | Done | `cutaway_layout.gd`: props own the middle of the floor; mouths and hatches go in the lanes beside them; footprints cross a room in the floor strip under the props |
| Act 3 contrast two rows ahead (B6) | Done | Far lantern band lifted (stronger in Act 3); the wave 1 shot was taken under the intro card's dim backdrop |
| Ghost look capped at Ash (A6) | Done | `pix.ghost_table` |
| Carved sign field (A8) | Done | Recessed field, grain streaks, Honey and Char bevel; Gold on the studs only |
| Legend: Merchant to 8 colours, Boss speckle, Fight hilts and shield, heal "+", round gold coin (A9, B11) | Done | `icons.py`; per-cell counts in the census |
| Intro card over the side card, alpha fade (A10, B7) | Done | Centred on the cutaway; swings in (140 ms, 1 px overshoot) and back up, no alpha on the card |
| Merchant vignette crates (A11) | Done | Slatted crates and a cask |
| Spent Fight floating blobs (B8) | Done | Wall pegs with shadows, two scars, debris on the floor |
| Stairs reading as fence posts (B10) | Done | Stairs are a solid sawtooth (W4 lip, W2 block, W1 riser and stringer, Ink underside); crawl tunnels (the T-posts in wave 1) are now a lit walkway with dark sparse posts |
| "Non-equal opposite anchors" warning from map_view.gd:205 | Done | The shade follows its anchors; the shader hears about resizes |

## Layout numbers

- Ordinary chambers are 96 px wide (Merchant 98), rows 98 px apart, centres
  128 px apart where the row allows. A prop slides off centre (at most 8 px)
  only when one lane must hold two mouths.
- Over 180 test maps every floor mouth keeps 9 px and every ceiling hatch 7 px
  from the prop cell, and every stand spot keeps 9 px from a floor mouth
  (`tests/unit/map/cutaway_lanes_test.gd`).
- Over a wider 1,200 map sample, 12 of 37,590 passages (0.03%, all crawl
  tunnels in rows of four) still clip the corner of a neighbouring chamber.

## Flames (frame by frame)

- Campfire 12 x 16 x 8: 87 to 106 px per frame, Spark core 19 to 26%, frame
  to frame change 15 to 35 px, loop seam 31 px.
- Brazier 8 x 12 x 6: 54 to 59 px per frame, change 5 to 17 px per step.
- Candle 3 x 4 x 6: six distinct frames.

## Two rows ahead in Act 3 (map_act3.png, row 5)

Prop against its back wall (WCAG contrast of the 90th percentile prop
luminance over the wall's median, sampled on the 3x shot): lit Event 5.9:1;
out-of-reach (Ash) Event 1.8:1, Fight 2.1:1, Elite 2.4:1. Before the final
Act 3 far band lift the same boxes gave Fight 1.7:1 and Elite 2.5:1.

## Tests and pad bot (final code)

- Map tests (`tests/unit/map` plus `cutaway_layout_test.gd` and
  `cutaway_cursor_test.gd`): 55 test cases, 0 failures.
- Full suite (`-a res://tests`): 126 suites, 1221 test cases, 0 errors,
  0 failures, 0 orphans.
- Pad bot, one run on the final code: 8 run map visits, results screen
  reached, fails=0. One earlier run on the same code logged one fail in the
  combat room ("disconnecting the pad in play did not pause"); the same line
  shows in another lane's pad bot log from the same afternoon, and the next run
  was clean.

## Debug flags used for these shots

`--route=run_map --demo_act=N`, `--demo_walk=N`, `--demo=top` or
`--demo=bottom`, `--demo_card=<type>`, `--demo_final=1` (three hands won),
`--demo_lair=1` (step into the lair), `--demo_go=<s>`. All are debug-build only.
