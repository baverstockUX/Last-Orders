# Critic B (technical artist), round 3: Choirmaster splash figures (2026-12-08)

Rubric: art bible Appendix A, read with 4.1 to 4.6, 5.1, 5.3, 5.4 and 8.2. Still assets: overall is the mean of
criteria 1 to 8 and 10. Ship rule: overall 8.0 or better, no criterion below 6.
Scripts and scratch: `/tmp/sp3b/m.py`, `/tmp/sp3b/m2.py`, `/tmp/sp3b/lower_4x.png` (lower halves on their backdrops at 4x).
Seen: `sheet_r2_r3_1x_3x.png`, `ingame_entrance_tidal_choirmaster.png`, my own 4x crop.

## Measurements (my own PIL pass, all 16 shipped figures)

Method notes. Palette: exact hex match against master 32 and the four accent ramps. Orphan: opaque pixel whose colour
no 8-neighbour shares. Single4: opaque pixel whose colour no 4-neighbour shares (stricter, catches 1 px lines).
Edge: opaque pixel with a transparent 4-neighbour inside the canvas. Contrast: from each Ink edge pixel, step inward
through the Ink to the first non-Ink pixel and take the WCAG ratio against the backdrop pixel just outside, for card rows
only (figure row 24 = backdrop row 0, per `moment_splash.gd` layout). Thick: share of edge Ink pixels whose inward
neighbour is also Ink.

| Figure | Colours | Ramp | Off | Alpha | Orphans | Single4 | Non-Ink edge px | Thick | Contrast median | Under 1.5 | Under 3 |
|:-|:-|:-|:-|:-|:-|:-|:-|:-|:-|:-|:-|
| **drowned-choirmaster** | 15 | T | 0 | 0/255 | **0** | 118 | 122 (all row 117, the cut row) | 0.11 | 6.09 | 0.05 | 0.28 |
| **tidal-choirmaster** | 23 | T (+ master C) | 0 | 0/255 | **0** | 124 | **0** | 0.12 | 5.03 | 0.13 | 0.42 |
| **bellwether** | 20 | T | 0 | 0/255 | **0** | 118 | 122 (all row 117) | 0.07 | 5.63 | 0.10 | 0.32 |
| cellar-warden | 22 | M | 0 | 0/255 | 24 | 183 | 107 | 0.08 | 2.59 | 0.21 | 0.57 |
| croupiers-champion | 22 | V | 0 | 0/255 | 35 | 216 | 123 | 0.13 | 3.56 | 0.19 | 0.47 |
| lantern-keeper (Act 2 sibling) | 23 | T | 0 | 0/255 | 26 | 224 | 69 | 0.19 | 1.81 | 0.45 | 0.75 |
| set range, other 13 | 13 to 26 | | 0 | 0/255 | 24 to 41 | 140 to 265 | 69 to 143 | 0.08 to 0.19 | 1.48 to 3.56 | 0.13 to 0.51 | 0.39 to 0.90 |

Contrast by thirds (median / share under 1.5): Drowned 12.23/0.10, none, 5.03/0.01; Tidal 7.81/0.11, 1.75/0.00,
3.50/0.17; Bellwether 12.23/0.10, none, 3.50/0.09. "None" means the middle third has no Ink edge inside the card rows
(its edges are above the card or on the cut row).

Other checks:
- Outline closure: verified. The only non-Ink edge pixels on Drowned and Bellwether are the 122 cut-row pixels at
  row 117, as on every sibling (Warden, Champion and others all leave the cut row in material colour). Tidal's foot row
  is Ink, so it has none at all.
- Card to card: Tidal differs from Drowned in 3640 px (bbox x 0 to 126, y 60 to 117: wave plus throat); Bellwether in
  1221 px (x 67 to 126, y 52 to 113: throat, claw, bell). The head, crown and rig are shared pixel for pixel.
- Head: widest skull run 26 px (row 62, N5 to N8 mask); eyes 2 x 2 F3 at rows 52 to 53, x 59 to 60 and 73 to 74, a
  16 px eye span. At 3x in the set row the skull carries the same weight as the Champion's face; this is no longer a gap.
- Colour shares, Drowned: T3 25.0, N5 11.3, T2 10.8, N1 10.5, T4 7.3, T1 6.3, N6 6.1, T6 6.0. The in-game idle strip
  is T4 26.5, T2 13.2, T3 11.8, N4 11.4, N5 8.9, T5 8.1. The card's cope sits one step darker than the sprite's
  (T3 against T4 as the body tone); the sprite's linen is lighter too.
- Tidal wave: C2 alone is 17.7 percent of the figure; C3 4.9, C4 2.5, C5 1.8, C6 0.5. One tone carries the wave.
- metrics.md verified: colour counts, binary alpha, zero orphans, bboxes and the head rows match. My contrast medians
  differ from its table (6.09 and 5.63 against 5.03 and 3.50) because I step once from the first transparent side; the
  direction and ordering agree, and both methods put all three cards above every sibling.

## Drowned Choirmaster

| # | Criterion | Score | Note |
|:-|:-|:-|:-|
| 1 | Palette discipline | 8 | 15 colours, master plus T only, F3 confined to the eyes. Cope body is T3 where the sprite's is T4, so the card reads one step heavier than the boss you then fight. |
| 2 | Silhouette and readability | 8.5 | Organ-pipe crown plus pointed hood is the dominant trait and reads at 1x and at 50 percent; baton line clear. |
| 3 | Scale, grid and technical fit | 8.5 | 128 x 120, binary alpha, zero off-palette, zero orphans, closed outline above the cut row. |
| 4 | Outline and line quality | 8 | Clean Ink outline, thick share 0.11 (set 0.08 to 0.19); baton Ink-cored along its length. Hood opening T1 ring is wide and reads as a second dark outline round the face. |
| 5 | Pixel cleanliness | 8 | Lowest single-pixel count in the set (118 against 140 to 265); long folds are 2 px. |
| 6 | Light, form and material | 7.5 | Top-left key holds; 2 px T6 boss rim on head and shoulders as 4.6.3 asks; skull, pipes, linen and cloth now read as four materials. Linen planes are still faint. |
| 7 | Value hierarchy in context | 8 | Best contrast in the set; face is the lightest block, eyes the first read. |
| 8 | Style and set consistency | 8 | Head weight now matches the Champion; detail density matches siblings. Pipes are taller and more upright than the sprite's shorter fan. |
| 10 | Originality and world fit | 8.5 | Drowned choir loft, verdigris pipe lips and weed hair belong to Act 2. |
| | **Overall** | **8.11** | Ships. Nothing under 7. |

Advisory (not blocking): lift the cope body from T3 to T4 (keep T2 and T1 for the fold shadows) to match the sprite's
value, and narrow the T1 hood-opening ring by 1 px where it meets the cheeks.

## Tidal Choirmaster

| # | Criterion | Score | Note |
|:-|:-|:-|:-|
| 1 | Palette discipline | 7.5 | Legal (T plus master C1 to C6, 23 colours) and C1 is the bible's "deep water", but the wave is navy C2 against a teal figure and teal Act 2 backdrop, so the water reads as a different world from the boss's own drowned teal. |
| 2 | Silhouette and readability | 7.5 | Crown and head carry it; the wave's top edge is a long straight diagonal, so at 1x and in-game it reads as a hull or slab rising across the body rather than water. The crest curl at the far edge is small. |
| 3 | Scale, grid and technical fit | 8.5 | As Drowned; every edge pixel Ink, foot row Ink. |
| 4 | Outline and line quality | 7.5 | Closed and clean, but the wave's lit edge and crest lip are 1 px lines on a long straight run; the curl's underside is a thin hook. |
| 5 | Pixel cleanliness | 7.5 | Zero orphans; the swell lines are 1 px tall dashes of different lengths, which read as scratches at 4x. |
| 6 | Light, form and material | 6.5 | C2 is 17.7 percent of the figure: one tone fills the wave, with C3 to C5 only as thin lines. No 3 tones plus highlight on the water's mass, no volume. Weakest criterion on any of the three cards. |
| 7 | Value hierarchy in context | 7.5 | Overall median 5.03, but 42 percent of the ring is under 3:1 and the wave's dark mass sits on the backdrop's dark half (middle third median 1.75); the eye still goes to the face. |
| 8 | Style and set consistency | 7.5 | Head and crown match; the wave is less finished than the rest of the figure and than the Lantern Keeper's water. |
| 10 | Originality and world fit | 8 | A rising tide is the right Veteran tell for the Tidal form. |
| | **Overall** | **7.56** | Does not ship. No criterion under 6. |

Ranked fixes:
1. Give the wave mass form: three bands following the swell (C1 trough, C2 body, C3 lit back) with a C4 face under the
   crest, so no single tone exceeds about 8 percent of the figure. Or move the wave to T1 to T4 with C6 foam, which keeps
   it in the boss's own water.
2. Break the straight top edge into two or three swells that rise to the curl, and make the curl larger (lip 3 to 4 px,
   a visible C1 tube) so the silhouette says water at 1x.
3. Replace the 1 px swell dashes with 2 px foam clusters along the swell crests (C5 and C6), fewer and deliberate.
4. Drop the wave's near end by 6 to 8 px so the near cope and claw show above it, letting the shared cope fixes read.

## Bellwether

| # | Criterion | Score | Note |
|:-|:-|:-|:-|
| 1 | Palette discipline | 8 | 20 colours, T only; W1 to W3 limited to the handle, F1 and F2 to the throat. |
| 2 | Silhouette and readability | 8.5 | The bell is a distinct shape hanging clear below the shoulder; reads at 1x. |
| 3 | Scale, grid and technical fit | 8.5 | As Drowned. |
| 4 | Outline and line quality | 8 | Thick share 0.07, the cleanest in the set; bell flare steps evenly. |
| 5 | Pixel cleanliness | 8 | Zero orphans, 118 single pixels; the 12 x 9 claw reads as fingers round the handle at 4x. |
| 6 | Light, form and material | 7.5 | Bell has a 3 px N8 stripe and an N3 mouth, but its metal is the same N ramp band as the pipes, so bell and pipes read as one material. |
| 7 | Value hierarchy in context | 8 | Median 5.63, right third 3.50 with 9 percent under 1.5. |
| 8 | Style and set consistency | 8 | Matches the set; the claw and handle tangent the right-hand pipe. |
| 10 | Originality and world fit | 8.5 | A hand bell for a Bellwether variant adds story without new rules. |
| | **Overall** | **8.11** | Ships. Nothing under 7. |

Advisory (not blocking): separate the bell from the pipes, either by shifting the right-hand pipe 3 to 4 px left so it
no longer runs behind the claw and handle, or by giving the bell a T5 rim on its lit shoulder and lip only.

## Verdict

| Card | Overall | Lowest | Ships |
|:-|:-|:-|:-|
| Drowned Choirmaster | 8.11 | 7.5 (light, form and material) | Yes |
| Tidal Choirmaster | 7.56 | 6.5 (light, form and material) | No: the wave |
| Bellwether | 8.11 | 7.5 (light, form and material) | Yes |
