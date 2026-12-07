# Critic A: Chain Flail in-hand attack strips (r15)

Scope: chain_flail attack_1, attack_2, attack_3 and heavy, 128 x 80 cells, anchor (64,79). Body poses are reused from the approved Shortsword strips, so this review judges the weapon, its smears and how it sits with the body. The weapon icon is out of scope. Frame numbers are 0-based.

Evidence viewed: closeup/chain_flail_attack_1_6x.png (seen at full resolution), chain_flail_attack_2_6x.png (full resolution), chain_flail_attack_3_6x.png (about 0.93x), chain_flail_heavy_6x.png (about 0.58x, so pixel-level claims about the heavy are less certain), chain_flail_act1_2x.png, check.md. Calibration: closeup/rapier_attack_1_6x.png and closeup/cleaver_heavy_6x.png.

Bible sections applied: 4.3, 4.5, 4.6, 5.4, 5.5, Appendix A.

## Automated check (check.md)

All four strips pass. Frame counts and frame_ms match 5.5 exactly (4/4/5/8; [50,80,80,80], [80,100,90,90,80], [90,90,80,60,60,120,110,110]). Alpha is binary, 16 to 17 colours, 0 off-palette, 0 opaque pixels on the left, right or top cell edges.

## Scores

| # | Criterion | Score | Note |
|:-|:-|:-|:-|
| 1 | Palette discipline | 8 | Master palette only, 0 off-palette; grey steel head, oak grip, Candle/Straw smears with no red (player-owned per 4.3); the heavy frame 2 Candle flash sits on the head as 5.5 asks. |
| 2 | Silhouette and readability | 7 | The spiked head reads clearly as a four-point star at 1x, but the 1 px chain thins out at 50%, and in attack_3 frame 1 the dead-straight chain makes the weapon read as a spear or rod, not a flail. |
| 3 | Scale, grid and technical fit | 8 | Correct canvas, binary alpha, clean edges, anchor held because the bodies are reused; head size stays constant across all frames. |
| 4 | Outline and line quality | 7 | The head has a clean Ink outline, but the chain has no consistent Ink outline and its kinks step unevenly (attack_1 frame 3, attack_2 frame 2, heavy frames 5 and 6). The rapier's 1 px blade, by comparison, steps evenly. |
| 5 | Pixel cleanliness | 7 | No AI artefacts or stray marks, but the Straw tip on the top spike is a lone pixel (5.4 sets a 2 px minimum cluster), and where the chain crosses the forearm and grip (attack_1 frame 1, heavy frame 4) it breaks into 1 px fragments. |
| 6 | Light, form and material | 7 | The head is lit from the middle with a darker ring all round, which reads as pillow shading (4.6 rule 2), not a top key with a darker underside. The rim stops at one spike-tip pixel, where 4.6 rule 3 asks for a rim along the top of the weapon. The chain has no highlight to separate it as a material from the grip. |
| 7 | Value hierarchy in context | 7 | In the Act 1 composite the head pops, but the grey chain sits close in value to the mid-grey cellar brick and nearly disappears. The rapier blade, with its Straw top line, holds up better against the same wall. |
| 8 | Style and set consistency | 8 | Body reuse is seamless, weapon scale matches the cleaver and rapier, and the smears use the same Candle/Straw crescent language, including the grey lead-in seen on the cleaver heavy. |
| 9 | Animation | 7 | Timings are exact and the recovery frames show real follow-through (the chain droops and trails in attack_1 frame 3, attack_3 frames 3 and 4, heavy frames 5 to 7). Against that: attack_3 frame 1 holds a rigid chain on the smear frame, and heavy frame 4 is meant to bring the head down in front, but it lands at hip height on a straight horizontal chain, which reads as a jab, not an overhead coming down. |
| 10 | Originality and world fit | 7 | A competent, believable tavern-cellar flail with no IP resemblance and no text, but also no detail that ties it to a Tale or character (compare the cleaver's kitchen identity). |

**Overall mean: 7.3 / 10 (73 out of 100). Does not meet the 8.0 bar.**

What works: the weapon reads in every frame, the timings are exact, the smears match the set's language, the heavy frame 2 spin ring is a clear separate path-trace device with the Candle flash on the head, and the recovery frames have better follow-through than either sibling set. The shortfalls are almost all at pixel level, on the chain and the head shading. The fixes below are cheap.

## Fixes (0-based frames)

1. **Chain outline and rim (all strips, every frame where the chain shows).** Draw the chain as a 1 px light line (Pewter/Bone) with an Ink line on its lower or outer side, and alternate the tones every 2 px so it reads as links, not wire. Add Straw (W6) highlight pixels on the upper edge wherever the chain runs roughly horizontally. This is the main fix for criteria 2, 4, 6 and 7.
2. **Head shading (all frames).** Re-shade the ball top-lit: highlight on the upper half, mid-tone across the middle, darkest tone on the lower third and lower spike. Drop the dark ring around a light centre. Turn the Straw rim into a 2 px run along the upper-left and upper-right of the ball, not just the single spike-tip pixel.
3. **attack_3 frame 1 (smear frame, held in play).** Give the chain a slight sag or a 1 px wave towards the head so it reads as flung and taut, not a rod. Lengthen the Straw speed lines under it so they read as a smear and not stray lines; match the length the shortsword lunge smear covers.
4. **attack_1 frame 1 (smear frame, held in play).** Start the smear crescent 2 to 3 px further right, so its grey lead-in no longer meets the top of the hero's hair. As drawn, the arc and the head outline merge at 1x.
5. **heavy frame 4.** Bring the head down to about shin height in front of the lead foot, with the chain curving down from the hand, so frames 3 and 4 read as head up, then head down. Optionally add a 2 px Ink dust tick under the head. Do not add a second smear: frame 2 is the smear.
6. **Chain over the body (attack_1 frame 1, heavy frames 4 and 6).** Where the chain crosses the forearm or grip, either route it cleanly over the arm with its own Ink line or hide it behind the hand. Remove the 1 px fragments.
7. **Lone Straw spike pixel (every frame with the top spike visible).** Fold it into the 2 px rim run from fix 2, or replace it with the head's highlight grey.

Re-run check.md after the fixes. The colour count will probably rise by 1 to 2 if a chain tone is added; it must stay on the master palette.

## Confidence

The attack_1 and attack_2 close-ups were seen at full resolution, so notes 1 and 4 to 6 are firm for those strips. The heavy close-up was downscaled to about 0.58x, so the heavy-specific pixel claims (chain outline in frames 5 and 6, fragments in frames 4 and 6) should be confirmed on the 6x file at 1:1 before the fixes go out.
