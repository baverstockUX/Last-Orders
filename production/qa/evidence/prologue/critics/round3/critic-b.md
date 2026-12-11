# Prologue art, round 3: Critic B (art direction and player experience)

Rubric: art bible Appendix A. Criterion 9 (animation) applies only to the traveller. Overall is the mean of the criteria scored. Ship rule: 8.0 or better overall, no criterion under 6, palette check passed.

Decisions applied (override spec text): the coin is two full-screen stills; no painted rain (runtime rain); the road is a static sky, a far layer at 0.35, a near strip and foreground grass; the wet road cuts in at once with wet layers; no runtime tint on stills; runtime point lights may add pools round lanterns; the arrival traveller is about 35 px with a 4-frame walk.

**What I checked in the pixels myself:**
- **Coin lock.** coin-b differs from coin-a in 40,383 px, all inside x 0 to 352, y 0 to 270. The lock claim holds.
- **Door lock.** door-open differs from door in 40,133 px, all inside x 211 to 468, y 42 to 325. The patch claim holds.
- **Traveller.** The opaque heights are 35, 34, 35 and 35 px in a 192 x 48 strip of 48 x 48 cells. Alpha is binary.
- **Wet sky.** It uses Deep, Slate and Umbra only, with no warm pixel.
- **Wet near strip.** It holds 2 Flame pixels and 26 Damp pixels. The warm puddle glints are almost absent at 1x.

I accept the artist's palette table for everything else (0 off-palette, no d20 trio, at most one accent ramp).

## Summary

| # | Item | 1 Pal | 2 Sil | 3 Tech | 4 Line | 5 Clean | 6 Light | 7 Value | 8 Style | 9 Anim | 10 World | Overall | R2 | Verdict | Beat lands? |
|:-|:-|:-:|:-:|:-:|:-:|:-:|:-:|:-:|:-:|:-:|:-:|:-:|:-:|:-:|:-|
| 1 | Inn | 8 | 7 | 8 | 7 | 7 | 7 | 8 | 7 | - | 8 | **7.44** | 6.89 | FIX | Yes, apart from the purse. Tinker, fire, steam, crowd and Newcomer all land. The purse reads as a small pouch (or a kettle), not as *empty*. |
| 2a | Coin-a | 8 | 7 | 8 | 7 | 7 | 7 | 8 | 7 | - | 8 | **7.44** | 7.00 | FIX | Yes. A hand pushes one coin, flagon face up. The coin still reads thick, like a lid, and the push trail is invisible. |
| 2b | Coin-b | 8 | 7 | 8 | 6 | 6 | 7 | 7 | 7 | - | 8 | **7.11** | 6.56 | FIX | Yes. The die face, the empty chair, the untouched ale and the coin left behind all read. Ink blots where the arm was pull the eye. |
| 3 | Door, closed | 8 | 8 | 8 | 8 | 7 | 8 | 8 | 8 | - | 9 | **8.00** | 7.78 | **SHIP** | Yes, fully. |
| 4 | Door, open | 8 | 8 | 8 | 8 | 8 | 8 | 8 | 7 | - | 8 | **7.89** | 7.33 | FIX (one edit away) | Yes. The flood, the swung leaf and the clock land. The interior is a flat graphic in a textured frame, and it is too empty for the Flagon. |
| 5 | Road, dry | 8 | 7 | 8 | 7 | 7 | 7 | 7 | 7 | - | 7 | **7.22** | 6.56 | FIX | Mostly. The countdown stones now read as standing stones. The shrine reads as a birdhouse, and the road still reads as stripes. |
| 6 | Road, wet | 8 | 7 | 8 | 7 | 7 | 7 | 7 | 7 | - | 8 | **7.33** | 6.22 | FIX | Yes. The far light is now a house on the crest, and the puddles read. The far light is small and faint for the beat's payoff. |
| 7 | Props | 8 | 7 | 8 | 8 | 8 | 7 | 7 | 8 | - | 7 | **7.56** | 6.89 | FIX | Mostly. Cart, signpost, tree and far light are good. The shrine's identity and the 1x tally read are left. |
| 8 | Arrival traveller | 8 | 6 | 8 | 7 | 7 | 7 | 7 | 7 | 7 | 6 | **7.00** | 6.60 | FIX | Partly. The figure now separates from the wall and walks to the door. The hood reads as a beak (bird or plague-doctor mask), and the scarf still reads as a stick. |

**One item ships: the closed door.** Every other item rose again, by 0.4 to 1.1 points. No criterion is under 6.

The two misreads I called most urgent in round 2 are fixed:
- The far light is now a farmhouse, not a saucer.
- The waymarkers are notched standing stones, not headstones.

**Three new or remaining misreads matter most for round 4:**
1. The arrival traveller's beaked hood. This is the hero's first step into the Flagon's world, and it now reads as a plague doctor.
2. The shrine reads as a birdhouse or a little roadside library.
3. coin-b's ink blots: the shadow of a hand that is no longer there.

The door-open and the props are each one targeted pass from the bar.

---

## 1. Inn: 7.44, FIX

**Verified.**
- **Crowd.** The background drinkers are now flat N3 and N4 masses with a single N5 top step. This is the biggest single lift: the room reads in two planes, and the story figures are the only places with detail.
- **Tinker.** He has a face: a Char brow, eyes, a W4 nose standing off the cheek, and a white beard breaking the Tan. His pack of pots and a staff lean beside his table, which is a good tinker tell.
- **Newcomer.** The coat is flattened to C3 with deliberate C2 shapes.
- **Light.** The lantern is the warmest point. The fire is three Flame tongues on a bare hearth.

This is the mood row (shabby, steaming, grey, crowded, mean) and the coldest home in the game.

**Still weak.**
- **The purse.** At 8x it is an upright pouch with a frilled neck, a dark mouth and a Honey drawstring that curls away along the board. At 1x it is about 19 x 14 px, brown on a brown table. The upright, rounded shape with a cord trailing off reads as a small kettle or teapot, or a sitting mouse with a tail. Nothing in the shape says *empty*: an upright, round pouch looks full. "An empty purse" is the scene's first caption, so this is the one story object that still fails at play size.
- **The tinker leans wizard.** He has a pointed, brimmed hat, a long white beard and a raised open hand. He is a generic archetype, not a copy of any one character, so criterion 10 is not hit. But the first read is "wizard", not "tinker". The pack helps.
- **The room is still a quantised paint-over** under the hand passes (the artist says so). The walls, floor and barrel keep speckle that the event cards do not have.

**Fixes, ranked by impact:**
1. **Collapse the purse (edit).** Make it a deflated pouch lying on its side, wider than tall (about 22 x 9). Its top half folds flat onto the bottom half, the mouth is an open W1 slit towards the camera, and one N6 glint sits on the fold. Run the drawstring straight to the traveller's fingers so it connects to them, not curling off like a tail. Empty means flat.
2. **Make the tinker a tinker (edit).** Lower the hat's peak to a battered, rounded crown with a dented brim. Hang one pot or ladle from his shoulder strap, catching the lantern in Pewter. That keeps the beard and kills the wizard read.
3. **Flatten the floor and walls (edit).** Mode-filter the floorboards along the grain, as was done for the coin table, and merge clusters under 4 px on the walls. Criteria 4, 5 and 8 each gain about a point.

## 2a. Coin-a: 7.00 → 7.44, FIX

**Verified.**
- The milled edge is 3 px and the face is wider.
- The back of the hand is on W1 to W4, with W5 only on the knuckle and fingertip tops. The coin is now the lightest object in the lower half.
- The table is calmed along the grain.
- The flagon relief is hand-drawn and reads as a tankard at 1x. I measure it at about 28 x 10 at 1x, not 42 x 16, but it reads.
- The 1.25x crop centres the coin better.

**Still weak.**
- **The coin still reads thick.** Under the 3 px milled band there is a 3 to 4 px W2 and W3 band, the coin's underside or a reflection, so the visible edge is still about 7 px. Together with a flat, smooth face with only a few tarnish dashes, it reads as a jar lid or a tin, not a worn coin.
- **The push trail is not there to the eye.** A W1 body on a W1 and W2 table, under the hand's Ink shadow, is invisible in coin-a. In coin-b, the only part that shows is a 1 px dotted N6 line, which reads as a pin or a thread.

**Fixes, ranked by impact:**
1. **Kill the brown band under the coin (edit).** Replace it with a 1 px Ink contact shadow. The coin then sits on the table at about 3 to 4 px total edge.
2. **Wear the face (edit).** Add 3 or 4 Ash scuffs across the face and a broken Dark oak tarnish arc in the lower third. Let the relief's top-left edges catch N7, so the tankard is struck, not printed. That is "tarnished silver".
3. **Make the trail a sheen, not a body (edit).** Paint the trail as 2 to 3 broken N5 and N6 glint runs, 3 to 6 px each, along a 3 px band. It reads as wet wood catching the window, and it shows in both frames.

## 2b. Coin-b: 6.56 → 7.11, FIX

**Verified.**
- The background is locked to coin-a.
- The die face is a foreshortened square plate with bevels and a round Ink pip. At 1x it reads as a die face set into the coin: no square hole, no eye. The Edric plant lands.
- The empty chair is drawn where coin-a's arm hid it. "His stool was empty" now has a picture.
- The ale stands untouched at the right.

**Still weak.**
- **Ink blot field on the left (criteria 4, 5, 7).** The table under where the arm was, about x 0 to 230, y 110 to 220, is covered with heavy, jagged Ink blots and streaks. They read as the shadow of a hand that is not there, or as scorch marks, and they are the strongest dark marks in the frame. This is the table the artist calmed in coin-a. In coin-b it is the noisiest area in the picture, so the eye goes left before it settles on the coin.
- **The chair is cut off by the table edge with no seat visible.** That is fine. The chair-back slats read, and that carries the beat.
- **The same coin thickness and missing trail as coin-a.**

**Fixes, ranked by impact:**
1. **Repaint the uncovered table (edit).** Inside the hand mask, rebuild the table with the same 1 x 9 grain mode filter used for the rest of the table. Remove every Ink blot that does not run along the grain. The empty table should be the quietest area, so the coin and the chair carry the frame.
2. **The coin fixes from 2a.** Because of the lock, they carry over automatically.
3. **Give the chair one lit seat edge (edit, optional).** Where the table does not hide it, add a 1 px W3 line on the seat front, so it is clearly a seat that no one sits on.

## 3. Door, closed: 7.78 → 8.00, SHIP

**Verified.**
- **Frame light.** It now has a structure. The latch side is the strongest (H6 core with H5 outside), with short H4 rays. The arch top is a thin H5. The hinge side is H4 and broken at the strap hinges. The sill is a 2 px H6 over H5. It no longer reads as a neon outline: it reads as light pressing at the gaps, strongest where the leaf meets the latch and the floor.
- **Lantern.** It is hand-drawn with no painted halo, and is crisp beside the approved event cards.
- **Cobbles.** They are flattened into stones, and the warm reflections are kept as vertical runs. They read as wet stone under a lit door.
- **Window and sign.** The window is stepped down. The sign's tankard is solid.
- **Far village.** It still says "you came from out there".

It sits beside `title/far.png` without a seam. "Close, wet, warm-edged, inviting" lands at a glance.

**Polish notes (not blocking).**
- The step spill is thinner than claimed: about 2 px of H3 and H2 under the sill, and the step face stays cold. The runtime point light allowed at the door will carry it.
- The barrel and left-side foliage keep some paint-over speckle (criterion 5 at 7).

## 4. Door, open: 7.33 → 7.89, FIX (one edit away)

**Verified.**
- **Swung leaf.** It is drawn against the hinge side, with planks, strap hinges, a grille and a lit free edge.
- **Interior.** It is redrawn in three values. Three seated backs (bare head, hood, hat) have H5 head tops and H4 shoulders. There are dark bottles on two straight shelves and a single H4 bar line. The chandelier is clean, with four flames. The clock is the only cool, light point in the room and reads at once.
- **Flood.** It now owns the step and a widening trapezoid of cobbles, with the cobbles' shapes kept. The open frame differs from the closed one at a glance, which also serves Reduced motion.
- **Surround.** The jamb faces and plant edges catch the new light.

**Still weak.**
- **Style (criterion 8 at 7).** The interior is now a flat vector-like graphic: large untextured H3 and H2 fields, ruler-straight shelves, three identical-height silhouettes spaced evenly. It sits inside a textured, paint-over exterior frame. The swing from round 2's mush overshot into a different hand. Compare `ui_event-edrics-cellar`: its warm areas keep stepped stone texture and broken edges.
- **The Flagon is empty.** Bible 1 and 2 make the tavern "the warmest, most saturated, most crowded place", and the arrival caption promises "people who looked as though they had been laughing for a very long time". Three silent backs in a row, in a bare room, read as quiet, even lonely. Wrongness is part of the Flagon's charm, but the invitation beat wants life.

**Fixes, ranked by impact:**
1. **Populate and break the symmetry (edit).**
   - Add two or three more figures at different depths and heights: one standing at the bar, turned in profile with a raised tankard; one small and far at a table on the right.
   - Stagger the three seated backs (one leaning in, one hat tipped).
   - Add an H4 hearth glow edge low on one side wall.
2. **Give the warm planes stepped texture (edit).** Add a plank or stone hint on the back wall, in H2 runs 4 to 10 px long on the H3. Add a floorboard grain on the trapezoid. Let one shelf sag by 1 px. Keep three values, but in the exterior's hand.
3. Keep the clock exactly as it is.

## 5. Road, dry: 6.56 → 7.22, FIX

**Verified.**
- **Layers.** The static sky now holds only sky and the far ridge. The new scrolling far layer carries the fields, hedges and trees, and stays under the Dusk cap.
- **Sky.** The Wine afterglow with a thin Oak rim is the best sky in the set: windswept and darkening.
- **Waymarkers.** They are narrow, leaning standing stones with notches bitten out of the lit edge. **The graveyard read is gone.**
- **Cart and signpost.** Both read at once.

**Still weak.**
- **The shrine reads as a birdhouse or a roadside "little library".** It is a gabled box on a post, with a dark interior and two or three small objects on a shelf. Nothing marks it as sacred.
- **The road still reads as horizontal stripes at 1x.** It runs brown, green, brown, dark, brown across the full width. The wandering ruts and grass islands are real, but they are too subtle to break the banding.
- **Far layer artefacts.**
  - Long thin diagonal dark lines cross the fields. They read as ramps or roof edges in a side-on view.
  - The round dark hedge crowns float as black balls in the open field (the artist flags this).
- **Tally legibility.** At 1x the notches read as a ragged, eroded edge, not a count. The countdown only reads at 2x or larger. The captions carry the count, so this is a 7, not a 5.

**Fixes, ranked by impact:**
1. **Shrine identity (redraw the top, see 7).**
2. **Break the road bands (edit).**
   - Let the green crown die out completely across 2 or 3 spans of 40 to 80 px per tile.
   - Let one rut cross the crown on a shallow diagonal.
   - Darken the near verge one step, so the strip reads as a lit track between dark verges, not as equal stripes.
3. **Far layer clean-up (edit).** Remove the diagonal field lines, or make them hedge lines that follow the ground's contour. Give each floating crown a 1 to 2 px trunk and set it on a hedge line.

## 6. Road, wet: 6.22 → 7.33, FIX

**Verified.**
- **Wet sky.** It is Deep, Slate and Umbra only. The cut from the Wine afterglow to cold night is a real "walking into a room".
- **Far light.** It is now a gabled farmhouse with a chimney and a lean-to, sitting on a ridge hump that merges into the crest. Its three lit windows are of unequal size, and there is no face, dome or saucer. It reads as a house at 1x.
- **Puddles.** They are now bigger ellipses with C2 bodies and C3 bands, and they read as water.
- **Wet props.** The variants darken and sheen correctly.

**Still weak.**
- **The far light is small and faint for its beat.** "Then, through the rain, a light" is the prologue's turn. The house carries about 10 warm pixels, and the eye goes to the Newcomer and the dead tree first. Runtime point lights may add a pool, and they should, but the still should already be the warm focus of the right half.
- **Puddle glints.** The near strip has 2 Flame pixels in total. The "glint on the edge nearest the far light" is effectively absent, so the road does not answer the light.
- **The same road banding as dry.**

**Fixes, ranked by impact:**
1. **Make the far light the warm focus (edit).**
   - Light every window, including a lit door slot: "every window lit" anticipates the Flagon.
   - Add one H3 spill pixel row under each lit window on the wall.
   - Specify a runtime point light (Hearthlight, low energy, about 40 px radius) in `changes.md` for the game code.
2. **Warm the puddles towards the light (edit).** On the 2 or 3 puddles per tile on the right of the screen, paint a 3 to 5 px H3 and H4 streak on the far edge. Keep the rest cold.
3. **The road band fix from item 5.**

## 7. Props: 6.89 → 7.56, FIX

| Prop | Verdict |
|:-|:-|
| Cart | Good, unchanged. Ships on its own. |
| Signpost (dry and wet) | Good. |
| Tree (dry and wet) | Good. The N4 lit line along the trunk gives it form. |
| Waymarkers | **Silhouette fixed.** Narrow, leaning, chipped points: standing stones, not headstones. The tallies bite the lit edge; 7, 5, 3 and 1 visibly decrease. At 1x the bites read as erosion, and the five-gate's slash is not visible. |
| Shrine | **Objects separated, identity lost.** The cup on its side reads as a log or a little barrel with a yellow ring. The die reads as a white box. The candle stub reads. The gabled box on a post reads as a birdhouse or bookcase, not a shrine. |
| Far light | **Good.** A house, no face. See item 6 for its warmth. |

**Fixes, ranked by impact:**
1. **Make the shrine sacred (edit).**
   - Mark it as sacred without text: add a small carved roundel or a sun-disc in N6 under the gable, a stone base instead of a plain post, and a pointed or rounded arch to the niche (not a square opening).
   - Add a dried flower or a ribbon in F1 Wine tied to the post.
   - Put the dead candle in the centre on a drip pool. Set the dice cup and die to one side of it, so the composition says "this is where the candle goes, and this is what was left".
2. **Make the cup a dice cup (edit).** Make it taller than wide when standing, at about 7 x 9. Draw it tipped at an angle, not flat on its side, with its mouth towards the die, and have the die 2 px out of the mouth. The cup's mouth pointing at a fallen die is the read. Leather W2 with a W4 rim, not a Honey ring.
3. **Deepen the tally bites (edit).** Make the notches 3 px deep, with a 1 px lit N6 lip under each bite, so each one casts. Draw the five-gate's slash as a 1 px Ink diagonal with an N5 lip, clear across the bites.

## 8. Arrival traveller: 6.60 → 7.00, FIX

**Verified.**
- **Heights and walk.** Heights are 35, 34, 35 and 35 px in 48 x 48 cells, feet on the bottom row. It is a 4-frame walk with legs visible below the hem and the hem swinging opposite the leading leg.
- **Contrast.** The cloak is now N4 with an N5 top plane, a W6 rim on the top and back and a Hearthlight rim on the front. In `arrival_2x` the three figures are found at once against the stone. The edge contrast does the job the body cannot, which is the right answer to the brief's 3:1.
- **Direction.** Flipped, the sprite walks left towards the door.

**Still weak.**
- **The hood reads as a beak (criteria 2 and 10).** The rounded peak with a forward overhang and a dark hollow under it makes, in side view, a bird's head or a plague-doctor mask. That is true in `arrival_crop4x` and still true at 2x. Three of them in a row read as crows or plague doctors filing up to the inn. Either is a strong and wrong connotation for "a stranger, dripping on Mara's floor".
- **The scarf tail still reads as a stick or an arm.** It is a near-horizontal Honey bar from the shoulder, rigid in every frame. With the beak it reads as a figure carrying a staff or a sword behind it.
- **Posture.** The 1 px forward lean is there, but the bell cloak is still upright and wide at the hem (a "little monk").

**Fixes, ranked by impact:**
1. **Redraw the hood (edit all 5 frames).**
   - Round the crown and drop the overhang. The front of the hood should be a vertical or slightly backward-sloping edge, with 2 to 3 W4 face pixels (cheek and nose) or one Steel collar pixel visible in the opening.
   - No dark cavity that projects forward.
   - The head should read as a person in a hood from the side: round back, flat front.
2. **Make the scarf cloth (edit).**
   - Shorten the tail to 4 to 6 px.
   - Draw it as two segments with a kink that alternates up and down per frame.
   - Have it leave from the neck wrap, not the shoulder, and keep it close to the cloak's back edge.
   - On the down frame let it lie against the cloak. No horizontal bar in any frame.
3. **Narrow the hem and lean the body (edit).** Take 2 px off the hem width and shift the hood and shoulders 1 px forward of the feet in all walk frames. A tired walker leans into the rain.
4. **Layout (game code, not art).** Walk the figure 10 to 20 px lower, on the wet lane, as noted in round 2.

---

## Cross-cutting notes

- **Hand-drawn now beats paint-over in every frame where both appear.** The lantern, door light, props, far light, die face and coin are all crisp, and they set the bar. Round 4's cheapest lifts are where generated material is still the loudest thing: coin-b's left table, the inn floor and walls, and the road's banded strip.
- **One overshoot.** The door-open interior went from mush to flat vector. Keep its clarity, but give it the exterior's hand.
- **Check every story object at 1x without its caption, once more.** In round 3 the far light and the waymarkers pass. The purse (a kettle or a mouse), the shrine (a birdhouse) and the traveller's hood (a beak) do not.
- **Process.** The round 2 evidence images were regenerated after being overwritten, as the artist logs. My round 2 notes were written against the originals, and nothing in this verdict depends on comparing the two sets pixel for pixel.
