# Critic A: in-hand weapon strips n4 (Warhammer, Spear, Twin Daggers)

Rubric: art bible Appendix A, with sections 4.3 to 5.5. Calibration: rapier attack_1 (viewed this
round), cleaver heavy part 1 and chain_flail heavy part 1, which passed at about 8.0 to 8.3.
Automated check (check.md): all 12 strips binary alpha, 16 to 17 colours, 0 off-palette, 0 opaque
pixels on the left, right or top cell edge. Per the brief, shared frame counts and frame_ms are not
a timing fault (the runtime stretches each strip to the weapon's own windows), so criterion 9 judges
poses, smears and holds only. Body pixels are approved and not scored. Warhammer attack_2 is unused
in play and was not scored.

Viewed: every closeup for the three weapons (warhammer attack_1, attack_3, heavy parts 1 and 2;
spear attack_1, attack_2, attack_3, heavy parts 1 and 2; twin daggers attack_1, attack_2,
attack_3, heavy parts 1 and 2), the three 2x Act 1 composites, the three icons, and both n3 reports.

Pixel positions are cell coordinates (0 to 127 by 0 to 79, anchor 64,79) read off the 6x closeups,
accurate to about 2 px; they agree with critic B's n3 pixel maps where we overlap. Frames are
0-based. Held frames: frame 1 of each attack, frame 2 of the heavy.

| Weapon | n3 (A) | n4 (A) | Ship (8.0, no criterion below 6) |
|:-|:-|:-|:-|
| Warhammer | 8.2 | 8.2 | Yes |
| Spear | 7.9 | 8.1 | Yes |
| Twin Daggers | 7.6 | 7.8 | No |

---

## 1. Warhammer: 8.2

Holds its pass, but almost nothing moved this round. The held frames are strong: attack_1 f1 lands
the head low and forward under a clean pale arc, attack_3 f1 brings the head down from a high arc,
and the heavy is still the best of the three sets (overhead chamber in f1, big flash crescent in
f2, head planted at the floor in f4, head carried beside the face in f6 and f7). The head (flat
face, tapered back spike) matches the icon in every strip and reads at once in the 2x composite.
The n3 notes are all still open: the finisher's wind-up has no overhead source, the attack_1 smear
still starts against the hair with no tail back to the f0 head, the heavy f2 outline still breaks
where head meets smear, and the haft X in attack_3 f4 remains. None is individually below the bar,
so it stays level with the Cleaver heavy, not above it.

| # | Criterion | Score | Note |
|:-|:-|:-|:-|
| 1 | Palette discipline | 8.5 | Pewter head, wood haft with Straw rim, Candle and Pewter smears |
| 2 | Silhouette and readability | 8.5 | Unmistakable hammer at 1x and in the 2x composite; matches icon |
| 3 | Scale, grid and technical fit | 8.5 | Clean; heavy f4 and f5 heads sit right on the feet row |
| 4 | Outline and line quality | 8 | Heavy f2 right side broken; attack_3 f4 haft X |
| 5 | Pixel cleanliness | 8 | Deliberate clusters; single Ink pixels at the heavy f2 head and smear seam |
| 6 | Light, form and material | 8 | Top-lit steel with highlight; haft reads as wood |
| 7 | Value hierarchy in context | 8.5 | Head and smears are the brightest masses over the Act 1 brick |
| 8 | Style and set consistency | 8.5 | One head design across strips; construction matches Cleaver |
| 9 | Animation | 8 | Heavy excellent; attack_1 and attack_3 arcs still jump from their wind-ups |
| 10 | Originality and world fit | 7.5 | A plain tavern-forge hammer; fits, no story detail |

### Fixes

1. **attack_3 frame 0 (finisher anticipation, carried from n2 and n3):** the head still sits low
   behind the shoulder (about x 45 to 60, y 46 to 56) while frame 1's smear starts high at about
   (77, 34). Raise the f0 head over the rear shoulder to about x 48 to 60, y 18 to 30 with a closed
   Ink outline, so the overhead arc of the finisher has a visible source. This is half of every
   light combo, so it is the single most valuable fix.
2. **attack_1 frame 1 (held):** the smear begins at about (75, 44), pressed against the back of
   the hair, while the f0 head is at about x 55 to 66, y 23 to 34. Add a 4 to 6 px tapering Pewter
   tail up and back to about (68, 30), 1 px clear of the hair outline.
3. **heavy frame 2 (held):** where the crescent meets the head's right side (about x 89 to 92,
   y 63 to 69) the Ink outline breaks into single dark pixels. Close it as one unbroken 1 px line;
   keep the head body Pewter with Candle only on its top row and leading edge.
4. **attack_3 frame 1:** the smear's start is a flat 2 px Pewter bar (about x 77 to 84, y 34 to
   36). Taper it to a 1 px point over 4 px so it reads as motion, not a stick.
5. **attack_3 frame 4:** the haft still crosses the fist in a small dark X at about x 74 to 78,
   y 59 to 62. Redraw as one continuous haft passing behind the fist.
6. **heavy frame 5:** the head's lower outline is ragged (about x 77 to 89, y 72 to 79) with an
   Ink notch in its face. Square the face to match f4 and lift the lowest pixel to y 78.

Top 3: fixes 1, 2 and 3.

---

## 2. Spear: 8.1

Crosses the bar. The n3 streak fault is addressed: the held thrusts now carry solid streaks with no
Ink pixels between them. attack_1 f1 has a two-tone Candle and Straw band on the forward shaft
(about x 89 to 99, y 50 to 55) that tapers into the head; attack_3 f1 has a stepped, solid streak
that rises with the finisher's upward line (about x 83 to 100, y 43 to 50), and heavy f2 adds a
long detached 1 px Candle line above the shaft (about x 83 to 106, y 48) on top of the on-shaft
band, which reads as the biggest and fastest thrust of the set. attack_2 f0 now lifts the tip off
the feet row (lowest pixel about y 75 to 76). Wind-ups have a real draw-back with the head forward
and the butt trailing. Reach is obvious at 1x in the composite and the leaf head and dark shaft
match the icon. It sits just above the Rapier rather than well above it because the streaks still
lie on the shaft (in attack_1 f1 they read partly as a lit section of wood), the heavy f2 upper
line is 1 px and floats, and the heavy f5 recovery digs the tip into the floor.

| # | Criterion | Score | Note |
|:-|:-|:-|:-|
| 1 | Palette discipline | 8 | Wood ramp with Straw rim, Pewter head, Candle and Straw streaks |
| 2 | Silhouette and readability | 8.5 | Reach obvious at 1x; level, low, rising and overhead lines distinct |
| 3 | Scale, grid and technical fit | 8 | Clean; heavy f5 tip on the feet row; heavy f2 tip near the right margin |
| 4 | Outline and line quality | 8 | Shaft and head clean; checkered streaks gone |
| 5 | Pixel cleanliness | 8 | Streaks now solid clusters; heavy f2 upper line is a lone 1 px run |
| 6 | Light, form and material | 8 | Head keeps its material under the flash; wood and steel distinct |
| 7 | Value hierarchy in context | 8 | Streaks lead the eye to the tip; head pops over brick |
| 8 | Style and set consistency | 8 | Construction and streak language now close to the Rapier |
| 9 | Animation | 8 | Distinct thrust lines, real draw-back, heavy chamber reads |
| 10 | Originality and world fit | 7.5 | A practical boar spear; fits, generic |

### Fixes

1. **attack_1 frame 1 (held, most-seen thrust):** the streak sits on the shaft (about x 89 to 99,
   y 50 to 55) so part of it reads as a lit length of wood. Move one Candle line 1 px above the
   shaft outline and one 1 px below, tapering back from the head over about 10 px, and return the
   shaft to its wood ramp under them.
2. **heavy frame 2 (held):** the detached upper line (about x 83 to 106, y 48) is a single 1 px
   run that floats 2 px above the shaft. Make it 2 px thick for its first 4 px behind the head and
   taper it to 1 px, and add a matching shorter line below the shaft so the pair frames the thrust
   rather than reading as a second pole. Confirm the Ink tip ends at x 124 or less; it runs to the
   right edge of the closeup.
3. **heavy frame 5 (recovery):** the tip rests on the feet row (about x 88 to 92, y 77 to 79) and
   reads as digging into the floor, the fault fixed in attack_2 f0. Lift the head so its lowest
   pixel is at y 76 or above.
4. **attack_3 frame 1:** the stepped streak has three short flat runs at about x 83 to 100,
   y 43 to 50. Smooth it to a consistent 2 px stair so it reads as one tapered stroke along the
   rising line.

Top 3: fixes 1, 2 and 3.

---

## 3. Twin Daggers: 7.8

Real progress (n3: 7.6), but not yet at the passed weapons. The heavy now has a second stroke: in
f2 an off-hand diagonal runs from about (58, 60) down to (77, 78) and meets the near-hand crescent
(about x 77 to 86, y 58 to 78). The light cuts are now even: attack_1 f1's smear is a solid 3 px
crescent at mid-arc (about x 79 to 87, y 50 to 70), matching attack_2 f1 (about x 87 to 94, y 38
to 57), and attack_3 f1 is clearly the biggest arc, high and forward (about x 78 to 101, y 39 to
51). The off-hand reverse-grip blade now breaks the torso silhouette in every frame and reads at
1x in the composite. Three things hold it under 8: the heavy's two strokes meet at their ends in a
V at the floor instead of crossing in an X (the icon's crossed blades), the off-hand blade is about
twice the length of the near-hand one, so the pair reads as a dagger and a short sword, and smear
ends are still flat blocks.

| # | Criterion | Score | Note |
|:-|:-|:-|:-|
| 1 | Palette discipline | 8 | Pewter blades, Candle smears; no off-palette |
| 2 | Silhouette and readability | 8 | Both blades visible at 1x; the heavy reads as a V, not a cross |
| 3 | Scale, grid and technical fit | 8 | Clean; heavy f2 vertex reaches the feet row |
| 4 | Outline and line quality | 7.5 | Near blade 1 to 2 px; flat smear tails |
| 5 | Pixel cleanliness | 7.5 | No noise; smear ends are rectangular stubs |
| 6 | Light, form and material | 7.5 | Steel highlights present; near blade too thin for 3 tones |
| 7 | Value hierarchy in context | 8 | Smears pop; off-hand blade reads in the composite |
| 8 | Style and set consistency | 7.5 | Unequal blade lengths break the "twin" pair and the icon |
| 9 | Animation | 8 | Even alternating cuts, big finisher, heavy now two strokes |
| 10 | Originality and world fit | 7 | A cutpurse's knives; nothing yet ties it to tavern or Tale |

### Fixes

1. **heavy frame 2 (held): make the strokes cross, not meet.** The off-hand diagonal (about (58, 60)
   to (77, 78)) and the near-hand crescent (about x 77 to 86, y 58 to 78) join at a single vertex on
   the feet row. Shift the off-hand stroke up and forward so it runs from about (62, 56) to (88, 72)
   and crosses the crescent near (80, 66), with each stroke running 4 to 6 px past the crossing.
   End both strokes at y 75 or above. This gives the X on the icon and frees the floor line.
2. **Off-hand reverse-grip blade, all anims (for example attack_1 f1 about x 51 to 67, y 54 to 59;
   heavy f6 and f7 about x 52 to 66, y 59 to 64):** it is about 16 px long against the near-hand
   blade's 7 to 8 px (attack_1 f1 about x 75 to 82, y 63 to 69). Cut it to 8 to 9 px past the fist
   so the two read as a matched pair, and add the 2 x 2 Straw guard at the fist that the icon shows.
3. **Near-hand blade, all held frames:** grow it to about 2 x 8 px with an Ink outline and a Pewter
   body plus a 1 px Candle edge (attack_1 f1 about x 75 to 83, y 62 to 69; attack_2 f1 about x 73
   to 85, y 41 to 51), so it carries 3 tones and survives at 50 percent.
4. **attack_2 frame 1:** the smear ends in a flat Pewter block (about x 88 to 91, y 55 to 57).
   Taper it to a 1 px point over 4 px, as on the Rapier.
5. **attack_3 frame 1:** the smear's rear end touches the hair rim at about (78, 41). Start it 1 px
   clear of the head outline.

Top 3: fixes 1, 2 and 3.

---

## Shared notes

- Warhammer and Spear ship from this critic. The Warhammer's carried notes (finisher wind-up and
  attack_1 smear tail) are worth doing before lock, since attack_3 is half of every light combo.
- Twin Daggers needs the X crossing and equal blade lengths; with fixes 1 and 2 it should clear 8.
- The calibration weapons draw smears as solid shapes that taper to a point at both ends. Flat
  rectangular smear ends remain the commonest polish gap across all three sets.
