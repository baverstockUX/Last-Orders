# Critic B2: Hedge Witch in-hand strips, round w3 (rapier)

The brief asks for the rapier only. The cleaver passed in w2 and I have not scored it again. The bar is 8.0 overall. I calibrated against the passed Newcomer n8 rapier (closeup/rapier_attack_1_6x, reopened this round) and her own staff strips. I treated the body pixels as approved rig output and did not score frame timings, as the brief says.

Coordinates are cell-local (128 x 80 cell, x right, y down). Frames are 0-based.

Evidence I used: rapier_4x, rapier_hit-frames_8x, rapier_act1_held_2x, closeup/rapier_heavy_6x_part1, check.md and the n8 rapier attack_1 closeup. I also read the raw strips' pixels: per-frame counts and extents of each steel tone, colour maps of every hit frame plus a3 f2, heavy f0, f1 and f3, an isolated-pixel search and a frame-against-frame difference count.

Tone key used below: W = 244,237,225 (cream), l = 203,191,184, m = 152,140,148, d = 106,94,110 (dark steel), c = 242,207,140 (warm rim), # = Ink.

## What changed since w2

- **Dark steel tone (my w2 fix 1): half done.** The dark steel d now appears on every frame where the blade is travelling or at rest: the underside of the blade is d on the inner half and m on the outer half, under a warm rim c on top. For example, a3 f2 row 56, x 87 to 94 is d and row 55, x 95 to 102 is m; heavy f3 row 56, x 90 to 97 is d and x 98 to 105 is m. Heavy f1 (the raise) runs c, m and d down the blade from y 10 to y 39. These frames now read as steel and have form. **The four hit frames did not get it.** On a1 f1, a2 f1, a3 f1 and heavy f2 the blade is still cream W on top and l underneath, with no d or m at all (heavy f2 row 55, x 94 to 109 is all l; a3 f1 row 55, x 91 to 106 is all l). Those are the frames the game holds through the active window, so they are the frames the player sees longest. The n8 hit frames use the same cream flash, so this is not off-model, but the change did not land where I asked for it.
- **Heavy f2 shard (my w2 fix 2): done.** (91,50) and (87 to 90,51) are now empty. No isolated pixels anywhere in the four strips. One side effect: the guard's top pixel at (91,52) lost its Ink cap with the shard, so it is cream with nothing above it. On a3 f1 the matching pixel (88,52) is capped at (88,51).
- **Heavier heavy (my w2 fix 3): not taken.** Heavy f2 still differs from a3 f1 only by 5 px of reach (bbox right x 117 against x 112) and a larger star (x 114, rows 51 to 57). There is no thrust streak or other motion effect.
- Nothing else moved. The closest frame pair is still a2 f0 against a3 f3 at 120 px.

## Rapier: 7.9, does not ship

| # | Criterion | Score | Note |
|:-|:-|:-|:-|
| 1 | Palette | 8 | Up from 7.5. 0 off-palette, 20 colours. Travel and rest frames now carry rim, mid and dark steel. The hit frames stay two-tone cream, the same as the passed n8 rapier |
| 2 | Silhouette | 7.5 | Unchanged. The four hit frames differ in blade angle and star size, but the body is the same lunge in all four (rig output, so I did not mark the body down; the weapon has to carry the difference and only a thin line does) |
| 3 | Technical fit | 9 | Binary alpha, correct cells and counts, nothing on the left, right or top edge. Heavy f1 tip at y 10 is clear of the top |
| 4 | Outline | 8 | Clean 1 px Ink above and below every blade. One uncapped guard pixel at (91,52) on heavy f2 |
| 5 | Pixel cleanliness | 8 | Up from 7. The shard is gone and there are no isolated pixels. One small blob: on heavy f0 a 2 x 2 steel chip sits in front of the hand at (69 to 70, 58 to 59) inside an Ink box (67 to 72, 57 to 60), while the blade points the other way (x 42 to 52, rows 61 to 64). At 1x it reads as a stray grey speck at her belt |
| 6 | Light and form | 7.5 | Up from 7. The travel frames now have a lit top, mid and shadowed inner underside, which is correct. The held hit frames are still flat cream, so the form is weakest where it is seen longest |
| 7 | Value hierarchy | 8 | On the Act 1 brick the four held blades and stars read clearly and do not fight her face. The heavy f2 star stays the brightest accent |
| 8 | Set consistency | 8 | Blade, guard, star and the cream hit flash match n8. Her free hand rests at the satchel |
| 9 | Animation | 7.5 | Unchanged. Distinct lights, an own raise and a varied recovery, but the heavy hit still reads as a longer attack_3 rather than a heavier one |
| 10 | Originality | 7.5 | Unchanged. It fits her look but adds nothing specific to the Hedge Witch |

**Mean 7.90. It does not ship.** No criterion is below 6. Palette, cleanliness and form each gained half a point or a point, which takes it from 7.7 to 7.9. The remaining gap is the hit frames (form) and the heavy's weight (animation, silhouette).

Top 3 fixes:
1. **Carry the dark steel into the four hit frames (light and form, palette).** Keep the cream top row as the hit flash, but split the underside the way the travel frames already do. On heavy f2 change row 55, x 94 to 101 from l to d and leave x 102 to 109 as l. On a3 f1 change row 55, x 91 to 98 to d (x 99 to 106 stay l). On a1 f1 and a2 f1 the blade steps diagonally: change the inner half of the l run to d, that is a1 f1 l pixels with x 91 to 98 in rows 52 to 55, and a2 f1 l pixels with x 91 to 98 in rows 56 to 59. This brings the held frames in line with the rest of the strip and should be worth +0.5 on form and +0.5 on palette, which alone clears the bar.
2. **Give heavy f2 its own motion effect (animation, silhouette).** Add a short thrust streak behind the tip on heavy f2 only: two or three broken cream and l dashes on rows 52 and 56, x 104 to 112, outside the blade's Ink lines, or a 1 px Candle ring around the star centre at (114,54). Then the heavy hit is the only thrust with an effect, as her staff heavy is the only staff frame with the big arc.
3. **Tidy the two leftovers (outline, cleanliness).** Put Ink at (91,51) on heavy f2 so the guard top is capped as on a3 f1. On heavy f0 either remove the steel chip at (68 to 71, 57 to 60), Ink box included, or recolour it to the guard's warm tones (c and k) so it reads as the hilt in her hand rather than a loose piece of blade.
