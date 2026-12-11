# Prologue art, round 2: critic A

Scored against `design/art/art-bible.md` Appendix A (sections 1, 2 prologue rows, 4.1 to 4.6, 5.1, 5.2, 8.2) and `design/gdd/opening-story.md` (script and Visual Requirements), with the post-round-1 decisions: coin as two full-screen stills (coin-a hand pushes the coin flagon up, coin-b hand gone, die up); no rain painted into stills; the wet road cuts in at once with its own wet sky; no runtime ambient tint on stills; the arrival traveller about 35 px tall in a 48 x 48 cell, 4-frame walk. Set references: `backgrounds/title/far.png`, `ui_event-edrics-cellar_256x192.png`, `portraits/mara.png`.

Ship rule: overall 8.0 or better, no criterion below 6. Coordinates below are 1x pixels in the shipped file (or in the composite where it says so).

## Summary

| # | Item | R1 | R2 overall | Lowest criterion | Verdict |
|:-|:-|:-|:-|:-|:-|
| 1 | inn (Scene 1) | 6.3 | 7.2 | 6 (cleanliness) | FIX |
| 2a | coin-a (hand pushes coin, flagon up) | 5.9 | 7.1 | 6 (cleanliness, value) | FIX |
| 2b | coin-b (hand gone, die up) | 5.9 | 6.8 | 6 (silhouette, cleanliness, value) | FIX |
| 3 | door (closed) | 7.1 | 7.6 | 7 | FIX |
| 4 | door-open | 7.2 | 7.7 | 6 (cleanliness) | FIX |
| 5 | road (dry composite) | 5.6 | 6.9 | 6 (outline, light) | FIX |
| 6 | road-wet (composite) | 5.1 | 6.4 | 5 (originality) | FIX |
| 7 | props (cart, shrine, signpost, tree, waymarks 7/5/3/1, far light) | 5.1 | 7.0 | 6 (silhouette, originality) | FIX |
| 8 | arrival traveller (walk strip 04 + idle) | 6.2 | 6.9 | 6 (silhouette, light, value, animation) | FIX |

Nothing ships this round, but every item went up by 0.5 to 1.9 points and the two round-1 blockers that ran through the whole set are gone: there is no d20 trio anywhere, and the door pair is lit on Hearthlight. The door pair is closest (7.6 and 7.7). The biggest new problem is the **far light**, which reads as a flying saucer hovering over the ridge. It drags down both road-wet and props.

### Change-log claims checked in the pixels

| Claim | Result |
|:-|:-|
| All files on master 32 (+H where listed), binary alpha, 0 isolated single pixels | **Verified** (my own scan). No F5+F6+N8 trio in any file. |
| Inn: N5 14.9%, N6 8.7%, N1 6.2% | **Verified** (N5 14.8, N6 8.7, N1 6.2). Mean luminance went from 30 to 71. |
| Door pair: no F, no N8, warm light on H1 to H6 | **Verified.** |
| door-open = door + masked patch, 38,183 px differ, all inside the patch | **Verified**: 38,183 px, bounding box x 207 to 462, y 43 to 359. |
| No rain baked into the stills | **Verified** by eye in door, door-open, inn, coins. |
| coin-a and coin-b "match outside the hand" | **Not true.** 6,447 px differ right of x 290, where the hand never was: the back wall behind the drinkers goes from flat dark plaster in coin-a to blotchy stone mottle in coin-b, and the window area and the mug's rim differ too. The cut will show the background jump. |
| Road ruts "wander", lips "never a fixed interval" | True in the data. At 1x and 2x they still read as two ruler-straight parallel lines across the whole screen. |
| Far light: "never a pair that could read as eyes" | True, but three lit panes in a row under a flattened dome of H2/H3 read as the portholes of a flying saucer. |
| Traveller 35 px, 48x48, feet at (24, 47), head bob 1 px, planted foot moves 2 to 4 px a frame | **Verified**: heights 35/34/35/35, planted foot moves 3, 2, 4, 3 px (12 px a cycle, so the scene's walk speed must match 12 px per 4 frames). |

---

## 1. inn (Scene 1, Drovers' Rest)

| # | Criterion | Score | Note |
|:-|:-|:-|:-|
| 1 | Palette discipline | 8 | Now the mood row: N4/N5/N6 dominate, Dark oak wood, one small Flame. Newcomer coat on C2/C3/C4, scarf W2 to W5 with a W6 rim. F4/F5 only in the fire and lantern. |
| 2 | Silhouette and readability | 7 | The Newcomer's back and scarf are excellent; the tinker's hat and raised hand read. But the **purse reads as a mouse** at 1x and 2x: an oval Ink-outlined body (x 360 to 384, y 264 to 275), a dark "head" where the mouth is, and the Honey drawstring trailing straight out like a tail. The tinker's face/beard (x 197 to 225, y 95 to 130) is one tan wedge that reads as a snout. |
| 3 | Scale, grid, technical fit | 8 | 640x360, binary alpha, correct name. |
| 4 | Outline and line quality | 7 | The Ink outline round the Newcomer is clean. Elsewhere it is still a quantised paint-over with stepped, wobbly edges. |
| 5 | Pixel cleanliness | 6 | 0 single pixels, but 182 clusters of 2 px or fewer. The Newcomer's coat is a mottle of C2 blots instead of folds. A black claw-shaped Ink mark sits on the Newcomer's left elbow (about x 463 to 483, y 250 to 270). Crowd faces are still blobs. |
| 6 | Light, form, material | 7 | Flat window daylight now reads, the lantern pools on the tinker, and the fire is small and mean. The coat's light is mottled rather than top-down. |
| 7 | Value hierarchy in context | 7 | Low contrast and grey, as asked. The eye goes scarf, window, tinker. The window (N7) is the brightest block in the room and pulls past the tinker, who is the speaker. |
| 8 | Style and set consistency | 7 | Same family as the event plates; the crowd is still cruder than the Mara portrait or Edric's Cellar. |
| 10 | Originality and world fit | 8 | Cold, crowded, steaming coats, a fire that warms nobody, the tinker holding court. No text. |
| | **Overall** | **7.2** | **FIX** |

Fixes, ranked by impact:

1. **Redraw the purse so it cannot be read as a rodent** (rats are an Act 1 enemy). An upright, slumped pouch about 12x11 px rather than a lying oval: W2 body, W1 shadow on the bottom 2 rows and in one vertical fold, W3 top light on the shoulder of the bag, an Ink crescent mouth on top seen slightly from above so it reads as open and empty. Lay the W5 drawstring as a slack loop (a curve of 6 to 8 px that comes back on itself) beside it, never a straight trailing line. Move it 4 to 6 px closer to the Newcomer's hand so it belongs to them.
2. **Clean the Newcomer's coat.** Replace the C2 blots with 2 or 3 deliberate fold shapes: a C2 shadow down the spine and under the left arm, C3 body, C4 only on the shoulder tops (top key). Remove the Ink claw at the left elbow (x 463 to 483, y 250 to 270) and repaint it as coat.
3. **Fix the tinker's face.** Paint the beard as N6 with N7 top strands (a white beard, as round 1 saw it) under a W4 nose and cheek, with one N1 eye pixel under the brim. Put an N1 edge on his shadow side where he meets the dark neighbour at the left, which the change log admits is missing.
4. Step the window's N7 core down to N6 for its lower half, so the window is a light source but not the brightest block. The tinker's lantern pool then wins among the background figures.
5. Hand-place the crowd's faces at the next table: each a 3x3 or 4x4 cluster of W3 with a W4 top pixel and an N2 hat brim, instead of the current blobs.

---

## 2a. coin-a (the tinker's hand pushes the coin, flagon up)

| # | Criterion | Score | Note |
|:-|:-|:-|:-|
| 1 | Palette discipline | 8 | No F, no N8. The coin is on the neutral ramp with Dark oak tarnish; skin and wood are both W, but separated by value. |
| 2 | Silhouette and readability | 7 | Hand, coin and tankard relief read at 2x. At 1x the coin is only about 80x47 px of a 640 frame and the tankard relief about 25x18. The script says "close on the hand pushing a coin"; this is a table-top view with the coin small and off centre. |
| 3 | Scale, grid, technical fit | 8 | 640x360 per decision 1. Binary alpha. |
| 4 | Outline and line quality | 7 | The coin's ellipse and milled edge are clean. The tankard relief is drawn **upright and front-on** (x 255 to 280, y 212 to 230) on a face seen at a steep angle, so it reads as a sticker standing up off the coin rather than a relief lying in it. |
| 5 | Pixel cleanliness | 6 | The hand is now clean anatomy (fingers, nails, a thumb). The table, which covers about 60% of the frame, is a streaky W1/W2/W3 quantisation with Ink cracks: horizontal streak noise everywhere. Hand wrinkles are noisy. |
| 6 | Light, form, material | 7 | Wood, silver, skin and wet varnish are distinct. The hand is warmly lit from the front with no source now that the candle is gone. |
| 7 | Value hierarchy in context | 6 | The brightest things are the window (N7, x 340 to 465, y 0 to 50) and the ale's foam, then the coin. The mug (x 450 to 640, y 40 to 280) is the largest mass in the frame. The eye does not go to the coin first. |
| 8 | Style and set consistency | 7 | Close to the event plates' handling; the table texture is noisier than theirs. |
| 10 | Originality and world fit | 8 | The untouched ale and the Gallowmere skyline in the window are good story. One coin, clearly. |
| | **Overall** | **7.1** | **FIX** |

Fixes, ranked by impact:

1. **Make the coin the brightest, most contrasted thing.** Step the window's N7 down to N6 (keep N7 only in a 3 to 4 px strip at the top of each pane), and drop the foam's N7 to N6 so N7 appears only on the coin's top rim. Darken the mug's lit staves one step (W3 to W2, W4 to W3) so it recedes.
2. **Reframe closer** (re-crop or re-lay): the coin and fingertips at about 1.5x their current size and nearer the centre third, with the mug cropped to a partial edge at the right. If re-crop is not possible, at least move the mug further off the right edge.
3. **Foreshorten the tankard relief** to the coin face's ellipse: squash it to about 60% of its height (about 25x11), keep the handle, and give it a 1 px N7 top edge and an N5 lower edge so it sits in the metal like a relief.
4. Calm the table: merge the W3 streaks into longer grain runs (8 px or more) and cut the Ink crack count by about half, keeping the wet streak behind the coin as the one strong mark that shows the push.

## 2b. coin-b (hand gone, die up)

| # | Criterion | Score | Note |
|:-|:-|:-|:-|
| 1 | Palette discipline | 8 | As coin-a. |
| 2 | Silhouette and readability | 6 | The die face (a flat raised rectangle about 28x15 with one Ink pip) reads as a **square hole or a slot**, so the coin reads as a square-holed cash coin or a button, not "a die showing a single pip". |
| 3 | Scale, grid, technical fit | 7 | Not locked to coin-a: 6,447 px differ right of x 290, outside the hand's area. The cut will show the back wall change. |
| 4 | Outline and line quality | 7 | Clean coin; the die square is crisp. |
| 5 | Pixel cleanliness | 6 | The wall revealed where the hand was (and beyond it) is a blotchy stone mottle and an invented chair back. Same table noise as coin-a. |
| 6 | Light, form, material | 7 | As coin-a. |
| 7 | Value hierarchy in context | 6 | As coin-a: the window and foam compete with the coin. |
| 8 | Style and set consistency | 7 | As coin-a. |
| 10 | Originality and world fit | 7 | "His stool was empty and his ale untouched" lands, but only if the die reads. |
| | **Overall** | **6.8** | **FIX** |

Fixes, ranked by impact:

1. **Make the die read as a die.** Draw the raised face as a squarer foreshortened rhombus (about 18x10, matching the coin's ellipse), with an N7 top bevel and an N5 lower bevel so it looks like a cube face set in the coin, and the single pip as a 3x2 Ink cluster with a 1 px N7 catch-light on its lower lip. A die face reads by its proportions and its pip, not as a long slot.
2. **Lock coin-b to coin-a outside the hand.** Copy every pixel from coin-a except a mask round the hand and arm (roughly x 0 to 290, y 0 to 210); in that mask, paint the wall to continue coin-a's flat dark plaster, not stone mottle, and drop the invented chair back or redraw it in coin-a's flat values.
3. Apply coin-a fixes 1 and 4 (window, foam and mug steps; table calm) identically, so the two stills stay locked.

---

## 3. door (Scene 5, closed)

| # | Criterion | Score | Note |
|:-|:-|:-|:-|
| 1 | Palette discipline | 8 | Hearthlight throughout, as the title exterior. No trio, no Arcane. |
| 2 | Silhouette and readability | 9 | Door, studs, hinges, ring, sign, lantern all read at 1x. |
| 3 | Scale, grid, technical fit | 8 | No baked rain now. Binary alpha, correct name. |
| 4 | Outline and line quality | 7 | The sign's tankard is one solid shape. The H5 door-edge arc has irregular steps on its upper left (about x 265 to 290, y 45 to 75): runs of 1, 3, 1, 4 instead of a consistent curve. |
| 5 | Pixel cleanliness | 7 | Plaster is flat now. Cobbles and the barrel still carry 2 px speckle (149 small clusters). |
| 6 | Light, form, material | 7 | Light now runs round the whole leaf, but as a uniform 1 px H5 line with an H4 step it reads as a neon outline, not light knifing out of a gap. The lantern's wall pool is still a set of **concentric painted bands** (plaster to W5 to W4 to W3, about x 465 to 510, y 40 to 180): a painted glow, against 4.6.5. |
| 7 | Value hierarchy in context | 7 | The lantern and its pool, plus the lit window at the right, are still the largest bright areas. The door's grille and edge tie with the lantern for the eye; the door should win clearly. |
| 8 | Style and set consistency | 8 | Half-timber, slate and H windows match `title/far.png`. |
| 10 | Originality and world fit | 7 | The mood row is met. Horseshoe, water butt and potted plants are still generic dressing. |
| | **Overall** | **7.6** | **FIX** |

Fixes, ranked by impact:

1. **Remove the painted glow round the lantern.** Repaint the wall round it as the plain lit plaster and timber it would be (one W4/N6 lit band 3 to 4 px wide immediately round the lantern body, then the ordinary wall), and let a runtime point light do the pool (4.6.4, 4.6.5). This also settles the value fight.
2. **Make the door edge read as escaping light.** Vary the gap: 2 px wide at the latch side and the sill (H6 core, H5 edge), 1 px along the arch top and the hinge side (H5), with 2 to 3 short H4 rays of 2 to 4 px spilling onto the jamb stone at the latch and the sill only. Fix the arc's steps to a consistent 1, 1, 2, 2, 3, 4 run on both shoulders.
3. Step the right-hand lit window's H5 panes down to H4, keeping H5 only at the centre mullion, so the door grille and edge are the brightest warm marks.
4. Merge the cobble speckle into stones: each cobble a C1/C2 body with a 2 to 3 px C3 top-light cluster, reflections in H3/H4 kept as vertical runs.
5. Optional story touch in place of the horseshoe: a small iron flagon-shaped knocker or a chalked tally on the lintel. Never letters.

## 4. door-open (Scene 5 after interact)

| # | Criterion | Score | Note |
|:-|:-|:-|:-|
| 1 | Palette discipline | 8 | Interior and flood on H. |
| 2 | Silhouette and readability | 8 | Bar, patrons, chandelier and clock read. **No swung-in leaf is visible**: the script says the door swings in, but the doorway shows only the room, so it reads as an open arch with no door. |
| 3 | Scale, grid, technical fit | 8 | Surround pixel-locked to the closed frame (verified). |
| 4 | Outline and line quality | 7 | As door. |
| 5 | Pixel cleanliness | 6 | The interior is a quantised H smear (patrons, bottles, shelves are blobs). A stray dark blue-black object sits on the inner left jamb (about x 273 to 282, y 153 to 180) and reads as a floating ring or bottle. |
| 6 | Light, form, material | 7 | The flood on the step and cobbles works; the chandelier's points are painted stepped halos (4.6.5). Plant lit edges not done. |
| 7 | Value hierarchy in context | 9 | The eye goes straight through the doorway. |
| 8 | Style and set consistency | 8 | Now clearly the Flagon: bar, chandelier, hearth glow, clock. |
| 10 | Originality and world fit | 8 | The clock at a minute to midnight pays off caption 2. At 11 px both hands near twelve read as one line, which is acceptable. |
| | **Overall** | **7.7** | **FIX** |

Fixes, ranked by impact:

1. **Draw the swung-in leaf.** Along the inner hinge side (the left of the opening), a foreshortened leaf about 10 to 14 px wide, full height of the opening: W1/W2 planks with the iron straps as N2 bars and the grille as a dark square, lit on its edge by H4 from the room. This makes "the door swings in" true and frames the interior.
2. **Clean the interior into deliberate shapes.** Patrons as 3 clear silhouettes in H1/H2 with one H4 rim each, bottles as 2x5 px H3 bodies with an H5 top pixel on 2 shelf lines, and the shelves as straight H2 lines. Remove the stray object at x 273 to 282, y 153 to 180.
3. Replace the chandelier halos with hard flame points: each light a 2x3 H5/H6 flame with no surrounding band, and let runtime glow do the rest.
4. Apply door fixes 1 to 3 to the surround and rebuild door-open from the new closed frame, keeping the lock.

---

## 5. road (Scene 3, dry composite)

| # | Criterion | Score | Note |
|:-|:-|:-|:-|
| 1 | Palette discipline | 8 | Wine F1 afterglow and Dusk, W3 only on the sun line. No F2 or F3. |
| 2 | Silhouette and readability | 7 | The Newcomer pops. Cart, signpost and tree read. The waymarks read as **headstones** (rounded-top slabs with grass at the foot), and the shrine's contents do not read (item 7). |
| 3 | Scale, grid, technical fit | 7 | Strip is 640x64, tileable, feet on row 8. But the ridges, the hedgerow field and the gallows trees are baked into the static 640x360 sky. The field band (about y 240 to 296) sits directly behind the scrolling road and props, so when the camera moves the road slides while the field behind it stays glued to the screen. The spec's far and mid parallax layers exist to prevent this. |
| 4 | Outline and line quality | 6 | Props have clean Ink outlines. The strip's two ruts and the hedgerow lines are long, nearly straight horizontals across the full width: the 1 px drift every 30 to 60 px is invisible at 1x, so they still read as lane lines or rails. |
| 5 | Pixel cleanliness | 7 | 0 orphans. Gravel is an even scatter of 2 px N4/N5 dots, confetti rather than embedded stones. |
| 6 | Light, form, material | 6 | No light on the ground from the horizon (admitted). The strip has no crown or depth: verge, rut, crown, rut, verge, all flat bands. |
| 7 | Value hierarchy in context | 7 | Ground is now about 30% and the Newcomer is the warmest, brightest thing. The lower 40% of the frame is a stack of horizontal stripes (hedgerow lines, ruts, grass band). |
| 8 | Style and set consistency | 7 | The sky and ridges are good; code-drawn props and the strip are flatter and more graphic than the painterly sky. |
| 10 | Originality and world fit | 7 | Empty and windswept, gallows-thin trees, a ruined wall. A row of headstone-like stones pushes it toward graveyard. |
| | **Overall** | **6.9** | **FIX** |

Fixes, ranked by impact:

1. **Split the ridges and field into a scrolling far layer** (the spec's `bg_prologue-road-far`, 1280 tileable), leaving only clouds and the afterglow in the static sky. At minimum, the near Soot hill and the hedgerow field must scroll at about 0.3 to 0.5 of the road's speed.
2. **Break the horizontals in the strip.** Let each rut drift 2 to 3 px over 80 to 120 px (not 1 px), pinch to near zero width in 2 or 3 places per tile where grass crosses it, and let the crown's grass spill over one rut lip in tufts. Do the same to the hedgerow lines in the field: gaps of 10 to 30 px, a gate or a tree breaking each line, and lines that follow the hill's curve rather than running level.
3. **Give the road form.** A 1 px W3 lip only on the far edge of each rut (already there) plus a 1 px W1 shadow along the near verge, and embedded stones as 3x2 to 4x3 N4 clusters with an N5 top and an N3 underside, fewer and larger, clumped near the verges rather than evenly spread.
4. Waymark shapes per item 7 fix 2.

## 6. road-wet (composite after the cut)

| # | Criterion | Score | Note |
|:-|:-|:-|:-|
| 1 | Palette discipline | 8 | Wet sky has no warm pixel; the far light and puddle glints carry H. |
| 2 | Silhouette and readability | 6 | The far light (x 560 to 592, y 181 to 194 in the composite) is a flattened dome of H2/H3 over a dark base with three lit panes in a row, and it sits a few px above the ridge line: it reads as a **flying saucer**. |
| 3 | Scale, grid, technical fit | 7 | As dry (static ridges and field). |
| 4 | Outline and line quality | 6 | As dry. |
| 5 | Pixel cleanliness | 6 | The wet strip is a scatter of 1 to 2 px C4 cyan stone tops and H3/H4 orange puddle glints: confetti noise. 153 clusters of 2 px or fewer. |
| 6 | Light, form, material | 7 | Water in the ruts and puddles that catch the far light are right in principle. |
| 7 | Value hierarchy in context | 7 | The far light is the warm focus, as the mood row asks. The field band falls to near-black. |
| 8 | Style and set consistency | 6 | The saucer read breaks the set's medieval world. |
| 10 | Originality and world fit | 5 | "Drenched" comes across only mildly from the ground, and the far light, the scene's emotional payoff ("then, through the rain, a light"), reads as sci-fi. |
| | **Overall** | **6.4** | **FIX** |

Fixes, ranked by impact:

1. **Redraw the far light as a building on the ridge, not a glow over it** (item 7 fix 1). It must sit on the crest with its base merged into the ridge's silhouette.
2. **Turn the confetti into puddles.** Fewer, larger puddles (6 to 10 per tile, 8 to 20 px long, 2 to 3 px tall) with the C3 sky band and one H3/H4 glint run of 2 to 4 px on the far edge; drop the C4 stone tops to 1 px on only the largest stones. Remove every isolated 1 to 2 px orange dot that is not on a water edge.
3. Wet the field band: a 1 px C2 sheen on the hedgerow tops nearest the far light, so the land between road and light carries the rain.
4. Dry fixes 1 to 3 apply.

---

## 7. props

| # | Criterion | Score | Note |
|:-|:-|:-|:-|
| 1 | Palette discipline | 8 | No stray Ember pixels. Correct material ramps; H only in the cart lantern and the far light. |
| 2 | Silhouette and readability | 6 | Cart, signpost and tree read. The **waymarks read as headstones**. The **shrine's contents read as a drumstick and a white block** in a birdhouse. The **far light reads as a flying saucer**. |
| 3 | Scale, grid, technical fit | 8 | Four waymarks at 24x32, shrine 32x53, signpost leaning 3 px, all with ground contact and binary alpha. |
| 4 | Outline and line quality | 7 | Ink outlines throughout. Single-pixel spikes rise above the stones' broken tops (waymark-7 x 19 from y 4; waymark-3 x 4 from y 3) and read as stray lines at 1x. |
| 5 | Pixel cleanliness | 7 | Few small clusters. The spikes above. |
| 6 | Light, form, material | 7 | Top key, 3 tones plus highlight on stone, wood and canvas. The tree is N3 and Ink with almost no lit top (N4 1%). |
| 7 | Value hierarchy in context | 7 | Props now separate from the sky. |
| 8 | Style and set consistency | 7 | Consistent with each other; flatter than the sky behind them. |
| 10 | Originality and world fit | 6 | The tally notches exist now, but the 3-stone's notches read as Roman numeral **III** and the 1-stone's single cut with its lichen flag reads as the digit **1**; the 5 and 7 gates read as scratched "UH". The GDD says never numerals; Appendix A fails any text. Not scored 0, because they are tallies by intent, but it is a live risk. |
| | **Overall** | **7.0** | **FIX** |

Fixes, ranked by impact:

1. **Redraw the far light.** Draw a long, low farmhouse as an Ink silhouette sitting on the crest: a roof line 30 to 36 px long with a chimney, its base continuous with the ridge (no gap, no flat underside). Two or three windows of different sizes and spacing (for example 2x2, 3x2, 2x2 with gaps of 4 and 7 px), H5 with one H6 pixel each. Remove the dome of H2/H3 glow, a painted glow against 4.6.5; let the runtime light do the halo, or keep at most a 1 px H2 rim along the roof line.
2. **Make the waymarks milestones, not headstones, and the notches tallies, not numerals.** Narrower, taller, tapering stones (about 16 to 18 px wide at the base, 10 to 12 at the top, irregular point or slant, no rounded shoulders), leaning 1 to 2 px. Cut the notches as slanted wedges (1 px over 4 to 5 px tall) of uneven length and spacing, so a row of three never reads as "III": for example cuts of 5, 4 and 6 px at gaps of 2, 3 px. Cut the five's cross-stroke as a true diagonal through the four uprights, top left to bottom right, and stack the seven as that gate plus two slanted cuts beside it, not below. Drop the lichen flag next to the 1-stone's cut. Remove the 1 px spikes above every top.
3. **Make the shrine readable at 1x.** Enlarge the contents to fill the niche: a cup lying on its side as an 8x6 W3 cylinder with a W5 elliptical rim and an Ink mouth, a die of 4x4 px (N7 top, N6 front, one Ink pip) rolled clear of it with a 2 px gap, and a candle stub of 2x5 px N7 with an Ink wick, standing upright at the side. Darken the niche's interior to N1/N2 so all three read against it.
4. Give the tree a lit top: a 1 px N4 line along the upper side of the trunk and main branches.

---

## 8. arrival traveller (`char_prologue-traveller-small_walk_strip04`, idle)

| # | Criterion | Score | Note |
|:-|:-|:-|:-|
| 1 | Palette discipline | 8 | Master palette only. Soot cloak, Steel C3 at the opening, Honey scarf, Straw rim. |
| 2 | Silhouette and readability | 6 | Reads as a hooded figure. But in walk frames 2 to 4 the scarf tail sticks out horizontally behind with a forked end and reads as an **arm reaching back**, and the body is a rigid rectangle. |
| 3 | Scale, grid, technical fit | 8 | 35 px in a 48x48 cell, feet at (24, 47), correct naming, binary alpha. Plausible next to the title's door. |
| 4 | Outline and line quality | 7 | Clean Ink outline. The hood's front bump is a blunt block. |
| 5 | Pixel cleanliness | 8 | No orphans. |
| 6 | Light, form, material | 6 | The W6 rim runs on the hood crown and back edge only; no rim on the shoulder or leading edge (4.6.3). The cloak is one N2 tone with one N3 fold: no 3-tone form. No warm rim from the windows it walks past. |
| 7 | Value hierarchy in context | 6 | An N2 body on the dark stone wall base. It separates only by the rim and scarf, and the lit windows above win. |
| 8 | Style and set consistency | 7 | Now at the plate's scale; crisper than the painting but acceptable. |
| 9 | Animation | 6 | Four frames (contact, down, passing, up), 1 px bob, planted foot consistent. But only the legs and scarf move: the cloak's hem and outline are identical in every frame, so the figure slides as a box on scissoring legs. No forward lean. |
| 10 | Originality and world fit | 7 | Weary, hooded, the amber scarf tying it to the Newcomer. |
| | **Overall** | **6.9** | **FIX** |

Fixes, ranked by impact:

1. **Move the cloak.** Swing the hem 1 px per frame opposite to the leading leg (hem's back corner flares 1 to 2 px on contact and passing), and add a 1 px forward lean of the head and hood on the contact and down frames. The silhouette must change in every frame, not just below the hem.
2. **Fix the scarf tail's read.** Keep it below shoulder height and angled down 20 to 30 degrees, tapering to a 1 px point with no fork. Vary its length 6 to 9 px and lift it 1 px on the up frame, so it reads as cloth, not an arm.
3. **Rim and form.** Extend the W6 rim along the shoulder and down the leading edge of the cloak 4 to 6 px. Add an N3 lit plane on the upper back (the top key), so the cloak has N1 outline, N2 body, N3 light, W6 rim. Add a 1 to 2 px H4 rim on the side facing the windows, as round 1 asked, so the figure separates from the wall at 1x.
4. Shape the hood: a rounded peak with a 2 px overhang at the front and a dark N1 face hollow, rather than the current block.
5. Idle: 2 frames of scarf drift would match the bible's idle intent; a single still is acceptable for a brief hold.

---

## AI artefacts noted

- inn: an Ink claw mark on the Newcomer's elbow; blobbed crowd faces; the tinker's snout-like face.
- coin-b: an invented chair back and a stone-mottle wall where coin-a has flat plaster.
- door-open: a stray dark object on the inner left jamb; blob patrons and bottles.
- No legible text, watermark or signature anywhere. Waymark tallies risk reading as Roman numerals (item 7).
