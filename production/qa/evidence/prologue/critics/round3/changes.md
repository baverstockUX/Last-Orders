# Prologue art, round 3: changes against the round 2 critiques

Answers `critics/round2/critic-a.md` (A) and `critics/round2/critic-b.md` (B), item by item and fix by fix, with the structural decisions from the round 3 brief. Every deliverable is in `assets/art/scenes/prologue/` and rebuilds from `assets/art/_wip/prologue/build_prologue.py` (steps: inn coin door sky far ground props traveller evidence check). No image generation was used this round: every change is drawn in code or is an edit of the round 2 quantised frames.

Evidence in this folder, named as in round 2: `inn`, `coin-a`, `coin-b`, `door`, `door-open`, `road`, `road-wet` (1x and 2x), `props_1x` and `props_4x`, `traveller-small_strip_6x`, `arrival_1x`, `arrival_2x`, `arrival_crop4x`.

## Checks (run on the shipped files, observations)

| Check | Result |
|:-|:-|
| Size, alpha | Every file at its spec size; alpha binary (0 or 255) in all 27 files. |
| Palette | 0 off-palette pixels in all files (master 32 plus H). |
| d20 trio (F5, F6, N8 together) | Absent in every file. |
| Orphans (single pixels with no same-colour 4-neighbour) | 0 in every file; tiles checked with wrap. |
| Tiling | Near strips, grass, far layers: rows changing across the wrap seam 6 to 7, against a mean of 2.8 to 4.3 between neighbouring columns inside the tile (no visible seam). |
| Determinism | Two full rebuilds: all 27 PNGs byte-identical (md5). |
| coin-b lock | coin-b differs from coin-a in 40,383 px, 0 px outside the hand mask (mask bbox x 0 to 353, y 0 to 271). |
| door-open lock | door-open differs from door in 40,133 px, all inside the doorway patch. |
| Far layer value cap (bible 4.5) | Dry far layer: N1 to N4, L1, W1 only (N4 362 px, on the far ridge lip). Wet: N1 to N3, C1, C2. No light pixels in the far layer itself; the far light is a separate prop. |
| Traveller heights | 35, 34, 35, 35 px (frames 0 to 3), feet on row 47, cell 48 x 48. |

## Numbers the game code needs

- Road layers: sky 640 x 360 static; far layer 640 x 120, bottom edge at screen y 300, scroll 0.35, tileable; near strip 640 x 64, top at y 296 (feet at y 304), scroll 1.0; grass 640 x 48, bottom at y 360, scroll 1.25. Wet twins of each: `bg_prologue-road-sky-wet`, `bg_prologue-road-far-wet`, `bg_prologue-road-near-wet`, `fg_prologue-grass-wet` (the last optional).
- Far light `prop_prologue-farlight.png`, 48 x 24: place on the far layer with its left edge at far-layer x 470 and its bottom row on far-layer row 43, which is screen y 223 at no scroll (the far layer's top is screen y 180). That stretch of the mid ridge is flattened into a crest at row 41 for x 464 to 523 so the hump at the base of the prop meets the ridge with no gap. Fade it in as the brief says.
- Traveller walk: the planted foot moves back exactly 3 px per frame, 12 px per 4-frame cycle (measured in the strip: front foot at x 28 to 31 in frame 0, then 25, 22, 19, and the back foot of frame 0 at 16 continues the step). Walk speed must be 12 px per cycle at whatever frame rate the game plays the strip (at 8 fps, 24 px per second). Sprite faces right; flip for walking left. The Hearthlight rim is on the sprite's right, so it faces the windows when flipped to walk left toward the inn.
- Optional wet props for the stretch after the rain: `prop_prologue-waymark-1-wet`, `prop_prologue-signpost-wet`, `prop_prologue-tree-wet`.

## 1. Inn

| Fix | Done |
|:-|:-|
| A1 / B1 purse | Redrawn as an upright, slumped pouch about 19 x 14 (between A's 12 x 11 and B's 28 x 12), wider at the base where it has sagged. W2 body, W1 on the bottom 2 rows and down one vertical fold, W3 on the shoulder, a frilled gathered neck, and the mouth an open N2 crescent with a W3 lip, inside the outline and seen slightly from above. One 3 px N6 glint (B). The W5 drawstring runs from the neck down the bag's side and lies slack along the board toward the Newcomer's hand, its end curling back on itself (A's loop, B's trail). Moved onto the plain table surface and toward the hand; the board round it is cleared to grain, including a dark smudge that sat right of it. Where A and B disagreed (upright against laid flat) I chose upright: the laid-flat oval was the mouse read. |
| A2 coat | Coat flattened to C3, then three deliberate shapes: a C2 spine shadow, a C2 band under the left arm, a C2 underside where the sleeve meets the table; C4 only on the shoulder tops. The Ink claw at the left elbow and the Ink seam strokes inside the coat are repainted as coat. |
| A3 / B2 tinker's face | Char brow under the brim, two 2 px Ink eyes, W4 cheek and nose (the nose stands off the cheek with an Ink edge), W3 shadow plane, a white beard (N6 mass, N7 moustache and strands, N5 on the shadow side) breaking the Tan, an N3 mouth line, and an Ink edge on his shadow side against the dark neighbour. |
| A4 window | N7 in the window's lower half stepped to N6. |
| A5 faces / B3 crowd | Background drinkers (bar staff, shelves group, far table, group under the coats) merged into flat N3 or N4 masses with one N5 top step (B). Four quantised face blobs replaced by hand-placed faces: a 3 x 3 W3 cluster with a W4 top row and an N2 brim (A). |
| Lantern key | With the window stepped down, the lantern (F4, F5) is the warmest and brightest light; the room stays on N4 to N6. |

## 2a. Coin-a

| Fix | Done |
|:-|:-|
| A1 coin brightest | Window N7 kept only in its top rows (N7 to N6 below row 4); foam on N5/N6 only; N7 in the coin only on its top rim. Mug staves one step darker. |
| A2 reframe | 1.25x re-crop (source box x 54 to 1078, y 60 to 636), coin nearer the centre third, the mug partly cropped at the right. Not the full 1.5x: at 1.5x the fingertips leave the frame. |
| A3 relief | Flagon relief redrawn by hand, about 42 x 16 to sit in the coin's ellipse: lid with thumbpiece, two hoops, widening body, D handle. |
| A4 / B table | Table calmed: W1 to W3 merged along the grain (1 x 9 mode filter), Ink cracks under 30 px removed. The wet trail is the one strong mark. |
| B1 thin coin | Milled edge cut to 3 px (THICK 3), face widened (50 x 26 radii). |
| B2 hand | Skin on W1 to W4 only (no W5 back of the hand); a W5 rim only on the top edge of the fingers and knuckles. |
| B3 push | A 4 px wet trail about 40 px long from the coin's left edge back toward the wrist: W1 body, N3 edges, broken N6 glints. |

## 2b. Coin-b

| Fix | Done |
|:-|:-|
| A1 / B1 die | Die face as a foreshortened parallelogram in the coin's plane (about 22 x 13), N7 face, N6/N5 bevels on the lower and right edges, a W1 recess, and a rounded pip (a 4 x 3 Ink dot with its corners eased to N6 and an N7 lower lip). Corners stepped, so it reads as a cube face set in the coin, not a square hole or an eye. |
| A2 / B3 lock | Every pixel outside the hand and arm mask is coin-a's (verified 0 px). Inside the mask the wall continues coin-a's flat dark plaster (N3, N2 band), no stone. |
| B2 empty stool | The empty chair is drawn in full where coin-a's arm hid it: N2 body, W1 faces, W2 lit top, slats. It is a chair, not a stool, because coin-a shows a chair back there; A asked for no invented furniture, B for the empty seat to read, so it is the same chair, completed. |
| A3 / B3 foam, window | Same window step and foam (N6 top) as coin-a, by the lock. |

## 3. Door (closed)

| Fix | Done |
|:-|:-|
| A1 lantern glow | The generator's lantern, which carried a pale painted halo, is replaced by a hand-drawn lantern (iron cap, four panes with the flame in the middle pair, iron base); only the bracket and hook are kept. The plaster round it is flat N6, the timbers W1/W2. The only light on the wall is a 2 px W4 column each side of the glass rows. No glow rings. |
| A2 / B1 frame light | The arch is rebuilt from a fixed run pattern (same on both shoulders). Arch top 1 px H5; hinge side 1 px H4, closed for 3 rows at each strap hinge; latch side H5 above the ring, H6 core with H5 outside below it; sill 2 px (H6 over H5). Short H4 rays (2 to 4 px) at the latch side only. Round 2's outer step is removed, so it is no longer a neon outline. Latch side and sill are the strongest. |
| B2 step spill | A stepped fan on the step's top face (H3, then H2), deeper under the latch side, fading within 8 px; three 2 px H4 rays from the sill; H2 on the step's front edge under the latch corner. |
| A3 window | The right-hand window's H5 panes stepped to H4 except beside the centre mullion; H6 to H5. |
| A4 / B3 cobbles | Below the step the cobbles are mode-filtered into flat stones (cool tones 3 x 5, warm reflections kept as vertical runs, clusters under 4 px merged). |
| A5 knocker (optional) | Not done. The horseshoe stays. |

## 4. Door-open

| Fix | Done |
|:-|:-|
| A1 swung-in leaf | The leaf is drawn swung in against the hinge side, 14 px wide (x 266 to 279), full height, its top following the arch and dropping toward the free edge: W2 planks with W1 seams, the two strap hinges as N2 bars, the grille as a dark square, an N1 hinge edge and an H4 free edge lit by the room. |
| A2 / B2 interior | The whole room is redrawn by hand in three values: back wall H3, ceiling, floor, bar front and shelves H2, silhouettes H1. Three patrons seated with their backs to the door (bare head, hood, hat), flat H1, H5 on the head tops and H4 on the shoulders (A's H4 rim, B's H5 top: both). Bottles as 3 x 5 H1 bodies with a neck and a 2 px H5 glint, on two straight H2 shelves (an H3 bottle on B's H3 wall would vanish, so the bottles are dark). Bar top a single H4 line. The stray object on the inner left jamb is gone with the old interior. |
| A3 / B2 chandelier | A clean Ink ring on two chains with four 2 x 3 flames (H5 top, H6 below), nothing round them. |
| A4 rebuilt from closed | door-open is built from the new closed frame; outside the patch it is identical (verified). |
| B1 flood | Step top H4 under the doorway (cracks H2/H3), an H5 lip on its front edge, tapering to H3/H2 to each side; the step front and the first two cobble rows remapped onto the H ramp in a widening trapezoid, each pixel keeping its place in the closed frame's value order, so the cobbles keep their shapes and their tops catch H4/H5. |
| B3 lit edges | H4 on the edge of the opening and an H3 band 2 px wide on the inner jamb faces; a 1 px H4 edge on the leaves and pot of each plant on the side that faces the door. |
| Clock | Kept, the only cool light point in the room. |

## 5. Road (dry) and 6. road-wet

| Fix | Done |
|:-|:-|
| A5.1 far layer (decision 1) | The static sky now holds only sky, clouds and the most distant ridge (the generator's tree removed from it). Field band, hedgerows, the nearer ridges and trees moved to the new scrolling far layer `bg_prologue-road-far_640x120` and `-far-wet`, tileable, drawn in code. |
| A5.2 / B5.3 horizontals | Ruts wander 2.6 to 3 px over about 100 px, pinch to nothing at 3 places on the far rut and 2 on the near where grass crosses; crown grass in islands of 20 to 80 px, spilling over the far rut lip in places; lit lips broken into islands; three wheel scuffs and a hoof-trodden patch. |
| A5.3 form | W3 lip on the far edge of each rut, W1 shadow along the near verge, stones fewer and larger (3 x 2 to 4 x 3, N4 body, N5 top, N3 underside) clumped near the verges, gravel in clusters. |
| A6.2 / B6.2 puddles | 6 puddles per tile, 12 to 38 px wide, 3 to 4 px tall: C2 body, C3 sky band, C1 rim; every other puddle has a 3 to 4 px H3/H4 glint on its far edge, the rest C4. No warm dots in the rut water. |
| A6.3 field wet | C1 sheen on the near crest of the wet far layer, C2 hedge tops. |
| B6.3 wet props | Optional wet variants of a waymarker, the signpost and the tree: wood and stone one step darker, a 1 px C4 sheen on every lit top. Also `fg_prologue-grass-wet` with a C2 sheen on the tall blade tips. |
| B8.1 lane (game layout) | For the game: walking the Newcomer and the arrival traveller 10 to 20 px lower, on the wet road where the window reflections sit, would put the reflections behind the feet. This is placement, not art; the evidence keeps the round 2 positions. |

## 7. Props

| Fix | Done |
|:-|:-|
| A7.1 / B7.1 / B6.1 far light (decision 2) | A small gabled farmhouse with a byre lean-to and chimney, 48 x 24, standing on an N2 ridge hump whose base merges into the far layer's crest. Unequal lit windows: a 2 x 2 H5 gable window, a 3 x 2 H6 over H5 window, and a 2 x 4 H4/H3 byre door slot. A low flat H1/H2 rim along the roof slopes; no dome, no glow band, no face. |
| A7.2 / B7.2 waymarkers (decision 3) | Second redraw this round: the first round 3 pass (14 to 20 px wide with cuts on the face) still read as headstones in the composite. Now ogham-type standing stones: 9 to 12 px at the foot, 5 to 7 at the top, 2.5 to 3 times as tall as wide, each leaning a different way, ending in a chipped off-centre point. The tally is cut into the lit left edge as notches that bite through the silhouette (a 2 px bite with a 2-row Ink cut stepping inward and down), so it reads as a notched post, not writing on a face. Five is four notches with a long Ink slash across them (upper right to lower left); seven is that gate and two more notches below a gap; three is three unevenly spaced notches; one is a single notch. Nothing else on the face, no rounded shoulders. 24 x 32 canvases as before. |
| A7.3 / B7.3 shrine | Niche enlarged (34 x 54 canvas, prop 36 x 55 with outline) and the three objects separated: a cup lying on its side (11 x 6 cylinder, W5 elliptical rim, Ink mouth), a die (4 x 6: two N7 top rows, N6 front, 2 x 2 Ink pip) rolled clear, and a candle stub with a soot wick and a drip. |
| A7.4 tree | 1 px N4 lit line along the upper side of the trunk and branches. |

## 8. Arrival traveller (decision 6)

| Fix | Done |
|:-|:-|
| A8.1 cloak moves | The hem swings opposite the leading leg each frame, the back corner flaring 1 to 2 px on contact and passing; head and hood lean 1 px forward on contact and down. |
| A8.2 / B8.3 scarf | Tail starts below the shoulder (rows 23 to 24), angled down, 2 px tapering to a 1 px point with no fork, length varying by frame, lifted on the up frame; W5/W4 with W4/W3 twist shading. Wrap at rows 22 to 23 with a knot end. |
| A8.3 / B8.2 values and rim | Cloak lifted to N4 body with an N5 lit plane on the top 2 to 4 rows, N3 folds and hem, Ink outline. W6 rim along the top and back edges; Hearthlight rim on the front (the side facing the windows when flipped): H5 at the shoulder, H4 down the leading edge. |
| A8.4 hood | Rounded peak with a front overhang and an open-fronted N1 face hollow (closed hollows read as an eye, earlier passes as a beak). |
| A8.5 idle | Single idle still (acceptable per A). |
| Stride | Planted foot 3 px per frame, 12 px per cycle, measured in the pixels (see Numbers above). |
| Contrast against the title wall (decision 6: 3:1) | Not met for the body: the wall behind is very dark (mean relative luminance 0.02 to 0.04), so a 3:1 body would need a light cloak against the brief. Measured: body median 1.56:1 (walk 0 and walk 2), 1.72:1 (idle), up from 1.40 in round 2. The pixel ring just inside the Ink outline, which carries the silhouette, is at 3:1 or more for 65% (walk 0, median 4.2:1), 71% (walk 2, median 5.5:1) and 47% (idle, median 2.7:1). |

## Known gaps

- Inn: the room and the crowd remain a quantised paint-over under the hand passes; only the story figures, the purse and the four faces are drawn by hand.
- Traveller body contrast as above.
- Door: the optional knocker is not done.
- The far layer's hedgerow trees are round dark crowns; at 2x a few sit in open field and may read as bushes rather than trees.
- Coin-a reframe is 1.25x, not the 1.5x A asked for.

## Process note

At the start of round 3 the evidence script was run once before its output folder had been changed from round 2 to round 3, which overwrote the round 2 evidence images in `critics/round2/`. They were regenerated from copies of the round 2 deliverables with the round 2 composite and evidence code; the build is deterministic, so they should match what the critics saw, but they are regenerated files. The critiques and `round2/changes.md` were not touched.
