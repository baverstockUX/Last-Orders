# Prologue art, round 4: critic A

Scored against `design/art/art-bible.md` Appendix A (with sections 2 prologue rows, 4.1 to 4.6) and `design/gdd/opening-story.md` (The script, Visual Requirements), with the same standing decisions as round 3. Ship rule: overall 8.0 or better, no criterion below 6. Coordinates are 1x pixels in the shipped file unless marked "2x" (evidence preview) or "composite".

**Method note.** This session had no shell, so I could not run Python/PIL. Every claim below was checked by eye in the 1x, 2x, 4x and 6x evidence images, against the round 3 images where useful. Pixel counts and lock diffs therefore remain **unverified by me**, not refuted. Before sign-off, run a diff script for the two locks (coin-b vs coin-a, door-open vs door) and the palette scan, and attach the output.

## Summary

| # | Item | R3 | P | S | T | O | C | L | V | St | An | Or | R4 overall | Lowest | Verdict | Beat lands? |
|:-|:-|:-|:-|:-|:-|:-|:-|:-|:-|:-|:-|:-|:-|:-|:-|:-|
| 1 | inn | 7.3 | 8 | 7 | 8 | 7 | 8 | 7 | 8 | 7 | n/a | 8 | **7.6** | 7 | FIX | Yes: cold crowded inn, tinker under lantern, traveller's back. The purse is still easy to miss. |
| 2a | coin-a | 7.4 | 8 | 8 | 8 | 7 | 7 | 7 | 8 | 7 | n/a | 8 | **7.6** | 7 | FIX | Mostly: hand pushes a silver coin. The flagon face does not read as a flagon. |
| 2b | coin-b | 6.9 | 8 | 8 | 8 | 7 | 6 | 7 | 8 | 6 | n/a | 8 | **7.3** | 6 | FIX | Yes: die with one pip, empty chair. The left half looks like a different picture. |
| 3 | door (closed) | 7.8 | 8 | 9 | 8 | 8 | 8 | 8 | 8 | 8 | n/a | 7 | **8.0** | 7 | **SHIP** | Yes: oak door, studs, carved flagon sign, light knifing round the frame, wet step. |
| 4 | door-open | 7.6 | 8 | 7 | 8 | 8 | 8 | 7 | 9 | 7 | n/a | 8 | **7.8** | 7 | FIX | Mostly: flood, clock, a drinker. "Laughing for a very long time" does not read. |
| 5 | road (dry composite) | 7.2 | 8 | 7 | 8 | 7 | 8 | 7 | 8 | 7 | n/a | 8 | **7.6** | 7 | FIX | Partly: empty dusk road, cart, shrine. The countdown cannot be counted. |
| 6 | road-wet (composite) | 7.2 | 8 | 8 | 8 | 7 | 7 | 7 | 8 | 7 | n/a | 8 | **7.6** | 7 | FIX | Yes: cold, drenched, one warm house on the crest. |
| 7 | props | 7.3 | 8 | 7 | 8 | 7 | 8 | 8 | 7 | 7 | n/a | 8 | **7.6** | 7 | FIX | Partly: the shrine is a shrine now. The dice cup reads as a keg and the tallies do not count. |
| 8 | arrival traveller | 7.2 | 8 | 7 | 8 | 7 | 8 | 7 | 8 | 7 | 7 | 7 | **7.4** | 7 | FIX | Yes: a small cloaked figure at the lit inn. The scarf tail still reads as an arm. |

Key: P palette, S silhouette, T technical, O outline, C cleanliness, L light, V value, St style, An animation, Or originality.

**One item ships (door).** Every other item rose. Nothing is below 6, and coin-b is the only item with a 6. The round 3 blockers are all addressed: the ghost shadow, the beak, the poster interior, the striped road and the birdhouse shrine. The set is now held back by a layer of smaller read problems: objects that read as the wrong object at play size (dice cup, keeper, flagon relief) and two procedural textures that do not match the hand-painted surround (coin-b table, inn scarf).

## Change-log claims checked

| Claim | Result (by eye) |
|:-|:-|
| coin-b = coin-a outside the mask, 0 px | **Consistent**: background, mug, window and the right-hand table match between the 2x previews. Not diffed. |
| door-open = door outside the doorway | **Consistent**: sign, lantern, barrel, plants and cobbles match. Not diffed. |
| Traveller heights 35/34/35/35, feet on row 47 | **Consistent** in the 6x strip: one frame sits 1 px lower at the head and the boots share a baseline. Not measured. |
| Palette, binary alpha, 0 orphans | Not checked (no script). Nothing visibly off-palette or soft. |
| coin-b revealed table "0.0% Ink" | **Holds**: no hand shadow is left. But the new grain is a fine diagonal dash texture that reads as rain streaks or brushed metal next to coin-a's blotchy painted grain (item 2b). The changelog's own "a little more striated" understates it. |
| Wet trail "3 px tapering to 1" smear | **Not met at play size.** At 2x the trail left of the coin is still a hairline with light dashes and reads as a thread or a crack, in both frames. |
| Coin 62 px, coin brightest | **Holds.** It reads as a coin, and nothing in the frame is brighter. |
| Inn window stepped down (my round 3 fix 3) | **Done, but it overshot**, and my note shares the blame. The flat N5 panes with a central mullion now read as a **panelled cupboard or double door**, so the room has lost its stated daylight source ("flat ash daylight from a window"). |
| Inn scarf in 4 vertical folds | **Done**: the mottle is gone. The four folds are now near-identical parallel stripes, which reads as a knitted stripe pattern and looks mechanical. |
| Purse redrawn flat with cord to hand | **Done**, and the cord reads. At 22 x 11 it is still a small dark lump at 1x. |
| Door step stones and latch line | **Holds**: the step reads as separate stones warming toward the latch, and the latch line is clean. |
| door-open: six figures, hearth, chandelier patch | **Partly.** The standing drinker reads well. The keeper (about x 309 to 323) reads as **a large bottle** on the bar. The near-table head (x 352 to 384, y 238 to 275) reads as a jar. The laugher's thrown-back head does not read even at 2x. The hearth at x 397 to 402 reads as **a candle on the jamb**. The chandelier patch reads as a rectangular shade. |
| Road crown dies out, ruts wander, fewer stripes | **Holds**: the lower third is now a lit track with curving ruts. It is a clear improvement on round 3. |
| Far hedges stepped and segmented | **Holds**, but the field outlines are heavy dark stepped lines, so the far layer reads a little like terraces or a contour map. |
| Wet strip: water in pieces, darker, warm streaks | Water in pieces: **holds**. Darker: **holds**. Warm streaks: they are baked into a **tileable near strip** at fixed x, so they repeat every 640 px and will not line up with the far light, which moves at 0.35. This is a light-logic problem (item 6). |
| Tallies countable (7, 5, 3, 1) | **Not met at 1x.** The changelog's own rows give the 7-stone 6 cuts and the 5-stone 4 cuts, so the count depends on a 1 px Ink five-gate slash. I could not resolve that slash even in the 6x preview. At play size the stones read as 6, 4, 3 and 1 notches, or simply as "notched". |
| Shrine rebuilt in stone with niche | **Holds**: it reads as a stone wayside shrine, no longer a birdhouse. |
| Dice cup flared, mouth right | **Not met in the read.** At 6x it is a straight-sided brown cylinder with a light rim on its side, and it reads as a **small keg or tankard** lying down. It also overhangs the ledge's left end. |
| Far light: 40 warm px, door slot | **Holds**: it reads as a lit farmhouse on the crest and makes no face. |
| Traveller: hood without beak, scarf from knot | Hood: **beak gone**. The front now reads as a peaked cap or helmet rather than a hood. Scarf: still a spur that leaves the silhouette at shoulder height and points back. In `arrival_crop4x` and at 2x it **still reads as an arm reaching back**. |

---

## 1. inn: FIX (7.6)

The scarf mottle and speckle are cleaned up (cleanliness to 8), the tinker's new round hat and pot make him a tinker, and the traveller and scarf now lead the eye, then the tinker under the lantern (value 8). Light drops to 7 because the window no longer reads as a window, so the "flat ash daylight" has no source.

1. **Make the window a window again, still dim.** Keep the panes N5 but make the upper third of each pane N6, as sky. Draw the glazing bars as a W2 cross with an N3 shadow side, so it reads as a sash, not a door. Add a 1 px N6 sill line and a hard-edged N5 light patch on the floor or the nearest table below it, 2 or 3 stepped bands. Keep N7 out. The lantern still wins because it is warm.
2. **Make the purse findable at 1x.** Enlarge it to about 26 x 14. Show the collapsed dip as a clear W1 notch in the top edge, and put a 3 to 4 px W4 top light either side of it. Push the W1 cast shadow 3 px right so it separates from the W3 board. Keep the W5 cord.
3. **Break the scarf's stripe pattern.** Vary the folds (for example 6, 11, 8 and 14 px wide), start their tops at different rows (stagger 3 to 8 px), and let one fold pass behind another for 10 to 15 px, so it reads as hanging cloth, not a ribbed pattern.

## 2a. coin-a: FIX (7.6)

The coin is now the right size, thin and brightest (silhouette 8). The hand reads by planes.

1. **The flagon relief reads as a boxed glyph** (at 2x like a framed letter, which is a text risk to keep away from). Redraw it about 26 x 16 as a tankard silhouette: a tapering body, a 1 px lid line, and a clear open D-handle loop on the right with Char in the hole. Remove any straight frame around it. Keep N7 on the upper-left edges and N5 on the lower-right.
2. **Make the trail a smear at play size.** For the 20 px nearest the coin, make it a solid N2 body 3 px tall, then 2 px for 12 px, then 1 px. Put the N6 glint as one 4 x 1 run on its top edge by the coin and an N5 run of 3 px further back. No alternating light and dark dashes along its length. Apply the same pixels in coin-b.
3. **Soften the knuckle creases.** The Dark oak crease marks on the backs of the fingers (around x 130 to 200, y 70 to 170) read as holes or blots at 2x. Make each one a 1 px arc 3 to 4 px long with a W4 pixel on its upper lip.

## 2b. coin-b: FIX (7.3)

The ghost shadow is gone and the die face reads. The table revealed inside the mask is now a different texture from the rest of the table, and the wall above it is a flat block.

1. **Repaint the revealed table in coin-a's hand.** Replace the fine diagonal dash grain (x 0 to 360, y 115 to 230) with blotch shapes sampled from coin-a's own untouched table (W2 and W3 patches 6 to 20 px long, W1 between them), sheared to the board slope. Then continue one or two Ink board seams from the right-hand table leftward across it at the same slope. A seamless board reads as invented.
2. **Fill the empty wall where the arm was** (about x 0 to 145, y 0 to 115). It is one flat dark block with a single line. Continue the right side's dim background into it: one or two N3/N4 seated silhouettes or wainscot planks with an N4 top edge, kept under N4.
3. **Wet trail as in coin-a fix 2.**

## 3. door (closed): SHIP (8.0)

Both round 3 fixes landed. The step now takes light stone by stone toward the latch, the latch line is one clean line, and the speckle is down. At 1x this is the strongest image in the set.

Optional, for originality (currently 7): replace the horseshoe with a story mark, such as an iron flagon knocker or a chalk tally over the lintel. Never letters.

## 4. door-open: FIX (7.8)

The room is now a varied, overlapping crowd on boards, and the standing drinker raising a tankard is the best figure in the prologue. The surround is the shipped door. What holds it back is that three of the six figures and the hearth read as objects.

1. **Fix the figures that read as objects.** Keeper (x 309 to 323): give him shoulders 3 to 4 px wider than his head with a 1 px neck notch, and one forearm with a tankard breaking his outline on the hearth side. Near-table figure (x 352 to 384): add a hat brim or a turned head with an H4 cheek and ear rim, and a sloping far shoulder in H2, so he is not a rounded jar. Laugher: tilt the whole head 2 px back with the chin as the highest point of an H5 rim, and raise one hand to the chest or the table edge with an H4 rim. The mouth notch alone does not carry it.
2. **Make the hearth a hearth.** Cut a 10 to 12 px wide arched mouth into the right wall in H1 stone with an N2 voussoir line. Put three H5 tongues with H6 cores inside it, and lay a hard-stepped H4 band on the floor in front of it in 3 bands. At present it reads as a candle on the jamb.
3. **Reshape the chandelier patch.** Group the rows into 3 or 4 steps that widen downward (about 10, 16, 22 and 26 px half-widths). Leave no straight bottom edge, so it reads as light spilling from the flames onto the ceiling and wall, not a lampshade.

## 5. road (dry composite): FIX (7.6)

The lower third is fixed: curving ruts, bare stretches and grass tongues, and no stacked bands. What remains is the countdown read and the far field's line weight.

1. **Make the countdown countable** (props fix 2). This is caption 1's beat.
2. **Lighten the far field's boundaries.** The stepped hedge lines are near-Ink and read as terraces or contour lines. Draw them in L1 or N2, one step darker than the field they bound, and drop every second short horizontal step so they flow.
3. **Give the bare road stretches some material.** Scatter 6 to 10 gravel and stone clusters per tile (3 to 5 px, N4 with an N5 top pixel and an N3 underside) along the crown and in the bare W2 stretches. The empty runs at x 26 to 89, 232 to 299 and 444 to 519 currently read as flat brown fill.

## 6. road-wet (composite): FIX (7.6)

Drenched now reads, and the farmhouse lands as the only warm thing. The problems are the baked warm streaks and a bright green line.

1. **Remove the baked warm streaks from the near-wet strip** (H3/H4 at x 437 to 440, 525 to 529 and 594 to 596). In a tileable strip at parallax 1.0 they repeat every 640 px and never line up with the far light at 0.35, so the road will show warm reflections where there is no light. Let the runtime point light do this, or put a single reflection on the mid layer at the farmhouse's fixed x.
2. **Drop the crown's top line to L1.** The full-width L2 line along the top of the strip (about y 595 at 2x composite) is the most saturated mark in a cold night frame and draws a ruler across the screen. Break it into pieces, as the dry strip now does.
3. **Merge the small water flecks.** Delete the C2/C3 flecks under 6 px. Keep fewer, larger pools (about 8 per tile, at least half of them 20 px or more), each with a C3 top band and a 1 px C1 lip on the near side.

## 7. props: FIX (7.6)

The shrine, ribbon, dead candle, stone undersides and farmhouse are all good. Two story objects do not read.

1. **Make the dice cup a cup.** Taper it: 3 px at the closed end, 7 px at the mouth, with straight Ink sides that converge and no band-like rows. Draw the mouth as an upright W4 oval rim 3 px wide by 6 px tall with a 2 x 4 Ink interior, and put one W5 pixel on the top of the rim. Move it right so its closed end sits on the ledge, not past it. Today it reads as a keg.
2. **Make the tallies count without the gate slash.** A 1 px slash is invisible at 1x, so the 5-stone reads as 4 and the 7-stone as 6. Cut the true number of separate notches: 7, 5, 3 and 1. On the 7-stone, put 4 on the lit left edge (rows 5 to 20, 4-row pitch) and 3 on the right edge offset by 2 rows, or use 3-row pitch with N3 cuts and an N6 lip. If the gate is kept, draw the slash 2 px wide in N2 with an N6 upper edge, and check that it reads at 1x.
3. **Thicken the ribbon.** At 1x the single F1 row reads as a crack. Make it 2 rows (F2 over F1), and lengthen the tails to row 42 with a 1 px kink.

## 8. arrival traveller: FIX (7.4)

The beak is gone, the hem is narrower and the stride shows. The figure reads as a small cloaked traveller at 2x.

1. **Fold the scarf tail against the back.** It still leaves the silhouette as a spur at shoulder height (rows 24 to 30), and at 1x and 2x it reads as an arm reaching back. Run the first 3 to 4 px down inside the back edge (W4 over the cloak's N4). Let only the last 2 to 3 px break the outline, at 60 to 75 degrees down. The flick still changes per frame.
2. **Break the front rim.** The H4 front rim is one unbroken column from shoulder to hem, so it reads as an orange stripe or a zip. Keep it on the hood, shoulder and upper chest (rows 14 to 28), break it under the arm, and use only 2 or 3 H4 pixels on the hem's front corner (rule 4.6.3: top and outer edges).
3. **Round the hood front.** It now reads as a peaked cap or helmet. Remove the brow pixel that sits forward of the dome's curve, so the front edge steps back 1 px per row from the crown, and cut the face slot 1 px deeper into the hood. The face then reads as inside a hood, not under a visor.

Note for game layout (not art): in the arrival composite the traveller faces and walks right while the door is to the left of all three positions. The lane should end at the door.

---

## AI and procedural artefacts noted

- coin-b: a procedural striated grain on the revealed table that does not match the painted table.
- inn: four mechanically regular scarf folds.
- road-wet: warm reflections baked into a tiling strip.
- No legible text, watermark or signature. The coin relief is at risk of reading as a boxed letter at 1x (coin-a fix 1).
