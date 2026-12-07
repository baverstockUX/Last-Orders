# Critic A: Newcomer Chain Flail in-hand attack strips (r13)

**Asset:** `char_newcomer_chain-flail-*` attack_1 (4), attack_2 (4), attack_3 (5), heavy (8); 128 x 80 cells, anchor (64,79).
**Judged:** the weapon, its smears and the heavy's spin ring, and how they sit with the reused (already approved) Shortsword body poses.
**Inputs viewed:** `chain_flail_4x.png`, `chain_flail_act1_2x.png`, `chain_flail_hit-frames_8x.png`, raw heavy strip at 1x, `check.md`; calibration `rapier_4x.png`, `cleaver_4x.png`. Art bible 4.3, 4.6, 5.4, 5.5, Appendix A.
**Not independently measured:** the anchor pixel; I rely on the brief and the automated check for canvas, alpha and edges.

## Verdict

**Overall 7.3 / 10. Does not meet the 8.0 bar.** No criterion is below 6 and the palette check passes, so this is a clean-up return, not a redraw. The weapon design, palette, timings and recovery frames are good. What holds it back is that the chain behaves like a rigid rod in the wind-up and swing frames, and the smear arcs are borrowed Shortsword crescents whose curvature does not match the flail's pivot and reach. Rapier and Cleaver passed because their weapons move like what they are; the flail only does so in its recovery frames.

## Scores

| # | Criterion | Score | Note |
|:-|:-|:-|:-|
| 1 | Palette discipline | 8 | 16 to 17 colours, 0 off-palette, master palette only; Pewter/Ash/Bone head, Oak haft, Straw/Candle player-owned smears and ring with no red (4.3); Gold/Spark/Candle trio avoided. |
| 2 | Silhouette and readability | 7 | The spiked head on a chain reads as a flail at 1x and the scarf trait survives, but in attack_1 f0, heavy f1 and heavy f3 the straight chain makes it read as a morning star on a pole. |
| 3 | Scale, grid and technical fit | 8 | Canvas, frame counts, binary alpha, naming and clear cell edges all pass the automated check; body is the approved one, so height and feet match. |
| 4 | Outline and line quality | 7 | Head and haft have clean Ink outlines; the chain is a uniform 1 px line with no rhythm; heavy f2 ring has uneven band thickness and stair-step clumps at its left end. |
| 5 | Pixel cleanliness | 7 | No AI artefacts or orphans seen; single-pixel spike tips and the 1 px chain sit under the 2 px cluster rule; ring band breaks up into ragged runs near the hero's head. |
| 6 | Light, form and material | 7 | Head shows a top key with a Bone highlight and Ash underside, haft reads as wood; the chain has no link description, so steel chain and steel rod look the same. |
| 7 | Value hierarchy in context | 8 | Over the Act 1 cellar the Pewter head and Candle smears pop above the brick; the hero stays the brightest figure; the thin chain is the weakest read but still present. |
| 8 | Style and set consistency | 8 | Smears use the same Candle/Straw crescent language as Shortsword and Cleaver, and the weapon scale sits with its siblings; ring is a clear, separate device as intended. |
| 9 | Animation | 6 | Frame counts and timings exact, one smear per light swing, Candle flash on heavy f2, and good slack-chain follow-through in recovery; but there is no lag or overshoot in wind-up and active frames, and the smear arcs imply the wrong pivot. |
| 10 | Originality and world fit | 7 | A rough borrowed-feeling flail fits the Cellars' weight and the Newcomer's "nobody" kit; no IP resemblance, but a generic morning-star head with no story detail. |

**Mean:** (8+7+8+7+7+7+8+8+6+7) / 10 = **7.3**

## Fixes (0-based frame numbers)

Priority order. The first three would likely lift criteria 2, 6 and 9 enough to clear 8.0.

1. **Chain material, all strips, all frames.** Replace the flat 1 px Pewter line with a link rhythm: alternate Pewter N6 and Ash N5 in 2 px runs (or a 2 px Pewter link with an Ash gap) inside the Ink outline, so it reads as chain at 1x and meets the 2 px cluster rule.
2. **attack_1 f1 (held smear, the most-seen frame).** The crescent is the Shortsword arc: its curvature implies a pivot roughly twice as far away as the hand-to-head distance. Redraw it as a segment of a circle centred on the fist, radius equal to fist-to-head length, ending at the head and thickening towards it. Keep the Candle core and Straw edge.
3. **Rigid-chain frames: attack_1 f0, heavy f1, heavy f3.**
   - attack_1 f0: the head stands straight up above the fist. Let it lag behind and below the hand on a slack 2 to 3 step curve, so the swing has something to pull.
   - heavy f1: chain is a straight rod back over the shoulder. Bow it so the head trails the hand's motion.
   - heavy f3 (head up and forward): the chain is a straight diagonal pole. Give it a slight bow trailing the direction of travel, with the head leading, so it reads as a thrown weight, not a mace on a stick.
4. **heavy f2 (held, Candle flash).** Even out the ring's band to a consistent 2 px; clean the stair clumps at the left end of the ellipse into a regular step progression; make sure the ring's front band does not chew into the hero's hair outline. The Candle head is a 4-point star; keep it a spiked ball with an intact Ink outline so it does not read as a sparkle or starburst (Principle 2).
5. **attack_3 f1.** The chain passes through the Straw streak near the hand and picks up Straw/Honey pixels; keep the chain Pewter/Ash and let the streak sit beneath it.
6. **Spike tips, all frames.** Where a spike is a lone pixel off the head, make it a 2 px point or fold it into the head's outline.
7. **attack_2 f1, f2 (low priority, unused in play).** f2 has the same straight-up rigid chain; f1's crescent has the same pivot mismatch as attack_1 f1. Fix only if the strip will ever be used.

## What works

- Recovery and follow-through frames (attack_1 f2 to f3, attack_3 f2 to f4, heavy f4 to f7): slack chain and the head resting on the ground give real weight, the best flail behaviour in the set.
- Heavy f2 spin ring is a readable, player-owned device (round, Straw/Candle core, no red), distinct from the weapon as briefed.
- Palette, timing and cell discipline match the approved siblings exactly.
