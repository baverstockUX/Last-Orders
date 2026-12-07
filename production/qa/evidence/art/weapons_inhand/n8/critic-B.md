# Critic B, round n8: Newcomer Twin Daggers in-hand attack strips

Scope: attack_1, attack_2, attack_3, heavy (128 x 80 cells, anchor (64, 79)). Body pixels are
approved base poses and are not scored; only weapons, smears and their contact with the body are.
Frame counts and frame_ms are not a fault (playback is stretched to data timings; hit frames are
held). Coordinates are cell-local (x, y), frames 0-based, read pixel by pixel from
`assets/art/sprites/newcomer/char_newcomer_twin-daggers-{attack3_strip05,heavy_strip08}.png`.
Colour names: Bone #f4ede1, Straw #f2cf8c, Ink #0e0a12, sleeve browns #5c3324 / #3a1f1a.

Calibration: cleaver heavy part 1 and the n8 hit-frames, act 1 and held composites viewed side by
side. Passed weapons sit at about 8.0 to 8.3; this round is scored on that scale.

## Overall: 8.0 / 10 (ships, at the bar)

The heavy's core problem, open since n5, is fixed. Heavy frame 2 now reads as an X at 1x in the
held Act 1 composite, and the attack_3 front end tapers. What remains is small: contact and
single-pixel cleanliness, the same class of nit the passed weapons carried when they shipped.

## Fixed since n7 (verified in pixels)

- heavy f2 is an X. Stroke A runs down-left from a Straw tip at (92, 55) through a 4 to 5 px Bone
  body to a 1 px Bone point at (79, 72). Stroke B runs down-right from a Straw tip at (81, 56) to
  a 1 px Bone point at (91, 67). They cross at about x 84 to 88, y 60 to 63. Below the crossing
  Ink at (88, 63), (87, 64) to (88, 64), (87, 65) separates B from A, so A reads in front (n7 fix 1).
- heavy f2: the cropped 6 to 7 px block at y 72 to 75 is gone; stroke A tapers 4, 4, 3, 2, 1 px
  over y 68 to 72 (n7 fix 2).
- heavy f2: the parallel Straw doubling line at x 83 to 86, y 54 to 60 and the Straw against the
  scarf at (78, 55) are gone (n7 fixes 1 and 4).
- attack_3 f1: the front end tapers 8, 7, 4, 1 px over y 48 to 51 (x 92 to 99, 93 to 99,
  97 to 100, then a point at (100, 51)) and the underside at y 50 starts at x 97, clear of the arm
  Ink row, which ends at x 94 on y 51 (n7 fix 3).
- attack_3 f1: the rear end starts at (81, 40), 4 px clear of the hair Ink at (76, 40).
- attack_3 f1: the Ink bump at (86, 50) is gone (n7 fix 5).

Palette check passed: 16 or 17 colours per strip, 0 off-palette, alpha {0, 255}, no edge pixels.

## Not fixed or new

- heavy f2: stroke B's Straw tip at (81, 56) sits 1 px from the head outline at (79, 56); at 1x
  the X's upper-left arm reads as touching the face.
- heavy f2: stroke A's lower tail rests on the sleeve with no Ink between: Bone (81, 68) against
  #5c3324 at (80, 68), Bone (80, 69) against #5c3324 at (79, 69), Bone (80, 70) against #3a1f1a
  at (79, 70).
- heavy f2: the crossing itself (x 84 to 88, y 60 to 62) is a solid Bone knot with no Ink cue
  above the crossing, so the in-front blade is only legible below it.
- attack_3 f1: three isolated Straw pixels on the smear's inner edge at (89, 43), (90, 44) and
  (91, 46), with Bone at (91, 45) between them. They read as dotted noise, against 5.4's "minimum
  cluster 2 px, no single-pixel noise".
- heavy f2 is now the smallest of the four hit-frame smears (about 14 x 18 px against about
  20 x 13 for attack_3 f1). For daggers a compact, crisp X is a defensible finisher, and the
  two-handed pose sells the weight, so I do not count it as a fault, but it is the main reason
  animation does not score higher.
- Carried, minor: the 2 x 2 Straw guard pip shown on the icon is still absent from the held
  frames (not re-checked against the icon this round).

| # | Criterion | Score | Notes |
|:-|:-|:-|:-|
| 1 | Palette discipline | 8 | Bone core, Straw leading tips, steel in Pewter and light steel; nothing off-palette |
| 2 | Silhouette and readability | 8.5 | The heavy finally reads as two blades crossing at 1x; quick cuts alternate clearly |
| 3 | Scale, grid and technical fit | 8 | Canvas, anchor, binary alpha, no edge pixels; heavy tail well clear of the feet row |
| 4 | Outline and line quality | 7.5 | Face tangency at (81, 56); tail on sleeve without Ink at (79 to 81, 68 to 70); no Ink cue above the X crossing |
| 5 | Pixel cleanliness | 7.5 | All ends now taper; dotted Straw at (89, 43), (90, 44), (91, 46) on attack_3 f1 |
| 6 | Light, form and material | 8 | Steel holds 3 tones plus Bone glint in held frames; top key consistent |
| 7 | Value hierarchy in context | 8 | All four hit frames pop over the Act 1 brick; the X no longer merges into one mass |
| 8 | Style and set consistency | 8 | Smear language matches Rapier, Cleaver and Spear; blade length matches the icon |
| 9 | Animation | 8 | Alternating cuts clearly opposite; the X finisher is a distinct beat, though compact |
| 10 | Originality and world fit | 8.5 | The crossed-blade finisher gives the daggers a signature no other passed weapon has |

Mean 8.0. No criterion below 7.5. Verdict: ships (>= 8.0), with no headroom. The fixes below
are recommended polish, not blockers; if any n9 change touches these strips, do them together.

## Top 3 fixes

1. **heavy, frame 2: clear the face.** Delete the Straw at (81, 56) so stroke B starts at
   (82, 57), leaving a 2 px gap to the head outline at (79, 56); optionally Ink at (81, 57) to
   close the tip.
2. **heavy, frame 2: put Ink between the tail and the sleeve.** Leave the body pixels alone and
   take the Ink from the blade side: set Bone at (81, 68), (80, 69) and (80, 70) to Ink, so the
   tail runs x 82 to 84 at y 68, x 81 to 83 at y 69, x 81 to 82 at y 70, then (79, 71) to (80, 71)
   and (79, 72) as now. This separates the blade from the sleeve browns.
3. **attack_3, frame 1: resolve the dotted Straw.** Either remove (89, 43), (90, 44) and (91, 46)
   (set to transparent, leaving a pure Bone inner edge) or join them into a continuous 1 px Straw
   edge by adding Straw at (91, 45) and (92, 47). Removing is simpler and matches the Rapier.

Optional: add Ink at (86, 59) and (89, 61) so the crossing's upper half shows which blade is in
front, matching the layering already present below it.
