# Critic B2: Hedge Witch in-hand strips, round w2 (rapier, cleaver)

I scored these against art-bible Appendix A. The bar is 8.0 overall with no criterion below 6. I calibrated against the passed Newcomer n8 versions (from my w1 notes; I did not reopen the n8 closeups this round) and against her own staff strips. I treated the body pixels as approved rig output and did not score frame timings, as the brief says.

Coordinates are cell-local (128 x 80 cell, x right, y down). Frames are 0-based.

Evidence I used: rapier_4x, cleaver_4x, both hit-frames_8x sheets, rapier_act1_held_2x, closeup/cleaver_heavy_6x_part1 and check.md. I also read the raw strips' pixels: I compared every frame against every other frame for duplicates, searched for isolated pixels and dumped colour maps of the regions I flagged in w1.

## What changed since w1

- **Rapier.** Attack_3 is now its own move. No frame pair across the four strips differs by fewer than 120 px; in w1, attack_3 f0, f2 and f3 were copies of attack_1. The heavy no longer borrows attack frames. Heavy f1 raises the blade straight up, clear of the hood (bbox top y 10). Heavy f2 now reaches x 117, against x 112 for attack_3 f1. The tips stay clear of the cell edge. My w1 fix 1 is done. Fix 2 is half done: the heavy now has its own frames, but the floating cream shard above the guard is still there, moved about 3 px. Fix 3 (a dark steel tone) was not taken: the extended blade is still cream on row 54 and 203,191,184 on row 55.
- **Cleaver.** Heavy f1 now raises the cleaver clear above the hood. Heavy f3 has contact ticks at (76 to 79, 76 to 78) and (94 to 97, 76 to 78). Heavy f5 now differs from f4 by 104 px, so my w1 fix 3 is done. Fix 1 (the dotted blade edges) and fix 2 (the blade merging into the smear on heavy f2, with the Ink bar at row 47, x 77 to 82) are unchanged.

## Rapier: 7.7, does not ship

| # | Criterion | Score | Note |
|:-|:-|:-|:-|
| 1 | Palette | 7.5 | 0 off-palette, 20 colours. The extended blade still has only two tones, cream (244,237,225) on top and 203,191,184 underneath, so it reads as smear-cream rather than steel. This matches the passed Newcomer rapier. Unchanged |
| 2 | Silhouette | 7.5 | Up from 7. The four hit frames now differ in angle: rising (a1 f1), dropping (a2 f1), level with a small star (a3 f1) and level and longest with a large star (heavy f2). The body under them is the same lunge in all four, so the separation is carried by a thin line only |
| 3 | Technical fit | 9 | Binary alpha, correct cells and counts, nothing on the left, right or top edge |
| 4 | Outline | 8 | Clean 1 px Ink above and below the blade (for example heavy f2, rows 53 and 56). The guard loop is tidy |
| 5 | Pixel cleanliness | 7 | No isolated pixels anywhere. The cream shard on heavy f2 is still there, at (91,50) and (87 to 90,51). Nothing outlines its top, and it reads as a broken blade sliver above the guard |
| 6 | Light and form | 7 | No dark tone on the blade. The Candle guard flash and the tip star are correct. Unchanged |
| 7 | Value hierarchy | 8 | On the Act 1 brick the blade and stars read clearly and do not fight her face. The heavy f2 star is the brightest accent, which is correct |
| 8 | Set consistency | 8 | The blade, guard and star match the n8 rapier. Her free hand rests at the satchel. The shorter blade sits better in her smaller frame |
| 9 | Animation | 7.5 | Up from 5. The three lights are distinct lines, and the heavy has its own raise (f1), lunge (f2) and a varied recovery (f3 to f7 differ by 337 to 1047 px between neighbours). It loses points because every hit frame uses the same body lunge, so the heavy does not read as heavier than attack_3 except through blade length and star size. It still has no smear, which is accepted for thrusts, as on n8 |
| 10 | Originality | 7.5 | It fits her look but still adds nothing specific to the Hedge Witch |

**Mean 7.70. It does not ship.** No criterion is below 6, so the 7.7 overall is the only thing blocking. The animation fix took it from 7.4 to 7.7. Palette, cleanliness and form are now holding it under the bar.

Top 3 fixes:
1. **Add a dark steel tone to the blade (palette, light and form).** On every frame with an extended blade, change the inner half of the underside row to a darker palette steel. For example, on heavy f2 change row 55, x 94 to 103 (now 203,191,184) to 106,94,110, the cleaver's dark steel, and keep the outer half light toward the tip. Do the same on a3 f1 row 55, x 91 to 100. The blade then has three tones and separates from the cream smears and the Candle star. This is the cheapest +0.5 to +1 across two criteria.
2. **Remove the heavy f2 shard.** Clear (91,50) and (87 to 90,51), or close them into the guard by turning (87 to 90,50) into Ink so they read as the guard's top bar. Without an outline they read as debris.
3. **Make the heavy hit visibly heavier than attack_3 f1.** The body pixels come from the rig, so do this in the effects: add a short thrust streak (two or three cream and grey dashes behind the tip, for example rows 52 and 56, x 104 to 112) on heavy f2 only, or a 1 px Candle ring around the star at (114,54). Then heavy f2 is the only hit frame with a motion effect, matching the way her staff heavy is the only frame with the big arc.

## Cleaver: 8.2, ships

| # | Criterion | Score | Note |
|:-|:-|:-|:-|
| 1 | Palette | 8.5 | 0 off-palette. Dark, mid and light steel with a warm rim. The Candle flash is on heavy f2 |
| 2 | Silhouette | 8.5 | The broad blade is unmistakable at 1x. The four hit frames are over the shoulder, a rising backhand, a forward chop and an overhead heavy. Heavy f1 now stands clear above the hood, so the wind-up reads |
| 3 | Technical fit | 9 | Binary alpha, correct cells and counts, clean edges |
| 4 | Outline | 8 | Ink-bounded blade and clean smear steps. The hard Ink bar inside the heavy f2 smear is still there (row 47, x 77 to 82), as on the passed n8 heavy. Unchanged |
| 5 | Pixel cleanliness | 7 | The blade edges are still dotted. On a2 f2 the left edge alternates rim and steel singletons at (72,35), (71,37), (71,38) and (75,38), and an Ink-and-Candle seam runs through the blade face at (75,35) to (75,37). No isolated pixels. Unchanged |
| 6 | Light and form | 8 | Three steel tones plus a rim, so the flat face reads. The handle carries wood tones |
| 7 | Value hierarchy | 8 | The heavy smear is the largest bright mass and now stays forward of the hood; the stray grey cluster is gone. The face stays visible |
| 8 | Set consistency | 8 | Shape and proportion match the n8 cleaver |
| 9 | Animation | 8.5 | Up from 8. Each attack has one smear and its own anticipation. The heavy now has a clear overhead raise (f1), contact ticks on landing (f3) and a settle between f4 and f5. One weakness: the ticks sit on the floor (y 76 to 78), 5 px below the blade's lowest pixel (y 71), so the blade hangs over the impact instead of touching it |
| 10 | Originality | 8 | A kitchen cleaver suits a hedge witch |

**Mean 8.15, rounded to 8.2. It ships**, with no criterion below 6.

Top 3 fixes (polish, not blocking):
1. **Make the blade edges solid** on a2 f2 (71 to 75, 35 to 38). Replace the alternating rim and steel singletons with a continuous 1 px rim run down one side, and fill the seam at (75,35) to (75,37) with steel. Apply the same pass to the other frames I listed in w1: a2 f3 (71 to 76, 43 to 49), a3 f4 (72 to 77, 44 to 50) and heavy f1.
2. **Separate the blade from the smear on heavy f2.** Change the Ink bar at row 47, x 77 to 82 to a stepped edge that follows the arc. Alternatively, leave a 1 px dark gap between the smear's inner edge and the flashed blade (rows 48 to 56, x 74 to 86) so the cleaver shape survives the flash.
3. **Tie the heavy f3 contact ticks to the blade.** Either drop the blade 3 to 4 px so its lower edge (now about y 71, x 73 to 86) meets the ticks, or move the ticks up to y 71 to 73, flanking x 72 and x 88. Then the impact reads as the cleaver striking, not as a separate floor effect.
