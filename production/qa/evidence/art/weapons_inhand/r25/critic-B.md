# Critic B: Chain Flail in-hand attack strips (r25)

**Overall: 8.0 / 10** (mean of 10 criteria, 80 / 10). Passes the 8.0 bar narrowly; no criterion below 6; automated palette check passed (check.md: 16 to 17 colours, 0 off-palette, binary alpha, no edge contact).

Scope: `char_newcomer_chain-flail-attack1_strip04.png`, `-attack2_strip04.png`, `-attack3_strip05.png`, `-heavy_strip08.png`. Pixels inside the body that match an approved Shortsword frame were not scored. Calibrated against `closeup/rapier_attack_1_6x.png` and `closeup/cleaver_heavy_6x_part1.png` (both passed at about 8.0 to 8.3).

Method: each flail frame was diffed in Python against its nearest Shortsword frame to isolate the weapon pixels (about 110 to 300 px per frame), then checked for colours, isolated pixels and bounding boxes. Frame numbers below are 0-based; positions are cell-local (x, y) in the 128 x 80 cell.

## Rubric

| # | Criterion | Score | Notes |
|:-|:-|:-:|:-|
| 1 | Palette discipline | 8.5 | The weapon uses one steel ramp (6a5e6e, 988c94, cbbfb8, highlight f4ede1), the wood grip ramp (5c3324, 85502f) and Ink. The Straw f2cf8c spike tip doubles as the Newcomer rim, per 4.6.3. No accent ramp is added and nothing is red, so it follows 4.3 for a player-owned effect. |
| 2 | Silhouette and readability | 8 | The spiked four-point head is the dominant trait and reads at 1x in the Act 1 composite. The chain is 1 px, like the rapier blade, and it holds up. Attack_2 f0, attack_3 f0 and heavy f0 all park the head low behind the back foot, so at 1x the three wind-ups look nearly the same. |
| 3 | Scale, grid and technical fit | 8.5 | Canvas, anchor, naming, alpha and frame counts are exact. Heavy f4 has a body that matches no approved Shortsword frame: 382 px differ from Shortsword heavy f5 in the x < 78 region. The cleaver's heavy f4 does the same, so it is probably a shared in-between, but its provenance should be confirmed (fix 5). |
| 4 | Outline and line quality | 7.5 | The head has a clean Ink outline and its spikes step consistently. The chain has no outline, which is acceptable and matches the rapier, but its stair runs are uneven in curved poses (attack_2 f2 S-curve, x 58 to 82, y 17 to 56), and the grip-to-chain joins break the run rhythm. |
| 5 | Pixel cleanliness | 7.5 | Some single pixels that are not chain links sit at the grip and chain joins (list in fix 3). Alternating 988c94 and 6a5e6e chain pixels are intended link texture and are not counted. There are no AI artefacts and no banding. |
| 6 | Light, form and material | 8 | The steel uses 3 tones plus a highlight with a lit top, and the spike tip carries the Straw rim. Wood and steel are distinct. The head shading is slightly symmetrical (close to a pillow) on attack_1 f2 and heavy f5. |
| 7 | Value hierarchy in context | 8 | In `chain_flail_act1_2x.png` the head and smears pop well over the brick. The 6a5e6e chain links sink into the darker brick mortar on horizontal runs such as attack_3 f2. |
| 8 | Style and set consistency | 8 | Detail level, ramps and smear style match the rapier and cleaver. The heavy follows the cleaver's body retiming: overhead at f1, lunge with smear at f2, lunge held at f3. |
| 9 | Animation | 8 | Counts and timings are exact. The chain gives real follow-through: the S-curve at attack_2 f2, the head settling over heavy f5 to f7 and the drag at recovery. That is better weight than the rapier. Three faults: heavy has two smear frames (the f1 halo ring and the f2 arc), against "exactly one smear frame" in 5.4; the head does not flash Candle on heavy f2 the way the cleaver blade does; and the attack_3 f1 smear trails the wrong way (fix 4). |
| 10 | Originality and world fit | 8 | A plain tavern-brawl flail with a wooden grip that fits the Act 1 mood. No IP resemblance and no text. It adds no story detail. |

## Fixes (numbered, most important first)

1. **Heavy f2: flash the head Candle.** The 5.5 rule is "weapon flashes Candle on frame 3", and the cleaver does it: 176 f4ede1 plus 101 cbbfb8 weapon pixels on its heavy f2. The flail head region (x 84 to 99, y 64 to 79) is still ordinary steel (19 x 988c94, 17 x 6a5e6e, 15 x cbbfb8). Step the head and chain up one tone: 6a5e6e to cbbfb8, 988c94 and cbbfb8 to f4ede1. Keep the Ink outline so the head still separates from the smear.
2. **Heavy f1: one smear per swing.** The halo ring (about x 39 to 88, y 21 to 35) is a second smear in the same swing as the f2 arc. Either break it into a short 2 or 3 segment trail behind the head (about a third of the ellipse, on the right side next to the head at about x 75 to 88), or get art-director sign-off for it as a wind-up spin tell, an exception to 5.4. As drawn it reads well as a tell, so this is a rule issue and not an ugliness issue.
3. **Clean the grip and chain-join singles.** Merge each into a 2 px cluster or remove it: attack_1 f0 (34,37) 988c94, (42,35) cbbfb8, (48,38) d9a066, (49,38) 5c3324; attack_2 f2 (72,35) and (75,38) 5c3324, (76,39) d9a066, (80,44) 85502f, (81,44) 6a5e6e, (81,45) 988c94; attack_3 f0 (53,65) d9a066, (54,65) 5c3324, (54,66) f2cf8c, (59,63) 85502f, (60,61) 6a5e6e, (60,62) 988c94; heavy f1 (54,32), (54,33), (55,32), (55,33) (a 2 x 2 of four different colours at the grip), (61,31) f4ede1, (62,31) 5c3324, (65,29) 5c3324. The grip end should be one 2 px wood cluster with one Straw cap, the same in every frame, so it does not boil.
4. **Attack_3 f1: smear direction.** The crescent (about x 98 to 111, y 54 to 74) hangs below and to the right of the head, which reads as a downward chop away from the body. Frame 0 has the head low behind (x 29 to 45). For a rising forward throw the trail should sweep back and down from the head towards the hand and chain (about x 88 to 100, y 58 to 72), so it sits under the chain and not beyond the head.
5. **Heavy f4: confirm the body source.** The body differs from every approved Shortsword frame (nearest is Shortsword heavy f5, 382 px apart in x < 78). If it is the cleaver's shared in-between, note that in the strip's provenance. If not, it needs its own body review, because body pixels are only exempt when they come from approved frames.
6. **Readability of the wind-ups (optional).** Move the attack_2 f0 head a few pixels higher or further out than the attack_3 f0 and heavy f0 heads (all currently near x 28 to 45, y 55 to 70), so the three tells differ at 1x.
7. **Chain on dark brick (optional).** On long horizontal runs (attack_3 f2, x 59 to 85, y about 56; attack_3 f1 likewise), swap the 6a5e6e links for 988c94 so no link drops below the mortar value. Keep the alternation with cbbfb8 so the links still read.

Fixes 1 to 4 would move criteria 5 and 9 to about 8.5 and put the overall at about 8.3.
