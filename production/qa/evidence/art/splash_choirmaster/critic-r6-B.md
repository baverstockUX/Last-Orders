# Critic B (technical artist), round 6: Tidal Choirmaster splash figure

Asset: `assets/art/ui/splash/ui_splash-tidal-choirmaster_figure_128x120.png` on
`ui_splash-tidal-choirmaster_backdrop_384x96.png`. Date: 2026-12-08.

Rubric: art bible Appendix A, with 4 (colour), 5 (characters) and 8.2 (pixel rules). Still asset: overall is the mean of
criteria 1 to 8 and 10. Calibration: the passed Drowned Choirmaster and Bellwether figures, plus the shipped Cellar
Warden and Croupier's Champion cards. Scratch work in `/tmp/sp6b/` (`m.py`, a 6x crop of the wave, a per-column tone map).

## My measurements (PIL)

| Measure | Tidal r6 | Drowned (passed) | Bellwether (passed) | Cellar Warden | Croupier's Champion |
|:-|:-|:-|:-|:-|:-|
| Canvas | 128 x 120 | 128 x 120 | 128 x 120 | 128 x 120 | 128 x 120 |
| Alpha values | 0 / 255 only | 0 / 255 only | 0 / 255 only | 0 / 255 only | 0 / 255 only |
| Colours | 23 | 15 | 20 | 22 | 22 |
| Off master 32 plus T | 0 | 0 | 0 | 5 colours (own M ramp, not checked) | 6 colours (own V ramp, not checked) |
| Opaque px | 10484 | 9886 | 9797 | 11081 | 8056 |
| Bbox (x2, y2 exclusive) | 0,2,127,118 | 1,2,127,118 | 1,2,125,118 | 0,13,126,118 | 0,2,128,118 |
| Orphans (no same-colour 8-neighbour) | 0 | 0 | 0 | 24 | 35 |
| Single px (no same-colour 4-neighbour) | 114 | 118 | 118 | 183 | 216 |
| Edge px Ink / non-Ink | 617 / 125 (all non-Ink on row 117) | 617 / 122 | 580 / 122 | 339 / 158 | 561 / 129 |
| Non-Ink under 1.5:1 vs backdrop median luminance, all rows | 26.1 % | 23.3 % | 19.6 % | 32.3 % | 33.7 % |
| Same, rows 72 to 117 | 37.2 % | 32.3 % | 25.4 % | 45.7 % | 41.1 % |

Tidal palette: C1 to C6, F1 F2 F3, N1 to N8, T1 to T6. Throat F1 10 px, F2 2 px; eyes F3 8 px.

Wave (C ramp), 3389 px, 32.3 % of the figure:

| Tone | px | % of wave | Contrast vs backdrop median |
|:-|:-|:-|:-|
| C1 | 330 | 9.7 | 1.08 |
| C2 | 726 | 21.4 | 1.42 |
| C3 | 1198 | 35.3 | 2.21 |
| C4 | 718 | 21.2 | 4.02 |
| C5 | 236 | 7.0 | 7.62 |
| C6 | 181 | 5.3 | 12.9 |

Wave under 1.5:1: 31.2 % (r5 40.0 %).

Wave clusters (4-connected, same tone): 1 of 1 px (the C1 separator at (38,76)), 18 of 2 px, 17 of 3 px, 9 of 4 px,
38 of 5 px or more.

Banding, per column, first transition going down:
- C4/C3 to C3/C2: 3 px in 21 of 50 columns (42 %), then 41 px 8, 1 px 6, 2 px 5. Below half, but more concentrated
  than r5 (30 %): the C4 ridge backs and C2 faces on the right half of the face run as near-parallel diagonals.
- C3/C2 to C2/C1: 2 px in 6 of 19; no dominant offset. The r5 C1 trough and its parallel strata are gone.

Foam line (top C6 row per column, x 40 to 125) step runs: 1, 1, 1, 2, 3, 3, 3, 3, 4, 10, 2, 2, 2, 4, 5, 13, 3, 2, 5, 7,
7, 3. The curve into the curl steps cleanly (1, 1, 1, 2, 3, 3, 3, 3, 4); the two swells flatten it into 10 px and
13 px shelves followed by short 2 px runs, so the line is not one consistent run sequence.

metrics.md verified: colours, 0 off-palette, binary alpha, opaque count, bbox, 0 orphans, 114 single pixels, the 125
open pixels on row 117, F1/F2/F3 counts, every wave tone count and share, the 31.2 / 26.1 / 37.2 % contrast figures and
both banding tallies all match my numbers exactly.

## Visual read

- 1x (sheet and in-game entrance banner): the wave is now one body of water with a pale curling lip over a dark tube,
  rising from the near corner into the curl. It reads as a wave at a glance where r5 read partly as hills. Face, red
  eyes and the pipe crown still lead; the wave is lighter and clearly separated from the banner's dark panel.
- 6x over the backdrop: the lip (C6 top, C5 body, C4 underside, N8 peak) and closed C1 tube give the curl real volume.
  The claw, baton and cuff stand clear of the water. Two weaknesses: the curl's outer back (about x 1 to 27, rows 84 to
  110) is one flat C3 mass of roughly 700 px with only the C5/C6 rim at its top, so that part of the water has one tone,
  not three; and the four ridges on the face are long, similar-slope C4 over C2 streaks that read a little as combed
  stripes rather than swell at 3x and above.

## Criteria

| # | Criterion | Score | Note |
|:-|:-|:-|:-|
| 1 | Palette discipline | 8 | 0 off-palette, one accent ramp (T). Master C as water is the bible's own use; C6 foam now 5.3 %, C4 lit backs 21 %, the ramp is used in order. Red throat small. |
| 2 | Silhouette and readability | 8.5 | Pipe crown dominant; the single curl is a clearer "Veteran wave" read at 1x than r5's humps. |
| 3 | Scale, grid and technical fit | 8.5 | Canvas, naming, binary alpha, open foot row as on both siblings. Wave touches column 0 (siblings start at 1), trivial. |
| 4 | Outline and line quality | 8 | Ink closed; the curl is parted from the cope rim. The foam line's swell shelves (10 and 13 px then 2 px runs) break the curve's step rhythm slightly. |
| 5 | Pixel cleanliness | 7.5 | 0 orphans, one deliberate 1 px cluster; the r5 trough strata are gone. The face ridges hold a 3 px offset in 42 % of columns and read as near-parallel streaks at 3x and above. |
| 6 | Light, form and material | 8 | Lit lip, dark tube, lit ridge backs, foam over the whole crest; water clearly distinct from cloth, bone and metal. The curl's flat C3 back is the one under-modelled area. |
| 7 | Value hierarchy in context | 8 | Lower-card low-contrast share 37.2 % (r5 42.3 %), between the passed pair (32.3 / 25.4 %) and the shipped Warden and Champion (45.7 / 41.1 %). In game the face leads, the wave second. |
| 8 | Style and set consistency | 8 | Same rig and figure as the passed pair, same crop; the C-ramp wave is the Veteran marker, not drift. |
| 10 | Originality and world fit | 8.5 | A curling Act 2 wave is a strong Veteran motif tied to the drowned choir; no game IP resemblance, no text. |
| | **Overall** | **8.11** | Ships under the rule (8.0 or better, none below 6). Lowest: 5 at 7.5. |

## Optional polish (not required to ship)

1. Vary the face ridges: change the slope of one or two by a step, and widen or narrow their C2 faces unevenly (for
   example 2, 4, 3 px rather than a recurring 3 px offset), so the right half reads as swell rather than combed stripes.
2. Give the curl's outer back a second tone: a C4 lit band 2 to 3 px under its C5 rim and a C2 shadow where it turns
   under towards the tube, to break the flat 700 px C3 mass.
3. Ease the two swells into the foam line with 4 to 6 px runs either side instead of a flat shelf and 2 px steps.
