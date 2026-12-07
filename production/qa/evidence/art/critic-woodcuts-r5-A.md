# Critic A: hand-drawn woodcut plates, round 5

Date: 2026-12-07. Critic: A (strict art director). Scope: the three hand-drawn tale-book plates.
Judged only from files on disk: the three PNGs, the round 5 sheets and the two in-game book captures.
Rubric: art bible Appendix A, criteria 1 to 8 and 10 (still assets, so 9 is not scored); overall is
the mean of the nine. Ship rule: 8.0 or better with no criterion under 6.

Plates under review (`assets/art/ui/tale_book/`):

- `ui_tale-vignette_rat-court_224x124.png`
- `ui_tale-vignette_coalhand-lantern_224x124.png`
- `ui_tale-vignette_missing-brewer_224x124.png`

## Measurements (Python and PIL, scratch in /tmp/criticA5/)

| Plate | Size | Alpha values | Inks used (px) | Paper share | 1px paper pinholes | 1px ink islands | Single-pixel colour runs (4-conn) | Orphans (8-conn) |
|:-|:-|:-|:-|:-|:-|:-|:-|:-|
| rat-court | 224 x 124 | 0, 255 | W1 12085, W2 2450, W3 1400 | 42.6% | 0 | 1 | 36 | 0 |
| coalhand-lantern | 224 x 124 | 0, 255 | W1 12853, W2 4838, W3 487 | 34.6% | 0 | 0 | 6 | 0 |
| missing-brewer | 224 x 124 | 0, 255 | W1 10817, W2 2448, W3 2605 | 42.9% | 15 | 7 | 22 | 0 |
| Processed five (range, for reference) | 224 x 124 | 0, 255 | W1, W2, W3 | 32.9 to 40.4% | 7 to 20 | 5 to 15 | 104 to 283 | 0 |

- Palette check: passed on all three. Only Char W1, Dark oak W2 and Oak W3, all in the master
  palette, no accent ramp.
- Alpha: binary on all three (8.2 passed).
- Frame: the double ruled frame (1 px rule, 1 px gap, 1 px rule) matches all eight plates;
  interior art spans x 6 to 217, y 6 to 117 on each, the same box as the processed set.
- Cleanliness: the hand-drawn plates are far cleaner than the processed five. Rat-court's 36
  single runs are almost all Oak rim pixels stepping diagonally along the courtier rats' backs
  (y 91 to 106), which is acceptable stepping. Missing-brewer's 15 paper pinholes sit in the wall
  and barrel faces (for example (60,25), (72,30), (75,33), (59,37), (63,78), (59,81)) and its 7 lone
  ink pixels include (13,59), (28,59) on the barrel rims and (130,95), (135,95) under the stool.

## Scores

| # | Criterion | rat-court | coalhand-lantern | missing-brewer |
|:-|:-|:-:|:-:|:-:|
| 1 | Palette discipline | 8 | 8 | 8 |
| 2 | Silhouette and readability | 6 | 7 | 7 |
| 3 | Scale, grid and technical fit | 9 | 9 | 9 |
| 4 | Outline and line quality | 7 | 7 | 8 |
| 5 | Pixel cleanliness | 8 | 8 | 7 |
| 6 | Light, form and material | 6 | 7 | 8 |
| 7 | Value hierarchy in context | 7 | 8 | 7 |
| 8 | Style and set consistency | 6 | 6 | 7 |
| 10 | Originality and world fit | 7 | 7 | 8 |
| | **Overall (mean of 9)** | **7.11** | **7.44** | **7.67** |
| | **Verdict** | Does not ship | Does not ship | Does not ship |

No criterion is under 6, so all three return to clean-up on the overall alone. Missing-brewer is
closest.

## rat-court (7.11)

1. Palette 8. Three oak inks in order, Char for the masses, Dark oak for the halo fall-off and rims,
   Oak for crate grain and belly hatch. Correct for the medium.
2. Silhouette 6. The king reads as a crowned, snouted creature on a dais at 1x. The four courtiers
   do not read as rats: no tails, one tall pointed ear each, and the middle two read as shark fins
   or hares at 1x and at 4x. The rat is the subject of the Tale and its courtiers are the weakest
   shapes in the plate.
3. Technical 9. Exact canvas, binary alpha, frame identical to the set, naming correct.
4. Line 7. Crates, candles and sceptre are clean. The king's back steps unevenly (runs of 1, 1, 2,
   1, 3 down the spine at 4x), and the courtiers' backs are stepped in single pixels.
5. Cleanliness 8. One lone ink pixel at (74,59); otherwise clean. The horizontal hatch is
   mechanically even (dashes 3 to 6 px on a regular stagger), which reads as a fill pattern rather
   than a cut.
6. Light and form 6. The halo backlights the king, yet his belly carries Oak hatch and a Dark oak
   rim on the right only, as if lit from the right. The two candles on the dais throw no light.
   The courtiers are flat Char with no form at all.
7. Value 7. The king against the brightest halo is the correct first read, but the two large flat
   Char cave masses at left and right carry as much weight as the king, and the courtiers compete
   in the foreground band.
8. Set 6. Against the processed five (dense, form-following tone, texture everywhere), this reads
   as a different hand: flat poster masses and one uniform dash pattern. It also repeats the
   Coalhand composition (central silhouette, oval halo, dark side masses), so the set has two
   near-identical layouts.
10. World fit 7. Belongs to Act 1 (crates, cellar, candles). The wager is not shown: the small
    square beside the sceptre might be a die but has no pips and does not read.

Fixes:

- Give each courtier a tail (a 1 to 2 px Char line curling 6 to 10 px), a rounded rump, a pointed
  snout and two small round ears instead of one tall spike. Vary their poses (one bowing, one
  rearing) so they read as a court, not stamps.
- Put the wager in the plate: pip the die (two or three paper pips) or place a coin stack or a
  stake token at the king's feet.
- Make the lighting agree: either keep the king a pure backlit Char silhouette with a 1 px Dark
  oak rim all round the top edge, or light him from the candles with Oak strokes low on both sides.
  Add a small Dark oak pool around each candle.
- Break the side masses: cut a few Dark oak strokes into the cave walls (barrel vault ribs, a crate
  stack) so they sit back, and vary hatch length and spacing with distance from the halo.
- Change the framing so it is not Coalhand's: for example a low three-quarter view of the dais
  with the court in a ring.

## coalhand-lantern (7.44)

1. Palette 8. Correct inks; Dark oak carries the water and the far rim, Oak is sparing (487 px).
2. Silhouette 7. The strongest silhouette of the three: a man holding a lantern out, readable at
   1x. The hammer reads as a placard (a 14 x 5 slab on a 1 px stick held aloft), and the figure has
   no smith's mass: Brenna's trait is "broad, hammer on shoulder" and Hal does not echo it.
3. Technical 9. As above.
4. Line 7. Head, lantern and arch edges are clean. The hammer handle steps irregularly
   (2, 3, 2, 1), the outstretched arm is a straight 4 px bar with a square fist, and the shoulder
   corner is boxy.
5. Cleanliness 8. The cleanest file of the three: no pinholes, no lone pixels, 6 single runs.
   Same mechanical hatch as rat-court.
6. Light and form 7. Rim on the lantern side of head and arm, and the reflection column under the
   lantern, are consistent. But the halo is centred behind his head, not on the lantern, and the
   lantern itself is open paper with no glow strokes, so the light source and the light pool
   disagree. The figure is one flat Char mass with no form.
7. Value 8. Figure against the halo is the right first read; the lantern is the second. The lower
   third is heavy but sits back.
8. Set 6. Same issue as rat-court: graphic poster style beside dense processed plates, and the same
   halo layout as rat-court.
10. World fit 7. A keeper waist-deep in dark water with a lantern fits the Tale. Act 2 shape
    language asks for tall arches and long verticals; the round apertures are low and wide. Nothing
    hints at the sister or the lost wager.

Fixes:

- Move the halo so it radiates from the lantern (centre about 3 px above the lantern body), with
  the hatch tightening as it leaves the lantern, and add 2 or 3 short Oak rays or a bright core
  inside the lantern panes.
- Redraw the hammer as a smith's hammer: a short heavy head (about 6 x 4 px) on a 2 px haft,
  resting on his shoulder in Brenna's pose, which ties the siblings together.
- Broaden the shoulders and add a leather apron edge or rolled sleeve in Dark oak to give the
  figure a smith's mass; step the arm down slightly at the elbow.
- Make the cistern read as Act 2: replace the round side apertures with tall pointed arches and add
  2 or 3 long vertical drips or columns.
- Add one story detail for the sister: a second, unlit lantern or a ribbon tied to the lantern
  handle.

## missing-brewer (7.67)

1. Palette 8. Correct inks; Oak does honest work as lit stone and barrel staves.
2. Silhouette 7. Barrels, arch, stair and stool all read at 1x. The stool, which is the Tale, is
   small (about 28 x 20 px) and is read after the barrels and the door.
3. Technical 9. As above.
4. Line 8. Barrel ellipses step cleanly, the stool and arch are well drawn, the stair treads are
   clear.
5. Cleanliness 7. 15 paper pinholes and 7 lone ink pixels (listed above), and the right half of the
   wall interleaves all three inks in short dashes, which reads as noise at 4x.
6. Light and form 8. Consistent top key from the small wall lamp, light falling off to the edges,
   a floor pool under the stool with its shadow beneath. Stone, wood staves and iron hoops are
   distinct.
7. Value 7. The brightest and busiest area is the brick wall, and the barrel faces (bright with
   vertical hatch) pull the eye before the stool. The story read should be stool first.
8. Set 7. Closest of the three to the processed plates: stonework and barrels sit beside
   debt-called-in without friction. The wall hatch is still more regular than the set.
10. World fit 8. A strong Tale by absence: an empty stool, casks, a stair down into the dark.
    Fits Act 1 shape language. Missing: the new cask he went to tap (no tap, spigot or mallet).

Fixes:

- Clean the 15 pinholes and 7 lone pixels; merge the three-ink dash zone on the right of the wall
  into two inks so it steps cleanly into the dark.
- Quieten the wall: fewer mortar verticals and longer, sparser dashes towards the centre so the
  wall sits behind the stool. Drop one hatch density step on the barrel faces.
- Strengthen the stool as the focal point: enlarge it by 3 to 4 px, tighten the floor pool around
  it, and darken the surround so it is the highest contrast object.
- Add the untapped cask: a spigot on the front barrel or a tapping mallet left beside the stool.

## Set notes

- The three hand-drawn plates are technically ahead of the processed five (fewer single pixels,
  fewer pinholes) but stylistically apart: flat Char masses and a single, even horizontal dash
  where the processed plates model form with varied tone. In the 2x set sheet, rat-court and
  coalhand-lantern read as from a different book.
- Rat-court and coalhand-lantern share one composition (central dark figure in an oval halo
  between dark side masses). One of them should change framing.
- Hatch should follow form and distance: vary dash length and spacing, curve it round barrels and
  bodies, and taper it as light falls off, as the processed plates do.
