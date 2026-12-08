# Arena props, round 5, critic B (technical-artist and animation lens)

Date: 2026-12-07. Scored against `design/art/art-bible.md` Appendix A, with sections 4, 5.5, 6 and 8.2.
Context: `design/gdd/boss-arenas.md`. Calibration: shipped `arena_cask`, `arena_die`, the in-game
screenshots at 2x (`/tmp/shots/cellar_p1, cellar_p2, basin_p1, basin_p3, ring_p1, ring_p3`).
The chip-rain floor ring is out of scope and was ignored.

## Method

PIL over every strip, frame by frame (cell from each `sprite.json`):

- Palette: every opaque pixel mapped to the master 32 plus accent ramps H, M, T, V.
- Alpha: count of pixels with alpha other than 0 or 255.
- Orphans: opaque pixels with no 8-neighbour of the same colour, per 100 opaque pixels.
- Ink edge share: share of silhouette-edge pixels (4-neighbour of transparency) that are N1.
- Contrast: WCAG ratio of the median and 90th-percentile body luminance against each act's
  dominant background colour from the screenshots (cellar `#0E0A12`, basin `#02090C`, ring `#0A030C`).
  Ink against these backgrounds is about 1:1 everywhere, so the body tones carry the read.
- Per-frame change: pixels that differ between consecutive frames.

Frames were viewed at 3x and 4x over the act background, and the props were checked in the
screenshots at 2x and 4x crops.

## Measurements

| Prop / anim | Frames x ms | Colours | Off-palette | Non-binary alpha | Accent ramp | Orphans /100 | Ink edge | Body:bg median / p90 | Frame change (px) |
|:-|:-|:-|:-|:-|:-|:-|:-|:-|:-|
| cask_fall fall | 2 x 80 | 13 | 0 | 0 | none | 0.00 | 0% (F3 rim outside Ink) | 3.19 / 8.56 | 627 |
| cask_fall burst | 6 x 60 to 140 (500) | 15 | 0 | 0 | none | 0.00 | 67% | 2.98 / 8.56 | 948, 942, 984, 343, 111 |
| cask_fall shadow | 4 x 150 (600) | 5 | 0 | 0 | none | 0.00 | 78% | 3.19 / 6.08 | 214, 260, 310 |
| shelf idle | 1 | 20 | 0 | 0 | M | 0.00 | 59% (plank edge W1 by tile rule) | 2.98 / 10.91 | n/a |
| shelf creak | 6 x 250 (1500) | 20 | 0 | 0 | M | 0.01 | 57% | 2.98 / 10.91 | 882 to 993 |
| shelf break | 9 x 70 to 140 (770) | 20 | 0 | 0 | M | 0.02 | 65% | 1.87 / 8.90 | 1820 to 3217, then 1780, 8 |
| bell idle | 8 x 160 | 16 | 0 | 0 | T | 0.00 | 94% | 2.22 / 7.18 | 210 to 261 |
| bell toll | 6 x 60 (360) | 17 | 0 | 0 | T | 0.03 | 42% (ring is VFX) | 3.86 / 17.24 | 1230 to 1836 |
| bell recharge | 4 x 4000 (16 s) | 17 | 0 | 0 | T | 0.02 | 50% | 2.22 / 7.18 | 518, 628, 720 |
| pulpit idle | 4 x 160 | 20 | 0 | 0 | T | 0.14 | 80% | 3.28 / 8.64 | 114, 113, 125 |
| pulpit topple | 9 x 60 to 120 (750) | 20 | 0 | 0 | T | 0.05 | 82% | 3.28 / 8.18 | 1222 to 3782, 1463 |
| chips fall | 2 x 80 | 16 | 0 | 0 | V | 0.11 | 0% (F3 rim outside Ink) | 3.31 / 11.33 | 696 |
| chips burst | 6 x 60 to 120 (450) | 16 | 0 | 0 | V | 0.81 | 42% | 3.31 / 15.91 | 729, 789, 530, 497, 273 |
| ref: arena_cask idle | 4 x 160 | 14 | 0 | 0 | none | 0.03 | 94% | | 312 to 320 |
| ref: arena_die break | 6 x 70 | 16 | 0 | 0 | V | 0.46 | 71% | | 947 to 1314 |

All five pass the automated palette check (no off-palette pixels, at most one accent ramp, binary alpha).

Timing against the GDD: cask shadow 600 ms equals the 0.6 s creak; shelf creak 1500 ms equals the
1.5 s PHASE_SHIFT; bell toll 360 ms matches the 0.35 s ring; bell recharge 16 s equals `rearm_s` 16.

## arena_cask_fall

| # | Criterion | Score | Notes |
|:-|:-|:-|:-|
| 1 | Palette discipline | 9 | Master only; oak W1 to W5, Pewter hoops, F3 hazard rim exactly per 4.3, beer in W5/W6. |
| 2 | Silhouette and readability | 8 | Cask obvious falling; the shadow bar with end ticks reads as a ground telegraph. |
| 3 | Scale, grid, technical fit | 8 | 80 x 56, bottom-centre anchor, body 26 px wide inside the rim, matching the hanging cask. |
| 4 | Outline and line quality | 7 | Fall frames: Ink sits inside the F3 rim, acceptable. Burst frames 1 to 3: staves and hoop pieces are edged in W3 and Pewter (231 W3 edge pixels), no Ink. |
| 5 | Pixel cleanliness | 8 | Zero orphans; flying staves are 2 px clusters. |
| 6 | Light, form and material | 7 | Cask in flight is well lit from the top. The beer splash in burst 0 to 2 is a flat W5/W6 pancake with no underside tone, so it reads as a cream decal rather than liquid with volume. |
| 7 | Value hierarchy | 8 | Median 3.2:1 against the cellar; the F3 rim leads the eye. |
| 8 | Style and set consistency | 8 | Same staves, hoops and honey highlight as the shipped `arena_cask`. |
| 9 | Animation | 8 | Two-frame stretch, contact squash, staves arc out, debris settles over 230 ms; shadow grows over exactly the warning time. |
| 10 | Originality and world fit | 8 | A cellar cask bursting into ale; fits Act 1. |
| | **Overall** | **7.9** | **Do not ship** (0.1 short; no criterion below 6). |

Fixes:
1. Burst frames 1 to 3: give every flying stave and hoop fragment a 1 px Ink outer edge (match `arena_die` break at 71% Ink edge); keep the Pewter as the hoop's top highlight only.
2. Splash: shade the ale with W3 along the underside and the outer lip, W4 body, W5/W6 only on the crest, so it has a top-lit volume; keep the F3 rim on the contact frame only.

## arena_shelf

| # | Criterion | Score | Notes |
|:-|:-|:-|:-|
| 1 | Palette discipline | 8 | Oak W ramp, M6 lip (the Act 1 accent, used as the platform lip), L1 and F1 bottles, Ash iron. Rubble planks drop to N4/N5 (N4 is the third most used colour in `break`), so the oak changes material when it lands. |
| 2 | Silhouette and readability | 9 | Long stocked plank on two brackets; the centre V-fold reads at 1x in every break frame. |
| 3 | Scale, grid, technical fit | 8 | 160 x 64, ten tiles wide, platform anchor at the plank's top-left as noted; 2 px lit lip on the walking surface. |
| 4 | Outline and line quality | 8 | Tile rule followed (W1 ramp edge on the plank, Ink on the props); tilted plank runs step evenly. |
| 5 | Pixel cleanliness | 8 | 0.02 orphans per 100; dust motes are deliberate 1 px particles allowed by section 6. |
| 6 | Light, form and material | 7 | Intact shelf: lit top, dark underside, good. Rubble: planks lose their lit top and wood tones and read as grey logs. |
| 7 | Value hierarchy | 7 | Intact shelf pops through the M6 lip; the settled rubble falls to 1.87:1 median and in `cellar_p2` it sinks into the floor band beside the boss. |
| 8 | Style and set consistency | 8 | Casks, tankards and bottles match the tavern props and `arena_cask`. |
| 9 | Animation | 8 | Creak sags 34 to 52 px with dust over exactly the 1.5 s shift; break folds, tips its stock, collapses and settles in 770 ms; the 140 ms hold is fine. |
| 10 | Originality and world fit | 8 | A cellar store shelf of casks and wine; right for the Warden's cellar. |
| | **Overall** | **7.9** | **Do not ship** (0.1 short; no criterion below 6). |

Fixes:
1. Break frames 5 to 8: recolour the fallen planks in oak (W2 body, W1 underside, W3 or W4 1 px top edge) instead of Ash and Dusk, so material stays continuous and the rubble median rises above 3:1 against the cellar.
2. Keep one or two bright accents in the settled pile (a W5 cask hoop highlight, an L3 or N7 bottle glint) so the wreck still reads as the fallen shelf in the screenshot.

## arena_bell

| # | Criterion | Score | Notes |
|:-|:-|:-|:-|
| 1 | Palette discipline | 9 | Drowned Teal ramp for the verdigris bronze, Ash plaque, C6 glints, Candle flash on the strike frame per 4.3. |
| 2 | Silhouette and readability | 9 | Bell on its hook clear at 1x; the toll tilt and ring are obvious from the silhouette. |
| 3 | Scale, grid, technical fit | 8 | 84 x 70, hook anchor top centre, bell 37 x 57, binary alpha. |
| 4 | Outline and line quality | 8 | 94% Ink edge at idle; ring arcs unoutlined, which is right for VFX. |
| 5 | Pixel cleanliness | 8 | Orphans 0.00 to 0.03; the single Candle glint at the lip is deliberate. |
| 6 | Light, form and material | 8 | Top key, T6 shoulder highlight, darker flare underside; reads as wet bronze. |
| 7 | Value hierarchy | 7 | Idle and recharge medians only 2.2:1 against the basin; the read leans on Ink and T5/T6 highlights. It does read in `basin_p1` and `basin_p3`. |
| 8 | Style and set consistency | 8 | Sits with the Act 2 set and the shipped props. |
| 9 | Animation | 8 | Idle 8 x 160 swing; toll strike flash then ring over 360 ms; recharge dashes fill across exactly 16 s. |
| 10 | Originality and world fit | 8 | A drowned choir bell with a plaque; fits the Cistern. |
| | **Overall** | **8.1** | **Ships.** |

Optional polish: raise the bell's mid tone from T3 to T4 on the body so the idle median clears 3:1; make recharge frame 3 visibly distinct from the toll's solid ring (for example, a still dashed ring with one gap) so "nearly ready" cannot be read as "ringing".

## arena_pulpit

| # | Criterion | Score | Notes |
|:-|:-|:-|:-|
| 1 | Palette discipline | 8 | Stone in N4 to N7, base in C3 to C5, T accents, L moss, Candle hymnal; correct ramps, Act 2 ramp only. |
| 2 | Silhouette and readability | 9 | Drum, stair, lectern and hymnal all clear; the tilt and break are obvious frame by frame. |
| 3 | Scale, grid, technical fit | 8 | 144 x 96, bottom-centre anchor, 72 x 84 form as noted. |
| 4 | Outline and line quality | 8 | 80 to 82% Ink edge; rotated frames keep even step runs at 3x. |
| 5 | Pixel cleanliness | 7 | Idle 0.14 orphans per 100, the highest of the set at rest: single-pixel drips; topple frames 7 and 8 scatter 1 px specks below the 2 px cluster rule. |
| 6 | Light, form and material | 8 | Top key on the cap and lectern, arches in shadow, wet blue base; stone and paper distinct. |
| 7 | Value hierarchy | 8 | 3.3:1 median; in `basin_p1` it holds its shape in front of the Choirmaster's robe; the wreck reads in `basin_p3`. |
| 8 | Style and set consistency | 8 | Matches the basin's stonework and the bell. |
| 9 | Animation | 8 | Idle is drips only, fine for a cosmetic prop; topple tilts, cracks mid-drum, splashes and sinks in 750 ms. The drum disappearing between frames 7 and 8 is abrupt but reads as sinking. |
| 10 | Originality and world fit | 9 | Hymnal and gothic tracery tell you whose pulpit it is. |
| | **Overall** | **8.1** | **Ships.** |

Optional polish: make the idle drips 1 x 2 px and the topple debris specks 2 x 2 px clusters; add one intermediate sink frame (or a T6 splash crown) between frames 7 and 8.

## arena_chips

| # | Criterion | Score | Notes |
|:-|:-|:-|:-|
| 1 | Palette discipline | 9 | Velvet and Bone chips with a Gold chip, F3 hazard rim per 4.3, one accent ramp. |
| 2 | Silhouette and readability | 7 | Reads as a striped column; at 1x the top face is too shallow to say "chips" rather than a canister. |
| 3 | Scale, grid, technical fit | 8 | 64 x 56, bottom-centre anchor, binary alpha. |
| 4 | Outline and line quality | 7 | Burst: 42% Ink edge; flying chips are edged in their own colours or F3. |
| 5 | Pixel cleanliness | 7 | 0.81 orphans per 100 in `burst`, the worst in the set (shipped `arena_die` break is 0.46); one-row chip slivers. |
| 6 | Light, form and material | 8 | Pale top face, banded sides, consistent top key. |
| 7 | Value hierarchy | 8 | 3.3:1 median, F3 rim; clear in `ring_p3`. |
| 8 | Style and set consistency | 8 | Same velvet, bone and gold language as `arena_die`. |
| 9 | Animation | 6 | Volume drift: the falling stack is 44 to 48 px tall at the centre column (about nine chips); the contact frame is 32 px and the squash frame 29 px (about six chips). Three chips vanish at contact, while the note says the squash is only 3 px. |
| 10 | Originality and world fit | 8 | Casino chips falling from the gallery; right for the Vault. |
| | **Overall** | **7.6** | **Do not ship** (no criterion below 6, but under 8.0). |

Fixes:
1. Make the chip count continuous: either draw the falling stack at the six chips the burst uses, or keep nine chips in burst 0 and squash by 3 px in burst 1 as the note says, then shed the extra chips as scatter.
2. Give every scattered chip in burst 1 to 5 a 2 px tall body with an Ink edge, and remove the single-row slivers; target under 0.5 orphans per 100 and over 60% Ink edge.
3. Deepen the top chip's face to a 3 px ellipse (N8 top, N7 rim) and keep the edge notches, so the stack reads as chips at 1x.

## Summary

| Prop | Overall | Lowest criterion | Verdict |
|:-|:-|:-|:-|
| arena_cask_fall | 7.9 | 7 | Do not ship |
| arena_shelf | 7.9 | 7 | Do not ship |
| arena_bell | 8.1 | 7 | Ships |
| arena_pulpit | 8.1 | 7 | Ships |
| arena_chips | 7.6 | 6 | Do not ship |
