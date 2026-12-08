# Drowned Choirmaster v2: critic A (art director), round 7

Scored independently against Appendix A, read with sections 4, 5.1, 5.3 to 5.5 and 8.2. Calibrated against the shipped Cellar Warden, not an ideal. Inputs viewed: the 17 strips (own crops at 1x and 4x over the Act 2 base colour), contact_sheet_2x.png, metrics.md, ingame_r7_basin_p1.png and ingame_r7_basin_p3.png (own 2x crops of the boss), and the Warden idle strip side by side with idle_p1 frame 0.

## Criteria

| # | Criterion | Score | Note |
|:-|:-|-:|:-|
| 1 | Palette discipline | 8.0 | 0 off-palette pixels, one accent ramp (T), 17 colours. Warm pixels only F3 eyes and F3/F6 glints, as 4.3 and 4.4 require for Act 2. Tells use the Candle flash then F3 glint; hazards carry the F3 rim. The robe leans on T4 for most of its area, so one step does most of the cloth's work. |
| 2 | Silhouette and readability | 8.0 | Organ-pipe crown, hood and flared bell of a robe read at 1x and at 50%. Tells differ from idle by 35 to 47% and from each other by 35% or more; the undertow pillars, crescendo spikes and final-verse ring each read as distinct states. The baton is a 1 px line and disappears at 50%. |
| 3 | Scale, grid and technical fit | 7.5 | Canvas 320 x 224, anchor (160, 223), binary alpha, naming correct, nothing clipped. Figure height wanders 171 to 176 across the idle_p1 loop and frame 0 is 174 against the 176 spec: within the 6 band, short of "exact". |
| 4 | Outline and line quality | 7.5 | Clean Ink outer line and selective interior lines. At 4x the robe's outer flanks step irregularly (runs of 1, 2, 1, 3 on the left skirt) rather than in the consistent runs 8.2 asks for, and the long 1 px T1 fold hairlines read drawn rather than shaped; one diagonal fold on the left skirt ends mid-cloth. |
| 5 | Pixel cleanliness | 8.0 | Isolated pixels 0.02 to 0.27% per strip (the Warden idle is 0.76%), streaks down to Warden level (40 against 38). Remaining noise: the final-verse ring's notation marks are 1 to 2 px glyphs below the 2 px cluster rule, and the crescendo slam scatters single F3 droplets. |
| 6 | Light, form and material | 7.0 | Top key consistent and the 2 px T6 boss rim is there (94% of top edges). But the cloak is a broad flat T4 field with hairline folds, so the cloth has little volume under the arms or across the knees; the grey under-robe is three vertical bands with no top-lit plane. Bone (face, hands, baton) and cloth separate well; the pipes read as metal. |
| 7 | Value hierarchy in context | 7.5 | In ingame_r7_basin_p3 the eye goes to the red eyes and pale face first, which is right. Metrics still show body median 2.5 to 2.9:1 against the real wall (under the 3:1 of 4.5) and a 10th-percentile edge of 1.6:1, mostly the N4 pipe flanks against the dark wall. In basin_p1 the lectern prop covers the whole torso and its grey stonework competes with the under-robe (a room issue, flagged not scored against the sprite alone). |
| 8 | Style and set consistency | 7.5 | Recognisably the same game as the Warden: same outline weight, flat-cluster shading, bone-and-ramp scheme. It is more rendered and thinner-limbed than the Warden's chunky masses, and stands upright where 5.3 asks enemies for a hunched forward lean. |
| 9 | Animation | 8.0 | Boss baseline met: idle 8 x 120 ms in all three idles, every special has its own tell of 620 to 1220 ms, attacks 4 frames at 60 to 80 ms with a smear, hurt 2 x 80 ms. Idle shape residual 7 to 9% per step, no boiling seen. Death is 10 frames at 100 ms plus a 400 ms hold against the 6 to 8 at 80 ms enemy row (no boss death row exists; minor drift). |
| 10 | Originality and world fit | 8.5 | A drowned choirmaster with an organ-pipe crown, a dripping mouth and a conductor's baton belongs in the bell-hung Basin and tells its Tale; the final-verse notation ring adds story. Nothing resembles existing IP; no text or marks. |

## Overall

**7.75, rounded 7.8. Does not ship from this critic** (below 8.0; no criterion below 6, palette check passed).

The lowest criterion is **6, Light, form and material, at 7.0**. The gap to 8 is narrow and concentrated in the cloak's form, the outline steps and the in-context value of the pipes.

## Ranked fixes

1. **Give the cloak volume (criterion 6).** Replace the 1 px T1 fold hairlines on the cloak front with 2 to 3 px T3 shadow clusters under each arm and across the knee line, and add a T5 lit plane on the top of each shoulder and the hood crown below the T6 rim. Give the grey under-robe a top-lit N6 plane at the chest that falls to N4 at the hem, instead of three equal vertical bands. Finish or remove the diagonal fold that stops mid-cloth on the left skirt.
2. **Lift the pipe flanks off the wall (criterion 7).** The 10th-percentile edges at 1.6:1 are the N4 pipe sides against the near-black wall: give each pipe's outer side a 1 px N6 or T6 edge so the crown holds at 3:1. Then re-run the in-game edge table; target 85% of edges at 3:1 or better, as round 5 had. Separately, flag to the level designer that the basin_p1 lectern hides the boss's torso; move the prop or the boss's p1 mark so they do not overlap.
3. **Regularise the robe outline (criterion 4).** Re-step both outer flanks of the cloak in consistent runs (for example 3, 3, 2, 2 down the left skirt) and check the same edges on idle, idle_p3 and move.
4. **Make height exact (criterion 3).** Hold the idle_p1 frame 0 figure at 176 px and keep the loop within 2 px of it (today 171 to 176).
5. **Clean the effect glyphs (criterion 5).** Redraw the final-verse ring's notation marks as 3 x 3 or larger clusters, or drop them to plain tick marks per the 4.3 telegraph rule; merge the crescendo slam's single F3 droplets into 2 px clusters.
6. **Nudge the pose towards the set (criterion 8).** Lean the hood and shoulders 2 to 3 px forward in the idles so the boss carries the enemy forward lean of 5.3, as the Warden does.
