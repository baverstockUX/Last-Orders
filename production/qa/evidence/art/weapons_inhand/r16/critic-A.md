# Critic A: Chain Flail in-hand attack strips (r16)

**Asset:** Newcomer Chain Flail strips attack_1, attack_2 (unused in play), attack_3, heavy. 128 x 80 cells, anchor (64,79).
**Judged on:** the weapon, its smears and its fit with the reused (already approved) Shortsword body poses.
**Inputs viewed:** closeup/chain_flail_attack_1_6x.png, _attack_2_6x.png, _attack_3_6x.png, _heavy_6x.png; chain_flail_act1_2x.png; check.md. Calibration: closeup/cleaver_attack_1_6x.png and closeup/rapier_heavy_6x.png.
**Limitation:** the heavy close-up displayed downscaled (about 0.58x) and I had no shell to crop it, so heavy pixel-level notes (chain width, link clusters, ring edge) carry lower confidence than the light-attack notes. Shape, pose and timing reads on the heavy are sound.

## Automated check
All four strips: frame counts and frame_ms match 5.5 exactly (4/4/5/8; [50,80,80,80], [80,100,90,90,80], [90,90,80,60,60,120,110,110]); alpha binary; 16 to 17 colours, 0 off-palette; no opaque pixels on left, right or top cell edges. Same colour counts as the approved Rapier and Cleaver sets. The check does not report anchor position; I take it as unchanged because the bodies are the approved Shortsword poses.

## Scores (Appendix A)

| # | Criterion | Score | Note |
|:-|:-|:-|:-|
| 1 | Palette discipline | 8 | Master palette only; head shaded Bone/Pewter/Ash with a Straw rim spike, wooden haft in the Oak ramp; smears Pewter to Candle with a Straw edge, matching the siblings. No red on a player effect. |
| 2 | Silhouette and readability | 8 | The four-spike head is a distinct star silhouette at 1x and in the Act 1 composite, unmistakably not a sword; the 1 px chain thins out to near nothing at 50%, so the weapon reads as "floating head" in some frames. |
| 3 | Scale, grid and technical fit | 8 | Canvas, alpha, palette, edge clearance and timings all clean; body anchor inherited from approved strips. |
| 4 | Outline and line quality | 7 | Chain lines take rigid angular kinks that read as a bent rod rather than links (attack_1 f0 inverted V, attack_2 f2 zigzag); the smear crescents are clean and step consistently, as on the Cleaver. |
| 5 | Pixel cleanliness | 7 | attack_3 f1 speed lines break into 1 to 2 px fragments with an isolated Candle pixel at the tip; chain is a 1 px run throughout (below the 2 px cluster rule, though the approved Rapier blade sets that precedent). |
| 6 | Light, form and material | 8 | Head is clearly top-lit (light upper spikes, Ash underside) with a Straw rim on top; haft carries its rim; chain itself has no rim or value change in most frames, so iron reads flatter than the head. |
| 7 | Value hierarchy in context | 8 | Over the Act 1 cellar the head and smears are the brightest things after the hero's rim; the heavy ring reads instantly; nothing competes with the background caps. |
| 8 | Style and set consistency | 8 | Smear language, head scale and shading match the Cleaver and Rapier; the flail sits in the hand at the same grip point as the siblings. |
| 9 | Animation | 7 | Counts and timings exact and both hold frames read (attack_1 f1 smear, heavy f2 Candle flash plus ring). But the chain does not obey momentum at the key moments: heavy f4 shows a slack U loop and a head resting by the foot while the body throws its full slam lean, so the hit lands with no weight; heavy f0 and f1 hold the chain ruler-straight with the head floating; attack_1 f0 holds an inverted V. Good follow-through drape on attack_1 f3, attack_3 f3 and f4. |
| 10 | Originality and world fit | 7 | Plain iron head on a short wooden haft suits a borrowed-gear Newcomer and Act 1, but it is a generic flail with no wear, binding or detail that ties it to the cellars or a Tale. |

**Overall mean: 7.6 / 10.** Does **not** meet the 8.0 bar. No criterion is below 6, and the palette check passes, so this is a clean-up return, not a redraw.

## Fixes (0-based frames)

1. **heavy f4 (highest priority).** The body is in the slam lean but the weapon reads as dropped. Pull the chain taut from hand to head in a straight or slightly bowed line under tension, with the head at or just past the ground line in front. Save the slack loop for f5 and f6. Do not add a second smear (5.4 allows one per swing; the f2 ring is that smear).
2. **heavy f0 and f1.** Replace the ruler-straight chain with a sagging curve that follows the wind-up direction (head dragging behind and below the hand on f0, swinging up behind on f1), so the head is not hovering on a rigid rod.
3. **attack_1 f0.** Replace the inverted-V chain with a trailing curve sagging below the hand-to-head line; the sharp apex reads as a bent stick.
4. **attack_1 f1 (the held active frame).** The smear covers only the last quarter of the head's travel (from roughly head height down to the low right). The f0 head sits above and behind the hero, so extend the crescent up and back over the shoulder to sell the flail's longer arc compared with the Cleaver. Keep the Pewter tail to Candle core with the Straw edge.
5. **attack_3 f1 (the held active frame).** Consolidate the speed lines under the chain into runs of 2 px or more and remove the isolated Candle pixel at the tip. Keep the alternating Pewter and Ash link pattern on the chain; it is the best chain read in the set.
6. **All frames, chain.** Carry the attack_3 f1 link alternation (2 px Pewter, 2 px Ash) into every frame where the chain is straight (for example attack_1 f2, heavy f3), and make sure an Ink border holds on the chain against mid-value brick, so the chain survives at 1x and at 50%.
7. **attack_2 f2 (unused in play, low priority).** Soften the zigzag kink above the hand into one smooth arc to match the fixes above if this strip is ever enabled.
8. **heavy f2, verify.** At the downscaled view, a dark line crosses the inside of the ring (the chain). Check at 6x that it reads as chain and not as a gap in the ring. Also confirm that the head flash and ring do not combine Gold F5 and Spark F6 with Candle N8 (the d20-only trio, Principle 2); I could not sample pixels to confirm.

## What works
The head silhouette is the set's strongest asset: instantly a flail, top-lit, rimmed, and readable over the Act 1 cellar. The heavy f2 overhead ring is a clear and original solution for a damage-during-hold spin, and the post-swing chain drapes (attack_1 f3, attack_3 f3 and f4) show proper follow-through. The work needed is chain physics at four or five frames, not a redesign.
