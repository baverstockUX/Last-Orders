# Critic B: Newcomer Chain Flail in-hand attack strips (r17)

Scope: `char_newcomer_chain-flail-attack1_strip04.png`, `-attack2_strip04.png`, `-attack3_strip05.png`, `-heavy_strip08.png`. 128x80 cells, anchor (64,79). Body poses are the approved Shortsword poses; judged here are the weapon, its smears and how it sits with the body. Frame numbers are 0-based. The weapon icon is out of scope.

Evidence used: 6x close-ups for attack_1, attack_2, attack_3 and heavy (both parts); `chain_flail_act1_2x.png` for the in-context read; `check.md`; calibration against `rapier_attack_1_6x.png` and `cleaver_heavy_6x.png`; plus my own pixel dumps of the raw strips (isolated-pixel scan, feet-row use, and pixel maps of heavy frames 2 and 5).

## Automated check (from check.md, confirmed)

All four strips: correct frame counts and frame_ms (4/4/5/8; 50-80-80-80, 80-100-90-90-80, 90-90-80-60-60-120-110-110), binary alpha, 16 to 17 colours, 0 off-palette, 0 opaque pixels on the left, right or top edges. My scan found no fully isolated pixels in any frame.

## Scores (Appendix A)

| # | Criterion | Score | Note |
|:-|:-|:-:|:-|
| 1 | Palette discipline | 8 | 0 off-palette. Steel head on a grey ramp with a Straw or Candle top-spike highlight, wood haft on browns, smears and ring in Straw/Candle, so no red on a player-owned effect. One problem: the smears in attack_1 f1 and attack_2 f1 and the ring tail in heavy f2 fade into Pewter grey, so one smear mixes two ramps where the siblings use one. |
| 2 | Silhouette and readability | 8 | The spiked star head reads as a flail at 1x and in the Act 1 composite, and each attack's action is clear. The 1 px chain goes rigid and straight in many frames (attack_1 f1-2, attack_3 f1-2, heavy f1, f3, f4), which at 1x reads more like a mace on a pole than a flail. |
| 3 | Scale, grid and technical fit | 7 | Canvas, frame counts, binary alpha and edges are correct. Heavy f5: the chain leaves the haft, has a gap at y77, then reappears as loose 1 px stubs on y78-79 at x81-83 before it reaches the head. That is the chain clipping through the floor line. The head's lower spike also splits at y77-79 with an ink pixel inside it. |
| 4 | Outline and line quality | 7 | The head outline is clean and consistent. The drooping-chain curves (attack_1 f3, attack_2 f2-3, attack_3 f3-4, heavy f6-7) step well. The smear start and end tails taper through grey rather than finishing on a clean curve step, so they look soft beside the hard-ended Shortsword and Cleaver crescents. |
| 5 | Pixel cleanliness | 7 | No orphans and no AI artefacts. Problems: the broken chain and spike in heavy f5 (see 3). Attack_3 f1 has two detached 1 px Straw/Candle streaks under the chain, at about rows 42 and 44, which break the 2 px minimum cluster and read as stray lines. The heavy f2 ring band is 1 px in places and 2 px in others with no clear rule. |
| 6 | Light, form and material | 7 | The head has a top key (bright upper spike, darker underside) in 3 tones plus a highlight, and the haft has its own wood ramp. The chain is a flat 2-tone grey with no Straw rim, and the haft has no rim on its top edge. 4.6.3 asks for a rim on the top of the weapon; the Rapier and Cleaver carry one. |
| 7 | Value hierarchy in context | 8 | In the Act 1 composite the head, the smears and the heavy ring pop clearly off the brick. The grey chain sits close in value to the wall mortar and largely disappears at 1x. That is acceptable for a secondary element, but the line of the attack is partly lost. |
| 8 | Style and set consistency | 7 | Same approach as the approved siblings (baked weapon, Straw/Candle smear), but the attack smears are thinner and shorter than the Shortsword and Cleaver crescents and end in grey. The heavy f2 spin ring mixes three devices in one effect: a Straw ellipse, a white near-side band and a grey comet tail. The siblings' smears are a single crescent. |
| 9 | Animation | 7 | Counts and timings are exact, and the smear is on the held frame in each strip (attack_1/2/3 f1, heavy f2 with a Candle-white head). The chain physics are weak. A flail cannot be thrust, yet attack_3 f1-2 jabs the head out on a taut straight chain like a spear. Heavy f3 to f4 teleports the head from overhead to the floor in 60 ms, with no arc, trail or impact cue, so the slam reads as a cut. In heavy f4 the chain lies flat along the floor from a waist-height hand. |
| 10 | Originality and world fit | 7 | A spiked-ball flail with a wooden haft fits the tavern-adventurer tone and resembles no IP, but it is generic: there is no worn haft wrap, tavern-made detail or other story touch. |

**Overall mean: 7.3 / 10.** No criterion is below 6 and the palette check passes, but the score is **below the 8.0 ship bar**, so this set returns to clean-up.

Compared with calibration: the Cleaver heavy f2 smear is one solid Straw/Candle crescent anchored to the blade, and the Rapier's weapon has a rim on its top edge and line quality to match the body. The flail is close on palette and readability but falls short of both on effect finish, chain rendering and motion logic.

## Fixes (0-based frames)

1. **heavy f5**: redraw the chain from the haft end to the head so it is continuous and sits on or above y79, not dipping below it (remove the gap at y77 and the stubs at x81-83, y78-79). Close the split lower spike on the head (x90-93, y77-79) into one 2 px tip with no interior ink pixel.
2. **heavy f3 to f4**: give the slam a read. Either add an arc to f3 (head higher and further back so f4 has a visible fall) or add a short downward Straw tick or dust contact at the head in f4. Then rest the chain in f4 as a sagging curve from the hand to the head, not a flat floor line. Keep a single smear frame per 5.4: a contact accent is not a second smear.
3. **heavy f2**: unify the ring into one device. Drop the grey comet tail at the left (x36-45, y25-31), keep the Straw back band and Candle near band, and make the band width consistent (2 px near side, 1 px far side is a fine rule; apply it everywhere).
4. **attack_1 f1, attack_2 f1**: finish the smears in Straw/Candle only, with a clean pointed end (no Pewter fade), and thicken the body of the crescent to roughly the Shortsword's 3 to 4 px so it matches the siblings.
5. **attack_3 f1**: remove the two detached 1 px speed streaks under the chain, or merge them into one 2 px smear band that hugs the chain. Consider giving f1-2 a slight sag or a wave in the chain so the attack reads as a whip-throw rather than a spear jab.
6. **attack_1 f1-2, attack_3 f2, heavy f1, f3**: add 1 to 2 px of sag or a link kink in the chain near the head, so it reads as chain under tension rather than a rod.
7. **All frames**: add a Straw W6 rim on the top edge of the haft and the upper side of the chain where it faces the key light (4.6.3), and give the chain a 3-tone link pattern (light, mid, ink alternating every 2 px) so it holds its value against Act 1 brick.
8. **Optional (criterion 10)**: one story detail on the haft, for example a 2 px leather wrap band or a tavern-style iron collar.

attack_2 is unused in play, so its fixes are low priority beyond fix 4.
