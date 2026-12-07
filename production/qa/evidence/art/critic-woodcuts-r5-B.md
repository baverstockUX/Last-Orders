# Critic B: tale-book woodcuts, round 5

Reviewer: Critic B (senior pixel artist and player-experience reviewer)
Date: 2026-12-07
Scope: the three hand-drawn plates only. The five processed plates were seen for set consistency and are not scored.

Sources: `design/art/art-bible.md` sections 2, 3, 4.1 to 4.6, 7, 8.2 and Appendix A; the three PNGs in `assets/art/ui/tale_book/`; the round 5 evidence in `production/qa/evidence/art/tale-book/round5/`. Measurements were taken with PIL (scratch in `/tmp/criticB5/`).

## Measurements (all eight plates)

| Plate | Canvas | Inks used | Alpha | 8-isolated orphans | 1 px components | Ink cover inside frame | W3 share |
|:-|:-|:-|:-|:-|:-|:-|:-|
| rat-court (hand) | 224 x 124 | W1, W2, W3 | 0 / 255 | 0 | 40 | 58% | 5.0% |
| coalhand-lantern (hand) | 224 x 124 | W1, W2, W3 | 0 / 255 | 0 | 10 | 67% | 1.8% |
| missing-brewer (hand) | 224 x 124 | W1, W2, W3 | 0 / 255 | 0 | 41 | 57% | 9.4% |
| five processed plates | 224 x 124 | W1, W2, W3 | 0 / 255 | 0 | 111 to 303 | 61% to 69% | 3.8% to 8.4% |

All three pass the technical basics: exact canvas, three oak inks on bare (transparent) paper, binary alpha, the same two-line ruled frame and chamfered corner pixels as the other five, and no orphans. The hand plates are cleaner at pixel level than the processed ones. Their weakness is storytelling detail and set fit, not technique.

Horizontal dash hatching on the hand plates clusters at 3 to 6 px runs (rat-court especially). The same dash is used for light haloes, water, stone and brick, so in Rat Court and Coalhand the "light" behind the figure reads as a brick wall.

## Scores

| # | Criterion | Rat Court | Coalhand Lantern | Missing Brewer |
|:-|:-|:-:|:-:|:-:|
| 1 | Palette discipline | 8 | 7 | 8 |
| 2 | Silhouette and readability | 6 | 7 | 7 |
| 3 | Scale, grid and technical fit | 8 | 8 | 8 |
| 4 | Outline and line quality | 7 | 7 | 8 |
| 5 | Pixel cleanliness | 8 | 8 | 7 |
| 6 | Light, form and material | 6 | 6 | 8 |
| 7 | Value hierarchy in context | 7 | 7 | 7 |
| 8 | Style and set consistency | 6 | 6 | 8 |
| 10 | Originality and world fit | 7 | 7 | 8 |
| | **Overall (mean of 9)** | **7.0** | **7.0** | **7.7** |
| | **Verdict** | Return | Return | Return (close) |

No criterion is under 6, but none of the three reaches 8.0, so none ships from this critic this round.

## The Rat Court's Wager (7.0)

**At a glance (1x, on the page):** a crowned figure on a stepped dais in a spotlight, four dark shapes below. "Someone crowned, holding court" lands. "Rat" does not: the king has a long snout but no ear, eye or tail that survives at 1x, so at 1x in the book it reads as a crowned bird or a hooded beak-mask. The court rats are four blobs with a single upright point each; the middle two read as shark fins, the left one as a rabbit. Nothing shows the wager.

- **1 Palette (8).** Correct inks; W3 on the crates is the best material work in the plate.
- **2 Readability (6).** Rat-ness is the dominant trait (Section 3: rats are "low horizontal blobs in a pack") and it is the weak point. No tails anywhere.
- **3 Technical (8).** Clean; the left dark mass runs into the inner rule for 22 rows where the processed plates keep a paper gutter, which is a style choice, not a fault.
- **4 Line (7).** The king's tail is a 1 px diagonal hairline from his hip to the left candle; at 1x it reads as a crack or a stray line. The candles are 1 px sticks. The W2 rim on the rats breaks into fragments along their backs.
- **5 Cleanliness (8).** No orphans; clusters deliberate.
- **6 Light and form (6).** The halo says backlight, yet the king carries a W2 rim and dash modelling on his right side only, and the two candles flanking the dais are unlit. The king is a flat W1 cut-out with no form.
- **7 Value (7).** King against halo is the strongest read; the rats sit on a dash floor of the same weight as the halo, so the lower third is busy and the court competes with itself.
- **8 Set (6).** Beside the processed plates (rich tonal modelling, stonework, figures with folds) this is a flat poster: big W1 masses, one hatch texture. Recognisably the same book, but the detail level drifts.
- **10 World fit (7).** Cellar crates, crown and sceptre fit Act 1; no detail hints at the wager or the House.

**Fixes:**
1. Make the king a rat: one rounded ear poking out beside the crown (3 to 4 px), a single paper-coloured eye pixel pair, and a thick tail (2 px tapering to 1) curling down the front of the dais, replacing the hairline.
2. Redraw the court rats as low horizontal ovals with a rounded ear, a pointed snout and a 1 to 2 px curved tail each, all facing the throne. Kill the tall central point that makes them read as fins.
3. Show the wager: turn the unexplained paper square by the sceptre into a die (paper with W1 pips) or put a small stack of coins on the top step.
4. Light the candles (a 2 to 3 px paper flame with a W3 core) and drop the king's side rim; keep him a pure backlit silhouette, or move the halo so the candles are its source.
5. Change the halo hatching from horizontal bricks to radiating or concentric strokes so it reads as light, not masonry.

## Coalhand's Lantern (7.0)

**At a glance:** the strongest single read of the three. A man waist-deep in water, one arm out holding a lantern, under a great arch: "a keeper with a lantern in a flooded place" lands at 1x on the sheet. What fails is the tale's own first line, "a lantern burns": the lantern is not the light. The bright field is centred on his head, and the lantern's paper interior sits against a paper-dashed ground so it does not glow. The raised hammer, held by a 1 px handle that enters his side with no arm or hand, reads as a placard on a pole; "smith" is not obvious.

- **1 Palette (7).** Correct inks, but W3 covers only 1.8% of the plate: water, stone and figure are all W1 and W2, so there is no lit top tone where the lantern should throw it.
- **2 Readability (7).** Figure and lantern excellent; the hammer and the smith are not.
- **3 Technical (8).** Clean.
- **4 Line (7).** Lantern cage is crisp. Hammer handle floats; the arch on the right is good, the left mass is a featureless blob.
- **5 Cleanliness (8).** Fewest singletons of all eight plates (10).
- **6 Light and form (6).** Lighting logic contradicts the story: backlight from an unseen source behind his head, a 1 px W2 rim on his right edge only, and a lantern that emits nothing apart from a nice paper reflection column in the water below it.
- **7 Value (7).** The eye goes to the figure first, which is right, but it should go to the lantern first and the figure second.
- **8 Set (6).** The flattest of the eight: 46% solid W1 and almost no interior modelling. It sits beside Dealer's Shadow comfortably but looks unfinished next to Drowned Choir, its Act 2 sibling.
- **10 World fit (7).** Tall arch and water fit the Cistern shape language (Section 3) and the mood row; nothing hints at the sister or the "way out" he wagered for.

**Fixes:**
1. Make the lantern the light: centre the bright field on the lantern, darken the area immediately behind his head to W2 hatch, and give the lantern 4 to 6 short radiating paper strokes. The lantern should be the brightest, most isolated paper in the plate.
2. Put the hammer in a hand: draw the second arm (or a fist) gripping the haft, thicken the haft to 2 px, and rest the hammer on his shoulder (the Coalhand family trait from Section 3: "hammer on shoulder"). Add a leather apron edge at the waterline to say "smith".
3. Use W3 where the lantern lights: the top of his shoulder and arm nearest the lantern, the ripples around his waist, and the inner face of the arch.
4. Model the left wall: one or two arch ribs or a pillar in W2 so the Cistern reads as built stone, not a cave.
5. One story detail: a far, faint doorway or stair in the distant arch (the way out), or a small second figure reflected in the water.

## The Missing Brewer (7.7)

**At a glance:** the best-composed plate. A cellar with stacked casks, a dark arched stair going down, and an empty three-legged stool alone in a pool of light, with a small carrier left beside it. "Someone was here and is gone" reads at 1x on the page. The one beat missing is the cask he went to tap.

- **1 Palette (8).** The best use of the three inks: W3 on cask faces and the lit wall, W2 for shadow, W1 for joints.
- **2 Readability (7).** Stool, casks and doorway read; the stool is about 30 x 27 px but drawn in 1 to 2 px lines with a paper seat, so at 1x it is lighter than the wall behind it and slightly lost.
- **3 Technical (8).** Clean.
- **4 Line (8).** Cask ellipses step evenly, the arch is clean, stool legs are 2 px with consistent diagonal steps.
- **5 Cleanliness (7).** 41 single-pixel components, mostly in the mottled W2/W3 brick at the top left above the casks, where the hatch turns to speckle.
- **6 Light and form (8).** Coherent: a floor pool, a stool shadow falling below, a wall that falls off to dark at the edges, casks lit from the front.
- **7 Value (7).** The brick wall carries W1 joints and W2/W3 dashes at nearly the stool's contrast, so the wall competes with the focal object. The dark doorway pulls the eye well.
- **8 Set (8).** Density and texture match the processed plates most closely of the three.
- **10 World fit (8).** Flagon cellar, casks, the empty stool straight from the tale line, a stair into the dark.

**Fixes:**
1. Give the stool weight: fill the seat with W3 and a W2 underside, and quieten the wall within about 16 px of the stool (fewer joints, W2 only) so the stool is the highest-contrast object.
2. Add the cask he came to tap: a spigot and a mallet on the floor or a tap knocked into the lowest cask, ideally with a small W2 puddle under it.
3. Clean the speckled brick at the top left into regular 3 to 5 px dashes like the rest of the wall.
4. Optional story beat: a single trail of footprints or a dropped tankard leading to the stair.

## Top fixes across the three

1. **Coalhand: make the lantern burn.** Move the light onto the lantern and darken behind his head. This is the tale's first sentence and the plate currently contradicts it.
2. **Rat Court: make the rats rats.** Ears, eyes and tails on the king and the court; remove the fin shapes.
3. **Rat Court and Coalhand: stop the light reading as brickwork.** Radiating or concentric strokes for haloes; keep horizontal dashes for water and masonry.
4. **Rat Court and Coalhand: lift them to the set's detail level.** Interior modelling with W3 on lit planes, built stone on the dark masses; both are currently flat posters next to the processed five.
5. **Missing Brewer: weight the stool and add the tap.** Two small changes that take it past 8.

The hand plates are technically the cleanest in the set. With these fixes I expect Missing Brewer at 8.3 or better and the other two at 8.0 to 8.2.
