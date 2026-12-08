# Drowned Choirmaster v2, round 8: critic A (art director lens)

Scored independently against art bible Appendix A, read with 4, 5.1, 5.3 to 5.5 and 8.2. Calibrated against the shipped Cellar Warden. Inputs viewed: all strips (idle_p1, idle, move, attack, attack_crescendo_slam, windup_final_verse cut and zoomed at 4x), keyframes_1x_act2.png, ingame_r8_basin_p1.png, ingame_r8_basin_p3.png, metrics.md (round 8 section). Earlier critic files were not used for scores.

## Scores

| # | Criterion | Score | Note |
|:-|:-|-:|:-|
| 1 | Palette discipline | 8.5 | Zero off-palette pixels, binary alpha, one accent ramp (T). Cold key per 4.4; the only warm pixels are F3 eyes and the F3/F6 tell glint, exactly as 4.3 and 5.3 ask. Linen runs N3 to N7 in order, crown metal N4 to N7 under a T6 rim. Not a 10: the T4 mid tone covers about 38% of the cope, so one tone does most of the cloth's work. |
| 2 | Silhouette and readability | 8.0 | The organ-pipe crown over a hood and a flared cope is a strong, unique read at 1x and in both captures. Special tells differ by 36% or more pairwise and the final verse ring is unmistakable. The arms and baton are thin at 1x and the body is upright rather than leaning in, so the threat reads from the crown and face more than the pose. |
| 3 | Scale, grid and technical fit | 9.0 | 176 px figure exactly as 5.1, 320 x 224 cell, anchor (160, 223), naming per 8.4, nothing clipped on the cell border, hem planted on one row with no gaps. Sits on the Basin floor with no adjustment in the captures. |
| 4 | Outline and line quality | 8.0 | Round 8 fixed the outline: 1 px Ink with no doubled Ink on the idles, move, intro and hurt, interior Ink reduced to the eye sockets, diagonals stepping in even 2 px runs. Some doubled Ink remains on the attack and special tell frames (up to 41 per frame on crescendo slam), where effects meet the body. |
| 5 | Pixel cleanliness | 7.5 | Isolated pixels 0.12 to 0.35% per strip, well under the Warden's 0.76%; no Ember dust left in the effects. Held back by long 1 px fold strokes (146 to 231 streak pixels in idle and move frame 0 against the Warden's 38), which read as ruled lines at 4x, and by the knee sag crescents, which read as small floating "smile" marks on the cope rather than folds. |
| 6 | Light, form and material | 7.5 | Top key is consistent; the 2 px T6 boss rim is present on hood, crown and shoulders (93% of top edges) and runs down the outer cope. Bone, linen, pipe metal and wet cloth are clearly different materials. The cope's folds are near-parallel vertical bands, so the cloth reads as a flat cone more than a heavy wet drape, and the linen's horizontal value step at mid torso reads as a bib edge rather than a turning plane. |
| 7 | Value hierarchy in context | 8.0 | In both captures the eye goes to the red eyes and pale skull first, then the crown. Figure edges reach 3:1 on 84 to 98% of pixels above the water. The body median sits on the 3:1 line (2.78 to 3.28:1). Under the p3 flood the hem drops to 1.53:1, but that is the room overlay, not the sprite. |
| 8 | Style and set consistency | 7.5 | Same palette logic, Ink outline, act rim and emissive eyes as the Warden, and a believable sibling at the same scale. Detail density is higher than the Warden's: thin drool strands, thin pipe flanks and long thin folds against the Warden's broad 3 to 6 px clusters. It reads a notch busier and finer than the shipped boss. |
| 9 | Animation | 8.0 | Boss idle 8 at 120 ms as 5.5; every special has its own tell of 500 ms or more (660 to 1220); attacks 4 frames at 60 to 80 ms with one smear; hurt 2 at 80. Idle outline residual 8.9 to 10.4% per step: alive with no boiling, hem planted. The generic windup at 620 ms is fine. Death at 10 frames with a 400 ms hold is longer than the enemy baseline but suits a boss. |
| 10 | Originality and world fit | 8.5 | A drowned choirmaster crowned with organ pipes, a bone baton, a hymnal pulpit and a notation ring is specific to Act 2 and the flooded chapel, and hints at a Tale. Resembles no published character I know of; no text or marks. |

**Overall: 8.05** (mean of ten). Lowest criteria: 5, 6 and 8 at 7.5. No criterion below 6.

**Verdict from this critic: ships** (8.0 or better, nothing below 6, palette check passed).

## Polish fixes (optional, ranked; none blocks shipping)

1. **Knee crescents (criterion 5, 6).** Replace each floating T3 "smile" with a fold that joins the hem folds below it: run the T3 trough down 6 to 10 px into the nearest T2 fold so it reads as cloth bending at the knee, not a mark on the surface.
2. **Cope folds (criterion 6, 5).** Break the long parallel vertical T2 strokes: taper each fold (2 px at the knee line to 1 px at the hem, or the reverse), stagger their lengths, and let two of them converge towards the hem so the cope reads as heavy wet cloth. Fewer, wider folds would also bring the streak count towards the Warden's.
3. **Linen value step (criterion 6).** Soften the hard horizontal N6 to N5 step at mid torso into a curved plane change that follows the ribcage, so the linen turns rather than reads as a bib.
4. **Detail density against the Warden (criterion 8).** Thicken the drool strands under the jaw to 2 px or merge them into one cluster, and give the pipe flanks 2 px shadow clusters, to bring the finest detail up to the Warden's cluster size.
5. **Doubled Ink on effect frames (criterion 4).** Clear the remaining doubled Ink where the crescendo slam and undertow effects meet the body outline (11 to 41 per frame).
