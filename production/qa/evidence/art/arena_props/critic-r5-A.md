# Boss-arena props, round 5: critic A

Lens: art director. Rubric: art bible Appendix A, read with sections 3, 4 (4.1, 4.4 to 4.6), 6 and 8.2. Ship rule: overall 8.0 or better, no criterion below 6, palette check passed (metrics.md: 0 off-palette, binary alpha for all five).

Method: every strip cut into frames and viewed at 3x and 4x nearest neighbour over an N3 ground (/tmp/r5a), against the shipped arena_cask and arena_die; in-game 2x screenshots cellar_p1, cellar_p2, basin_p1, basin_p3, ring_p1, ring_p3 viewed whole and cropped (wreck pile, toppled pulpit, chip stack in flight). Chip-rain floor ring ignored (code-drawn). Earlier critiques used as background only.

## arena_cask_fall

| # | Criterion | Score | Note |
|:-|:-|-:|:-|
| 1 | Palette discipline | 8 | M ramp, oak and iron in order, F3 rim only on the hazard frames as 4.3 asks. |
| 2 | Silhouette and readability | 8 | Falling cask and the burst read at 1x; burst frame 1 slosh is a low lumpy smear rather than a crown. |
| 3 | Scale, grid and technical fit | 8 | Cell, anchor, bottom row 55 in every burst and shadow frame. |
| 4 | Outline and line quality | 7 | Slosh outline in burst frames 0 and 1 wobbles in uneven runs; the "jagged crown" is not jagged, it is bumpy. |
| 5 | Pixel cleanliness | 8 | 8 orphans across burst, droplets are deliberate 2 x 2 clusters. |
| 6 | Light, form and material | 7 | The ale reads as cream or parchment (flat W5/W6 with one lone N8 fleck), not liquid; no underside shadow. The iron hoop in frames 1 and 2 is a dark N4/N5 ring that vanishes on the N3 ground. |
| 7 | Value hierarchy in context | 8 | Hazard rim pops in cellar_p1; the shadow telegraph is unmissable. |
| 8 | Style and set consistency | 8 | Same cask, netting and hoops as shipped arena_cask. |
| 9 | Animation | 8 | Contact frame, staves on arcs, hoop rolls then lies flat, hold; shadow grows cleanly. |
| 10 | Originality and world fit | 8 | A cellar cask bursting into an ale pool belongs to Act 1. |

**Overall 7.8. Does not ship.**

Fixes:
1. Redraw the burst frame 0 and 1 slosh as a real crown: 3 to 4 upward points with rounded tips, a W3 underside row and a W5 body, keep the F3 rim outside it; drop the lone N8 fleck or make it a 2 px glint.
2. Lift the flying hoop to an N6 body with an N7 top edge inside its Ink so it reads against dark brick in frames 1 to 3.
3. Give the settled pool (frames 3 to 5) one darker W3 band along its lower edge so it reads as wet, not a plank.

## arena_shelf

| # | Criterion | Score | Note |
|:-|:-|-:|:-|
| 1 | Palette discipline | 8 | Oak plank, N iron brackets, L and F bottle glass; one accent ramp. |
| 2 | Silhouette and readability | 8 | Shelf, braces and stock read at 1x; the bow and the V break are clear. |
| 3 | Scale, grid and technical fit | 8 | Anchor [0, 14], lip on row 14, pile row 61 lands on the floor in cellar_p2 with no float. |
| 4 | Outline and line quality | 8 | Bow steps in consistent runs; no Ink on the walking plank, as the tile rule asks. |
| 5 | Pixel cleanliness | 8 | 0 orphans; dust motes are 1 x 1 palette particles as 6 allows. |
| 6 | Light, form and material | 7 | Break frame 4 drops the lit lip and edge tone on both steep halves: flat W3 slabs that look unfinished beside frames 0 to 3. The wreck pile planks in N3/N4 read as charred logs or pipes, not oak. |
| 7 | Value hierarchy in context | 8 | Shelf sits under the boss in cellar_p1; the wreck sits low and quiet in cellar_p2. |
| 8 | Style and set consistency | 8 | Matches the Act 1 plank tiles and tavern stock props. |
| 9 | Animation | 8 | Stepped creak, crack and dust, nine-frame break with the stock tumbling; frame 5 to 6 is a big jump but the tween covers it. |
| 10 | Originality and world fit | 8 | The cellar store shelf coming down is right for the Warden's arena. |

**Overall 7.9. Does not ship.**

Fixes:
1. Break frame 4: keep a 1 px W5 lit edge on the top of each steep half and a W2 underside row, so the planks keep their form through the fall.
2. Wreck pile (frames 6 to 8): keep it dark as the note asks, but draw the planks in W1/W2 with a W3 grain row and broken ends, so they stay oak; at present they read as grey logs.
3. Note for the record: the pile kegs are upright, not "on their sides" as sprite.json says; either tip one or correct the note.

## arena_bell

| # | Criterion | Score | Note |
|:-|:-|-:|:-|
| 1 | Palette discipline | 8 | T ramp in order, moss tuft and plaque in their own ramps. |
| 2 | Silhouette and readability | 9 | A bell at any size; toll and recharge states read from shape and ring alone. |
| 3 | Scale, grid and technical fit | 8 | Cell 84 x 70, hook at [42, 0], rings 2 px clear. |
| 4 | Outline and line quality | 8 | Clean Ink outline; the recharge dashed ring has uneven dash lengths. |
| 5 | Pixel cleanliness | 8 | Near-zero orphans; the 1 px drip under the lip in idle frames 2 to 5 is a permitted particle. |
| 6 | Light, form and material | 8 | Top key, waist shadow, a clean highlight streak; recharge bands light from the lip up as specified. |
| 7 | Value hierarchy in context | 8 | Two bells read clearly in basin_p1 against the cistern wall without competing with the boss. |
| 8 | Style and set consistency | 8 | Sits with the Act 2 sets and the Choirmaster. |
| 9 | Animation | 8 | Toll 6 x 60 ms with a strike flash, recharge stepped by the game; the N8 flash frame loses all interior form, which is acceptable for 60 ms. |
| 10 | Originality and world fit | 8 | Drowned choir bell with moss and a note plaque fits the Tale. |

**Overall 8.1. Ships.** Optional polish: even out the recharge dash lengths (for example 3 on, 2 off) so the ring draws in cleanly.

## arena_pulpit

| # | Criterion | Score | Note |
|:-|:-|-:|:-|
| 1 | Palette discipline | 7 | The drum is N4 to N6 mauve-grey stone with N3 shadows: Act 1 temperature in an Act 2 arena, where 4.4 asks for C/T shadows pushed to the cold extreme. Only the base and water are teal. |
| 2 | Silhouette and readability | 8 | Drum, lectern, hymnal and stair read at 1x and in basin_p1. |
| 3 | Scale, grid and technical fit | 8 | Cell, anchor and bottom row 95 hold in all frames; stair stays standing. |
| 4 | Outline and line quality | 6 | Topple frames 3 to 6 look machine-rotated: stepped, uneven edges on the drum sides, cornice and arches, irregular runs, doubled corners at the tilted top. |
| 5 | Pixel cleanliness | 7 | 21 orphans in idle; rotation leaves broken clusters in the arch windows and roundel in frames 4 to 6. |
| 6 | Light, form and material | 7 | Baked lighting rotates with the drum, so at 45 degrees the lit face points up and right, against 4.6.1. Stone and wet base are differentiated. |
| 7 | Value hierarchy in context | 8 | Sits under the boss in basin_p1 as intended; the sunk wreck is quiet under the water in basin_p3. |
| 8 | Style and set consistency | 7 | The upright form matches the set; the rotated frames lose the hand-cleaned feel of arena_die and the tavern props. |
| 9 | Animation | 8 | Crack, tip, contact with spray, break-up, sink and hold; timing is good. |
| 10 | Originality and world fit | 8 | A choir pulpit with hymnal, moss and stair is right for the Drowned Choirmaster. |

**Overall 7.4. Does not ship.**

Fixes:
1. Hand-clean topple frames 3 to 6: redraw the drum edges, cornice and arches at the tilt with consistent runs (1, 2, 3 steps), no doubled corners, and rebuild the arch windows and roundel as whole clusters.
2. Re-light the tilted frames from the top: the face turning upward gets the light, the underside of the drum stays in shadow in every frame.
3. Shift the drum stone to the cold side: C2/C3 or T-ramp shadows with N5/N6 lights, so it carries the cistern temperature like the bell.
4. Clean the 21 idle orphans (moss and drip edges).

## arena_chips

| # | Criterion | Score | Note |
|:-|:-|-:|:-|
| 1 | Palette discipline | 8 | V ramp chips, one F chip, N cap, F3 hazard rim on fall and contact as 4.3 asks. |
| 2 | Silhouette and readability | 8 | Stack reads at 1x; in ring_p3 it is small against magenta curtains but the rim and speed lines carry it. |
| 3 | Scale, grid and technical fit | 8 | Cell, anchor, bottom row 55 on burst frames; fall now two frames as asked. |
| 4 | Outline and line quality | 8 | Clean Ink, consistent chip edges. |
| 5 | Pixel cleanliness | 7 | Single-pixel N7 and V flecks on every chip edge and on the cap read as noise rather than edge spots; flying chips in frames 2 to 4 are 1 px tall slivers. |
| 6 | Light, form and material | 7 | Each chip repeats the same two-tone band, so the stack reads as horizontal banding (8.2), with no darker underside or lighter top to give the cylinder a top key. |
| 7 | Value hierarchy in context | 8 | Hazard rim and the N8 contact puff pop in ring_p3. |
| 8 | Style and set consistency | 8 | Sits with arena_die and the Act 3 palette. |
| 9 | Animation | 8 | Stretch fall, contact, squash, scatter, settled pile. |
| 10 | Originality and world fit | 8 | Chip rain from the gallery belongs to the Croupier's ring. |

**Overall 7.8. Does not ship.**

Fixes:
1. Replace the per-chip single-pixel flecks with 2 px edge spots (classic chip inserts) placed on alternating chips, and clean the cap noise to a flat N7 top with one N8 highlight cluster.
2. Shade the stack as one cylinder: darker V tones on the lowest chips and the right side, lighter on the upper chips, so the bands do not repeat identically.
3. Make the flying chips in burst frames 2 to 4 at least 2 px tall (a tilted chip shows its face) so they read as chips, not specks.

## Summary

| Prop | Overall | Lowest | Verdict |
|:-|-:|-:|:-|
| arena_cask_fall | 7.8 | 7 | Not yet |
| arena_shelf | 7.9 | 7 | Not yet |
| arena_bell | 8.1 | 8 | Ships |
| arena_pulpit | 7.4 | 6 | Not yet |
| arena_chips | 7.8 | 7 | Not yet |
