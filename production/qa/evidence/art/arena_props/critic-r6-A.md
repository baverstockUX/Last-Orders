# Critic A (art director lens): boss-arena props, round 6

Scored against design/art/art-bible.md Appendix A, read with sections 3, 4.1, 4.4 to 4.6, 6 and 8.2. Calibration: the shipped arena_cask, arena_die and arena_bell. Frames are numbered from 0 within each strip.

Method: every strip composited over its act background (cellar #0E0A12, basin #02090C, ring #0A030C) at 2x to 4x nearest neighbour in /tmp/r6pa; break and topple laid out frame by frame; the four ingame_r6 captures read whole and cropped at 2x around each prop; metrics.md for counts, bounding boxes, timings and contrast. The code-drawn chip-rain floor ring is ignored.

## arena_cask_fall (fall, burst, ale pool, shadow telegraph)

| # | Criterion | Score | Note |
|:-|:-|-:|:-|
| 1 | Palette discipline | 8 | M ramp wood, N iron hoops, F3 hazard rim and ticks used as 4.3 asks; 13 to 14 colours, 0 off-palette. |
| 2 | Silhouette and readability | 8 | Stretched cask with speed lines reads as falling; the burst fan of staves and spray reads at 1x. |
| 3 | Scale, grid and technical fit | 8 | 80x56 cell, anchor [40, 55], burst bottom row 55 on every frame, binary alpha. |
| 4 | Outline and line quality | 8 | Clean Ink on cask and staves; the F3 rim now sits on the fall frames and burst 0 only, which reads as intended. |
| 5 | Pixel cleanliness | 8 | 0 orphans; spray droplets in burst 1 to 3 are 1 to 2 px particles, allowed by section 6. |
| 6 | Light, form and material | 7 | Cask and staves are top lit in 3 tones plus highlight, but the ale pool in burst 3 to 5 is a 3 to 4 px brown strip in the same wood tones as the staves: it reads as debris, not liquid. There is no wet highlight and no ale colour distinct from wood. |
| 7 | Value hierarchy in context | 7 | Sprite contrast is good (median 5.07:1). ingame_r6_cellar_cask.png shows only an upright, unrimmed cask about 14 px wide resting on the floor at x 720, with no shadow telegraph and no burst; I cannot match it to any strip frame, so the in-game drop is not yet evidenced. Against the dark arch it reads but does not pop. |
| 8 | Style and set consistency | 8 | Same hoops, wood and Ink as the shipped arena_cask it drops from. |
| 9 | Animation | 8 | 2-frame fall at 80 ms, contact, spray peak, settle; hoop ring flips and lies flat in burst 4 to 5, a good touch. |
| 10 | Originality and world fit | 8 | A dropped cask of ale belongs to the Cellar Warden's arena. |

**Overall 7.8. Lowest 7. Does not ship.**

Fixes, ranked:
1. Paint the ale pool as liquid in burst 3 to 5: a flat ellipse about 3 px tall in an ale amber (F or H tones, not the stave wood M tones) with a 1 to 2 px lit top band and one 2 px glint cluster, and lay the broken staves on top of it so wood and ale separate.
2. Recapture ingame_r6_cellar_cask.png on the fall or burst 0 frame with the shadow telegraph visible, or explain the unrimmed floor cask in it; as captured it does not show the prop's hazard read.
3. In burst 2 to 3 lift the spray's top cluster one step (F5 rather than tan) so the peak of the burst outranks the wood debris.

## arena_shelf (idle, creak, break, wreck)

| # | Criterion | Score | Note |
|:-|:-|-:|:-|
| 1 | Palette discipline | 8 | M ramp plank, N iron brackets, wine bottles and mugs within the 32; 20 colours, 0 off-palette. |
| 2 | Silhouette and readability | 9 | State is obvious from the silhouette in every frame: level, sagging, snapped into a V, wreck on the floor. |
| 3 | Scale, grid and technical fit | 8 | 160x64 cell, anchor [0, 14], plank 6 px with a lit lip per section 6, no Ink on the platform as 8.2 asks. |
| 4 | Outline and line quality | 8 | Items are Inked and clean; plank edges use the ramp's darkest tone. |
| 5 | Pixel cleanliness | 8 | 0 orphans; dust under the plank in break 0 to 4 is 1 to 2 px particles. |
| 6 | Light, form and material | 8 | Lit top lip, hooped casks, bottle highlights; wood, glass, pewter and iron read as different materials. |
| 7 | Value hierarchy in context | 8 | In ingame_r6_cellar_p2.png the wreck lies low and busy enough to read as set dressing while the Grunt and the Warden sit above it. |
| 8 | Style and set consistency | 8 | Casks match arena_cask; bottles and mugs match the tavern props. |
| 9 | Animation | 7 | Creak builds well and the V snap with tumbling items is clear, but break 4 to break 5 jumps from the deep V (y 14 to 60) to a near-flat wreck floating at y 28 to 55, with items teleporting to their rest positions; break 6 to 8 are almost identical holds. |
| 10 | Originality and world fit | 8 | A loaded cellar shelf, fits the Warden's cellar. |

**Overall 8.0. Lowest 7. Ships.**

Optional fix: redraw break 5 as the impact frame (both halves hitting the floor at y 40 to 61, items mid-bounce one row above their rest positions) and let break 6 be the settle, so the floor contact is seen rather than skipped.

## arena_chips (fall, burst, scatter)

| # | Criterion | Score | Note |
|:-|:-|-:|:-|
| 1 | Palette discipline | 8 | V ramp chips, one F chip, N cap, F3 hazard rim on the fall and contact frames. |
| 2 | Silhouette and readability | 8 | A falling stack reads at 1x; the nine chips now match between fall and contact. |
| 3 | Scale, grid and technical fit | 8 | 64x56, anchor [32, 55], bottom row 55 throughout. |
| 4 | Outline and line quality | 8 | Clean Ink on stack and flying chips; tilted chips are 2 px lozenges now. |
| 5 | Pixel cleanliness | 7 | The chip edge spots on the fall and burst stacks are still single grey pixels inside a band, one per chip, which read as noise at 1x. |
| 6 | Light, form and material | 8 | Lower chips now sit in darker V tones and the upper chips lighter, so the stack reads as one lit cylinder. |
| 7 | Value hierarchy in context | 7 | In ingame_r6_ring_p3.png the settled pile (burst 5) is pink on a pink-lit floor; its cap goes mauve and the stack merges with the floor glow. The scattered chips read only as hot pink lozenges. |
| 8 | Style and set consistency | 8 | Sits with arena_die and the Act 3 palette. |
| 9 | Animation | 8 | Stretch fall, contact puff, squash, scatter, settled pile; counts now consistent. |
| 10 | Originality and world fit | 8 | Chip rain from the gallery belongs to the Croupier's ring. |

**Overall 7.8. Lowest 7. Does not ship.**

Fixes, ranked:
1. Lift the settled pile in burst 3 to 5 off the lit floor: keep the N7 cap with an N8 highlight cluster, give the bottom chip the darkest V tone with a full Ink base line, and make one middle chip the F chip so the pile has a light accent the floor cannot match.
2. Replace the single-pixel grey edge spots on every chip in fall 0 to 1 and burst 0 to 5 with 2 px inserts on alternating chips.
3. Give the scattered flat chips in burst 4 to 5 an Ink underside row so they sit on the floor instead of floating in its glow.

## arena_pulpit (idle, topple)

| # | Criterion | Score | Note |
|:-|:-|-:|:-|
| 1 | Palette discipline | 8 | T ramp base and water, N stone, moss and parchment within the 32; 20 colours, 0 off-palette. |
| 2 | Silhouette and readability | 8 | Tall arched lectern with a stair and open book; dominant shape survives at 1x and 50%. |
| 3 | Scale, grid and technical fit | 8 | 144x96, anchor [72, 95], bottom row 95 in every frame, 10 frames named _strip10. |
| 4 | Outline and line quality | 7 | Rotated frames topple 3 to 6 carry uneven stair-steps on the outline and the window arches; topple 6 shows two overlapping copies of the arched panel, which doubles edges. |
| 5 | Pixel cleanliness | 7 | Moss and arch clusters break up in topple 4 to 6 where the body is rotated; reads as resampled rather than redrawn. |
| 6 | Light, form and material | 7 | Idle is well lit from above; in topple 4 to 6 the highlights rotate with the body, so the lit face points right rather than up (4.6 rule 1). |
| 7 | Value hierarchy in context | 7 | Kept low under the boss by design, and that works; but in ingame_r6_basin_p3.png the toppled drum under water reads as a grey crate beside the stair, and the open book (the one clue it was a pulpit) is lost. |
| 8 | Style and set consistency | 8 | Matches arena_bell's drowned stone and teal. |
| 9 | Animation | 8 | 10 frames, 790 ms; wobble, tip, fall, splash; the new topple 8 sinks the drum smoothly into the rest pose. |
| 10 | Originality and world fit | 8 | A drowned choir pulpit fits the Choirmaster and section 6's choir loft. |

**Overall 7.6. Lowest 7. Does not ship.**

Fixes, ranked:
1. Redraw topple 6 as one body breaking at a single seam (upper lectern hinging off the drum with one clean crack), not two overlapping copies of the arched panel.
2. Hand-clean the rotated frames topple 3 to 6: consistent 1, 2, 3 outline steps, rebuilt 2 px moss and arch clusters, and re-light the faces that now point up so the key stays from the top.
3. Keep the open book visible in the rest frames topple 8 to 9 (parchment N7 with an Ink edge, lying open beside the drum, above the waterline) so the wreck still says pulpit in the basin.

## Summary

| Prop | Overall | Lowest | Verdict |
|:-|-:|-:|:-|
| arena_cask_fall | 7.8 | 7 | Not yet |
| arena_shelf | 8.0 | 7 | Ships |
| arena_chips | 7.8 | 7 | Not yet |
| arena_pulpit | 7.6 | 7 | Not yet |
