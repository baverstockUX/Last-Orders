# Critic B: Newcomer in-hand weapons, set n2 (Warhammer, Spear, Twin Daggers)

Scope: weapon pixels only. The body poses come from the approved Shortsword strips and are not
scored against the weapon. Timing is not scored as a fault: the game stretches each strip to the
weapon's own windows from data, so the shared frame counts and frame_ms in check.md are accepted.
Calibration: rapier attack_1, cleaver heavy and chain flail heavy (passed at about 8.0 to 8.3).

Method: I viewed the hit-frames sheets, the closeups for warhammer attack_3 and twin daggers
attack_2, and the cleaver heavy calibration sheet. I also diffed every raw strip frame against
the matching Shortsword frame and against the other strips of the same weapon, and printed pixel
maps of each held frame. All coordinates are cell-local (0 to 127, 0 to 79) and frames are 0-based.
The held frames are frame 1 of each attack and frame 2 of the heavy.

check.md: all 12 strips pass (binary alpha, off-palette 0, no edge pixels, 16 to 17 colours).

| Weapon | n1 (B) | n2 (B) | Ship at 8.0 |
|:-|:-|:-|:-|
| Warhammer | 7.4 | 7.8 | No |
| Spear | 7.6 | 7.8 | No |
| Twin Daggers | 6.7 | 7.0 | No |

---

## 1. Warhammer: 7.8 / 10

Good progress. The heavy is now its own move: heavy f2 differs from attack_3 f1 in 1556 px, with a
full overhead arc from behind the scarf to the floor in front. The attack_1 f1 head is now a closed,
Ink-outlined pewter block with a 2 px highlight, and nothing is clipped on y=79. Three things still
hold it under 8. The finisher (attack_3) reads as a jab, not a slam. Its smear does not come from
where the anticipation put the hammer. And the head changes shape from strip to strip.

| # | Criterion | Score | Note |
|:-|:-|:-|:-|
| 1 | Palette discipline | 8 | Pewter ramp on the head, leather browns on the haft, Candle smear with a Straw leading edge. A Candle flash on heavy f2 is correct per 5.5. |
| 2 | Silhouette and readability | 7 | attack_1 and heavy read as hammer blows at 1x. attack_3 f1 reads as a horizontal poke with a mallet. |
| 3 | Scale, grid and technical fit | 8 | Canvas, anchor and alpha are clean. No floor clipping in the held frames. |
| 4 | Outline and line quality | 8 | The head outlines are closed now. The haft is a clean 1 px line with an Ink edge. |
| 5 | Pixel cleanliness | 8 | No orphans in the head clusters. The smear ends taper with grey (b) pixels, as the cleaver's do. |
| 6 | Light, form and material | 7 | 3 tones plus a highlight on the head in attack_1 f1. On heavy f2 the head is almost all Candle W (x84 to 90, y63 to 70), so the material disappears into the smear. |
| 7 | Value hierarchy in context | 8 | The smear pops well over the Act 1 background. |
| 8 | Style and set consistency | 7 | Head design drifts: tapered to a 3 px point in attack_1 f1 (aaa at x82 to 84, y74), a plain rectangle in attack_3 f1, tapered again in heavy f2. The icon shows a flat face with a back spike. |
| 9 | Animation | 7 | attack_3 f0 holds the hammer low behind the hip (x37 to 61, y52 to 66), but the f1 smear starts high above the head (x73 to 80, y30 to 33). The arc has no source. |
| 10 | Originality and world fit | 8 | A plain tavern-forge hammer that fits the Newcomer. |

Mean 7.6, rounded up to 7.8 for the clear gain on the two moves the player sees most (attack_1 and
heavy). No criterion is below 6.

### Fixes (Warhammer)

1. **attack_3 f1 (held finisher): make it a slam.** Keep the approved arm. Angle the haft down
   from the hands (about x80, y52) to a head centred near x98, y66. The head should then fill
   about x95 to 101, y60 to 72 instead of the current x94 to 100, y45 to 57. Extend the existing
   smear (x73 to 107, y30 to 51) down and around so it ends behind the head's new top edge.
   That gives the combo's finisher a downward weight that attack_1 lacks.
2. **attack_3 f0 (anticipation): match the smear origin.** The hammer is low and behind the hip
   at x37 to 61, y52 to 66, but f1's smear starts at x73 to 80, y30 to 33. Either raise the f0
   head over the shoulder (around x50 to 60, y22 to 34) or start the f1 smear low behind the
   body. One continuous path is required by 5.4.
3. **Lock one head design across all strips.** Use a flat striking face about 6 x 8 px plus a
   2 to 3 px back spike, matching the icon. Apply it to attack_1 f1 (replace the point at x82 to
   84, y73 to 74, which reads as an axe bit), attack_3 f1, heavy f2 and the recovery frames
   (attack_1 f2 to f3, attack_3 f2 to f4, heavy f7).
4. **heavy f2: keep the head as metal under the flash.** The head (x83 to 90, y63 to 74) is
   Candle W at y63 to 70, with an Ink column only at x90 to 91 separating it from the smear.
   Keep the head pewter (p and a) with Candle only on its top row and leading edge (y63, x89 to 90).
   Close the Ink outline on its top at y62 so it separates from the smear at x86 to 95, y58 to 64.
5. Minor: attack_2 is unused in game. Only apply fix 3 so a stray frame never shows a
   different head.

---

## 2. Spear: 7.8 / 10

The heavy is fixed. f2 now angles the shaft upward, and the strip differs from attack_3 in 286 px
in the held frame. The spearhead in attack_1 f1 has grown to a proper leaf (x106 to 113, y48 to 53,
with a Straw top rim at y49 and a Candle tip pixel at x114, y50). The shaft keeps a full Straw W6
top rim. Reach reads at 1x, and the long horizontal line is the weapon's identity. What holds it
back: the finisher is still a copy of attack_1, the thrust streaks are flat blocks, and the heavy's
flash erases the spearhead.

| # | Criterion | Score | Note |
|:-|:-|:-|:-|
| 1 | Palette discipline | 8 | Leather and wood ramps on the shaft, pewter head, Straw rim, Candle streaks. |
| 2 | Silhouette and readability | 8 | Reach is obvious at 1x and at 50%. attack_2 angles down, the heavy angles up. |
| 3 | Scale, grid and technical fit | 8 | Clean. The tip stays inside the cell (max x118). |
| 4 | Outline and line quality | 7 | The shaft and head outlines are clean. On heavy f2 the head's top outline is open at y44 to 46 where Candle W touches the background. |
| 5 | Pixel cleanliness | 7 | Streak blocks are 5 to 8 px flat rectangles (attack_1 f1 x98 to 103, y48 to 49). attack_2 f1 streak has notches (x95 to 103, y54). |
| 6 | Light, form and material | 8 | 3 tones on the shaft with a top rim, pewter head with a highlight. Wood and steel are distinct. |
| 7 | Value hierarchy in context | 8 | The weapon pops over the background without overpowering the head of the figure. |
| 8 | Style and set consistency | 8 | Now close to the rapier's finish in the light attacks. |
| 9 | Animation | 7 | attack_3 f1 is attack_1 f1 shifted 3 px right, with a 3 px tip glint added. The combo's finisher has no read of its own. |
| 10 | Originality and world fit | 8 | A practical boar spear that fits. |

Mean 7.7, rounded to 7.8. No criterion is below 6.

### Fixes (Spear)

1. **attack_3 f1 (held finisher): set it apart from attack_1 f1.** Today the shaft runs flat at
   y51 to 53 to a head at x106 to 118, the same line as attack_1 f1 at y50 to 53. Change the line
   of the thrust: rise it 3 to 4 px over its length (head about y45 to 49) or drop it like a low
   lunge. Then double the streak length so the finisher carries more energy than attack_1.
   Same body, new weapon line.
2. **heavy f2 (held): keep the spearhead under the flash.** The head area x104 to 118, y44 to 49
   is mostly Candle W, and only 4 b pixels (x111 to 114, y48 to 49) remain. Redraw the leaf head
   from attack_1 f1 (pewter, Ink outline) at the new upward angle. Put Candle only on its top
   edge and on a 2 px tip glint. Keep the Candle streak behind the head, on x88 to 103 only.
   Close the top outline at y44 to 45.
3. **Thrust streaks, attack_1 f1 and attack_3 f1: taper them.** The blocks at x98 to 103,
   y48 to 49 (attack_1) and x99 to 106, y49 to 50 (attack_3) sit on the shaft like a wrapped rag.
   Replace each with 1 px streak lines that run 1 px above and below the shaft. Make them thickest
   just behind the head and taper them back over 12 to 16 px. Leave a 1 px gap so the shaft's
   Straw rim at y50 to 51 still reads.
4. **attack_2 f1 streak:** fill the notches at x96 to 98 and x100 to 102 on y54. They read as
   sawtooth, not motion.

---

## 3. Twin Daggers: 7.0 / 10

There are real gains. The second dagger is now present, reverse-grip at the chest, in every frame
(for example attack_1 f1 x65 to 67, y56 to 61), and attack_1 f1 has a clean crescent smear (x80 to
84, y53 to 69). But two of n1's blocking fixes are not done. attack_2 f1 still has effectively no
smear. And the heavy is still attack_3 with a patch: heavy f1 is pixel-identical to attack_3 f0,
heavy f2 differs from attack_3 f1 in only 101 px (all inside x66 to 84, y54 to 76), and heavy f5
to f7 are identical to attack_3 f3 to f4. With attack_1 and attack_2 alternating over five cuts,
attack_2 is half of everything the player sees, so its missing smear costs more than it would on
any other weapon.

| # | Criterion | Score | Note |
|:-|:-|:-|:-|
| 1 | Palette discipline | 8 | Pewter blades with b and W highlights, leather grips, Candle smears. |
| 2 | Silhouette and readability | 6 | attack_1 reads. In attack_2 f1 the blade lies inside the forearm (diagonal x61 to 77, y49 to 62), so the action is not readable in silhouette. |
| 3 | Scale, grid and technical fit | 8 | Clean. |
| 4 | Outline and line quality | 7 | The blades are 1 px lines with Ink sides. They are clean, but thin. |
| 5 | Pixel cleanliness | 7 | No noise, but the primary blade in attack_1 f1 is a 1 px wide, 4 px diagonal (x76 to 79, y64 to 67), below the 2 px cluster minimum in 5.4. |
| 6 | Light, form and material | 7 | Steel highlights are present, but the blades are too small to carry 3 tones. |
| 7 | Value hierarchy in context | 7 | The smears pop. The blades without smears are lost against the tunic in attack_2. |
| 8 | Style and set consistency | 7 | Below the rapier's finish. The heavy reuses attack_3 where all the passed weapons have their own heavy arc. |
| 9 | Animation | 6 | attack_2 f1 has 4 Candle pixels ((70,54), (71,54), (69,55) and one more), so it has no smear. The heavy has no distinct read (see above). |
| 10 | Originality and world fit | 8 | A cutpurse's pair of knives, the chest reverse grip, suits the Newcomer. |

Mean 7.1, held at 7.0 because the two unresolved n1 fixes hit the most-seen frame and the heavy.
No criterion is below 6, but criteria 2 and 9 sit on the floor.

### Fixes (Twin Daggers)

1. **heavy: give it its own move.** heavy f1 = attack_3 f0 (0 px different). heavy f2 differs from
   attack_3 f1 in only 101 px in x66 to 84, y54 to 76. heavy f5, f6 and f7 = attack_3 f3, f4 and f4.
   Redraw at least f1 to f3 as a distinct cut: for example, both blades swept out together in a
   crossing X, with the primary reaching x90 to 95 and the reverse-grip blade sweeping low in
   front. Give f2 two stacked smears. Candle on the blades on f2 per 5.5.
2. **attack_2 f1 (held): add the smear and pull the blade out of the arm.** Today the blade runs
   down the forearm from about (77,49) to (61,62), and only 4 Candle pixels exist near (70,54).
   Put the blade beyond the raised fist (fist at about x76 to 82, y40 to 47), pointing up and
   forward, to about x84 to 88, y34 to 40. Add a rising crescent outside the arm, from about
   (64,66) up to (86,36), 3 to 4 px thick at mid-arc and tapering at both ends. Match the weight of
   attack_1 f1's smear (x80 to 84, y53 to 69) so the alternating cuts feel even.
3. **Primary blade size, all held frames:** make it at least 2 x 6 px with an Ink outline and a
   b or W edge highlight. In attack_1 f1 grow the blade at x76 to 79, y64 to 67 to about x76 to 82,
   y62 to 68. Then it survives at 1x, and at 50% it is still a blade, not a line.
4. **attack_3 f1 (finisher): make the arc the biggest of the combo** (5.5 notes). The smear today
   is a short crescent that hugs the body front. Extend it above head height and out to about x90,
   so the fifth cut reads as the finisher.

---

## Shared notes

- The Warhammer and Spear are one focused pass from 8: each needs its finisher re-posed and one
  readability fix in the heavy's held frame. Twin Daggers needs a heavy drawn from scratch.
- Candle flashes on heavy f2 (Warhammer and Spear) are correct per 5.5. Keep the flash to edges and
  glints so the weapon's material and shape survive the held frame. The cleaver heavy shows this:
  its flash sits in the smear and the cleaver keeps its pewter body.
