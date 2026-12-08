# Critic B (technical artist), round 5: Tidal Choirmaster splash figure

Asset: `assets/art/ui/splash/ui_splash-tidal-choirmaster_figure_128x120.png` on
`ui_splash-tidal-choirmaster_backdrop_384x96.png`. Date: 2026-12-08.

Rubric: art bible Appendix A, with 4 (colour), 5 (characters) and 8.2 (pixel rules). Still asset: overall is the mean of
criteria 1 to 8 and 10. Calibration: the passed Drowned Choirmaster and Bellwether figures, plus the shipped Cellar
Warden and Croupier's Champion cards. Scratch work in `/tmp/sp5b/` (`m.py`, `b.py`, 8x crop over the real backdrop).

## My measurements (PIL)

| Measure | Tidal r5 | Drowned (passed) | Bellwether (passed) | Cellar Warden | Croupier's Champion |
|:-|:-|:-|:-|:-|:-|
| Canvas | 128 x 120 | 128 x 120 | 128 x 120 | 128 x 120 | 128 x 120 |
| Alpha values | 0 / 255 only | 0 / 255 only | 0 / 255 only | 0 / 255 only | 0 / 255 only |
| Colours | 23 | 15 | 20 | 22 | 22 |
| Off master 32 plus T | 0 | 0 | 0 | 5 (own accent ramp, not checked) | 6 (own accent ramp, not checked) |
| Opaque px | 10322 | 9886 | 9797 | 11081 | 8056 |
| Bbox (x2, y2 exclusive) | 0,2,127,118 | 1,2,127,118 | 1,2,125,118 | 0,13,126,118 | 0,2,128,118 |
| Orphans (no same-colour 8-neighbour) | 0 | 0 | 0 | 24 | 35 |
| Single px (no same-colour 4-neighbour) | 128 (2 in the wave) | 118 | 118 | 183 | 216 |
| Edge px Ink / non-Ink | 626 / 125 | 617 / 122 | 580 / 122 | 339 / 158 | 561 / 129 |
| Non-Ink, under 1.5:1 vs backdrop median luminance, all rows | 29.1 % | 23.3 % | 19.6 % | 32.3 % | 33.7 % |
| Same, rows 72 to 117 | 42.3 % | 32.3 % | 25.4 % | 45.7 % | 41.1 % |

Tidal palette: C1 to C6, F1 F2 F3, N1 to N8, T1 to T6. Throat F1 10 px, F2 2 px; eyes F3 8 px. All 125 non-Ink edge
pixels are row 117 (C3 107, C2 18), with Ink at the two corners: the open foot row now matches both passed siblings
(122 each). The left wave touches column 0 where the siblings start at column 1; the edge there is Ink.

Wave (C ramp, rows 74 to 117), 3161 px, 30.6 % of the figure:

| Tone | px | % of wave | % of figure | Contrast vs backdrop median |
|:-|:-|:-|:-|:-|
| C1 | 554 | 17.5 | 5.4 | 1.08 |
| C2 | 710 | 22.5 | 6.9 | 1.42 |
| C3 | 1489 | 47.1 | 14.4 | 2.21 |
| C4 | 121 | 3.8 | 1.2 | 4.02 |
| C5 | 203 | 6.4 | 2.0 | 7.62 |
| C6 | 84 | 2.7 | 0.8 | 12.9 |

Wave under 1.5:1: 40.0 % (r4 critic B target was under 45 %).

Banding, per column, first transition going down:
- C4/C3 to C3/C2 offset: 3 px in 15 of 50 columns (30 %), then 2 px 10, 4 px 8, 5 px 4, a tail to 15 px. No fixed
  offset in more than half the columns: the r4 banding fix holds.
- C3/C2 to C2/C1 offset: 8 px in 20 of 69, 6 and 7 px 12 each; 64 % of columns fall in 6 to 8 px. The dark band still
  loosely follows the surface, though no longer as a locked copy.
- Wave clusters: 2 of 1 px (the deliberate C1 separators at (32,76) and (33,77)), 17 of 2 px, 6 of 3 px, 1 of 4 px,
  30 of 5 px or more. r4 had 42 one-pixel clusters.

metrics.md verified: tone shares, wave size, 0 orphans, 128 single pixels, F1/F2 counts, the open row 117 and the
40.0 % wave figure all match. My column counts differ slightly (50 and 69 shared columns against 54 and 71) and my
contrast method (median luminance rather than median colour) gives 29.1 / 42.3 % against its 32.6 / 43.4 %; the
direction and the comparison with the siblings are the same.

## Visual read

- 1x (sheet and in-game entrance): pipe crown, bone face and red eyes lead; the wave now reads as water with a pale
  curling lip on the far side and two lifted swells, and sits lighter than r4's navy slab. In game it no longer merges
  into the panel base.
- 3x / 8x: the curl is parted from the cope's T6 rim by the C1 pair and the tube closes to the face, so the crest is its
  own shape. Both lower swells have readable C6 over C5 caps; the near cap sits clear of the shadow cut. Lit C3 backs
  against C1/C2 faces give real volume.
- Remaining weakness: the foreground chop's C1 trough is a near-continuous dark line from x 10 to about 95 at rows 106
  to 107, running parallel to the C1 band under the middle swell above it. At 8x the lower third reads a little as
  stacked strata. At 1x it is not noticeable.

## Criteria

| # | Criterion | Score | Note |
|:-|:-|:-|:-|
| 1 | Palette discipline | 8 | 0 off-palette, one accent ramp (T). Master C for water is the bible's own use (C1 deep water, C6 glints); red throat stays small. |
| 2 | Silhouette and readability | 8.5 | Pipe crown dominant; the curl and two capped swells say "rising wave" at 1x. |
| 3 | Scale, grid and technical fit | 8.5 | Canvas, naming, binary alpha; open foot row now matches the siblings. Wave touches column 0 (siblings start at 1), trivial. |
| 4 | Outline and line quality | 8 | Ink closed, only the foot row open; curl separated from the rim; chop steps 1, 2, 3 and 3, 2, 1. Swell-top runs still slightly mixed. |
| 5 | Pixel cleanliness | 7.5 | 0 orphans, 2 deliberate 1 px wave clusters (from 42). Banding broken on the C3 band; the C1 band and chop trough still run parallel to the surface. |
| 6 | Light, form and material | 8 | Lit backs, dark faces, a tube and foam caps (C6 84 px, up from 52); water, cloth, bone and metal clearly different. |
| 7 | Value hierarchy in context | 7.5 | Face leads in game; wave under-1.5:1 share 40 %. Lower-card low-contrast 42 % against 32 / 25 % on the passed pair, but inside the shipped Warden (46 %) and Champion (41 %) range. |
| 8 | Style and set consistency | 8 | Same rig and figure as the passed pair, same open crop; the C-ramp wave is the Veteran marker, not drift. |
| 10 | Originality and world fit | 8.5 | A breaking wave is a clean Act 2 Veteran marker; no IP resemblance, no text. |
| | **Overall** | **8.06** | Ships under the rule (8.0 or better, none below 6). Lowest: 5 and 7 at 7.5. |

## Optional polish (not required to ship)

1. Break the chop's C1 trough into two or three pieces (gap it where the humps peak) and move the C2/C1 join under the
   middle swell by 1 to 2 px in a few columns, so the lower third stops reading as parallel strata at 3x and above.
2. Lift a few more C2 pixels on the far-left swell back to C3 to bring rows 72 to 117 nearer the passed pair's
   low-contrast share.
