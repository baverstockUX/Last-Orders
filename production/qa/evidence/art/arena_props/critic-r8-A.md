# Critic A (art director lens), round 8: arena_cask_fall, arena_chips, arena_pulpit

Rubric: art bible Appendix A, read with sections 3, 4.1, 4.4 to 4.6, 6 and 8.2. Context: design/gdd/boss-arenas.md. Ship rule: overall 8.0 or better, no criterion below 6, palette check passed (metrics.md: 0 off-palette, binary alpha, for all three).

Method: strips cropped and scaled 3x to 4x (nearest) over each act's dominant background; the 2x contact sheet for calibration against the shipped arena_cask, arena_shelf, arena_bell and arena_die; the round 8 in-game 2x captures cropped at 4x around each prop (cellar floor x 380 to 640, ring floor x 0 to 280, basin floor x 840 to 1120); metrics.md for counts, timings, singles and contrast. Earlier critic files were not used for scoring. The code-drawn chip-rain floor ring is ignored.

## arena_cask_fall (fall 2, burst 6, shadow 4)

| # | Criterion | Score | Notes |
|:-|:-|-:|:-|
| 1 | Palette discipline | 8 | Ale is now its own amber material (F5 body, W6 crest, W5 floor, W4 lip), wood stays Tan, Oak, Dark oak, hoops Pewter. F3 hazard rim only on the fall frames, burst 0 and the shadow, as 4.3 asks. |
| 2 | Silhouette and readability | 8 | Falling cask is the shipped cask in a red rim with speed lines: unmistakable. Crown in burst 1 and 2 reads as a splash at 1x. The held pool is a 5 row smear, which is right for residue. |
| 3 | Scale, grid and technical fit | 8 | 80 x 56 cell, anchor [40, 55], binary alpha, bottom row 55 in every burst frame, naming correct. |
| 4 | Outline and line quality | 8 | Crown and drops now step in 2 px runs; the pool's Ink underline is clean. Fall frames carry the rim outside the Ink line by design. |
| 5 | Pixel cleanliness | 8 | 0 singles in burst 1 to 3, 1 in 4 and 5; the 18 in burst 0 are the hazard rim's corners. Drops are full 4 x 3 or 2 x 2 clusters. |
| 6 | Light, form and material | 8 | Top key on cask and staves; staves keep dark undersides on the light ale; wood, iron and ale clearly three materials. |
| 7 | Value hierarchy in context | 7 | In ingame_r8_cellar_cask the held pool is tinted down to a muddy tan close to the stave wood, so it reads as a pile of boards more than spilt ale. It sits low, which is correct for residue, but the amber identity is lost in the room. |
| 8 | Style and set consistency | 9 | Same barrel, hoops and rope as the shipped arena_cask; burst wood matches the shelf wreck. Indistinguishable in hand from the approved set. |
| 9 | Animation | 8 | Shadow telegraph grows over 600 ms with clear ticks; burst 360 ms runs contact, crown, spray, slump, pool, with the hoop rolling out as follow-through. The slump to flat pool (burst 3 to 4) is still a slightly big drop but reads. |
| 10 | Originality and world fit | 8 | An ale cask bursting in the Warden's cellar is exactly the Act 1 fantasy; the rolling hoop is a nice touch. |

**Overall: 8.0. Ships** (no criterion under 6). One criterion at 7, so one fix:

1. Value in context: lift the held pool so it survives the cellar tint. Put the Straw W6 band over the full top (not 60%), add a second N8 glint, or widen the pool's F5 body by a row, then recheck ingame_r8_cellar_cask at 4x: the pool should read as brighter and yellower than the staves lying on it.

## arena_chips (fall 2, burst 7)

| # | Criterion | Score | Notes |
|:-|:-|-:|:-|
| 1 | Palette discipline | 8 | Velvet accent ramp, Gold and Bone from the master; V6 top edges on Velvet; pile top is now a Velvet face. Nothing wasted. |
| 2 | Silhouette and readability | 7 | The falling stack reads as a chip tower at 1x. In burst 2 and 3 the leaning column is a stair of horizontally offset rectangles and reads as a sheared stack or a staircase, not a tipping tower; the flat 9 x 3 loose chips read as sticks at 1x, only the face-up ovals read as chips. |
| 3 | Scale, grid and technical fit | 8 | 64 x 56 cell, anchor [32, 55], bottom row 55 throughout, strip renamed _strip07 correctly, binary alpha. |
| 4 | Outline and line quality | 7 | Each chip slid 2 to 3 px further than the one below gives a sawtooth Ink edge down both sides of the lean in burst 2 and 3; it does not describe a rigid body rotating. Loose chip lines are clean. |
| 5 | Pixel cleanliness | 8 | 0 singles from burst 2 on; the 12 in burst 0 are the hazard rim. Hand-keyed chip shapes have no sub-2 px clusters. |
| 6 | Light, form and material | 7 | Top-lit faces and the 2 px Bone and Pewter edge inserts work; the Bone chips' split lit and grey halves read more like a stripe pattern than form, and the column has no shadow side as it leans. |
| 7 | Value hierarchy in context | 6 | In ingame_r8_ring_p3 the settled pile lies in the ring's darkest corner against maroon curtain shadow; the Velvet chips sink into the Velvet-family background and the Ink line barely separates them. Only the Gold chips carry. The falling stack itself was not caught in the capture, so the hazard's in-room read is unobserved. |
| 8 | Style and set consistency | 7 | Recognisably the same set, but beside arena_die (big clean planes, strong Bone) the chips look busier and lower in contrast; the topple reads less hand-made than the shelf and die breaks. |
| 9 | Animation | 7 | 7 frames, 530 ms, ends held. Burst 1 (nine upright, squashed) to burst 2 (seven leaning at about 30 degrees, two already airborne) has no onset of the tilt, so the topple pops rather than tips; the scatter and settle (burst 4 to 6) are good. |
| 10 | Originality and world fit | 8 | Chip towers are named Vault set dressing (section 6); a tower toppling under "All In" fits Act 3 well. |

**Overall: 7.3. Does not ship.** Ranked fixes:

1. Draw the lean as a rotation, not a shear. In burst 2 and 3 tilt the upper column as one block about the bottom right corner of the third (staying) chip, the chips keeping their bands parallel to the tilt, the upper three or four fanning apart only at the top; the column's two long Ink edges then step in even runs (for example 1, 2, 1, 2) instead of a 2 to 3 px sawtooth. Give the underside of the lean a shadow tone (one step down) so it has form.
2. Add the tilt onset: either redraw burst 1 as nine chips tipped about 10 degrees with the top two lifting, or insert a frame (8 frames, the new one at 60 ms) between the current 1 and 2. The topple should tip, then shed.
3. Value in the room: test the held pile against the curtain shadow it actually lands on, not #0A030C. Brighten the pile's Velvet faces to V5 with a V6 lip, make the pile's middle chip Gold or Bone to break the Velvet run, and make face-up ovals the majority of the loose six (they read as chips; the 9 x 3 flats read as sticks). Recapture ingame ring P3 including one frame of the falling stack inside its ring.
4. Bone chips: replace the half grey halves with a lit top band and a one-step-darker lower band so they shade top to bottom like the other chips.

## arena_pulpit (idle 4, topple 11)

| # | Criterion | Score | Notes |
|:-|:-|-:|:-|
| 1 | Palette discipline | 8 | Cold stone, Teal ramp, moss, Bone hymnal; the lectern is now N2, N3 with a C1 line and no W pixel remains, which honours 4.4 for Act 2. |
| 2 | Silhouette and readability | 7 | Upright it is unmistakably a pulpit (stair, drum, cornice, lectern, book). Through the fall it reads. The held wreck under water is a grey slab with a hymnal and a dark wedge: legible as rubble, only just as a pulpit. |
| 3 | Scale, grid and technical fit | 8 | 144 x 96 cell, anchor [72, 95], bottom row 95 in every frame, _strip11 matches 11 frames, binary alpha. |
| 4 | Outline and line quality | 7 | Mouldings now flush and the 45 degree contact edges are 2 px runs, a clear gain. Topple 2 still has a ragged flute skirt: the fluted base shears out from under the panel and its lower edge is broken, not stepped. |
| 5 | Pixel cleanliness | 7 | 20 to 46 single-colour pixels per tilted frame (the 1 px C2 flute lines and moss), against 0 on contact; 1 px dark flecks beside the base in topple 1 and 2 read as specks rather than debris. |
| 6 | Light, form and material | 8 | Top key kept through the rotation (roundel and cornice re-lit from the top), flutes shadowed away from the key, stone and book clearly different. |
| 7 | Value hierarchy in context | 7 | By design it sits under the boss (median 3.28). In ingame_r8_basin_p3 the wreck reads through the water and the lectern wedge breaks the surface as intended; it does not compete with the Choirmaster. |
| 8 | Style and set consistency | 8 | Sits with arena_bell: same teal stone, moss and Ink weight. |
| 9 | Animation | 7 | 11 frames, 850 ms, a believable arc with a real mid-fall and the lectern turning past the body. The splash is the weak beat: frames 5 to 7 throw stiff rectangular teal posts, 2 to 3 px wide with flat tops, which read as pillars, not water; the cask's ale crown shows what a splash should look like in this set. |
| 10 | Originality and world fit | 8 | A drowned choir pulpit with its hymnal coming to rest open on the wreck is good Cistern storytelling. |

**Overall: 7.5. Does not ship.** Ranked fixes:

1. Redraw the splash in topple 5 to 7 as water, not posts: on contact a crown of tapering spikes rising from the impact point (T5 body, T6 crest, Ink line, 2 px runs), tallest at frame 6 and leaning outward, breaking into 4 x 3 and 2 x 2 drops in frame 7 that fall back by frame 8. Model it on the cask_fall crown so the two splashes in the set agree.
2. Clean topple 1 and 2: remove the 1 px dark flecks beside the base (or make them 2 x 2 stone chips with an Ink line), and redraw frame 2's flute skirt as part of one rigid drum so its lower edge steps in even runs with the panel above it.
3. Give the held wreck (topple 8 to 10) one pulpit cue in silhouette at 1x: let the cornice lip stand proud of the drum by 2 px at the end facing the stair, or show one arch of the panel on the exposed face, so the slab under water still says "the pulpit" and not just "a block".
4. Cut single-colour pixels in the tilted frames: merge the 1 px C2 flute lines into 2 px pairs or drop alternate ones, and fold isolated moss pixels into the 3 x 3 clumps.

## Summary

| Prop | Overall | Lowest criterion | Verdict |
|:-|-:|:-|:-|
| arena_cask_fall | 8.0 | 7 (value in context) | Ships |
| arena_chips | 7.3 | 6 (value in context) | Returns |
| arena_pulpit | 7.5 | 7 (silhouette, outline, cleanliness, value, animation) | Returns |
