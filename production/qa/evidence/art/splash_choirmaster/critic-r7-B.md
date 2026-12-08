# Critic B (technical artist), round 7: Tidal Choirmaster splash figure

Asset: `assets/art/ui/splash/ui_splash-tidal-choirmaster_figure_128x120.png` over
`ui_splash-tidal-choirmaster_backdrop_384x96.png`. Rubric: art bible Appendix A, with 4.1 to 4.6, 5.1 and 8.2.
Calibration: the passed Drowned Choirmaster and Bellwether figures, measured with the same script. Scratch: `/tmp/sp7b/`.

## Measurements (my own, PIL)

| Measure | Tidal r7 | Drowned (passed) | Bellwether (passed) |
|:-|:-|:-|:-|
| Colours | 23 | 15 | 20 |
| Off-palette (master 32 plus ramps) | 0 | 0 | 0 |
| Accent ramps | T only | T only | T only |
| Alpha values | 0, 255 only | 0, 255 only | 0, 255 only |
| Opaque px | 10483 | 9886 | 9797 |
| Bbox (inclusive) | 0,2 to 126,117 (127 x 116) | 1,2 to 126,117 | 1,2 to 124,117 |
| Orphans (no same-colour 8-neighbour) | 0 | 0 | 0 |
| Singles (no same-colour 4-neighbour) | 115 | 118 | 118 |
| Non-Ink edge px | 125, all on row 117 | 122, row 117 | 122, row 117 |
| Non-Ink px under 1.5:1 vs backdrop median (lum 0.0094), whole figure | 22.6 % | 23.3 % | 19.6 % |
| Same, rows 72 to 117 | 30.7 % | 32.3 % | 25.4 % |

Wave (master C ramp, 3349 px): C1 187, C2 521, C3 1727 (51.6 %), C4 567, C5 192, C6 155. These match `metrics.md`
round 7 exactly; the only discrepancy is cosmetic (metrics gives the bbox as PIL's exclusive 127,118).

Wave clusters (4-connected, per tone): 38 of 5 px or more, 9 of 4, 15 of 3, 18 of 2, 2 of 1. The two singles are
the C1 separators at (36,74) and (37,75), a diagonal pair between the hook and the cope rim: deliberate, not orphans.

Banding: vertical tone transitions in the wave are led by C4/C3 (118), C6/C5 (116), C5/C4 (116). C4/C3 followed by
C3/C2 in the same column: 1 px offset in 15 columns, 2 px in 8, 4 px in 1, all in the curl's top (rows 70 to 75),
where C6, C5, C4, C3 and C2 stack as concentric rings round the hollow. On the face the ridges go C4 straight to C2,
so the r6 parallel 3 px offsets are gone. The crest carries a 1 px C6 over 1 px C5 rim the full length of the
diagonal, which is the 2 px boss rim the bible asks for, not banding.

Tone map (rows 89 to 117): the C3 field is one flat mass across the curl's back below row 96 (x 1 to about 40) and the
lower middle (x about 25 to 80, rows 96 to 117), broken only by the three ridges. C4 lights the curl's back only in
x 1 to 6, rows 81 to 95; below row 96 the left side is C3 down to the C2/C1 pocket at the foot.

Viewed: my 4x composite over the backdrop, a 6x crop of the wave, the r6/r7 sheet and the in-game entrance capture.

## Criteria

| # | Criterion | Score | Note |
|:-|:-|:-|:-|
| 1 | Palette discipline | 8 | 0 off-palette, one accent ramp. Master C for the water against the T figure is a clean material split, ramp used in order. C3 doing half the wave is the one weak point. |
| 2 | Silhouette and readability | 8.5 | Pipe crown and skull dominant at 1x and in the banner; the curl reads as a wave rising round him. |
| 3 | Scale, grid and technical fit | 8.5 | Canvas, naming, binary alpha, open foot row identical to siblings. Ink at column 0 (siblings start at 1), trivial. |
| 4 | Outline and line quality | 8 | Ink closed except the shared open foot row. Foam line steps now run 1, 2, 2, 3, 3 to 7 with no shelf; the hook tapers 3, 2, 1 px cleanly. |
| 5 | Pixel cleanliness | 8 | 0 orphans, 2 deliberate separators, small clusters all 2 px. Face ridges no longer comb. Residual: the concentric five-tone rings in the curl's top (1 px offsets in 15 columns) read slightly as rings at 4x. |
| 6 | Light, form and material | 7.5 | Lit crest rim, tapered lip, C2 back wall and turned-under floor give the curl real volume, and the ridges have lit backs and shadowed faces. But C3 rose from 35 % to 52 % of the wave: the lower middle and the curl's back below row 96 are one flat tone, so most of the water is one value, not three plus highlight. |
| 7 | Value hierarchy in context | 8 | Lower-card low-contrast share 30.7 %, now below the passed Drowned (32.3 %). In game the face and red eyes lead, the wave second, and it holds against the dark panel. |
| 8 | Style and set consistency | 8 | Same rig, crop and detail level as the passed pair; the C-ramp wave is the Veteran marker. |
| 10 | Originality and world fit | 8.5 | A curling Act 2 wave round a drowned choirmaster; no IP resemblance, no text. |
| | **Overall** | **8.11** | Mean of nine. Ships under the rule (8.0 or better, none below 6). Lowest: 6 at 7.5. |

## Optional polish (not required to ship)

1. Break the C3 field: carry the curl back's C4 band on below row 96 for another 6 to 10 rows, and add one broad,
   low C4 swell (or a 2 to 3 px C2 trough) across the lower middle, x about 30 to 70, rows 108 to 114, so the 1727 px
   of C3 comes down towards 40 % of the wave.
2. Soften the curl-top rings: drop the C3 row inside the lip in alternate columns (C4 straight to C2 there) so the five
   tones stop stacking as concentric 1 px bands.
3. Start the wave at column 1 to match the siblings' left margin.
