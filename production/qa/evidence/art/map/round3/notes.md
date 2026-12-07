# Run map, polish round 3: evidence notes

Map lane. Shots taken 2026-12-06 with Godot 4.7.2 (Compatibility, llvmpipe under xvfb) at 1920 × 1080 (3x the 640 × 360 base), `--route=run_map`, demo seed 20261205, 14 s shot delay (16 s for the Final Hand vault: on llvmpipe the boot takes long enough that an 8 s shot still catches the act title card). The `_1x` files are the 3x shots sampled back to game pixels (the centre pixel of each 3 × 3 block).

## Files

| File | What it shows |
| - | - |
| `map_act1_1x.png`, `map_act1_3x.png` | Act 1, row 3: the hero in a lit Event chamber (spent), the Treasure chosen, the bottom row clear of the key hint strip |
| `map_act2_1x.png`, `map_act2_3x.png` | Act 2 (`--demo_act=2`) |
| `map_act3_1x.png`, `map_act3_3x.png` | Act 3 (`--demo_act=3`): three ghost (out of reach) Events, ghost Treasure, Fights and an Elite |
| `act3_ghost_events_zoom_3x.png` | Zoom of the Act 3 ghost chambers: the Event keeps its glass case with the "?" in the glass |
| `map_act1_lair_row_1x.png`, `_3x` | Act 1 lair row (`--demo_walk=30 --demo_lair=1`): chained, padlocked door under the horned crest, banners, braziers |
| `map_act2_lair_row_1x.png`, `_3x` | The same in Act 2 |
| `map_act3_final_hand_vault_1x.png`, `_3x` | Act 3 lair and the Final Hand vault below it (`--demo_final=1`) |
| `map_act1_tale_quill_1x.png`, `_3x`, `act1_tale_quill_zoom_8x.png` | Tale-pinned Event (`--demo_tale=rat_court`) with Tobin's quill at the top right of the vignette |
| `map_act3_landing_hint_band_1x.png`, `_3x` | Act 3 landing view (`--demo_walk=0`): row 2 floors end at y 337, the hint keycaps start at y 344 |
| `act3_landing_ship_ladders_zoom_4x.png` | The two steep passages off the Act 3 landing, now ship's ladders that run from the landing floor to the hatch |
| `hero_zoom_before_after_8x.png` | Act 1, crop x 320 to 400, y 55 to 105: before (start of round 3) and after |
| `hero_frames_1x.png`, `hero_frames_4x.png` | Map figure frames: idle 4, run 8, fall 2, each with the lantern as the code draws it from `MapArt.HERO_HANDS` and `lantern_rects`, on a lit Act 1 wall tone |
| `legend_act1_act3_3x.png` | Side panel legend, Act 1 and Act 3 (adds Final Hand) |
| `icon_map-chambers_160x16_6x.png` | Legend icons; the Boss icon is the 14 px horned skull over a portcullis |
| `icon_map-rewards_96x12_6x.png` | Reward pips: rest heart (symmetric), relic on a cord, d20 check face |
| `prop_map-marks_96x12_6x.png` | Map marks sheet, now with the quill (9 × 10) |
| `card_vignettes_acts1-3_2x.png` | Side card vignettes, Acts 1 to 3, each with its light source |
| `chambers_lit_spent_ghost_acts1-3_3x.png` | Chamber prop sheets: lit, spent and ghost rows per act |
| `before_map_act1_1x.png` and Acts 2, 3 | The map at the start of round 3, for comparison |

## Measurements

Ink outline (#0E0A12) against the wall beside the hero: the median luminance of the non-Ink pixels in strips 1 to 10 px left and right of the hero box (WCAG contrast ratio), on the `_1x` shots:

| Act | Hero box (1x) | Median | 25th percentile |
| - | - | - | - |
| 1 | x 342 to 363, y 69 to 97 | 4.27:1 | 4.11:1 |
| 2 | x 337 to 356, y 64 to 92 | 4.30:1 | 4.23:1 |
| 3 | x 210 to 230, y 70 to 97 | 3.93:1 | 3.93:1 |

At the previous `map.lantern_lift` of 0.45 the Act 3 median was 2.97:1; the lift is now 0.5.

Hero frames (`char_newcomer-map_*`): open edges (an opaque pixel on the silhouette edge that is not Ink) 0 in every strip. Single pixels (a non-Ink pixel whose colour matches none of its four neighbours): idle 3.0%, run 3.8%, fall 2.9% of opaque pixels.

Census on every regenerated sheet (icons, reward pips, marks, chamber props, vignettes): off-palette 0, soft alpha 0, gilded trio (Gold, Spark and Candle together) none, orphan pixels 0.

Act 3 side card light: in `test_act3_card_light_stays_at_v3`, the V4 to V6 steps of the Velvet ramp cover under 3% of each card.

Hint band: over 20 seeds per act, under 2% of camera positions leave a chamber floor in the bottom 20 px (`test_camera_keeps_chamber_floors_out_of_the_hint_band`); without the clearance pass the same check failed on 54% of scrolls.

## Open

- In narrow chambers (Act 2 row 3 Elite, Act 3 row 3 Event in these shots) the hero stands in front of the ladder that comes down from the ceiling: the stand spot cannot clear both the ladder and the prop. His Ink outline holds against the rails.
- The spent Event's die sits just under the lantern when the hero stands at the case (Act 1 shot).
