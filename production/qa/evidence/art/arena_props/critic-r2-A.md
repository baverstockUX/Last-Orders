# Boss-arena props: critic round 2, critic A (art-director lens)

Date: 2026-12-07. Scored against `design/art/art-bible.md` Appendix A, with sections 3, 4, 6 and 8.2, and `design/gdd/boss-arenas.md`. Every set is animated, so all ten criteria count and the overall is the mean of ten.

What I looked at: the strips, cropped to 3x and 4x over act-toned grounds (Act 1 mauve, Act 2 teal, Act 3 velvet); the six `mock_*_1x.png` composites with the 48 px hero; `contact_sheet_2x.png`; and `metrics.md`. For calibration I used `assets/art/props/tavern/prop_tavern-kegs_116x66.png` and the Act 1 plank and floor tiles in the mocks. The chip-rain floor ring colour is a runtime effect, so I have left it out of scope.

**Automated palette check: all seven pass** (0 off-palette pixels, binary alpha, one accent ramp each).

## Summary

| Set | Overall | Lowest criterion | Ships? |
|:-|-:|:-|:-|
| arena_cask | 7.9 | 7 (light and form) | No (0.1 short) |
| arena_cask_fall | 7.1 | 6 (value: the shadow tell) | No |
| arena_shelf | 7.3 | 6 (line quality of the sag) | No |
| arena_bell | 7.6 | 6 (light: banding) | No |
| arena_pulpit | 7.4 | 7 | No |
| arena_die | 7.4 | 6 (light: banded front face) | No |
| arena_chips | 7.4 | 6 (light: striped stack) | No |

No set ships. Round 2 is a clear step up in cleanliness: orphans are close to 0, the cask now pivots about its hook, and the cask has a rearm strip. All seven are now as clean as the tavern props or cleaner. What holds them back now is form: banded shading (bell, die, chips), the hazard telegraphs, and a few readability slips.

## arena_cask (hanging cask: idle, creak, spent, rearm)

| # | Criterion | Score | Note |
|:-|:-|-:|:-|
| 1 | Palette discipline | 8 | Oak on W, rope on Honey, hoops on N; M is used lightly. Hue-shifted, nothing out of place. |
| 2 | Silhouette and readability | 8 | A barrel in a rope cradle under a hook reads at 1x in the mock. The rope angle sells the creak. |
| 3 | Scale, grid, technical fit | 8 | 32x56, hook anchor [16, 0], top row 0 in every frame. Rearm lowers from the mount as R2 asks. |
| 4 | Outline and line quality | 8 | Clean Ink outline. The cradle rope's diagonals step evenly. |
| 5 | Pixel cleanliness | 8 | 0 orphans. The creak dust specks are deliberate. |
| 6 | Light, form and material | 7 | The staves are flat vertical stripes with no curvature to the belly. The N6 hoops are one flat tone with no top highlight, so steel and wood differ in hue only. |
| 7 | Value hierarchy in context | 8 | It pops against the Act 1 wall without competing with the Warden. |
| 8 | Style and set consistency | 8 | It sits well beside the tavern kegs and is crisper than them. |
| 9 | Animation | 8 | A true pendulum about the hook. Creak is 4 x 150 ms = 0.6 s, which matches the GDD warning. The 6-frame rearm descent is clear. |
| 10 | Originality and world fit | 8 | It belongs to the cellar. No Tale detail. |
| | **Overall** | **7.9** | |

Top fixes:
1. Give the hoops a 1 px N7 top highlight and an N4 underside, so steel reads as steel against the oak.
2. Curve the stave shading: put a lighter W4 column off-centre towards the top key, and darken W1 at the base and both flanks of the belly, so the barrel reads round rather than striped.

## arena_cask_fall (fall, burst, shadow)

| # | Criterion | Score | Note |
|:-|:-|-:|:-|
| 1 | Palette discipline | 8 | The F3 rim is on the contact frames only, exactly as 4.3 asks for a hazard. |
| 2 | Silhouette and readability | 7 | The squash on contact and the 8-ray burst read. The fall frame is just the hanging cask with speed lines. |
| 3 | Scale, grid, technical fit | 7 | The anchor is correct, but the shadow strip is only 8x1 to 24x3 px, which is too small to work as a gameplay element. |
| 4 | Outline and line quality | 7 | The planks are outlined. The burst flash's rim is ragged in places. |
| 5 | Pixel cleanliness | 7 | 5 orphans and 8 single-pixel clusters in burst frame 2. Most are sparks, but some are loose splinters. |
| 6 | Light, form and material | 7 | The flying staves keep their wood ramp. The debris on frames 4 to 6 is flat. |
| 7 | Value hierarchy in context | 6 | The tell is the floor shadow, a 2-colour dark blob on a dark floor, and it barely shows in mock_cask. Section 4.3 asks ground telegraphs to be rings or bars with tick marks. |
| 8 | Style and set consistency | 8 | Matches the hanging cask. |
| 9 | Animation | 7 | The 60 ms contact frame is good. The fall is a single frame with no stretch. Frames 4 to 6 change by about 1%, so they are effectively a hold. |
| 10 | Originality and world fit | 7 | A generic barrel burst. A splash of M-tinted ale or a stamped cask head would place it. |
| | **Overall** | **7.1** | |

Top fixes:
1. Rebuild `shadow` as a telegraph: an Ink ellipse with an F3 rim and tick marks at its ends, growing to at least 32x5 by frame 3, so it reads on the Act 1 floor at 1x.
2. Add a 1-frame vertical stretch (about +4 px) to `fall`, or a second fall frame, so the drop has weight.
3. Make burst frames 4 to 6 settle visibly (staves rocking, dust clearing), or cut them to 2 frames and hold the last.
4. Merge the loose splinter singles on frame 2 into 2 px shards.

## arena_shelf (idle, creak, break)

| # | Criterion | Score | Note |
|:-|:-|-:|:-|
| 1 | Palette discipline | 8 | The plank lip on W5/W6 matches the Act 1 planks. The bottles on F and L are acceptable dressing. |
| 2 | Silhouette and readability | 7 | Plank and brackets read. The kegs on the shelf are brown balls on Ink feet, the weakest small reads in the set. |
| 3 | Scale, grid, technical fit | 8 | The top-left anchor is documented, the plank is 6 px with a 2 px lip and no Ink, as tile rule 6 asks. |
| 4 | Outline and line quality | 6 | The creak sag (frames 3 to 5) is drawn as stair-stepped segments that each repeat the lit lip, so the bend reads as a staircase, not a sagging board. The step lengths are uneven. |
| 5 | Pixel cleanliness | 7 | 7 single clusters on idle. The dust is fine. |
| 6 | Light, form and material | 7 | Wood, glass and pewter read apart. The brackets are flat. |
| 7 | Value hierarchy in context | 7 | 61% of the plank is at 3:1, so it reads in the mock. The small objects are lost against the brick. |
| 8 | Style and set consistency | 8 | Clearly one of the Act 1 planks. |
| 9 | Animation | 7 | Creak at 6 x 250 ms = 1.5 s matches the shift and the break at 8 x 80 is right. But the last frame leaves a full-length lit plank lying on the floor. |
| 10 | Originality and world fit | 8 | Bottles, tankards and kegs from the bar's stock tell the story. |
| | **Overall** | **7.3** | |

Top fixes:
1. Redraw the sag as two straight half-planks hinged at the split, each a clean diagonal with consistent step runs, and carry the lip along each diagonal once.
2. Break the final wreck into 3 or 4 short pieces with no continuous lit lip. A 150 px lipped plank on the floor reads as a new platform, against section 6 ("none of which may look solid if it is not").
3. Give the shelf kegs hoops and a lit top like the hanging cask, so they read as kegs at 1x.

## arena_bell (idle, toll, recharge)

| # | Criterion | Score | Note |
|:-|:-|-:|:-|
| 1 | Palette discipline | 8 | Teal on the T ramp, the moss strand on L, Candle for the flash. |
| 2 | Silhouette and readability | 8 | The strongest silhouette in the set. Recharge frame 0 (dark body, blue band) reads clearly as spent. |
| 3 | Scale, grid, technical fit | 8 | Hook anchor, 72x60 cell, and recharge stepped by the game as documented. |
| 4 | Outline and line quality | 7 | The Candle flash frame (toll 2) drops the Ink outline and its edge goes soft and ragged at the lip. |
| 5 | Pixel cleanliness | 7 | 12 orphans in toll. On the flash frame the two dark plate marks read as a pair of eyes, so the bell becomes a ghost for 60 ms. |
| 6 | Light, form and material | 6 | The flare carries 3 or 4 parallel 1 px T5/T6 stripes, which is banding. The bell reads as striped rather than as cast bronze under a top key. |
| 7 | Value hierarchy in context | 8 | It reads under the ledges in the mock, and the ring is visible. |
| 8 | Style and set consistency | 8 | |
| 9 | Animation | 8 | The toll swings, flashes and rings in 8 x 60 ms. Idle frame 4 drops the clapper 3 px in one frame, a small pop. |
| 10 | Originality and world fit | 8 | The moss and the drowned teal fit Act 2. |
| | **Overall** | **7.6** | |

Top fixes:
1. Replace the stripes on the flare with 3 tones plus 1 highlight: one T5 highlight band on the shoulder, T3 body, T2 under the lip. No repeated bands.
2. Keep the Ink outline on the flash frame and drop the plate marks from it, or fill them Candle, so it does not read as a face.
3. Smooth idle frame 4 so the clapper moves 1 px per frame.

## arena_pulpit (idle, topple)

| # | Criterion | Score | Note |
|:-|:-|-:|:-|
| 1 | Palette discipline | 7 | The book's red cover and ribbon are F-ramp warm pixels in Act 2, where 4.4 reserves warm for player, loot and Hearth nodes. Red next to the boss also suggests the F3 tell meaning. |
| 2 | Silhouette and readability | 8 | Goblet pulpit and open book read at 1x, and the boss stands in it cleanly. |
| 3 | Scale, grid, technical fit | 7 | The final topple frame is 19 px tall (rows 77 to 95), so a piece sits 18 px above the floor. That breaks the sprite.json note's own 16 px limit. |
| 4 | Outline and line quality | 7 | The tilted frames step cleanly. The splash blobs are lumpy. |
| 5 | Pixel cleanliness | 8 | 0 orphans. |
| 6 | Light, form and material | 7 | The mauve stone and teal basin read apart. The splash is pillow-shaded, with highlight dots centred in each blob. |
| 7 | Value hierarchy in context | 8 | Pushed down deliberately, so the Choirmaster wins the eye. |
| 8 | Style and set consistency | 7 | The puffy bulbous splash is foreign to the bible's 1x1 and 2x2 drip language. The last frame is a flat teal slab about 100 px wide that will double up with the runtime water surface. |
| 9 | Animation | 7 | The crack and tilt across frames 0 to 4 are good. Frames 4 to 5 drop from 83 to 50 px tall in one 80 ms step with no contact frame. |
| 10 | Originality and world fit | 8 | The book, the moss trickles and the crest add story. |
| | **Overall** | **7.4** | |

Top fixes:
1. Recolour the book cover and ribbon from F to V-free neutrals (W2/W3 leather, N7 pages), or to T5, to keep Act 2 cold and red free for tells.
2. Add a contact frame between topple 4 and 5 (the rim striking the water, with a flat spray sheet), and redraw the splash as columns and 2 px droplets, lit from the top, not as centred-highlight blobs.
3. Remove the teal slab from the final frames and leave only the sunk wreck on transparency, under 16 px.

## arena_die (idle, hit, cracked1, hit2, cracked2, break, form)

| # | Criterion | Score | Note |
|:-|:-|-:|:-|
| 1 | Palette discipline | 7 | The form frames' cracks glow F4 orange, which reads as lava and sits next to the F3 hazard meaning on a piece of cover. Act 3's key is gold. |
| 2 | Silhouette and readability | 7 | The cube with pips reads at 1x. But the Dice Imp's dominant trait (section 3) is a cube body, and they share this room. |
| 3 | Scale, grid, technical fit | 7 | The body is 32 px tall against the 48 px hero, two-thirds of the hero, not the GDD's "waist-high" (about 24). The anchor and alpha are correct. |
| 4 | Outline and line quality | 8 | 100% Ink edge on the intact states. The crack lines are clean. |
| 5 | Pixel cleanliness | 8 | 0 orphans. |
| 6 | Light, form and material | 6 | The front face is three horizontal value bands from light to dark, which reads as a painted gradient (4.6 rule 5). The side face is flat velvet with no pips, so the cube looks hollow. |
| 7 | Value hierarchy in context | 8 | Bone on velvet pops as solid cover without beating the boss. |
| 8 | Style and set consistency | 8 | |
| 9 | Animation | 8 | Hit is a 3 x 60 ms squash and flash. Crack states progress, and the break and form are legible. |
| 10 | Originality and world fit | 7 | Nothing says loaded: no weight, lead plug or shaved edge. |
| | **Overall** | **7.4** | |

Top fixes:
1. Shade the front face as one N7 plane with an N6 edge band at the base only, and give the side face N5/V3 shading with its own pips.
2. Recolour the form cracks to F5 gold with F6 at the seam (kintsugi), which fits Act 3 and reads as non-hostile.
3. Add one "loaded" detail, such as a lead plug on the 1 face or a gold rivet, and push the die away from the Imp's cube read: chamfered corners or a wider-than-tall block.
4. Check the height with design: either 24 to 28 px for waist-high, or update the GDD to say chest-high.

## arena_chips (fall, burst)

| # | Criterion | Score | Note |
|:-|:-|-:|:-|
| 1 | Palette discipline | 8 | The F3 rim is on the fall and contact frames as 4.3 asks, with F5 gold. |
| 2 | Silhouette and readability | 7 | It reads as a falling column, but as coins, not chips. |
| 3 | Scale, grid, technical fit | 8 | Anchor correct, consistent bottom row. |
| 4 | Outline and line quality | 7 | The F3 rim replaces Ink entirely (0% Ink edge on fall). It is legible, but the rim's corners double at the top cap. |
| 5 | Pixel cleanliness | 8 | 0 orphans. |
| 6 | Light, form and material | 6 | Alternating gold and pewter 2 px stripes down the whole stack are banding, with no top-key form on the cylinder. |
| 7 | Value hierarchy in context | 9 | 88% at 3:1. You cannot miss it in mock_chips. |
| 8 | Style and set consistency | 7 | The stripes are busier than the rest of the set. |
| 9 | Animation | 7 | The contact frame is good. The stack loses a third of its height between frames 0 and 1 with no squash pose. The scatter reads. |
| 10 | Originality and world fit | 7 | Generic coin stack. |
| | **Overall** | **7.4** | |

Top fixes:
1. Make them chips: draw each chip with edge spots (N7 notches on V4 or F5 rims) and a lit top on the uppermost chip, and vary chip colours in 3- or 4-chip runs, not alternate stripes.
2. Shade the column as a cylinder: lit left-of-centre band, darker flanks, darkest under each chip lip.
3. Add a squash frame (the stack shortened and wider) between burst 0 and 1.

## Notes outside the score

- None of the sets fails on IP, text or watermarks.
- The cask is 0.1 short of shipping. The two hoop and stave fixes above should carry it over.
