# Critic B (technical artist), round 8: Tidal Choirmaster splash figure

Asset: `assets/art/ui/splash/ui_splash-tidal-choirmaster_figure_128x120.png` on
`ui_splash-tidal-choirmaster_backdrop_384x96.png`. Rubric: art bible Appendix A, with 4, 5 and 8.2.
Calibration: the passed Drowned Choirmaster and Bellwether figures, and the rest of the shipped set.
Scratch: `/tmp/sp8b/` (`m.py`, `comp4x.png`, `wave6x.png`, tone map of rows 66 to 118).

## Measurements (my own PIL pass)

| Measure | Tidal r8 | Drowned (passed) | Bellwether (passed) |
|:-|:-|:-|:-|
| Canvas | 128 x 120 | 128 x 120 | 128 x 120 |
| Alpha | binary: 0 (4918), 255 (10442) | binary | binary |
| Colours / off-palette | 23 / 0 (master plus T only) | 15 / 0 | 20 / 0 |
| Opaque px | 10442 | 9886 | 9797 |
| Bbox | 1,2,127,118 | 1,2,127,118 | 1,2,125,118 |
| Orphans (no same-colour 8-neighbour) | 0 | 0 | 0 |
| Singles (no same-colour 4-neighbour) | 115 | 118 | 118 |
| Non-Ink edge px | 124, all on row 117 (C3 88, C2 23, C4 13) | 122, all on row 117 | 122, all on row 117 |
| Non-Ink px under 1.5:1 vs backdrop median (lum 0.0094) | 22.6 % | 23.3 % | 19.6 % |
| Same, rows 72 to 117 | 30.6 % | 32.3 % | 25.4 % |

Wave tones: C1 167, C2 520, C3 1323 (40.3 %), C4 990 (30.2 %), C5 193, C6 90; 3283 px. Lit share (C4 to C6)
up from about 27 % to 38.8 %. Column 0 empty, Ink in column 1 for 42 rows (rows 76 to 117), as metrics.md says.

metrics.md verified: every figure I re-measured (colours, alpha, opaque count, bbox, orphans, singles, edge
pixels by colour, tone counts, both contrast shares) matches. The crest line step runs from x 40 to 125 do
only lengthen (1, 2, 2, 3 ... 7, 7, 7) on the tone map.

Tone map observations (rows 66 to 118):
- Curl: C6 / C5 lip, C4, then C2 and a C1 pocket. The C3 ring under the lip is now broken in column pairs, so
  the concentric rings of round 7 are weaker, but the lip still stacks 6, 5, 4, 2, 1 in parallel on the left
  (rows 70 to 80, x 2 to 10).
- Body: the crest band (C5 over C4), the lower swell, the trough, the upper swell and the curl's back band run
  at much the same slope (4 to 6 px per row). Each swell is a 1 px C2 line laid directly on top of a 3 to 4 px
  C4 strip. Five near-parallel diagonal edges with matching step runs: this is mild banding under 8.2.
- In each column the order downwards is C3, C2, C4, C3, so dark sits above lit. Under the top key in 4.6 that
  reads more like a groove lit from below than a raised swell, at 6x especially; at 1x and in the banner it
  reads as long lit swells running up into the curl, which is the intent.
- Flat C3 fields remain at the bottom: x 2 to 20 rows 105 to 117 and x 75 to 125 rows 112 to 117, about
  400 px. Smaller than round 7's lower middle (C3 there 800 to 468 px).

Context: the sheet and the in-game entrance banner show the face, red eyes and pipe crown leading, the wave
second; the brighter wave now pulls a long light diagonal from the curl to the baton hand, which helps the
read rather than competing. The straight 42 px left edge sits flush with the banner panel's edge, so it reads
as water entering from off-card.

## Criteria

| # | Criterion | Score | Notes |
|:-|:-|:-|:-|
| 1 | Palette discipline | 8 | 0 off-palette, one accent ramp. Master C for water against the T figure keeps the material split and Act 2 cold (4.4). C ramp in order; C3 down from 52 % to 40 %, C6 now spent on three broken caps and the tip, not an even hem. |
| 2 | Silhouette and readability | 8.5 | Crown and skull dominant at 1x and in the banner; the curl reads as a wave rising round him. |
| 3 | Scale, grid and technical fit | 8.5 | Canvas, naming, binary alpha, bbox and open foot row identical to the passed pair; the column 0 gap now matches them. |
| 4 | Outline and line quality | 8.5 | Ink closed apart from the shared open row 117. Crest steps lengthen monotonically to the canvas edge; tip is one 3 x 4 splash. |
| 5 | Pixel cleanliness | 7.5 | 0 orphans, singles in line with siblings, the two C1 separators deliberate. Mild banding: five parallel diagonal edges in the body with matching steps, each swell a 1 px C2 line on a C4 strip; the left lip still stacks concentric tones. |
| 6 | Light, form and material | 7.5 | Curl has volume (lit lip, C2 back wall, C1 pocket), swells and trough now model the body and the flat C3 field is much smaller. Against it: the dark line sits above the lit band in every swell, which reads underlit at 4x, and two flat C3 fields remain at the foot. |
| 7 | Value hierarchy in context | 8 | Lower-card low-contrast share 30.6 %, under the passed Drowned (32.3 %). Wave brighter than round 7 but still second to the face in the banner. |
| 8 | Style and set consistency | 8 | Same rig, crop, outline and detail density as the passed pair; the swell streaks are a little more graphic than the siblings' cloth folds but not out of set. |
| 10 | Originality and world fit | 8.5 | A curling Act 2 wave round a drowned choirmaster; no IP resemblance, no text. |
| | **Overall** | **8.11** | 73.0 / 9. Lowest 7.5 (5 and 6). Ships under the rule: 8.0 or better, none below 6, palette check passed. |

## Fixes (optional polish; not required to ship)

1. Swell shading order: move each swell's 1 px C2 line from the top edge of its C4 strip to the bottom edge
   (or drop it and let C3 sit above), so the lit back faces the top key and the dark face falls beneath. This
   also breaks the C2 / C4 line pair that drives most of the banding.
2. Vary the swells against the crest: let the upper swell's slope differ by a step from the crest band (for
   example runs of 3 against the crest's 5 to 7), or end it 8 to 10 px earlier, so the body edges stop running
   in parallel.
3. Break the two flat C3 foot fields with one short C4 glint or C2 dip each (3 to 5 px), keeping C3 as the base.
