# Critic A: in-hand weapon strips n1 (Warhammer, Spear, Twin Daggers)

Rubric: art bible Appendix A, with sections 4.3 to 5.5. Calibration: rapier attack_1 and cleaver
heavy (passed at about 8.0 to 8.3); chain_flail_heavy_6x_part1.png was not on disk, so I calibrated
on the other two. Automated check (check.md): all 12 strips binary alpha, 16 to 17 colours, 0
off-palette, 0 opaque pixels on the left, right or top cell edge.

Pixel positions are cell coordinates (0 to 127 by 0 to 79, anchor 64,79) read off the 6x closeups,
accurate to about 1 px. Frames are 0-based. The held frames are frame 1 of each attack and frame 2
of the heavy.

| Weapon | Overall | Ship (8.0, no criterion below 6) |
|:-|:-|:-|
| Warhammer | 7.8 | No, near miss |
| Spear | 7.5 | No |
| Twin Daggers | 6.9 | No (criteria 2 and 9 below 6) |

Cross-set note (all three, for the producer and game-designer rather than the artist): every strip
uses the Shortsword frame counts and timings ([50, 80, 80, 80], [80, 100, 90, 90, 80], heavy 720 ms).
Section 5.5 says Twin Daggers have 3-frame light attacks at 40, 60 (smear), 70 ms and that the
Warhammer and Spear take frame counts from their own tuned windows. If the runtime drives timing from
data, this is only a sheet metadata mismatch; if not, the Warhammer's 50 ms anticipation undermines
"slow", and the Daggers break the spec. I have marked it down under criterion 9.

---

## 1. Warhammer: 7.8

The strongest of the three. The head shape matches the icon (squared face with a pointed back),
it reads well at 2x against the Act 1 brick and the heavy has real impact: frame 4 plants the
head flat on the floor line, frames 5 to 7 recover cleanly. The construction is on a par with the
passed Cleaver heavy. It falls short on the finisher, which shares its held pose with the heavy, a
smear that does not join up with the wind-up, and a head that sinks into the floor in heavy frame 3.

| # | Criterion | Score | Note |
|:-|:-|:-|:-|
| 1 | Palette discipline | 8 | Steel ramp on the head, wood on the haft, Candle smear; nothing wasted |
| 2 | Silhouette and readability | 8.5 | Hammer head unmistakable at 1x and 2x; matches icon |
| 3 | Scale, grid and technical fit | 7.5 | Canvas and anchor fine; heavy f3 head cut by the floor line; timings are Shortsword's |
| 4 | Outline and line quality | 8 | Clean Ink outline on head; haft 1 px wood inside a consistent outline |
| 5 | Pixel cleanliness | 8 | No orphans seen; clusters deliberate |
| 6 | Light, form and material | 7.5 | Steel has top light and highlight; haft is a single wood tone with no ramp |
| 7 | Value hierarchy in context | 8.5 | Head is the brightest mass in the composite, as it should be |
| 8 | Style and set consistency | 8 | Sits with Cleaver and Shortsword; smear language matches |
| 9 | Animation | 7 | Good heavy impact; finisher held frame duplicates the heavy; attack_1 smear disconnected from wind-up; 50 ms anticipation does not sell weight |
| 10 | Originality and world fit | 7.5 | A plain tavern-cellar hammer that fits; no story detail |

### Fixes

1. **attack_3 frame 1 (held finisher) vs heavy frame 2 (held heavy):** both use the same crouched
   body with a downward arc, so the two big hits are indistinguishable in the held frame. Give the
   finisher its own read: either make its smear a flatter, wider horizontal arc (about x 70 to 104,
   y 40 to 70) so it reads as a sideways sweep, or keep the downward arc and differentiate the heavy
   further (see fix 4). The finisher must not look like a smaller heavy.
2. **attack_3 frame 1:** the smear (about x 83 to 101, y 36 to 77) is drawn over the leading face of
   the head (about x 81 to 94, y 65 to 77), eating its right edge at x 90 to 95. Put the head in
   front of the smear, or end the smear 1 px behind the head's outline, so the steel face stays
   whole.
3. **attack_1 frame 1:** the smear starts at about (82, 34) but the head in frame 0 sits at about
   x 54 to 67, y 13 to 27. Extend the arc up and back to start near (70, 22) so the eye tracks the
   head from wind-up to impact. Keep the grey (Pewter) tail at the start, as the Cleaver does.
4. **heavy frame 2:** the head (about x 81 to 94, y 65 to 79) should carry the Candle flash per 5.5,
   as the Cleaver heavy frame 2 head does; at present it reads as ordinary light steel. Make the head
   face Candle N8 with the outline kept, so the held heavy frame is unmistakable.
5. **heavy frame 3:** the head (about x 75 to 89, y 70 to 79) runs into row 79 with its lower outline
   missing, so it reads as sunk into the floor a frame before the impact. Lift it 2 px so its bottom
   Ink outline sits on row 78, or match frame 4's flat planted position.
6. **All frames, haft:** the handle is one wood tone. Add a lit top pixel run in the next wood step
   along the upper side of the haft, so wood and steel read as different materials (4.6 rule 2).
7. **Timing (heavy and attack_1 frame 0):** raise to the warhammer's tuned windows if the runtime
   reads sheet timings; a 50 ms anticipation does not read as slow. Flag to the game-designer.

Top 3: fixes 1, 3 and 4.

---

## 2. Spear: 7.5

The thrust bodies are the Rapier's and suit a spear well; reach reads instantly at 2x and the heavy
frame 1 overhead raise is a good wind-up. The problems are technical and repeat across the
strongest frames: on the deepest thrusts the spearhead is cut off by the right cell edge, so the
point that sells the reach is missing; the smear floats above the shaft; and the four held frames
are near-identical horizontal jabs.

| # | Criterion | Score | Note |
|:-|:-|:-|:-|
| 1 | Palette discipline | 8 | Wood and steel ramps correct; Candle smear |
| 2 | Silhouette and readability | 8 | Long horizontal line reads as reach at 1x |
| 3 | Scale, grid and technical fit | 6.5 | Spearhead truncated at x 126 in four frames (check passes only because the head was cut) |
| 4 | Outline and line quality | 7.5 | Shaft outline clean; truncated tips leave a flat stub with no point |
| 5 | Pixel cleanliness | 8 | Clean |
| 6 | Light, form and material | 7.5 | Head has a highlight; shaft one tone like the hammer haft |
| 7 | Value hierarchy in context | 8 | Reads over brick; the thin shaft sits close to the mortar value in places |
| 8 | Style and set consistency | 8 | Matches Rapier construction |
| 9 | Animation | 6.5 | Held frames of attack_1, attack_2, attack_3 and heavy are nearly the same jab; detached smear |
| 10 | Originality and world fit | 7 | Fits; generic |

### Fixes

1. **attack_3 frames 1 and 2, heavy frames 2 and 3:** the spearhead runs into the right edge and is
   truncated at about x 119 to 126, y 44 to 51, leaving a flat stub. Shift the spear back so the full
   leaf head (6 px plus a 1 px Ink point) ends at x 124 or less. If the reach must be kept, slide the
   grip: show 4 to 6 px of shaft behind the hand rather than pushing the head off the canvas.
2. **attack_1 frame 1, attack_2 frame 1, attack_3 frame 1, heavy frame 2:** the smear is a 1 to 2 px
   cream streak floating above the shaft (attack_1 frame 1 about x 90 to 114, y 41 to 44, with a gap
   to the shaft at y 46). Redraw it as a wedge hugging the shaft: 3 px tall at the head, tapering to
   1 px about 20 px back, touching the shaft's upper outline. That makes the thrust smear read as the
   spear's own motion, as the Shortsword arc does.
3. **Held frames, combo differentiation:** attack_1 frame 1 (level), attack_2 frame 1 (slight
   downward angle) and attack_3 frame 1 (level) are almost the same. Angle attack_2 frame 1 about
   10 px further down at the tip (low jab) and give attack_3 frame 1 the longest, thickest smear in
   the set, so the finisher reads as the biggest hit.
4. **attack_3 frame 0 and attack_1 frame 0:** the rear end of the shaft (about x 21 to 29, y 74 to 78
   in attack_3 and x 30 to 33, y 77 to 79 in attack_1) is light steel and reads as a second
   spearhead, so the spear appears to flip end-for-end into frame 1. Make the butt a 2 px Pewter or
   Ink cap as in heavy frame 1, and keep it off row 79.
5. **heavy frame 2:** add the Candle flash to the head per 5.5 so the held heavy frame differs from
   the light thrusts at a glance.
6. **All frames, shaft:** add a lit top run in the next wood step (4.6 rule 2).

Top 3: fixes 1, 2 and 3.

---

## 3. Twin Daggers: 6.9

The weakest set. The core identity, two daggers, is not legible: in the held frames of attack_1 and
attack_2 only one dagger is visible, in the same front hand, so the alternation and the reverse grip
read as one dagger flipped rather than a second blade. attack_2's held frame has no smear at all.
In the 2x composite the daggers are small glints that are hard to tell from the empty hand.

| # | Criterion | Score | Note |
|:-|:-|:-|:-|
| 1 | Palette discipline | 8 | Correct steel ramp; Straw crossguard; no off-palette |
| 2 | Silhouette and readability | 5.5 | "Twin" not readable at 1x or 2x; icon shows two crossed blades |
| 3 | Scale, grid and technical fit | 7 | Canvas fine; 4-frame Shortsword sheets where 5.5 specifies 3 frames at 40, 60, 70 |
| 4 | Outline and line quality | 7.5 | Blades clean but very thin; guard pixels fiddly |
| 5 | Pixel cleanliness | 7.5 | Crossguard in attack_2 frame 2 breaks into near-single pixels |
| 6 | Light, form and material | 7 | Blades too small to carry 3 tones plus highlight |
| 7 | Value hierarchy in context | 7 | Weapon barely registers against the body in the composite |
| 8 | Style and set consistency | 7.5 | Construction matches siblings; detail level lower |
| 9 | Animation | 5 | attack_2 held frame has no smear (5.4: exactly one per swing); attack_1 smear tiny; frame counts off spec |
| 10 | Originality and world fit | 6.5 | Generic; nothing ties it to the Tale or the tavern |

### Fixes

1. **attack_2 frame 1 (held):** there is no smear. Add one: a short reverse-direction arc, opposite to
   attack_1's, running from about (86, 34) down and back to about (70, 58), 2 to 3 px wide in Candle
   with a Straw inner edge. Without it the second of the five cuts has no active read.
2. **All four anims, off-hand dagger:** the rear hand (about x 45 to 57, y 42 to 49 in attack_1 and
   attack_2 frame 1) is empty. Put the second dagger in it in every frame, 5 to 6 px of blade plus
   guard, so both blades are visible at all times and attack_2's reverse grip clearly belongs to the
   other hand. If attack_2 must use the front hand, at least show the first dagger resting in the
   rear hand so the switch reads.
3. **attack_1 frame 1:** the smear (about x 81 to 88, y 48 to 68) and blade (about x 75 to 86, y 61
   to 67) are small enough to vanish at 1x. Lengthen the blade by 2 px and widen the smear to 3 px at
   its centre, keeping it short and quick; it should read as a cut, not a flicker.
4. **attack_2 frame 1, blade:** the reverse-grip blade (about x 68 to 86, y 34 to 57) runs along the
   forearm and merges with the arm's outline. Separate it by 1 px of background or angle it 15 to 20
   degrees off the forearm so the reverse grip is visible.
5. **attack_2 frame 2:** the Straw crossguard (about x 74 to 83, y 28 to 36) breaks into 1 px
   fragments; make it a 2 px cluster each side of the grip.
6. **heavy frame 2 (held):** the crescent smear (about x 76 to 89, y 49 to 76) is barely larger than
   attack_3 frame 1's (about x 82 to 89, y 48 to 72), so the heavy and the finisher look alike. Make
   the heavy a double, crossed smear (one per dagger) and flash both blades Candle per 5.5.
7. **Frame counts:** rebuild the light attacks to the 3-frame spec in 5.5 (40, 60 smear, 70), or get
   the spec changed by the game-designer; at present the sheets match neither.

Top 3: fixes 1, 2 and 3.
