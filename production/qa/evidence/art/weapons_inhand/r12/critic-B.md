# Critic B: Newcomer Chain Flail in-hand attack strips (r12)

Scope: weapon, smears and weapon-to-body fit for attack_1 (4), attack_2 (4, unused in play), attack_3 (5) and heavy (8). 128 x 80 cells, anchor (64,79). Body poses are taken as approved, except where the flail strips no longer match the Shortsword body they claim to reuse.

Sources: art bible 4.3, 4.6, 5.4, 5.5 and Appendix A; r12 chain_flail_4x, chain_flail_act1_2x and chain_flail_hit-frames_8x; the 24 x 24 icon; the raw strips. I compared each raw strip pixel by pixel with the matching Shortsword strip and dumped the hit frames by hand (python3 + PIL).

## What the automated check and the pixel diff show

- check.md: frame counts and frame_ms match 5.5 exactly, alpha is binary, 16 to 17 colours, 0 off-palette pixels, 0 opaque pixels on the left, right or top edges. Pass.
- Each swing has exactly one smear frame (attack_1 f1, attack_2 f1, attack_3 f1, heavy f2). Every other frame has 1 Candle pixel, the highlight on the head. This meets 5.4.
- The smears use only Candle N8, Straw W6, Bone N7 and Pewter N6, with no red. This matches the player-owned effect rule in 4.3. On heavy f2 the head is Candle N8, which satisfies the frame-2 flash.
- **Body deviation:** attack_3 f0 does not match Shortsword attack_3 f0 (764 px differ). It is within 98 px of chain_flail attack_2 f0, so it uses the attack_2 anticipation body. attack_2 f0, attack_3 f0 and heavy f0 now all show the same pose with the head dragging on the floor behind.
- **Reach drift:** the measured hand-to-head distance on frames where the chain is pulled tight is about 18 px on attack_1 f1, about 32 px on attack_3 f1, about 30 px on heavy f3 and about 27 px on attack_2 f2. Resting frames sit at 17 to 20 px, which slack explains, but the attack_1 hit frame is taut and still about 40% shorter than the others. The attack_1 f1 smear arc also traces a radius closer to 25 to 30 px than to the drawn 18 px chain.

## Scores (Appendix A)

| # | Criterion | Score | Note |
|:-|:-|:-:|:-|
| 1 | Palette discipline | 8 | All pixels are on the palette. Iron uses the neutral ramp, wood uses Dark oak, Oak and Tan, and the smears follow 4.3 exactly. But the head uses five neutral steps (N4 to N8, 3 tones plus 1 highlight allowed), and in heavy f2 Honey W5 creeps into the handle and grip cluster. |
| 2 | Silhouette and readability | 7 | The four-spike head reads as a ball at 1x and the arcs read clearly. The chain is 1 to 2 px and the handle very short, so it reads as a meteor hammer more than a hafted flail. The Candle head on heavy f2 reads as an arrowhead at the tip of the ring. |
| 3 | Scale, grid and technical fit | 8 | Canvas, anchor, naming, binary alpha, timings and edge clearance are all correct. One mark off: attack_3 f0 silently uses a different body from the approved Shortsword one. |
| 4 | Outline and line quality | 7 | The head and chain are cleanly outlined in Ink N1. The smears are inconsistent: the heavy ring has an Ink edge on its front and lower side, but the attack_1, attack_2 and attack_3 smears have none. The handle is a stair of two colours that change at every step. |
| 5 | Pixel cleanliness | 6 | The spike tips are deliberate. The handle bands, though: its tone pair shifts from one step to the next (heavy f6 rows 66 to 70: b/d, c/d, b/c, b/d). The grip and handle inside the heavy f2 ring are a scatter of lone W3, W5, W6, N5 and N7 pixels. The chain alternates N6 and N7 pixel by pixel. |
| 6 | Light, form and material | 7 | The head takes a convincing top key (bright top, Ash and Dusk underside), and wood is clearly separate from iron. The Straw rim on the weapon is a single pixel on the top spike and a few handle pixels; the chain has none (4.6.3 asks for a rim along the top of the weapon). |
| 7 | Value hierarchy in context | 7 | In the Act 1 composite the head and smears stand out. The Pewter and Bone chain loses contrast over the Ash and Dusk brickwork, so reach is hard to judge at 1x. |
| 8 | Style and set consistency | 7 | The smear language and body match the Shortsword siblings. Reach changes from frame to frame, three strips repeat one anticipation pose, and the icon shows a blocky mace-like head with no visible chain, unlike the star head in hand. |
| 9 | Animation | 7 | Counts and timings are exact, there is one smear per swing, and the feet come from the approved bodies. The heavy path (ring overhead, then up and forward, then down in front) is legible. Against that: the reach drift on attack_1 f1, a body pop from attack_1 f3 into the borrowed attack_3 f0, and no chain follow-through or settle in the recovery frames (the head lands and stays rigid). |
| 10 | Originality and world fit | 7 | Iron and oak suit a tavern-adventurer weapon and nothing resembles existing IP, but nothing in it hints at a story. |

**Overall mean: 7.1 / 10. Does not meet the 8.0 bar.** No criterion is below 6, and the palette check passes. The asset returns to clean-up.

## Fixes (0-based frames)

1. **attack_1 f1:** lengthen the taut chain to match attack_3 f1 and heavy f3 (about 28 to 32 px from hand to head), or shorten the others. Pick one reach for every taut frame and make the smear radius match it. Also check attack_1 f2 and f3 against the chosen reach, allowing for sag.
2. **attack_3 f0:** go back to the approved Shortsword attack_3 f0 body with the flail redrawn on it. If the attack_2 body is wanted on purpose, get it approved as a body change and check the feet against attack_1 f3 and attack_3 f1 so they do not pop.
3. **heavy f2:** redraw the grip and handle inside the ring as clean 2 px clusters in one wood ramp, without W5. Reshape the Candle head so it keeps the four-spike ball silhouette rather than an arrowhead. Consider flashing the whole weapon in Candle, not just the head, to match the Shortsword heavy flash.
4. **All frames, handle:** give the haft a fixed light side (top) and a fixed shadow side (bottom), each a constant colour along its length, so it stops banding (most visible on heavy f4, f6 and f7 and attack_3 f4). Lengthen it by 2 to 3 px so it reads as a flail haft at 1x.
5. **All frames, head:** cut the steel ramp to 3 tones plus a highlight (for example N5, N6, N7 plus N8, with Dusk N4 dropped or kept only for the underside shadow). Keep the Straw W6 rim, and extend it along the top of the chain on f1 of each attack and on heavy f3.
6. **attack_1 f1, attack_3 f1 (and attack_2 f1):** give the smears the same outline as the heavy ring (an Ink edge on the leading or outer side only), or remove it from the ring. Either way, make the set consistent.
7. **attack_1 f3, attack_3 f3 and f4, heavy f5 to f7:** add 1 to 2 px of chain sag or settle between recovery frames so the head does not sit rigid. This is the follow-through criterion 9 looks for.
8. **Chain, all frames:** to improve readability over Act 1 brick, consider a Bone N7 top edge with a Pewter N6 underside instead of alternating single pixels (this also tidies criterion 5).
9. **Icon (outside this score, for set consistency):** show the chain link and the spiked ball so the icon matches the in-hand weapon.
