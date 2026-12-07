# Critic B: Newcomer Chain Flail in-hand attack strips (r23)

Assets: `assets/art/sprites/newcomer/char_newcomer_chain-flail-attack1_strip04.png`, `-attack2_strip04.png`,
`-attack3_strip05.png`, `-heavy_strip08.png` (128 x 80 cells, anchor (64,79)).
Evidence reviewed: closeup 6x sheets for all four strips, `chain_flail_act1_2x.png`, `check.md`, raw strip pixels
(PIL), calibrated against `closeup/rapier_attack_1_6x.png` and `closeup/cleaver_heavy_6x_part1.png` (passed at 8.0 to 8.3).

## Overall score: 7.7 / 10 (does not ship; bar is 8.0)

No criterion is below 6 and the automated check passes (frame counts and timings exact, alpha 0/255, 16 to 17
colours, 0 off-palette, no edge contact). The score is held down by one spec problem, the heavy has no smear in its
active window, plus a reused crescent on attack_3 and some single-pixel noise in the chain and grip. Frame indices
below are 0-based; pixel positions are cell-local (x 0 to 127, y 0 to 79).

| # | Criterion | Score | Notes |
|:-|:-|:-|:-|
| 1 | Palette discipline | 8 | Steel ramp on head and chain, wood ramp on the haft, smears in Candle and Straw (player-owned, no red, per 4.3). Candle spike tip on top of the head acts as the highlight. Nothing wasted, nothing semantic beyond that. |
| 2 | Silhouette and readability | 8 | The spiked ball is unmistakable at 1x in the Act 1 composite and clearly different from the sword. It weakens where the chain is drawn dead straight (attack_3 frames 1 and 2), where it reads as a rigid mace. |
| 3 | Scale, grid and technical fit | 8 | Canvas, anchor, naming and binary alpha correct; body poses match the Shortsword pixel for pixel outside the weapon; nothing touches the cell edges. |
| 4 | Outline and line quality | 7 | Head has a clean Ink outline and consistent spike steps. The 1 px chain has no Ink edge in places and the S-curves (attack_2 frame 2, x 66 to 74, y 21 to 44) step unevenly (1, 1, 2, 1, 3). |
| 5 | Pixel cleanliness | 7 | Chain links are drawn as one-pixel alternations of 988c94, 6a5e6e and cbbfb8, which reads as noise at 1x. Grip clusters of three different colours in 2 px, e.g. attack_2 frame 2 (80,44), (81,44), (81,45). Detached spark ticks in heavy frame 4. |
| 6 | Light, form and material | 8 | Top key respected: lit crown and Candle tip, darker underside on the ball. Steel and wood haft read as different materials. |
| 7 | Value hierarchy in context | 8 | In the Act 1 composite the head and smears pop well above the brick; the body stays secondary. |
| 8 | Style and set consistency | 8 | Same pose base, outline weight and smear language as the rapier and cleaver strips that passed. |
| 9 | Animation | 6.5 | Counts and timings exact and the recovery frames have good follow-through (head hangs and swings back in an S on attack_1 frame 3 and attack_2 frame 3). But: heavy active frames 3 and 4 carry no smear (2 to 4 bright pixels only), so the held "smear frame" shows nothing in the active window; the only heavy smear-like shape is the overhead whirl ring on startup frame 2. Attack_3 frame 1 smear (97 px, bbox x 66 to 107, y 48 to 75) is no bigger than attack_2 frame 1 (100 px) and shares 62% of its shape, against 5.5's "biggest arc of the combo". Chain shows no lag in anticipation. |
| 10 | Originality and world fit | 8 | A plain tavern-forged flail with a wooden haft suits the Newcomer and Act 1; no IP resemblance. |

Mean: (8 + 8 + 8 + 7 + 7 + 8 + 8 + 8 + 6.5 + 8) / 10 = 7.65, rounded to 7.7.

## Fixes (in priority order)

1. **Heavy: put the smear in the active window.** Frame 4 (the frame the game holds through the active window, as
   the Shortsword heavy does) needs a Candle/Straw crescent on the front side, running from the frame 3 head
   position (about (88,26)) down to the impact head at about (93,71), drawn behind the ball. Then reduce the
   frame 2 whirl ring (x 39 to 85, y 25 to 35) to the Candle flash that 5.5 asks for on that frame (Candle on the
   head and a short ring stub of no more than about 12 px), so the heavy still has exactly one smear (5.4).
2. **Attack_3 frame 1: make it the biggest arc and its own shape.** Start the crescent low and behind, where the
   frame 0 head sits (about (30,66)), sweep it under the front foot and up to the head at about (103,52), so its
   length is roughly 1.3x the attack_2 frame 1 smear and its shape no longer overlaps that one. A lunge swing
   with the same crescent as attack_2 reads as a repeat.
3. **Give the chain weight.** Attack_3 frames 1 and 2 (chain about x 72 to 98, y 52 to 57) and heavy frames 0 and 1
   (straight diagonals from the hand to the head at about (32,71) and (28,48)) are ruler-straight. Add 1 to 2 px of
   sag or trailing lag so the head visibly lags the hand in anticipation and recoil; keep straight only at full
   extension on the smear frame.
4. **Clean the chain and grip pixels.** Redraw the links as 2 px runs (two 988c94, two 6a5e6e) rather than per-pixel
   alternation, and merge the mixed-colour grip singletons into 2 px clusters: attack_2 frame 2 (80,44), (81,44),
   (81,45); attack_3 frame 0 (59,63), (60,61), (60,62); heavy frame 3 (79,37), (80,37), (81,34), (81,35);
   attack_1 frame 3 (80,61), (86,66).
5. **Heavy frame 4 impact ticks.** The two detached diagonal spark ticks at (83 to 85, 76 to 78) and (101 to 103,
   76 to 78) are spiky, which 4.3 reserves for hostile effects, and they float free of the body. Remove them and
   leave the impact to the runtime VFX, or redraw as 2 px round Candle puffs touching the ball.
6. **Chain outline and curve steps (minor).** On attack_2 frame 2 and attack_1 frame 3 even out the S-curve steps
   to 1, 2, 3 runs and add Ink on the outer edge of the chain where it crosses the dark background, so the line
   survives at 1x.

Fixes 1 and 2 alone should lift criterion 9 to 8 and the overall to about 8.0; fixes 3 and 4 give the margin.
