# Critic A (art director lens): Tidal Choirmaster splash figure, round 8

Asset: `assets/art/ui/splash/ui_splash-tidal-choirmaster_figure_128x120.png` over
`ui_splash-tidal-choirmaster_backdrop_384x96.png`.
Rubric: `design/art/art-bible.md` Appendix A, read with sections 4, 5 and 8.2. Still asset, so criterion 9 is
not scored and the overall is the mean of the other nine.

Viewed: `sheet_tidal_r7_r8_1x_3x.png`, `ingame_entrance_tidal_choirmaster.png`, `metrics.md` (round 8), and my own
composites over the shipped backdrop in `/tmp/sp8a/` (whole card at 4x, lower half at 6x, curl at 8x, and a set row
of Cellar Warden, Croupier's Champion, Drowned Choirmaster and Tidal Choirmaster at 3x). Calibrated against those
shipped cards and the passed Drowned and Bellwether figures, not against an ideal.

## Criteria

| # | Criterion | Score | Notes |
|:-|:-|:-|:-|
| 1 | Palette discipline | 8 | Master 32 plus the Teal T accent only; 0 off-palette. The wave uses the C ramp for what 4.1 assigns it (deep water, water glints), kept apart from the teal cloth, so water and robe are separate materials by hue. Red stays semantic: F3 eyes, F1/F2 Veteran throat. C6 now spent sparingly (2.7 % of the wave) on the tip splash and three broken caps. |
| 2 | Silhouette and readability | 8 | Pipe crown and hooded skull lead at 1x and in the banner, exactly as on the Drowned card; the wave adds one clear Veteran mark (a curl rising lower left) without swallowing the body. The curl's hollow is legible at 1x. |
| 3 | Scale, grid and technical fit | 8 | 128 x 120, binary alpha, bbox 1,2,127,118 as the siblings, wave now starting at column 2 with Ink in column 1 to match them. Naming correct. 0 orphans. |
| 4 | Outline and line quality | 8 | Ink outline closed; the crest line's step runs now only lengthen from the curl to the near edge (1, 2, 2, 3 ... 7), which was the main line fault before. Interior lines are selective (C2 swell faces, not Ink). The two swells taper into short 2 px stubs at their left ends, which is the one soft spot. |
| 5 | Pixel cleanliness | 7.5 | 0 orphans and single-pixel count level with the passed siblings. Held back by the swell-end stubs near (25 to 31, 91), and by the two swells plus the carried-on back band running at a similar slope through the lower middle: at 6x to 8x they sit close to the parallel-stroke banding 8.2 warns against, though their different lengths and curvature keep it from reading as a comb. |
| 6 | Light, form and material | 8 | Top key consistent with the bust. The wave now reads as moving water, not a draped sheet: lit C4 backs, C5 crests, C2 faces and trough give a twisting surface in four tones plus highlight, clearly a different material from teal cloth, bone and grey metal pipes. The curl interior under the hollow (x 8 to 30, rows 86 to 96) is still a flat C3 wedge, the weakest form passage. |
| 7 | Value hierarchy in context | 8.5 | In the banner the eye lands on the red eyes and pale skull first, then the crown, then the wave; the wave's mid tones (C3 2.2:1, C4 4.0:1 against the backdrop median) keep it second, as it should be for a Veteran mark. Low-contrast share (22.6 %) sits between the two passed siblings. |
| 8 | Style and set consistency | 8 | Above the wave it is the passed Drowned figure unchanged. The wave's long curved strokes are a little more painterly than the hard-edged cloth planes of the Warden and Champion cards, but it is drawn on the same rig, outline weight and light, and sits in the row at 1x and 3x without standing apart. |
| 9 | Animation | n/a | Still asset. |
| 10 | Originality and world fit | 8 | The flooded choir basin made literal: a drowned choirmaster conducting the tide. A curling wave is a stock motif, but drawn here in the game's own ramp and rig it resembles no specific IP. No text or marks. |

**Overall: 72 / 9 = 8.0.** Lowest criterion 7.5. Meets the ship rule (8.0 or better, none below 6) from this
critic's lens, narrowly.

## Advisory fixes (not required to ship; ranked)

1. **Break the parallel run in the lower middle.** Shorten or bend the lower swell where it runs alongside the back
   band (roughly x 30 to 50, rows 104 to 114) so the strokes diverge rather than track each other; this is the
   nearest thing to banding left.
2. **End the swells cleanly.** Replace the 2 px stubs at the upper swell's left end (about (25 to 31, 91)) with a
   single tapered run that lands on the curl's back band or stops on a full step.
3. **Give the curl interior one form cue.** A 2 to 3 px C4 lit lip or a C2 shadow notch inside the C3 wedge under the
   hollow would turn it from a flat patch into the inside of the curl.

None of these should move the face, crown, throat or palette; the card passes as it stands.
