# Prologue art, round 1: critic A

Scored against `design/art/art-bible.md` Appendix A (sections 1, 2 prologue rows, 4.1 to 4.6, 5.1, 5.2, 8.2) and `design/gdd/opening-story.md` (script and Visual Requirements). References for set consistency: `backgrounds/title/far.png`, event plates `ui_event-edrics-cellar` and `ui_event-a1-ratcatcher`, portrait `mara.png`.

Ship rule: overall 8.0 or better, no criterion below 6.

## Summary

| # | Item | Overall | Verdict | Fix route |
|:-|:-|:-|:-|:-|
| 1 | inn (Scene 1) | 6.3 | FIX | Edit (value remap, recolour, clean-up, draw the purse) |
| 2 | coin (Scene 2) | 5.9 | FIX | Regenerate the hand; edit the coins; re-crop to spec |
| 3 | door (Scene 5, closed) | 7.1 | FIX | Edit |
| 4 | door-open (Scene 5) | 7.2 | FIX | Edit (lock the surround to the closed frame) |
| 5 | road (Scene 3, dry) | 5.6 | FIX | Redraw the road strip by hand; recolour the sky afterglow |
| 6 | road-wet | 5.1 | FIX | Redraw the wet strip by hand |
| 7 | props | 5.1 | FIX | Redraw the stone (4 variants) and shrine; edit the rest |
| 8 | arrival traveller | 6.2 | FIX | Redraw as a 4-frame walk at a larger scale (spec change needed) |

Nothing ships this round. The door pair is closest. Automated checks I ran myself: every image is 100% on the master palette, no accent-ramp pixels except where noted, and alpha is binary in every source file. The palette lock passes. The problems are which colours are used where, and the drawing itself.

Cross-cutting findings:

- **The d20 trio (Principle 2).** Gold F5, Spark F6 and Candle N8 appear together in `coin` (F5 2431 px, F6 291 px, N8 46 px), `door` and `door-open`. Principle 2 says no other element uses that trio together. Take N8 out of any frame that uses F5 and F6, or take F6 out.
- **Hearthlight is missing.** The door mood row (and the road's "Hearthlight on the horizon") names the H ramp, and the approved title exterior lights its windows with H1 to H5. The door pair uses 0% H and lights everything with the Ember ramp F4/F5/F6, so the door scene's warm light is a different colour from the title's warm light four seconds earlier. Remap the warm light to H (details under item 3).
- **Runtime tint.** If the section 2 ambient tints are applied (`#9A8F92` inn, `#7A7290` road), the inn's mean luminance falls from 30 to 16 and the road's from 42 to 19 (multiply simulated on the 1x frames). The inn is already too dark before the tint. Confirm whether the prologue applies these tints before final value passes.

---

## 1. inn (Scene 1, Drovers' Rest)

| # | Criterion | Score | Note |
|:-|:-|:-|:-|
| 1 | Palette discipline | 6 | On palette, but N1/N2/N3 make up 82% of the frame. The mood row's dominant Ash N5 (1.5%) and Pewter N6 (0.5%) are almost absent. Newcomer's tunic is Umbra/Dusk, not Steel C3/Damp C4 (5.2). Scarf is Oak W3/Tan W4, with almost no Honey W5 (0.0%). |
| 2 | Silhouette and readability | 7 | Tinker (hat, white beard, lantern overhead) and the Newcomer's back with the scarf read at 1x. The "empty purse" is an unreadable dark lump by the tankard. The crowd is mush. |
| 3 | Scale, grid, technical fit | 8 | 640x360, binary alpha, correct name. |
| 4 | Outline and line quality | 6 | Painterly. Edges are soft-stepped and wobbly (Newcomer's shoulder, the table edges). |
| 5 | Pixel cleanliness | 5 | Down-sampled speckle throughout: crowd faces, coats on pegs, floor reflections. The tinker's raised hand and the hand on the table are smeared blobs. |
| 6 | Light, form, material | 6 | The lantern key on the tinker works. The "flat ash daylight from a window" lights nothing, and the window is just a grey patch. No steam on the coats. |
| 7 | Value hierarchy in context | 5 | The eye goes lantern, then tinker, then scarf, which is right. But the whole frame is near-night dark (mean L 30/255), not flat grey daylight, and it goes to black if the tint is applied. |
| 8 | Style and set consistency | 7 | Same painterly family as the event plates, but darker and muddier than they are. |
| 10 | Originality and world fit | 7 | Cold, crowded and mean, with wet coats on pegs. The coldest "home", as asked. No text marks. |
| | **Overall** | **6.3** | **FIX** |

Fixes, ranked by impact (edit, no regeneration):

1. **Value lift to the mood row.** Remap the room's background and middle ground one step up the neutral ramp: N1 to N2, N2 to N3, N3 to N4 (keep N1 for the foreground silhouettes only: the barrel, the Newcomer's chair and the front table). Then push the window pane and the wall under it to N5/N6 so there is visible flat daylight falling left of the window. Target: N5+N6 at 15% or more of the frame, N1 under 15%.
2. **The Newcomer per 5.2.** Recolour the coat/tunic to C2 shadow, C3 body, C4 top light on the shoulders. Recolour the scarf as W3 shadow, W4 body, W5 lit folds, with a W6 top rim on the knot (4.6.3). That is the player's colour signature and the warmest figure in the room after the fire.
3. **Draw the purse.** Put an empty, slack leather purse on the Newcomer's table, about 14x8 px: W2 body, W1 shadow, W3 top light, a W5 drawstring, and an Ink N1 outline so it reads at 1x. Remove the current lump. It is the scene's story prop.
4. Clean the tinker's hands: a 3-tone W3/W4/W5 hand with distinct fingers on the table, and the raised hand as a clear open gesture. Merge 1-px speckle clusters into 2 px or larger clusters across the crowd and coats.
5. Add 2 to 3 px wisps of N6 steam rising from the coats on the pegs (static, or a 3-frame ambient loop), to hit the "steaming" descriptor.

---

## 2. coin (Scene 2 insert)

| # | Criterion | Score | Note |
|:-|:-|:-|:-|
| 1 | Palette discipline | 5 | The d20 trio is present (candle flame F5/F6, N8 specks on the coins). Gold F5 highlights on the coin rims work against "tarnished silver, not gold". |
| 2 | Silhouette and readability | 6 | The hand and coins read. But **two coins** are shown, one flagon-up and one die-up. The script says one coin with a flagon on one face and a die on the other, so this reads as a pair of different coins. |
| 3 | Scale, grid, technical fit | 5 | The spec is `ui_prologue-coin_256x192`, an insert in the event-card frame style. Delivered as `bg_prologue-coin_640x360`, full screen, with no frame. |
| 4 | Outline and line quality | 6 | Painterly. The coin ellipses are fine; the knuckle and finger contours wobble. |
| 5 | Pixel cleanliness | 4 | **AI artefacts.** The fingers fuse into a lumpy mass with no readable thumb. An unexplained Blood/Wine F1/F2 zigzag gash runs across the back of the hand. The index fingernail is a grey smear. A diagonal wedge sticks out of the die on the right coin. The flagon relief is split into two blocks that read as letters ("lb"). |
| 6 | Light, form, material | 7 | Wood, silver, skin and wet varnish are distinct. The candle key from the upper right is consistent within the frame. |
| 7 | Value hierarchy in context | 7 | The eye lands on the coins. |
| 8 | Style and set consistency | 7 | Close to the warm event plates in palette and handling. |
| 10 | Originality and world fit | 6 | The mood fits, but the two-coin staging breaks the script, and the text-like flagon mark is an Appendix A risk. |
| | **Overall** | **5.9** | **FIX** |

Fixes, ranked by impact:

1. **One coin (regenerate or recompose).** Show a single coin. Either (a) a 2-frame insert: the flagon face under the finger, then a flip to the die face, or (b) the coin on its edge, half-turned, with the die face up and the flagon visible on the reflection in the wet table. If the two-coin staging is kept, the caption must change, and that is a narrative decision, not an art one.
2. **Regenerate the hand.** Four separate fingers and a visible thumb, pushing the coin with the fingertip. Skin ramp W2 shadow, W3 body, W4 light, W5 knuckle highlight. No gash: if the scar is meant as story, it needs a brief. If not, remove it.
3. **Metal and trio.** Coins in N5 shadow, N6 body, N7 light, with W1/W2 tarnish in the recesses and no F5 on the coin. Remove every N8 pixel from the frame (the 46 px on the coins become N7). The candle can keep F5/F6.
4. Redraw the reliefs by hand: the flagon as one clear tankard silhouette (body, lid, handle) in N5 on N6, about 12x14 px; the die as a flat square face with a single centred N1 pip, no 3-D block and no wedge.
5. Re-crop to 256x192 with the event-card frame, or get the spec amended to full screen. Either way, the name must match the delivered size.

---

## 3. door (Scene 5, closed)

| # | Criterion | Score | Note |
|:-|:-|:-|:-|
| 1 | Palette discipline | 6 | Warm light in Ember F4/F5/F6, not Hearthlight H (0% H). The d20 trio is present (N8 20 px with F5/F6). |
| 2 | Silhouette and readability | 9 | Door, studs, strap hinges, ring, hanging sign and lantern all read at 1x. |
| 3 | Scale, grid, technical fit | 7 | 640x360, binary alpha. Rain streaks are **baked into the source**. If runtime rain is drawn over it, as on the title, the rain doubles and the baked streaks never move. |
| 4 | Outline and line quality | 7 | The hinges and arch are clean. The carved flagon on the sign has letter-like interior marks (reads as "IM" at 4x). |
| 5 | Pixel cleanliness | 6 | The plaster panels are blotchy N4/N5/C2 mottle. There is speckle in the cobbles and on the left wall. |
| 6 | Light, form, material | 7 | Oak, iron, stone, plaster and wet cobbles are distinct, with good reflections. "Light knifing out round the frame" appears only on the latch side and sill; the top and hinge side are dark. |
| 7 | Value hierarchy in context | 7 | The wall lantern is brighter and bigger than the door's light, so it pulls the eye off the door. |
| 8 | Style and set consistency | 8 | Half-timber and slate match the title exterior. |
| 10 | Originality and world fit | 7 | Matches the mood row. Horseshoe, water butt and potted plants are generic dressing. |
| | **Overall** | **7.1** | **FIX** |

Fixes, ranked by impact (edit):

1. **Hearthlight remap.** All warm pixels that are emitted or reflected light (door crack, grille window, lantern, right window, cobble reflections): F4 to H4, F5 to H5, F6 to H6, and W4/W5 inside light pools to H3/H4. This matches the title exterior and the door mood row, and removes the F5/F6 + N8 trio in one step. Remove the 20 N8 pixels or make them H6.
2. **Knife the light round the whole frame.** A 1 px H5 line with a 1 px H4 outer step along the top of the arch and down the hinge side as well as the latch side, plus an H6 core at the latch gap and the sill. The door becomes the brightest edge in the frame.
3. **Tame the lantern.** Step the lantern's wall pool down one band (outer band to W2/H2, middle band to H3), so the door edge beats the lantern for value.
4. Strip the baked rain streaks (recolour to the surface under them) and let the runtime rain layer do it. If the baked rain must stay, turn runtime rain off for this scene.
5. Redraw the sign's flagon as one solid tankard silhouette (W1 on W3) with no interior marks. Merge the plaster mottle into 2 to 3 large clusters per panel.

---

## 4. door-open (Scene 5 after interact)

| # | Criterion | Score | Note |
|:-|:-|:-|:-|
| 1 | Palette discipline | 6 | As for door, with even more F5/F6 (F6 947 px). The tavern interior is the H ramp's home and should use it. |
| 2 | Silhouette and readability | 9 | Open door, interior and swung-in leaf all read. |
| 3 | Scale, grid, technical fit | 6 | **The surround is not pixel-locked to the closed frame.** 42,000 px outside the doorway differ between the two states (lantern, right window, wall, cobbles), so the crossfade shimmers everywhere instead of only the door changing. Baked rain, as above. |
| 4 | Outline and line quality | 7 | As door. |
| 5 | Pixel cleanliness | 6 | The interior is a soft smear. The chandelier and bottles are blobs. |
| 6 | Light, form, material | 7 | The flood across the step and cobbles works. It does not touch the jambs' outer faces, the plants or the water butt, which it would. |
| 7 | Value hierarchy in context | 9 | The eye goes straight through the doorway. |
| 8 | Style and set consistency | 7 | The hearth and chandelier fit, but nothing says "Hollow Flagon": no bar, and no clock above the bar, which caption 2 names. |
| 10 | Originality and world fit | 8 | Inviting and warm against the cold. The best emotional beat in the set. |
| | **Overall** | **7.2** | **FIX** |

Fixes, ranked by impact (edit):

1. **Lock the surround.** Build the open frame as the closed frame plus a masked patch: the doorway, the swung leaf, the step, the cobble flood and the light spill. Copy every other pixel from `door` exactly, so the crossfade changes only what the door changes.
2. **Hearthlight remap** as in item 3, fix 1, across the interior and the flood: hearth core H6, flames H5/H4, flood on the step H5 to H3 in stepped bands, and cobble reflections H4/H3.
3. **Make it the Flagon.** Add a bar line on the right with a round clock face above it (N7 face, N1 hands at a minute to midnight, about 7 px across, no numerals). That pays off caption 2. Firm up the chandelier into a clear ring with 4 candle points.
4. Let the spill reach the inner jamb faces and the nearest leaves of the potted plant with 1 to 2 px H3/H4 lit edges.

---

## 5. road (Scene 3, dry, dusk)

| # | Criterion | Score | Note |
|:-|:-|:-|:-|
| 1 | Palette discipline | 5 | The afterglow is painted in Blood F2 (4.7%) and Ember red F3 (1.5%). F3 is the hostile-tell colour (4.3), and F2 is "sparse" by rule. The mood row asks for Wine F1 and Dusk. Tan W4 in the horizon rims sits above the N4 far-layer cap. |
| 2 | Silhouette and readability | 7 | The Newcomer pops. The cart, signpost and tree read as silhouettes. The shrine and stone are too small to read (see item 7). |
| 3 | Scale, grid, technical fit | 6 | The road strip is 640x72 against a spec of 640x64. A static single backdrop replaces the specced far/mid parallax, which is accepted by the brief, but there is no depth when walking. |
| 4 | Outline and line quality | 5 | The road strip is three ruler-straight bands. The rut lips are dashed W3/W4 lines that read as **painted lane markings on a highway**. |
| 5 | Pixel cleanliness | 6 | The sky clusters are clean. The road gravel is a 1-px scatter. |
| 6 | Light, form, material | 5 | The road has no form: no ruts in depth, no crown, no stones with lit tops. The dusk light from the right horizon lights nothing on the ground. |
| 7 | Value hierarchy in context | 6 | Sky takes about 80% of the frame, and the red band competes with the Newcomer for the eye. The playable strip is a thin band at the bottom. |
| 8 | Style and set consistency | 5 | The sky is decent; the road strip is far cruder than everything else in the prologue. Props without outlines next to a crisp outlined Newcomer. |
| 10 | Originality and world fit | 5 | "Empty, windswept" works in the sky. The lane-marking road reads modern and breaks the world. |
| | **Overall** | **5.6** | **FIX** |

Fixes, ranked by impact:

1. **Redraw the road strip by hand (no regeneration).** An old unmended track: two wheel ruts that wander (1 to 2 px vertical drift every 30 to 60 px) in W1 with a W2 inner wall and a broken 1 px W3 lit lip on the far edge only, never dashed at a fixed interval. A grassy crown between the ruts (L1 base, L2 tufts). Embedded stones as 2x2 to 3x2 N4 clusters with an N5 top pixel. A ragged verge where grass breaks onto the road, not a straight line. Keep the 64 px height from the spec.
2. **Recolour the afterglow to the mood row.** F3 to F1 Wine, F2 to F1/W2, keep W3 only as a thin 1 px rim on cloud undersides nearest the horizon, and drop W4 to W3. Ember red must not appear in the sky.
3. **Composition.** Lower the horizon or raise the strip so the ground band is about 30% of the frame. Put one darker hill silhouette (N3/C2) between the sky and the road so the props stand against hills, not open sky.
4. Light the ground from the horizon: a 1 px W2/F1 rim on the right-facing tops of ruts and stones, fading out toward the left of the screen.

---

## 6. road-wet (after the rain cuts in)

| # | Criterion | Score | Note |
|:-|:-|:-|:-|
| 1 | Palette discipline | 5 | As dry. Puddles are cold Steel/Damp C3/C4 only. The mood row says the only warm light is the far light, and the GDD says puddles "catch light". |
| 2 | Silhouette and readability | 7 | As dry. |
| 3 | Scale, grid, technical fit | 6 | As dry. |
| 4 | Outline and line quality | 4 | Puddles are flat rectangular pills with hard straight edges. The dashed lane lines survive. |
| 5 | Pixel cleanliness | 6 | Clean but empty. |
| 6 | Light, form, material | 4 | The road just becomes N2 asphalt. The top verge band stays dry W2 and the grass is unchanged, so only part of the ground is wet. No specular on any surface. |
| 7 | Value hierarchy in context | 5 | The wet road (N2) merges with the N1 foreground grass band, and the playable strip loses its edge. |
| 8 | Style and set consistency | 5 | As dry. |
| 10 | Originality and world fit | 4 | "Drenched" does not come across from the ground. It looks like a tarmac road at night. |
| | **Overall** | **5.1** | **FIX** |

Fixes, ranked by impact (hand redraw, built on the new dry strip):

1. **Derive it from the new dry strip:** the same ruts and stones, darkened one step (W1 to N3/W1, W2 to W1), with standing water **in the ruts** (C1 body, C2 edge), shaped like the ruts, not rectangles.
2. **Puddles catch the far light.** In the right two-thirds of the strip, put 1 to 3 px H3/H4 glints on the far edge of each puddle, increasing toward the horizon light. Add C4/C5 1 px rain-ring glints on the near side. That makes the far light the only warm thing, per the mood row.
3. **Wet everything.** Verge band to W1/N3, grass tips to L1 with a 1 px C4 sheen on the tallest blades, stones with a C4 top pixel instead of N5. Keep a 1 px N4 lip between the road and the N1 foreground grass so the strip keeps its edge.
4. Remove the dashed lines in this variant too.

---

## 7. props (cart, shrine, signpost, tree, waymarker stone)

| # | Criterion | Score | Note |
|:-|:-|:-|:-|
| 1 | Palette discipline | 6 | On palette. Stray hostile/fire colours: one F4 pixel on the signpost's top arm, an F4 slash in the tree's hollow and F1 tips on the twigs. In a tree, an Ember-family point reads as an eye (4.3). |
| 2 | Silhouette and readability | 5 | Cart, signpost and tree read. The shrine reads as a birdhouse. The stone is a lump. |
| 3 | Scale, grid, technical fit | 4 | The stone is 17x20 against the spec's 24x32, and there is **one** stone instead of four notch variants (7, 5, 3, 1). The signpost is upright; the spec says leaning. |
| 4 | Outline and line quality | 5 | No outlines and no darkest-tone edging. Edges are jaggy on the cart body and signpost post. |
| 5 | Pixel cleanliness | 5 | Orphan F4 pixel on the signpost. Noise on the cart body. Stray coloured pixels on the tree. |
| 6 | Light, form, material | 6 | The cart cover has a lit top. The shrine and stone are flat. |
| 7 | Value hierarchy in context | 5 | W1/N3 on C1 sky is low contrast. The two story props (shrine, stone) disappear in the scene. |
| 8 | Style and set consistency | 6 | The tree is far more detailed than the other four. |
| 10 | Originality and world fit | 4 | The **tally notches are missing** (the stone has a single W1 dot), so the scripted countdown cannot be seen. The **dice cup is illegible** (a 2x3 W2 blob in the niche), and there is no dead candle. |
| | **Overall** | **5.1** | **FIX** |

Fixes, ranked by impact:

1. **Redraw the waymarker stone as four sprites at 24x32:** a weathered upright slab, N3 shadow, N4 body, N5 top-lit face, N6 top edge, with lichen L1/L2 at the foot. Tally notches as vertical 1x5 px N1 cuts with a 1 px N6 lit lower lip, grouped as tallies (seven = five with a cross-stroke plus two; five = gate; three; one). No numerals or letters.
2. **Redraw the shrine** at about 24x48: a roofed niche with a lit N5/N6 roof edge, and inside a readable **dice cup** (W2/W3 cylinder about 5x6 px with a W4 rim) beside a **dead candle stub** (N7 3x4 px, an N1 wick, no flame). Ideally a single N7 die with an N1 pip on the niche floor so "dice" reads at 1x.
3. **Clean the colours:** remove the signpost's F4 pixel and the tree's F4 slash and F1 twig tips (recolour to W1/N3). Lean the signpost 2 to 3 px off vertical as specced.
4. Give all five props a darkest-tone edge (W1/N2) and a 1 px top lip in N5 or W3, so they separate from the sky at 1x. Bring the cart up from N4/N5 noise to a clear 3-tone cover (N4, N5, N6).

---

## 8. arrival (small traveller on the title exterior)

| # | Criterion | Score | Note |
|:-|:-|:-|:-|
| 1 | Palette discipline | 8 | N1/N2 body, W5 scarf, W6 rim. Correct groups, master palette only. |
| 2 | Silhouette and readability | 6 | Reads as a figure with a trailing scarf, but the pose is a sprint (pumping arms, long stride). |
| 3 | Scale, grid, technical fit | 5 | 20 to 22 px meets the GDD's "about 20 px", but **it is out of scale with the painting**: the door is about 52 px tall and the bench seat about 15 px, so the traveller reads as a child. Height boils from 20 to 22 px between frames. Named `run_strip08` against a spec of a 4-frame walk. |
| 4 | Outline and line quality | 7 | Clean Ink silhouette. |
| 5 | Pixel cleanliness | 8 | No orphans. |
| 6 | Light, form, material | 6 | W6 rim on the head and scarf only. No rim on the shoulders or back (4.6.3). |
| 7 | Value hierarchy in context | 6 | A Soot body against the dark grass and wall base. Only the rim carries it, and the lit windows win. |
| 8 | Style and set consistency | 5 | A crisp sprite on a painterly plate is acceptable, but the scale breaks the set. |
| 9 | Animation | 5 | An 8-frame run where a 4-frame walk is specced, and a run gait in a walked scene. The hair jumps 2 px in frame 7. The scarf follow-through is good. |
| 10 | Originality and world fit | 6 | Scarf kept. Not cloaked, as specced. |
| | **Overall** | **6.2** | **FIX** |

Placement check: in `arrival_2x` the traveller stands right of the door, facing right (scarf trailing left), so it is walking **away** from the door. If the walk goes right to left past the first lit window to the door, the sprite must be flipped.

Fixes, ranked by impact:

1. **Rescale to the plate (spec change).** At the title's scale a person is about 36 to 40 px tall next to a 52 px door. Redraw at about 36 px, or move the walk path to the lane in the foreground and push the camera so the figure is plausibly near. The GDD's "about 20 px" needs amending: raise that with the game-designer.
2. **Redraw as a 4-frame walk** (contact, down, passing, up), with a weary, hunched stance, the hood or cloak up, and the scarf tail trailing 1 to 3 frames behind (5.2). A constant head height within 1 px, feet planted on the lane.
3. **Cloak and rim.** A hooded cloak shape in N2 with an N1 outline, a W6 rim along the hood, shoulder and leading edge, and a 1 px H4/H5 warm rim on the side facing the windows, so the figure separates from the wall at 1x.
4. Make sure the facing matches the walk direction (toward the door).

---

## AI artefacts noted

- coin: fused, melted fingers with no readable thumb; an unexplained red gash on the hand; a smeared fingernail; a wedge stuck to the die; letter-like marks in the flagon relief.
- door / door-open: letter-like marks inside the carved flagon on the sign.
- inn: smeared hands on the tinker; blobbed faces in the crowd.
- props: stray F4 pixels on the signpost and tree.
- No legible text, watermark or signature anywhere. No criterion 10 auto-fail, but the coin's and the sign's flagon marks must go before round 2.
