# Critic B, round n6: Newcomer Twin Daggers in-hand attack strips

Scope: attack_1, attack_2, attack_3, heavy (128 x 80 cells, anchor (64, 79)). Body pixels are
approved Shortsword poses and are not scored. Shared frame counts and frame_ms in check.md are not
a timing fault, because playback is stretched to the weapon's data timings. The .import files are
not counted. Coordinates are cell-local (x, y), frames 0-based, read from the raw strips in
`assets/art/sprites/newcomer/char_newcomer_twin-daggers-*.png`.

Calibration: rapier attack_1, cleaver heavy part 1, spear heavy and warhammer heavy (passed at
about 8.0 to 8.3) were used as the scale.

## Overall: 7.8 / 10 (does not ship; bar is 8.0)

Up from 7.7 in n5. The attack_1 blade now has an Ink gap between the steel and the smear
(n5 fix 5 landed: Ink at x 77 to 81, y 64 to 67) and reads as a dagger with three tones. The held
heavy frame has been redrawn, but it still does not show a crossing: a straight Bone stroke runs
from (79, 55) to (91, 68), and the near-hand crescent starts *on* that stroke at about (84, 63) and
hangs down to (77, 78). The two strokes meet as a lambda or K, not an X, and nothing passes through
the other. The attack_3 smear still touches the head outline, and the finisher's leading end is
still a flat block. Palette check passed (16 or 17 colours, 0 off-palette, binary alpha, no edge
pixels).

| # | Criterion | Score | Notes |
|:-|:-|:-|:-|
| 1 | Palette discipline | 8 | Bone core, Straw leading edge on smears (player-owned, no red, per 4.3); steel in Pewter and light steel; nothing off-palette |
| 2 | Silhouette and readability | 7.5 | Quick cuts read at 1x; heavy f2 reads as one diagonal plus a hanging crescent, not two blades crossing |
| 3 | Scale, grid and technical fit | 8 | Canvas, anchor, alpha all correct; heavy f2 crescent tail reaches y 78, 1 px off the feet row |
| 4 | Outline and line quality | 7.5 | attack_3 f1 smear fused to the hair Ink; heavy f2 diagonal's top end sits against Straw without Ink |
| 5 | Pixel cleanliness | 7.5 | Square ends remain on attack_2 f1, attack_3 f1 and attack_1 f1 smears |
| 6 | Light, form and material | 8 | Steel holds 3 tones plus glint in held frames; top key consistent |
| 7 | Value hierarchy in context | 7.5 | Smears pop; blades are small and the heavy's crossing blurs into one Bone mass at 1x |
| 8 | Style and set consistency | 8 | Blade length now matches the icon; smear style matches Rapier and Cleaver |
| 9 | Animation | 8 | Alternating cuts clearly opposite; finisher clearly biggest; heavy has a two-hand finish |
| 10 | Originality and world fit | 7.5 | A cutpurse's pair, fits the Newcomer; no story detail; no IP resemblance, no text |

Mean 7.75, reported 7.8. No criterion below 6.

## Fixes

1. **heavy, frame 2 (held): turn the lambda into an X.** The straight stroke runs (79, 55) to
   (91, 68); the crescent begins on it at (84, 63) to (85, 65) and runs down to (77, 78). Carry the
   crescent's upper end through the straight stroke and out the other side: continue it up and
   right from (84, 63) to about (88, 59), tapering 2, 1, 1 px, so it crosses the straight stroke
   at about (85, 62) with 4 px clear on each side. Move the light-steel blade pixels now at
   x 84 to 86, y 57 to 60 to sit at the crescent's new top end, or remove them if they belong to
   the other hand. This is the single change most likely to clear 8.0.
2. **heavy, frame 2: lift the crescent's tail.** It ends at (77, 78) to (81, 76), touching y 78.
   Trim rows 76 to 78 and end the tail at about (79, 75) as a 1 px point, per n5 fix 1.
3. **attack_3, frame 1: clear the head and taper the leading end.** The smear's rear end
   (light steel at x 78 to 81, y 40 to 42) touches the hair Ink at (77, 41) and (78, 42). Delete
   the light-steel pixels at x 78 to 79 on y 41 and 42 so the smear starts at x 80, 1 px clear.
   The front end stops on a flat 9 px Bone row at x 91 to 99, y 50, then a 3 px row at x 98 to
   100, y 51. Step the underside up so the end tapers: y 50 at x 94 to 99, y 51 at x 99 to 100,
   ending in a 1 px point at about (100, 51).
4. **attack_2, frame 1: taper the crescent tail.** It ends in a light-steel block 3 px wide at
   x 88 to 90, y 54 to 56, and 2 px at y 57. Make it 2, 2, 1, 1 px over y 54 to 57, ending at
   (88, 57). Asked in n4 and n5.
5. **heavy, frame 2: separate the straight stroke's top from the body.** At (79, 55) the Bone
   sits directly against Straw at (78, 55) and skin at (75 to 76, 55). Put 1 px Ink at (78, 55)
   and (79, 56) so it holds 3:1 against the Straw scarf (4.5).
6. **attack_1, frame 1: taper the smear start.** The top end is a light-steel stub 2 to 4 px wide
   at x 79 to 82, y 50 to 53. Reduce it to 1, 2, 2, 3 px over those rows, starting at (79, 50).
7. Minor, carried: the 2 x 2 Straw guard pip at each fist that the icon shows is still absent.

Top 3: fixes 1, 2 and 3.

## Note

The far-hand stroke over the cape (x 61 to 68, y 58 to 61) is now outlined above and below and
reads; it is short (about 7 px) but acceptable once fix 1 makes the main crossing read.
