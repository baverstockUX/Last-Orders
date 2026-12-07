# Boss-arena props: metrics (round 5)

Observations from `assets/art/_wip/arena_props/evidence.py` (and `tools/asset-pipeline/strip_check.py`, appended per sprite). Colours are counted per strip; the palette is the master 32 plus the one accent ramp named. Change is the share of the cell's pixels that differ from the previous frame.

| Sprite | Ramp | Cell | Anchor | Anim | Frames | ms | Loop | Colours | Off-palette | Alpha binary | Figure bbox (frame 0) | Change per frame (%) |
|:-|:-|:-|:-|:-|-:|:-|:-|-:|-:|:-|:-|:-|
| arena_cask | M | 32x56 | [16, 0] | idle | 4 | 160 | True | 14 | 0 | True | 24x56 at 4,0 | 18, 18, 17 |
| arena_cask | M | 32x56 | [16, 0] | creak | 4 | 150 | False | 14 | 0 | True | 25x56 at 5,0 | 42, 42, 39 |
| arena_cask | M | 32x56 | [16, 0] | spent | 1 | 200 | False | 6 | 0 | True | 10x23 at 11,0 | n/a |
| arena_cask | M | 32x56 | [16, 0] | rearm_wait | 4 | 4000 | False | 6 | 0 | True | 10x23 at 11,0 | 6, 7, 10 |
| arena_cask | M | 32x56 | [16, 0] | rearm | 6 | 150 | False | 14 | 0 | True | 24x49 at 4,0 | 19, 28, 31, 30, 26 |
| arena_cask_fall | M | 80x56 | [40, 55] | fall | 2 | 80 | True | 13 | 0 | True | 30x48 at 25,2 | 14 |
| arena_cask_fall | M | 80x56 | [40, 55] | burst | 6 | 60 | False | 15 | 0 | True | 45x25 at 16,31 | 21, 21, 22, 8, 2 |
| arena_cask_fall | M | 80x56 | [40, 55] | shadow | 4 | 150 | False | 5 | 0 | True | 34x7 at 23,49 | 5, 6, 7 |
| arena_shelf | M | 160x64 | [0, 14] | idle | 1 | 200 | True | 20 | 0 | True | 160x34 at 0,0 | n/a |
| arena_shelf | M | 160x64 | [0, 14] | creak | 6 | 250 | False | 20 | 0 | True | 160x34 at 0,0 | 9, 10, 8, 9, 9 |
| arena_shelf | M | 160x64 | [0, 14] | break | 9 | 80 | False | 20 | 0 | True | 160x34 at 0,0 | 18, 21, 26, 29, 31, 27, 17, 0 |
| arena_bell | T | 84x70 | [42, 0] | idle | 8 | 160 | True | 16 | 0 | True | 38x57 at 23,0 | 4, 4, 4, 4, 4, 4, 4 |
| arena_bell | T | 84x70 | [42, 0] | toll | 6 | 60 | False | 17 | 0 | True | 37x57 at 30,0 | 25, 21, 26, 31, 26 |
| arena_bell | T | 84x70 | [42, 0] | recharge | 4 | 4000 | False | 17 | 0 | True | 38x57 at 23,0 | 9, 11, 12 |
| arena_pulpit | T | 144x96 | [72, 95] | idle | 4 | 160 | True | 20 | 0 | True | 73x85 at 25,11 | 1, 1, 1 |
| arena_pulpit | T | 144x96 | [72, 95] | topple | 9 | 80 | False | 20 | 0 | True | 73x85 at 25,11 | 9, 19, 19, 24, 27, 26, 25, 11 |
| arena_die | V | 56x48 | [28, 47] | idle | 1 | 200 | True | 16 | 0 | True | 37x33 at 9,15 | n/a |
| arena_die | V | 56x48 | [28, 47] | hit | 3 | 60 | False | 16 | 0 | True | 39x36 at 10,12 | 36, 13 |
| arena_die | V | 56x48 | [28, 47] | cracked1 | 1 | 200 | True | 16 | 0 | True | 37x33 at 9,15 | n/a |
| arena_die | V | 56x48 | [28, 47] | hit2 | 3 | 60 | False | 16 | 0 | True | 39x36 at 10,12 | 36, 14 |
| arena_die | V | 56x48 | [28, 47] | cracked2 | 1 | 200 | True | 16 | 0 | True | 37x33 at 9,15 | n/a |
| arena_die | V | 56x48 | [28, 47] | break | 6 | 70 | False | 16 | 0 | True | 37x33 at 9,15 | 35, 49, 40, 47, 38 |
| arena_die | V | 56x48 | [28, 47] | form | 6 | 80 | False | 16 | 0 | True | 56x15 at 0,33 | 44, 46, 40, 14, 6 |
| arena_chips | V | 64x56 | [32, 55] | fall | 2 | 80 | True | 16 | 0 | True | 22x54 at 21,0 | 19 |
| arena_chips | V | 64x56 | [32, 55] | burst | 6 | 60 | False | 16 | 0 | True | 42x33 at 11,23 | 20, 22, 15, 14, 8 |

## Critic method: orphans, Ink edge, 3:1 share

Measured with `qa.py`, the round 1 critics' method (critic-r1-B.md, Method and calibration): orphans are interior opaque pixels with no same-colour 4-neighbour, per 100 opaque pixels, over all frames of the anim; Ink edge is the share of outer edge pixels that are Ink N1; 3:1 is the share of opaque pixels whose colour reaches 3:1 against the median luminance of the act's `mid.png`. Bottom rows are per frame. Calibration from critic B: tavern props 0.0 to 0.9 orphans per 100 px, Act 1 tiles 0.6. Platform pixels (the shelf plank) carry no Ink by rule, and the hazard frames end in an F3 rim outside the Ink line, so their Ink edge share is low by design.

| Sprite | Anim | Orphans /100 px | Orphans | Ink edge | 3:1 share | Colours | Bottom row per frame | Round 1 frame 0 (orphans /100, 3:1) | Round 4 (critic B: worst orphans /100, 3:1) |
|:-|:-|-:|-:|-:|-:|-:|:-|:-|:-|
| arena_cask | idle | 0.0 | 1 | 94% | 47% | 14 | 55, 55, 55, 55 | 5.3, 29% | 0.06, 47 to 48% |
| arena_cask | creak | 0.1 | 2 | 81% | 48% | 14 | 55, 55, 55, 55 | 5.3, 29% | 0.06, 47 to 48% |
| arena_cask | spent | 0.0 | 0 | 86% | 40% | 6 | 22 | 5.3, 29% | 0.06, 47 to 48% |
| arena_cask | rearm_wait | 0.0 | 0 | 89% | 51% | 6 | 22, 28, 31, 34 | 5.3, 29% | 0.06, 47 to 48% |
| arena_cask | rearm | 0.0 | 0 | 93% | 47% | 14 | 48, 49, 51, 54, 55, 55 | 5.3, 29% | 0.06, 47 to 48% |
| arena_cask_fall | fall | 0.0 | 0 | 0% | 45% | 13 | 49, 51 | 6.5, 28% | 0.09, 36 to 45% |
| arena_cask_fall | burst | 0.2 | 8 | 65% | 34% | 15 | 55, 55, 55, 55, 55, 55 | 6.5, 28% | 0.09, 36 to 45% |
| arena_cask_fall | shadow | 0.0 | 0 | 78% | 36% | 5 | 55, 55, 55, 55 | 6.5, 28% | 0.09, 36 to 45% |
| arena_shelf | idle | 0.0 | 0 | 59% | 35% | 20 | 33 | 3.5, 12% | 0.0, 35 to 36% |
| arena_shelf | creak | 0.0 | 0 | 57% | 35% | 20 | 33, 33, 36, 41, 46, 51 | 3.5, 12% | 0.0, 35 to 36% |
| arena_shelf | break | 0.0 | 0 | 69% | 27% | 20 | 33, 38, 41, 53, 59, 53, 58, 61, 61 | 3.5, 12% | 0.0, 35 to 36% |
| arena_bell | idle | 0.0 | 0 | 94% | 46% | 16 | 56, 56, 56, 56, 56, 56, 56, 56 | 1.4, 30% | 0.09, 34 to 57% |
| arena_bell | toll | 0.1 | 7 | 60% | 57% | 17 | 56, 55, 55, 56, 63, 64 | 1.4, 30% | 0.09, 34 to 57% |
| arena_bell | recharge | 0.0 | 2 | 56% | 37% | 17 | 56, 64, 60, 57 | 1.4, 30% | 0.09, 34 to 57% |
| arena_pulpit | idle | 0.1 | 21 | 80% | 37% | 20 | 95, 95, 95, 95 | 1.6, 23% | 0.01, 26 to 30% |
| arena_pulpit | topple | 0.0 | 9 | 82% | 38% | 20 | 95, 95, 95, 95, 95, 95, 95, 95, 95 | 1.6, 23% | 0.01, 26 to 30% |
| arena_die | idle | 0.3 | 3 | 100% | 55% | 16 | 47 | 2.2, 71% | 0.27, 49 to 58% |
| arena_die | hit | 0.2 | 6 | 95% | 58% | 16 | 47, 47, 47 | 2.2, 71% | 0.27, 49 to 58% |
| arena_die | cracked1 | 0.3 | 3 | 100% | 52% | 16 | 47 | 2.2, 71% | 0.27, 49 to 58% |
| arena_die | hit2 | 0.2 | 6 | 95% | 55% | 16 | 47, 47, 47 | 2.2, 71% | 0.27, 49 to 58% |
| arena_die | cracked2 | 0.3 | 3 | 100% | 49% | 16 | 47 | 2.2, 71% | 0.27, 49 to 58% |
| arena_die | break | 0.0 | 2 | 73% | 51% | 16 | 47, 47, 47, 47, 47, 47 | 2.2, 71% | 0.27, 49 to 58% |
| arena_die | form | 0.1 | 6 | 81% | 55% | 16 | 47, 47, 47, 47, 47, 47 | 2.2, 71% | 0.27, 49 to 58% |
| arena_chips | fall | 0.0 | 0 | 0% | 54% | 16 | 53, 53 | 2.2, 55% | 0.0, 56 to 57% |
| arena_chips | burst | 0.0 | 0 | 42% | 55% | 16 | 55, 55, 55, 55, 55, 55 | 2.2, 55% | 0.0, 56 to 57% |

Shelf walking plank alone (idle, rows 14 to 19, x 0 to 159): 55% of its pixels reach 3:1 against the Act 1 mid layer; Ink on the plank: 0 px.

Notes: every frame passes through `lib.despeckle` as a last step (an orphan takes its most common 4-neighbour's colour; the F3 hazard rim, C6 glass glints, F5 glints and F6 sparkles are protected where a prop needs them; the shelf now protects nothing). The pulpit's lower 3:1 share is deliberate: it stays under the boss. The cask_fall shadow is a ground telegraph (art bible 4.3): an ellipse 20 x 5 growing to 38 x 8, a 2 px F3 rim inside an Ink line with an F4 inner row on the upper arc, an N5 fill with an N6 centre, and a 4 px F3 tick with a 2 px F4 core at each end; per frame 3:1 share 31%, 32%, 36%, 40%.

Recharge (arena_bell) change per frame, as a share of the 84 x 70 cell: 9%, 11%, 12%.

Round 5 changes (critic-r4-A.md and critic-r4-B.md, lead decisions): arena_chips fall is now two frames (80 ms each, the second stretched 4 px), was one frame of 100 ms. arena_shelf break keeps 9 frames and its timings but is drawn in place for the game's tween to the floor; its last two frames are the wreck pile, lowest row 61 (anchor y + 47 on the floor). arena_pulpit keeps cell 144 x 96 and anchor [72, 95] with a new tall-drum form and stair. No cell, anchor or frame-count change for arena_bell or arena_cask_fall. arena_cask and arena_die are frozen and byte-identical to round 4.

Per-frame figure bounding boxes, break and topple (x0, y0, x1, y1, exclusive):

- arena_shelf break: (0, 0, 160, 34); (0, 0, 160, 39); (0, 2, 160, 42); (0, 9, 160, 54); (0, 14, 160, 60); (6, 29, 154, 54); (11, 35, 147, 59); (13, 37, 147, 62); (13, 37, 147, 62)
- arena_pulpit topple: (25, 11, 98, 96); (25, 12, 99, 96); (25, 8, 105, 96); (25, 8, 113, 96); (25, 12, 127, 96); (25, 20, 142, 96); (25, 28, 141, 96); (25, 55, 140, 96); (25, 55, 138, 96)
- arena_cask_fall burst: (16, 31, 61, 56); (14, 29, 69, 56); (9, 18, 73, 56); (2, 33, 77, 56); (2, 42, 77, 56); (2, 50, 78, 56)
- arena_chips burst: (11, 23, 53, 56); (17, 27, 47, 56); (10, 32, 48, 56); (4, 30, 54, 56); (1, 32, 63, 56); (2, 40, 61, 56)

## strip_check.py output

```
folder assets/art/sprites/arena_cask  cell 32x56  anchor [16, 0]  ramp M

idle: prop_arena-cask_idle_strip04.png  128x56 (cell x frames matches)  frames 4  fps 6.25  loop True  frame_ms [160, 160, 160, 160]
  off-palette 0  semi-alpha 0  colours 14
  frame 0: height 56  bottom row 55  x 4..27  single-pixel clusters 0
  frame 1: height 56  bottom row 55  x 3..27  single-pixel clusters 1
  frame 2: height 56  bottom row 55  x 4..27  single-pixel clusters 0
  frame 3: height 56  bottom row 55  x 4..28  single-pixel clusters 0
  top row range 0..0  bottom row range 55..55

creak: prop_arena-cask_creak_strip04.png  128x56 (cell x frames matches)  frames 4  fps 6.67  loop False  frame_ms [150, 150, 150, 150]
  off-palette 0  semi-alpha 0  colours 14
  frame 0: height 56  bottom row 55  x 5..29  single-pixel clusters 0
  frame 1: height 56  bottom row 55  x 2..26  single-pixel clusters 1
  frame 2: height 56  bottom row 55  x 5..29  single-pixel clusters 1
  frame 3: height 56  bottom row 55  x 2..26  single-pixel clusters 0
  top row range 0..0  bottom row range 55..55

spent: prop_arena-cask_spent_strip01.png  32x56 (cell x frames matches)  frames 1  fps 5.0  loop False  frame_ms [200]
  off-palette 0  semi-alpha 0  colours 6
  frame 0: height 23  bottom row 22  x 11..20  single-pixel clusters 0
  top row range 0..0  bottom row range 22..22

rearm_wait: prop_arena-cask_rearm_wait_strip04.png  128x56 (cell x frames matches)  frames 4  fps 0.25  loop False  frame_ms [4000, 4000, 4000, 4000]
  off-palette 0  semi-alpha 0  colours 6
  frame 0: height 23  bottom row 22  x 11..20  single-pixel clusters 0
  frame 1: height 29  bottom row 28  x 10..20  single-pixel clusters 0
  frame 2: height 32  bottom row 31  x 9..20  single-pixel clusters 0
  frame 3: height 35  bottom row 34  x 7..22  single-pixel clusters 0
  top row range 0..0  bottom row range 22..34

rearm: prop_arena-cask_rearm_strip06.png  192x56 (cell x frames matches)  frames 6  fps 6.67  loop False  frame_ms [150, 150, 150, 150, 150, 150]
  off-palette 0  semi-alpha 0  colours 14
  frame 0: height 49  bottom row 48  x 4..27  single-pixel clusters 0
  frame 1: height 50  bottom row 49  x 4..27  single-pixel clusters 0
  frame 2: height 52  bottom row 51  x 4..27  single-pixel clusters 0
  frame 3: height 55  bottom row 54  x 4..27  single-pixel clusters 0
  frame 4: height 56  bottom row 55  x 4..27  single-pixel clusters 0
  frame 5: height 56  bottom row 55  x 4..27  single-pixel clusters 0
  top row range 0..0  bottom row range 48..55
```

```
folder assets/art/sprites/arena_cask_fall  cell 80x56  anchor [40, 55]  ramp M

fall: prop_arena-cask-fall_fall_strip02.png  160x56 (cell x frames matches)  frames 2  fps 12.5  loop True  frame_ms [80, 80]
  off-palette 0  semi-alpha 0  colours 13
  frame 0: height 48  bottom row 49  x 25..54  single-pixel clusters 0
  frame 1: height 52  bottom row 51  x 25..54  single-pixel clusters 0
  top row range 0..2  bottom row range 49..51

burst: prop_arena-cask-fall_burst_strip06.png  480x56 (cell x frames matches)  frames 6  fps 12.0  loop False  frame_ms [60, 70, 70, 70, 90, 140]
  off-palette 0  semi-alpha 0  colours 15
  frame 0: height 25  bottom row 55  x 16..60  single-pixel clusters 0
  frame 1: height 27  bottom row 55  x 14..68  single-pixel clusters 0
  frame 2: height 38  bottom row 55  x 9..72  single-pixel clusters 0
  frame 3: height 23  bottom row 55  x 2..76  single-pixel clusters 0
  frame 4: height 14  bottom row 55  x 2..76  single-pixel clusters 0
  frame 5: height 6  bottom row 55  x 2..77  single-pixel clusters 0
  top row range 18..50  bottom row range 55..55

shadow: prop_arena-cask-fall_shadow_strip04.png  320x56 (cell x frames matches)  frames 4  fps 6.67  loop False  frame_ms [150, 150, 150, 150]
  off-palette 0  semi-alpha 0  colours 5
  frame 0: height 7  bottom row 55  x 23..56  single-pixel clusters 0
  frame 1: height 8  bottom row 55  x 20..59  single-pixel clusters 0
  frame 2: height 9  bottom row 55  x 17..62  single-pixel clusters 0
  frame 3: height 10  bottom row 55  x 14..65  single-pixel clusters 0
  top row range 46..49  bottom row range 55..55
```

```
folder assets/art/sprites/arena_shelf  cell 160x64  anchor [0, 14]  ramp M

idle: prop_arena-shelf_idle_strip01.png  160x64 (cell x frames matches)  frames 1  fps 5.0  loop True  frame_ms [200]
  off-palette 0  semi-alpha 0  colours 20
  frame 0: height 34  bottom row 33  x 0..159  single-pixel clusters 0
  top row range 0..0  bottom row range 33..33

creak: prop_arena-shelf_creak_strip06.png  960x64 (cell x frames matches)  frames 6  fps 4.0  loop False  frame_ms [250, 250, 250, 250, 250, 250]
  off-palette 0  semi-alpha 0  colours 20
  frame 0: height 34  bottom row 33  x 0..159  single-pixel clusters 0
  frame 1: height 34  bottom row 33  x 0..159  single-pixel clusters 0
  frame 2: height 37  bottom row 36  x 0..159  single-pixel clusters 0
  frame 3: height 42  bottom row 41  x 0..159  single-pixel clusters 0
  frame 4: height 47  bottom row 46  x 0..159  single-pixel clusters 0
  frame 5: height 52  bottom row 51  x 0..159  single-pixel clusters 0
  top row range 0..0  bottom row range 33..51

break: prop_arena-shelf_break_strip09.png  1440x64 (cell x frames matches)  frames 9  fps 11.69  loop False  frame_ms [80, 80, 80, 70, 70, 70, 80, 100, 140]
  off-palette 0  semi-alpha 0  colours 20
  frame 0: height 34  bottom row 33  x 0..159  single-pixel clusters 0
  frame 1: height 39  bottom row 38  x 0..159  single-pixel clusters 0
  frame 2: height 40  bottom row 41  x 0..159  single-pixel clusters 1
  frame 3: height 45  bottom row 53  x 0..159  single-pixel clusters 1
  frame 4: height 46  bottom row 59  x 0..159  single-pixel clusters 2
  frame 5: height 25  bottom row 53  x 6..153  single-pixel clusters 0
  frame 6: height 24  bottom row 58  x 11..146  single-pixel clusters 0
  frame 7: height 25  bottom row 61  x 13..146  single-pixel clusters 0
  frame 8: height 25  bottom row 61  x 13..146  single-pixel clusters 0
  top row range 0..37  bottom row range 33..61
```

```
folder assets/art/sprites/arena_bell  cell 84x70  anchor [42, 0]  ramp T

idle: prop_arena-bell_idle_strip08.png  672x70 (cell x frames matches)  frames 8  fps 6.25  loop True  frame_ms [160, 160, 160, 160, 160, 160, 160, 160]
  off-palette 0  semi-alpha 0  colours 16
  frame 0: height 57  bottom row 56  x 23..60  single-pixel clusters 0
  frame 1: height 57  bottom row 56  x 23..59  single-pixel clusters 0
  frame 2: height 57  bottom row 56  x 22..58  single-pixel clusters 0
  frame 3: height 57  bottom row 56  x 23..59  single-pixel clusters 0
  frame 4: height 57  bottom row 56  x 23..60  single-pixel clusters 0
  frame 5: height 57  bottom row 56  x 24..60  single-pixel clusters 0
  frame 6: height 57  bottom row 56  x 25..61  single-pixel clusters 0
  frame 7: height 57  bottom row 56  x 24..60  single-pixel clusters 0
  top row range 0..0  bottom row range 56..56

toll: prop_arena-bell_toll_strip06.png  504x70 (cell x frames matches)  frames 6  fps 16.67  loop False  frame_ms [60, 60, 60, 60, 60, 60]
  off-palette 0  semi-alpha 0  colours 17
  frame 0: height 57  bottom row 56  x 30..66  single-pixel clusters 0
  frame 1: height 56  bottom row 55  x 15..51  single-pixel clusters 0
  frame 2: height 56  bottom row 55  x 10..49  single-pixel clusters 0
  frame 3: height 57  bottom row 56  x 13..62  single-pixel clusters 1
  frame 4: height 64  bottom row 63  x 12..77  single-pixel clusters 0
  frame 5: height 65  bottom row 64  x 8..75  single-pixel clusters 0
  top row range 0..0  bottom row range 55..64

recharge: prop_arena-bell_recharge_strip04.png  336x70 (cell x frames matches)  frames 4  fps 0.25  loop False  frame_ms [4000, 4000, 4000, 4000]
  off-palette 0  semi-alpha 0  colours 17
  frame 0: height 57  bottom row 56  x 23..60  single-pixel clusters 0
  frame 1: height 65  bottom row 64  x 8..75  single-pixel clusters 0
  frame 2: height 61  bottom row 60  x 12..71  single-pixel clusters 1
  frame 3: height 58  bottom row 57  x 16..67  single-pixel clusters 0
  top row range 0..0  bottom row range 56..64
```

```
folder assets/art/sprites/arena_pulpit  cell 144x96  anchor [72, 95]  ramp T

idle: prop_arena-pulpit_idle_strip04.png  576x96 (cell x frames matches)  frames 4  fps 6.25  loop True  frame_ms [160, 160, 160, 160]
  off-palette 0  semi-alpha 0  colours 20
  frame 0: height 85  bottom row 95  x 25..97  single-pixel clusters 4
  frame 1: height 85  bottom row 95  x 25..99  single-pixel clusters 8
  frame 2: height 85  bottom row 95  x 25..97  single-pixel clusters 4
  frame 3: height 85  bottom row 95  x 25..97  single-pixel clusters 7
  top row range 11..11  bottom row range 95..95

topple: prop_arena-pulpit_topple_strip09.png  1296x96 (cell x frames matches)  frames 9  fps 12.0  loop False  frame_ms [80, 80, 80, 80, 80, 60, 80, 90, 120]
  off-palette 0  semi-alpha 0  colours 20
  frame 0: height 85  bottom row 95  x 25..97  single-pixel clusters 0
  frame 1: height 84  bottom row 95  x 25..98  single-pixel clusters 0
  frame 2: height 88  bottom row 95  x 25..104  single-pixel clusters 0
  frame 3: height 88  bottom row 95  x 25..112  single-pixel clusters 0
  frame 4: height 84  bottom row 95  x 25..126  single-pixel clusters 0
  frame 5: height 76  bottom row 95  x 25..141  single-pixel clusters 0
  frame 6: height 68  bottom row 95  x 25..140  single-pixel clusters 1
  frame 7: height 41  bottom row 95  x 25..139  single-pixel clusters 10
  frame 8: height 41  bottom row 95  x 25..137  single-pixel clusters 4
  top row range 8..55  bottom row range 95..95
```

```
folder assets/art/sprites/arena_die  cell 56x48  anchor [28, 47]  ramp V

idle: prop_arena-die_idle_strip01.png  56x48 (cell x frames matches)  frames 1  fps 5.0  loop True  frame_ms [200]
  off-palette 0  semi-alpha 0  colours 16
  frame 0: height 33  bottom row 47  x 9..45  single-pixel clusters 2
  top row range 15..15  bottom row range 47..47

hit: prop_arena-die_hit_strip03.png  168x48 (cell x frames matches)  frames 3  fps 16.67  loop False  frame_ms [60, 60, 60]
  off-palette 0  semi-alpha 0  colours 16
  frame 0: height 36  bottom row 47  x 10..48  single-pixel clusters 0
  frame 1: height 41  bottom row 47  x 8..51  single-pixel clusters 2
  frame 2: height 44  bottom row 47  x 9..53  single-pixel clusters 2
  top row range 4..12  bottom row range 47..47

cracked1: prop_arena-die_cracked1_strip01.png  56x48 (cell x frames matches)  frames 1  fps 5.0  loop True  frame_ms [200]
  off-palette 0  semi-alpha 0  colours 16
  frame 0: height 33  bottom row 47  x 9..45  single-pixel clusters 2
  top row range 15..15  bottom row range 47..47

hit2: prop_arena-die_hit2_strip03.png  168x48 (cell x frames matches)  frames 3  fps 16.67  loop False  frame_ms [60, 60, 60]
  off-palette 0  semi-alpha 0  colours 16
  frame 0: height 36  bottom row 47  x 10..48  single-pixel clusters 0
  frame 1: height 41  bottom row 47  x 8..51  single-pixel clusters 2
  frame 2: height 44  bottom row 47  x 9..53  single-pixel clusters 2
  top row range 4..12  bottom row range 47..47

cracked2: prop_arena-die_cracked2_strip01.png  56x48 (cell x frames matches)  frames 1  fps 5.0  loop True  frame_ms [200]
  off-palette 0  semi-alpha 0  colours 16
  frame 0: height 33  bottom row 47  x 9..45  single-pixel clusters 2
  top row range 15..15  bottom row range 47..47

break: prop_arena-die_break_strip06.png  336x48 (cell x frames matches)  frames 6  fps 14.29  loop False  frame_ms [70, 70, 70, 70, 70, 70]
  off-palette 0  semi-alpha 0  colours 16
  frame 0: height 33  bottom row 47  x 9..45  single-pixel clusters 2
  frame 1: height 34  bottom row 47  x 8..47  single-pixel clusters 4
  frame 2: height 44  bottom row 47  x 1..54  single-pixel clusters 3
  frame 3: height 44  bottom row 47  x 0..55  single-pixel clusters 4
  frame 4: height 36  bottom row 47  x 0..55  single-pixel clusters 3
  frame 5: height 13  bottom row 47  x 0..55  single-pixel clusters 1
  top row range 4..35  bottom row range 47..47

form: prop_arena-die_form_strip06.png  336x48 (cell x frames matches)  frames 6  fps 12.5  loop False  frame_ms [80, 80, 80, 80, 80, 80]
  off-palette 0  semi-alpha 0  colours 16
  frame 0: height 15  bottom row 47  x 0..55  single-pixel clusters 1
  frame 1: height 45  bottom row 47  x 0..55  single-pixel clusters 3
  frame 2: height 36  bottom row 47  x 5..51  single-pixel clusters 4
  frame 3: height 33  bottom row 47  x 9..45  single-pixel clusters 2
  frame 4: height 36  bottom row 47  x 9..49  single-pixel clusters 2
  frame 5: height 35  bottom row 47  x 9..48  single-pixel clusters 2
  top row range 3..33  bottom row range 47..47
```

```
folder assets/art/sprites/arena_chips  cell 64x56  anchor [32, 55]  ramp V

fall: prop_arena-chips_fall_strip02.png  128x56 (cell x frames matches)  frames 2  fps 12.5  loop True  frame_ms [80, 80]
  off-palette 0  semi-alpha 0  colours 16
  frame 0: height 54  bottom row 53  x 21..42  single-pixel clusters 0
  frame 1: height 54  bottom row 53  x 22..41  single-pixel clusters 2
  top row range 0..0  bottom row range 53..53

burst: prop_arena-chips_burst_strip06.png  384x56 (cell x frames matches)  frames 6  fps 13.33  loop False  frame_ms [60, 60, 70, 70, 70, 120]
  off-palette 0  semi-alpha 0  colours 16
  frame 0: height 33  bottom row 55  x 11..52  single-pixel clusters 0
  frame 1: height 29  bottom row 55  x 17..46  single-pixel clusters 0
  frame 2: height 24  bottom row 55  x 10..47  single-pixel clusters 4
  frame 3: height 26  bottom row 55  x 4..53  single-pixel clusters 4
  frame 4: height 24  bottom row 55  x 1..62  single-pixel clusters 4
  frame 5: height 16  bottom row 55  x 2..60  single-pixel clusters 2
  top row range 23..40  bottom row range 55..55
```

