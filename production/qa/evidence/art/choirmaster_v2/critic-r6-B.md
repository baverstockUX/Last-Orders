# Drowned Choirmaster v2: critic B, round 6

Lens: technical artist and animation. Rubric: art bible Appendix A, with 4, 5.1, 5.4, 5.5 and 8.2. Calibration: the shipped Cellar Warden. All numbers below are my own PIL measurements (scripts in /tmp/r6b), not copied from metrics.md.

## Measurements

### Palette and alpha (all 17 strips, 96 frames)

- Off-palette colours (master 32 plus T): **0**. Pixels with alpha other than 0 or 255: **0**. 21 colours, one accent ramp (T). Matches metrics.md.
- Calibration note: the shipped Warden strips contain 116 colours outside master plus T (probably another permitted ramp, not checked further). The Choirmaster is stricter than the reference.

### Height, anchor, cell

- Top row: idle_p1 47 to 49, idle 47 to 49, idle_p3 28 to 32 (hover and halo). Lowest opaque row is 223 in every frame of every strip. Nothing touches the top, left or right cell border. Agrees with the artist's 174 to 177 px figure (spec 176).

### Outline continuity (outer boundary pixels that are Ink N1)

| Frame set | Ink share, whole boundary (min over frames) | Ink share above row 205 (f0) |
|:-|-:|-:|
| idle_p1 | 80.6% | 100% |
| idle | 80.7% | 100% |
| idle_p3 | 72.8% | 88% (halo and hover rings) |
| move | 74.9% | 100% |
| windup_final_verse held frame | 44.1% | 52% (VFX ring, emissive) |
| Cellar Warden idle, move, windup | 99.5 to 99.8% | |

Every non-Ink boundary pixel on idle, idle_p1 and move sits in rows 205 to 223: the waterline band (T4, T5, T3, C6), 129 to 195 pixels per frame. The figure itself is fully Ink-outlined; the band is not.

### Frame-to-frame change

| Animation | Shape residual per step, best shift up to 4 px (%) | Mean pixel change |
|:-|:-|-:|
| idle_p1 | 10.2 9.1 7.5 9.7 8.5 10.1 7.3 10.0 | 29.5% |
| idle | 7.2 8.3 6.4 7.8 6.5 6.6 7.1 7.2 | 30.0% |
| idle_p3 | 7.9 8.2 7.1 8.1 8.4 8.3 7.1 8.0 | 28.7% |
| move | 13.6 10.9 14.4 11.5 10.0 12.6 | 51.6% |
| Warden idle | 13.7 9.7 9.6 9.5 16.0 0.5 0.5 3.2 | 28.3% |

No held or duplicated steps in any Choirmaster idle (the Warden has two 0.5% steps). Attack silhouette f1 to f2 on shipped frames: attack 28.1%, baton wave 31.4%, crescendo slam 22.7% (round 5: 18.8%). Slam f2 to f3 residual is 15.7%.

### Silhouette difference, tells

Held tell frame against its idle f0: windup 38.4%, baton wave 35.6%, summon wisps 38.9%, undertow 40.0%, crescendo slam 35.8%, final verse 47.4% (Warden windup 49.0%). Special tells against each other: lowest pair crescendo slam against final verse 35.2%, highest undertow against summon wisps 55.7%. Every pair clears 30%. All match metrics.md to the decimal.

Tell durations: baton wave 700, crescendo slam 820, undertow 1000, summon wisps 660, final verse 1220 ms; every special tell is 500 ms or more (5.5).

### Floor contact

- idle, idle_p1, move: rows 206 to 223 are all filled (widths 98 to 134 px), no empty row between hem and floor in any frame; bottom row 223 in every frame. Warden idle rows 206 to 223 are 54 to 67 px wide.
- idle_p3: 1 empty row in f3 and f4 (the deliberate hover); final verse held frame floats 8 rows over its ripple (deliberate).
- In-game p3: the hem goes into the water overlay and reads as standing in it; no float visible.

### Isolated pixels (no same-colour 4-neighbour, share of opaque)

idle_p1 0.50%, idle 0.68%, idle_p3 1.06%, move 0.73%, attack_crescendo_slam 1.12%, intro 1.18%, the rest 0.56 to 0.95%. Warden 0.76 to 1.05%. Three strips sit just above the 1.0% target.

### In-game contrast (round 6 lift captures, halved to 1x)

Boss pixels found by matching palette colours times the modulate lerp(room tint, white, 0.5) = (0.678, 0.743, 0.767); wall behind each pixel from `ingame_basin_wall_plate_1x.png` (aligned: 97% of pixels above the boss match).

| Shot | Body median L | Body mean L | Wall behind median L | Body median vs wall | Body mean vs wall | Outer edge at 3:1 or better | Median edge ratio | 10th pct |
|:-|-:|-:|-:|-:|-:|-:|-:|-:|
| lift_basin_p1 | 0.081 | 0.122 | 0.0015 | 2.55:1 | 3.34:1 | 71% | 7.50 | 1.74 |
| lift_basin_p3 | 0.064 | 0.089 | 0.0023 | 2.18:1 | 2.65:1 | 98% | 7.37 | 4.55 |
| round 5 (metrics.md) | 0.027 | 0.039 | 0.0015 | 1.49:1 | 1.73:1 | 74% | 3.49 | 1.51 |

On screen T4 now lands at L 0.081 and T6 at 0.332. The body roughly triples in luminance against round 5, and the rim edge is now strong (median 7.4:1). The body median still sits under 3:1 in both shots. The p1 edge figure is pulled down where the lectern prop and the red hazard posts overlap the outline; p3 (no prop) gives 98%. The 2x captures are 94 to 97% clean 2 x 2 blocks in the boss region; the misses sit under the water overlay, not on the sprite.

## Scores

| # | Criterion | Score | Note |
|:-|:-|-:|:-|
| 1 | Palette discipline | 8.5 | 0 off-palette, binary alpha, one accent ramp, F3 kept to eyes and tells. Stricter than the Warden. |
| 2 | Silhouette and readability | 8.0 | Pipe crown dominant at 1x in both shots. Tells 35.6 to 47.4% from idle, every special pair 35% or more; a little under the Warden's 49%. |
| 3 | Scale, grid and technical fit | 8.5 | Height within 1 to 2 px of 176, cell, anchor, naming exact, nothing clipped, bottom row 223 throughout. |
| 4 | Outline and line quality | 7.5 | Figure outline 100% Ink above the waterline; the band in rows 205 to 223 has no edge treatment and is 15 to 20% of the outer boundary, where the Warden is 99.8% Ink. |
| 5 | Pixel cleanliness | 8.0 | 0 off-palette, isolated share in the Warden's band; idle_p3, attack_crescendo_slam and intro just over 1.0%. Mask still has a light smudge right of the right eye at 2x in game. |
| 6 | Light, form and material | 8.0 | Top key consistent, 2 px T6 boss rim on crown, hood and shoulders, no pillow shading. Mask planes still patchy. |
| 7 | Value hierarchy in context | 7.5 | Large gain from the modulate lift: edges 7.4:1 median and 98% at 3:1 in p3. Body median 2.2 to 2.6:1 is still under 3:1, and the lectern still covers the body centre in p1. |
| 8 | Style and set consistency | 8.0 | Same build as the Warden: Ink outline, flat 4-tone materials, chunky clusters, similar idle motion range. |
| 9 | Animation | 8.0 | Counts and timings exact (idle 8 x 120, move 6 x 100, hurt 2 x 80, attacks 60 to 80 ms, special tells 660 to 1220 ms); no duplicated idle steps; feet planted. Slam body follow-through now 22.7% f1 to f2 but settles hard (15.7%). Death 10 frames is outside the enemy baseline (boss row silent). |
| 10 | Originality and world fit | 8.5 | Drowned conductor with an organ-pipe crown fits the Cistern; no IP resemblance, no text. |

## Overall

Sum 80.5 over 10: **8.05, reported as 8.1.** Lowest criteria: 4 (outline) and 7 (value in context), both 7.5. No criterion below 7. Automated palette check passed.

**Verdict: ship.** The margin stays thin; the fixes below are advisory.

## Fixes (ranked, advisory)

1. **Give the waterline band an edge.** In idle, idle_p1, idle_p3 and move (all frames), rows 205 to 223: close the band's outer ends and lower edge with Ink or T1 and merge the T5/C6 dashes into 2 px or larger clusters, so the outer boundary is Ink like the Warden's.
2. **Buy body value in the Basin.** Either lift the cope's front lit planes one step (T4 to T5) on idle_p1 and idle_p3 f0 to f7, or push the boss modulate to about lerp(tint, white, 0.65) in `src/`; and move the lectern prop off the boss's spawn line in the p1 layout. Target body median 3:1 against the wall.
3. **Tidy the stragglers.** Bring idle_p3, attack_crescendo_slam and intro under 1.0% isolated pixels, replace the smudge right of the right eye on the idle mask (all idle strips) with a 2 px N7 to N8 cheekbone, and let attack_crescendo_slam f3 keep 2 to 3 px more cope swing so f2 to f3 is not a hard stop.
