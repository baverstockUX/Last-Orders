# Critic B, round n7: Newcomer Twin Daggers in-hand attack strips

Scope: attack_1, attack_2, attack_3, heavy (128 x 80 cells, anchor (64, 79)). Body pixels are
approved Shortsword poses and are not scored. Shared frame counts and frame_ms in check.md are not
a timing fault, because playback is stretched to the weapon's data timings. Coordinates are
cell-local (x, y), frames 0-based, read pixel by pixel from the raw strips
`assets/art/sprites/newcomer/char_newcomer_twin-daggers-{attack1,attack2,attack3,heavy}_strip0N.png`.

Calibration: rapier attack_1 and cleaver heavy part 1 (passed at about 8.0 to 8.3) were viewed
side by side with these closeups and used as the scale.

## Overall: 7.8 / 10 (does not ship; bar is 8.0)

Steady progress on the quick cuts, none on the heavy's core problem.

Landed since n6:
- attack_2 f1: the crescent tail now tapers 2, 2, 2, 2, 1 px in Straw over y 54 to 58, ending at
  (88, 58) (n6 fix 4 done).
- attack_1 f1: the smear now starts as a 2 px Straw stroke at (79, 50) to (82, 52) (n6 fix 6 done).
- attack_3 f1: the smear's rear end now sits 1 px clear of the hair Ink: (77, 41) is Ink,
  (78, 41) is empty, Straw starts at (79, 41) (first half of n6 fix 3 done).
- heavy f2: nothing below y 75 any more (n6 fix 2 done in letter, see below).

Not landed:
- heavy f2 is still a lambda, not an X. The straight Bone stroke still runs (79, 55) to
  (91, 68). The crescent still only exists *below* it: its top is at (84, 65) to (85, 65), touching
  the straight stroke diagonally at (86, 64), and nothing continues above or to the right of that
  junction. A Straw line now runs parallel 4 px above the straight stroke (x 83 to 86, y 54 to 60,
  joining it at (85, 60)); at 1x it reads as a doubled edge, not as a second blade.
- heavy f2: the crescent tail was cut rather than tapered. It now ends in a flat 6 px Bone row at
  x 77 to 82, y 75, with a 7 px row at x 78 to 84, y 72 to 73 above it. It is a blunt block, worse
  than the n6 point for cleanliness.
- heavy f2: Straw at (78, 55) still sits directly against the Bone at (79, 55) (n6 fix 5).
- attack_3 f1: the leading end is unchanged: rows y 48 to 50 are flat Bone runs (x 92 to 99,
  92 to 99, 92 to 100) then a 3 px stub at x 98 to 100, y 51. The underside at y 50 also lies
  directly on the arm's Ink row at y 51, x 92 to 94.

Palette check passed (16 or 17 colours, 0 off-palette, binary alpha, no edge pixels). In the act 1
composite the quick cuts read cleanly against the brick and the Bone smears hold well above it.

| # | Criterion | Score | Notes |
|:-|:-|:-|:-|
| 1 | Palette discipline | 8 | Bone core, Straw leading edge (player-owned, no red, per 4.3); steel in Pewter and light steel with Bone tips; nothing off-palette |
| 2 | Silhouette and readability | 7.5 | Quick cuts read at 1x and alternate clearly; heavy f2 still reads as one diagonal with a fat drop below it, not two blades crossing |
| 3 | Scale, grid and technical fit | 8 | Canvas, anchor, alpha correct; heavy tail now clears the feet row |
| 4 | Outline and line quality | 8 | attack_3 head contact fixed; remaining: heavy f2 Straw on Bone at (78, 55), single Ink bump at (86, 50) on attack_3 f1 arm line |
| 5 | Pixel cleanliness | 7.5 | attack_1 and attack_2 ends now taper; heavy f2 tail is a flat 6 px block, attack_3 f1 front end still square |
| 6 | Light, form and material | 8 | Steel holds 3 tones plus Bone glint in held frames; top key consistent |
| 7 | Value hierarchy in context | 7.5 | Smears pop at 3:1 or better in act 1; the heavy's two strokes plus the parallel Straw line merge into one Bone mass at 1x |
| 8 | Style and set consistency | 8 | Blade length matches the icon; smear style matches Rapier and Cleaver |
| 9 | Animation | 8 | Alternating cuts clearly opposite, finisher clearly biggest, heavy has a two-hand finish in f3 to f7 |
| 10 | Originality and world fit | 7.5 | A cutpurse's pair suits the Newcomer; no story detail; no IP resemblance, no text |

Mean 7.8. No criterion below 6.

## Fixes

1. **heavy, frame 2 (held): make the crossing an X.** The crescent must pass through the straight
   stroke, not hang from it. Continue the crescent's upper end from (84, 65) up and right through
   the straight stroke to about (90, 59): 2 px wide at (86, 63) to (87, 63), 2 px at (88, 61) to
   (89, 61), 1 px at (90, 60), 1 px point at (90, 59). Where it crosses (about (86, 64) to
   (87, 63)) let the crescent's Bone sit over the straight stroke and put 1 px Ink on each side of
   the straight stroke at (85, 63) and (88, 65), so one blade clearly passes in front. Delete the
   parallel Straw line at x 83 to 86, y 54 to 60 (it doubles the edge rather than adding a blade),
   or, if it is meant to be the far-hand blade, make it the second arm of the X instead. This is
   still the change most likely to clear 8.0; it was fix 1 in n5 and n6.
2. **heavy, frame 2: taper the crescent tail instead of cropping it.** Rows y 72 to 75 are 7, 7,
   7 and 6 px wide with a flat bottom at y 75. Narrow them to 5 px at y 72 (x 80 to 84), 4 px at
   y 73 (x 79 to 82), 2 px at y 74 (x 78 to 79), and end in a single Straw pixel at (77, 75).
3. **attack_3, frame 1: taper the leading end.** Rows y 48 to 50 run flat at x 92 to 100, then a
   3 px stub at x 98 to 100, y 51. Step the underside up: y 50 keep x 95 to 100 only, y 51 keep
   x 99 to 100 only, single point at (100, 52) or end at (100, 51). Clear x 92 to 94 on y 50 so
   the smear stops resting on the arm's Ink row at y 51. Asked in n6.
4. **heavy, frame 2: separate the straight stroke's top from the scarf.** Replace the Straw at
   (78, 55) with Ink and add Ink at (79, 56) if the blade is shortened to start at (80, 56), so the
   Bone holds 3:1 against the Straw scarf (4.5). Asked in n6.
5. **attack_3, frame 1: remove the Ink bump at (86, 50).** It is a single Ink pixel standing on
   the arm outline at y 51; delete it (transparent).
6. Minor, carried: the 2 x 2 Straw guard pip at each fist shown on the icon is still absent from
   every held frame.

Top 3: fixes 1, 2 and 3.
