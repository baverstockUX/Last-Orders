# Critic A: in-hand weapon strips n5 (Spear, Twin Daggers)

Rubric: art bible Appendix A, with sections 4.3 to 5.5. Calibration viewed this round: rapier
attack_1 and cleaver heavy part 1 (passed at about 8.0 to 8.3); chain flail and warhammer heavy
carried from the n4 viewing. Automated check (check.md): all 8 strips binary alpha, 16 or 17
colours, 0 off-palette, 0 opaque pixels on the left, right or top cell edge. Per the brief, shared
frame counts and frame_ms are not a timing fault (the runtime stretches each strip to the weapon's
own windows), so criterion 9 judges poses, smears and holds only. Body pixels are approved and not
scored.

Viewed: all ten closeups (spear and twin daggers attack_1, attack_2, attack_3, heavy parts 1 and
2), both 2x Act 1 composites, both icons, and both n4 reports.

Pixel positions are cell coordinates (0 to 127 by 0 to 79, anchor 64,79) read off the closeups,
accurate to about 2 px. Frames are 0-based. Held frames: frame 1 of each attack, frame 2 of the
heavy.

| Weapon | n4 (A) | n5 (A) | Ship (8.0, no criterion below 6) |
|:-|:-|:-|:-|
| Spear | 8.1 | 8.2 | Yes |
| Twin Daggers | 7.8 | 7.9 | No, close |

---

## 1. Spear: 8.2

The main n4 fault from both critics is fixed. In every held frame the shaft is now a clean wood
ramp with an unbroken Ink edge, and the motion sits on detached 1 px Candle and Straw speed lines
above and below it: attack_1 f1 (upper line about x 87 to 108, y 44; lower about x 96 to 108,
y 51, shaft at y 47), attack_3 f1 (two lines rising with the thrust, about x 94 to 112), and heavy
f2, which stacks two lines above and two below (about x 87 to 115, y 41 to 52) so the lunge is
visibly the biggest thrust of the set. In the 2x composite the spear reads at once: reach, level
versus low versus rising lines, and the speed lines read as speed, not as a lit pole. This is now
the same construction language as the Rapier with more reach, so it sits a touch above the Rapier
rather than on it. What holds it at 8.2 rather than higher: the heavy recovery still digs the tip
into the floor (an n4 note not taken), the lunge tip in heavy f2 and f3 is jammed against the
right cell edge so the leaf point reads as cut, and attack_2 f1's speed lines are broken dashes.

| # | Criterion | Score | Note |
|:-|:-|:-|:-|
| 1 | Palette discipline | 8.5 | Wood ramp with Straw rim, Pewter head, Candle and Straw speed lines only |
| 2 | Silhouette and readability | 8.5 | Reach obvious at 1x; level, low, rising and lunge lines distinct; matches icon |
| 3 | Scale, grid and technical fit | 8 | Clean check; heavy f2 and f3 tips about 1 px from the right edge; heavy f5 tip on the feet row |
| 4 | Outline and line quality | 8 | Shaft Ink restored; attack_2 f1 speed lines stepped and broken |
| 5 | Pixel cleanliness | 8 | Solid line clusters; lone Bone end pixels on attack_2 f1 lines |
| 6 | Light, form and material | 8.5 | Wood and steel now clearly separate; no banding on the shaft |
| 7 | Value hierarchy in context | 8.5 | Speed lines lead the eye to the tip over Act 1 brick |
| 8 | Style and set consistency | 8.5 | Line-based thrust language consistent with the Rapier |
| 9 | Animation | 8 | Real draw-back and thrusts; heavy f1 overhead to f2 level is a re-grip; recoveries snap upright |
| 10 | Originality and world fit | 7.5 | A plain boar spear; fits, no story detail |

### Fixes

1. **heavy frame 5 (recovery, carried from n4):** the spearhead still rests on the feet row
   (about x 96 to 100, y 77 to 79) and reads as digging into the floor. Shorten the downward angle
   so the head's lowest pixel is at y 76 or above; attack_2 f0 already shows the right height.
2. **heavy frames 2 (held) and 3:** the tip runs to about x 125 to 126, within 1 to 2 px of the
   right cell edge, so the leaf point looks cropped by the frame. Pull the whole spear back 3 to
   4 px (or shorten the shaft behind the fist) so the closed Ink point ends at about x 122, the
   same as attack_1 f1, and keep the speed lines ending 2 px behind the head.
3. **attack_2 frame 1 (held):** the speed lines along the downward thrust (about x 91 to 108,
   y 48 to 58) are stepped dashes with single Bone pixels at their ends. Redraw each as one
   continuous 1 px line parallel to the shaft on a regular 2 px stair (runs of 2 per step down),
   Candle at the head end fading to Straw at the tail, and drop the lone Bone end pixels.
4. **heavy frame 1:** the spear points up and back (tip about (79, 16), butt about (36, 42)) and
   f2 then drives level at y 47. Tilt f1 nearer level, head forward over the shoulder at about
   (84, 30) and butt trailing behind the head, so f1 to f2 reads as one forward drive. Minor, as
   the body pose is fixed.
5. **heavy frames 6 and 7:** the spear is almost identical in both (head about x 96 to 104,
   y 47 to 52). Lower f7's head 2 to 3 px so the recovery settles rather than freezes. Minor.

Top 3: fixes 1, 2 and 3.

---

## 2. Twin Daggers: 7.9

Real progress again, and close. The n4 asks were mostly taken: the off-hand reverse-grip blade is
now cut to about 9 to 10 px past the fist (attack_1 f0 about x 54 to 63, y 49 to 52), matching the
near-hand blade, so the pair reads as twins; the finisher blade in attack_3 f1 is back to dagger
length (about x 90 to 99) with the smear carrying the reach; and heavy f2 now has the off-hand
stroke running into the near-hand crescent rather than meeting it at the floor. The light cuts are
right for five quick cuts: a small low crescent on attack_1 f1 (about x 81 to 90, y 45 to 68), an
upward hook on attack_2 f1 (about x 90 to 98, y 31 to 53), and a clearly larger high finisher on
attack_3 f1. It stays just under the passed weapons for three reasons. The heavy's crossing sits in
the crescent's lower third and the off-hand stroke barely passes through, so at 1x it reads as an
arrowhead or a K rather than the icon's X. The off-hand stroke is laid over the torso and scarf,
where Candle on skin and Straw loses contrast. And smear ends are still flat Pewter stubs, the
polish gap every passed weapon has closed. In the 2x composite the blades themselves are small;
the attack reads from the smears, which is acceptable for daggers but leaves no margin.

| # | Criterion | Score | Note |
|:-|:-|:-|:-|
| 1 | Palette discipline | 8 | Pewter blades, Candle and Bone smears; no off-palette |
| 2 | Silhouette and readability | 8 | Twin blades read; heavy f2 reads as a crossing, though low and cramped |
| 3 | Scale, grid and technical fit | 8 | Clean; heavy f2 crescent tail reaches about y 78 |
| 4 | Outline and line quality | 7.5 | Flat smear ends; off-hand stroke has no Ink edge over the body |
| 5 | Pixel cleanliness | 7.5 | Rectangular Pewter stubs at smear starts and ends |
| 6 | Light, form and material | 8 | Steel reads as steel at small size; blades now matched |
| 7 | Value hierarchy in context | 7.5 | Off-hand stroke over skin and Straw scarf loses 3:1; blades small in composite |
| 8 | Style and set consistency | 8 | Matched pair now agrees with the icon; finisher blade length fixed |
| 9 | Animation | 8.5 | Snappy alternating cuts, clearly bigger finisher, two-blade heavy |
| 10 | Originality and world fit | 7.5 | A cutpurse's pair; fits, no story detail yet |

### Fixes

1. **heavy frame 2 (held): move the crossing to the middle.** The off-hand stroke runs from about
   (60, 56) to (82, 72) and enters the near-hand crescent (top about (88, 53), tail about
   (79, 78)) in its lower third, passing only 1 to 2 px beyond. Redraw the off-hand stroke from
   about (66, 54) to (95, 71) so it crosses the crescent near its midpoint, about (86, 63), and runs
   4 to 6 px past it; lift the crescent's tail so it ends at y 75 or above. This gives the icon's X
   and frees the feet row.
2. **heavy frame 2: separate the off-hand stroke from the body.** Wherever it still lies over the
   torso, skin and scarf after fix 1 (now about x 60 to 76, y 56 to 66), give it a 1 px Ink
   underside, or start it in front of the chest at about x 68 so it leaves the body sooner; it must
   hold 3:1 against skin and Straw (section 4.5).
3. **Taper the smear ends to 1 px points, as on the Rapier and Cleaver:** attack_2 f1 bottom end, a
   flat Pewter block at about x 91 to 94, y 50 to 53; heavy f2 crescent start, a Pewter stub at
   about x 87 to 90, y 53 to 57; attack_1 f1 lower end at about x 86 to 89, y 65 to 68; attack_3
   f1 front end at about x 100 to 106, y 44 to 47. Step each down 3, 2, 1 over its last 4 to 6 px.
4. **attack_3 frame 1:** the smear's rear end starts against the hair outline at about (81, 33).
   Start it 1 px clear of the head's Ink (x 83 or right of it). Carried from n4.
5. **Near-hand blade, held frames:** give it a 1 px Candle edge on the cutting side over a 2 px
   Pewter body (attack_1 f1 about x 76 to 83, y 59 to 65; attack_2 f1 about x 79 to 89, y 33 to
   41) so it survives at 1x in the composite rather than vanishing into the smear.
6. Minor: add the 2 x 2 Straw guard pip at each fist that the icon shows.

Top 3: fixes 1, 2 and 3.

---

## Shared notes

- Spear ships from this critic at 8.2. Fixes 1 and 2 are small and worth doing before lock.
- Twin Daggers needs only the centred X on the held heavy frame and tapered smear ends; with fixes
  1 to 3 it should clear 8.0 comfortably.
- No text, watermarks or IP resemblance in either set.
