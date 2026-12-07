# Tavern cast lane B: automated checks (observations)

Built by `assets/art/_wip/tavern_cast/lane_b/build_all.py`; this file by `census.py` in the same
folder. Commands: `tools/asset-pipeline/pixelize.py check` per strip and `strip_check.py` per
folder, with the ramps noted; a colour census by palette ID; single-pixel same-colour clusters
per frame (Ink excluded). Observations only.

## brenna

```
patron_brenna_idle_strip08.png (ramp H): pixels 10244 off-palette 0 (0.00%) semi-alpha 0
patron_brenna_talk_strip04.png (ramp H): pixels 5122 off-palette 0 (0.00%) semi-alpha 0
patron_brenna_strike_strip06.png (ramp H): pixels 7660 off-palette 0 (0.00%) semi-alpha 0

folder assets/art/sprites/brenna  cell 96x80  anchor [48, 79]  ramp H

idle: patron_brenna_idle_strip08.png  768x80 (cell x frames matches)  frames 8  fps 6.25  loop True  frame_ms [160, 160, 160, 160, 160, 160, 160, 160]
  off-palette 0  semi-alpha 0  colours 17
  frame 0: height 54  bottom row 79  x 30..64  single-pixel clusters 0
  frame 1: height 54  bottom row 79  x 30..64  single-pixel clusters 0
  frame 2: height 55  bottom row 79  x 30..64  single-pixel clusters 0
  frame 3: height 55  bottom row 79  x 30..64  single-pixel clusters 0
  frame 4: height 55  bottom row 79  x 30..64  single-pixel clusters 0
  frame 5: height 55  bottom row 79  x 30..64  single-pixel clusters 0
  frame 6: height 54  bottom row 79  x 30..64  single-pixel clusters 0
  frame 7: height 54  bottom row 79  x 30..64  single-pixel clusters 0
  top row range 25..26  bottom row range 79..79

talk: patron_brenna_talk_strip04.png  384x80 (cell x frames matches)  frames 4  fps 8.33  loop True  frame_ms [120, 120, 120, 120]
  off-palette 0  semi-alpha 0  colours 17
  frame 0: height 55  bottom row 79  x 30..64  single-pixel clusters 0
  frame 1: height 54  bottom row 79  x 30..64  single-pixel clusters 0
  frame 2: height 56  bottom row 79  x 30..64  single-pixel clusters 0
  frame 3: height 55  bottom row 79  x 30..64  single-pixel clusters 0
  top row range 24..26  bottom row range 79..79

strike: patron_brenna_strike_strip06.png  576x80 (cell x frames matches)  frames 6  fps 8.57  loop False  frame_ms [110, 90, 90, 110, 140, 160]
  off-palette 0  semi-alpha 0  colours 17
  frame 0: height 53  bottom row 79  x 30..64  single-pixel clusters 0
  frame 1: height 54  bottom row 79  x 30..64  single-pixel clusters 0
  frame 2: height 55  bottom row 79  x 30..64  single-pixel clusters 0
  frame 3: height 55  bottom row 79  x 30..64  single-pixel clusters 0
  frame 4: height 54  bottom row 79  x 30..64  single-pixel clusters 0
  frame 5: height 54  bottom row 79  x 30..64  single-pixel clusters 0
  top row range 25..27  bottom row range 79..79

```

- `patron_brenna_idle_strip08.png`: alpha values [0, 255]
- `patron_brenna_talk_strip04.png`: alpha values [0, 255]
- `patron_brenna_strike_strip06.png`: alpha values [0, 255]
- Colours (17): H1 968, H2 211, H3 432, H4 288, H5 858, N1 3681, N2 144, N3 766, N4 635, N5 414, N6 636, N7 334, W1 5584, W2 3464, W3 2591, W4 1649, W5 371
- Accent ramps used: H
- Single-pixel clusters per frame: idle 0, 0, 0, 0, 0, 0, 0, 0; talk 0, 0, 0, 0; strike 0, 0, 0, 0, 0, 0

## ysolde

```
patron_ysolde_idle_strip08.png (ramp H): pixels 9772 off-palette 336 (3.44%) semi-alpha 0
patron_ysolde_talk_strip04.png (ramp H): pixels 4910 off-palette 172 (3.50%) semi-alpha 0
patron_ysolde_throw_strip08.png (ramp H): pixels 9800 off-palette 337 (3.44%) semi-alpha 0

folder assets/art/sprites/ysolde  cell 96x80  anchor [48, 79]  ramp H

idle: patron_ysolde_idle_strip08.png  768x80 (cell x frames matches)  frames 8  fps 5.88  loop True  frame_ms [170, 170, 170, 170, 170, 170, 170, 170]
  off-palette 336  semi-alpha 0  colours 18
  frame 0: height 55  bottom row 79  x 35..63  single-pixel clusters 0
  frame 1: height 55  bottom row 79  x 35..63  single-pixel clusters 0
  frame 2: height 56  bottom row 79  x 35..63  single-pixel clusters 0
  frame 3: height 56  bottom row 79  x 35..63  single-pixel clusters 0
  frame 4: height 56  bottom row 79  x 35..63  single-pixel clusters 0
  frame 5: height 56  bottom row 79  x 35..63  single-pixel clusters 0
  frame 6: height 55  bottom row 79  x 35..63  single-pixel clusters 0
  frame 7: height 55  bottom row 79  x 35..63  single-pixel clusters 0
  top row range 24..25  bottom row range 79..79

talk: patron_ysolde_talk_strip04.png  384x80 (cell x frames matches)  frames 4  fps 8.33  loop True  frame_ms [120, 120, 120, 120]
  off-palette 172  semi-alpha 0  colours 18
  frame 0: height 56  bottom row 79  x 35..63  single-pixel clusters 0
  frame 1: height 55  bottom row 79  x 35..63  single-pixel clusters 0
  frame 2: height 57  bottom row 79  x 35..63  single-pixel clusters 0
  frame 3: height 56  bottom row 79  x 35..63  single-pixel clusters 0
  top row range 23..25  bottom row range 79..79

throw: patron_ysolde_throw_strip08.png  768x80 (cell x frames matches)  frames 8  fps 9.41  loop False  frame_ms [90, 80, 90, 120, 90, 80, 120, 180]
  off-palette 337  semi-alpha 0  colours 18
  frame 0: height 55  bottom row 79  x 35..63  single-pixel clusters 0
  frame 1: height 55  bottom row 79  x 35..63  single-pixel clusters 0
  frame 2: height 56  bottom row 79  x 35..64  single-pixel clusters 0
  frame 3: height 56  bottom row 79  x 35..65  single-pixel clusters 0
  frame 4: height 56  bottom row 79  x 35..64  single-pixel clusters 0
  frame 5: height 55  bottom row 79  x 35..63  single-pixel clusters 0
  frame 6: height 55  bottom row 79  x 35..63  single-pixel clusters 0
  frame 7: height 55  bottom row 79  x 35..63  single-pixel clusters 0
  top row range 24..25  bottom row range 79..79

patron_ysolde_idle_strip08.png (ramp V): pixels 9772 off-palette 436 (4.46%) semi-alpha 0
patron_ysolde_talk_strip04.png (ramp V): pixels 4910 off-palette 219 (4.46%) semi-alpha 0
patron_ysolde_throw_strip08.png (ramp V): pixels 9800 off-palette 434 (4.43%) semi-alpha 0

folder assets/art/sprites/ysolde  cell 96x80  anchor [48, 79]  ramp V

idle: patron_ysolde_idle_strip08.png  768x80 (cell x frames matches)  frames 8  fps 5.88  loop True  frame_ms [170, 170, 170, 170, 170, 170, 170, 170]
  off-palette 436  semi-alpha 0  colours 18
  frame 0: height 55  bottom row 79  x 35..63  single-pixel clusters 0
  frame 1: height 55  bottom row 79  x 35..63  single-pixel clusters 0
  frame 2: height 56  bottom row 79  x 35..63  single-pixel clusters 0
  frame 3: height 56  bottom row 79  x 35..63  single-pixel clusters 0
  frame 4: height 56  bottom row 79  x 35..63  single-pixel clusters 0
  frame 5: height 56  bottom row 79  x 35..63  single-pixel clusters 0
  frame 6: height 55  bottom row 79  x 35..63  single-pixel clusters 0
  frame 7: height 55  bottom row 79  x 35..63  single-pixel clusters 0
  top row range 24..25  bottom row range 79..79

talk: patron_ysolde_talk_strip04.png  384x80 (cell x frames matches)  frames 4  fps 8.33  loop True  frame_ms [120, 120, 120, 120]
  off-palette 219  semi-alpha 0  colours 18
  frame 0: height 56  bottom row 79  x 35..63  single-pixel clusters 0
  frame 1: height 55  bottom row 79  x 35..63  single-pixel clusters 0
  frame 2: height 57  bottom row 79  x 35..63  single-pixel clusters 0
  frame 3: height 56  bottom row 79  x 35..63  single-pixel clusters 0
  top row range 23..25  bottom row range 79..79

throw: patron_ysolde_throw_strip08.png  768x80 (cell x frames matches)  frames 8  fps 9.41  loop False  frame_ms [90, 80, 90, 120, 90, 80, 120, 180]
  off-palette 434  semi-alpha 0  colours 18
  frame 0: height 55  bottom row 79  x 35..63  single-pixel clusters 0
  frame 1: height 55  bottom row 79  x 35..63  single-pixel clusters 0
  frame 2: height 56  bottom row 79  x 35..64  single-pixel clusters 0
  frame 3: height 56  bottom row 79  x 35..65  single-pixel clusters 0
  frame 4: height 56  bottom row 79  x 35..64  single-pixel clusters 0
  frame 5: height 55  bottom row 79  x 35..63  single-pixel clusters 0
  frame 6: height 55  bottom row 79  x 35..63  single-pixel clusters 0
  frame 7: height 55  bottom row 79  x 35..63  single-pixel clusters 0
  top row range 24..25  bottom row range 79..79

```

- `patron_ysolde_idle_strip08.png`: alpha values [0, 255]
- `patron_ysolde_talk_strip04.png`: alpha values [0, 255]
- `patron_ysolde_throw_strip08.png`: alpha values [0, 255]
- Colours (18): F5 40, H3 200, H4 281, H5 608, N1 3217, N2 5018, N3 6027, N4 4827, N5 1450, N6 80, N7 96, V3 422, V4 423, W1 365, W2 318, W3 468, W4 402, W5 240
- Accent ramps used: H, V
- Velvet pixels: {'V3': 422, 'V4': 423} (hood lining and the Fortune die only; bible 5.3 allows her V3 and V4 beside the patrons' Hearthlight rim, as her portrait does)
- Single-pixel clusters per frame: idle 0, 0, 0, 0, 0, 0, 0, 0; talk 0, 0, 0, 0; throw 0, 0, 0, 0, 0, 0, 0, 0

## ghost

```
patron_ghost_idle_strip08.png (ramp None): pixels 5747 off-palette 0 (0.00%) semi-alpha 0
patron_ghost_talk_strip04.png (ramp None): pixels 3128 off-palette 0 (0.00%) semi-alpha 0

folder assets/art/sprites/ghost  cell 96x80  anchor [48, 79]  ramp None

idle: patron_ghost_idle_strip08.png  768x80 (cell x frames matches)  frames 8  fps 5.56  loop True  frame_ms [180, 180, 180, 180, 180, 180, 180, 180]
  off-palette 0  semi-alpha 0  colours 6
  frame 0: height 48  bottom row 76  x 35..58  single-pixel clusters 0
  frame 1: height 48  bottom row 76  x 36..58  single-pixel clusters 0
  frame 2: height 49  bottom row 76  x 36..58  single-pixel clusters 0
  frame 3: height 50  bottom row 76  x 36..58  single-pixel clusters 0
  frame 4: height 50  bottom row 76  x 36..58  single-pixel clusters 0
  frame 5: height 49  bottom row 76  x 36..58  single-pixel clusters 0
  frame 6: height 48  bottom row 76  x 36..58  single-pixel clusters 0
  frame 7: height 48  bottom row 76  x 35..58  single-pixel clusters 0
  top row range 27..29  bottom row range 76..76

talk: patron_ghost_talk_strip04.png  384x80 (cell x frames matches)  frames 4  fps 5.41  loop True  frame_ms [140, 180, 260, 160]
  off-palette 0  semi-alpha 0  colours 6
  frame 0: height 48  bottom row 76  x 35..63  single-pixel clusters 0
  frame 1: height 49  bottom row 76  x 36..66  single-pixel clusters 0
  frame 2: height 49  bottom row 76  x 36..67  single-pixel clusters 0
  frame 3: height 48  bottom row 76  x 36..63  single-pixel clusters 0
  top row range 28..29  bottom row range 76..76

```

- `patron_ghost_idle_strip08.png`: alpha values [0, 255]
- `patron_ghost_talk_strip04.png`: alpha values [0, 255]
- Colours (6): N1 1369, N2 31, N3 1141, N4 3639, N5 1793, N6 902
- Accent ramps used: none
- Single-pixel clusters per frame: idle 0, 0, 0, 0, 0, 0, 0, 0; talk 0, 0, 0, 0

