# Critic B: Newcomer Chain Flail in-hand attack strips (r21)

Scope: char_newcomer_chain-flail-attack1_strip04, -attack2_strip04, -attack3_strip05, -heavy_strip08 (128x80 cells, anchor (64,79)). Body poses are the approved Shortsword poses; judged here are the weapon, smears, path-trace ring and the weapon-to-body fit. Frames are 0-based. Icon out of scope.

Evidence used: r21/closeup chain_flail_attack_1/2/3_6x, chain_flail_heavy_6x_part1/part2; calibration rapier_heavy_6x_part1 and cleaver_attack_1_6x; r21/chain_flail_act1_2x (in context); r21/check.md; plus my own PIL pass over the raw strips (diff against the Shortsword strips, island and floor-row counts).

## Automated facts (check.md plus my pass)

- Frame counts and timings exact to 5.5: attack 4 x [50, 80, 80, 80], attack_3 [80, 100, 90, 90, 80], heavy [90, 90, 80, 60, 60, 120, 110, 110].
- Binary alpha, 0 off-palette pixels, 16 to 17 colours, no opaque pixels on the left, right or top edge.
- Body pixels are untouched versus Shortsword except where the weapon overlaps; the feet row (y=79) count matches the Shortsword frame in every frame, so the anchor is preserved.
- Every frame is one connected island except heavy 4, whose two extra islands are the Straw contact ticks, each 2x2 (4 px), so they meet the 2 px minimum cluster.
- Weapon materials: head Ash N5 / Pewter N6 / Bone N7 with a 2 px Candle N8 highlight and a Straw W6 rim on the top spike; haft in the Oak ramp; chain in Ash/Pewter; ink outline. No red anywhere.
- heavy 2 (the held flash frame): the head is Candle and Bone (85 Candle px, Pewter 3, Ash 0), so the 5.5 Candle flash is honoured; the ring is Straw plus Candle, no red, per the 4.3 player-owned rule.

## Scores (Appendix A)

| # | Criterion | Score | Note |
|:-|:-|:-:|:-|
| 1 | Palette discipline | 8 | Correct neutral metal ramp, Oak haft, Straw rim, Candle flash on heavy 2 exactly as 5.5; one accent family only; nothing semantic misused. |
| 2 | Silhouette and readability | 8 | Spiked head plus chain reads as a flail at 1x and in the 2x Act 1 composite; the heavy 2 ring reads slightly as a hat brim or halo rather than a spin because it is a closed, even ellipse. |
| 3 | Scale, grid and technical fit | 8 | Canvas, counts, anchor, naming and binary alpha all exact; body untouched; no edge clipping. |
| 4 | Outline and line quality | 7 | Chain curves have uneven stair steps (attack_1 0 hook bend, heavy 3 diagonal), the chain cuts across the hair rim on heavy 3, and the attack_3 1 smear ends in a flat horizontal tail that looks clipped. |
| 5 | Pixel cleanliness | 8 | No orphans or AI artefacts; ticks are 2x2; the 1 px chain is the same convention as the approved rapier blade. |
| 6 | Light, form and material | 8 | Head is top-lit with 3 tones plus highlight and a Straw rim on its top; steel, oak and chain are distinct; no pillow shading. |
| 7 | Value hierarchy in context | 8 | In the Cellars composite the Bone/Candle head is the brightest point and the chain recedes; smears pop without fighting the torches. |
| 8 | Style and set consistency | 8 | Smear language, rim and outline weight match the rapier and cleaver close-ups; head size sits between the two siblings sensibly. |
| 9 | Animation | 8 | Exact timings, one smear per light swing, a held ring on heavy 2, head up and forward on heavy 3, slam with contact ticks on heavy 4; good chain follow-through on attack_1 3 and heavy 5 to 7. The attack_3 1 sweep is shorter in vertical reach than "big rising sweep from the floor" promises. |
| 10 | Originality and world fit | 8 | A plain iron flail with an oak haft fits the Newcomer and the cellar mood; nothing derivative. |

**Overall mean: 7.9.** No criterion below 6 and the palette check passes, but the mean is under the 8.0 ship bar. It returns to clean-up; the fixes below are small and should be enough to clear it.

## Fixes (0-based frames)

1. **attack_3 frame 1 (held smear, most visible fix):** the smear's lower end runs as a flat horizontal strip just above the feet row for about 8 px, so it reads as cut off rather than rising out of the floor. Taper it to a point that curves up from the floor in front of the front boot, and carry the arc higher, ending above head height with the flail head at the top, so the finisher reads as the biggest arc in the combo (5.5 "biggest arc").
2. **heavy frame 3:** the chain is drawn across the top of the hair and breaks the Straw rim of the head. Route it so it leaves the hand clear of the head silhouette (or occlude it behind the head), and even out its diagonal into consistent 1:2 steps.
3. **attack_1 frame 0:** the chain hook from hand to head has irregular step lengths at the bend (visible at 6x). Redraw the curve with consistent step lengths so it reads as one smooth sag.
4. **heavy frame 2 (held ring):** give the ring a sense of direction so it does not read as a static halo: break or thin the far (left/back) side of the ellipse and thicken the leading edge behind the head, keeping it Straw plus Candle with no red. Keep the head in Candle as now.
5. **attack_1 frame 1:** where the smear meets the head there is a 1 px ink notch splitting the smear from the head's top spike; close it so the smear flows into the head.
6. Optional polish: on heavy 5 the chain bends at a hard right angle at the hand; a one-pixel corner round would read as chain weight rather than a rigid rod.

attack_2 is unused in play for this weapon; I did not inspect its close-up and it is not scored here beyond passing the automated check.
