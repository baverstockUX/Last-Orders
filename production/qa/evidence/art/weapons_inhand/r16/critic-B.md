# Critic B: Newcomer Chain Flail in-hand attack strips (r16)

Assets: `char_newcomer_chain-flail-attack1_strip04.png`, `-attack2_strip04.png`, `-attack3_strip05.png`, `-heavy_strip08.png` (128x80 cells, anchor (64,79)).
Judged from the 6x close-ups (`r16/closeup/chain_flail_*_6x.png`), the Act 1 composite (`r16/chain_flail_act1_2x.png`), `r16/check.md`, and a PIL diff of each flail frame against the matching Shortsword frame. Calibrated against `rapier_heavy_6x.png` and `cleaver_attack_1_6x.png`.
Art bible sections used: 4.3, 4.5, 4.6, 5.4, 5.5, Appendix A.

## Automated check
All four strips pass: frame counts 4/4/5/8, frame_ms exactly as 5.5, binary alpha, 16 or 17 colours, 0 off-palette, 0 opaque pixels on the left, right or top edge. The PIL diff confirms only the weapon, grip and smear pixels change; the body is the approved Shortsword body.

## Scores

| # | Criterion | Score | Note |
|:-|:-|:-|:-|
| 1 | Palette discipline | 8 | Steel head and chain on one grey ramp, leather grip on brown, Straw rim on the hand; smears and the ring are Straw/Candle with no red, as 4.3 asks for player effects. |
| 2 | Silhouette and readability | 8 | The 4-spike head reads at 1x in every frame and in the Act 1 composite; the 1px chain is the weak part and in attack_3 frames 1 and 2 the weapon reads as a stiff pole, not a flail. |
| 3 | Scale, grid and technical fit | 9 | Exact canvas, anchor, naming and binary alpha, no edge contact; head size sits well against the cleaver and rapier. |
| 4 | Outline and line quality | 7 | The head outline is clean, but the chain's Ink flanks staircase unevenly and the hard angular kinks in attack_1 frames 0 and 3 read as hinges, not links; the heavy ring has no consistent edge treatment. |
| 5 | Pixel cleanliness | 7 | No AI artefacts, but attack_3 frame 1 has two 1px speed lines under the chain (below the 2px cluster rule in 5.4) and heavy frame 2 has a dark Ink band crossing the inside of the ring that muddies the hold frame. |
| 6 | Light, form and material | 7 | Top-down key holds (upper facets light, under-facets dark), but the head uses 3 steel tones with no highlight step and no Straw rim along the top of the weapon as 4.6.3 asks; chain and head share one value, so they do not read as separate parts. |
| 7 | Value hierarchy in context | 8 | The head pops against Act 1 brick well above 3:1; the pale chain thins out at 1x but the eye still lands on the head first. |
| 8 | Style and set consistency | 8 | Grip placement, smear language (Candle core, Straw edge, steel-tone tail) and head scale match the rapier and cleaver; the heavy ring is a new device but is drawn in the same colours and step size. |
| 9 | Animation | 7 | Counts and timings are exact and the held smear frames are correct (attack_1/2/3 frame 1, heavy frame 2 with the Candle flash); recovery droop in heavy frames 5 to 7 is good follow-through, but the chain acts rigid in attack_1 frames 0 and 2 and attack_3 frames 1 and 2, and the heavy frame 3 to 4 slam has no arc or impact cue, so the finish lacks weight. |
| 10 | Originality and world fit | 7 | A competent, generic spiked flail; nothing on it (grip wrap, a tavern-made detail, a scuffed head) hints at the Newcomer or a Tale. |

**Overall mean: 7.6 / 10.** No criterion below 6, palette check passed, but the overall is **below the 8.0 bar. Does not ship; return to clean-up.**

For reference, the cleaver and rapier close-ups earn their 8s on material separation (blade highlight plus rim) and on weapons that keep their mass between frames. The flail is close on scale, palette and set language; it falls short on chain behaviour, the weapon highlight and rim, and the two hold-frame cleanliness points.

## Fixes (0-based frame numbers)

1. **attack_1 frame 0 and frame 3 (and the matching attack_2 frames):** replace the sharp single-pixel kinks in the chain with a 2 to 3 step sag curve so it reads as links under gravity. Keep the head lagging behind the hand in frame 0.
2. **attack_1 frame 2, attack_2 frame 2:** put a slight downward bow in the chain, or let the head trail below the hand line. A dead-straight horizontal chain after the smear reads as a rod.
3. **attack_3 frames 1 and 2:** keep the chain taut in frame 1 if the lunge throws the head out, but remove the two detached 1px speed lines under it. Use a 2px Straw/Candle streak attached to the head, or no smear, matching the Shortsword thrust. In frame 2 start the sag so the recovery has a visible change of state.
4. **heavy frame 2 (held, Candle flash):** clear the Ink band crossing the inside of the ring so the interior shows background. Draw the chain from hand to head as one clean line in the Candle flash colour, and give the ring's flat-cut left tail a tapered 2-step end.
5. **heavy frames 3 and 4:** add a short arc (or 2 to 3 px of Straw trail) on frame 4 tracing the head's descent, plus a chain that bows behind the head, so the downswing has weight. If the team wants to keep the "one smear per swing" rule from 5.4 with the ring as the only smear, at least exaggerate frame 3 by 2 to 4 px higher and further back (5.4 anticipation rule) so the drop reads.
6. **All frames, head:** add a 1 to 2 px highlight step on the upper-left spike and top facet, and a Straw W6 rim along the top edge of the head (4.6.3, "top of weapon"). Put the chain one step darker than the head's mid-tone so head and chain separate.
7. **All frames, chain:** alternate link pixels in a regular 2-tone rhythm (mid, dark) at 2px intervals so the chain reads as links, not a grey wire. Keep it 1px wide to match the rapier blade.
8. **Optional, criterion 10:** one tavern detail that tells a story, such as a leather-wrapped grip or a single dented spike, held consistently in every frame.

Fixes 1 to 6 should lift criteria 4, 5, 6 and 9 to 8, which takes the mean above 8.0.
