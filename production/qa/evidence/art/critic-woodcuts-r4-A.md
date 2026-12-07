# Critic A: Tale-book woodcut plates, round 4

Date: 2026-12-07. Critic: A (art director). Rubric: art bible Appendix A, criteria 1 to 8 and 10
(stills, so criterion 9 is not scored). Ship rule: overall 8.0 or better, no criterion under 6.

Judged only from the files on disk and the round 4 evidence in
`production/qa/evidence/art/tale-book/round4/` (1x and 4x sheets, in-book captures at 3x, the
eight-plate set sheet at 2x). No notes, generator scripts or earlier verdicts were read.

## Verdict

| Plate | 1 Pal | 2 Read | 3 Tech | 4 Line | 5 Clean | 6 Light | 7 Value | 8 Set | 10 World | Overall | Ship |
|:-|-:|-:|-:|-:|-:|-:|-:|-:|-:|-:|:-|
| rat-court | 8 | 7 | 8 | 6 | 5 | 6 | 7 | 5 | 7 | **6.6** | No |
| coalhand-lantern | 8 | 6 | 8 | 6 | 7 | 6 | 7 | 5 | 7 | **6.7** | No |
| missing-brewer | 8 | 7 | 8 | 7 | 5 | 7 | 7 | 5 | 8 | **6.9** | No |

None ships. All three are under 8.0; rat-court and missing-brewer each have a criterion under 6
(pixel cleanliness), and all three score 5 on set consistency. They are a real improvement in
legibility over "mushy": each has one clear subject and a clear focal point. The problem now is
the opposite one: they have been redrawn as a different kind of print from the five approved
siblings.

## Measurements (Python + PIL, scratch in /tmp/criticA4/)

| Measure | rat-court | coalhand-lantern | missing-brewer | Five siblings (range) |
|:-|-:|-:|-:|-:|
| Size, mode | 224 x 124 RGBA | 224 x 124 RGBA | 224 x 124 RGBA | 224 x 124 RGBA |
| Alpha values | 0, 255 only | 0, 255 only | 0, 255 only | 0, 255 only |
| Colours | W1, W2, W3 | W1, W2, W3 | W1, W2, W3 | W1, W2, W3 |
| Pixel share W1 / W2 / W3 | 61 / 23 / 16 % | 72 / 15 / 13 % | 32 / 43 / 24 % | W1 77 to 92 % of ink |
| Opaque (ink) coverage | 88.2 % | 89.7 % | 91.3 % | 59.6 to 67.1 % |
| Bare paper inside the rule | 10.5 % | 8.8 % | 7.0 % | 31.8 to 37.7 % |
| Orphans (no same-colour 8-neighbour) | 87 | 8 | 68 | 0 |
| Same-colour clusters of 1 to 2 px | 158 | 42 | 329 (mostly the checker dither) | not measured, 0 orphans |
| One-pixel paper holes | 4 | 3 | 0 | |
| Ruled frame (outer line, paper gap, inner line) | matches | matches | matches | matches |

Automated palette check: pass for all three (three oak inks from the master palette, binary
alpha, no off-palette pixels).

## Plate 1: The Rat Court's Wager (`ui_tale-vignette_rat-court_224x124.png`)

1. **Palette discipline: 8.** Exactly the set's three inks, binary alpha. W1 for mass, W2 and W3
   for hatching in order. Nothing wasted, nothing more to earn on three inks.
2. **Silhouette and readability: 7.** At 1x the crowned figure on a crate throne with a sceptre
   reads at once, and the audience reads as rats. Weak points: the crown's three prongs sit
   directly on the ears so the head reads as horned (owl or cat) before it reads as a rat; the
   snout is a 1 px sliver that vanishes at 1x; the rats in the lower band lose their backs into
   the W2 floor hatching.
3. **Scale, grid and technical fit: 8.** Correct canvas, name, frame and binary alpha. Four
   one-pixel paper holes inside ink masses.
4. **Outline and line quality: 6.** The halo and floor are built from full-width horizontal
   rules whose ends step irregularly (runs of 3, 1, 4, 2), which is the "parallel stair-step
   shading lines" banding 8.2 forbids. The crown and head outline step inconsistently.
5. **Pixel cleanliness: 5.** 87 orphans, against 0 on every sibling. They cluster in: the dotted
   fur rims on the rat backs (x 7 to 49 and x 173 to 219, y 83 to 103: 55 pixels), the lower
   rats (x 63 to 93 and x 135 to 161, y 98 to 107: 25), and single W2 pixels along the king's
   outline (x 93 to 121, y 21 to 46). More than "a few".
6. **Light, form and material: 6.** The light is a back-lit disc behind the king rather than the
   top key of 4.6.1, and the disc is a painted glow made of graded rules (4.6.5). The king is a
   flat silhouette with a hatched belly; the crates have plank lines but no lit top. The candles
   sit inside round medallions that read as badges, not flames.
7. **Value hierarchy in context: 7.** The eye goes to the king first, which is right. In the book
   capture the plate is a near-solid dark rectangle on the parchment, much heavier than the type
   and the siblings.
8. **Style and set consistency: 5.** See the set note below: full bleed to the rule, 88 % ink,
   ruled-line hatching instead of gouge strokes, no paper breathing at the edges.
10. **Originality and world fit: 7.** Crowned rat on a throne of crates fits the Tale and the
    Cellars' squat rectangles. The crowned rat king is a familiar trope; nothing here hints at
    the wager itself (no stake, die, coin or ledger on the crates).

**Overall 6.6. Does not ship.**

## Plate 2: Hal Coalhand, Lantern-Keeper (`ui_tale-vignette_coalhand-lantern_224x124.png`)

1. **Palette discipline: 8.** Correct three inks, binary alpha.
2. **Silhouette and readability: 6.** A figure raising a lantern reads. The hammer on the
   shoulder, the one trait that ties Hal to Brenna (Section 3: "broad, hammer on shoulder"), reads
   at 1x as a second head or a top hat. W2 rules run straight through the torso, so the body
   half-dissolves into the background hatching and the silhouette loses its edge on the lit side.
3. **Scale, grid and technical fit: 8.** Correct canvas, frame, name, binary alpha. Three
   one-pixel paper holes.
4. **Outline and line quality: 6.** The radiating rays are the best linework of the three
   plates. The halo edge is stair-stepped banding again, and the figure's shoulder and arm
   outline steps irregularly (2, 1, 3, 1 runs) where it meets the disc.
5. **Pixel cleanliness: 7.** Only 8 orphans (x 99 to 100, y 4 to 30 in the rays; x 114, 122,
   149, 178 singles). Clean by comparison, but the ragged ends of the horizontal rules leave many
   one-pixel tips.
6. **Light, form and material: 6.** The lantern is a motivated source, good. But the figure has
   no paper rim facing the light, so there is no form, and the light is again a painted disc
   behind him rather than light falling from the lantern on to him and the water.
7. **Value hierarchy in context: 7.** The lantern is the focal point. The bright disc is larger
   and brighter than the lantern it belongs to, so it competes.
8. **Style and set consistency: 5.** Same technique drift as the set note. It is also the third
   bright-disc-behind-the-subject composition in three plates.
10. **Originality and world fit: 7.** Tall pillars and reflections belong to the Cistern (Section
    3: tall arches and long verticals). The "deepest pool" does not read: the floor looks like
    paving under dashes rather than water he is standing in or over. The raised, triumphant pose
    contradicts "lost, and became its Lantern-Keeper"; the Tale is melancholy (Section 2, Act 2).

**Overall 6.7. Does not ship.**

## Plate 3: The Missing Brewer (`ui_tale-vignette_missing-brewer_224x124.png`)

1. **Palette discipline: 8.** Correct three inks. It is the only plate where W2 dominates
   (43 %), which makes it a mid-value plate unlike every other in the set, but it is not an
   order fault.
2. **Silhouette and readability: 7.** Barrels, the empty stool in its pool of light and the
   lantern read at 1x. The stool is the subject but is only about 12 px tall. The arch to the
   right, a dark oval with a W3 ring broken at the foot, reads as a mirror before it reads as a
   way below. The object on the wall (striped, peaked) and the item beside the stool (box with a
   round end) are not identifiable at 1x.
3. **Scale, grid and technical fit: 8.** Correct canvas, frame, name, binary alpha.
4. **Outline and line quality: 7.** Barrel hoops and staves are the cleanest curves of the round;
   the floor diagonals are even. The light cone's sides step as banding, and the stool top is a
   lumpy ellipse.
5. **Pixel cleanliness: 5.** 68 orphans: the brick mortar joints survive as dotted W1 columns
   inside the light cone (x 80, 91, 102, 113, 124, 135, y 36 to 84: about 50 pixels), plus
   singles scattered across the floor (x 37 to 73, y 76 to 115). The checkerboard dither under the
   stool (about x 78 to 112, y 105 to 110) is 1 px clusters; dithering is not a woodcut mark and
   breaks the "clusters 2 px or larger" bar.
6. **Light, form and material: 7.** The best lighting of the three: the hanging lantern is a top
   key, the cone falls downward, and the pool on the floor is where it should be. The halo round
   the lantern is still a painted glow, and the barrels are W2 shapes with W1 lines rather than
   three tones.
7. **Value hierarchy in context: 7.** The eye goes to the stool in the pool. The wall's W2
   field is the busiest area of the plate and is the same weight as the subject.
8. **Style and set consistency: 5.** Set note below. The regular brick grid is the most
   mechanical surface in the set.
10. **Originality and world fit: 8.** The empty stool lit like a vacant chair, the barrels, the
    dark arch going below and a fallen object beside the stool tell the Tale without a figure.
    That is the right instinct and the strongest storytelling of the three.

**Overall 6.9. Does not ship.**

## Set note (criterion 8, all three)

Seen together on `sheet_all_vignettes_2x.png`, the five approved plates are irregular dark ink
masses cut from bare paper: about a third of the area inside the rule is paper, the image breathes
out to a torn, gouged edge, and tone comes from short cut strokes that follow form. The three new
plates fill the rule edge to edge (7 to 11 % paper), build tone from long ruled horizontal lines,
and each centres a bright geometric disc. They read as a linocut-poster or screen-print series
dropped into a woodcut book. A player turning pages will see two artists.

## Fixes, in order of impact

1. **Open the paper (all three).** Stop the ink at an irregular gouged vignette edge inside the
   rule, as the siblings do. Target 30 to 38 % bare paper inside the rule and 60 to 67 % total
   ink. Let the outer third of each plate fall to paper rather than to W1.
2. **Replace ruled hatching with cut strokes (all three).** No full-width horizontal rules.
   Tone with short gouge marks, 2 to 6 px long, that follow the form (round the barrel, down the
   pillar, along the rat's back). This also clears the 8.2 banding at the halo and cone edges.
3. **Drop the painted discs (all three, 4.6.5).** Light is paper left uncut, not a graded halo.
   Keep at most one plate in the set with a halo motif; let the lantern in Coalhand and the
   hanging lamp in Brewer light their surroundings by what they leave white.
4. **Clean the orphans to 0.** Rat-court: the dotted fur rims (x 7 to 49 and 173 to 219, y 83 to
   103) and the W2 singles on the king's outline (x 93 to 121, y 21 to 46). Brewer: the mortar dots
   in the cone (x 80 to 135, y 36 to 84) and the floor singles; remove the checker dither under
   the stool and use a solid W1 shadow shape. Fill the 4 and 3 one-pixel paper holes in
   rat-court and coalhand.
5. **Rat-court: make it a rat and make it a wager.** Separate crown from ears by at least 1 px of
   paper and give the head a long wedge snout of 3 px or more; show a tail curling off the
   throne. Give the audience solid W1 backs with a paper rim on top so they do not dissolve.
   Put one wager object on the crates (a die or a stake of coins).
6. **Coalhand: make him a smith in water, grieving.** Draw the hammer head clearly as a block on
   a haft across the shoulder, separated from the head by paper. Keep the torso solid W1 with a
   1 px paper rim on the lantern side. Put him knee-deep: break his legs with water lines and
   mirror the lantern in the water below. Lower the arm or bow the head so the pose reads as
   vigil, not triumph.
7. **Brewer: clarify the secondary props.** Make the arch read as a doorway (square sill,
   steps going down into dark) not an oval. Make the item by the stool a plain tipped tankard or
   tap mallet and the wall object a hung apron with ties, or cut them. Enlarge the stool to
   about 16 px so the subject holds at 1x. Lighten the brick field to W1 joints on paper so the
   stool, not the wall, carries the mid-values.

Re-measure after clean-up: ink coverage, paper share, orphans 0, and a fresh set sheet beside the
five siblings.
