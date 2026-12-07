# Critic B: Newcomer Chain Flail in-hand attack strips (r20)

Asset: `char_newcomer_chain-flail-attack1_strip04.png`, `-attack2_strip04.png`, `-attack3_strip05.png`, `-heavy_strip08.png` (128 x 80 cells, anchor (64,79)).
Judged from the r20 6x close-ups (flail beside Shortsword), `chain_flail_act1_2x.png` for context, `check.md`, and a PIL pass over the raw strips. Calibrated against `cleaver_attack_1_6x.png` and `rapier_heavy_6x_part1.png`.

## Automated facts (check.md plus my own PIL pass)

- Frame counts and frame_ms match 5.5 exactly for all four strips; binary alpha; 16 to 17 colours; 0 off-palette; 0 opaque pixels on the left, right or top edges.
- Enclosed transparent pinholes that the Shortsword source does **not** have (so the weapon edit introduced them):
  - attack_1 frame 1 at (95,65), next to the flail head in the held active frame.
  - attack_2 frame 2 at (70,45), by the raised hand (strip unused in play).
  - heavy frame 4 at (66,66), a 1 px hole inside a 3 x 3 outline square on the belt where the Shortsword hilt was erased.
  - (attack_1 frame 1 pinholes at (72-74,65-66) also exist in the approved Shortsword, so they are not counted against the flail.)
- heavy frame 2: flail head core is Candle `#f4ede1` with a light-steel edge, so the 5.5 Candle flash is present. The ring is Straw `#f2cf8c` on the far arc and Candle on the near arc, a sensible depth cue, with no ink outline (consistent with the set's smears).
- heavy frame 4: Straw contact ticks at roughly (84-85,75-77) and (100,75-77), bottom spike of the head on the feet row y=79. Correct per brief.

## Scores (Appendix A)

| # | Criterion | Score | Note |
|:-|:-|:-:|:-|
| 1 | Palette discipline | 8 | Clean steel ramp on the head, Straw rim on the top spike, Candle flash and Straw ticks used semantically; the wood haft ramp and steel chain ramp hand over at a different point in different frames. |
| 2 | Silhouette and readability | 8 | Four-spike head reads instantly at 1x and 2x; the 1 px chain goes faint against brick, and the heavy frame 2 ring at 1x reads as a halo above the head as much as a spin. |
| 3 | Scale, grid and technical fit | 8 | Exact canvas, anchor, binary alpha, naming, feet planted on y=79; pinholes are scored under 5. |
| 4 | Outline and line quality | 7 | Head outline is crisp, but the chain is a 1 px stepped line with broken outline stubs near the hand (heavy frame 4, (75,68) and (77,69)) and uneven curve steps where it bends. |
| 5 | Pixel cleanliness | 7 | Three new enclosed pinholes (attack_1 f1, attack_2 f2, heavy f4) and the leftover hilt square on the belt in heavy f4; otherwise clusters are deliberate. |
| 6 | Light, form and material | 7 | Head has a convincing top-lit 4-tone steel with a dark bottom spike; the wooden haft visibly **bends** with the chain (attack_1 f0, attack_2 f2), so wood and chain do not read as two materials. |
| 7 | Value hierarchy in context | 8 | Head and smears pop well over the Act 1 brick at better than 3:1; the chain itself sits close to the wall value, which is acceptable for a secondary element. |
| 8 | Style and set consistency | 8 | Same hand, smear shape and colour language as the approved Rapier and Cleaver; the attack_1 smear is narrower and shorter than the Cleaver's but is in family. |
| 9 | Animation | 8 | Exact counts and timings, one smear per light attack held on frame 1, good chain follow-through (attack_1 f3, attack_3 f3 to f4, heavy f5 to f7); heavy f3 to f4 jumps from high-forward to the floor in 60 ms with no arc cue, so the slam is felt only through the ticks. |
| 10 | Originality and world fit | 8 | A plain tavern-brawler morning star that fits the Act 1 mood; no IP resemblance, no text or signature. |

**Overall mean: 7.7 / 10.** No criterion below 6; palette check passed.
**Verdict: does not meet the 8.0 bar.** It is close, and every blocker is a clean-up fix rather than a redraw.

## Fixes (0-based frames)

1. **Pinholes (criterion 5).** Fill the enclosed transparent pixels: attack_1 f1 (95,65); attack_2 f2 (70,45); heavy f4 (66,66). Re-run an enclosed-transparency check against the Shortsword source so only pre-existing body gaps remain.
2. **Heavy f4 belt artefact.** Replace the 3 x 3 outline square at (65-67,65-67) with the belt and tunic pixels from a neighbouring frame (heavy f5 or f6) rather than an outline ring around a hole.
3. **Rigid haft (criteria 6 and 1).** Fix the wooden haft at one constant length, drawn straight, and start the steel chain at the same distance from the hand in every frame. It currently bends in attack_1 f0 and attack_2 f2, and the brown section is longer in attack_1 f0 than in attack_3 f1.
4. **Chain line quality (criterion 4).** Give the chain a consistent link rhythm (for example 2 px light, 1 px dark repeating) and close the broken outline stubs near the hand in heavy f4 at (75,68) and (77,69). Where the chain curves (attack_1 f0, attack_2 f2, attack_2 f3, heavy f5), use even 1-2-3 curve steps.
5. **Heavy f2 ring read (criterion 2).** Make the ring read as motion rather than a halo: break it into two or three tapering arcs that thicken towards the head, or open a gap on the far side behind the hand, while keeping it Straw/Candle with no red. Centre it slightly forward of the head so it does not sit on the crown like a halo.
6. **Heavy f3 to f4 slam cue (criterion 9, optional).** In f4, add 1 to 2 px of downward-angled chain from the hand to the head (the chain is currently flat at hand height), so the head is seen to have come down rather than slid in.
7. **attack_3 f1 rising sweep (criterion 9, optional).** The smear correctly trails below the head, but the head stops at shoulder height and the chain is ruler-straight. Raise the head 3 to 4 px and give the chain 1 px of sag near the hand so the finisher reads as rising and bigger than attack_1, as 5.5 asks of Attack 3.

Fixes 1 to 4 alone would, in my judgement, lift criteria 4, 5 and 6 to 8 and the mean to about 8.0. Fix 5 is what would push criterion 2 higher.
