# Drowned Choirmaster v2: critic B, round 7

Lens: technical artist and animation. Rubric: art bible Appendix A, with 4, 5.1, 5.4, 5.5 and 8.2. Calibration: the shipped Cellar Warden. All numbers below are my own PIL measurements (scripts in /tmp/r7b); metrics.md was checked against them, not taken on trust.

## Measurements

### Palette and alpha (all 17 strips)

- Off-palette pixels against master 32 plus the six accent ramps: **0** in every strip. Ramp used: Drowned Teal T only.
- Colours: 16 per strip (C6, F3, N1 to N8, T1 to T6), plus F6 on the six tell strips (17). Matches metrics.md.
- Alpha other than 0 or 255: **0**.
- Tells: frames 0 and 1 of every windup are 88 to 90% Candle N8 (the 2 frame Candle flash of 4.3), then an F3 and F6 glint on the held frame. Correct order.
- Warden for comparison: 16 colours, Cellar Mould M plus Oak W, 0 off-palette.

### Scale, canvas and floor contact

- Cell 320 x 224, anchor (160, 223), file names follow 8.4.
- Bounding height (ripples included): idle_p1 175 to 177, idle 175 to 177, move 174 to 176 (spec 176). idle_p3 192 to 196 with hover and halo, which is intended.
- Lowest opaque row is **223 in every frame of every strip**. Feet never lift off the anchor row, including attacks and death.
- Opaque pixels on row 223: 62 to 126 per frame (robe hem plus ripples); the Warden 2 to 54. The Choirmaster's floor contact is a wide skirt, so it reads as planted.

### Outline continuity and Ink use

Edge pixel = opaque pixel with a transparent 4-neighbour.

| Strip | Edge pixels that are Ink N1 | Ink pixels doubled behind the edge, per frame | Interior Ink not touching the edge, per frame | 2 x 2 Ink blocks, whole strip |
|:-|-:|:-|:-|-:|
| idle | 100.0% | 82 to 95 | 160 to 214 | 135 |
| idle_p1 | 100.0% | 50 to 100 | 150 to 190 | 100 |
| idle_p3 | 93.6% (halo and hover effects) | 133 to 187 | 73 to 150 | 147 |
| move | 95.9% (floor ripples) | 99 to 119 | 174 to 210 | 116 |
| attack strips | 97.5 to 100% | 74 to 146 | 129 to 501 | 66 to 132 |
| windup_final_verse | 69.6% (T5 and T6 ring, uninked VFX) | 74 to 193 | 92 to 209 | 87 |
| Warden idle | 99.9% | **0** | 3 to 12 | **0** |

The body outline is closed and fully Ink. The departure from 8.2 is inside it: 50 to 190 Ink pixels per frame sit directly behind the edge Ink (a 2 px outline in places), and 2 x 2 solid Ink blocks occur 53 to 147 times per strip against 0 to 2 on the Warden. Some interior Ink is legitimate deepest shadow (hood void, mouth, eye sockets), but 8.2 asks for interior lines in the local material's darkest tone, not Ink, and the Warden does exactly that.

### Isolated pixels (no same-colour 4-neighbour, share of opaque)

0.02% (death) to 0.27% (attack_crescendo_slam); idles 0.05 to 0.06%. Warden 0.76 to 1.06%. Matches metrics.md. Far under the 1.0% target; if anything the fills are flatter than the Warden's hand texture.

### Frame-to-frame change

| Animation | frame_ms | Pixel change per step (%) | Shape residual, best shift of 4 px removed (%) |
|:-|:-|:-|:-|
| idle_p1 | 8 x 120 | 25.0 to 32.3 | 7.4 to 10.3, mean 9.1 |
| idle | 8 x 120 | 26.2 to 34.6 | 6.4 to 8.1, mean 7.1 |
| idle_p3 | 8 x 120 | 22.8 to 34.5 | 6.5 to 8.0, mean 7.4 |
| move | 6 x 100 | 48.1 to 53.4 | 10.1 to 14.6 |
| attack | 70, 70, 80, 80 | 77 to 86 | 32.5, 20.9, 37.0 |
| attack_baton_wave | 60, 80, 80, 80 | 70 to 81 | 29.8, 30.9, 32.9 |
| attack_crescendo_slam | 60, 80, 80, 80 | 71 to 87 | 46.0, 22.7, **14.4** |
| hurt | 2 x 80 | 67.9 | 24.5 |
| death | 9 x 100, 400 hold | 49 to 87 | 28.7 to 43.7 |
| Warden idle | 8 x 120 | 11.4 to 36.7 | 0.5 to 16.0 (two near-held steps) |

No duplicated frames (nothing under 5% pixel change). The generic idle and idle_p3 sit under the 8 to 12% lead target for outline motion, so the robe reads a touch stiff. The crescendo slam's last step (14.4%) is the weakest recovery in the set.

### Tell timing and silhouettes

Held tell frame against its idle f0: windup 37.5%, baton wave 35.5%, summon wisps 37.9%, undertow 39.9%, crescendo slam 34.8%, final verse 47.4% (Warden 49.0%). Special tells against each other: lowest crescendo slam against final verse 35.2%, highest undertow against summon wisps 54.8%. Every pair clears 30%. All identical to metrics.md.

Tell totals: windup 620 ms; specials 700, 820, 1000, 660, 1220 ms. Every special clears the 500 ms boss minimum in 5.5.

### In-game contrast (2x captures, teal gloom, boss at lerp(tint, white, 0.65))

Relative luminance, WCAG ratio.

| Capture | Wall behind (median L) | Robe body median | Robe body 10th percentile | Left silhouette edge against wall just outside |
|:-|-:|-:|-:|-:|
| p1 | 0.0023 | **2.85:1** | 1.28:1 | **2.83:1** |
| p3, above water | 0.0088 | **2.54:1** | 1.14:1 | 8.9:1 (hits the grey baton arm) |
| p3, under the water line | 0.0121 | **2.07:1** | 1.30:1 | 1.96:1 |

The Ink outline against the wall is 1.03:1 in p1, so it vanishes and the silhouette is carried by the robe fill alone. Rim pixels (T5, T6, C6, the grey under-robe and face) do clear 3:1 (boss 99th percentile L 0.45 in p1), so 4.5 is met by the rim but not by the body mass. In p1 the lectern prop covers the centre of the lower robe. In p3 the flood overlay pulls the hem to about 2:1. The boss is plainly readable in both captures, and the red eyes pull the eye first, but the body competes with the gloom.

## Criteria

| # | Criterion | Score | Basis |
|:-|:-|-:|:-|
| 1 | Palette discipline | 8.5 | 0 off-palette, one ramp, F3 eyes and glint, 2 frame Candle flash exactly as 4.3. Ink doubles as interior shading, which costs a little. |
| 2 | Silhouette and readability | 8.5 | Pipe crown, hood and cone robe read at 1x; tells 34.8 to 47.4% from idle, specials 35.2 to 54.8% apart. |
| 3 | Scale, grid and technical fit | 8.5 | 175 to 177 px against 176, canvas, anchor, naming, binary alpha, row 223 in every frame. |
| 4 | Outline and line quality | 7.5 | Closed Ink outline, but doubled to 2 px in places (53 to 147 Ink 2 x 2 blocks per strip, Warden 0) and Ink used for interior lines against 8.2. |
| 5 | Pixel cleanliness | 8.0 | Isolated pixels 0.02 to 0.27%, well under the Warden; clusters clean. Large flat fills read slightly vector rather than hand-placed. |
| 6 | Light, form and material | 7.5 | Top key consistent, T ramp robe with T5 and T6 rim, but the grey under-robe and pipes are near-flat; fewer than 3 tones plus highlight on several masses. |
| 7 | Value hierarchy in context | **7.0** | Body 2.54 to 2.85:1 and edge 2.83:1 against the wall, 2.07:1 under the water line; outline invisible on the wall (1.03:1). Rim passes 3:1, mass does not. |
| 8 | Style and set consistency | 7.5 | Proportions and timing match the boss set, but heavier Ink and smoother fills drift from the Warden's selective outline and texture. |
| 9 | Animation | 8.0 | Counts and timings exact to 5.5 for boss idle, tells, attacks and hurt; flash then glint; feet planted; no boiling. Idle outline motion 7.1 to 7.4% (under 8 to 12% lead target); slam recovery 14.4%. Death 10 frames against the Warden's 8, acceptable. |
| 10 | Originality and world fit | 8.5 | Drowned choir, organ pipes, baton and lectern belong to Act 2; Drowned Teal used as briefed; no IP resemblance. |

## Overall

Sum 79.5 over 10: **7.95**. Lowest criterion: 7 (value hierarchy in context, 7.0). No criterion below 6; automated palette check passed.

**Verdict: does not ship this round** (under 8.0 by 0.05). The gap is narrow and almost entirely in context contrast and Ink use, not in the drawing or the timing.

## Fixes (ranked)

1. **Body contrast against the wall (criterion 7).** Lift the robe mass to 3:1 against the basin wall. Cheapest route: raise the boss modulate from lerp(tint, white, 0.65) to about 0.75 to 0.8, or move the outer robe one step lighter (T3 to T4 for the lit side) so the median clears 3:1. Then re-measure the left edge, which is 2.83:1 in p1.
2. **Under the water line (criterion 7).** The flood overlay drops the hem to 2.07:1 in p3. Draw the water tint lighter over the boss, or keep T5 rim pixels on the hem contour so the silhouette survives the overlay.
3. **Thin the doubled outline and remove interior Ink (criteria 4 and 8).** Take the 2 x 2 Ink blocks down to single-pixel outline, and redraw interior fold lines in T1 or N2 per 8.2. Keep Ink only for true voids (hood interior, mouth). Target: 2 x 2 Ink blocks near the Warden's 0 to 2 per strip.
4. **Tone the grey under-robe and pipes (criterion 6).** Give each a clear 3 tones plus highlight under the top key; at present they read as one flat value at 1x.
5. **Idle robe motion and slam recovery (criterion 9, advisory).** Add hem drift to idle and idle_p3 to bring outline motion into 8 to 12% per step; give attack_crescendo_slam's last step more follow-through than 14.4%.
