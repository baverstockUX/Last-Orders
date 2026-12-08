# Critic B (technical artist), round 4: Tidal Choirmaster figure

Asset: `assets/art/ui/splash/ui_splash-tidal-choirmaster_figure_128x120.png` on `ui_splash-tidal-choirmaster_backdrop_384x96.png`.
Rubric: art bible Appendix A, with 4 (colour), 5 (characters) and 8.2 (pixel rules). Still asset: overall is the mean of
nine criteria (9 not scored). Calibration: the passed Drowned Choirmaster and Bellwether figures (8.11 each from this
lens in round 3) and the other shipped splash figures. Scratch scripts in `/tmp/sp4b/` (m.py, w.py, c.py).

## Measurements (my own, PIL)

| Measure | Tidal r4 | Drowned (passed) | Bellwether (passed) |
|:-|:-|:-|:-|
| Colours / off-palette | 23 / 0 (master 32 plus T) | 15 / 0 | 20 / 0 |
| Alpha values | 0 and 255 only | 0 and 255 only | 0 and 255 only |
| Opaque px / bbox | 10322 / (0,2,127,118) | 9886 / (1,2,127,118) | 9797 / (1,2,125,118) |
| Orphans (no same-colour 8-neighbour) | 0 | 0 | 0 |
| Single px (no same-colour 4-neighbour) | 175 | 118 | 118 |
| Silhouette edge px that are not Ink | 0 | 122 (all row 117) | 122 (all row 117) |
| Figure px under 1.5:1 against backdrop median (non-Ink) | 38.4 percent | 28.5 percent | 27.7 percent |
| Same, rows 72 to 117 only | 54.3 percent | 36.5 percent | 35.2 percent |

metrics.md verified: colour count, off-palette 0, binary alpha, 0 orphans, opaque count, bbox and every wave tone share
(C1 7.6, C2 9.2, C3 7.3, C4 2.6, C5 1.5, C6 0.5) match my figures exactly. Not stated there: the wave as a whole is
2961 px, 28.7 percent of the figure, and the full card bottom row (row 117) is Ink, 127 of 128 px, where both passed
siblings leave the crop open (bust cut by the card edge, no Ink line).

Wave detail:
- Top edge: crest x 4 to 36 at rows 75 to 80, a 15 to 17 px drop at the hanging lip (x 36 to 40), swells peaking at
  x 64 (row 90) and x 100 (row 98), troughs at x 44 (98) and x 86 (104), then falling to row 114 at the near edge.
  Run lengths are mostly 2s with 1s, but mixed: 9, 7 and 5 px flats sit between 1 and 2 px runs, so the curve steps are
  only partly consistent.
- Banding: the C4 to C3 boundary sits exactly 3 px above the C3 to C2 boundary in 53 of 73 shared columns, so a 3 px
  C3 band runs parallel to the crest contour along every swell back. The C2 to C1 band also tracks the C4 edge at 12 to
  15 px offsets. That is the 8.2 "parallel stair-step shading lines" pattern, softer than round 3's slab but present.
- Clusters: 42 wave clusters of 1 px and 26 of 2 px (of 119); most singles are where band edges meet.
- Contact: the curl's C5 and C6 touch the cope's T6 rim with no separating pixel at (26..31, 89..92) and (32..33,
  76..77); 137 wave pixels in all meet figure colours directly (selective outline is allowed, but these two contacts are
  pale against pale).
- Value: wave median contrast against the backdrop median is 1.17:1 and 58.7 percent of it is under 1.5:1 (C1 1.17,
  C2 1.12, C3 1.75, C4 3.19). The Ink outline carries the edge; the interior mass is close to the panel.

Visual (my 6x crop, the r3/r4 sheet and the in-game entrance): the wave now reads as water at 1x, with a pale curling lip
on the far side and two rolling swells; it no longer reads as a slab. At 6x the left crest's lip runs into the cope rim,
the swells read slightly as dunes because the foam caps are very small (C6 52 px), and the near swell's foam is lost under
the shadow cut. In game the wave sits as a dark navy mass; the foreground C3 swell keeps it off the panel base.

## Criteria

| # | Criterion | Score | Note |
|:-|:-|:-|:-|
| 1 | Palette discipline | 8 | 23 colours, one accent ramp (T). Master C for water is the bible's own use (C1 deep water, C6 glints). Red throat kept small. |
| 2 | Silhouette and readability | 8.5 | Pipe crown still dominant; the swells and the curl break the old diagonal and say water at 1x. |
| 3 | Scale, grid and technical fit | 8 | Canvas, naming, binary alpha, bbox match siblings. The Ink bottom row differs from both passed siblings' open crop. |
| 4 | Outline and line quality | 7.5 | Ink closed, 0 non-Ink edge px. Mixed run lengths on the swell tops; the curl tip and lip touch the T6 rim with no break. |
| 5 | Pixel cleanliness | 7 | 0 orphans, but 42 one-pixel wave clusters and a fixed 3 px C3 band under every crest edge (banding per 8.2). |
| 6 | Light, form and material | 7.5 | Up from 6.5: lit backs, dark faces, a tube and a lit face under the curl. Foam caps too small to model the crests; the near swell is flattened by the shadow cut. |
| 7 | Value hierarchy in context | 7 | The face leads, but the wave is 28.7 percent of the figure and 59 percent of it is under 1.5:1 against the panel; lower card low-contrast share 54 percent against 36 on the siblings. |
| 8 | Style and set consistency | 7.5 | Same rig and figure as the passed pair; the navy wave and the closed Ink bottom set it a little apart from them. |
| 10 | Originality and world fit | 8.5 | A rising breaking wave is a clean Veteran marker for an Act 2 boss; no IP resemblance, no text. |
| | **Overall** | **7.72** | Does not ship (needs 8.0). No criterion below 6; three at 7. |

## Ranked fixes

1. Break the banding: vary the C3 band under each C4 crest edge between 2 and 4 px (thick on the swell backs, thinning
   into the troughs) and stop the C1 band tracking the crest; merge the 1 px clusters at band joins into their
   neighbours. Targets: no single fixed offset in more than half the shared columns, wave 1 px clusters under 15.
2. Separate the curl from the cope: one C1 or N1 pixel between the lip and hanging tip (C5, C6) and the T6 rim at
   x 26 to 33, rows 76 to 92, so the crest reads as its own shape.
3. Lift the wave's value: grow the foam caps to 3 to 4 px clusters (C6 over C5) on both lower swells and move the near
   swell's cap above the shadow cut; convert part of the C2 body on the far swell backs to C3 so under 45 percent of the
   wave sits below 1.5:1.
4. Match the siblings' crop: leave row 117 open (wave tones to the card edge) rather than closing it in Ink, unless the
   Ink line is a deliberate in-game fix, in which case note it as such.
