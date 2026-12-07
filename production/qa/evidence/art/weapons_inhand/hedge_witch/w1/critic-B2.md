# Critic B2: Hedge Witch in-hand strips, round w1 (rapier, cleaver)

Scored against art-bible Appendix A (ship at an overall 8.0 or better, no criterion below 6), calibrated against the passed Newcomer n8 rapier and cleaver closeups and her own staff strips. Body pixels are treated as approved rig output; scores cover the weapon, the smear, the effects and how they sit with her body. Frame timings are not scored, per the brief.

Coordinates are cell-local (128 x 80 cell, x right, y down), frames 0-based.

Evidence used: rapier_4x, cleaver_4x, both hit-frames_8x sheets, check.md, the n8 rapier attack_1 and cleaver heavy part1 closeups, and a pixel read of the raw strips (colour sets, isolated pixels, frame-to-frame diffs). I did not open the Act 1 composites or her w1 closeups, so value hierarchy is judged on the dark evidence background only.

## Rapier: 7.4, does not ship

| # | Criterion | Score | Note |
|:-|:-|:-|:-|
| 1 | Palette | 7.5 | 0 off-palette. The blade has only two tones (244,237,225 top, 203,191,184 underside) and no dark steel, so it reads as cream from the smear family, not steel. This matches the passed Newcomer rapier |
| 2 | Silhouette | 7 | The thin blade reads at 1x, but all four hit frames (attack_1 f1, attack_2 f1, attack_3 f1, heavy f2) are the same lunge silhouette. Only attack_2's downward blade angle separates them |
| 3 | Technical fit | 9 | Binary alpha, 128 x 80 cells, correct frame counts, nothing on the cell edges |
| 4 | Outline | 8 | Clean 1 px Ink above and below the blade (rows 53 and 56, x 91 to 112). The swept guard loop is tidy |
| 5 | Pixel cleanliness | 7 | There is a detached, unoutlined cream shard above the guard on heavy f2 (see fix 2). Small hilt singletons repeat across frames (for example attack_1 f0 (46,59) steel) |
| 6 | Light and form | 7 | No dark tone on the blade. The guard flashes Candle correctly on heavy f2, but the steel itself has no form |
| 7 | Value hierarchy | 8 | The bright blade pops clearly against the dark background |
| 8 | Set consistency | 7.5 | The blade and guard match the Newcomer rapier. Her free hand rests at the satchel as briefed |
| 9 | Animation | 5 | **Below the 6 floor.** Attack_3 duplicates attack_1: frames 0, 2 and 3 are pixel-identical and frame 1 differs by only 5 px (the tip star). The bible (5.5) makes attack 3 the lunge with the biggest arc of the combo. The heavy borrows attack_1 frames too: heavy f3 and f4 = attack_1 f2, heavy f5 = attack_1 f3, heavy f6 = attack_2 f3, and the heavy hit frame f2 differs from attack_1 f1 by 30 px. Her staff strips have no duplicated frames. Attacks 1 to 3 have no smear, which matches the passed Newcomer thrusts and is accepted |
| 10 | Originality | 7.5 | It fits her look but adds nothing specific to the Hedge Witch |

**Mean 7.35, rounded to 7.4. It does not ship**, on the overall and on the animation floor.

Top 3 fixes:
1. **Give attack_3 its own poses.** Make it a deeper lunge or a cut so it is the biggest move of the combo. Right now frames 0, 2 and 3 are copies of attack_1 and frame 1 differs only by the tip star at about (108 to 112, 53 to 56). At minimum, push the f1 lunge 4 to 6 px further forward and extend the blade, and give f0 a distinct wind-up that is 2 to 4 px more exaggerated than attack_1 f0.
2. **Clean up and differentiate the heavy hit frame, f2.** Remove the floating cream shard at (84 to 87, 51) and (88, 50); it has no outline and reads as a broken blade fragment. Then make the heavy hit visibly heavier than attack_1 f1 (it currently differs by 30 px): a longer extension, a lower stance, or a vertical-to-horizontal blade path from f1's raised guard. Also stop reusing attack frames for heavy f3 to f6.
3. **Add a dark steel tone to the blade.** Change part of the underside row (row 55, x 91 to 108, currently 203,191,184) to a darker palette steel, such as the 106,94,110 the cleaver uses, toward the hilt. This gives three tones and separates the blade from the cream smears and the Candle tip star. The change applies to every frame with an extended blade.

## Cleaver: 8.1, ships

| # | Criterion | Score | Note |
|:-|:-|:-|:-|
| 1 | Palette | 8.5 | 0 off-palette. The blade uses dark, mid and light steel with a warm rim on the edge. The Candle flash is on heavy f2, as in the n8 calibration |
| 2 | Silhouette | 8.5 | The broad rectangular blade is unmistakable at 1x. Each hit frame has its own arc: over the shoulder (a1), a rising backhand (a2), a forward chop (a3) and an overhead heavy |
| 3 | Technical fit | 9 | Binary alpha, correct cells and counts, clean edges |
| 4 | Outline | 8 | Ink-bounded blade and clean smear steps. On heavy f2 the blade's top Ink edge sits inside the smear as a hard bar (row 47, x 77 to 82), as on the passed Newcomer heavy |
| 5 | Pixel cleanliness | 7 | The blade edges alternate rim and steel single pixels in a dotted pattern: attack_2 f2 (71,37), (71,38), (72,35), (75,37), (75,38); attack_2 f3 (72,45), (72,46), (73,43), (76,45), (76,46), (71,48), (71,49); heavy f1 (47 to 50, 31 to 35); attack_3 f4 (72 to 77, 44 to 50) |
| 6 | Light and form | 8 | Three steel tones plus a rim. The flat face reads as a cleaver. The handle carries wood tones |
| 7 | Value hierarchy | 8 | The bright blade and smear lead the eye. The heavy smear is the largest bright mass and sits over the hood without hiding the face |
| 8 | Set consistency | 8 | Blade shape and proportions match the n8 cleaver |
| 9 | Animation | 8 | One smear per swing. Each attack has a distinct anticipation (the blade drawn back low on a2 f0 and a3 f0, raised overhead on heavy f1). Heavy f4 and f5 are identical, which is acceptable as a recovery hold |
| 10 | Originality | 8 | A kitchen cleaver suits a hedge witch better than the rapier does |

**Mean 8.10. It ships**, with no criterion below 6.

Top 3 fixes (polish, not blocking):
1. **Make the blade-edge clusters solid.** Replace the alternating rim and steel singletons with 2 px runs at attack_2 f2 (71 to 75, 35 to 38), attack_2 f3 (71 to 76, 43 to 49), attack_3 f4 (72 to 77, 44 to 50) and heavy f1 (47 to 50, 31 to 35). Run the rim along one side as a continuous line.
2. **Separate the blade from the smear on heavy f2.** At x 74 to 86, y 47 to 55 the flashed blade and the smear merge into one cream mass. Keep the Candle flash but break the Ink bar at row 47, x 77 to 82 into a stepped edge that follows the arc. Alternatively, keep a 1 px dark gap between the smear's inner edge and the blade so the blade shape survives the flash.
3. **Give heavy f4 to f5 a small change** so the hold does not read as a stalled frame. For example, drop the blade 1 px at (72 to 84, 59 to 70) on f5 for settle, or show the free hand moving back to the satchel.
