# Critic A: Newcomer Chain Flail in-hand attack strips (r10)

**Asset:** `assets/art/sprites/newcomer/char_newcomer_chain-flail-*_strip0*.png` (attack_1, attack_2, attack_3, heavy), 128 x 80 cells, anchor (64, 79).
**Evidence viewed:** `r10/chain_flail_4x.png`, `r10/chain_flail_hit-frames_8x.png`, `r10/chain_flail_act1_2x.png`, raw heavy strip at 1x, `r10/check.md`.
**Bible sections used:** 4.1 to 4.3, 4.5, 4.6, 5.1, 5.4, 5.5, Appendix A.
**Not checked:** the weapon icon. I had no directory listing tool in this session and two guessed paths did not exist, so icon-to-sprite consistency is unassessed.

## Verdict

**Overall 7.3 / 10. Does not meet the 8.0 ship bar.** No criterion is below 6 and the automated palette check passes, so this is a clean-up return, not a redraw. The light attacks are close; the heavy smear frame (frame 2) is the main drag.

## Scores

| # | Criterion | Score | Note |
|:-|:-|:-|:-|
| 1 | Palette discipline | 8 | 0 off-palette, 16 to 17 colours, master palette only; steel on the Ash/Pewter/Bone/Candle ramp in order; smears use Candle and Straw cores as a player-owned effect should. Held off 9 because heavy frame 2 only half-flashes Candle (see 9). |
| 2 | Silhouette and readability | 7 | Scarf trait and the spiked head read at 1x on attack_1 and attack_3 hit frames; heavy frame 2 loses the head inside the whirl ring and the figure reads faceless; attack_2 frame 2 reads as a mace on a stick. |
| 3 | Scale, grid and technical fit | 8 | Correct canvas, binary alpha, naming, no edge pixels, feet on the baseline and matching the Shortsword strips frame for frame. |
| 4 | Outline and line quality | 7 | Ink outline on body and head is clean; the chain is an unoutlined 1 px line, and the smear arcs on attack_2 frame 1 and attack_3 frame 1 have uneven curve steps. |
| 5 | Pixel cleanliness | 7 | No AI artefacts or orphans in the body; the flail head's spikes are single pixels on every frame (bible 5.4 minimum cluster 2 px), and heavy frame 2's torso and arms are a muddle of small clusters where the ring crosses them. |
| 6 | Light, form and material | 7 | Top key on the head (Candle on the upper face, Ash underneath) is right; the chain has no form at all (flat Pewter), and the flail head has no Straw-side rim on its top edge to tie it to the Newcomer's rim set. |
| 7 | Value hierarchy in context | 7 | On the Act 1 composite the head pops thanks to its Candle core, but the Pewter chain vanishes against the mid-grey brick in recovery frames, so the weapon reads as a floating ball. |
| 8 | Style and set consistency | 8 | Body poses, scarf and timing match the Shortsword strips they replace; the weapon swap feels like the same hand drew it. |
| 9 | Animation | 7 | Frame counts and timings exact to 5.5 (4/4/5/8, 290/290/440/720 ms); anticipations clear (head raised behind on attack_1 frame 0, dragged low on attack_3 frame 0). Lost points: the heavy Candle flash is partial; chain stays rigid in follow-through; the held heavy smear shows an overhead whirl while the strike lands on frame 4 in front, so what the player sees during the active window is not the blow. |
| 10 | Originality and world fit | 7 | Fits the Newcomer and the dim Act 1 mood; a plain spiked ball and chain, no story detail, nothing resembling existing IP. |

**Mean:** (8 + 7 + 8 + 7 + 7 + 7 + 7 + 8 + 7 + 7) / 10 = **7.3**

## Fixes (0-based frame numbers)

1. **heavy frame 2: full Candle flash.** Bible 5.5 says the weapon flashes Candle on frame 3 (1-based), which is this frame. At present only the head's core is Candle; the chain and most of the head stay Pewter and Ash. Fill head and chain with Candle N8 inside an Ink N1 outline, as the Shortsword heavy frame 2 blade does.
2. **heavy frame 2: clear the head.** The whirl ring runs through the Newcomer's head line, so the hair and face are lost and the Straw rim breaks. Lift the ring 2 to 3 px clear of the hair, or pass it behind the head (Ink-break the ring where it crosses), so the head silhouette is complete. Rebuild the torso and raised arms in 2 px or larger clusters.
3. **heavy frame 2 against frames 3 and 4 (flag for game-designer, not an art decision).** The held smear is an overhead whirl, but the slam lands on frame 4 in front of the feet. Either redraw frame 2 as the downward slam arc ending in front, or confirm the hitbox is overhead during the hold. Whichever is chosen, the picture held on screen should match where the hit lands.
4. **attack_2 frame 2: give the chain slack.** The chain stands rigid and vertical above the hand. Bend it 2 to 3 px off straight, with the head trailing the direction of travel, so it reads as chain, not a shaft.
5. **attack_3 frame 1: smear attached to the chain.** The Straw/Candle smear is a straight line hanging about 2 px under the chain, which reads as a sword thrust. Start it at the hand and curve it into a shallow arc that ends at the head, with even curve steps.
6. **attack_2 frame 1: smear pivot.** The arc sits right of the head and is not centred on the hand, so it does not read as the head's path. Re-centre the arc on the grip and smooth the stepping in its lower third. (Low priority: attack_2 is unused in play for this weapon, but it should still pass before it ships.)
7. **Chain readability, all frames, most visibly attack_1 frames 2 and 3, attack_2 frame 3, attack_3 frames 2 to 4, heavy frames 5 to 7.** Alternate Pewter N6 and Ash N5 per link with a Bone N7 top pixel, and add Ink N1 along the underside where it crosses a light area, so the chain survives against Act 1 brick.
8. **Flail head spikes, all frames.** Single-pixel spikes break the 2 px minimum cluster rule. Use four 2 px spikes (top, front, bottom, back), and put a Straw W6 rim pixel pair on the top edge so the head joins the Newcomer's rim set (4.6 rule 3, "top of weapon").

## Minor documentation note

Bible 5.1 gives the Newcomer anchor as (64, 80); the brief and strips use (64, 79), meaning the feet sit on row 79. They agree in practice; 5.1 should be corrected to (64, 79), or worded as "feet on the bottom row", so later critics do not flag a false mismatch.
