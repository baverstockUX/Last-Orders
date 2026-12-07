# Boss-arena props, round 6: critic B (technical art and animation)

Scope: arena_cask_fall, arena_shelf, arena_chips, arena_pulpit. Rubric: art bible Appendix A, with 4 (colour), 5.5 (timing), 6 (environment) and 8.2 (pixel rules). Context: design/gdd/boss-arenas.md. Calibration: the shipped arena_cask, arena_die and arena_bell, measured with the same scripts. The code-drawn chip-rain floor ring is ignored. Ship rule: overall 8.0 or better, no criterion below 6.

## Method

My own PIL scripts (scratch in /tmp/r6pb), run on every strip at the cell size in sprite.json:

- Palette: every opaque pixel matched against the master 32 parsed from 4.1 plus the prop's ramp from 4.2.
- Alpha: count of pixels with 0 < alpha < 255.
- Orphans: interior opaque pixels (all four neighbours opaque) with no same-colour 4-neighbour. Also counted: single-pixel same-colour clusters anywhere (connected components of size 1), with the colours responsible.
- Outline closure: outer edge pixels (opaque, with at least one transparent 4-neighbour or the cell edge) split into Ink N1, F3 hazard rim and other ("open").
- Body against background: WCAG ratio of the median and 90th percentile luminance of non-Ink opaque pixels against the act's dominant background (cellar #0E0A12, basin #02090C, ring #0A030C).
- Change: share of the cell's pixels that differ from the previous frame. Timing read from sprite.json.
- Visual: 2x and 3x nearest-neighbour sheets of every anim over a flat mid green, and the four fresh in-game 2x captures.

## Measurements

The artist's metrics.md numbers reproduce exactly: colour counts, zero off-palette, binary alpha, change per frame, bounding boxes and body:bg ratios all match my figures.

| Sprite | Anim | Frames, ms | Colours | Off-pal | Semi-alpha | Interior orphans | Single-px clusters per frame (mostly Ink) | Edge: Ink / F3 / open px | Body:bg median / p90 | Change % per frame |
|:-|:-|:-|-:|-:|-:|-:|:-|:-|:-|:-|
| cask_fall | fall | 2 x 80 loop | 13 | 0 | 0 | 0 | 8, 7 (F3 rim corners) | 0% / 77% / 33; 0% / 70% / 50 | 5.07 / 8.56 | 14 |
| cask_fall | burst | 60, 70, 70, 70, 90, 140 | 14 | 0 | 0 | 0 | 16, 27, 23, 15, 1, 1 | f0 30% / 38% / 48; f1 to f5 85, 83, 75, 63, 66% Ink | 5.07 / 10.91 to 6.08 | 25.5, 26.2, 23.0, 7.7, 2.5 |
| cask_fall | shadow | 4 x 150 | 5 | 0 | 0 | 0 | 0, 0, 0, 4 | 75 to 80% / 17 to 20% / 4 | 3.19 to 5.49 / 5.49 to 6.08 | 4.8, 5.8, 6.9 |
| shelf | idle | 1 x 200 | 20 | 0 | 0 | 0 | 29 | 59% / 0 / 211 (plank, no Ink by rule) | 3.21 / 10.91 | n/a |
| shelf | creak | 6 x 250 | 20 | 0 | 0 | 0 | 29 to 31 | 55 to 59% / 0 / 215 to 250 | 3.21 / 10.91 to 13.15 | 8.6, 9.7, 8.4, 8.8, 9.0 |
| shelf | break | 80, 80, 80, 70, 70, 70, 80, 100, 140 | 20 | 0 | 0 | 0 | 38, 33, 41, 50, 49, 10, 7, 14, 14 | f0 to f4 52 to 56% Ink, 236 to 270 open; f5 to f8 97 to 100% | 3.09 to 3.21 / 8.56 to 13.15 | 17.8, 20.7, 25.7, 28.9, 32.5, 28.2, 17.1, 0.1 |
| chips | fall | 2 x 80 loop | 16 | 0 | 0 | 0 | 11, 11 (F3 rim) | 0% / 83 to 94% / 23, 7 | 3.31 / 11.33 | 20.0 |
| chips | burst | 60, 60, 70, 70, 70, 120 | 16 | 0 | 0 | 0 | 8, 17, 25, 28, 32, 25 | f0 1% / 77%; f1 71% Ink; f2 to f5 100% Ink, 0 open | 3.33, 4.58, 3.33, 3.33, 3.31, **2.98** / 11.33 to 17.50 | 25.8, 27.5, 17.5, 15.6, 11.1 |
| pulpit | idle | 4 x 160 loop | 20 | 0 | 0 | 0 | 20 to 22 | 79 to 80% / 0 / 84 to 92 | 3.28 / 8.64 | 0.9, 0.9, 1.0 |
| pulpit | topple | 80, 80, 80, 70, 70, 60, 80, 80, 70, 120 | 20 | 0 | 0 | 0 | 20, 21, 30, 32, 34, **111**, 57, 48, 42, 39 | 72 to 86% / 0 / 71 to 108 | 3.28 to 3.32 / 8.64 | 8.8, 19.0, 18.9, 24.1, 27.4, 25.5, 25.3, 9.5, 7.1 |

Calibration (shipped props, same scripts): arena_cask idle 94% Ink edge, 0 to 1 interior orphan, body 5.07; arena_die 95 to 100% Ink on the whole states, 2 to 3 interior orphans, body 11.33; arena_bell idle 92 to 95% Ink, body 3.86, toll frames drop to 19 to 36% Ink edge where the ring is drawn. So shipped props carry a few orphans and open edges on effect frames; the four props here have zero interior orphans.

Extra checks:

- Single-pixel clusters are almost all Ink diagonal steps (1:1 runs on round and tilted outlines). The spike to 111 on pulpit topple frame 5 is the drum's 45 degree outline drawn in single Ink steps plus the spray drops: a consistent 1:1 run, not noise.
- Shelf creak: the stock rides the bow (stock tops drop 2 to 4 px between frame 0 and frame 5), so the secondary motion is present.
- Shelf break frames 7 and 8 differ by 8 px (two 2 x 2 changes at the pile ends, row 57 and 58): a settle, but almost invisible.
- Pulpit topple: the highest piece right of x 60 sits at row 20, 28, 63, 74, 80 in frames 5 to 9. Frame 6 to frame 7 drops the pieces 35 px in one 80 ms step.
- Pulpit colours: Act 2 cold dominant (C1 to C4, N5 to N7, T4 to T6 water), moss L1 to L3, 31 px of W1 Char only (near neutral, acceptable), 58 px N8 for the hymnal.
- Shelf colours: W oak ramp, M5 and M6 on the 2 px lit lip (section 6 rule met), F1 and F2 wine bottles, L1 bottle glass, C6 glints.

In-game (2x captures):

- ingame_r6_cellar_p2: the shelf wreck pile lies on the floor right of the boss. It reads as a heap of planks with kegs; darker than the intact shelf, as specified, and it sits below the hazard crates in priority. Fine.
- ingame_r6_cellar_cask: the intact shelf on its perch reads as a platform at once (lit lip, brackets, stock). A small upright cask sits on the floor at about x 360 (1x); I could not tie it to a cask_fall frame (burst frame 5 is a pool, not an upright cask), so I note it for the build owner rather than score it.
- ingame_r6_ring_p3: the chip pile at the player's feet (left, near the floor) is the weakest in-game read of the set: a few dark maroon chips against the lit magenta floor haze, easy to lose beside the player's hurt flash.
- ingame_r6_basin_p3: the pulpit wreck right of the boss: stair, rail and plinth standing, the sunk drum a dark slab under the water line. It reads as aftermath and keeps out of the boss's way.

## arena_cask_fall

| # | Criterion | Score | Evidence |
|:-|:-|-:|:-|
| 1 | Palette discipline | 9 | 0 off-palette, binary; master palette only on the hazard (the M ramp is permitted but unused). F3 rim exactly where 4.3 wants it: fall and contact frame 0 only. Shadow telegraph is an F3 ring with end ticks, as 4.3 prescribes for ground telegraphs. |
| 2 | Silhouette and readability | 8 | Falling cask and the four-point crown are clear at 1x. The settled pool is a flat strip that reads as debris more than ale. |
| 3 | Scale, grid and technical fit | 8 | 80 x 56, anchor [40, 55], bottom row 55 on every burst and shadow frame, 2 px clear of the cell edges, binary alpha. |
| 4 | Outline and line quality | 8 | Burst frames 1 to 5 at 63 to 85% Ink, the remainder is the pool's floor row. Fall carries the F3 rim in place of Ink, consistent with the chips. |
| 5 | Pixel cleanliness | 8 | 0 interior orphans. Ale droplets in frames 1 and 2 are 1 to 2 px, acceptable as particles. |
| 6 | Light, form and material | 7.5 | Crown is layered W3 to W6 from the top, hoop N6 and N7. The pool (W5, W4, W3, W6 foam) and the staves lying in it share the W ramp, so frames 3 to 5 flatten into one brown strip. |
| 7 | Value hierarchy in context | 8 | Body median 5.07, the highest of the four; the shadow ramps 3.19 to 5.49 as it grows. |
| 8 | Style and set consistency | 8 | Same cask, hoops and Ink weight as arena_cask. |
| 9 | Animation | 7.5 | Fall 2 x 80 loop and shadow 4 x 150 = 600 ms (matches the 0.6 s creak) are right; burst 500 ms with a 60 ms contact frame. Frame 2 to 3 is a 23% pop: the full crown (top row 16) becomes a flat pool (top row 33) in one 70 ms step with no slump in between. |
| 10 | Originality and world fit | 8 | A cellar cask bursting into ale, with the hoop rolling off: clearly Act 1. |

**Overall 8.0.** Ships (no criterion below 7).

Advisory fixes, ranked:

1. burst frame 3: draw the crown slumping (points half height, falling outward into the pool) so frame 2 to frame 3 is not a full disappearance; keep the 70 ms.
2. burst frames 3 to 5: separate the staves from the pool by value: staves keep their W2 and W1 undersides and Ink, pool top row to W6 foam along its length, so the ale reads as liquid.

## arena_shelf

| # | Criterion | Score | Evidence |
|:-|:-|-:|:-|
| 1 | Palette discipline | 9 | 0 off-palette; W oak, M5 and M6 lit lip per section 6, F1 and F2 wine, L1 glass, C6 glints. Every colour has a job. |
| 2 | Silhouette and readability | 7.5 | The intact shelf reads as a platform instantly in-game; the bow reads in creak. The wreck pile is a low 134 x 26 heap that reads at 1x but without a dominant shape. |
| 3 | Scale, grid and technical fit | 8 | 160 x 64, anchor [0, 14], walking surface row 14, wreck on row 61; break frames 2 px clear from frame 2. |
| 4 | Outline and line quality | 7.5 | Plank without Ink is correct while it is a platform. From break frame 0 there is no collision, yet the sagging halves in frames 2 to 4 still carry no Ink on their undersides (open edge 266 to 270 px, Ink 52 to 55%), then the pile jumps to 99 to 100% Ink in frame 5. The outline rule changes in one frame. |
| 5 | Pixel cleanliness | 8 | 0 interior orphans; dust motes under the joint in creak are 1 px particles. |
| 6 | Light, form and material | 8 | Oak in four tones plus lip, iron braces N5 to N7, darker pile per spec. |
| 7 | Value hierarchy in context | 7.5 | Body median 3.21 against the cellar; in-game the pile sits low and quiet, right for a wreck, but it is the dimmest gameplay-layer object in the cellar shots. |
| 8 | Style and set consistency | 8 | Matches the Act 1 plank tiles and arena_cask's wood. |
| 9 | Animation | 7 | Creak 6 x 250 = 1.5 s matches PHASE_SHIFT, with the stock riding the bow. Break: frame 4 to 5 is a 32.5% pop (the V of the two halves, top row 14, becomes the flat pile, top row 28, in 70 ms, so the second snap is never seen); frames 7 and 8 differ by 8 px, so the 140 ms closing frame is effectively a duplicate. |
| 10 | Originality and world fit | 8 | Cellar stock, kegs and bottles; belongs to the Cellar Warden. |

**Overall 7.85.** Does not ship from critic B.

Fixes, ranked:

1. break frame 5: redraw as the mid-drop: each half snapped a second time and the pieces 8 to 10 px above their pile positions, kegs tumbling; frames 6 to 8 then land and settle. This removes the 32.5% pop without changing the frame count or timing.
2. break frames 2 to 4: give the sagging halves a 1 px Ink underside and broken-end outline (keep the W5 top edge), so the outline rule changes at frame 0 when collision goes, not at frame 5.
3. break frame 8: make the settle visible: the lying keg rocks back 1 px and a 2 x 2 dust puff at each end, or fold frame 8 into frame 7 at 240 ms (would change the strip to 8 frames; only if the build owner agrees).
4. break frames 7 and 8: lift the bottle glints and keg head by one step so the pile is not the dimmest thing on the cellar floor.

## arena_chips

| # | Criterion | Score | Evidence |
|:-|:-|-:|:-|
| 1 | Palette discipline | 9 | 0 off-palette; V ramp chips, N7 and N8 stripes, one F5 gold chip, F3 rim on fall and contact frame 0 only, per 4.3. |
| 2 | Silhouette and readability | 7.5 | The falling nine-chip stack and squash read at once. The final three-chip pile is small (bottom 17 rows of the cell) and in ingame_r6_ring_p3 it nearly vanishes against the lit floor. |
| 3 | Scale, grid and technical fit | 8 | 64 x 56, anchor [32, 55], bottom row 55 on every frame, binary alpha. |
| 4 | Outline and line quality | 8 | Burst frames 2 to 5 are 100% Ink with 0 open edge pixels; fall and contact use the F3 rim. |
| 5 | Pixel cleanliness | 8 | 0 interior orphans; scatter chips are clean 4 x 2 lozenges. |
| 6 | Light, form and material | 7.5 | Each chip has a lit top and an edge band; the stack reads as clay chips, but the side shading is one band per chip, so the stack is flatter than arena_die beside it. |
| 7 | Value hierarchy in context | 7 | Body median 3.31 to 4.58 through the burst, but the final held frame drops to **2.98**, under 3:1 against the ring background, and in-game the pile is lost beside the player. |
| 8 | Style and set consistency | 8 | Same Ink weight and V ramp use as arena_die. |
| 9 | Animation | 8 | Fall 2 x 80 loop; burst 450 ms with a 60 ms contact and a real squash on frame 1; the stack steps 9, 5, 4, 3 while 4, 5, 6 chips fly, counts consistent; 120 ms hold. |
| 10 | Originality and world fit | 8 | Casino chips raining in the Vault ring, tied to the Croupier. |

**Overall 7.9.** Does not ship from critic B.

Fixes, ranked:

1. burst frame 5 (the held pile): lift the top chip's face of the three-chip pile to N8 or V6 and give the six shed chips a V6 top edge so the held frame's body median clears 3:1 (now 2.98); keep the F5 gold chip on top of the pile as its glint.
2. burst frames 3 to 5: lay one or two shed chips face up (a 4 x 3 oval rather than a 4 x 2 lozenge) so the pile has a shape at 1x, not only a stack stub.
3. fall frames 0 and 1, burst frames 0 and 1: add a second tone down the stack's shadow side (V2 under V3) so the chips have the same volume as arena_die.

## arena_pulpit

| # | Criterion | Score | Evidence |
|:-|:-|-:|:-|
| 1 | Palette discipline | 8.5 | 0 off-palette; cold C and N stone, T4 to T6 only on the water, L moss, N8 hymnal. 31 px of W1 is the only warm colour and it is near neutral. |
| 2 | Silhouette and readability | 8.5 | Drum, stair with rail, lectern and open hymnal read at 1x; every topple frame shows the tilt direction. |
| 3 | Scale, grid and technical fit | 8 | 144 x 96, anchor [72, 95], bottom row 95 on all 14 frames; stair, rail and plinth stay put. |
| 4 | Outline and line quality | 8 | 72 to 86% Ink; open edge is the plinth on the floor and the spray. Tilted drum outlines step 1:1 consistently. |
| 5 | Pixel cleanliness | 8 | 0 interior orphans; the 111 single-pixel clusters in topple frame 5 are the 45 degree Ink run and spray drops. |
| 6 | Light, form and material | 8 | Stone in four tones, re-lit from the top on the tilted frames; wet versus dry stone separates. |
| 7 | Value hierarchy in context | 8 | Body median 3.28, deliberately under the Choirmaster; in-game the wreck reads as aftermath without competing. |
| 8 | Style and set consistency | 8 | Sits with arena_bell in the basin: same Ink weight and cold palette. |
| 9 | Animation | 7.5 | Idle 4 x 160 loop with offset drips (0.9 to 1.0% change: subtle, acceptable for a cosmetic). Topple 790 ms: crack, tip, 60 ms contact, break-up. Frame 6 to frame 7 drops the pieces 35 px (top row 28 to 63) in 80 ms, the same kind of pop as the shelf, while the new frame 8 only sinks them 11 px. |
| 10 | Originality and world fit | 8.5 | A drowned choir pulpit with its hymnal: tells the Choirmaster's story. |

**Overall 8.1.** Ships (no criterion below 7).

Advisory fix: topple frame 7: put the three pieces mid-fall (about row 45, spray starting) and move the half-sunk drawing to frame 8, so the drop spreads over two frames; frame 9 stays the sunk wreck.

## Summary

| Prop | Overall | Lowest | Verdict (critic B) | Top fix |
|:-|-:|-:|:-|:-|
| arena_cask_fall | 8.0 | 7.5 | Ship | burst frame 3: crown slump in-between |
| arena_shelf | 7.85 | 7 | Return | break frame 5: mid-drop in place of the instant pile |
| arena_chips | 7.9 | 7 | Return | burst frame 5: lift the held pile above 3:1 (now 2.98) |
| arena_pulpit | 8.1 | 7.5 | Ship | topple frame 7: pieces mid-fall before the half-sunk frame |
