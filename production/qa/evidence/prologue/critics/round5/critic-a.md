# Prologue art, round 5: critic A

Scored against `design/art/art-bible.md` Appendix A (with section 2 prologue rows, 4.1 to 4.6) and `design/gdd/opening-story.md` (The script, Visual Requirements), with the same standing decisions as rounds 3 and 4. Ship rule: overall 8.0 or better, no criterion below 6. Coordinates are 1x pixels in the shipped file unless marked "2x" (evidence preview) or "composite".

**Method note.** This round I had a shell. Every image was judged at 1x first, then at 2x, 4x and 6x, with my own nearest-neighbour crops (inn scarf, window and purse; coin trail and relief; door-open room; road bands; the traveller at 12x). The locks, palette, alpha, tally counts and the changelog's box counts were re-measured with PIL (results under "Claims checked"). Scripts and crops are in `/tmp/ca5/` (not retained).

## Summary

| # | Item | R4 | P | S | T | O | C | L | V | St | An | Or | R5 overall | Lowest | Verdict | Beat lands? |
|:-|:-|:-|:-|:-|:-|:-|:-|:-|:-|:-|:-|:-|:-|:-|:-|:-|
| 1 | inn | 7.6 | 8 | 8 | 8 | 7 | 8 | 8 | 8 | 8 | n/a | 8 | **7.9** | 7 | FIX | Yes: cold crowded inn with a real window now, tinker under the lantern, traveller's back. The purse reads as a bread roll, not an empty purse. |
| 2a | coin-a | 7.6 | 8 | 8 | 8 | 7 | 7 | 8 | 8 | 8 | n/a | 8 | **7.8** | 7 | FIX | Yes: hand pushes a silver coin with a tankard on it. The knuckle creases read as holes. |
| 2b | coin-b | 7.3 | 8 | 8 | 8 | 8 | 8 | 8 | 8 | 8 | n/a | 8 | **8.0** | 8 | **SHIP** | Yes: the die face with one pip, the empty chair, one continuous table. |
| 3 | door (closed) | 8.0 | 8 | 9 | 8 | 8 | 8 | 8 | 8 | 8 | n/a | 7 | **8.0** | 7 | **SHIP** (confirmed) | Unchanged, byte-identical to round 4. |
| 4 | door-open | 7.8 | 8 | 8 | 8 | 8 | 8 | 8 | 9 | 8 | n/a | 8 | **8.1** | 8 | **SHIP** | Yes: flood of hearthlight, the clock, a chandelier, a fire, a crowd of people. |
| 5 | road (dry composite) | 7.6 | 8 | 8 | 8 | 8 | 8 | 8 | 8 | 8 | n/a | 8 | **8.0** | 8 | **SHIP** | Yes: empty dusk road, cart, shrine, and the stones now count down. |
| 6 | road-wet (composite, with glint placed) | 7.6 | 8 | 8 | 8 | 8 | 8 | 8 | 8 | 8 | n/a | 8 | **8.0** | 8 | **SHIP** (see note) | Yes: drenched, dark, one warm house and its reflection in a puddle. |
| 7 | props | 7.6 | 8 | 8 | 8 | 8 | 8 | 8 | 8 | 8 | n/a | 7 | **7.9** | 7 | FIX | Mostly: the stones count 7, 5, 3, 1 and the cup is a cup. The shrine ribbon now reads as dripping blood. |
| 8 | arrival traveller | 7.4 | 8 | 8 | 8 | 8 | 8 | 8 | 8 | 7 | 7 | 7 | **7.7** | 7 | FIX | Yes: a small hooded figure walking left to the lit door. The Honey scarf, the Newcomer's mark, has all but gone. |

Key: P palette, S silhouette, T technical, O outline, C cleanliness, L light, V value, St style, An animation, Or originality.

**Five items ship (door, door-open, coin-b, road, road-wet); four are FIX, all within 0.3 of the bar.** Nothing is below 7. Every round 4 top fix was attempted and most landed: the window, the flagon relief, the coin-b table and wall, the door-open figures, hearth and chandelier, the far fields, the warm streaks, the tallies, the dice cup, the scarf-as-arm. What remains is four small, specific reads: the purse, the knuckles, the shrine ribbon and the traveller's scarf.

**Road-wet note.** The evidence composite (`tools/composite.py`) does **not** place `prop_prologue-puddle-glint.png`, and no game file references it yet (grep of `.gd`, `.tscn` and `.json`). I scored road-wet from my own composite with the glint at x 474, bottom row on screen y 320, as the changelog specifies. It works there: a lens of C2 water with an H3/H4 reflection directly under the farmhouse. The ship verdict holds only if the game places it that way (or fades it as the far layer drifts, as the artists note). Add it to the composite before the next evidence round, and retain a screenshot from the running game.

## Claims checked (measured)

| Claim | Result |
|:-|:-|
| Closed door byte-identical to round 4 | **Holds.** `cmp` of the shipped file against `_wip/prologue/r4_backup_door_road/` is identical; md5 `6914ba01...` matches; the round 4 and round 5 `door_1x.png` evidence files are identical too. |
| door-open differs from door only in the doorway | **Holds.** 40,075 px differ, bbox x 211 to 468, y 42 to 325 (the doorway and its spill). Against round 4 door-open: 4,478 px, bbox x 280 to 404, y 45 to 275, all inside the room. Clock box x 340 to 361, y 116 to 139 identical to round 4. |
| coin-b = coin-a outside the mask | **Consistent.** 49,263 px differ, bbox x 0 to 362, y 0 to 267 (I did not have the mask, so "0 outside" is the build's word, but the bbox is the left half only). |
| Palette, alpha, accent ramps | **Holds** for all 28 shipped prologue files: 0 off-palette pixels, alpha binary (0/255) on every sprite, at most one accent ramp (H) per file. Far layers: dry N1 to N4, L1, W1; wet N1 to N3, C1, C2. |
| Traveller heights 35/34/35/35, feet row 47 | **Holds** (scripted check). |
| Tallies 7, 5, 3, 1 | **Holds.** Rows with 3 or more N2 pixels: 7-stone 5, 8, 11, 14, 17, 20, 23; 5-stone 8, 12, 16, 20, 24; 3-stone 10, 14, 18; 1-stone 14. At 1x the 7-stone is a dense ladder and cannot be counted, but the four stones are clearly different and decreasing, which is enough for the caption. |
| Inn purse box counts | **Holds** exactly (N1 85, W4 75, W3 62, W1 40, W5 15). The value separation works: it is now findable at 1x. The shape is the problem (item 1). |
| Inn window: N6 panes, N7 glints only | **Holds** (N6 2,487, N5 362, N7 30). It reads as a leaded window at 1x and 2x. The floor light patch I asked for is not done, but the window alone restores the daylight source. |
| Flagon relief 18 x 14, no frame | **Holds** (N6 113, N7 82, N5 43, N4 8, W1 6 for the hole). At 4x it is clearly a tankard with foam and a D-handle; at 1x a small bone mark with a handle notch. No text risk now. |
| Wet trail as a smear | **Holds in coin-b** (W2 350, W1 196, N3 34, N5 10 in the box): a dark broken smear with cool glints. **Weak in coin-a** (W1 399, N1 183): it sits in the hand's shadow, as the artists say, and the N5 glints read as a dotted line. Acceptable for a two-frame insert. |
| coin-b revealed table matches coin-a | **Holds by eye and nearly by count**: revealed (x 120 to 340, y 130 to 215) W2 55.5%, W1 40.9%, W3 1.0%, Ink 2.2%; coin-a right table (x 380 to 520, y 150 to 260) W2 61.7%, W1 31.4%, W3 3.9%, Ink 2.9%. These match the changelog. The revealed table is a shade darker and has fewer Oak highlights, which suits the left fall-off. No mirror repeat is visible at 1x or 2x. |
| coin-b wall N1 to N4 only | **Holds** for the wall (N3 8,136, N2 7,536, N4 452, N1 582); the W1/W2 in the box is the chair's edge. |
| Wet near strip has no warm pixel | **Holds** (0 H-ramp pixels below y 250 in the wet composite). |
| Glint prop 40 x 8, binary alpha | **Holds.** Not placed in the evidence composite (see note above). |
| Shrine and waymarks top-lit only | **Holds.** Left-light and right-shade columns are gone; crowns are N6 over N5. |

---

## 1. inn: FIX (7.9)

The window is a window again (light 7 to 8), the purse is findable (silhouette 7 to 8) and the scarf wrap now folds round the neck. It misses by one point in the sum.

1. **Make the purse read as an empty purse, not a bread roll.** Today (x 372 to 397, y 265 to 275) it is a horizontal peanut: two Tan lobes either side of the Ink notch, lying flat. Stand the neck up: a gathered neck at the left end, 4 px wide and 3 px tall, rising 2 px above the body's top line, with the Honey cord tied round it in 2 px. Flatten the body to 6 to 7 px tall and let it sag, wider at the bottom than the top, with two or three 1 px Char crease lines radiating from the neck across the Tan. Drop the Honey top light on the right lobe so only the neck side catches light. The collapsed, creased shape is what says "empty".
2. **Clean the floor speckle** (x 150 to 330, y 225 to 300, critic B's note, not done this round). Merge Ash and Pewter flecks under 3 px into their neighbours, and keep the board grain as 4 to 12 px runs along the plank direction, so the mid floor reads as worn boards, not static.
3. **Break the scarf tail's last regularity.** The four folds now differ in width, but each still runs almost the full length (about y 200 to 330) as a straight vertical stripe. Stop two of the troughs 15 to 25 px above the hem, let the rightmost fold kink 2 px outwards where it passes the chair back (about y 255), and narrow the tail by 2 to 3 px over its last 20 px, so it hangs and tapers like cloth.

## 2a. coin-a: FIX (7.8)

The flagon relief now reads as a tankard (style 7 to 8) and nothing in the frame competes with the coin. The one thing left from round 4 is the knuckles, and it costs both outline and cleanliness.

1. **Redraw the knuckle creases** (fingers about x 100 to 300, y 60 to 210 in the shipped file). They are still W2 and W1 blots 3 to 6 px across, and at 1x and 2x they read as holes or bruises. Make each a 1 px W2 arc 3 to 4 px long, curving with the finger, with one W5 pixel on its upper lip. At most two per finger.
2. **Give the hand a top light.** The back of the hand is a broad W4 plane with W3 shadow and almost no W5. Lay a 1 to 2 px W5 run along the top of each knuckle and the ridge of the index finger, so the hand has 3 tones plus a highlight (4.6.2) and reads as lit from above.
3. **Join the trail glints.** In coin-a the N5 glints in x 212 to 252 read as a dotted line in the hand's shadow. Merge them into one 4 x 1 N5 run next to the coin and one 3 x 1 N4 run further back, as coin-b does.

## 2b. coin-b: SHIP (8.0)

Both round 4 problems are gone. The revealed table now continues coin-a's planks and seams with no join, and the wall has a peg rail, two hung cloaks and wainscot, all under N4. The smear reads as wet.

Optional: the die face on the coin is a flat Bone square at 1x; one N6 pixel on its lower-right edge would show it as a raised relief, like the flagon.

## 3. door (closed): SHIP (8.0), confirmed

Byte-identical to round 4 (see Claims). Verdict and scores carried.

## 4. door-open: SHIP (8.1)

All three round 4 fixes landed. The keeper has shoulders and a tankard and reads as a barkeep, the laugher's head is thrown back with a hand to his chest, the hearth reads as a small fire mouth with its light stepped onto the boards, and the chandelier is a ring of flames with a stepped glow and no shade.

Optional, for a later pass: the near figure at the sill (x 352 to 380) is still a rounded hump at 1x; a 2 px hat brim or a raised tankard on his near side would finish him. The hearth is small (13 px wall), as the artists say.

## 5. road (dry composite): SHIP (8.0)

The far field is calm: large fields, 1 px N2 hedges, no terraces. Gravel clusters give the bare stretches material, and the countdown stones are four different, decreasing marks.

Optional: in the composite a black far hedgerow-tree crown (about x 232 to 238, y 268 to 276) sits right against the Newcomer's back shoulder and reads as a dark blob stuck to him. Move that tree 20 px in the far layer, or keep trees out of x 220 to 260 at the start position.

## 6. road-wet (composite): SHIP (8.0)

The baked warm streaks are gone, the green crown line is broken into pieces, and the flecks are now a few real puddles with C3 tops and C1 lips. With the glint placed under the far light, the frame has exactly one warm source and its reflection. Ships on the condition in the road-wet note above.

## 7. props: FIX (7.9)

The tallies count, the dice cup tapers and its mouth faces the die, the shrine cap is a plain gable and every stone is top-lit. One new problem pulls originality down.

1. **Stop the ribbon reading as blood.** The ribbon is now F2 over F1 (rows 34 to 35) with two tails running down to row 42 with a kink. On the Ash shaft at 4x and in the composite it reads as a red band with blood running down the stone, almost a red Λ: a sacrificial altar, not a wayside shrine with an offering. Shorten the tails to 3 px, angle them outwards 45 degrees from the knot, remove the kinks, and put one N7 or W5 pixel on the knot so it reads as cloth tied on. Keep the band itself.
2. **Make the dice cup read at 1x.** At 4x it is a tipped cup; at 1x it is a 10 px brown smudge beside the candle. Raise its top line from W3 to W4 for 6 px nearest the mouth, and widen the Tan mouth ring to 2 px on its outer side with one more W5 pixel, so the open mouth (the one thing that says "cup") survives at play size.
3. **Open the 7-stone's ladder.** At 3-row pitch the 7 cuts merge into a ladder at 1x. Alternate the cuts on the two edges (4 on the lit left, rows 5, 11, 17, 23; 3 on the right, rows 8, 14, 20), each 3 px long with its N6 lip, so every cut has lit stone on both sides of it.

## 8. arrival traveller: FIX (7.7)

All three round 4 fixes landed: the scarf no longer reads as an arm, the H4 front rim is broken under the arm, and the hood is a rounded hood with the face inside it. Flipped to walk left, the H4 rim now faces the door, which is right. What the fixes cost is the Honey scarf, the Newcomer's one constant mark (palette W5 "Newcomer's scarf"): it is now a 1 px diagonal and a 2 px nub, so the figure reads as a generic grey pilgrim.

1. **Bring the Honey scarf back as a shape.** Draw the wrap as a 2-row W5 band over a W4 row across the neck and shoulder under the cowl (rows 22 to 24, the full shoulder width), and make the tail 3 px wide, W5 on its outer column, lying down the back from row 24 to row 31. Only its last 2 rows break the silhouette, as now. It should be the brightest warm cloth on the figure after the rims.
2. **Give the walk some cloth.** The cycle moves only the feet and a 1 px scarf flick. Sway the hem 1 px back on the contact and passing frames and 1 px forward on down and up, and drop the hood 1 px on the down frame with the body, so the figure walks rather than slides.
3. **Fix the lone blue patch.** The C3 tunic shows as a 2 x 3 blue square at the chest (row about 22), which reads as a badge. Extend it as a 1 px C3 strip down the cloak's front opening to row 32, with a C4 top pixel, so the tunic reads under the cloak.

---

## AI and procedural artefacts noted

- coin-a: knuckle creases as blots (carried from round 4).
- inn: mid-floor speckle (x 150 to 330, y 225 to 300).
- No legible text, watermark or signature anywhere. The coin relief no longer carries a text risk. The shrine ribbon's tails form a near-Λ at 4x; fix 7.1 removes it.

## Process note

The evidence composite for road-wet omits the puddle glint. Add it to `tools/composite.py` (x 474, bottom row y 320) so critics see what the game shows.
