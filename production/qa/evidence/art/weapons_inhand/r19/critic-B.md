# Critic B: Newcomer Chain Flail in-hand attack strips (r19)

Scope: weapon, smears, path-trace ring and how they sit with the reused Shortsword body. Icon out of scope. Frames are 0-based; pixel coordinates are cell-local (128x80, anchor (64,79)).

Evidence used: art bible 4.3, 4.6, 5.4, 5.5 and Appendix A; r19/check.md; 6x close-ups for attack_1, attack_3, heavy part 1 and part 2; r19/chain_flail_act1_2x.png; calibration close-ups cleaver_attack_1_6x.png and rapier_heavy_6x_part1.png. I also ran a pixel diff of each flail strip against its Shortsword strip to isolate the weapon pixels.

## Automated check

All four strips pass: frame counts and frame_ms match 5.5 exactly (4/4/5/8; 50-80-80-80, 80-100-90-90-80, 90-90-80-60-60-120-110-110), alpha is binary {0,255}, there are 0 off-palette pixels (16 or 17 colours), and no opaque pixels touch the left, right or top cell edges.

## Scores

| # | Criterion | Score | Note |
|:-|:-|:-|:-|
| 1 | Palette discipline | 8 | Steel head uses one ramp in order (6a5e6e, 988c94, cbbfb8), the haft uses wood, and the player effects use only Straw/Candle with no red. Heavy frame 2 flashes Candle as 5.5 requires. |
| 2 | Silhouette and readability | 7 | The spiked head reads as a star at 1x. The 1px chain mostly disappears at 1x and 2x, though, so in the act 1 composite the head often floats loose from the hand (attack_1 frame 2, attack_3 frames 2 to 4). |
| 3 | Scale, grid and technical fit | 8 | Canvas, frame counts, binary alpha and edge clearance are all correct, and the body and anchor are unchanged from the approved Shortsword strips. The only nit is the lower spike sitting on the feet row (see 4). |
| 4 | Outline and line quality | 7 | The head outline is clean and the chain has a consistent Ink-1-Ink profile. But the lower spike runs into y=79 with no Ink end cap (attack_1 frame 2, heavy frames 0 and 4 to 7), and the chain's diagonal runs have uneven stair steps (heavy frames 0, 1 and 3). |
| 5 | Pixel cleanliness | 7 | There is a transparent pinhole where the ring meets the Candle head in heavy frame 2, at about (75,32). The attack_3 frame 1 smear breaks into thin 1px Straw/Candle fragments. The rest is clean. |
| 6 | Light, form and material | 8 | The head is top-lit (light row on top, dark underside) with no pillow shading, and the Straw tip on the upper spike gives the 4.6 top-of-weapon rim. The haft carries only 2 wood tones, which is thin but acceptable at this size. |
| 7 | Value hierarchy in context | 8 | The pale steel head and the Candle ring stand out clearly against the Act 1 brick, and the eye goes to the head. It is the chain that drops out (criterion 2). |
| 8 | Style and set consistency | 8 | Grip placement, weapon scale against the body and smear style match the cleaver and rapier sets. The attack_1 frame 1 crescent is drawn to the cleaver's standard. |
| 9 | Animation | 7 | The attack_1 frame 1 smear and the heavy frame 2 ring are strong, and frames 5 to 7 settle the slack chain convincingly. Against that, the attack_3 frame 1 "smear" is a weak broken streak under a rigid, straight chain, which reads as a thrust a flail cannot make. The heavy frame 3 to frame 4 slam also has no intermediate arc, so at 60 ms each the head teleports from overhead to the floor. |
| 10 | Originality and world fit | 7 | It fits the tavern-brawler newcomer and the Straw spike tip ties it to the hero's rim colour, but the spiked ball itself is a stock flail with nothing that hints at story. |

**Overall mean: 7.5 / 10.** This **does not meet the 8.0 bar**. No criterion is below 6, and the automated palette check passes.

## How it compares with the approved siblings

The cleaver attack_1 frame 1 has a full crescent hugging the blade and a heavy head that is unmistakable at 1x. The rapier heavy relies on a thin blade but keeps a Candle edge, so it still reads at 1x. The flail matches them on its held smear frames (attack_1 frame 1, heavy frame 2). It falls short on the attack_3 active frame, on how well the chain reads at 1x, and on the small technical nits above.

## Fixes (0-based frames)

1. **attack_3 frame 1 (held active frame, highest priority):** Replace the broken 1px streak with a single coherent smear of at least 2px, drawn the same way as the attack_1 frame 1 crescent. Either:
   - draw a short forward arc, ending at the head, that the head travels along; or
   - let the chain bow slightly, with the smear tracing the head's path.

   A rigid ruler-straight chain on a lunge is the weakest drawing in the set.
2. **heavy frame 2:** Fill the transparent pinhole at about (75,32) where the ring joins the Candle head. Check that the ring's Ink and Candle pixels close cleanly around the head.
3. **Chain readability at 1x, all strips:** Make the chain read as links rather than a hairline. One option is to alternate the 988c94 and cbbfb8 link pixels in pairs, as 2px clusters. Another is to thicken the chain to 2px where it is longest: attack_1 frames 0 and 2, attack_3 frames 2 to 4, heavy frames 0, 1 and 3. Re-check in the 1x and 2x act 1 composite that the head never looks detached.
4. **Lower spike on the floor row:** Close the lower spike with an Ink cap one row higher in attack_1 frame 2, where the head is mid-swing, not resting. In heavy frames 4 to 7 the head rests on the ground, so a buried spike is acceptable. Even so, make it a deliberate flat contact (Ink base) rather than an uncapped 1-ramp pixel column.
5. **heavy frame 3 to frame 4:** The brief deliberately uses no smear here, so do not add one. Instead, give frame 4 a short 2px Straw trail, or a 1 to 2px downward speed line above the head. Either keeps the head travel readable at 60 ms without counting as a second smear (5.4 allows one smear per swing, and frame 2's ring is the heavy's device).
6. **Chain diagonals (heavy frames 0, 1 and 3; attack_1 frame 0):** Even out the stair steps (consistent 1:1 or 2:1 runs) so the chain curves read as one smooth catenary rather than jagged segments.
7. **Optional for criterion 10:** Add a small story detail, for example a tavern-made look such as a bound wooden haft with a Straw cord wrap, instead of the stock spiked ball.

Fixes 1 to 3 alone should lift criteria 2, 5 and 9 to 8, which would bring the mean over the bar.
