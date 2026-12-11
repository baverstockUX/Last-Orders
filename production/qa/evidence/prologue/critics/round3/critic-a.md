# Prologue art, round 3: critic A

Scored against `design/art/art-bible.md` Appendix A (sections 1, 2 prologue rows, 4.1 to 4.6, 5.1, 5.2, 8.2) and `design/gdd/opening-story.md` (Detailed Rules, Visual Requirements), with the standing decisions: coin as two full-screen stills (coin-a hand pushes the coin flagon up; coin-b hand gone, same coin die up, empty seat); no rain in stills; road = static sky + far layer at 0.35 (bottom at y 300) + near strip + foreground grass; wet road cuts in at once with wet layers; no runtime tint on stills; runtime point lights may add lantern pools; arrival traveller about 35 px, 4-frame walk. References: `backgrounds/title/far.png`, `ui_event-edrics-cellar_256x192.png`, `portraits/mara.png`.

Ship rule: overall 8.0 or better, no criterion below 6. Coordinates are 1x pixels in the shipped file unless marked "composite".

## Summary

| # | Item | R2 | R3 overall | Lowest criterion | Verdict |
|:-|:-|:-|:-|:-|:-|
| 1 | inn | 7.2 | 7.3 | 7 | FIX |
| 2a | coin-a | 7.1 | 7.4 | 7 | FIX |
| 2b | coin-b | 6.8 | 6.9 | **5** (cleanliness) | FIX |
| 3 | door (closed) | 7.6 | 7.8 | 7 | FIX (two small fixes from 8.0) |
| 4 | door-open | 7.7 | 7.6 | 6 (style) | FIX |
| 5 | road (dry composite) | 6.9 | 7.2 | 7 | FIX |
| 6 | road-wet (composite) | 6.4 | 7.2 | 6 (outline) | FIX |
| 7 | props | 7.0 | 7.3 | 7 | FIX |
| 8 | arrival traveller | 6.9 | 7.2 | 6 (silhouette) | FIX |

Nothing ships. Round 3 fixed the two biggest round-2 problems: the far light is now a farmhouse on the crest (no saucer), and the road's far layer scrolls. The waymarks no longer read as headstones or numerals. The door is closest to shipping. It needs a clean-up, not a redraw. Three items have new problems:

- **coin-b**: the hand's cast shadow was left on the table after the hand was removed.
- **door-open**: the new interior is a flat, three-value poster that no longer matches the painted surround.
- **traveller**: the hood reads as a **bird's beak**, and the scarf tail still reads as an arm holding a stick.

### Change-log claims checked in the pixels

| Claim | Result |
|:-|:-|
| Binary alpha, sizes, palette, no d20 trio | **Verified** (own scan; inn uses F5 0.1% in the lantern, no N8). |
| 0 orphans | **Verified** with wrap. Without wrap the far layers show 3 to 4 edge pixels at x 0 / 639 and near-wet 1, all joined across the seam. |
| coin-b differs from coin-a only inside the hand mask | **Verified**: 40,383 px, bbox x 0 to 352, y 0 to 270. |
| door-open differs from door only inside the patch | **Verified**: 40,133 px, bbox x 211 to 468, y 42 to 325. |
| Far layer capped at N4 | **Verified** (N4 0.8%, wet N3 max). Wet sky has no warm pixel (C1, C2, N3 only). |
| "Table calmed" in coin-b | **Not true where the hand was.** The revealed table (x 0 to 230, y 115 to 215) is 20.8% Ink, against 9.2% on the untouched table: the hand's shadow and its crack marks were left behind (item 2b). |
| Door step spill is "a stepped fan" | Rows 278 to 282 are **full-width straight H3 then H2 bands** across the step, which is banding. They do not follow the stones. |
| Traveller hood "no beak" | **Not met** at 1x or 4x (item 8). |
| Inn clean-up | Purse, coat, tinker and faces are done as described. Small clusters (2 px or fewer) **rose** from 182 to 254, concentrated in the scarf and hearth (x 480 to 640, y 90 to 270). |

---

## 1. inn

| # | Criterion | Score | Note |
|:-|:-|:-|:-|
| 1 | Palette | 8 | Ash/Pewter dominant (N4 to N6 44%), Dark oak, one small Flame. On the mood row. |
| 2 | Silhouette | 7 | The tinker's face now reads well (white beard, brow, eyes under the hat): fixed. The purse is no longer a mouse, but at about 18 x 14 (x 366 to 396, y 266 to 280) it is a W2 blob on a W3 table, and its frilled Ink neck reads at zoom as a beetle's legs. The story's "empty purse" is barely findable at 1x. |
| 3 | Technical | 8 | |
| 4 | Outline | 7 | Clean Ink round the Newcomer and tinker. The rest is still quantised paint-over edges. |
| 5 | Cleanliness | 7 | The coat claw is gone, the coat is now in deliberate C2/C3/C4 shapes, and the faces are hand-placed. The scarf is still a W3/W4/W5 mottle, and 254 clusters of 2 px or fewer remain (50 in x 480 to 560, y 90 to 180 alone). |
| 6 | Light | 7 | The lantern is now the warmest light and pools on the tinker. The scarf has no top-key structure. |
| 7 | Value | 7 | The window (x 330 to 410, y 35 to 105) is still the largest bright block and ties with the scarf. The tinker, who speaks, is third. |
| 8 | Style | 7 | The crowd as flat smoky masses is a good choice. The foreground scarf and barrel are still cruder than Mara's portrait. |
| 10 | Originality | 8 | |
| | **Overall** | **7.3** | **FIX** |

Fixes, ranked by impact:

1. **Clean the scarf** into 3 tones plus a highlight: W3 shadow down the inner fold and under the knot, W4 body, W5 on the tops of folds, W6 rim only on the top edge (5.2, 4.6.3). Hang it in 3 or 4 long vertical fold shapes (6 px or more), not blots. This alone removes most of the 254 small clusters.
2. **Make the purse the readable story object.** Enlarge it to about 24 x 18. Put a W4 top light on its shoulder and a W1 cast shadow 2 px to its right on the table, so it separates from the W3 board. Replace the Ink frill with a W1 gathered neck (3 or 4 short pleats) and keep Ink only for the open crescent mouth.
3. Step the window down once more: N6 to N5 across the panes, with N6 only on the top row of each pane and the mullion edges. The tinker's lantern pool then wins among the background figures.
4. Merge the remaining speckle on the hearth stones (x 560 to 640, y 180 to 270) into whole stones with one N5 top step each.

## 2a. coin-a

| # | Criterion | Score | Note |
|:-|:-|:-|:-|
| 1 | Palette | 8 | |
| 2 | Silhouette | 7 | The coin is now central and reads. The flagon relief reads as a mug. But the coin is about 100 px across against fingertips of about 20 px: five fingertips wide. With a 5 to 8 px tall edge it reads as a **tin lid or a draughts piece**, not a coin. |
| 3 | Technical | 8 | |
| 4 | Outline | 7 | Clean coin ellipse and milling. The relief is a W2 line drawing on flat N6, with no raised edge: still an engraving, not a relief. |
| 5 | Cleanliness | 7 | The table is calmer. The hand (x 90 to 300, y 30 to 220) is still a camouflage of W3/W4 blots rather than planes. |
| 6 | Light | 7 | Silver, wood and skin are distinct. The hand has no key-light structure: knuckle tops are no lighter than the sides. |
| 7 | Value | 8 | Fixed: the coin's N7 rim is the brightest mark, the window is stepped down and the mug recedes. The eye lands on the coin. |
| 8 | Style | 7 | |
| 10 | Originality | 8 | |
| | **Overall** | **7.4** | **FIX** |

Fixes, ranked by impact:

1. **Resize the coin to the hand.** Scale the coin to about 60 to 65 px across (about 3 fingertips) with the edge 3 px tall, centred under the index and middle fingertips. This keeps it central and makes it a coin. Apply the identical change in coin-b.
2. **Re-shade the hand by planes.** Each finger gets a W4 top plane and a W3 side plane, with W2 between the fingers and under the fingers onto the coin. Put a W5 rim on the knuckle tops only, and limit wrinkles to 1 or 2 short W2 strokes per knuckle. Remove the free-floating W4 blots on the back of the hand.
3. **Raise the relief.** Draw an N7 1 px line along the upper-left edges of the flagon, an N5 line along its lower-right edges, and an N6 fill. Drop the W2 outline except at the handle hole.

## 2b. coin-b

| # | Criterion | Score | Note |
|:-|:-|:-|:-|
| 1 | Palette | 8 | |
| 2 | Silhouette | 7 | The die face now reads as a square face with one pip: fixed. It is small (about 22 x 13). The empty chair reads. |
| 3 | Technical | 8 | The lock is verified. |
| 4 | Outline | 7 | |
| 5 | Cleanliness | **5** | **The hand's shadow and crack marks were left on the table** (x 0 to 230, y 115 to 215, 20.8% Ink, twice the untouched table's rate). They read as burn marks or scrawl in the half of the frame the eye now searches for the missing man. The wet trail left of the coin (about x 215 to 250, y 225 to 235) is a dashed N6/N3 line that reads as a thread. |
| 6 | Light | 6 | The shadow of a hand that is not there is a light-logic error. |
| 7 | Value | 7 | The coin wins, but the Ink scribble pulls the eye left. |
| 8 | Style | 7 | |
| 10 | Originality | 7 | "His stool was empty" lands. |
| | **Overall** | **6.9** | **FIX** |

Fixes, ranked by impact:

1. **Repaint the revealed table** (inside the mask, x 0 to 300, y 110 to 230) as coin-a's calmed grain: W1/W2/W3 runs of 8 px or more along the board direction, with Ink only on the two or three board seams that continue from coin-a's visible table. Remove every Ink blot that is not a seam.
2. **Make the wet trail read as wet.** Use a 3 to 4 px W1 smear with broken N5 edge pixels and one 3 to 4 px N6 glint near the coin. No regular dashes.
3. Enlarge the die face with the coin resize (coin-a fix 1) to about 18 x 11 in the smaller coin, so it stays the same share of the face. Make the pip a solid 3 x 2 Ink pixel group, not the eased cross.

## 3. door (closed)

| # | Criterion | Score | Note |
|:-|:-|:-|:-|
| 1 | Palette | 8 | |
| 2 | Silhouette | 9 | |
| 3 | Technical | 8 | |
| 4 | Outline | 7 | The arch now steps consistently. Along the latch side (about x 403 to 410, y 60 to 275) the H5 line is fringed with scattered H3 pixels on the plank, which makes a fuzzy painted edge. |
| 5 | Cleanliness | 7 | 70 small clusters, mostly in the cobbles and the right-hand stones. The step spill is banded (see below). |
| 6 | Light | 8 | Fixed: the lantern is redrawn clean with no halo, and the frame light varies (latch side and sill strongest, hinge side broken at the straps). It reads as light escaping, not neon. |
| 7 | Value | 8 | The grille and latch-edge light now lead, then the lantern, then the stepped-down window. |
| 8 | Style | 8 | |
| 10 | Originality | 7 | The mood row is met. The horseshoe and potted plants are still generic dressing (knocker not done). |
| | **Overall** | **7.8** | **FIX** |

Fixes, ranked by impact (fixes 1 and 2 bring it to 8.0):

1. **Break the step-spill bands.** Rows 278 to 282 run straight H3/H2 across the whole step (x 263 to 410). Let the light fall only on the step stones' top faces, as H3 on the 2 or 3 stones nearest the latch and H2 on the next, with the joints between stones staying N2/C1. Keep the latch-side bias. This is the last painted gradient in the file (4.6.5, 8.2 banding).
2. **Clean the latch-side fringe.** Make it one continuous 1 px H5 line with one H4 column inside it at the ring and below. Remove the loose H3 pixels on the plank (x 403 to 410). Merge the cobble speckle in y 300 to 360, outside the reflection columns, into whole stones.
3. Optional, for criterion 10: replace the horseshoe with a story mark, such as an iron flagon-shaped knocker or a chalk tally on the lintel. Never letters.

## 4. door-open

| # | Criterion | Score | Note |
|:-|:-|:-|:-|
| 1 | Palette | 8 | |
| 2 | Silhouette | 8 | Fixed: the swung-in leaf (x 266 to 279) is drawn and reads. The stray jamb object is gone. |
| 3 | Technical | 8 | The lock is verified. |
| 4 | Outline | 8 | The interior lines are clean and straight. |
| 5 | Cleanliness | 7 | The interior is clean. The surround carries the door's cobble speckle. |
| 6 | Light | 7 | The step flood works. The room is one flat H3 wall with no source: no hearth, and nothing lighter round the chandelier's flames. The floor's H4 trapezoid reads as a carpet runner, not light. |
| 7 | Value | 9 | |
| 8 | Style | **6** | The interior is now a three-value vector poster: three identical seated silhouettes in a row, evenly spaced bottles. It is a different hand from the painted surround and from the lit windows of `title/far.png`. |
| 10 | Originality | 7 | The clock pays off caption 2. But "crowded, golden, smoky, alive" (the tavern row) and "people who had been laughing for a very long time" have become three stiff mannequins at an empty bar. |
| | **Overall** | **7.6** | **FIX** |

Fixes, ranked by impact:

1. **Bring the room to life and to the set's hand.** Vary the figures: one standing at the bar with a tankard raised (H4 rim on the arm and tankard), one in three-quarter profile with the head tipped back laughing, a figure behind the bar, and different heights and widths. Overlap them so the room reads crowded. Keep them H1 with H4/H5 tops, but give each a second value (H2) for the far shoulder, so they are not cut-outs.
2. **Light the room from a source.** Add a hearth glow edge at one side of the opening: a band of H4 hard-stepped onto the near wall plane and floor boards on that side, in shapes that follow surfaces, not rings. Raise the wall to H4 in a hard-edged patch directly round the four flames (the ceiling and beam above them only).
3. **Replace the floor trapezoid** with floorboards (H2 lines converging toward the bar) and an H4 sheen on the board tops nearest the door.
4. Carry door fixes 1 and 2 into the surround.

## 5. road (dry composite)

| # | Criterion | Score | Note |
|:-|:-|:-|:-|
| 1 | Palette | 8 | |
| 2 | Silhouette | 7 | The waymarks now read as standing stones: fixed. At 1x the tallies merge into a jagged dark edge, so 7, 5, 3 and 1 cannot be counted (the countdown is the beat of caption 1). The shrine still reads as a mailbox or birdhouse at 1x (item 7). |
| 3 | Technical | 8 | Fixed: the field and ridges are on the 0.35 far layer, capped at N4, tileable. |
| 4 | Outline | 7 | The ruts wander and pinch, and the grass is in islands. At 1x the strip is still four stacked horizontal bands, and the field's boundaries are long straight 1 px Ink diagonals. |
| 5 | Cleanliness | 7 | |
| 6 | Light | 7 | Fixed: rut lips, verge shadow, and stones with tops. |
| 7 | Value | 7 | The Newcomer pops. The lower third is still stripe-dominated. |
| 8 | Style | 7 | |
| 10 | Originality | 7 | Empty and windswept with gallows trees. The graveyard read is gone. |
| | **Overall** | **7.2** | **FIX** |

Fixes, ranked by impact:

1. **Break the strip's bands at 1x.** The green crown and the dark rut must not both run edge to edge. Let the crown vanish for 60 to 120 px stretches where the road is bare W2, and let the verge grass bite down into the road in 2 or 3 tongues 6 to 10 px deep per tile. Drop the dark rut to W1 (not N2) wherever it runs more than 80 px straight.
2. **Field boundaries:** break every diagonal hedge line into segments with 6 to 20 px gaps, and step them in irregular runs so they follow the ground rather than a ruler.
3. Tallies and shrine per item 7.

## 6. road-wet (composite)

| # | Criterion | Score | Note |
|:-|:-|:-|:-|
| 1 | Palette | 8 | The wet sky is fully cool. The far light is the only H. |
| 2 | Silhouette | 8 | Fixed: the far light is a gabled farmhouse with a chimney, seated on the crest. |
| 3 | Technical | 8 | |
| 4 | Outline | 6 | The wet strip adds long C2/C3 water lines that run the full width at 3 rows, so the road reads as lanes even more than the dry strip does. |
| 5 | Cleanliness | 7 | The puddles are shapes now, not confetti. They are uniform little lozenges. |
| 6 | Light | 7 | Glints on the puddles' far edges are right. |
| 7 | Value | 7 | Only the far light is warm, as the mood row asks, but at 48 x 24 with three tiny windows it is a faint payoff before runtime light. |
| 8 | Style | 7 | |
| 10 | Originality | 7 | The saucer is gone. "Drenched" still comes mostly from the sky. The road keeps the dry strip's brown and green, with blue lines on it. |
| | **Overall** | **7.2** | **FIX** |

Fixes, ranked by impact:

1. **Replace the full-width water lines** with water lying in the ruts in pieces: segments of 20 to 60 px with gaps, each a C2 body, a 1 px C3 top band and a C1 lip. Let some puddles be irregular (one edge straight along a rut, the other lobed) and of different sizes (8 to 40 px).
2. **Darken and cool the wet strip:** shift the crown's L1/L2 to L1/C1, and the road body to W1 with C1 in the hollows, so it reads drenched at 1x.
3. Give the farmhouse a little more presence: make the main window 3 x 3 (H5 with an H6 pixel), and draw a 1 px H3 sill line under it on the wall. Rely on the runtime point light for the halo.

## 7. props

| # | Criterion | Score | Note |
|:-|:-|:-|:-|
| 1 | Palette | 8 | |
| 2 | Silhouette | 7 | The far light and the stones are fixed. The tallies do not count at 1x. The shrine is a gabled box on a post with a wide open front: at 1x it reads as a birdhouse or a little roadside mailbox. Its contents read as a log, a white block and a stub. |
| 3 | Technical | 8 | |
| 4 | Outline | 7 | The tally bites are Ink and run 1 px apart on the 7-stone, so they merge into a serrated line. |
| 5 | Cleanliness | 8 | No spikes, no noise. |
| 6 | Light | 7 | The tree's lit line is done. The stones are N4/N5 with little underside. |
| 7 | Value | 7 | |
| 8 | Style | 7 | |
| 10 | Originality | 7 | No numerals: the risk is gone. The farmhouse adds story. |
| | **Overall** | **7.3** | **FIX** |

Fixes, ranked by impact:

1. **Make the tallies countable at 1x.** Leave at least 2 rows of lit N5 stone between notches, so 7 notches need a taller cut zone. Let them run on to the face as short slanted N3 cuts (not Ink), each 3 to 4 px long, with an N6 pixel on the cut's upper lip. The count should be readable as separate marks at 1x on the 7-stone.
2. **Make the shrine a shrine.** Build it in stone, not a wooden box: an N4/N5 stone pillar about 8 px wide and a small arched niche (rounded top, 1 px N2 voussoir line). Keep a little slate cap. Then draw the dice cup as a flared leather cup (W2 body, W3 top, W5 rim ellipse at the mouth) lying on its side, so it is not a log.
3. Give each stone an N3 underside 1 to 2 px tall above the grass, so they sit in the ground.

## 8. arrival traveller

| # | Criterion | Score | Note |
|:-|:-|:-|:-|
| 1 | Palette | 8 | |
| 2 | Silhouette | **6** | The hood's forward peak juts 3 to 4 px beyond the face, with the N1 hollow under it, so the head reads as a **bird's head with a beak**. In the arrival composite the three figures read as grey pigeons or plague doctors. The scarf tail leaves the back shoulder near-horizontal (about 10 to 15 degrees down), 7 to 9 px long: it still reads as an arm holding a stick. |
| 3 | Technical | 8 | 35 / 34 / 35 / 35 px, feet on row 47. |
| 4 | Outline | 7 | |
| 5 | Cleanliness | 8 | |
| 6 | Light | 7 | Fixed: N3/N4/N5 cloak, W6 rim on top and back, H4/H5 rim on the front. The straight parallel N3 fold lines read as banding. |
| 7 | Value | 7 | Fixed in practice: the N4 cloak and rims separate from the wall at 1x, although the body is under 3:1. |
| 8 | Style | 7 | |
| 9 | Animation | 7 | The hem swings and the head leans: the box-slide is gone. The legs show only 2 to 3 px below the hem, so the stride barely reads. |
| 10 | Originality | 7 | |
| | **Overall** | **7.2** | **FIX** |

Fixes, ranked by impact:

1. **Kill the beak.** Make the hood a rounded dome whose front edge drops near-vertically, overhanging the face by 1 px at most. The face hollow should be a vertical N1 slot of about 2 x 3 under that 1 px brow, with one W4 cheek pixel at its lower front corner so a face is implied. The back of the hood falls into the shoulders with no point.
2. **Make the scarf tail cloth.** Start it at the neck knot, not the shoulder. Angle it 35 to 50 degrees downward behind the back, 5 to 7 px long, 2 px wide at the root, tapering. Let it lift about 10 degrees on the up frame and trail on contact. It must never sit level with the shoulder.
3. Show the stride. Shorten the cloak hem by 2 px at the front, so the legs show 4 to 5 px on contact and passing, and give the boots a W3 toe pixel.
4. Break the fold lines: 2 folds of different lengths, curving into the hem, not parallel verticals.

---

## AI artefacts noted

- coin-b: the hand's shadow and cracks were left on the table after the hand was removed.
- inn: the scarf mottle. The purse's Ink frill reads as legs at zoom.
- door: H3 fringe along the latch line. The banded step spill.
- No legible text, watermark or signature anywhere. The tally notches no longer read as numerals.
