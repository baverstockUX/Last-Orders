# Drowned Choirmaster v2: critic B, round 8

Lens: technical artist and animation. Rubric: art bible Appendix A, with 4, 5.1, 5.4, 5.5 and 8.2. Calibration: the shipped Cellar Warden. All figures below are my own PIL measurements (scripts in /tmp/r8b); where they match `metrics.md` I say so.

## Measurements

### Source strips (17 strips, 96 frames)

| Check | Choirmaster | Cellar Warden | Note |
|:-|:-|:-|:-|
| Off-palette pixels | 0 | 0 | Master 32 plus T only; 17 colours (Warden 16, master plus M). Matches metrics. |
| Alpha other than 0 or 255 | 0 | 0 | Binary alpha in every frame. |
| Opaque pixels on the top, left or right cell border | 0 | 0 | Nothing clipped. |
| Floor contact (lowest opaque row) | 223 in all 96 frames | 223 in all frames | Anchor (160, 223) honoured, including intro, phase shift, hurt and death. |
| Idle figure top row | 47 to 49 (height 175 to 177, spec 176) | 80 to 81 (144, spec 144) | idle_p3 top 28 to 32 with the hover and halo, bottom still 223. |
| Tone share, top five | T4 20.8%, N8 11.9% (tell flashes), T2 10.3%, T3 8.4%, N4 8.1% | N3, N8, N2, W2, W1 | T4 still does a fifth of the work. |
| Warm pixels | F3 0.4%, F6 under 0.1% | F3 0.1% | Eyes and glints only, as 4.4 requires for Act 2. |

### Outline (8.2)

| Strip | Outer boundary that is Ink, worst frame | Ink 2 x 2 blocks per frame | Ink just inside the outer Ink (doubling) per frame | Interior Ink per frame |
|:-|-:|-:|-:|-:|
| idle_p1 | 100% | 1.0 | 2 | 99 |
| idle | 100% | 2.8 | 3 | 107 |
| idle_p3 | 91% | 1.0 | 2 | 100 |
| move | 95% | 1.7 | 2 | 109 |
| windups (5 specials and generic) | 100% (final verse 63%, ring effect) | 1.7 to 7.5 | 13 to 30 | 145 to 172 |
| attack_crescendo_slam | 100% | 11.0 | 18 | 318 |
| death | 78% (debris) | 1.1 | 2 | 89 |
| Cellar Warden, all strips | 63% to 100% | 0.0 to 0.5 | 2 to 4 | 12 to 40 |

The doubled 2 px Ink that I flagged in round 7 (53 to 147 blocks per strip) is now at or near the Warden's level in the loops (8 to 22 per strip). Interior Ink is still three to four times the Warden's: 8.2 asks interior lines to use the local material's darkest tone, not Ink.

### Pixel cleanliness

Isolated pixels (no same-colour 4-neighbour, share of opaque): 0.12% to 0.35% per strip, 0.00% to 0.05% with Ink excluded. Warden 0.76% to 1.06%. Matches metrics.

### Frame-to-frame change

Shape residual (silhouette union difference after the best rigid shift of up to 4 px, loops closed), matching metrics to the decimal:

| Animation | Per step (%) | Mean | Warden |
|:-|:-|-:|-:|
| idle_p1 | 10.1 9.1 6.6 10.0 8.4 10.2 7.0 9.7 | 8.9 | idle 0.5 to 16.0, mean 7.3 |
| idle | 10.8 10.8 9.2 11.8 9.6 9.0 10.8 11.2 | 10.4 | |
| idle_p3 | 9.6 9.5 9.7 11.8 11.0 11.0 8.5 9.6 | 10.1 | |
| move | 12.5 11.0 14.6 11.2 9.3 12.2 | 11.8 | 9.4 to 22.8 |
| attacks | 20.6 to 45.8 | 30 to 31 | 34.6 to 46.4 |

All three idles are now inside the 8 to 12% lead band (round 7: 7.1 to 7.4%), with no step reading as a held frame and none as a boil. The Warden's idle has two near-held steps (0.5%), so the Choirmaster is the smoother loop. Raw per-pixel change in the idles is 22 to 47%, which is shading travelling with the breath, not noise (isolated pixels stay near zero).

### Tells

| Tell | Against | Silhouette change | Glint (F3 + F6) on held frame | Frame 0 Candle share | Total ms |
|:-|:-|-:|-:|-:|-:|
| windup | idle | 37.8% | 76 | 89% | 620 |
| baton_wave | idle_p1 | 35.4% | 76 | 89% | 700 |
| summon_wisps | idle_p1 | 36.9% | 76 | 89% | 660 |
| undertow | idle_p1 | 40.5% | 522 | 89% | 1000 |
| crescendo_slam | idle | 35.0% | 75 | 89% | 820 |
| final_verse | idle_p3 | 47.7% | 96 | 88% | 1220 |

Warden windup against idle: 49.0%. Special tells against each other: lowest pairs crescendo/final verse 36.0%, crescendo/wisps 36.2%, baton/wisps 39.4%; all above the 30% lead target. Every special has its own tell of 500 ms or more (5.5 boss row). Candle flash then F3 glint, per 4.3. Matches metrics.

### Timing against 5.5

Idles 8 x 120 ms (boss row exact). Move 6 x 100. Attacks 4 frames at 60 to 80 ms with a smear frame. Hurt 2 x 80. Death 10 x 100 plus a 400 ms hold, against the Warden's 8 x 80 plus 500 (no boss death row; the enemy row asks 6 to 8 at 80): mild drift, not a fault.

### In-game contrast (round 8 captures, halved to 1x)

I located the sprite in each capture by matching the tinted frame (lerp 0.8 boss lift, per-channel 0.871 / 0.897 / 0.907) against the capture: basin_p1 shows windup_undertow f3, flipped, anchor (536, 327), 80% sample match; basin_p3 shows move f0, flipped, anchor (405, 327), 68% (the rest is under water or behind props). Body = visible non-Ink sprite pixels; wall = non-sprite pixels in a 5 px ring; edge = the first non-Ink pixel inside the outer Ink, against the local wall median in a 9 x 9 window.

| Capture | Wall median L | Body median vs wall | Body mean vs wall | Body at 3:1 or better | Edge at 3:1 | Edge median | Edge 10th pct | Ink vs wall |
|:-|-:|-:|-:|-:|-:|-:|-:|-:|
| basin_p1 | 0.0023 | 3.28:1 | 3.66:1 | 53% | 74% | 8.84 | 2.70 | 1.01:1 |
| basin_p3 (above water) | 0.0026 | 2.77:1 | 3.50:1 | 50% | 98% | 10.75 | 5.14 | 1.01:1 |

Per tone against this wall: T5 5.85, N6 5.06, T4 3.26, N5 2.79, T3 1.97, N4 1.72, T2 1.34. The body median sits on the T4/N5 threshold, which is why it flips between 3.28 and 2.77 between captures; metrics says the same and I confirm it. In basin_p1 the edge drops to 43% at 3:1 in the bottom 54 rows, where the hem sits against the pulpit and steps rather than the wall. The Ink outline is invisible against the dark wall (1.01:1); the silhouette is carried by the T5/T6 rim, which does the job: by eye both captures read the boss at once, red eyes and pale face first.

## Criteria

| # | Criterion | Score | Basis |
|:-|:-|-:|:-|
| 1 | Palette discipline | 8.5 | 0 off-palette, one ramp, warm pixels only in eyes and glints, Candle flash then F3 glint exactly as 4.3. T4 carries a fifth of all pixels. |
| 2 | Silhouette and readability | 8.5 | Pipe crown, hood and bell robe read at 1x and at 50%. Tells 35.0 to 47.7% from idle, specials at least 36.0% apart. |
| 3 | Scale, grid and technical fit | 8.5 | 175 to 177 px against 176, canvas, anchor, naming, binary alpha, row 223 in all 96 frames, nothing clipped. |
| 4 | Outline and line quality | 7.5 | Doubled Ink now down to Warden level in the loops (1 to 3 blocks per idle frame), a clear gain. Interior lines still drawn in Ink (89 to 172 px per frame, 318 in the slam; Warden 12 to 40) against 8.2's selective outline. |
| 5 | Pixel cleanliness | 8.0 | 0.12 to 0.35% isolated, under the Warden; clusters clean, no artefacts. Large flat fills read slightly vector. |
| 6 | Light, form and material | 7.5 | Consistent top key and full T5/T6 rim; bone, metal and cloth separate. The cloak is still a broad flat T4 field and the grey under-robe has little top-lit plane. |
| 7 | Value hierarchy in context | 7.5 | Up from 7.0: body median 3.28:1 (p1) and 2.77:1 (p3), half the body at 3:1, rim edge 98% at 3:1 on the wall. Ink outline 1.01:1 and the hem at 43% against the pulpit keep it short of 8. |
| 8 | Style and set consistency | 7.5 | Same timing grid, outline weight and bone-and-ramp scheme as the Warden; more rendered and more upright than the Warden's chunky hunched masses. |
| 9 | Animation | 8.5 | Exact boss counts and timings, tells 620 to 1220 ms each, flash then glint, smear in every attack, feet on row 223 throughout. Idle residual now 6.6 to 11.8% (mean 8.9 to 10.4), in band and steadier than the Warden. Death length drifts mildly. |
| 10 | Originality and world fit | 8.5 | Drowned choir, organ pipes, baton and lectern belong to the Basin; Drowned Teal as briefed; no IP resemblance, no text. |

## Overall

**8.05** (80.5 / 10). Lowest criteria: 4, 6, 7 and 8 at 7.5. No criterion below 7, so under the ship rule (8.0 or better, none below 6) this is a **pass** from critic B.

## Notes (non-blocking, ranked)

The asset passes, so these are polish for a later pass, not conditions.

1. **Interior Ink to material darks (criterion 4).** Recolour interior Ink lines to T1 on the cloak and N3 on the under-robe and pipes; keep Ink on the outer boundary only. Target interior Ink under 50 px per frame (Warden 12 to 40), and under 150 in the crescendo slam.
2. **One more plane in the cloak and under-robe (criteria 6 and 7).** Move a top-lit band of the cloak from T4 to T5 across the shoulders and knees, and give the under-robe a lit N6 top plane. This both adds form and pushes the body median clear of the T4/N5 threshold, so it no longer flips between 3.28:1 and 2.77:1 between captures.
3. **Hem against props (criterion 7).** The bottom 54 rows reach only 43% of edge at 3:1 where they cross the pulpit and steps in basin_p1. A T5 lip along the hem's outer edge would hold it; the pulpit placement itself is a room-side call, flagged not scored.
