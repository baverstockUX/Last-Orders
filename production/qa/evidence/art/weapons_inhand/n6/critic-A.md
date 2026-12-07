# Critic A: in-hand weapon strips n6 (Twin Daggers)

Rubric: art bible Appendix A, with sections 4.3 to 5.5. Calibration viewed this round: rapier
attack_1 and cleaver heavy part 1 (passed at about 8.0 to 8.3); spear and warhammer heavy carried
from the n5 viewing. Automated check (check.md): all four Twin Daggers strips binary alpha, 16 or
17 colours, 0 off-palette, 0 opaque pixels on the left, right or top cell edge. Per the brief,
shared frame counts and frame_ms are not a timing fault (the runtime stretches each strip to the
weapon's own windows), so criterion 9 judges poses, smears and holds only. Body pixels are
approved and not scored.

Viewed: all five Twin Daggers closeups (attack_1, attack_2, attack_3, heavy parts 1 and 2), the
2x Act 1 composite, the 24 x 24 icon, and both n5 reports.

Pixel positions are cell coordinates (0 to 127 by 0 to 79, anchor 64,79) read off the closeups,
accurate to about 2 px. Frames are 0-based. Held frames: frame 1 of each attack, frame 2 of the
heavy.

| Weapon | n4 (A) | n5 (A) | n6 (A) | Ship (8.0, no criterion below 6) |
|:-|:-|:-|:-|:-|
| Twin Daggers | 7.8 | 7.9 | 7.9 | No, very close |

---

## Twin Daggers: 7.9

The headline n5 ask has landed. Heavy f2, the frame the game holds for the whole heavy, now shows
a true crossing: a straight Bone diagonal from about (81, 52) to (96, 67) starts in front of the
face, clear of the body, and runs through the near-hand crescent (top about (89, 54), bulge about
x 91, tail about (79, 78)) and some 5 to 6 px past it, ending in a point. At 1x this now reads as
the icon's X rather than a K or arrowhead, and silhouette goes up accordingly. Everything else is
as n5: alternating small crescents on attack_1 f1 and attack_2 f1, a clearly bigger high finisher
on attack_3 f1, matched near and far blades, and a good two-blade load on heavy f0 to f1.

It stays at 7.9 because none of the polish notes both critics gave in n5 were taken, and those
are exactly what separates it from the calibration set. Every smear in the four held frames still
ends in a flat or blocky Pewter stub, where the Rapier's lines and the Cleaver heavy's crescent
taper to single pixels. The attack_3 finisher smear still butts against the hair outline (third
round running). And heavy f2 now carries two separate off-hand marks: the new diagonal, and the
older Bone run still lying over the chest and arm (about x 60 to 74, y 56 to 60), with the face
and fist between them, so the far-hand stroke reads as broken rather than as one cut. I could not
identify heavy f2 among the poses in the Act 1 composite, so its value in context is unverified.
The light attacks read well over the Act 1 brick, though the blades themselves are small and the
attack is carried by the smears.

| # | Criterion | Score | Note |
|:-|:-|:-|:-|
| 1 | Palette discipline | 8 | Pewter blades, Straw guards, Candle and Bone smears; no off-palette |
| 2 | Silhouette and readability | 8.5 | Heavy f2 now reads as the icon's X; light cuts distinct; finisher clearly bigger |
| 3 | Scale, grid and technical fit | 8 | Clean check; heavy f2 crescent tail still reaches about y 78 (as the passed Cleaver does) |
| 4 | Outline and line quality | 7.5 | Flat smear ends on all four held frames; new diagonal is clean and even |
| 5 | Pixel cleanliness | 7.5 | Pewter stubs at smear ends; attack_3 f1 smear touching the hair Ink |
| 6 | Light, form and material | 8 | Steel reads as steel at small size; attack_1 f1 near blade still fuses into its smear |
| 7 | Value hierarchy in context | 7.5 | Diagonal now off the body, but the chest run remains over skin and scarf; heavy f2 not in the composite |
| 8 | Style and set consistency | 8 | Matched pair agrees with the icon; smear finish below the Rapier and Cleaver |
| 9 | Animation | 8.5 | Snappy alternating cuts, bigger finisher, two-blade load and a crossing heavy |
| 10 | Originality and world fit | 7.5 | A cutpurse's pair; fits the Newcomer, no story detail |

Mean 79 / 10 = 7.9. No criterion below 6.

### Fixes

1. **Taper every held-frame smear end to a 1 px point (n5 fix 3 from A, fixes 3 and 4 from B,
   not taken).** Step each end down 3, 2, 1 px over its last 4 to 6 px, Straw at the very tip, as
   on the Cleaver heavy f2 crescent:
   - attack_2 frame 1: lower end is a flat Pewter block at about x 91 to 94, y 49 to 54; taper it
     to a single pixel at about (92, 56).
   - attack_1 frame 1: upper end is a Pewter stub at about x 81 to 84, y 44 to 47, and the lower
     end is square at about x 86 to 89, y 64 to 67.
   - attack_3 frame 1: front end is a flat 4 to 5 px cut at about x 101 to 106, y 43 to 47; taper
     it down towards the blade tip at about (106, 47).
   - heavy frame 2: crescent top is a Pewter stub at about x 87 to 90, y 53 to 56.
2. **attack_3 frame 1: clear the head.** The smear's rear end starts against the hair outline at
   about (80, 33). Start it at x 83 or right of it, leaving 1 px of background between the smear
   and the head's Ink. Carried from n4 and n5 by both critics.
3. **heavy frame 2 (held): make the off-hand cut one stroke.** The Bone run over the chest and arm
   (about x 60 to 74, y 56 to 60) and the new diagonal ((81, 52) to (96, 67)) read as two marks.
   Either cut the chest run back to the 9 to 10 px reverse-grip blade with a continuous 1 px Ink
   underside (so it holds 3:1 against skin and the Straw scarf, section 4.5), or delete it and let
   the diagonal alone carry the cut. Optionally drop the whole diagonal 2 to 3 px so it crosses the
   crescent nearer its middle, at about (89, 62), rather than in its upper fifth.
4. **attack_1 frame 1: separate the near blade from its smear.** The blade (about x 76 to 82,
   y 61 to 65) runs straight into the smear's lower end. Put 1 px of Ink between blade tip and
   smear at about x 82 to 83 on y 63 to 66, and keep a Bone glint on the tip, so the dagger keeps
   its three steel tones (B's n5 fix 5).
5. **Evidence:** add heavy frame 2 to the Act 1 composite (or confirm which pose it is) so the
   held heavy can be judged for value against the brick next round.
6. Minor: add the 2 x 2 Straw guard pip at each fist that the icon shows, where it is missing in
   the held frames.

Top 3: fixes 1, 2 and 3. Fixes 1 and 2 are a short clean-up pass; with them done this set should
clear 8.0.

---

## Shared notes

- The crossing heavy is now right in principle and matches the icon; the remaining gap is finish,
  not design.
- No text, watermarks or IP resemblance.
