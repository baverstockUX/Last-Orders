# Critic B: Newcomer Chain Flail in-hand strips (r10)

Assets: `char_newcomer_chain-flail-attack1_strip04.png`, `-attack2_strip04.png`, `-attack3_strip05.png`, `-heavy_strip08.png` (128 x 80 cells, anchor 64,79).
Evidence viewed: `chain_flail_4x.png`, `chain_flail_act1_2x.png`, `chain_flail_hit-frames_8x.png`, `check.md`, the 24 x 24 icon at 8x, and the raw strips through PIL.
Frame numbers below are 0-based.

## Measured facts

- check.md: frame counts 4/4/5/8, frame_ms match 5.5 exactly, binary alpha, 16/16/16/17 colours, 0 off-palette, 0 edge pixels. Passes.
- Heavy frame 2 holds 81 Candle N8 pixels (ring smear and flail head); every other heavy frame has 1 to 5. The 5.5 Candle flash is present.
- Candle is also the core of every light-attack smear (attack_1 92 px, attack_2 84 px), so the heavy flash is not unique to the heavy.
- Heavy frame 5: no body pixel on row 79; the boots' outline ends on row 78 and only the flail head (x 90 to 92) touches the floor row. The hero floats 1 px for one frame between frames 4 and 6 (pop).
- Pixels with no same-colour 4-neighbour (crude count that also catches diagonal outline steps, so useful only for comparison): flail attack_1 410, cleaver 366, rapier 366, shortsword 312. Most of the excess is 1 px flail spikes and 1 px chain links.

## Scores (Appendix A)

| # | Criterion | Score | Note |
|:-|:-|:-|:-|
| 1 | Palette discipline | 8 | All on palette, steel on the neutral ramp in order, Straw rim kept; Candle does double duty (light smears and heavy flash), which weakens the 4.3 flash meaning. |
| 2 | Silhouette and readability | 7 | Ball and chain read at 1x in every light frame; heavy frame 2 (the held active frame) is muddled: the ring crosses the brow, the face is lost and the torso and arms knot together. |
| 3 | Scale, grid and technical fit | 7 | Canvas, anchor, naming and alpha correct; heavy frame 5 lifts the feet 1 px off row 79. |
| 4 | Outline and line quality | 7 | Body outline inherits the clean sibling base; flail head is ringed with 1 px Ink spurs and the chain is a dotted 1 px line, and heavy frame 2 has cluttered interior lines where ring, arm and hair meet. |
| 5 | Pixel cleanliness | 7 | Single-pixel spikes and chain links break the 2 px cluster rule in 5.4; isolated-pixel count is about 30% above the Shortsword baseline. |
| 6 | Light, form and material | 7 | Ball is top-lit with Ash/Pewter/Bone and a Candle hot spot; no Straw rim on the top of the weapon (4.6.3); smear tails step Ash to Pewter to Bone to Candle, which reads close to a painted gradient. |
| 7 | Value hierarchy in context | 8 | In the Act 1 composite the bright smears and pale ball pop well above the wall and floor; the eye goes to the weapon. |
| 8 | Style and set consistency | 7 | Poses track the Shortsword strips closely, so the body is on-model; but the icon shows a long Oak-brown haft while the in-hand weapon reads as a short grey grip with no wood, so icon and sprite do not look like the same item. |
| 9 | Animation | 7 | Exact counts and timings, one smear per strip, good chain follow-through dragging on the floor in heavy frames 5 and 6 and attack_1 frames 2 and 3; held heavy frame 2 is the weakest pose of the set and the frame 5 foot pop shows at 120 ms. |
| 10 | Originality and world fit | 7 | Fits the tavern-brawler tone and Act 1 palette; a stock morning-star with no detail that ties it to a Tale or the Newcomer. No IP resemblance, no text. |

**Overall mean: 7.2 / 10. Does not meet the 8.0 bar.** No criterion is below 6, and the palette check passes, so this is a clean-up return rather than a redraw.

## Fixes (0-based frames)

1. **heavy frame 2 (held active frame):** move the spin ring 3 to 4 px higher so it clears the head, or break it behind the head (back half drawn behind, front half in front). Restore the face (eye and nose cluster) and separate the raised arm from the hair with Ink. This is the frame players stare at.
2. **heavy frame 2:** make the Candle flash unique to the heavy: keep Candle on the flail head and leading third of the ring, and drop the light-attack smears (attack_1 frame 1, attack_2 frame 1, attack_3 frame 1) to a Straw W6 core with a Candle leading edge of at most 1 px, so the heavy flash is the only full-Candle weapon in the set.
3. **heavy frame 5:** drop the whole figure 1 px so the boot soles sit on row 79, matching frames 4 and 6.
4. **Flail head, all frames:** redraw the spikes as 2 px clusters (base in Ash N5, tip in Ink N1) and keep 4 to 6 spikes instead of a ring of 1 px spurs; add a 1 px Straw W6 rim on the top-left of the ball per 4.6.3.
5. **Chain, all frames:** draw links as alternating 2 px Pewter/Ash dashes rather than single dots, and keep the chain length constant (measure hand to ball centre in attack_1 frame 1 and match it in attack_1 frames 2, 3, attack_2 frames 1, 2, attack_3 frames 1, 2 and heavy frames 3 to 6, allowing slack only for sag).
6. **Haft, all frames:** add 3 to 4 px of Oak (W2/W3 with W4 highlight) between the fist and the chain so the in-hand weapon matches the icon, or bring the icon's haft down to a short grip; pick one and make both agree.
7. **Smear tails (attack_1 frame 1, attack_2 frame 1, attack_3 frame 1, heavy frame 2):** cut the four-step Ash to Candle fade to two flat bands with a hard break, per 4.6.5 (no painted gradients).
8. Optional, for criterion 10: one small story detail on the weapon (a tavern-tag strip of cloth in the Newcomer's scarf Honey W5 tied at the grip) would lift world fit without adding a material.

attack_2 is unused in play for this weapon, so fixes listed for attack_2 frame 1 can be deferred if time is short; all heavy frame 2 and frame 5 fixes are required before re-review.
