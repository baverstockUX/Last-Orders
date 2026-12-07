# Critic B: Newcomer Chain Flail in-hand attack strips (r24)

**Overall score: 7.8 / 10. Does not meet the 8.0 ship bar.** No criterion is below 6 and the automated palette check passes (0 off-palette, binary alpha), so this is a clean-up return, not a redraw.

Scope: `char_newcomer_chain-flail-attack1_strip04.png`, `-attack2_strip04.png`, `-attack3_strip05.png`, `-heavy_strip08.png` (128x80 cells, anchor (64,79)). Calibrated against `closeup/rapier_attack_1_6x.png` (passed at about 8.0 to 8.3). Frames below are 0-based; pixel positions are cell-local (x 0 to 127, y 0 to 79).

Reviewed: closeups at 6x, hit-frames at 8x, Act 1 composite at 2x, check.md, raw strips (pixel diff against the Shortsword strips, bounding boxes, isolated-pixel scan, feet-row scan). Bible sections read: 4.3, 4.6, 5.4, 5.5, 8.2, Appendix A.

## What works

- The flail head is a strong, readable shape: a 4-spike star with a lit top, dark underside and a Straw rim on the top spike, consistent with 4.6.1 and 4.6.3.
- Attack strips reuse the Shortsword bodies exactly (diffs of 117 to 144 px per frame are all weapon), so set consistency is high.
- Chain follow-through is good where it curves: attack_1 f3 and attack_2 f3 drape the chain into a hanging hook, attack_2 f2 whips the head overhead. This is the best secondary motion in the in-hand set so far.
- Heavy f1 (the overhead spin halo) is an original, clearly flail-specific read and the strongest frame in the set.
- Timings match 5.5 exactly in all four strips (check.md).

## Rubric scores

| # | Criterion | Score | Notes |
|:-|:-|:-|:-|
| 1 | Palette discipline | 8.0 | Steel uses the Pewter-family ramp (6a5e6e, 988c94, cbbfb8) plus one highlight, haft uses 5c3324 and 85502f, Straw rim on the top spike. No red, as 4.3 requires for player-owned effects. Heavy has no Candle flash on the weapon (5.5 Heavy note), see fix 4. |
| 2 | Silhouette and readability | 7.5 | Head reads at 1x in every frame. The 1 px chain does not: where it runs straight (attack_3 f1 and f2, heavy f2) it reads as a rigid rod, so the weapon looks like a mace on a stick. |
| 3 | Scale, grid and technical fit | 7.0 | Canvas, naming and binary alpha are correct. Heavy f4 floats: the feet end at y=78 (rows 52 to 59 and 69 to 77), only the flail spike at (99,79) touches the feet row. That breaks the (64,79) anchor contract for one frame and will pop at runtime. |
| 4 | Outline and line quality | 8.0 | Ink outline on the head is clean with consistent spike steps. Smears are un-outlined, which matches the Shortsword sibling. The chain carries only a partial Ink edge. |
| 5 | Pixel cleanliness | 8.0 | Weapon pixels are clean apart from single-pixel chain breaks in attack_1 f0 at (34,37) 988c94 and (42,35) cbbfb8. Remaining isolated pixels (for example (65,41) 6a5e6e in most frames) are inherited from the approved Shortsword bodies and are not scored against the flail. |
| 6 | Light, form and material | 8.0 | Head has a believable top-lit steel form. Haft is only 2 tones; the chain is 2 tones with no link structure, so chain and haft are less differentiated than steel and wood should be. |
| 7 | Value hierarchy in context | 7.5 | In the Act 1 composite the head pops well; the chain is lost against the mid-grey brick (attack_1 f0 and the attack_3 lunge frames), so the reach of the weapon, which is its gameplay identity, is hard to read. |
| 8 | Style and set consistency | 8.5 | Bodies, smear style and head proportions sit naturally beside the Shortsword, Rapier and Cleaver. |
| 9 | Animation | 7.0 | Counts and timings exact and the light attacks have clear anticipation. Deductions: heavy f6 and f7 have an identical body and head position (only chain pixels in x 76 to 89, y 61 to 75 differ), so 220 ms of recovery is near-static; heavy f4 has the 1 px hop; attack_3 f1 smear contradicts the pose (see fix 3); heavy f2 smear is a near-copy of attack_1 f1, so the heavy strike does not feel heavier than the first light attack. |
| 10 | Originality and world fit | 8.5 | The spin halo and the hanging-chain recoveries make it its own weapon; no IP resemblance, no text. |

**Mean: 78.0 / 10 = 7.8.**

## Fixes (in priority order)

1. **Heavy f4, re-plant the feet.** Shift the whole body down 1 px so both boots occupy y=79 (currently the lowest boot rows are y=78 at x 52 to 59 and x 69 to 77). If the hop is intended as impact recoil, it needs to be 2 frames with a planted landing, not one 60 ms frame; otherwise plant it. (Criteria 3 and 9.)
2. **Heavy f5 to f7, give the recovery motion.** f6 and f7 currently share the body exactly and the head stays at about (93,72) from f5 to f7. Suggested: f5 head overshoots forward and low (about x 100, y 74), f6 swings back under the hand (about x 88, y 70) with the chain bowed, f7 settles to the current rest. Alternatively take the Shortsword heavy f6 body for f6 so the torso breathes. (Criterion 9.)
3. **Attack_3 f1, redraw the smear to match the lunge.** The chain is straight and horizontal (hand to head along y about 50 to 53, x 70 to 98), but the crescent runs from under the head down to the feet row and its tail merges with the front boot at about x 60 to 75, y 78 to 79. That reads as an underhand uppercut, not a thrust. Replace with a horizontal speed smear behind the head (about x 76 to 96, y 47 to 55, 2 to 3 px thick, tapering towards the hand), keep it clear of y=79 and the boot. (Criteria 2 and 9.)
4. **Heavy f2, make the strike read heavier and add the Candle flash.** The crescent is near-identical to attack_1 f1. Start it higher, from the f1 spin plane (about y 21 to 25), and thicken it by 1 to 2 px at the leading edge so the heavy is visibly the biggest overhead arc. 5.5 requires the weapon to flash Candle on the third heavy frame (index 2): fill the head (about x 88 to 99, y 63 to 75) with Candle for this frame, keeping the Ink outline. (Criteria 1 and 9.)
5. **Chain readability, all strips.** Break the 1 px chain into links: alternate 2 px of 988c94 with 1 px of 6a5e6e and add an Ink edge on the underside (key light from the top, 4.6.1). Prioritise the straight runs where it reads as a rod: attack_3 f1 and f2 (x 72 to 92, y 50 to 54), heavy f2 and f3 (x 78 to 90, y 64 to 70), attack_1 f0 arc (x 34 to 48, y 33 to 40). Consider a 2 px chain on the active frames only. (Criteria 2, 6 and 7.)
6. **Attack_1 f0, remove chain orphans.** (34,37) 988c94 and (42,35) cbbfb8 are single pixels with no same-colour neighbour; join each into a 2 px run along the chain (8.2 clean lines, 5.4 minimum cluster 2 px). (Criterion 5.)
7. **Minor: spike tips on the feet row.** The bottom spike lands on y=79 in attack_1 f2 (x 95), attack_3 f3 (x 85) and f4 (x 90), heavy f2, f3, f5, f6 and f7 (x 93). On uneven floor tiles this will clip. Raise the head 1 px in the rest and recovery frames; keep floor contact only on the heavy impact frame f3. (Criterion 3.)

Fixes 1 to 4 alone should lift criteria 3 and 9 to 8 and the overall to about 8.1; fix 5 is what takes it clearly over the bar.
