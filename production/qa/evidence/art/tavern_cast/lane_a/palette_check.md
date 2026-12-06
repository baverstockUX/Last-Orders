# Tavern cast lane A: automated checks (observations)

Mara, Hal and Pip (`assets/art/_wip/tavern_cast/lane_a/{mara,hal,pip}.py`, evidence by
`evidence.py`). Commands: `pixelize.py check --ramp H` per strip and `strip_check.py --ramp H`
per folder (the Hearthlight ramp is allowed, as for Old Tobin); a colour census per character
over all its strips; per frame: single-pixel same-colour clusters (8-neighbour, Ink counted)
and interior Ink pixels (Ink with no clear 8-neighbour). Observations only.

```
patron_mara_gesture_strip08.png: pixels 7081 off-palette 0 (0.00%) semi-alpha 0
patron_mara_idle_strip08.png: pixels 6879 off-palette 0 (0.00%) semi-alpha 0
patron_mara_talk_strip04.png: pixels 3483 off-palette 0 (0.00%) semi-alpha 0
patron_hal_gesture_strip08.png: pixels 9404 off-palette 0 (0.00%) semi-alpha 0
patron_hal_idle_strip08.png: pixels 9463 off-palette 0 (0.00%) semi-alpha 0
patron_hal_talk_strip04.png: pixels 4626 off-palette 0 (0.00%) semi-alpha 0
patron_pip_gesture_strip08.png: pixels 5147 off-palette 0 (0.00%) semi-alpha 0
patron_pip_idle_strip08.png: pixels 5073 off-palette 0 (0.00%) semi-alpha 0
patron_pip_talk_strip04.png: pixels 2488 off-palette 0 (0.00%) semi-alpha 0
patron_pip_walk_strip06.png: pixels 3792 off-palette 0 (0.00%) semi-alpha 0

folder assets/art/sprites/mara  cell 96x80  anchor [48, 79]  ramp H

idle: patron_mara_idle_strip08.png  768x80 (cell x frames matches)  frames 8  fps 6.25  loop True  frame_ms [160, 160, 160, 160, 160, 160, 160, 160]
  off-palette 0  semi-alpha 0  colours 15
  frame 0: height 50  bottom row 79  x 36..62  single-pixel clusters 0
  frame 1: height 50  bottom row 79  x 36..62  single-pixel clusters 0
  frame 2: height 51  bottom row 79  x 36..60  single-pixel clusters 0
  frame 3: height 51  bottom row 79  x 36..60  single-pixel clusters 0
  frame 4: height 51  bottom row 79  x 36..60  single-pixel clusters 0
  frame 5: height 51  bottom row 79  x 36..60  single-pixel clusters 0
  frame 6: height 50  bottom row 79  x 36..60  single-pixel clusters 0
  frame 7: height 50  bottom row 79  x 36..60  single-pixel clusters 0
  top row range 29..30  bottom row range 79..79

talk: patron_mara_talk_strip04.png  384x80 (cell x frames matches)  frames 4  fps 8.33  loop True  frame_ms [120, 120, 120, 120]
  off-palette 0  semi-alpha 0  colours 15
  frame 0: height 50  bottom row 79  x 36..60  single-pixel clusters 0
  frame 1: height 51  bottom row 79  x 36..60  single-pixel clusters 0
  frame 2: height 51  bottom row 79  x 36..60  single-pixel clusters 0
  frame 3: height 51  bottom row 79  x 36..60  single-pixel clusters 0
  top row range 29..30  bottom row range 79..79

gesture: patron_mara_gesture_strip08.png  768x80 (cell x frames matches)  frames 8  fps 5.19  loop False  frame_ms [120, 140, 160, 480, 220, 160, 140, 120]
  off-palette 0  semi-alpha 0  colours 15
  frame 0: height 50  bottom row 79  x 36..62  single-pixel clusters 0
  frame 1: height 50  bottom row 79  x 36..63  single-pixel clusters 0
  frame 2: height 51  bottom row 79  x 36..66  single-pixel clusters 0
  frame 3: height 52  bottom row 79  x 36..65  single-pixel clusters 0
  frame 4: height 52  bottom row 79  x 36..65  single-pixel clusters 0
  frame 5: height 50  bottom row 79  x 36..64  single-pixel clusters 0
  frame 6: height 50  bottom row 79  x 36..62  single-pixel clusters 0
  frame 7: height 50  bottom row 79  x 36..62  single-pixel clusters 0
  top row range 28..30  bottom row range 79..79

folder assets/art/sprites/hal  cell 96x80  anchor [48, 79]  ramp H

idle: patron_hal_idle_strip08.png  768x80 (cell x frames matches)  frames 8  fps 5.88  loop True  frame_ms [170, 170, 170, 170, 170, 170, 170, 170]
  off-palette 0  semi-alpha 0  colours 18
  frame 0: height 42  bottom row 79  x 28..66  single-pixel clusters 0
  frame 1: height 43  bottom row 79  x 28..66  single-pixel clusters 0
  frame 2: height 43  bottom row 79  x 28..66  single-pixel clusters 0
  frame 3: height 42  bottom row 79  x 28..66  single-pixel clusters 0
  frame 4: height 42  bottom row 79  x 28..66  single-pixel clusters 0
  frame 5: height 43  bottom row 79  x 28..66  single-pixel clusters 0
  frame 6: height 43  bottom row 79  x 28..66  single-pixel clusters 0
  frame 7: height 42  bottom row 79  x 28..66  single-pixel clusters 0
  top row range 37..38  bottom row range 79..79

talk: patron_hal_talk_strip04.png  384x80 (cell x frames matches)  frames 4  fps 8.33  loop True  frame_ms [120, 120, 120, 120]
  off-palette 0  semi-alpha 0  colours 18
  frame 0: height 42  bottom row 79  x 28..66  single-pixel clusters 0
  frame 1: height 41  bottom row 79  x 28..66  single-pixel clusters 0
  frame 2: height 42  bottom row 79  x 28..66  single-pixel clusters 0
  frame 3: height 41  bottom row 79  x 28..66  single-pixel clusters 0
  top row range 38..39  bottom row range 79..79

gesture: patron_hal_gesture_strip08.png  768x80 (cell x frames matches)  frames 8  fps 7.27  loop False  frame_ms [110, 110, 110, 110, 110, 110, 200, 240]
  off-palette 0  semi-alpha 0  colours 18
  frame 0: height 42  bottom row 79  x 28..66  single-pixel clusters 0
  frame 1: height 43  bottom row 79  x 28..66  single-pixel clusters 0
  frame 2: height 43  bottom row 79  x 28..66  single-pixel clusters 0
  frame 3: height 43  bottom row 79  x 28..66  single-pixel clusters 0
  frame 4: height 42  bottom row 79  x 28..66  single-pixel clusters 0
  frame 5: height 42  bottom row 79  x 28..66  single-pixel clusters 0
  frame 6: height 43  bottom row 79  x 28..66  single-pixel clusters 0
  frame 7: height 42  bottom row 79  x 28..66  single-pixel clusters 0
  top row range 37..38  bottom row range 79..79

folder assets/art/sprites/pip  cell 96x80  anchor [48, 79]  ramp H

idle: patron_pip_idle_strip08.png  768x80 (cell x frames matches)  frames 8  fps 6.25  loop True  frame_ms [160, 160, 160, 160, 160, 160, 160, 160]
  off-palette 0  semi-alpha 0  colours 15
  frame 0: height 38  bottom row 79  x 39..68  single-pixel clusters 0
  frame 1: height 38  bottom row 79  x 39..68  single-pixel clusters 0
  frame 2: height 39  bottom row 79  x 39..68  single-pixel clusters 0
  frame 3: height 39  bottom row 79  x 39..68  single-pixel clusters 0
  frame 4: height 39  bottom row 79  x 39..68  single-pixel clusters 0
  frame 5: height 39  bottom row 79  x 39..68  single-pixel clusters 0
  frame 6: height 39  bottom row 79  x 39..68  single-pixel clusters 0
  frame 7: height 38  bottom row 79  x 39..68  single-pixel clusters 0
  top row range 41..42  bottom row range 79..79

talk: patron_pip_talk_strip04.png  384x80 (cell x frames matches)  frames 4  fps 8.33  loop True  frame_ms [120, 120, 120, 120]
  off-palette 0  semi-alpha 0  colours 15
  frame 0: height 38  bottom row 79  x 39..68  single-pixel clusters 0
  frame 1: height 37  bottom row 79  x 39..68  single-pixel clusters 0
  frame 2: height 38  bottom row 79  x 39..68  single-pixel clusters 0
  frame 3: height 37  bottom row 79  x 39..68  single-pixel clusters 0
  top row range 42..43  bottom row range 79..79

walk: patron_pip_walk_strip06.png  576x80 (cell x frames matches)  frames 6  fps 9.09  loop True  frame_ms [110, 110, 110, 110, 110, 110]
  off-palette 0  semi-alpha 0  colours 15
  frame 0: height 38  bottom row 79  x 38..68  single-pixel clusters 0
  frame 1: height 37  bottom row 79  x 38..68  single-pixel clusters 0
  frame 2: height 39  bottom row 79  x 39..68  single-pixel clusters 0
  frame 3: height 38  bottom row 79  x 39..68  single-pixel clusters 0
  frame 4: height 37  bottom row 79  x 39..68  single-pixel clusters 0
  frame 5: height 39  bottom row 79  x 39..68  single-pixel clusters 0
  top row range 41..43  bottom row range 79..79

gesture: patron_pip_gesture_strip08.png  768x80 (cell x frames matches)  frames 8  fps 6.25  loop False  frame_ms [120, 120, 160, 320, 160, 120, 120, 160]
  off-palette 0  semi-alpha 0  colours 15
  frame 0: height 38  bottom row 79  x 39..69  single-pixel clusters 0
  frame 1: height 39  bottom row 79  x 39..70  single-pixel clusters 0
  frame 2: height 40  bottom row 79  x 39..70  single-pixel clusters 0
  frame 3: height 40  bottom row 79  x 39..70  single-pixel clusters 0
  frame 4: height 38  bottom row 79  x 39..70  single-pixel clusters 0
  frame 5: height 38  bottom row 79  x 39..69  single-pixel clusters 0
  frame 6: height 38  bottom row 79  x 39..68  single-pixel clusters 0
  frame 7: height 38  bottom row 79  x 39..68  single-pixel clusters 0
  top row range 40..42  bottom row range 79..79

```

## mara

Per frame: height, top and bottom row, x range, single-pixel clusters, interior Ink.

```
idle     0: height 50  rows 30..79  x 36..62  single-pixel 0  interior Ink 2
idle     1: height 50  rows 30..79  x 36..62  single-pixel 0  interior Ink 2
idle     2: height 51  rows 29..79  x 36..60  single-pixel 0  interior Ink 2
idle     3: height 51  rows 29..79  x 36..60  single-pixel 0  interior Ink 2
idle     4: height 51  rows 29..79  x 36..60  single-pixel 0  interior Ink 2
idle     5: height 51  rows 29..79  x 36..60  single-pixel 0  interior Ink 2
idle     6: height 50  rows 30..79  x 36..60  single-pixel 0  interior Ink 2
idle     7: height 50  rows 30..79  x 36..60  single-pixel 0  interior Ink 0
talk     0: height 50  rows 30..79  x 36..60  single-pixel 0  interior Ink 2
talk     1: height 51  rows 29..79  x 36..60  single-pixel 0  interior Ink 2
talk     2: height 51  rows 29..79  x 36..60  single-pixel 0  interior Ink 2
talk     3: height 51  rows 29..79  x 36..60  single-pixel 0  interior Ink 2
gesture  0: height 50  rows 30..79  x 36..62  single-pixel 0  interior Ink 2
gesture  1: height 50  rows 30..79  x 36..63  single-pixel 0  interior Ink 2
gesture  2: height 51  rows 29..79  x 36..66  single-pixel 0  interior Ink 2
gesture  3: height 52  rows 28..79  x 36..65  single-pixel 0  interior Ink 2
gesture  4: height 52  rows 28..79  x 36..65  single-pixel 0  interior Ink 0
gesture  5: height 50  rows 30..79  x 36..64  single-pixel 0  interior Ink 2
gesture  6: height 50  rows 30..79  x 36..62  single-pixel 0  interior Ink 2
gesture  7: height 50  rows 30..79  x 36..62  single-pixel 0  interior Ink 2
```

Colour census (all strips): 15 colours

```
W1   #3A1F1A  3948
N1   #0E0A12  2906
W2   #5C3324  2652
N7   #CBBFB8  1766
N6   #988C94  1314
W4   #B07444  1051
W3   #85502F  925
F2   #7A1F2B  678
F1   #4A1420  581
W6   #F2CF8C  451
W5   #D9A066  336
N5   #6A5E6E  258
N2   #1C1622  205
H5   #FFB54D  200
N4   #463B4F  172
```

## hal

Per frame: height, top and bottom row, x range, single-pixel clusters, interior Ink.

```
idle     0: height 42  rows 38..79  x 28..66  single-pixel 0  interior Ink 2
idle     1: height 43  rows 37..79  x 28..66  single-pixel 0  interior Ink 2
idle     2: height 43  rows 37..79  x 28..66  single-pixel 0  interior Ink 2
idle     3: height 42  rows 38..79  x 28..66  single-pixel 0  interior Ink 2
idle     4: height 42  rows 38..79  x 28..66  single-pixel 0  interior Ink 2
idle     5: height 43  rows 37..79  x 28..66  single-pixel 0  interior Ink 2
idle     6: height 43  rows 37..79  x 28..66  single-pixel 0  interior Ink 2
idle     7: height 42  rows 38..79  x 28..66  single-pixel 0  interior Ink 2
talk     0: height 42  rows 38..79  x 28..66  single-pixel 0  interior Ink 2
talk     1: height 41  rows 39..79  x 28..66  single-pixel 0  interior Ink 2
talk     2: height 42  rows 38..79  x 28..66  single-pixel 0  interior Ink 2
talk     3: height 41  rows 39..79  x 28..66  single-pixel 0  interior Ink 2
gesture  0: height 42  rows 38..79  x 28..66  single-pixel 0  interior Ink 2
gesture  1: height 43  rows 37..79  x 28..66  single-pixel 0  interior Ink 2
gesture  2: height 43  rows 37..79  x 28..66  single-pixel 0  interior Ink 2
gesture  3: height 43  rows 37..79  x 28..66  single-pixel 0  interior Ink 2
gesture  4: height 42  rows 38..79  x 28..66  single-pixel 0  interior Ink 2
gesture  5: height 42  rows 38..79  x 28..66  single-pixel 0  interior Ink 2
gesture  6: height 43  rows 37..79  x 28..66  single-pixel 0  interior Ink 2
gesture  7: height 42  rows 38..79  x 28..66  single-pixel 0  interior Ink 2
```

Colour census (all strips): 18 colours

```
W2   #5C3324  3469
N1   #0E0A12  2924
C1   #142033  2102
W3   #85502F  2062
C3   #2F5470  1810
N3   #2E2536  1720
C2   #1F3550  1530
N4   #463B4F  1267
W4   #B07444  1213
W1   #3A1F1A  1159
C4   #4C7F94  1050
N5   #6A5E6E  840
N2   #1C1622  700
H5   #FFB54D  636
N6   #988C94  520
W5   #D9A066  291
H4   #E07B23  160
H6   #FFE8B0  40
```

## pip

Per frame: height, top and bottom row, x range, single-pixel clusters, interior Ink.

```
idle     0: height 38  rows 42..79  x 39..68  single-pixel 0  interior Ink 2
idle     1: height 38  rows 42..79  x 39..68  single-pixel 0  interior Ink 2
idle     2: height 39  rows 41..79  x 39..68  single-pixel 0  interior Ink 2
idle     3: height 39  rows 41..79  x 39..68  single-pixel 0  interior Ink 2
idle     4: height 39  rows 41..79  x 39..68  single-pixel 0  interior Ink 2
idle     5: height 39  rows 41..79  x 39..68  single-pixel 0  interior Ink 2
idle     6: height 39  rows 41..79  x 39..68  single-pixel 0  interior Ink 2
idle     7: height 38  rows 42..79  x 39..68  single-pixel 0  interior Ink 0
talk     0: height 38  rows 42..79  x 39..68  single-pixel 0  interior Ink 2
talk     1: height 37  rows 43..79  x 39..68  single-pixel 0  interior Ink 2
talk     2: height 38  rows 42..79  x 39..68  single-pixel 0  interior Ink 2
talk     3: height 37  rows 43..79  x 39..68  single-pixel 0  interior Ink 0
walk     0: height 38  rows 42..79  x 38..68  single-pixel 0  interior Ink 2
walk     1: height 37  rows 43..79  x 38..68  single-pixel 0  interior Ink 2
walk     2: height 39  rows 41..79  x 39..68  single-pixel 0  interior Ink 2
walk     3: height 38  rows 42..79  x 39..68  single-pixel 0  interior Ink 2
walk     4: height 37  rows 43..79  x 39..68  single-pixel 0  interior Ink 2
walk     5: height 39  rows 41..79  x 39..68  single-pixel 0  interior Ink 2
gesture  0: height 38  rows 42..79  x 39..69  single-pixel 0  interior Ink 2
gesture  1: height 39  rows 41..79  x 39..70  single-pixel 0  interior Ink 0
gesture  2: height 40  rows 40..79  x 39..70  single-pixel 0  interior Ink 0
gesture  3: height 40  rows 40..79  x 39..70  single-pixel 0  interior Ink 0
gesture  4: height 38  rows 42..79  x 39..70  single-pixel 0  interior Ink 0
gesture  5: height 38  rows 42..79  x 39..69  single-pixel 0  interior Ink 0
gesture  6: height 38  rows 42..79  x 39..68  single-pixel 0  interior Ink 2
gesture  7: height 38  rows 42..79  x 39..68  single-pixel 0  interior Ink 0
```

Colour census (all strips): 15 colours

```
N1   #0E0A12  3461
N7   #CBBFB8  2318
W2   #5C3324  1693
W4   #B07444  1632
W5   #D9A066  1526
N6   #988C94  1204
W1   #3A1F1A  1150
W6   #F2CF8C  1090
W3   #85502F  906
N2   #1C1622  414
N5   #6A5E6E  390
N3   #2E2536  286
H5   #FFB54D  194
N8   #F4EDE1  132
N4   #463B4F  104
```
