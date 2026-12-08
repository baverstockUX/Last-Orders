# Drowned Choirmaster v2: metrics

Round 8. Observations from `assets/art/_wip/choirmaster_v2/build.py`, not verdicts. Cell 320 x 224, anchor (160, 223).

## Palette and alpha

- Off-palette colours (master 32 plus Drowned Teal T): **0** across 96 frames.
- Pixels with alpha other than 0 or 255: **0**.
- Accent ramps used: ['T'] (one allowed).
- Colours used (17): C6, F3, F6, N1, N2, N3, N4, N5, N6, N7, N8, T1, T2, T3, T4, T5, T6.
- Warm colours present: F3, F6 (eyes F3 per art bible 5.3, glint F3/F6 per 4.3).

## Height

Figure height is measured on the loop frames redrawn without the floor ripples (the hem bottom row to the top of the centre pipe). Bounding height includes the ripples and, in idle_p3, the hover and halo.

- idle_p1: figure heights 176 176 177 177 176 176 175 175 (frame 0 rows 48 to 223); bounding heights 176 176 177 177 176 176 175 175.
- idle: figure heights 176 176 177 177 176 176 175 175 (frame 0 rows 48 to 223); bounding heights 176 176 177 177 176 176 175 175.
- idle_p3: figure heights 189 188 188 186 184 185 186 189 (frame 0 rows 31 to 219); bounding heights 193 195 196 196 195 193 192 192.

Opaque pixels on the top, left or right border of the 320 x 224 cell (clipped effects): **none** in any frame.

## Tell pose change (silhouette, idle against the held tell frame)

Share of pixels in the union of the two silhouettes that are in only one of them (effects included).

| Tell | Compared with | Change | Glint pixels (F3 + F6) on the held frame | Total ms |
|:-|:-|-:|-:|-:|
| windup | idle f0 | 37.8% | 76 | 620 |
| windup_baton_wave | idle_p1 f0 | 35.4% | 76 | 700 |
| windup_summon_wisps | idle_p1 f0 | 36.9% | 76 | 660 |
| windup_undertow | idle_p1 f0 | 40.5% | 522 | 1000 |
| windup_crescendo_slam | idle f0 | 35.0% | 75 | 820 |
| windup_final_verse | idle_p3 f0 | 47.7% | 96 | 1220 |

Version 1 measured 23% (critic-acts23-r1-B.md); round 1 45 to 47%; the shipped Warden 49%.

## Silhouette difference between special tells (held frames)

Same measure, held tell frame against held tell frame, both on the same anchor. Lead target: 30% or more for every pair.

| | baton_wave | crescendo_slam | undertow | summon_wisps | final_verse |
|:-|-:|-:|-:|-:|-:|
| baton_wave |  | 41.9% | 44.5% | 39.4% | 50.8% |
| crescendo_slam | 41.9% |  | 42.9% | 36.2% | 36.0% |
| undertow | 44.5% | 42.9% |  | 55.1% | 51.3% |
| summon_wisps | 39.4% | 36.2% | 55.1% |  | 47.8% |
| final_verse | 50.8% | 36.0% | 51.3% | 47.8% |  |

Lowest pair: **36.0%**.

## Outline change per step (shape residual)

Critic B's measure: share of the silhouette union that differs between consecutive frames once the best whole-figure shift of up to 4 px is removed, so a rigid bob scores near 0. Loops include last to first. Lead target for the idles: 8 to 12% per step.

| Animation | Per step (%) | Mean |
|:-|:-|-:|
| idle_p1 | 10.1 9.1 6.6 10.0 8.4 10.2 7.0 9.7 | 8.9 |
| idle | 10.8 10.8 9.2 11.8 9.6 9.0 10.8 11.2 | 10.4 |
| idle_p3 | 9.6 9.5 9.7 11.8 11.0 11.0 8.5 9.6 | 10.1 |
| move | 12.5 11.0 14.6 11.2 9.3 12.2 | 11.8 |
| attack | 32.5 20.6 36.9 | 30.0 |
| attack_baton_wave | 29.7 30.9 32.7 | 31.1 |
| attack_crescendo_slam | 45.8 22.9 23.5 | 30.7 |
| hurt | 24.3 | 24.3 |
| death | 36.1 29.4 29.0 40.4 44.7 40.9 29.3 43.6 34.6 | 36.4 |

## Attack body change (effects removed)

Each attack frame redrawn without its smear, hazard, ripples and glint, so only the body is measured. Shape residual as above (best shift of up to 4 px removed). Target: above 20% across frames 1 to 3.

| Attack | f0 to f1 | f1 to f2 | f2 to f3 | f1 to f3 | f1 against idle f0 | f1 to f2 silhouette, shipped frames |
|:-|-:|-:|-:|-:|-:|-:|
| attack | 28.5% | 21.7% | 38.3% | 25.5% | 23.1% | 27.2% |
| attack_baton_wave | 22.5% | 25.2% | 29.3% | 24.5% | 28.1% | 31.3% |
| attack_crescendo_slam | 43.6% | 24.5% | 24.2% | 30.7% | 30.0% | 22.9% |

## Isolated pixels per strip

Opaque pixels with no same-colour 4-neighbour, as a share of opaque pixels (critic B's measure, Ink outline included). The shipped Cellar Warden idle measures 0.76%, the Croupier's Champion idle 2.24%. Target: 1.0% or under per strip.

| Strip | Isolated, all colours | Isolated, Ink excluded |
|:-|-:|-:|
| idle_p1 | 0.20% | 0.02% |
| idle | 0.16% | 0.02% |
| idle_p3 | 0.35% | 0.02% |
| move | 0.19% | 0.02% |
| windup | 0.15% | 0.01% |
| attack | 0.21% | 0.01% |
| windup_baton_wave | 0.13% | 0.02% |
| attack_baton_wave | 0.17% | 0.01% |
| windup_crescendo_slam | 0.12% | 0.02% |
| attack_crescendo_slam | 0.34% | 0.05% |
| windup_undertow | 0.15% | 0.02% |
| windup_summon_wisps | 0.12% | 0.02% |
| windup_final_verse | 0.29% | 0.02% |
| phase_shift | 0.20% | 0.01% |
| intro | 0.27% | 0.03% |
| hurt | 0.15% | 0.01% |
| death | 0.19% | 0.00% |

## Per-frame pixel change

Percentage of pixels in the union of two consecutive frames that differ (loops include last to first). 0 to 5% would be a duplicated frame. Death also lists the changed pixel count per step.

| Animation | Frames | frame_ms | Changes (%) |
|:-|-:|:-|:-|
| idle_p1 | 8 | 120,120,120,120,120,120,120,120 | 27.4 31.7 24.0 29.1 21.7 31.7 23.7 31.0 |
| idle | 8 | 120,120,120,120,120,120,120,120 | 36.6 43.7 37.1 47.3 36.0 39.6 36.0 41.4 |
| idle_p3 | 8 | 120,120,120,120,120,120,120,120 | 42.0 38.5 29.8 38.5 41.6 40.0 30.2 37.4 |
| move | 6 | 100,100,100,100,100,100 | 49.8 50.7 51.7 50.6 45.6 48.8 |
| windup | 4 | 60,120,140,300 | 19.0 97.3 62.4 |
| attack | 4 | 70,70,80,80 | 75.5 73.5 85.6 |
| windup_baton_wave | 4 | 80,120,180,320 | 24.8 98.4 76.5 |
| attack_baton_wave | 4 | 60,80,80,80 | 77.7 67.2 79.1 |
| windup_crescendo_slam | 4 | 80,120,200,420 | 26.1 98.3 55.7 |
| attack_crescendo_slam | 4 | 60,80,80,80 | 86.7 72.7 81.4 |
| windup_undertow | 4 | 80,140,260,520 | 18.8 98.4 59.4 |
| windup_summon_wisps | 4 | 80,120,160,300 | 24.3 98.2 64.8 |
| windup_final_verse | 6 | 80,120,200,240,260,320 | 23.3 97.7 40.6 70.5 64.2 |
| phase_shift | 8 | 120,160,200,220,220,220,200,160 | 52.9 72.1 56.1 42.9 31.2 59.0 64.6 |
| intro | 8 | 200,160,140,140,140,160,200,300 | 94.1 90.4 86.2 83.4 79.5 44.5 38.2 |
| hurt | 2 | 80,80 | 64.5 |
| death | 10 | 100,100,100,100,100,100,100,100,100,400 | 76.4 67.9 77.1 85.6 86.3 85.1 66.7 86.4 52.4 |

Death changed pixels per step: 12399, 9784, 9601, 8851, 5930, 3627, 2172, 2614, 1243.

## Contrast against the Act 2 background

Method as critic-acts23-r1-B.md: the frame stands with its feet on the floor line (row 328) of far + mid at stage x 160, 320 and 480. Edge pixels are the first non-Ink pixels inside the outer Ink outline; each is compared with the background pixel behind it (WCAG ratio).

| Frame | Edge pixels at 3:1 or better (x 160 / 320 / 480) | Median edge ratio | 10th percentile | Body median L | Body vs background |
|:-|:-|-:|-:|-:|-:|
| idle_p1 f0 | 95% / 95% / 95% | 12.13 | 3.77 | 0.152 | 3.65:1 |
| idle f0 | 94% / 94% / 94% | 11.44 | 3.77 | 0.122 | 3.11:1 |
| idle_p3 f0 | 91% / 91% / 91% | 11.44 | 3.41 | 0.152 | 3.65:1 |
| move f0 | 96% / 96% / 96% | 11.44 | 3.77 | 0.152 | 3.65:1 |
| windup_final_verse f5 | 86% / 84% / 85% | 10.64 | 2.17 | 0.152 | 3.46:1 |
| version 1 idle f0 | 56% / 53% / 57% | 3.72 | 1.40 | 0.066 | 2.10:1 |

## Contrast in the real game, simulated on the wall plate (round 8: boss lift 0.8)

The Basin as the game draws it: `/tmp/shots/basin_p1.png` (2x) halved to 1x. The wall behind the boss is `ingame_basin_wall_plate_1x.png`, a capture of the same room and camera with the boss elsewhere (it matches basin_p1 on 99.8% of the pixels above the boss). Round 8: the frame takes the Act 2 boss room's tint with the boss lift the game now applies, lerp(#6f97a6 x 0.82, white, 0.8) = 0.871 / 0.897 / 0.907 per channel (rooms.json ambience 2 boss_lift), faces the hero and stands where the boss stands in basin_p1. Edge pixels as above, each against the real wall pixel behind it; body = all non-Ink pixels.

| Frame | Edge at 3:1 or better | Median edge | 10th pct | Body median L | Body mean L | Wall median L | Body median vs wall | Body mean vs wall |
|:-|-:|-:|-:|-:|-:|-:|-:|-:|
| idle_p1 f0 | 87% | 10.75 | 2.83 | 0.1215 | 0.1440 | 0.0015 | 3.33:1 | 3.76:1 |
| idle f0 | 88% | 10.75 | 2.83 | 0.0954 | 0.1409 | 0.0015 | 2.82:1 | 3.70:1 |
| idle_p3 f0 | 84% | 10.20 | 2.09 | 0.1215 | 0.1558 | 0.0015 | 3.33:1 | 3.99:1 |
| move f0 | 91% | 10.64 | 3.13 | 0.1215 | 0.1433 | 0.0015 | 3.33:1 | 3.75:1 |
| round 5 idle_p1 f0 | 92% | 10.20 | 3.22 | 0.0954 | 0.1332 | 0.0015 | 2.82:1 | 3.56:1 |
| round 5 idle f0 | 93% | 7.23 | 3.07 | 0.0954 | 0.1304 | 0.0015 | 2.82:1 | 3.50:1 |

The round 5 rows are the round 5 art under today's lighting. The wall plate itself was captured before the lift and is unchanged by it (the lift only touches the boss sprite). Real captures with the lift: `ingame_r8_basin_p1.png`, `ingame_r8_basin_p3.png`; measured from those captures in the round 8 section.

## Idle change against the Cellar Warden (round 6)

Same two measures on the shipped Warden idle (`assets/art/sprites/cellar_warden/`): pixel change (share of the union of two consecutive frames that differs in any colour) and silhouette change (share of the union in only one silhouette), loops including last to first.

| Idle | Pixel change per step (%) | Mean pixel | Mean silhouette |
|:-|:-|-:|-:|
| Cellar Warden idle | 34.6 32.9 34.8 36.6 36.7 11.4 12.6 27.1 | 28.3 | 7.9 |
| idle_p1 | 27.4 31.7 24.0 29.1 21.7 31.7 23.7 31.0 | 27.5 | 8.9 |
| idle | 36.6 43.7 37.1 47.3 36.0 39.6 36.0 41.4 | 39.7 | 10.6 |
| idle_p3 | 42.0 38.5 29.8 38.5 41.6 40.0 30.2 37.4 | 37.2 | 10.4 |

Round 5 measured 31.5 (idle_p1), 33.1 (idle) and 35.6 (idle_p3) mean pixel change.

## 1 px streaks and hairlines (round 6)

Runs of 3 px or more of one colour that are 1 px wide across, with another non-Ink colour on both sides (vertical streaks and horizontal hairlines), frame 0. Round 5 idle_p1 f0 had 721 such pixels; the Warden idle f0 has 38. What remains sits in the face (lip lines, kept on purpose) and the hood lining.

| Frame | Streak pixels |
|:-|-:|
| Cellar Warden idle f0 | 38 |
| idle_p1 f0 | 146 |
| idle f0 | 156 |
| idle_p3 f0 | 63 |
| move f0 | 231 |

## Boss rim thickness (4.6.3)

Every T6 pixel in the top 60 rows of the figure (pipes, hood, shoulders) whose pixel above is not T6 starts a top edge; the table gives the T6 run down from it. Edges against open air and against the pipes behind both count. Side edges are not in this count.

| Frame | Top edges | T6 run 2 px or more | Median run |
|:-|-:|-:|-:|
| idle_p1 f0 | 214 | 93% | 2 |
| idle f0 | 159 | 93% | 2 |
| idle_p3 f0 | 190 | 91% | 3 |

## Rim continuity on crown, hood and shoulders (round 6)

Outer edge pixels (first non-Ink pixel inside the outer Ink outline) in the top 60 rows of the figure, by colour. Round 6 gives the pipes the T6 act rim, so the crown's edge is T6 as well as the hood's and the shoulders'. Bone = the hands, baton and face where they reach the outline.

| Frame | Edge pixels | T6 | Bone | Other |
|:-|-:|-:|-:|:-|
| idle_p1 f0 | 361 | 78% | 18% | N4 1, T1 1, T2 4, T5 11 |
| idle f0 | 314 | 72% | 27% | N4 3 |
| idle_p3 f0 | 282 | 81% | 17% | T4 5 |
| move f0 | 297 | 72% | 28% | T1 1 |

## Hem contact with the water

Each frame is redrawn without its water (figure only) to find the hem: every column whose lowest figure pixel lies in the figure's bottom 12 rows is a hem column. Gap = transparent rows between that pixel and the water below it in the shipped frame. Target: 0 in every column of idle, idle_p1 and move.

| Animation | Hem columns per frame | Columns with a gap | Largest gap (px) |
|:-|:-|-:|-:|
| idle_p1 | 102 104 110 114 115 114 110 104 | 0 | 0 |
| idle | 74 82 79 114 108 106 94 82 | 0 | 0 |
| move | 109 109 115 109 109 115 | 0 | 0 |

## Outer rim down the cope's sides (4.6.3)

Rows 140 to 200 of the cell (elbow to hem): the first non-Ink pixel inside the outer Ink outline on the left and on the right edge of the figure. Share of rows where it is T6.

Rows where the edge is not T6 are listed by what stands there instead: bone (a hand or the baton passing the edge) or T5 (the bounce light on a sleeve's underside).

| Frame | Left edge T6 | Right edge T6 | Other rows (left / right) |
|:-|-:|-:|:-|
| idle_p1 f0 | 100% | 97% | none / T4 2 |
| idle f0 | 100% | 69% | none / T5 2, bone 16, open 1 |
| move f0 | 75% | 30% | T5 3, bone 12 / T3 2, T4 4, bone 36, open 1 |
| idle f4 | 100% | 69% | none / T5 1, bone 17, open 1 |

## Round 8 (critic-r7-A.md, critic-r7-B.md)

Round 7 figures come from the round 7 strips kept in `assets/art/_wip/choirmaster_v2/r7_reference/`. The round 7 section of this file is kept below this one.

### Outline: Ink 2 x 2 blocks, doubled and interior Ink (critic B fix 3)

Blocks: whole strip. Doubled: Ink with no open 4-neighbour touching edge Ink, per frame (min to max). Interior: Ink neither on the edge nor touching it, per frame (in round 8 only the eye sockets, plus effect rings drawn over the body).

| Strip | Blocks r7 | Blocks r8 | Doubled r7 | Doubled r8 | Interior r7 | Interior r8 |
|:-|-:|-:|:-|:-|:-|:-|
| idle_p1 | 100 | 8 | 50 to 100 | 0 to 0 | 150 to 190 | 24 to 24 |
| idle | 135 | 22 | 82 to 95 | 0 to 0 | 160 to 214 | 25 to 26 |
| idle_p3 | 147 | 8 | 133 to 187 | 0 to 0 | 73 to 150 | 19 to 22 |
| move | 116 | 10 | 99 to 119 | 0 to 0 | 174 to 210 | 24 to 28 |
| windup | 55 | 21 | 61 to 163 | 0 to 39 | 59 to 162 | 28 to 144 |
| attack | 69 | 8 | 74 to 120 | 0 to 14 | 154 to 226 | 25 to 75 |
| windup_baton_wave | 53 | 22 | 65 to 102 | 0 to 33 | 127 to 188 | 26 to 153 |
| attack_baton_wave | 66 | 12 | 85 to 116 | 5 to 15 | 186 to 341 | 31 to 193 |
| windup_crescendo_slam | 82 | 30 | 62 to 97 | 0 to 40 | 76 to 148 | 15 to 145 |
| attack_crescendo_slam | 132 | 44 | 107 to 146 | 11 to 41 | 129 to 501 | 66 to 387 |
| windup_undertow | 63 | 22 | 109 to 164 | 19 to 34 | 133 to 244 | 39 to 135 |
| windup_summon_wisps | 56 | 17 | 87 to 130 | 3 to 31 | 57 to 163 | 37 to 138 |
| windup_final_verse | 87 | 10 | 74 to 193 | 0 to 28 | 92 to 209 | 19 to 123 |
| phase_shift | 84 | 9 | 70 to 121 | 0 to 16 | 153 to 289 | 22 to 122 |
| intro | 78 | 9 | 17 to 119 | 0 to 0 | 12 to 160 | 0 to 27 |
| hurt | 25 | 4 | 67 to 113 | 0 to 0 | 168 to 180 | 24 to 24 |
| death | 59 | 11 | 10 to 142 | 0 to 6 | 16 to 183 | 0 to 36 |
| Warden idle |  | 0 |  | 0 to 0 |  | 3 to 12 |

Interior Ink that is not an eye socket became the darkest tone of the material it sits in (T1 on cloth and water, N2 on linen and pipes, N5 between bone); Ink filling an inside corner of the outline took the colour beside it, so diagonal outlines step 1 px (cm.thin_ink). The round 7 corner stairs (ink_stairs) are gone.

### Isolated pixels, share of opaque, whole strip

| Animation | Round 7 | Round 8 |
|:-|-:|-:|
| idle_p1 | 0.06% | 0.20% |
| idle | 0.05% | 0.16% |
| idle_p3 | 0.06% | 0.35% |
| move | 0.05% | 0.19% |
| windup | 0.04% | 0.15% |
| attack | 0.15% | 0.21% |
| windup_baton_wave | 0.06% | 0.13% |
| attack_baton_wave | 0.14% | 0.17% |
| windup_crescendo_slam | 0.04% | 0.12% |
| attack_crescendo_slam | 0.27% | 0.34% |
| windup_undertow | 0.08% | 0.15% |
| windup_summon_wisps | 0.04% | 0.12% |
| windup_final_verse | 0.14% | 0.29% |
| phase_shift | 0.14% | 0.20% |
| intro | 0.04% | 0.27% |
| hurt | 0.10% | 0.15% |
| death | 0.02% | 0.19% |
| Warden idle | | 0.76% |

Thinning the outline to 1 px first raised this to 0.64 to 1.32% (lone Ink pixels on every 45 degree step). cm.join_steps then joins each lone edge step to its diagonal neighbour through the open outside corner, which joins that neighbour too, so a 45 degree run becomes 2 px runs on every other step rather than a full stair; a corner is skipped where it would make a 2 x 2 Ink block or close an Ink pixel's last open side, so the outline stays 1 px (blocks and doubled Ink in the table above are measured after it). Lead target: under 0.5% in every strip.

### Cloak tones, frame 0 (critic A fix 1)

Share of teal pixels (T1 to T6) in each frame. T3 carries the shadow clusters (armpit wedge, the front arm's cast shadow, the fold troughs from the knee line), T5 the lit planes (hood crown and shoulders under the T6 rim, sleeve tops). Across the knee line each knee is a 2 to 3 px T3 sag crescent under a T5 ridge, and the hem folds drop from it.

| Frame | T1 | T2 | T3 | T4 | T5 | T6 |
|:-|-:|-:|-:|-:|-:|-:|
| round 7 idle_p1 f0 | 1% | 24% | 14% | 39% | 11% | 12% |
| round 8 idle_p1 f0 | 3% | 21% | 14% | 38% | 13% | 12% |
| round 7 idle f0 | 1% | 23% | 17% | 38% | 10% | 10% |
| round 8 idle f0 | 3% | 20% | 18% | 37% | 12% | 10% |
| round 7 move f0 | 1% | 23% | 16% | 37% | 12% | 10% |
| round 8 move f0 | 3% | 21% | 17% | 34% | 15% | 10% |

### Linen planes (critic A fix 1, critic B fix 4)

Mean relative luminance of the linen by thirds, top to bottom, and its colour shares (N7 highlight, N6 chest, N5 ribs to knees, N4 knees to hem, N3 fold shadows below the knee only).

| Frame | Upper | Middle | Lower | N3 | N4 | N5 | N6 | N7 |
|:-|-:|-:|-:|-:|-:|-:|-:|-:|
| round 7 idle_p1 f0 | 0.180 | 0.098 | 0.076 | 5% | 32% | 48% | 13% | 2% |
| round 8 idle_p1 f0 | 0.183 | 0.091 | 0.043 | 11% | 43% | 30% | 14% | 2% |
| round 7 idle f0 | 0.172 | 0.119 | 0.076 | 5% | 32% | 47% | 15% | 1% |
| round 8 idle f0 | 0.187 | 0.111 | 0.043 | 10% | 42% | 29% | 14% | 4% |

### Crown metal, top 40 rows, frame 0 (critic A fix 2, critic B fix 4)

Round 8 pipes: N4 shadow band, N5 body, N6 lit half, a 2 px N7 highlight run under the T6 outer edge, and a 1 px N6 edge on the inner flank wherever it meets open air (round 7: Ink against N4 there). The count includes the hood and face in those rows.

| Frame | N2 | N4 | N5 | N6 | N7 | T6 |
|:-|-:|-:|-:|-:|-:|-:|
| round 7 idle_p1 f0 | 47 | 113 | 76 | 266 | 143 | 335 |
| round 8 idle_p1 f0 | 47 | 70 | 91 | 214 | 227 | 341 |
| round 7 idle f0 | 50 | 175 | 109 | 297 | 78 | 291 |
| round 8 idle f0 | 54 | 109 | 140 | 232 | 187 | 285 |
| round 7 idle_p3 f0 | 23 | 63 | 50 | 75 | 18 | 370 |
| round 8 idle_p3 f0 | 23 | 42 | 56 | 37 | 67 | 379 |

### Figure height (critic A fix 4)

Figure redrawn without the floor ripples, top of the centre pipe to the hem's Ink edge.

| Animation | Round 7 | Round 8 |
|:-|:-|:-|
| idle_p1 | 174 174 175 171 173 174 173 176 | 176 176 177 177 176 176 175 175 |
| idle | 175 175 177 172 173 174 173 175 | 176 176 177 177 176 176 175 175 |

The idles keep the hem's lowest point on one row (hem_floor), so only the head and crown bob, on twos.

### Effects and motion (critic A fix 5, critic B fix 5)

| Measure | Round 7 | Round 8 |
|:-|:-|:-|
| Single-pixel Ember clusters, attack_crescendo_slam per frame | 24 18 15 0 | 0 0 0 0 |
| Single-pixel Ember clusters, windup_undertow per frame | 0 0 8 6 | 0 0 0 0 |
| Final-verse notation strokes, smallest stroke | 1 px tall rows | 2 x 2 px (every cell of a mark doubled) |
| idle shape residual per step, range (mean) | 6.4 to 8.1 (7.1) | 9.0 to 11.8 (10.4) |
| idle_p3 shape residual per step, range (mean) | 6.5 to 8.0 (7.4) | 8.5 to 11.8 (10.1) |
| attack_crescendo_slam shape residual f2 to f3 | 14.4 | 23.5 |

### Contrast from the round 8 captures (boss lift 0.8, pulpit 56 px in front)

Measured on `ingame_r8_basin_p1.png` and `ingame_r8_basin_p3.png` (2x, halved). See capture_contrast() for the method. WCAG ratios.

| Capture | Frame shown | Part | Wall median L | Body median vs wall | Body 10th pct vs wall | Edge at 3:1, all | Edge at 3:1, figure | Figure edge median | Figure edge 10th pct |
|:-|:-|:-|-:|-:|-:|-:|-:|-:|-:|
| ingame_r8_basin_p1.png | windup_undertow f3 | all | 0.0023 | 3.28:1 | 1.34:1 | 65% | 84% | 10.75 | 1.01 |
| ingame_r8_basin_p3.png | move f0 | above the water | 0.0023 | 2.78:1 | 1.34:1 | 98% | 98% | 10.75 | 5.07 |
| ingame_r8_basin_p3.png | move f0 | under the water | 0.0106 | 1.53:1 | 1.11:1 | 41% | 41% | 2.16 | 1.00 |

Same method on a capture of the round 7 art under the round 8 lighting (same seed, same frame), basin_p1: body median 3.26:1, edge at 3:1 50% all and 67% figure. Under the flood in p3 the overlay, not the sprite, sets the hem's value (a room-side setting). The body median is a threshold reading: under the boss tint T4 shows at 3.28:1 and N5 at 2.78:1 against this wall, and the visible body is split almost exactly in half at 3:1 (53% of body pixels at 3:1 or better in basin_p1, 50% above the water in basin_p3, measured on these captures), so a 1% shift in tone share moves the median between those two values. The round 8 finish (knee sag crescents, a T5 ridge in place of the knee dash) put p3 on the N5 side; the edges, which carry the silhouette, are unchanged at 98% figure edge at 3:1 above the water.

## Round 7 (critic-r6-A.md, critic-r6-B.md)

Round 6 figures come from the round 6 strips kept in `assets/art/_wip/choirmaster_v2/r6_reference/`.

### Isolated pixels (no same-colour 4-neighbour, Ink included, share of opaque, whole strip)

| Animation | Round 6 | Round 7 |
|:-|-:|-:|
| idle_p1 | 0.50% | 0.06% |
| idle | 0.68% | 0.05% |
| idle_p3 | 1.06% | 0.06% |
| move | 0.73% | 0.05% |
| windup | 0.70% | 0.04% |
| attack | 0.90% | 0.15% |
| windup_baton_wave | 0.65% | 0.06% |
| attack_baton_wave | 0.83% | 0.14% |
| windup_crescendo_slam | 0.56% | 0.04% |
| attack_crescendo_slam | 1.10% | 0.27% |
| windup_undertow | 0.94% | 0.08% |
| windup_summon_wisps | 0.77% | 0.04% |
| windup_final_verse | 0.97% | 0.14% |
| phase_shift | 0.74% | 0.14% |
| intro | 0.87% | 0.04% |
| hurt | 0.75% | 0.10% |
| death | 0.89% | 0.02% |

Round 7 joins every 45 degree step of the Ink outline into a 4-connected stair by filling its outside corner (cm.ink_stairs); lone Ink pixels on diagonal outlines were most of the isolated count.

### Outer boundary Ink share, whole strip minimum (critic B fix 1)

| Animation | Round 6 whole | Round 7 whole | Round 6 rows 205 to 223 | Round 7 rows 205 to 223 |
|:-|-:|-:|-:|-:|
| idle_p1 | 80.6% | 100.0% | 7.4% | 100.0% |
| idle | 80.7% | 100.0% | 6.8% | 100.0% |
| idle_p3 | 72.8% | 91.0% | 26.6% | 100.0% |
| move | 74.9% | 95.2% | 4.7% | 80.5% |

### Crown colours, top 40 rows of the figure, frame 0 (critic A fix 1)

Round 7 pipes: Pewter N6 on the outer half, Ash N5 body, Dusk N4 on the inner (shadow) side, a 2 px Soot N2 mouth notch with an N7 lip under it about a third of the way down what shows, T6 only on the 2 px top lip and the outer edge. The C (Frost, Ice) metal of round 6 is gone. The count includes the hood and face pixels in those rows (the T6 there is mostly the hood's rim).

| Frame | N2 | N4 | N5 | N6 | N7 | T6 | C2 | C3 | C4 | C5 | C6 |
|:-|-:|-:|-:|-:|-:|-:|-:|-:|-:|-:|-:|
| round 6 idle_p1 f0 | 2 | 3 | 25 | 136 | 112 | 386 | 12 | 79 | 64 | 103 | 64 |
| round 7 idle_p1 f0 | 47 | 113 | 76 | 266 | 143 | 335 | 0 | 0 | 0 | 0 | 0 |
| round 6 idle f0 | 0 | 0 | 18 | 116 | 39 | 352 | 10 | 128 | 87 | 146 | 101 |
| round 7 idle f0 | 50 | 175 | 109 | 297 | 78 | 291 | 0 | 0 | 0 | 0 | 0 |
| round 6 idle_p3 f0 | 0 | 0 | 17 | 0 | 0 | 398 | 5 | 39 | 40 | 74 | 35 |
| round 7 idle_p3 f0 | 23 | 63 | 50 | 75 | 18 | 370 | 0 | 0 | 0 | 0 | 0 |

### Skirt side planes, rows 170 to 215, outer 13 px each side (critic A fix 2)

Share of the body pixels there by colour.

| Frame | T2 | T3 | T4 | T5 | T6 |
|:-|-:|-:|-:|-:|-:|
| round 6 idle_p1 f0 | 37% | 18% | 23% | 10% | 7% |
| round 7 idle_p1 f0 | 11% | 28% | 39% | 10% | 7% |
| round 6 idle f0 | 32% | 23% | 14% | 9% | 7% |
| round 7 idle f0 | 10% | 31% | 28% | 9% | 7% |
| round 6 move f0 | 29% | 22% | 16% | 13% | 7% |
| round 7 move f0 | 7% | 30% | 32% | 11% | 8% |

### Linen lit from the top (critic A fix 2)

Mean relative luminance of the linen by thirds, top to bottom, and the first row where its darkest value (N3, the hem shadow) appears. Round 7 has no N6 hairline: every linen shade starts 2 px wide.

| Frame | Upper third | Middle third | Lower third | First N3 row (linen rows) |
|:-|-:|-:|-:|:-|
| round 6 idle_p1 f0 | 0.127 | 0.111 | 0.095 | none (120 to 219) |
| round 7 idle_p1 f0 | 0.180 | 0.098 | 0.076 | 209 (120 to 219) |
| round 6 idle f0 | 0.118 | 0.128 | 0.096 | none (120 to 219) |
| round 7 idle f0 | 0.172 | 0.119 | 0.076 | 208 (120 to 219) |

### Crescendo slam follow-through (critic B fix 3)

Shape residual per step, best shift up to 4 px: round 7 46.0 22.7 14.4; round 6 46.9 22.6 15.7. On f3 the hem stays 3 px out to the strike side (hdx 0 instead of -3, flare_r 3).

## Notes for the critics

- Sources: `assets/art/_wip/choirmaster_v2/cm.py` (figure and effects), `anims.py` (poses and timings), `build.py`
  (strips, sprite.json, this file). They import the shared acts23 `pix.py` and `enemies/rig.py` unchanged.
  `v1_reference/` holds the version 1 strips, `r1_reference/` the round 1 strips, `r5_reference/` the round 5 idles,
  `r6_reference/` the round 6 strips, `r7_reference/` the round 7 strips.
- Round 8 cloak (critic A fix 1): the 1 px fold lines are gone. A 2 to 3 px T3 wedge sits under the rear arm, the
  front arm casts a 3 px T3 shadow on the cope under it (it follows the arm), and across the knee line each knee
  carries a 2 px T5 cap with the folds breaking from under it: T3 troughs that start 2 px wide on the knee line and
  open to 6 to 8 px at the hem drips, with a 2 px T2 crease only in the lowest part of the widest. Every fold ends
  at the hem. The hood crown has a T5 plane under the 2 px T6 rim. The round 7 lift of the skirt's side planes now
  takes T2 to T3 only, so the T3 troughs keep their value.
- Round 8 linen (critic A fix 1, critic B fix 4): three tones plus a highlight in planes that fall from the light:
  an N7 highlight on the chest, N6 chest plane, N5 from the ribs to the knees, N4 from the knees to the hem; each
  boundary curves up at the sides. The full-height cast-shadow stripe and centre crease are gone: the cope's cast
  shadow stops at the ribs and the only folds start below the knee.
- Round 8 pipes (critic A fix 2, critic B fix 4): N4 / N5 / N6 plus a 2 px N7 highlight run, T6 on the top lip and
  outer edge, and a 1 px N6 edge on the inner flank against open air (round 7 had Ink against N4 there).
- Round 8 outline (critic B fix 3): one 1 px Ink outer line. Interior Ink takes the local material's darkest tone
  (T1, N2, N5); Ink is kept only for the eye sockets (the hood opening is T1 lining, the mouth N2). Inside corners
  of the outline are filled with the neighbouring colour, so diagonals step 1 px; the round 7 corner stairs are
  removed. The generic idle's rear arm now hangs wholly behind the cope, so no sleeve fragments notch its flank.
- Round 8 height (critic A fix 4): idle_p1 and idle hold the hem's lowest point on one row and bob only the
  upper body on twos: 176 at frame 0, 175 to 177 through the loop.
- Round 8 small fixes: notation marks on the final-verse ring are drawn in 2 x 2 cells; a hazard's Ember rim has no
  lone pixel (one takes a neighbour with it); idle and idle_p3 carry an even sideways hem drift and a fuller hem
  wave; attack_crescendo_slam f3 lets the cope swing back past centre and the baton keep falling.
- Round 7 pipes (critic A fix 1): organ metal, not ice. Each pipe is Pewter N6 on its outer half, Ash N5 in the
  middle and Dusk N4 on the inner (shadow) side, with a 2 px Soot N2 mouth notch and a 2 px N7 lip under it about a
  third of the way down the part that shows above the hood. T6 sits only on the 2 px top lip and a 1 px outer edge;
  the inner edge was Ink against N4 (round 8: N6). The sunk pipes in the death remains use the same metal.
- Round 7 lower half (critic A fix 2): below the knee the outer 13 px of each side of the skirt go up a step (T2 to
  T3, T3 to T4) on a slanted line, so the folds further in keep their depth; on the narrow right panel that
  takes in the lower front band as well. The linen is lit from the top: N6 on
  the upper third (its lower edge curves down at the centre), N5 in the middle, N4 only in a band at the hem; the
  cope's cast shadow and the creases are one step under the zone they cross, so N3 appears only at the hem. The
  1 px N6 ridge lines are gone; the creases start 3 px wide.
- Round 7 waterline (critic B fix 1): the water layer sits one row higher on its 2 x 2 grid and every open pixel
  next to it takes Ink: the band's ends, its lower edge on row 223 and any top edge in the open. The wake's loose
  clusters in move are left without Ink.
- Round 7 clean-up (critic A fix 3 and 5, critic B fix 3): the left back-panel fold and knee pleat start 2 px
  wide with 3 px creases (no 1 px spurs); 45 degree Ink steps are joined into stairs (isolated table); the open
  hands are flat bone with no T6 rim, three 3 px fingers with 2 px tips and an Ink gap between them past the
  knuckles; attack_crescendo_slam f3 keeps the cope 3 px out to the strike side.
- Cell 320 x 224, anchor (160, 223), art bible 5.1; keys, file names, frame counts and timings are unchanged from
  round 5. Poses are drawn on a 352 x 256 working grid and cropped by (16, 32).
- Round 6 value (critic A fix 1, critic B fix 3): the cope's lit planes go up a step. The cope body is flat T4
  (no T3 bottom band and no per-column light band); a T5 plane runs under every top-facing edge of the hood and
  shoulders with the 2 px T6 rim above it, the front panel's lit face is T5 from shoulder to knee, and each sleeve
  part carries a T5 top side, T4 body and T3 then T2 only on its hanging third. The crown pipes now take the T6 act
  rim (1 px on every edge against open air, 2 px on top edges) instead of the C5 metal highlight, so crown, hood
  and shoulders carry one unbroken T6 rim (rim continuity table). The 1 px outer rim down the cope's sides now
  runs to the hem, and the outer edge of the weed hair takes T6 rather than T5. The real-game table gives the
  numbers on the Basin's own wall under its tint; body 3:1 is out of reach of the palette there (see the note
  under that table).
- Round 6 eyes: each socket is Ink with a 2 x 2 Ember F3 eye (2 x 3 when he blazes in phase 3 and the phase shift).
- Round 6 face (critic A watch item, critic B fix 1): a drowned choirmaster's own face, not a long mask. Shorter and
  broader (a skull 21 px across over a broad jaw), in three clear planes under the top key: the brow in the hood's
  shadow (N6, N5 under the brim), the cheek facing the light (N7) with a 2 px N8 cheekbone highlight directly under
  the near eye and a sunken N5 hollow beneath it, and the jaw turning down (N6); the far side turns away in N6.
  The mouth is a wide singing oval (N2) with an N6 upper lip line and an N5 lower lip line, N7 teeth along its top
  when it opens, and two 2 px strands of T4 weed hanging from the lower lip over the chin. A small N4 nasal notch
  sits beside the nose; the soft patch right of the eye is gone.
- Round 6 cloth (critic A fix 2): the cope's front bands are one flat T2 strip; every fold wedge, crease and lit
  ridge on the cope and the linen starts at least 2 px wide; a last pass turns any remaining run of 3 px or more
  that is 1 px across into a 2 px fold (when darker or lighter than both sides) or merges it into the closer side
  (when it is a step between them). The face is left out of that pass. Streak table above.
- Round 6 idle (critic A fix 3): the cope and linen are flat fills with shaped planes that ride on the cloth (the
  T5 band follows the top edge, folds hang from points on the hem), so nothing is reshaded per column each frame.
  The idles bob on twos: the upper body holds for two frames, the hem (and in idle_p3 the hover) steps on the other
  frames, the pipes rock at 40% of round 5's swing, the weed hair sways about half as far and the ripples spread
  less, while the hands, baton and cloth outline still move every frame. Pixel change now sits at the Warden's
  level (table above).
- Round 6 attacks (critic B fix 2): on the crescendo slam's overshoot (f2) the torso rebounds 3 px while the cope
  keeps swinging 2 to 4 px further to the strike side (flare_r 8 to 12, hem shift 6 to 9), and the baton hand lifts
  with the rebound; f3 settles. The water (pool, ripples, wake, and the waterline in intro and death) is drawn on
  its own layer snapped to 2 x 2 blocks, so the waterline band is made of 2 px clusters with no 1 px dashes.
- Tells (4.3): the full Candle flash covers f0 and f1 of every tell; the counter-move happens on f1 under the
  flash; f2 rises into the pose; f3 holds it with the Ember glint. Attacks (5.5): every frame 60 to 80 ms.
- Hazards drawn into the sprite (baton-wave crest, crescendo splash crown, undertow geysers) keep the jagged edge,
  Ember F3 rim inside the Ink ring and F3 tick marks (4.3). The death splash is room water and carries no red.
- Death f6 in the Act 2 composite: the dark-then-teal block behind the sinking figure is the base of the
  background portcullis, not the sprite.

