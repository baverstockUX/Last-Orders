# Critic B: Chain Flail in-hand attack strips (r11)

Asset: `char_newcomer_chain-flail-{attack1,attack2,attack3,heavy}_strip0{4,4,5,8}.png`, 128 x 80 cells, anchor (64,79).
Judged: the weapon, its smears and how it sits with the reused Shortsword body. Read against art bible 4.3, 4.6, 5.4, 5.5 and Appendix A; viewed `chain_flail_4x.png`, `chain_flail_act1_2x.png`, `chain_flail_hit-frames_8x.png` and the 24 x 24 icon; pixels diffed against the Shortsword strips with PIL. Frame numbers are 0-based.

## What the pixels say

- `check.md`: frame counts and frame_ms match 5.5 exactly in all four strips. Every strip has binary alpha (0 and 255 only), no off-palette colours, 16 to 17 colours, and nothing touching the left, right or top cell edges.
- I found no orphan pixels (4-neighbour test) in any frame.
- Weapon colours: the head uses the Pewter/neutral ramp (N1 outline, N4 to N7, an N8 point highlight) with a W6 Straw rim, the handle uses W2 to W4, and the smears are N8/W6/N7 cores. No red anywhere, so it is a player-owned effect per 4.3. The icon uses the same N4 to N7 head and W-ramp handle, so the icon and the in-hand weapon match.
- Heavy frame 2 adds 86 N8 Candle pixels (the head plus the spin ring), so the 5.5 Candle flash is present.
- Weapon head position by frame (bounding box of the pixels added over the Shortsword):
  - attack_1: f0 (45-57, 26-42), f1 (end of arc, ~90, 70), f2 (86-99, 64-76), f3 (80-92, 62-74).
  - attack_3: f0 trailing on the ground behind (29-45, 68-79), f1 (~100, 50), f2 (94-107, 52-64), f3 ground (73-85, 66-79), f4 at the hand (74-85, 57-70).
  - heavy: f0 ground behind (33-45, 68-79), f1 (27-39, 46-58), f2 spin (38-84, 26-38), **f3 raised overhead (48-60, 29-41)**, f4 ground in front (73-90, 67-78), f5 and f6 ground, f7 at the hand (77-88, 56-68).
- attack_3 f0 recolours 373 pixels the two strips share (the arm and torso are repainted to grip the handle behind), far more than any other frame. It looks deliberate, but it is a body edit, not a straight reuse.

## Scores

| # | Criterion | Score | Note |
|:-|:-|:-|:-|
| 1 | Palette discipline | 8 | The ramps are correct for steel and wood, the Straw rim is right for the Newcomer and the smears are Candle/Straw with no red. The single-pixel white spark rays round the heavy f2 head come close to the 4.3 crit starburst language. |
| 2 | Silhouette and readability | 8 | The spiked ball reads at 1x in every frame and the heavy f2 ring reads clearly as a spin. The chain itself is a 1 px line and disappears at 1x, so the weapon reads as "ball floating near hand" in some frames. |
| 3 | Scale, grid and technical fit | 8 | Exact canvas, anchor row, naming and binary alpha; no edge contact; the body is unchanged in height. |
| 4 | Outline and line quality | 7 | The head outline is clean. The chain's curve steps are uneven, and in attack_3 f4 and heavy f7 it forms a rigid upward "^" peak between hand and head that reads as a stiff wire rather than a hanging chain. |
| 5 | Pixel cleanliness | 7 | No orphans or noise, but the 1 px spike tips and the 1 px chain fall under the 5.4 two-pixel cluster minimum. The attack_2 f1 smear has a grey single-pixel-wide tail at its lower end. |
| 6 | Light, form and material | 7 | The head has a top highlight, an N5 underside and a W6 rim on top, which is good. Chain and handle are barely distinguishable as materials, and the 4-tone ball reads as one flat grey blob at 1x. |
| 7 | Value hierarchy in context | 7 | Over Act 1 brick the ball pops and the heavy flash is correctly the brightest element, but the chain sinks into the mortar lines and the link between hand and head is lost. |
| 8 | Style and set consistency | 8 | It matches the rapier and cleaver siblings in detail level, smear treatment (no ink outline on smears) and rim usage. The icon and the in-hand weapon agree. |
| 9 | Animation | 6 | Counts, timings, one smear per swing and planted feet are all exact. The heavy is weak: f3 has the head raised overhead, not landing (it contradicts the brief that the head lands on f3 and f4), then it jumps about 45 px to the ground in one 60 ms frame with no smear. Chain length runs from about 12 px (attack_3 f4) to about 27 px (attack_3 f1), so the weapon appears to stretch. |
| 10 | Originality and world fit | 7 | A plain pewter flail fits a borrowed-gear tavern hero and resembles no IP, but nothing ties it to a Tale or place (no tavern detail, no wear). |

**Overall mean: 7.3 / 10 (73 / 10).**
**Meets the 8.0 bar: No.** No criterion is below 6 and the palette check passes, so the overall mean alone is what fails it. It returns to clean-up.

## Fixes (0-based frames)

1. **heavy f3:** redraw so the head is already coming down in front of the body. Aim for about mid-height ahead of the lead foot (roughly x 70-85, y 45-60), with the chain taut from the hand, so f3 and f4 both read as the landing the brief describes. Alternatively, have gameplay and VFX confirm that no landing hitbox, shake or dust is keyed to f3. As drawn, anything keyed to f3 fires with the head in the air.
2. **heavy f3 to f4:** the 45 px pop with no in-between is the biggest feel problem. Fix 1 covers it. If f3 has to stay raised, add 2 to 3 short N6 speed lines behind the head in f4. A second smear frame would break the 5.4 one-smear rule.
3. **heavy f2:** bring the head's spark rays down to 4 short rays in Candle only, or a 2 px Candle rim, so the flash cannot be mistaken for the Gold/Spark/Candle 8-ray crit starburst (4.3).
4. **attack_3 f4 and heavy f7:** let the chain sag in a U from the hand to the head instead of peaking upward. At rest the head should hang below the hand.
5. **Chain length, all strips:** set one chain length (suggest about 18 to 20 px from the fist to the head centre, matching attack_1 f2) and hold it within 2 px. Only foreshortening on the spin may shorten it. The worst cases are attack_3 f1 (long) and attack_3 f4 (short).
6. **Chain readability, all frames:** put a W6 or N7 highlight pixel on every second link on the lit (upper) side so the chain survives over Act 1 brick at 1x. Consider 2 px links (an alternating 2 x 1 pattern) to meet the cluster minimum.
7. **Head material, all frames:** add one N8 specular cluster of 2 px on the top-left of the ball and a darker N4 lower-right quadrant, so the head reads as a sphere, not a disc.
8. **attack_2 f1 (low priority, unused in play):** close the roughly 4 px gap between the head and the top of the smear, and remove the grey single-pixel-wide tail at the smear's lower end.
9. **attack_3 f0:** have the lead confirm that the 373-pixel body repaint (the arm re-gripped behind) is intended, because the brief says the body is reused unchanged.
10. **Optional, criterion 10:** a small detail would add story, such as a tavern-iron look (a W3 leather wrap tied with a knot at the handle end, or a dented spike).
