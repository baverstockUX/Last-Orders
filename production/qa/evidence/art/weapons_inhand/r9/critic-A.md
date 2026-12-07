# Critic A: Chain Flail in-hand strips (Newcomer), r9

Asset set: `assets/art/sprites/newcomer/char_newcomer_chain-flail-{attack1,attack2,attack3,heavy}_strip0N.png` (128 x 80 cells).
Evidence: `chain_flail_4x.png`, `chain_flail_hit-frames_8x.png`, `chain_flail_act1_2x.png`, `check.md`; icon `icon_weapon-chain-flail_24x24.png`.
Rubric: art bible Appendix A, with 4.3, 4.6 rule 3, 5.4, 5.5. Out of scope, as briefed: body poses (shared), the grey wedge over the head in heavy, playback stretching. attack2 is not in the flail combo, so it carries less weight.

## Scores

| # | Criterion | Score | Notes |
|:-|:-|:-:|:-|
| 1 | Palette discipline | 8.5 | 16 or 17 colours, 0 off-palette. Steel greys for chain and head, Candle/Straw smears (player-owned, no red, per 4.3). Candle flash on the held heavy frame. |
| 2 | Silhouette and readability | 8.0 | The spiked head reads as a flail at 1x in every frame. The 1 px chain gets weak at 50%, which is acceptable for a chain. |
| 3 | Scale, grid and technical fit | 8.5 | Canvas, frame counts, naming and binary alpha all correct. No left, right or top edge contact. The attack2 frame 1 smear runs into the bottom row, which the check does not count (low weight, unused). |
| 4 | Outline and line quality | 8.0 | Ink outline round the head, clean curve steps on the smears. The chain is a clean 1 px line with link beads. |
| 5 | Pixel cleanliness | 8.0 | No orphans or AI artefacts. Spike tips are 1 px wide but 2 px long, so they meet the cluster rule. |
| 6 | Light, form and material | 8.0 | The head has three tones plus a highlight and is lit from the top. Because it is a fixed drawing it never rotates the key light, which is correct. The Straw rim on the top spike meets 4.6 rule 3. The grip and handle have no rim pixel (minor). |
| 7 | Value hierarchy in context | 8.5 | In the Act 1 composite the Pewter/Bone head and the Candle smears stand out clearly from the wall, and the hero stays the focal figure. |
| 8 | Style and set consistency | 8.0 | Matches the Shortsword sheet's colours, outline weight and detail level, and agrees with the icon (short handle, chain, spiked ball). |
| 9 | Animation | 7.5 | Frame counts and timings match 5.5 exactly. Anticipation is clear (attack1 frame 0 raises the head behind the shoulder, attack3 frame 0 trails it on the ground behind). Each swing has one smear, and the heavy's single smear is on frame 2 with the Candle flash. Points lost for smear geometry and the spin's follow-through (see fixes). |
| 10 | Originality and world fit | 8.0 | Plain cellar-grade iron that fits Act 1 and the "borrowed gear" Newcomer. Nothing resembles existing IP. |

**Overall: 8.1 / 10 (mean of 10). Meets the 8.0 bar, and no criterion is below 6.**

## Fixes (0-based frames)

1. **attack1 frame 1 (held hit frame), criterion 9.** The smear is the Shortsword's arc reused as-is. Its curve centres far above the shoulder and its top end sits about 35 px over the head, so it describes a much longer reach than arm plus chain (about 20 px). Redraw it as an arc centred on the shoulder with radius equal to arm plus chain, running from behind the head (where frame 0 has the ball) down to the ball at knee height. Keep the Candle core and Straw edge. Doing this makes the overhead-to-low path readable on the frame the game holds.
2. **attack3 frame 1 (held hit frame), criterion 9.** The crescent covers only the chain's length under the arm, so it reads as a short flick rather than a flat sweep. Extend it back past the hand to cover roughly a 90 degree sweep from the frame 0 trailing position, and taper it towards the hand.
3. **heavy frame 3, criterion 9.** After the horizontal spin on frame 2, the head jumps to straight up above the hand, which changes the plane of motion. Put it at the left end of the frame 2 ellipse at head height with the chain taut, as if the spin carried on, then let frame 4 drop it to the floor as it does now. That gives the spin follow-through.
4. **Chain length, all strips, criterion 9.** In a side-on orthographic view the chain should keep a fixed link count. Count the links per frame and make them equal. Show slack (as in attack1 frame 3) as sag, not as a shorter chain. attack1 frame 2 against frame 3, and attack3 frame 2 against frame 4, are the ones to check first.
5. **Optional, criterion 6.** Add one Straw pixel along the top of the grip in frames where the handle is roughly horizontal (attack1 frames 1 and 2, attack3 frames 1 and 2), so the rim covers the "top of weapon" as well as the spike.
6. **Optional, attack2 frame 1 (unused).** Shorten the smear so it stops above the bottom row.
