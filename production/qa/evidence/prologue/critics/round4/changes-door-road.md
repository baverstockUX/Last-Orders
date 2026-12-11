# Prologue art, round 4: door and road lane changes

Answers the door, door-open, road (dry) and road-wet sections of `critics/round3/critic-a.md` (A) and `critic-b.md` (B), the union of both. Scripts: `assets/art/_wip/prologue/door.py`, `road_far.py`, `road_ground.py` (`road_sky.py` not touched). Built with `python3 build_prologue.py door far ground check`. Round 3 files are in `_wip/prologue/r3_backup/`. Every note below was checked in the shipped PNGs (coordinates on each file's own grid).

## Checks (observations from `tools/check.py` and direct reads)

| Check | Result |
|:-|:-|
| Size, alpha | door and door-open 640 x 360, far layers 640 x 120, near strips 640 x 64, grass 640 x 48; alpha binary in all. |
| Palette, trio, orphans | 0 off-palette, no d20 trio, 0 orphans in every file of this lane. |
| door-open lock | Differs from door in 40,009 px, all inside the doorway patch (build prints True). |
| Clock | door-open box x 344 to 356, y 122 to 133 is byte-identical to round 3. |
| Far layer cap | Dry: N1 to N4, L1, W1 (N4 362 px, the ridge lip, unchanged). Wet: N1 to N3, C1, C2. |
| Wet sky | Not rebuilt; colours N1, N2, N3, C1, C2 only (no warm pixel). |
| Tiling | Wrap seam rows changed: near 9 (mean between columns 3.1), near-wet 7 (3.7), far 6 (4.5), far-wet 6 (4.1). Seams viewed at 4x with the two ends joined: no visible break. |
| Determinism | Fixed seeds throughout (random.Random and np.random.RandomState with fixed seeds). |

## 3. Door (closed)

| Fix | Done, as verified |
|:-|:-|
| A1, B polish: step spill bands | The step top (rows 278 to 285, x 262 to 413) is laid as nine stones with N2 joints at x 262, 279, 297, 313, 331, 348, 364, 381, 397, 413. Light lands stone by stone: H3 on the three stones nearest the latch (x 365 to 412) at depths of 2 to 7 rows that change at each joint and step down toward the latch, an H2 row under the H3; H2 only on the next two (x 332 to 363, 1 to 3 rows); the four stones to the left stay cold N4 with an N5 lip. One 2 x 3 H4 ray at x 388 to 389. No row 278 to 282 now runs straight H3 or H2 across the step: each is cut by the N2 joints and changes tone at x 348 or 364. |
| A2: latch-side fringe | In x 399 to 410, rows 65 to 275, the loose H2 and H3 pixels on the plank became W2 or W3 and those on the jamb (x 407 to 410) W2. Above the ring the gap is one 1 px H5 line at x 405 (for example rows 96 to 103: x 404 W3, x 405 H5, x 406 W2). From the ring (row 160) down: x 404 H4, x 405 H6, x 406 H5. The three H4 rays onto the jamb are kept. |
| A2, B polish: speckle | Clusters under 5 px merged into neighbours in the barrel (x 30 to 151, y 168 to 303), the left foliage, the ivy and the right-hand plant; clusters under 3 px merged everywhere outside the hand-drawn masks. 1 and 2 px clusters in the frame: 70 in round 3, 20 now. Changed px outside the step and latch: barrel 259, ivy 211, right plant 93, left foliage 35. |
| A3 knocker | Not done (optional). |

## 4. Door-open

Outside the doorway patch the frame is the closed frame (lock above). The room inside the leaf opening is redrawn.

| Fix | Done, as verified |
|:-|:-|
| A1, B1: the crowd | Six figures at four depths, overlapping, none alike: the keeper behind the bar (x 309 to 323, head top y 164, smaller, a tankard at his chest); a drinker standing at the bar in profile facing right with a tankard raised to his mouth (x 283 to 310, head top y 152, feet y 251; tankard H2 body with an H4 rim and right edge, forearm rim H4); a laugher seated three-quarter left with his head thrown back, the open mouth a notch of wall between chin and nose, a hand flat on the bar (x 326 to 346); a hooded back leaning in towards him (head shifted 3 px left and lower, head top y 176); a hat tipped right (x 374 to 394); a larger head and shoulders at a near table by the door, cut by the sill (x 352 to 384, y 238 to 275). Each is H1 with an H2 far (left) side, H5 head top and H4 rim on the hearth side. |
| A2, B1: light from a source | The hearth stands just past the right corner (x 393): a 2 px H1 stone jamb and H5 and H6 fire tongues at x 397 to 402, y 202 to 215. An H4 band is hard-stepped onto the side wall (top edge stepping 150 to 180 away from the fire) and onto the floor (stepped in from x 386 at the bar foot). Round the chandelier a hard-edged stepped H4 patch (rows 76 to 93, half widths 14, 19, 22, 24) with H3 on the beam's underside over it only. |
| A3: floor | The H4 trapezoid is gone. H2 floorboards with H1 seams converging toward x 342 behind the bar; short H4 sheen runs (4 to 10 px, with H3 under) on the board tops nearest the door, rows 262 to 274. |
| B2: stepped texture | Back wall H3 with H2 runs 4 to 10 px long in offset courses; H3 runs in the H4 patches; H1 runs on the H2 ceiling; H3 grain runs on the H2 bar front. One shelf sags 1 px (top shelf, x 372 to 384); bottles of five heights at uneven spacing, glint on the hearth side. The wall round the clock (x 340 to 361, y 116 to 139) is kept plain H3 so the clock reads as before. |
| Clock | Not touched (identical, see Checks). |

## 5. Road (dry)

| Fix | Done, as verified |
|:-|:-|
| A1, B2: crown dies out | The crown grass is off completely across x 26 to 89, 232 to 299 and 444 to 519 (64, 68 and 76 px); the worn W3 shoulder is off there too, so the bed is bare W2. |
| B2: diagonal rut | A 3 px rut (N2 wall, W1 trough, W3 lip in pieces) crosses the crown on a shallow diagonal from the far rut at x 318 to the near rut at x 440. |
| A1: grass biting in | Far verge tongues down into the road at x 150, 384, 592 (9 to 14 px deep); near verge tongues up at x 118, 352, 566 (9 to 12 px). |
| A1: rut at W1 | The Soot N2 rut wall now runs only in short pieces (6 to 18 px, gaps 30 to 70); elsewhere the rut is W1 throughout. Ruts wander 4 to 5 px (round 3: 2.6 to 3) and pinch out at 5 places each, two of them over 40 to 50 px (far rut round x 505, near round x 180). Counted per row: round 3's darkest rut row (37) was W1 in 520 of 640 px; the most W1 in any row now is 378 (row 37), and rows 13, 34 and 39 no longer have W1 as their commonest colour. |
| B2: darker verges | Near verge one step darker: one L1 row over N2 (round 3: three L1 rows); far verge tufts halved. |
| Banding | The shadow-band noise (W1) in the bed is cut to short patches. At 1x (composite) the strip reads as a lit track between dark verges with curving ruts, not stacked stripes. |
| A2, B3: far layer | The cross hedges are stepped paths (runs of 2 to 5 rows, then a sideways step of the slope's share plus or minus 1) in segments of 8 to 16 rows with 6 to 12 row gaps; the field boundaries follow the same paths. Plough furrows now run along the contour in dashes (the old 1:2 slanting furrows read as ramps). Every hedgerow-tree crown now stands on an unbroken stretch of hedge on a 2 px trunk with a 1 px foot each side (checked at 5x round x 430 to 470, rows 62 to 80). |

## 6. Road-wet

| Fix | Done, as verified |
|:-|:-|
| A1: broken water | The full-width water lines are gone. Water lies in the ruts in pieces 20 to 46 px long with gaps 40 to 90: C1 lip, C3 sky band, C2 body; the rest of each rut is N2 mud. Puddles are 8 to 40 px (8, 10, 14, 16, 22, 30, 36, 40), lobed on the near edge; three lie along a rut with a straight far edge. |
| A2: darker, cooler | Bed W1 with C1 in the hollows (C1 6,893 px against 3,477 in round 3; W1 12,358), crown C1 under L1 tops, ruts N2. |
| B2: warm streaks | On the three puddles at x 428, 512 and 588 (right half of the tile): an H3 run on the far-edge lip with an H4 core under it. Verified pixels: H3 at (437 to 440, 23), (525 to 529, 38), (594 to 596, 21); H4 at (438, 439, 24) and (526 to 528, 39). The streak at x 594 is H3 only (its 1 px H4 core was an orphan and is swept). No other warm pixel in the strip (H3 12, H4 5 in all). |
| A3, B1: far light | Props lane (not in this lane's files). |

## Known gaps

- The keeper behind the bar is still a narrow shape at 1x; the laugher's head-back read relies on the mouth notch and may need 2x.
- Door knocker (A3 optional) not done.
- The wet puddles are still mostly shallow (3 to 5 rows).
