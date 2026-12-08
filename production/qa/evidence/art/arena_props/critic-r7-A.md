# Critic A (art director lens): boss-arena props, round 7

Scored against design/art/art-bible.md Appendix A, read with sections 3, 4.1, 4.4 to 4.6, 6 and 8.2, with design/gdd/boss-arenas.md as context. Calibration: the shipped arena_cask, arena_die and arena_bell, not an ideal. Inputs: the strips at 2x to 4x over an Act background tone (my own crops), contact_sheet_2x.png, metrics.md (round 7) and the four ingame_r7 captures. Frames are numbered from 0 within each strip. The code-drawn chip-rain floor ring is ignored. Ship rule: overall 8.0 or better, no criterion below 6.

## arena_cask_fall (fall, burst, ale pool, shadow telegraph)

**Overall 7.9. Lowest 7. Does not ship (close).**

| # | Criterion | Score | Notes |
|:-|:-|-:|:-|
| 1 | Palette discipline | 8.5 | The round 7 fix lands: the ale is its own amber material (F5 body, W6 crests, W5 floor rows, W4 lip), the staves keep Tan, Oak and Dark oak, so wood and ale no longer merge. F3 hazard rim on the contact frame only, as 4.3 asks. 0 off-palette. |
| 2 | Silhouette and readability | 8 | Fall: a cask with speed ticks. Burst 0: the cask on a splash crown. Burst 1 to 2: a clear radial crown with staves and a hoop thrown. Burst 3 slump reads as a collapse rather than a step. |
| 3 | Scale, grid and technical fit | 8 | 80 x 56, anchor [40, 55], bottom row 55 in every burst and shadow frame, binary alpha. |
| 4 | Outline and line quality | 7.5 | Ink on the crown and staves is clean. The crown tongues in burst 1 end in blunt 2 px tips of differing step, and the 3 px pool's rounded ends step unevenly (1, 2, 1) at 1x. |
| 5 | Pixel cleanliness | 8 | 0 orphans per metrics and by eye. Flying drops are 2 x 2 clusters. |
| 6 | Light, form and material | 8 | Lit top band on the crown and pool, W5 underside, Candle glint on the pool. The tongues are still mostly one flat F5 with little side shading, but ale is a liquid and this is acceptable. |
| 7 | Value hierarchy in context | 7 | Standalone it pops (3:1 share 50%). In ingame_r7_cellar_cask.png the burst lands on the Warden and is almost wholly hidden by him; only a hint shows at his feet, so the in-game read is unproven. The pool (F5, W6 top) also sits directly on the cellar floor's warm lit lip, amber on amber, so its 1x read at rest is at risk. |
| 8 | Style and set consistency | 8 | Staves and hoops match the shipped arena_cask exactly; detail level matches arena_die's break. |
| 9 | Animation | 8 | Counts and timings unchanged and in range; crown, peak, slump, pool, settle is now a proper sequence with no crown-to-flat jump. Burst 4 to 5 is near static (2% change), an honest hold. |
| 10 | Originality and world fit | 8 | A spilt cask of ale in the Warden's cellar; the upright hoop left standing is a nice touch. |

Ranked fixes:
1. Evidence and staging, not pixels first: get a capture where the burst and pool are seen (draw the burst above the boss, or capture a drop that misses him). Without it criterion 7 cannot reach 8.
2. Separate the pool from the floor lip: give the pool a 1 px Ink or W4 underline along its floor row and drop the W6 band to the middle 60% of its length, so amber ale does not fuse with the warm lit floor edge at 1x.
3. Add a W5 shadow side (right-hand pixels) to the four tallest crown tongues in burst 1 and 2 and even their tips to a consistent 1 px point.

## arena_shelf (idle, creak, break, wreck)

**Overall 8.2. Lowest 8. Ships.**

| # | Criterion | Score | Notes |
|:-|:-|-:|:-|
| 1 | Palette discipline | 8 | Oak plank with a W5 top, Pewter brackets, green and wine bottles, pewter tankards, kegs in the cask wood. One accent ramp (M). |
| 2 | Silhouette and readability | 8.5 | The V of the first snap is unmistakable at 1x; the new second snap (frame 5) and the flattening outer pieces read clearly; the wreck is a low pile. |
| 3 | Scale, grid and technical fit | 8 | 160 x 64, anchor [0, 14]; the walking plank carries no Ink by the tile rule; wreck at cell row 61 as before. |
| 4 | Outline and line quality | 8 | The falling boards now carry their Ink line from frame 0 to the pile, so they read as objects, not platform. Diagonal boards step in even runs. |
| 5 | Pixel cleanliness | 8 | 0 orphans; dust is 1 to 2 px particles in palette, as 6 allows. |
| 6 | Light, form and material | 8 | Top key held through the rotation; glass, pewter and wood are three different materials. |
| 7 | Value hierarchy in context | 8 | In ingame_r7_cellar_p2.png the wreck sits low and quiet at the Warden's feet, readable as rubble, never competing with the boss or the hero (3.0 hero versus supporting shapes). |
| 8 | Style and set consistency | 8.5 | Kegs and bottles match arena_cask and the cellar dressing. |
| 9 | Animation | 8 | 10 frames, 820 ms: snap, second snap, mid-drop, impact with low dust, settle with a 1 px rock, rest. Clear and weighty. The creak (6 x 250 ms) is a readable tell. |
| 10 | Originality and world fit | 8.5 | A cellar shelf of the inn's own stock, collapsing; it belongs to Act 1. |

Optional polish (not required to ship): in the held wreck the upright keg on top is the cleanest shape in the pile and draws the eye a little; tip it 1 to 2 px further or tuck it lower so the pile reads as one cluster.

## arena_chips (fall, burst, scatter)

**Overall 7.9. Lowest 7.5. Does not ship (close).**

| # | Criterion | Score | Notes |
|:-|:-|-:|:-|
| 1 | Palette discipline | 8 | V ramp chips, a Gold chip and Bone chips; shed chips with V6 tops; Bone and Pewter edge inserts alternate by side as 4.6 implies. Counts and colours now match from the fall to the held pile. |
| 2 | Silhouette and readability | 8 | Fall and contact: a tall banded cylinder, clearly a chip stack. Scattered chips read as chips (edge-on lozenges and two face-up ovals). |
| 3 | Scale, grid and technical fit | 8 | 64 x 56, anchor [32, 55], bottom row 55 in every frame, binary alpha. |
| 4 | Outline and line quality | 8 | Clean Ink on the stack and the face-up ovals; the held pile now has a full Ink base. |
| 5 | Pixel cleanliness | 8 | 0 orphans; the grey N5 spot is gone; inserts are 2 px clusters. |
| 6 | Light, form and material | 8 | The held pile's top Bone chip with a Candle highlight gives a real top key; banding reads as stacked discs. |
| 7 | Value hierarchy in context | 7.5 | Held body:bg median rose to 4.58. In ingame_r7_ring_p3.png the two remnants by the hero read, but small and dim under the red arena tint; the white-topped pile with pink bands reads as much like a little cake or pot as a chip pile at 1x. |
| 8 | Style and set consistency | 8 | Chunky, toy-like Vault language matches arena_die. |
| 9 | Animation | 7.5 | Burst 1 to 2 is the weak step: in one 60 ms frame the nine-chip stack becomes a three-chip pile with six chips already well in the air, so the scatter pops rather than spills. The rest of the scatter, with chips tumbling edge-on to face-up, is good. |
| 10 | Originality and world fit | 8 | Chip towers are named Vault dressing (section 6); a falling tower of the house's money fits the Croupier. |

Ranked fixes:
1. Make burst 1 to 2 a topple, not a pop: in burst 2 keep the top four or five chips as a leaning, sliding column (tilted 15 to 25 degrees, still touching) with only two or three chips airborne, so the eye sees the tower fall apart. No frame-count change needed.
2. Read as chips, not a cake, at 1x: give the top Bone chip of the held pile an edge insert like the others and a 1 px darker V or N band under its cap, and let the pile's top be a slightly visible ellipse (2 rows of face) rather than a domed white cap.
3. Push the held pile's lowest step a tone darker on its shadow side so it separates from the red-lit Vault floor.

## arena_pulpit (idle, topple, held wreck)

**Overall 7.9. Lowest 7.5. Does not ship (close).**

| # | Criterion | Score | Notes |
|:-|:-|-:|:-|
| 1 | Palette discipline | 8 | Stone on the T ramp with N greys, weed green, Bone hymnal, cold spray; Act 2 cold key held (4.4). |
| 2 | Silhouette and readability | 8 | Idle is the strongest pulpit read in the set; the topple arc is clear and the lectern and hymnal break-off in frame 6 is now one clean seam. The held wreck reads as a stone slab with a book on it: just enough. |
| 3 | Scale, grid and technical fit | 8 | 144 x 96, anchor [72, 95], bottom row 95 in every frame, binary alpha. |
| 4 | Outline and line quality | 7.5 | The tilted frames are much cleaner (weed clumps, the 2 x 2 boss). Remaining: the long tilted edges of the drum in frames 4 and 5 have irregular steps (runs of 2, 3, 2, 4) and the cornice corner doubles in frame 5. |
| 5 | Pixel cleanliness | 7.5 | 0 orphans by metric. Frame 8 has a 1 to 2 row dark brown sliver on the cell floor under the body (the upturned lectern) that reads as a stray mark rather than an object at 1x. |
| 6 | Light, form and material | 7.5 | Re-lit from the top through the fall; stone versus Bone pages versus weed are distinct. The drum's fluting goes flat cyan at 63 to 76 degrees and loses its shadow side. |
| 7 | Value hierarchy in context | 7.5 | In ingame_r7_basin_p3.png the wreck sits deliberately low under water at the right and never competes with the Choirmaster; the hymnal is the one light shape that says pulpit. The standing stair beside it is now the stronger silhouette of the two. |
| 8 | Style and set consistency | 8 | Proportions and stone treatment match arena_bell and the Cistern columns. |
| 9 | Animation | 8 | 11 frames, 850 ms; the new mid-fall frame 7 fixes the round 6 jump; the hinge and thrown hymnal give follow-through. Frames 4 to 5 still advance more than their neighbours. |
| 10 | Originality and world fit | 8.5 | A drowned choir pulpit with an open hymnal; the strongest story prop of the four. |

Ranked fixes:
1. Make the lectern in frames 8 to 10 an object: a 6 to 8 px upturned wedge with an Ink line breaking the water surface (one or two rows above it), not a 1 to 2 row sliver on the cell floor. It also lifts the wreck's "pulpit" read beside the hymnal.
2. Clean the tilted drum edges in frames 4 and 5 to consistent runs for their angle and remove the doubled cornice corner in frame 5.
3. Give the fluting a 1 px shadow column on its lower side in frames 6 to 8 so the drum keeps its form as it rotates.
4. Optional: tip or crack the top two stair steps in the held frames so the stair does not out-read the wreck.

## Summary

| Prop | Overall | Lowest | Verdict | Top fix |
|:-|-:|-:|:-|:-|
| arena_cask_fall | 7.9 | 7 | Does not ship | Capture the burst and pool unobscured by the boss (draw above him), and separate the amber pool from the warm floor lip |
| arena_shelf | 8.2 | 8 | Ships | None required |
| arena_chips | 7.9 | 7.5 | Does not ship | Turn burst 1 to 2 into a leaning, sliding column with two or three chips airborne |
| arena_pulpit | 7.9 | 7.5 | Does not ship | Draw the upturned lectern in frames 8 to 10 as a real wedge breaking the water, not a floor sliver |
