# Prologue art, round 4: Critic B (art direction and player experience)

Rubric: art bible Appendix A. Criterion 9 (animation) applies only to the traveller. Overall is the mean of the criteria scored. Ship rule: 8.0 or better overall, no criterion under 6, palette check passed.

The same decisions apply as in round 3: the coin is two full-screen stills, rain is drawn at runtime, the road is layered, the wet road is a hard cut, the stills get no runtime tint, runtime point lights are allowed, and the arrival traveller is about 35 px with a 4-frame walk.

## Method, and a limit on this round

**This session had no shell.** My tools were Read, Write, Glob and Grep, so I could not run the Python/PIL checks the brief asks for. Every claim below was checked by eye: the evidence PNGs at 1x, 2x, 4x and 6x, compared side by side with round 3. Count-level claims are **unverified this round**: lock pixel counts, palette and orphan counts, cluster counts, and exact heights. They are taken from the artists' own logs. Before anything is marked shipped, critic A or the lead should run the lock and palette scripts on the shipped files.

## Claims checked

| Claim (source) | How I checked | Result |
|:-|:-|:-|
| coin-b equals coin-a outside the hand mask, 0 px differ (changes-inn-coin) | Compared coin-a_2x with coin-b_2x by eye, right of x 362 and below y 267: mug, window, right-hand table, and the stray squiggle at about (430, 105) | **Consistent by eye.** Not verified per pixel. |
| door-open equals door outside the doorway patch (changes-door-road) | Compared door_2x with door-open_2x: sign, lantern, window, barrel, plants, cobbles outside the flood | **Consistent by eye.** Not verified per pixel. |
| Traveller heights 35, 34, 35, 35, feet on row 47 (changes-traveller-props) | Read off the 6x strip: crown at about row 13 (row 14 on the down frame), boots at row 47 | **Consistent.** |
| The coin is the brightest object in coin-a (inn-coin item 4) | Looked at 1x and 2x | **Holds.** |
| The coin edge is now thin, with no brown band | Looked at 2x | **Holds.** The coin sits on the table as a coin, not a lid. |
| The push trail reads as a wet sheen in both frames | Looked at 2x | **Does not hold to the eye.** It still reads as a 1 px dashed grey thread running left from the coin. The glint runs are too short and too thin to read as wet wood. |
| No Ink blots on the revealed coin-b table | Looked at 2x | **Holds.** But the replacement texture is a new problem (see 2b). |
| Die face scaled down with a solid pip | Looked at 2x | **Holds.** It reads at once as a die face set into the coin. |
| Inn purse is flat and empty, with its cord running to the hand | Looked at 1x and 2x | **Partly holds.** It is now flat (no kettle, no mouse), but at 1x it is a brown oval on a brown table and does not read as a purse. The hand it runs to is hidden behind the jug. |
| Tinker's pointed hat replaced, pot hung on his shoulder | Looked at 1x and 2x | **Holds.** The wizard read is gone. With the pack of pots at his feet, he reads as a tinker. |
| Door-open has six figures, a hearth source, and a textured wall | Looked at 2x | **Holds** for the standing drinker, the three seated backs, the brick courses and the hearth glow. The keeper reads as a tall bottle. The laugher's thrown-back head does not read at 2x. |
| Shrine rebuilt as a stone wayside pillar, with a dice cup, die, dead candle and ribbon | Looked at 6x and in road_2x | **Holds.** The birdhouse read is gone. |
| The five-gate slash is a 1 px Ink diagonal across the cuts | Looked at 6x | **Not visible to me** at 6x on the 7-stone. If the pixels are there, they do not read. |
| Far light has every opening lit, with 40 warm px | Looked at 6x and in road-wet_2x | **Holds.** It is the warm focus of the right half. |
| Warm streaks on the wet puddles | Looked at road-wet_2x | **Present but ineffective.** I find two or three orange dots; at 1x the road does not answer the light. |
| Traveller hood has no beak | Looked at 6x and 4x crop | **Holds.** No bird, no plague doctor. |
| Scarf tail never sits level with the shoulder | Looked at 6x and 4x crop | **Partly holds.** It is no longer level. But it is a thin 1 to 2 px line at about 45 degrees that juts out of the silhouette. At 4x it still reads as a short stick or a backward arm. |
| Palette, alpha, orphans, determinism (all three logs) | Not checkable without a shell | **Taken on trust** from check.py. By eye I saw nothing off-palette. |

## Summary

| # | Item | 1 Pal | 2 Sil | 3 Tech | 4 Line | 5 Clean | 6 Light | 7 Value | 8 Style | 9 Anim | 10 World | Overall | R3 | Verdict | Beat lands? |
|:-|:-|:-:|:-:|:-:|:-:|:-:|:-:|:-:|:-:|:-:|:-:|:-:|:-:|:-:|:-|
| 1 | Inn | 8 | 7 | 8 | 7 | 7 | 8 | 8 | 7 | - | 9 | **7.67** | 7.44 | FIX | Mostly. The tinker is now a tinker, and the fire, steam, crowd and scarf all land. The purse is flat but does not read as a purse at 1x. |
| 2a | Coin-a | 8 | 8 | 8 | 8 | 7 | 8 | 8 | 7 | - | 8 | **7.78** | 7.44 | FIX | Yes. A hand pushes a thin, tarnished coin. The flagon relief reads as a small box or glyph, not a tankard, and the trail reads as a thread. |
| 2b | Coin-b | 8 | 8 | 8 | 7 | 7 | 7 | 8 | 7 | - | 9 | **7.67** | 7.11 | FIX | Yes, strongly. Empty chair, die face, coin left behind. The revealed table is now a striated patch in a different hand. |
| 3 | Door, closed | 8 | 8 | 8 | 8 | 8 | 8 | 8 | 8 | - | 9 | **8.11** | 8.00 | **SHIP** | Yes, fully. |
| 4 | Door, open | 8 | 8 | 8 | 8 | 8 | 8 | 8 | 8 | - | 8 | **8.00** | 7.89 | **SHIP** (at the bar) | Yes. The flood, a lived-in room, a raised tankard, and the clock. |
| 5 | Road, dry | 8 | 8 | 8 | 7 | 7 | 7 | 7 | 7 | - | 8 | **7.44** | 7.22 | FIX | Yes. The shrine is now a shrine, and the stones, cart and signpost all read. The busy far field band and side-lit stones hold it back. |
| 6 | Road, wet | 8 | 8 | 8 | 7 | 7 | 8 | 8 | 7 | - | 8 | **7.67** | 7.33 | FIX | Yes. The far light is now the warm focus. The near strip is noisy with water flecks, and the road still does not answer the light. |
| 7 | Props | 8 | 7 | 8 | 8 | 8 | 7 | 8 | 8 | - | 9 | **7.89** | 7.56 | FIX (one edit away) | Yes. A shrine with a dead candle and a tipped dice cup tells the story. The tallies still do not count at 1x. |
| 8 | Arrival traveller | 8 | 7 | 8 | 8 | 8 | 8 | 8 | 7 | 7 | 7 | **7.60** | 7.00 | FIX | Yes, mostly. A hooded stranger walks to the door; the plague doctor is gone. The scarf tail still reads as a stick. |

**Two items ship: the closed door and the open door.** Every other item rose again, by 0.2 to 0.6 points. No criterion is under 6, and the lowest is 7.

**All three round 3 misreads are fixed:**
- the beaked hood;
- the birdhouse shrine;
- coin-b's ink blots.

**The remaining blockers are smaller and specific:**
- the purse at 1x;
- the coin's relief and trail;
- the coin-b table texture;
- the road's far field band and prop lighting;
- the wet strip's noise;
- the tally read at 1x;
- the scarf tail.

---

## 1. Inn: 7.44 → 7.67, FIX

**What improved.**
- **Tinker.** The round, dented hat and the pot on his shoulder make him a tinker, not a wizard. The raised hand still says "holding court". Criterion 10 goes up to 9, because the pack of pots under his table adds story.
- **Scarf.** It is now 3 tones plus a highlight with vertical folds, the strongest material in the frame.
- **Window.** It is stepped down, so the lantern is the warm key.
- **Speckle.** The 2 px speckle on the walls and hearth is clearly reduced.

**Still weak.**
- **The purse at 1x.** It is now flat, which kills the kettle and mouse reads. But at 1x it is a 22 x 11 brown oval on a W2/W3 board. Its darkest tones (W1, W2) match the table, and its only light is two N6 pixels. It reads as a small dish, an ashtray or a leaf. The cord runs towards the jug, and the hand is hidden behind the jug, so the purse is not tied to the traveller. "An empty purse" is still carried by the caption, not the picture.
- **Floor speckle.** Between the tables (about x 150 to 330, y 225 to 300) the boards still carry scattered N5 and N6 flecks of 1 to 3 px across the grain. They read as quantisation noise, not wet sheen.
- **The scarf tail is too regular.** Four parallel, evenly toned, ruler-straight folds running to a fringed hem read as a striped blanket or corduroy. It is the most hand-made thing in the frame, and also the most mechanical.

**Fixes, ranked by impact:**
1. **Make the purse read by value (edit).**
   - Raise the top face from W2 to W3, with a 1 px W4 top light along the fold, so it separates from the board.
   - Draw a closed Ink outline all round it.
   - Open the mouth towards the camera as a 2 x 4 Ink void with a 1 px W4 lip above it. An empty purse is a dark opening, and that is what reads at 1x.
   - Move the drawstring so it ends at a visible part of the Newcomer's sleeve cuff (C3, right of the jug). Do not run it into the hidden hand.
2. **Clean the floor (edit).**
   - In x 150 to 330, y 225 to 300, merge every N5 and N6 run shorter than 4 px into the board colour round it.
   - Keep only wet-sheen runs of 4 to 10 px that lie along the grain, at most 6 in that box.
3. **Break the scarf's stripes (edit).**
   - Let two of the four Honey crests stop 6 to 10 px short of the hem.
   - Add one diagonal twist (a 2 px Oak crease crossing two folds) where the tail passes the chair back.
   - Vary the fold widths to 8, 14, 9 and 16.

## 2a. Coin-a: 7.44 → 7.78, FIX

**What improved.**
- **Coin edge.** It is now 3 px with a 1 px Ink contact line. It sits on the wood as a coin.
- **Coin face.** The Pewter face has a Bone rim, scuffs and a tarnish arc, so it reads as tarnished silver.
- **Brightness.** It is the brightest object in the frame.
- **Hand.** It is in planes; the free-floating Tan blots are gone.

**Still weak.**
- **The relief does not read as a tankard.** At 2x the 22 x 11 relief is a small square glyph (a box, or a "B"). The handle hole is too small to read, so there is no handle, and the shape is wider than it is tall. The caption names "a flagon on one face", but the picture does not show one.
- **The trail is a thread.** The Soot smear tapers to 1 px and the glints are 3 to 6 px of N5 and N6. Together they read as a dashed line running from the coin, not wet wood.
- **The right-hand table is blotchy.** About x 330 to 530, y 130 to 300 has Oak and Tan blotches that do not follow the grain. There is also a stray dark squiggle at about (430, 105) beside the mug, in both frames.

**Fixes, ranked by impact:**
1. **Redraw the relief as a tankard silhouette (edit).**
   - Body about 12 x 9 inside the face. Handle on the right: a C-loop 3 px wide in N5, with a 2 x 3 Char hole.
   - Lid: a 1 px N7 lip overhanging the top-left by 1 px. Foot: a 1 px Ash line.
   - Keep the struck lighting (Bone on the top-left edges, Ash on the bottom-right).
   - Test it: the handle loop must read at 1x.
2. **Make the trail a band, not a line (edit, both frames).**
   - Paint a 4 to 6 px band of darkened wet wood (W1 over the W2 board) running 40 px back from the coin.
   - Put the glints only on its upper edge: 3 runs of N5, 5 to 8 px each.
   - Remove the continuous 1 px Soot core.
3. **Calm the right-hand table and remove the squiggle (edit, both frames).**
   - Apply a 1 x 9 grain mode filter at the board slope in x 330 to 530, y 130 to 300.
   - Delete the dark mark at about (430, 105).
   - Both changes are outside the hand mask, so the lock holds if they go into the shared base.

## 2b. Coin-b: 7.11 → 7.67, FIX

**What improved.**
- **Ink blots.** They are gone (the artist reports 0.0% Ink in the revealed table).
- **Hand shadow.** It is now inside the mask, so no shadow is left without a hand.
- **The story.** The die face, the empty chair and the untouched ale make this the strongest story frame in the set (criterion 10 at 9).

**Still weak.**
- **The revealed table is a different material.**
  - Left of about x 340 the board is covered with dense, short, parallel Oak streaks on Char. It reads as raking light or hatching.
  - Right of the mask the board is broad, mottled planks with seams.
  - The join is visible as a change of hand.
  - The streaked area is also brighter and busier than the same table in coin-a, where it sat in shadow. The left half now lights up just as the eye should settle on the coin (criteria 6 and 8).
- **The revealed board has no seams.** The rest of the table is planks, so this area reads as a single slab.
- **The same relief and trail as coin-a.**

**Fixes, ranked by impact:**
1. **Rebuild the revealed table to match the rest (edit, inside the mask).**
   - Halve the density of the Oak streaks and lengthen them to 10 to 30 px along the board slope.
   - Add 2 Ink plank seams at the slope (0.27), spaced like coin-a's seams at the right (about 45 px apart). Invented seams are better than none here.
   - Drop x 0 to 120 one step (Oak to Dark oak, Dark oak to Char), so the left falls off as it does in coin-a.
2. **Carry over the coin-a relief and trail fixes.** Because of the lock, they apply here too.
3. **Quieten the wall behind the chair (edit, optional).** x 0 to 140, y 0 to 110 is a flat field with one horizontal band. One N3 wainscot rail or a dim N4 back at a far table would make it read as a room, not an unfinished area.

## 3. Door, closed: 8.00 → 8.11, SHIP

**What improved.**
- **Step.** It is laid as separate stones, and the light lands stone by stone towards the latch. That fixes my round 3 polish note on the thin spill.
- **Latch-side fringe.** It is clean.
- **Speckle.** The barrel, ivy and plant speckle is visibly reduced, so criterion 5 goes up to 8.

Nothing blocks. The knocker can stay out.

## 4. Door, open: 7.89 → 8.00, SHIP (at the bar)

**What improved.**
- **The room is lived in.**
  - A standing drinker in profile raises a tankard; it reads at 2x.
  - Three seated backs are staggered, with a tipped hat and a hood leaning in.
  - A head and shoulders sits at a near table, cut by the sill.
- **Light.** The back wall has brick courses, the floor has converging boards, and an H4 band steps out from a hearth at the right. The light now has a source.
- **Clock.** It is untouched and still the only cool, light point in the room. It reads at once.
- **Hand.** The flat vector look of round 3 is gone. It now sits with the exterior's hand.

**Polish (not blocking).**
- The keeper behind the bar is a tall narrow shape that reads as a bottle or an urn. Widen his shoulders 2 px each side, with an H5 head top.
- The laugher's thrown-back head does not read at 2x. A 1 px H5 chin line tilted up would carry it.
- The near figure at the sill reads as a dark block. Give it a 1 px H4 rim on its hearth-side shoulder.

These would take the open door from 8.0 to about 8.3. None of them stops it shipping.

## 5. Road, dry: 7.22 → 7.44, FIX

**What improved.**
- **Shrine.** It is a stone wayside pillar. The birdhouse read is gone.
- **Road strip.** The crown dies out in three spans and a diagonal rut crosses it. At 2x the strip reads as a track with curving ruts, no longer as equal stripes.
- **Far layer.** The hedge crowns now stand on trunks.

**Still weak.**
- **The far field band behind the prop line is the busiest area at 1x.** About y 250 to 300 is a patchwork of dark fields, brighter green patches and long stepped dark hedge lines. Across the right half those lines still read as terraces or ramps. The stones and the shrine sit straight against it, so they compete with their ground (criterion 7).
- **Light direction (criterion 6).** The stones and the shrine are lit down their left edges (the shrine's left 2 columns are N5, its right 2 are N3). Bible 4.6.1 sets a top key, never from the side. This frame's only warm light, the Wine and Oak afterglow, also sits to the right, so the props are lit from the side opposite the sky.
- **Lower near strip.** Around y 315 to 340 at 1x, three near-parallel dark lines still run the whole width.

**Fixes, ranked by impact:**
1. **Calm the far layer behind the props (edit, `road_far.py`).**
   - In the 24 px band directly behind the prop baseline, use 2 values only: N2 fields and N3 hedges.
   - Keep L1 only on hedge tops, and remove the brighter green patches.
   - Halve the number of stepped hedge lines on the right half, and keep each under 30 px long.
2. **Light the props from the top (edit, `props.py`).**
   - On each stone and on the shrine, put N6 on the crown and the top facets: the ledge top and the cap top.
   - Take the left edge column from N6 down to N5, keeping N6 only on the tally lips (they face up, so they stay correct).
   - Make the two side columns the same value (N4).
   - This also fixes item 7.
3. **Break the lower parallels (edit, `road_ground.py`).** Let each of the three lower lines pinch out for 30 to 60 px at staggered x positions, and wander 2 px.

## 6. Road, wet: 7.33 → 7.67, FIX

**What improved.**
- **The far light.** Every opening is lit, including a door slot with a ground spill. On the crest it is clearly the warmest thing in a cold frame, and the eye finds it at 2x. This is the beat's payoff, and it now lands.
- **Water.** The full-width water lines are gone.

**Still weak.**
- **Water flecks in the near strip.** Small C2 and C3 fragments in ruts and hollows, plus 8 to 40 px puddles, scatter over the whole strip. At 1x it reads as noise more than water (criterion 5).
- **The road does not answer the light.** There are 12 H3 and 5 H4 pixels in a 640 px tile, which is invisible at 1x. Also, because the strip tiles, the streaks repeat on the left of the screen as well, away from the light.
- **The wet far layer** reads as stacked stripes of C2 furrow dashes under the crest.

**Fixes, ranked by impact:**
1. **Fewer, bigger puddles (edit, `road_ground.py`).**
   - Per tile: two puddles of 40 to 60 px, 5 to 7 rows deep, plus three or four rut pieces.
   - Turn every C2 or C3 fragment under 6 px in the bed into W1 or N2.
2. **Hand the warm answer to runtime (spec, plus one art edit).**
   - Ask the game code for a runtime Hearthlight point light on the far light, so the lit puddles depend on where the light is in the world, not on the tile.
   - In the art, make the existing three streaks 5 to 7 px of H3 with a 2 to 3 px H4 core, so they read when the light is near.
3. **Thin the wet far layer furrows (edit, `road_far.py`).** Halve the C2 dashes, and keep a calm N2 band under the crest so the farmhouse sits on quiet ground.

## 7. Props: 7.56 → 7.89, FIX (one edit away)

| Prop | Verdict |
|:-|:-|
| Cart, signpost, tree | Unchanged, good. |
| Shrine | **Identity fixed.** It is a stone wayside pillar, with an arched niche, a roundel, a ledge, a dead candle and a Wine ribbon. At 6x the tipped cup reads with its open Tan mouth and the die rolled out of it. At 1x the cup is a brown blob. The stepped cap with a finial leans slightly towards a Japanese stone lantern; this is minor. Criterion 10 goes to 9: the candle with the dice cup left in its place is a story. |
| Waymarkers | The cuts are deeper and the lips catch the light. At 2x and up they read as carved notches. At 1x they still read as an eroded edge, not a count. I could not see the five-gate slash at 6x. |
| Far light | Good. Every opening is lit and there is no face. |

**Fixes, ranked by impact:**
1. **Top key light (edit).** This is the same as road fix 2, and it is the reason criterion 6 sits at 7.
2. **Make the count read (edit).**
   - Cut the notches in N2 instead of N3, for more contrast against the N5 body.
   - Draw the five-gate slash 2 px wide in N2 across the face of the stone, not only inside the bites, with its N5 lip below.
   - Check: the 7-stone and the 5-stone must look different at 1x.
3. **Make the cup's mouth read at 1x (edit).**
   - Make the Tan rim a closed oval ring (4 x 7), with a 2 x 4 Ink void inside and a Honey pixel on top.
   - Simplify the cap to a plain pitched gable with no stepped overhang, so the stone-lantern read goes.

## 8. Arrival traveller: 7.00 → 7.60, FIX

**What improved.**
- **Hood.** The beak is gone. The head is a rounded dome with a flat front and a cheek pixel.
- **Lean and hem.** The hem is 13 to 14 px, the body leans forward and the back slopes. The "little monk" bell is much reduced.
- **Rim light.** The Straw top rim and the Hearthlight rim facing the door are correct.
- **Arrival scene.** In arrival_2x the three figures are found at once and walk towards the door.

**Still weak.**
- **The scarf tail still reads as a stick (criteria 2, 9 and 10).** It is a 1 to 2 px Tan line leaving the knot at about 40 to 45 degrees and jutting out of the silhouette. Above it, the wrap is a straight Tan band across the shoulders. At 4x the pair reads as a strap with a short rod, or an arm reaching back. It does not read as cloth, and it has no follow-through.
- **The hood reads as a cap.** The dome is clean, but its back edge stops at the shoulders, so it reads as a beanie or helmet rather than a hood. A hood drapes.
- **Proportions.** The head mass is large against 4 to 5 px of leg. It is acceptable at this scale, but the figure tips towards gnome.

**Fixes, ranked by impact:**
1. **Make the tail cloth (edit, all 5 frames).**
   - 3 px wide at the knot, 2 px at the tip, 6 to 7 px long, Tan with an Oak underside.
   - Let it lie against the back edge of the cloak, so only the last 2 px break the silhouette.
   - Swing the tip 1 to 2 px up and down across the cycle: down on contact, highest on passing.
   - Break the wrap's straight band with a 1 px Oak kink where it crosses the shoulder.
2. **Drape the hood (edit, all 5 frames).** Carry the hood's back edge down over the shoulder as a 2 to 3 px cowl fold to about row 26, with an N3 underside. The head should then read as hood and shoulders in one shape, not as a cap on a cloak.
3. **One more pixel of leg (edit, walk frames).** Lift the hem 1 row on the contact and passing frames (front row 39), so the stride shows 5 to 6 px of leg and the figure reads as walking, not gliding.

---

## Cross-cutting notes

- **The story reads at 1x without captions in every frame except two:**
  - the inn's purse;
  - the coin's tankard relief.

  Both are value problems, not shape problems. They need one light step and one dark opening each.
- **The new risk is a change of hand at a patch edge.** The coin-b revealed table is the clearest case. Any repaint inside a lock mask should copy the grain and seam rhythm of the untouched area beside it, not invent a new texture.
- **Prop lighting should follow the bible's top key.** The side-lit stones and shrine are the one remaining rule break in the set.
- **Process.** Without a shell I could not re-run the lock and palette checks this round. The lead or critic A should confirm them before the door and door-open are marked shipped.
