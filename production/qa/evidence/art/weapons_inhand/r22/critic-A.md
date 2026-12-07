# Critic A: Chain Flail in-hand attack strips (r22)

**Asset:** Newcomer Chain Flail attack_1, attack_2 (unused in play), attack_3, heavy. 128 x 80 cells, anchor (64,79).
**Judged from:** the 6x close-ups in `r22/closeup/` (each Shortsword frame beside the flail frame), `r22/chain_flail_act1_2x.png` for the in-context read, `r22/check.md`. Calibrated against `rapier_attack_1_6x.png` and `cleaver_heavy_6x_part1.png`.
**Bible sections used:** 4.3, 4.5, 4.6, 5.4, 5.5, Appendix A.

## Verdict

**Overall 7.7 / 10. Does not meet the 8.0 bar.** No criterion is below 6 and the automated palette check passes (0 off-palette, 16 to 17 colours, binary alpha, no opaque pixels on the left, right or top edge), so this is a clean-up return, not a redraw. The weapon itself (spiked head, haft, chain) is good and the chain's follow-through in recovery frames is the best secondary motion in the weapon set. What holds it back is the smear handling in the held active frames and one weapon-length inconsistency in the heavy, which are exactly the frames the player sees longest.

## Scores

| # | Criterion | Score | Note |
|:-|:-|:-|:-|
| 1 | Palette discipline | 8 | Master palette only; smears and ring are Candle core with Straw edge (player-owned, no red, per 4.3); heavy frame 2 head flashes Candle; contact ticks Straw; Gold+Spark+Candle trio never used together. |
| 2 | Silhouette and readability | 7 | The spiked head is a strong, unique silhouette, but attack_3 frame 1 (dead-straight horizontal chain on the lunge pose) reads as a rapier thrust in black silhouette; only the smear says "rising sweep". |
| 3 | Scale, grid and technical fit | 9 | Canvas, anchor, frame counts, binary alpha and edge clearance all correct per check.md; no mixels seen at 6x. |
| 4 | Outline and line quality | 7 | Chain and head outlines are clean, but the smears end in flat square cuts that stop short of the head, and the attack_1 frame 1 smear root fuses with the hero's hair outline. |
| 5 | Pixel cleanliness | 8 | No orphans or AI artefacts; contact ticks are 2 px clusters; smear stair-steps are even. |
| 6 | Light, form and material | 8 | Head is top-lit (light top, dark underside, Straw tip on the upper spike only); wood haft and steel clearly different. The chain reads as smooth wire rather than links, which is acceptable at 1x. |
| 7 | Value hierarchy in context | 8 | In the Act 1 composite the pale head and Candle smears pop at well over 3:1; the brown haft merges into the glove and the 1 px chain thins out against grey brick, but the head carries the read. |
| 8 | Style and set consistency | 7 | Body reuse is exact and the head matches sibling detail level, but the smears float beside the weapon where the approved cleaver and Shortsword smears are joined to the blade; the set's smear language drifts. |
| 9 | Animation | 7 | Exact counts and timings; good anticipation (head dragged behind in attack_3 frame 0, heavy frames 0 to 1) and lovely chain droop in recovery. Lost points: attack_1 smear over the head, attack_3 is not the biggest arc of the combo (5.5), heavy frame 4 chain shortens. |
| 10 | Originality and world fit | 8 | Plain iron, wood and wire suit a cellar delver's borrowed kit; no IP resemblance; no story detail added. |

**Mean: 77 / 10 = 7.7.** Ship rule needs 8.0.

## Concrete fixes (0-based frames)

1. **attack_1 frame 1 (held active frame, highest priority).** The smear's upper root starts on the back of the head and touches the Straw rim of the hair, so head and smear merge into one cream mass and the head loses its outline on the side facing the swing. Pull the root of the arc 3 to 4 px clear of the head (keep an Ink or background gap) and keep the arc centred on the fist at the flail's reach (about 20 to 22 px), as the Shortsword smear stays clear of the head.
2. **attack_1 frame 1, attack_2 frame 1, attack_3 frame 1 (smear ends).** Each smear stops in a flat 4 to 5 px square cut with a 1 to 2 px gap before the head's spike. Butt the leading end into the back of the ball (tuck it behind the head, under its outline) so the smear reads as the head's trail, matching how the approved cleaver heavy frame 2 smear meets the blade. Taper the trailing end to 1 px rather than squaring it.
3. **attack_3 frame 1 (finisher readability).** The smear is roughly the same size as attack_1's, so the finisher is not visibly the biggest arc of the combo (5.5). Extend the smear's trailing tail further round, starting from under the front foot near the floor line, and thicken its leading third by 1 to 2 px. Optionally give the chain a 1 px sag kink just behind the head so the silhouette alone no longer reads as a rigid thrust.
4. **heavy frame 4 (slam).** The chain from fist to head is about 12 px, against about 17 to 22 px in heavy frames 3, 6 and 7 and attack_1 frame 2; the weapon visibly shrinks on the impact frame. Move the head 5 to 8 px further forward along the floor (keeping the lower spike on the floor row and the two Straw ticks either side of it), or draw the chain slack with the extra length shown as a dip.
5. **heavy frame 2 (spin ring).** The ring reads well and its radius matches the chain, but the fist sits on the ring's lower edge rather than at its centre. Raise the ring 2 to 3 px or lower its centre so the pivot sits inside the ellipse; otherwise the head appears to orbit a point above the hand.
6. **heavy frame 3.** The brown haft crosses the top of the hair outline, creating a tangent between haft and Straw rim. Shift the haft 1 px forward or let it pass cleanly in front with its own Ink edge.
7. **All frames, chain material (optional polish).** Alternating 1 px Pewter and Bone (or Ash) pixels every 2 px along the chain would make it read as links rather than wire, and would lift it off the grey brick in Act 1. Keep it within the existing ramp.

attack_2 is unused in play, so fix 2 applies to it only for consistency; it does not block.

## Note for the art bible

5.5 says the heavy weapon "flashes Candle on frame 3"; the brief and the Shortsword strip treat this as 0-based frame 2. Worth stating the frame indexing explicitly in 5.5 alongside the known 5.1 anchor error.
