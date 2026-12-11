# Prologue art, round 5: Critic B (art direction and player experience)

Rubric: art bible Appendix A. Criterion 9 (animation) applies only to the traveller. Overall is the mean of the criteria scored. Ship rule: 8.0 or better overall, no criterion under 6, palette check passed.

The round 3 and 4 decisions still apply: the coin is two full-screen stills, rain is drawn at runtime, the road is layered, the wet road is a hard cut, the stills get no runtime tint, runtime point lights are allowed, and the arrival traveller is about 35 px with a 4-frame walk.

## Method

This round I had a shell. I judged every item at 1x first, then at 2x, then at 4x to 8x crops. I re-ran the lock, palette and count checks myself with PIL on the shipped files in `assets/art/scenes/prologue/` and against `assets/art/_wip/prologue/r4_backup_door_road/`. I also built my own composite of the wet road with `prop_prologue-puddle-glint.png` placed as the changes log says (left edge x 474, bottom row on screen y 320), because **the round 5 `road-wet_1x.png` and `_2x.png` evidence does not contain the glint**: it has no warm pixel below the far light.

## Claims checked

| Claim (source) | How I checked | Result |
|:-|:-|:-|
| Closed door byte-identical to round 4 (door-road) | `cmp` against the r4 backup; md5 `6914ba01...` | **Holds.** Both grass strips also identical. |
| door-open differs from door only in the doorway; 4,478 px changed from round 4, all in the room | PIL diff against door and against the r4 door-open | **Holds.** vs door: 40,075 px, bbox x 211 to 468, y 42 to 325. vs r4: 4,478 px, bbox x 280 to 404, y 45 to 275. |
| Clock box x 340 to 361, y 116 to 139 untouched | PIL diff vs r4 | **Holds.** 0 px differ. |
| coin-b equals coin-a outside the mask | PIL diff | **Holds.** 49,263 px, none right of x 362 or below y 267. |
| Palette, alpha, no F5/F6/N8 trio, all files | My own checker against the 32 + Hearthlight hexes | **Holds.** 0 off-palette in all 29 files; alpha binary; no trio anywhere. |
| Far layers: nothing above N4 | Colour census | **Holds.** Dry: N1 to N4, L1, W1. Wet: N1 to N3, C1, C2. |
| Tally rows 7, 5, 3, 1 | Rows with 3 or more N2 pixels per stone | **Holds** exactly: 7-stone rows 5 to 23 (pitch 3), 5-stone 8 to 24, 3-stone 10 to 18, 1-stone 14. |
| Relief colour counts N7 82, N5 43, N4 8, W1 6 | Box x 276 to 293, y 227 to 240 | **Holds.** At 1x it reads as a tankard. |
| Squiggle removed | Ink in x 420 to 456, y 100 to 122 | **Holds.** 0. |
| Purse counts N1 85, W4 75, W3 62, W1 40, W5 15 | Box x 372 to 397, y 265 to 275 | **Holds** (plus 9 W2). The value separation is real; the shape is the problem (see 1). |
| Window N7 30 (glints only) | Upper sash census | **Holds.** |
| Wet near strip has no warm pixel; glint carries H3/H4 | Census of strip and glint | **Holds.** Glint: 40 x 8, H3 streak with an 8 px H4 core. |
| Traveller heights 35, 34, 35, 35, feet row 47 | Scripted checks plus my frame-0 dump | **Holds.** |
| Scarf tail "clearly cloth, not the cloak" (traveller-props) | Frame-0 palette dump, rows 13 to 47 | **Partly.** It is cloth-coloured, but the W5/W4 tail (rows 22 to 30) sits in the same column as the W6 Straw rim above it (rows 14 to 23) and below it (rows 32 to 39). It reads as a kink in the rim, not as a scarf. The log also swaps the names: N4 is Dusk, N5 is Ash. |
| Floor speckle pass (inn) | Census x 150 to 330, y 225 to 300 | **Not done**, as the log says: N5 1,375 px, N6 310 px still in the box. |
| Glint lands under the far light | My composite | **Holds** in a still. At 1x it is one small warm dash at x 491 to 504 under the window at x 482 to 504. It will drift: the glint is on the 1.0 road layer, the light on the 0.35 far layer. |

## Summary

| # | Item | 1 Pal | 2 Sil | 3 Tech | 4 Line | 5 Clean | 6 Light | 7 Value | 8 Style | 9 Anim | 10 World | Overall | R4 | Verdict | Beat lands? |
|:-|:-|:-:|:-:|:-:|:-:|:-:|:-:|:-:|:-:|:-:|:-:|:-:|:-:|:-:|:-|
| 1 | Inn | 8 | 7 | 8 | 8 | 7 | 8 | 8 | 8 | - | 9 | **7.89** | 7.67 | FIX | Mostly. Window, scarf, tinker, fire land. The purse now separates from the table, but its two-lobed shape reads as a bread roll or a full purse, not an empty one. |
| 2a | Coin-a | 8 | 9 | 8 | 8 | 7 | 8 | 8 | 8 | - | 9 | **8.11** | 7.78 | **SHIP** | Yes. The tankard relief reads at 1x, with foam and handle. The caption is now shown, not told. |
| 2b | Coin-b | 8 | 8 | 8 | 8 | 7 | 8 | 8 | 7 | - | 9 | **7.89** | 7.67 | FIX | Yes. The table now continues coin-a's planks with no join. The new wall's two cloaks are flat trapezoids in a different hand. |
| 3 | Door, closed | 8 | 8 | 8 | 8 | 8 | 8 | 8 | 8 | - | 9 | **8.11** | 8.11 | **SHIP** (confirmed, byte-identical) | Yes, fully. |
| 4 | Door, open | 8 | 8 | 8 | 8 | 8 | 8 | 8 | 8 | - | 9 | **8.11** | 8.00 | **SHIP** | Yes. The keeper and laugher are people now, the hearth gives the floor light a source, the clock is untouched. |
| 5 | Road, dry | 8 | 8 | 8 | 8 | 8 | 8 | 8 | 8 | - | 8 | **8.00** | 7.44 | **SHIP** (at the bar) | Yes. The props stand on calm ground, top-lit. |
| 6 | Road, wet (with glint) | 8 | 8 | 8 | 8 | 7 | 8 | 8 | 8 | - | 9 | **8.00** | 7.67 | **SHIP** (at the bar, conditional) | Yes. One warm point on the horizon and its one reflection at the traveller's feet. Condition: the glint must stay under the light in game. |
| 7 | Props (incl. glint) | 8 | 8 | 8 | 8 | 8 | 8 | 8 | 8 | - | 8 | **8.00** | 7.89 | **SHIP** (at the bar) | Yes. Tallies count, the cup reads as a cup at 4x, the stones are top-lit. The ribbon's red drips risk a blood read. |
| 8 | Arrival traveller | 8 | 8 | 8 | 8 | 8 | 8 | 8 | 7 | 7 | 7 | **7.70** | 7.60 | FIX | Partly. A hooded stranger walks to the door; the stick is gone. But the scarf, the one thread tying him to the inn and the road, vanishes into the rim. |

**Six items ship: coin-a, door, door-open, road dry, road wet and props.** Three of those are at exactly 8.00, so any polish should not take anything away. **Three remain FIX: inn, coin-b, traveller**, each 0.1 to 0.3 short. No criterion is under 7.

---

## 1. Inn: 7.67 → 7.89, FIX

**What improved.** The window is a leaded window again with the lantern as the key. The scarf wrap has real turns and creases, and the tail's folds are irregular. The purse now has a closed Ink outline and is one to two steps lighter than the board.

**Still weak.**
- **Purse shape.** At 8x it is a 17 x 6 peanut: two Honey-lit lobes with an Ink notch between them, and the mouth faces right as a small dark square. Two lobes read as *full* (coins inside) or as a bread roll. An empty purse is slack and flat, with its mouth gaping.
- **Floor speckle.** Unchanged (N5 1,375, N6 310 in x 150 to 330, y 225 to 300). At 1x the floor between the tables still fizzes.
- **Cord.** It still runs to a small hand at the table edge, which reads as a stub.

**Fixes, ranked by impact:**
1. **Make the purse slack (edit, box x 372 to 397, y 265 to 275).** One low lobe, not two: fill the Ink notch and the second Honey crest with W4, so the top line is a single shallow curve no more than 4 px high. Let the leather collapse at the right into 2 or 3 W3 fold lines that run into the neck. Turn the mouth towards the camera: a 3 x 2 Ink void on the top face at the neck end, with a 1 px W5 lip on its far side. Drop W5 to at most 6 px, all on the near fold.
2. **Clean the floor (edit).** In x 150 to 330, y 225 to 300, merge every N5 and N6 run under 4 px into the board tone around it; keep at most 6 grain-aligned sheen runs of 4 to 10 px, nearest the window side.
3. **End the cord on cloth (edit).** Run the W5 cord 2 to 3 px further to the C3 sleeve right of the jug and end it in a 2 px W4 loop over the cuff, so the purse belongs to the traveller's back at 1x.

## 2a. Coin-a: 7.78 → 8.11, SHIP

The relief is now an 18 x 14 tankard with a foam lip, a lit left body and an open handle with a Char hole; it reads as a tankard at 1x. The right-hand table is calmer and the squiggle is gone. The trail lies in the hand's shadow and reads only by its glints, which is acceptable in this frame.

**Polish (not blocking):** the knuckle creases are still 2 to 4 px Ink blots on the fingers, which read as dirt at 2x. Turn the three largest into 1 px W2 crease lines along the finger.

## 2b. Coin-b: 7.67 → 7.89, FIX

**What improved.** The revealed table now copies coin-a's plank lines across the mask, seams included; I find no join at x 362. The left falloff matches coin-a. The die face and empty chair still make this the strongest story frame.

**Still weak.**
- **The wall.** The two "hung cloaks" are flat Soot trapezoids with a single Ink line; no hood or shoulder reads. At 1x they are two dark bells or lampshades. The wainscot joints every 13 px are ruler-even. Both are flatter than anything else in the set.
- **Stray grey marks.** The copy brought 7 N5/N6 clusters (3 to 17 px) from coin-a's wet area by the tankard onto the dry left table, where they read as scratches or hairs.
- **The falloff edge** at about x 105 to 115 is a regular sawtooth at 3x; at 1x it is a soft edge, so it is minor.
- **The trail** still reads at 1x only as a short bluish dashed line: the N3 upper rows broken every 11 px are a thread again.

**Fixes, ranked by impact:**
1. **Redraw the cloaks (edit, x 0 to 145, y 0 to 115).** Each cloak: a 5 to 6 px wide hood bump at the peg, then shoulders 3 px wider each side, a hem that is uneven (one side 3 px longer), 2 Umbra N3 fold lines that converge at the peg, and a 1 px Dusk N4 top light on the hood and one shoulder. Hang one 4 to 6 px lower than the other.
2. **Remove the copied glints (edit, inside the mask).** Replace the 7 N5/N6 clusters in x 0 to 200, y 115 to 225 with the board tone under them; keep grey only within 30 px of the coin trail.
3. **Make the trail continuous (edit, both frames).** Join the N3 upper rows into one unbroken 1 px line for the first 20 px from the coin, then let it break; widen the W1 body to 6 px for those 20 px. Vary the wainscot joints to 11, 14, 12, 15 px.

## 3. Door, closed: 8.11, SHIP (confirmed)

Byte-identical to round 4 (md5 and `cmp`). Nothing to add.

## 4. Door, open: 8.00 → 8.11, SHIP

The keeper has a head, neck notch and square shoulders with a tankard; the laugher's chin-up head and raised fist read at 2x; the near figure is a bust, not a jar. The hearth is small but gives the floor its H5 to H3 steps. The chandelier is a ring on chains with a stepped glow.

**Polish (not blocking):** the hearth mouth (x 393 to 404) reads as a stove door at 1x. Add 2 px of H2 hearth stones either side of the arch and one H6 spark above the tongues.

## 5. Road, dry: 7.44 → 8.00, SHIP (at the bar)

The far band is calm: big plain fields, 1 px N2 hedges, and a single N2 value behind the props. The stones and shrine are top-lit. The lower parallels break. The near strip reads as a track.

**Polish:** about four hedgerow trees (for example at screen x 395, y 262 in road_1x) are Ink blobs with no visible trunk and float; give each a 1 x 2 N2 trunk. The L1 pasture band directly under the hills is the most saturated strip in the mid ground; dropping its top 2 rows to N2 would settle it.

## 6. Road, wet: 7.67 → 8.00, SHIP (at the bar, conditional)

The puddles are now 13 readable shapes, each with a C3 sky band and C1 lip, and the flecks are gone. The far light is the focus, and with the glint composited the road finally answers it: one warm dash under the window at 1x. That is the beat.

**Conditions and polish:**
- **Condition (game, not art):** the glint is on the 1.0 road layer and the light on the 0.35 far layer. The game must keep the glint's centre within about 8 px of the light's screen x, or fade it out, or it will sit on the road with no light above it.
- **Process:** the next evidence composite must include the glint; this round's does not.
- **Polish (criterion 5 at 7):** the bed between puddles is 17% C1 in long horizontal runs, which bands at 2x. Break the C1 runs longer than 30 px into 2 or 3 pieces with W1 between.

## 7. Props: 7.89 → 8.00, SHIP (at the bar)

| Prop | Verdict |
|:-|:-|
| Waymarkers | The count reads: 7, 5, 3, 1 horizontal cuts with N6 lips, verified by row. At 1x the 7-stone is a dense ladder and the 5-stone a sparser one; the 3 and 1 are clear. Top-lit. |
| Shrine | Plain gable, no stone-lantern read. The tipped cup reads at 4x with its Tan ring and Ink mouth; at 1x it is a warm blob beside a white candle, which is enough with the caption. |
| Ribbon | **Risk.** At 6x the F2 band with two F1 tails running down the shaft reads as blood dripping down the stone, and at 1x as a red splash. That is the wrong note for a wayside shrine. |
| Puddle glint | Clean 40 x 8 lozenge with a far-edge H3/H4 streak; it sits in the wet bed without a seam. |
| Cart, signpost, tree, far light | Unchanged, good. |

**Polish (strongly advised, not blocking):** turn the ribbon's tails sideways. Knot at the front, two tails of 3 to 4 px angled out and down at about 30 degrees from horizontal, each ending in a 1 px fork, and let one lift in the wind. No vertical red run longer than 3 px.

## 8. Arrival traveller: 7.60 → 7.70, FIX

**What improved.** The stick is gone: the tail lies along the back and only its last 2 rows break the outline. The hood drapes as a cowl to row 23 and has a face opening with a cheek. The front Hearthlight rim is broken under the arm, and it correctly faces the door when flipped.

**Still weak.**
- **The scarf disappears.** The frame-0 dump shows the back edge as W6 Straw (rows 14 to 23), then W5/W4 scarf (rows 22 to 30), then W6 again (rows 32 to 39). Rim and scarf are adjacent steps of the same warm ramp in the same column, so at 1x and in the arrival crop the scarf reads as more rim. The Honey scarf is the one thing that ties this grey figure to the inn's back and the road Newcomer, and it does not read.
- **Gnome proportions.** The hood is 11 of 35 rows and the widest mass is at the head. At 1x the three figures read as hooded bells.
- **Little follow-through.** Between frames only the legs and 1 px of tail move; the cloak hem and hood do not.

**Fixes, ranked by impact:**
1. **Separate the scarf from the rim (edit, all 5 frames).** Stop the W6 back rim at row 18 and restart it at row 32; repaint rows 19 to 21 of the back edge N5. Make the tail 3 px wide (W5 outer, W4 middle, W3 inner) from row 23 to row 31, with its last 2 rows outside the outline. Raise the front wrap to 2 full W5 rows (22 and 23) across the neck so a Honey band reads at 1x between hood and cloak.
2. **Rebalance the head (edit, all frames).** Lower the crown 1 row (top row 14, 15 on the down frame, keeping the feet on row 47 so height is 34/33 and within spec tolerance), and widen the shoulders by 1 px each side over rows 24 to 28. Show 2 x 2 of C3 tunic at the chest opening (rows 25 to 26) on every frame, so the blue Newcomer is under the cloak.
3. **Add cloth follow-through (edit, walk frames).** Shift the back hem 1 px back on the passing frame and 1 px forward on the contact frame; drop the hood crown 1 px on the down frame together with the body; swing the tail tip 1 px opposite to the hem.

---

## Cross-cutting notes

- **Checks are clean.** Palette, alpha, trio, lock and the door's identity all verified independently this round.
- **The remaining FIX items are about identity at 1x:** a purse that reads full, cloaks that read as bells, and a scarf that reads as rim. Each is a shape or value fix of under 100 px.
- **Evidence process:** the wet road composite must include the glint, placed by the game's own code if possible, so the parallax drift can be judged.
