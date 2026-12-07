# Critic B: Newcomer Chain Flail in-hand attack strips (r15)

Asset: char_newcomer_chain-flail-attack1_strip04, -attack2_strip04, -attack3_strip05, -heavy_strip08 (128x80 cells, anchor (64,79)).
Judged from the 6x close-ups (closeup/chain_flail_*_6x.png), a 1x pixel dump of the weapon pixels against the Shortsword frames, chain_flail_act1_2x.png and check.md. Calibrated against closeup/rapier_heavy_6x.png and closeup/cleaver_attack_1_6x.png.

## What works

- The flail head is properly built: Ink N1 outline, steel ramp in order (dark under, mid body, light upper face), Straw W6 rim on the top spike tip, so the top key light and the 4.6 rim both hold. The haft is a separate wood ramp with its own outline. Two materials, clearly different.
- The spiked ball is the dominant trait and reads at 1x over the Act 1 brick in the act1 composite; it is the first thing the eye finds in every frame.
- Recovery frames carry real flail weight: attack_3 frames 2 to 4 and heavy frames 5 to 7 let the chain drape and the head settle on the floor line. That follow-through is something the Shortsword, Rapier and Cleaver cannot show, and it sells the weapon.
- Heavy frame 2 flashes the head Candle as 5.5 requires, and the spin ring reads as a horizontal overhead whirl centred on the raised hand.
- Technical: frame counts and frame_ms match 5.5 exactly, binary alpha, 0 off-palette, 0 edge pixels, 16 to 17 colours (in line with siblings). Anchor taken from the brief; the reused body was not re-measured.

## Scores (Appendix A)

| # | Criterion | Score | Note |
|:-|:-|:-|:-|
| 1 | Palette discipline | 7 | Correct steel and wood ramps with Straw rim, but the heavy frame 2 ring is mostly steel greys (988c94/cbbfb8, about 170 px) with Straw only on the inner edge; 4.3 wants a Candle or Straw core for player-owned effects, as every sibling smear has. |
| 2 | Silhouette and readability | 8 | Spiked head obvious at 1x and at 50%; the 1 px chain thins to near nothing at 1x but the haft and head carry it. |
| 3 | Scale, grid and technical fit | 9 | Exact canvas, counts, timings, binary alpha, clean check; head resting on the feet row (y 79) in several recovery frames is correct staging, not an error. |
| 4 | Outline and line quality | 8 | Clean Ink outline on head and haft; the chain goes ruler-straight and rigid in heavy frame 4 and attack_3 frame 1, which reads as a rod rather than a chain. |
| 5 | Pixel cleanliness | 8 | No noise or artefacts; the only singletons are 1 px chain-link cells and spike tips inside the outline, which are deliberate. |
| 6 | Light, form and material | 8 | Consistent top key, 3 tones plus highlight on the steel, full Straw rim on the top of the weapon. |
| 7 | Value hierarchy in context | 8 | Steel head pops against the brick at well over 3:1; smears and ring are the brightest thing on screen during the active window, as they should be. |
| 8 | Style and set consistency | 8 | Detail level and outline weight match the Rapier and Cleaver; the attack_1 smear is a tight crescent like the Cleaver's. The grey ring is the one element that does not look like a sibling device (scored under 1 and 9, not double-counted here). |
| 9 | Animation | 7 | Timings exact and recovery weight is good, but heavy frame 4 does not "bring it down": the head arrives level at shin height on a rigid horizontal chain, so the frame 3 to 4 slam has no downward read; attack_1 frame 1 smear starts on the hero's hair. |
| 10 | Originality and world fit | 8 | A plain, well-made tavern-brawler flail that suits Act 1; no IP resemblance, no added story detail. |

**Overall mean: 7.9 / 10.** Does **not** meet the 8.0 bar (no criterion below 6, automated check passed). It is close; the fixes below are small.

## Fixes (0-based frame numbers)

1. **heavy frame 2 (blocking for 1 and 8):** recolour the spin ring so its core is Candle with a Straw edge, matching the sibling smears and 4.3. Keep steel greys only as the fading tail on the far (back) arc, if at all. Keep the Candle head flash.
2. **heavy frame 4 (blocking for 9):** the head should land low and forward after the frame 3 high position. Drop the head 3 to 5 px and let the chain run in a downward curve from the hand (currently a rigid 2 px horizontal bar across roughly x 74 to 92, y 73 to 75). Give the chain 1 to 2 px of sag so it reads as links, not a rod.
3. **attack_1 frame 1:** the smear begins on top of the hero's hair at the top-right of the head, making a tangent with the Straw rim. Start the arc 2 to 3 px clear of the head (or tuck it behind), and consider opening the radius a few px so the arc reflects the flail's longer reach than the Shortsword.
4. **attack_3 frame 1 (optional):** a fully rigid chain at the end of the lunge is acceptable as the snap, but 1 px of droop just before the head would sell the chain. Do the same check on attack_2 frame 1 only if cheap, since attack_2 is unused in play.
5. **Chain links (low priority, heavy frames 0 and 3, attack_2 frame 0, attack_3 frame 0):** where the 1 px chain alternates single L and m pixels, group them into 2 px link clusters so the links read evenly at 1x.

Fixes 1 and 2 alone would lift criteria 1 and 9 to 8 and the mean to about 8.1.
