# Boss-arena props: metrics (round 9)

Observations from `assets/art/_wip/arena_props/evidence.py` (and `tools/asset-pipeline/strip_check.py`, appended per sprite). Colours are counted per strip; the palette is the master 32 plus the one accent ramp named. Change is the share of the cell's pixels that differ from the previous frame.

| Sprite | Ramp | Cell | Anchor | Anim | Frames | ms | Loop | Colours | Off-palette | Alpha binary | Figure bbox (frame 0) | Change per frame (%) |
|:-|:-|:-|:-|:-|-:|:-|:-|-:|-:|:-|:-|:-|
| arena_cask | M | 32x56 | [16, 0] | idle | 4 | 160 | True | 14 | 0 | True | 24x56 at 4,0 | 18, 18, 17 |
| arena_cask | M | 32x56 | [16, 0] | creak | 4 | 150 | False | 14 | 0 | True | 25x56 at 5,0 | 42, 42, 39 |
| arena_cask | M | 32x56 | [16, 0] | spent | 1 | 200 | False | 6 | 0 | True | 10x23 at 11,0 | n/a |
| arena_cask | M | 32x56 | [16, 0] | rearm_wait | 4 | 4000 | False | 6 | 0 | True | 10x23 at 11,0 | 6, 7, 10 |
| arena_cask | M | 32x56 | [16, 0] | rearm | 6 | 150 | False | 14 | 0 | True | 24x49 at 4,0 | 19, 28, 31, 30, 26 |
| arena_cask_fall | M | 80x56 | [40, 55] | fall | 2 | 80 | True | 13 | 0 | True | 30x48 at 25,2 | 14 |
| arena_cask_fall | M | 80x56 | [40, 55] | burst | 6 | 60 | False | 15 | 0 | True | 62x25 at 9,31 | 26, 26, 24, 15, 2 |
| arena_cask_fall | M | 80x56 | [40, 55] | shadow | 4 | 150 | False | 5 | 0 | True | 34x7 at 23,49 | 5, 6, 7 |
| arena_shelf | M | 160x64 | [0, 14] | idle | 1 | 200 | True | 20 | 0 | True | 160x34 at 0,0 | n/a |
| arena_shelf | M | 160x64 | [0, 14] | creak | 6 | 250 | False | 20 | 0 | True | 160x34 at 0,0 | 9, 10, 8, 9, 9 |
| arena_shelf | M | 160x64 | [0, 14] | break | 10 | 80 | False | 20 | 0 | True | 160x34 at 0,0 | 19, 22, 27, 31, 30, 32, 28, 6, 3 |
| arena_bell | T | 84x70 | [42, 0] | idle | 8 | 160 | True | 16 | 0 | True | 38x57 at 23,0 | 4, 4, 4, 4, 4, 4, 4 |
| arena_bell | T | 84x70 | [42, 0] | toll | 6 | 60 | False | 17 | 0 | True | 37x57 at 30,0 | 25, 21, 26, 31, 26 |
| arena_bell | T | 84x70 | [42, 0] | recharge | 4 | 4000 | False | 17 | 0 | True | 38x57 at 23,0 | 9, 11, 12 |
| arena_pulpit | T | 144x96 | [72, 95] | idle | 4 | 160 | True | 19 | 0 | True | 73x85 at 25,11 | 1, 1, 1 |
| arena_pulpit | T | 144x96 | [72, 95] | topple | 11 | 80 | False | 19 | 0 | True | 73x85 at 25,11 | 9, 19, 19, 24, 27, 24, 24, 19, 9, 7 |
| arena_die | V | 56x48 | [28, 47] | idle | 1 | 200 | True | 16 | 0 | True | 37x33 at 9,15 | n/a |
| arena_die | V | 56x48 | [28, 47] | hit | 3 | 60 | False | 16 | 0 | True | 39x36 at 10,12 | 36, 13 |
| arena_die | V | 56x48 | [28, 47] | cracked1 | 1 | 200 | True | 16 | 0 | True | 37x33 at 9,15 | n/a |
| arena_die | V | 56x48 | [28, 47] | hit2 | 3 | 60 | False | 16 | 0 | True | 39x36 at 10,12 | 36, 14 |
| arena_die | V | 56x48 | [28, 47] | cracked2 | 1 | 200 | True | 16 | 0 | True | 37x33 at 9,15 | n/a |
| arena_die | V | 56x48 | [28, 47] | break | 6 | 70 | False | 16 | 0 | True | 37x33 at 9,15 | 35, 49, 40, 47, 38 |
| arena_die | V | 56x48 | [28, 47] | form | 6 | 80 | False | 16 | 0 | True | 56x15 at 0,33 | 44, 46, 40, 14, 6 |
| arena_chips | V | 64x56 | [32, 55] | fall | 2 | 80 | True | 15 | 0 | True | 22x56 at 21,0 | 21 |
| arena_chips | V | 64x56 | [32, 55] | burst | 8 | 60 | False | 16 | 0 | True | 42x41 at 11,15 | 27, 26, 18, 19, 21, 19, 14 |

## Critic method: orphans, Ink edge, 3:1 share

Measured with `qa.py`, the round 1 critics' method (critic-r1-B.md, Method and calibration): orphans are interior opaque pixels with no same-colour 4-neighbour, per 100 opaque pixels, over all frames of the anim; Ink edge is the share of outer edge pixels that are Ink N1; 3:1 is the share of opaque pixels whose colour reaches 3:1 against the median luminance of the act's `mid.png`. Bottom rows are per frame. Calibration from critic B: tavern props 0.0 to 0.9 orphans per 100 px, Act 1 tiles 0.6. Platform pixels (the shelf plank) carry no Ink by rule, and the hazard frames end in an F3 rim outside the Ink line, so their Ink edge share is low by design.

| Sprite | Anim | Orphans /100 px | Orphans | Ink edge | 3:1 share | Colours | Bottom row per frame | Round 1 frame 0 (orphans /100, 3:1) | Round 6 (critic B: interior orphans, lowest body:bg median) |
|:-|:-|-:|-:|-:|-:|-:|:-|:-|:-|
| arena_cask | idle | 0.0 | 1 | 94% | 47% | 14 | 55, 55, 55, 55 | 5.3, 29% | 0, 5.07 |
| arena_cask | creak | 0.1 | 2 | 81% | 48% | 14 | 55, 55, 55, 55 | 5.3, 29% | 0, 5.07 |
| arena_cask | spent | 0.0 | 0 | 86% | 40% | 6 | 22 | 5.3, 29% | 0, 5.07 |
| arena_cask | rearm_wait | 0.0 | 0 | 89% | 51% | 6 | 22, 28, 31, 34 | 5.3, 29% | 0, 5.07 |
| arena_cask | rearm | 0.0 | 0 | 93% | 47% | 14 | 48, 49, 51, 54, 55, 55 | 5.3, 29% | 0, 5.07 |
| arena_cask_fall | fall | 0.0 | 0 | 0% | 45% | 13 | 49, 51 | 6.5, 28% | 0, 3.19 (shadow) / 5.07 (burst) |
| arena_cask_fall | burst | 0.0 | 0 | 82% | 49% | 15 | 55, 55, 55, 55, 55, 55 | 6.5, 28% | 0, 3.19 (shadow) / 5.07 (burst) |
| arena_cask_fall | shadow | 0.0 | 0 | 78% | 36% | 5 | 55, 55, 55, 55 | 6.5, 28% | 0, 3.19 (shadow) / 5.07 (burst) |
| arena_shelf | idle | 0.0 | 0 | 59% | 35% | 20 | 33 | 3.5, 12% | 0, 3.09 |
| arena_shelf | creak | 0.0 | 0 | 57% | 35% | 20 | 33, 33, 36, 41, 46, 51 | 3.5, 12% | 0, 3.09 |
| arena_shelf | break | 0.0 | 0 | 96% | 30% | 20 | 33, 38, 41, 53, 59, 59, 56, 61, 61, 61 | 3.5, 12% | 0, 3.09 |
| arena_bell | idle | 0.0 | 0 | 94% | 46% | 16 | 56, 56, 56, 56, 56, 56, 56, 56 | 1.4, 30% | 0, 3.86 |
| arena_bell | toll | 0.1 | 7 | 60% | 57% | 17 | 56, 55, 55, 56, 63, 64 | 1.4, 30% | 0, 3.86 |
| arena_bell | recharge | 0.0 | 2 | 56% | 37% | 17 | 56, 64, 60, 57 | 1.4, 30% | 0, 3.86 |
| arena_pulpit | idle | 0.0 | 0 | 80% | 37% | 19 | 95, 95, 95, 95 | 1.6, 23% | 0, 3.28 |
| arena_pulpit | topple | 0.0 | 0 | 81% | 39% | 19 | 95, 95, 95, 95, 95, 95, 95, 95, 95, 95, 95 | 1.6, 23% | 0, 3.28 |
| arena_die | idle | 0.3 | 3 | 100% | 55% | 16 | 47 | 2.2, 71% | 2 to 3, 11.33 |
| arena_die | hit | 0.2 | 6 | 95% | 58% | 16 | 47, 47, 47 | 2.2, 71% | 2 to 3, 11.33 |
| arena_die | cracked1 | 0.3 | 3 | 100% | 52% | 16 | 47 | 2.2, 71% | 2 to 3, 11.33 |
| arena_die | hit2 | 0.2 | 6 | 95% | 55% | 16 | 47, 47, 47 | 2.2, 71% | 2 to 3, 11.33 |
| arena_die | cracked2 | 0.3 | 3 | 100% | 49% | 16 | 47 | 2.2, 71% | 2 to 3, 11.33 |
| arena_die | break | 0.0 | 2 | 73% | 51% | 16 | 47, 47, 47, 47, 47, 47 | 2.2, 71% | 2 to 3, 11.33 |
| arena_die | form | 0.1 | 6 | 81% | 55% | 16 | 47, 47, 47, 47, 47, 47 | 2.2, 71% | 2 to 3, 11.33 |
| arena_chips | fall | 0.0 | 0 | 0% | 60% | 15 | 55, 55 | 2.2, 55% | 0, 2.98 (burst 5) |
| arena_chips | burst | 0.0 | 0 | 88% | 50% | 16 | 55, 55, 55, 55, 55, 55, 55, 55 | 2.2, 55% | 0, 2.98 (burst 5) |

Shelf walking plank alone (idle, rows 14 to 19, x 0 to 159): 55% of its pixels reach 3:1 against the Act 1 mid layer; Ink on the plank: 0 px.

Notes: every frame passes through `lib.despeckle` as a last step (an orphan takes its most common 4-neighbour's colour; the F3 hazard rim, C6 glass glints, F5 glints and F6 sparkles are protected where a prop needs them; the shelf now protects nothing). The pulpit's lower 3:1 share is deliberate: it stays under the boss. The cask_fall shadow is a ground telegraph (art bible 4.3): an ellipse 20 x 5 growing to 38 x 8, a 2 px F3 rim inside an Ink line with an F4 inner row on the upper arc, an N5 fill with an N6 centre, and a 4 px F3 tick with a 2 px F4 core at each end; per frame 3:1 share 31%, 32%, 36%, 40%.

Recharge (arena_bell) change per frame, as a share of the 84 x 70 cell: 9%, 11%, 12%.

Round 6 changes (critic-r5-A.md and critic-r5-B.md): arena_pulpit topple is now 10 frames, was 9 (an in-between frame 8 where the drum sinks half way between the old frames 7 and 8); frame_ms 80, 80, 80, 70, 70, 60, 80, 80, 70, 120 = 790 ms, was 750 ms; strip renamed to _strip10. arena_cask_fall burst: the F3 hazard rim is now on the contact frame 0 only (round 5 had it on frames 0 to 2). arena_chips: the fall frames now carry the nine chips the contact frame lands (round 5 fell nine and landed seven); no frame-count or timing change. No cell, anchor, frame-count or timing change for arena_shelf, arena_cask_fall or arena_chips. arena_cask, arena_die and arena_bell are frozen and were not touched.

## Round 7 changes

From critic-r6-A.md and critic-r6-B.md. arena_cask, arena_die and arena_bell are frozen and were not touched (their strips are byte-identical to round 6).

- arena_cask_fall: the ale is its own material, amber, not the stave wood. Crown (burst 0 to 2): Gold F5 body, Straw W6 lit top edge and crests, Honey W5 floor rows, Tan W4 outer lip, Ink line (the F3 rim still on burst 0 only); flying drops F5 over W5. Burst 3 is now the slump: the crown sinks into four low humps (half height, sliding outward) over the spreading pool, so burst 2 to 3 is no longer a crown-to-flat step. Burst 3 to 5: the pool is a flat ellipse 44 x 3 (rows 53 to 55, the ends rounded) with a W6 lit top band, F5 body, W5 floor row and ends, one 2 px Candle N8 glint and an Ink line over it; the four staves lie on it in their own Tan, Oak and Dark oak with their undersides kept (only their floor row sinks), so dark wood sits on light ale. No frame-count, timing, cell or anchor change.
- arena_shelf: break is now 10 frames, was 9 (strip renamed _strip10); frame_ms 80, 80, 80, 70, 70, 60, 60, 80, 100, 140 = 820 ms, was 790 ms. Frame 5 (new) is the second snap: each half breaks in two, the outer pieces still hang steep off the tearing brackets while the inner pieces drop flat. Frame 6 is the mid-drop: the outer pieces torn off and flattening, the stock 9 px over its rest places. Frame 7 is the impact: the planks in their pile places, dust bursting out low at both ends and under the middle, the glass and pewter bouncing 1 to 2 rows clear. Frame 8 is the settle: dust lifting and thinning, the lying keg rocked 1 px, the standing keg tipped back 6 degrees, loose glass 1 to 2 px short of its place. Frame 9 is the wreck at rest (cell row 61 on the floor, as before). The falling boards carry a 1 px Ink line from break frame 0 (when collision goes) to the pile, under the W5 top edge in frame 4. Idle and creak are unchanged and the platform plank still has no Ink.
- arena_chips: the nine chips are now, bottom-up, the three that stay as the pile (Velvet, Gold, Bone) and the six that shed (counts and colours match from the fall to the held frame). The held pile: the bottom chip a tone down with a full Ink base, the Gold chip in the middle, the top Bone chip a tone up under its N7 cap with a 3 x 2 Candle N8 highlight. Every shed chip's top edge is step 6 of its ramp (V6 on Velvet); two of them come to rest face up (9 x 5 ovals with a 2 x 2 insert). The edge inserts are 2 px wide and the full height of the band, on alternating chips, Bone N7 on the lit side and Pewter N6 on the shadow side (the grey N5 spot is gone). Held frame body:bg median 4.58, was 2.98. No frame-count, timing, cell or anchor change.
- arena_pulpit: topple is now 11 frames, was 10 (strip renamed _strip11); frame_ms 80, 80, 80, 70, 70, 60, 80, 60, 80, 70, 120 = 850 ms, was 790 ms. The tilted frames (topple 2 to 6) are redrawn cleaner: the hanging weed becomes 3 x 3 clumps clinging under the cornice (a strand cannot hang along a tilted drum), the 1 px lyre becomes a 2 x 2 lit boss in the roundel, still re-lit from the top. Frame 6 is one body breaking at one seam: the drum and cornice at the 63 degree pose, the lectern, desk and hymnal snapped off along the top of the cornice and hinged 13 degrees further about the post's lower corner, a clean wedge between them (round 6 drew two overlapping halves of the arched panel). Frame 7 (new) is the mid-fall: the body at 76 degrees half way down, the lectern turning on past it, the hymnal thrown clear, spray at its tallest. Frames 8 to 10 (round 6 frames 7 to 9): the body on its side sinking, the lectern upturned in the water, and the hymnal lying open on the body (24 x 5, Bone pages with a Candle cluster each, a Char gutter, an Ink line) in every frame to the held wreck, so the wreck still says pulpit. The hymnal's top is 22 px over the floor in the held frame; the stone stays under 16 px.

## Round 8 changes

From critic-r7-A.md and critic-r7-B.md. arena_shelf now ships and, with arena_cask, arena_die and arena_bell, was not touched (their strips and sprite.json are byte-identical to round 7, checked with md5).

- arena_cask_fall: the held pool (burst 4 and 5, and under the slump in burst 3) is 5 rows, was 3: a flat ellipse 44 x 5 on rows 50 to 54, its ends stepped 6, 4, 2 px (every step 2 px), F5 body, W5 lowest row and ends, one 2 px N8 glint, and the Straw W6 lit band now only over the middle 60% of its top. Under it, on the floor row 55, a 1 px Ink underline the pool's full width, so the amber ale stands off the cellar's warm lit floor lip. The two middle staves lie on the pool with their W4 top 1 px above its top row, their Ink line crossing the ale (round 7 sank their floor row into it). Burst 1 to 3: the flying drops are full 4 x 3 or 2 x 2 clusters inside an Ink line, and every Ink pixel that met the line only at a corner now has a neighbour, so the crown and spray step in 2 px runs. No frame-count, timing, cell or anchor change.
- arena_chips: burst is now 7 frames, was 6 (strip renamed _strip07); frame_ms 60, 60, 70, 70, 70, 80, 120 = 530 ms, was 450 ms. The tower topples: the stack runs 9, 9, 7, 5, 4, 3, 3 over burst 0 to 6, the upper chips of the column leaning and sliding right off the three that stay (each slid 2 to 3 px further than the one under it), with two chips in the air in burst 2 (the old frame 2 had six), then four, five, and the last landing in burst 5. Loose chips are redrawn from hand-keyed tone maps: flat 9 x 3, face up 9 x 5 (ends stepped 2 px), on the rim 4 x 6, tumbling 9 x 4 with a 2 px step, each in a 1 px Ink line, so no chip is under 2 px in either direction and the line has no lone corner pixels. The pile is Velvet, Gold, Velvet (the shed six are Bone, Gold, Velvet, Bone, Velvet, Bone: the same nine colours as before, reordered so the pile's top is a Velvet face, not a white cap); the top chip's face is a flat ellipse two rows deep over a darker rim row, and the Ink notch between chips is 2 px deep, so each chip edge reads. Cell and anchor unchanged.
- arena_pulpit: the lectern (post and desk) and the hymnal's gutter are recoloured from warm oak W1 and W2 to cold N2 and N3 with a C1 line (4.4: in Act 2 only the player, loot and Hearth nodes are warm); the strips now carry no W pixel. From topple 7 the lectern is an upturned wedge 24 x 15 (the desk board 3 px thick at its left end and 7 px at its right, an N6 lit top edge, the post standing up out of it), its Ink line 13 px over the floor in frames 8 to 10, so it breaks the phase 2 water surface (12 px) by a row; round 7 drew a 1 to 2 row sliver on the floor. Tilted, the two mouldings sit flush with the drum, so its long edges step in even runs with no 1 px bumps; past 45 degrees each flute keeps a 1 px C2 shadow line on the side away from the key; on the steep cornice the outer weed clump is dropped, so the corner is one step, not two. Frame 5 (contact): the 45 degree edges are closed to 2 px Ink runs and the spray is in 2 px clusters (columns stepped 2 px at the crown and foot, drops full 4 x 3). No frame-count, timing, cell or anchor change.

## Round 9 changes

From critic-r8-A.md and critic-r8-B.md. arena_cask_fall now ships and, with arena_cask, arena_shelf, arena_die and arena_bell, was not touched (their strips and sprite.json are byte-identical to round 8, checked with md5).

- arena_chips: burst is now 8 frames, was 7 (strip renamed _strip08); frame_ms 60, 60, 60, 70, 70, 70, 80, 120 = 590 ms, was 530 ms. The lean is a rigid rotation, not a shear: the chips that tip are drawn as one block turned about the top right corner of the third (staying) chip, each cell pixel mapped back into the upright column and shaded in screen space from the top key (lit row on every up-facing edge, the turn tone on the block's underside, the 2 px groove between chips), so the bands stay parallel to the tilt and the long Ink edges step evenly. Burst 2 (new, 60 ms) is the tip onset: the upper six at 8 degrees, the top two lifting a further 6. Burst 3: four chips at 30 degrees as one block, two shed. Burst 4: the last two at 56 degrees going over. Burst 5: one chip hanging off the edge at 16 degrees. The white impact puff is closed on the floor row too: F3 under it on burst 0 (the rim), Ink on burst 1 (the squash, where the puff is now in an Ink line, not the rim). The pile is now Bone, Gold, Velvet bottom-up (the stack alternates B G V B V G V B V, so no two Velvet chips touch), its Velvet top a tone up (V5 band and face, V6 lip) in every frame from burst 2; four of the six loose chips come to rest face up (9 x 5 ovals), one flat, one on its rim. Bone chips shade top to bottom (an N7 top band with an N8 highlight, an N6 lower band, only the 2 px right flank N5) instead of split lit and grey halves. Every Ink pixel that met the line only at a corner in burst 1 to 7 has a neighbour. Cell and anchor unchanged. The 23 non-Ink, non-F3 edge pixels on fall frame 0 that critic B attributed to the edge inserts are the N6 and N7 speed streaks above the stack (x 21, 27, 36, 42, rows 0 to 8), unlined by rule as on arena_cask_fall.
- arena_pulpit: the contact splash in topple 5 to 7 is a crown of tapering water spikes, modelled on the shipped cask's ale crown: a low dome round the strike and four spikes per frame, each a capsule from a 2.6 to 3 px root to a 0.8 px tip, leaning outward (T5 body, T6 on every up-facing edge and over each tip, T4 on the two surface rows, Ink line). Frame 5 rises 11 to 16 px, frame 6 is the tallest (15 to 23 px, the first two 2 x 2 drops leaving), frame 7 breaks to low stubs and six 2 x 2 drops arcing out; the drops in 8 to 10 are 2 x 2 (T6 over T5, Ink line), falling back. The upturned lectern keeps its 22 px N6 lit edge (its two end pixels stay Ink, closing the line) over a new C4 wet face row the full width. Frames 0 to 2 carry no loose flecks. Tipped, the drum's foot is a straight cut (pre-transform row 83), so in frame 2 the fluted base is part of one rigid drum stepping in even runs with the panel above, not a ragged skirt. The held wreck (frames 8 to 10): the hymnal lies at the left of the sunk body (x 72 to 95) and the lectern beside it (x 95 to 118), so the cornice end (x 128 to 134) stands 5 px proud of the slab, lit N7, clear of both: the pulpit cue. Every Ink pixel that met the line only at a corner (the stair rail, the tilted outlines) now has a neighbour in idle and topple, which takes the tilted frames' single-colour pixels from 20 to 46 down to 0 to 3. No frame-count, timing, cell or anchor change.

Single-colour pixels per frame (critic B's proxy: opaque pixels with no 4-neighbour of the same colour), round 9:

- arena_cask_fall burst (single / opaque): 18/1088, 0/1000, 0/935, 0/937, 1/509, 1/451
- arena_chips burst (single / opaque): 12/983, 0/884, 0/745, 0/707, 0/713, 0/558, 0/631, 0/622
- arena_pulpit topple (single / opaque): 0/4243, 0/4204, 0/4297, 0/4238, 0/4191, 1/4217, 1/3969, 3/3606, 0/2803, 1/2404, 0/1976

Body:bg contrast, critic B's method (critic-r5-B.md, Method): WCAG ratio of the median and 90th percentile luminance of the non-Ink opaque pixels against the act's dominant background (cellar #0E0A12, basin #02090C, ring #0A030C), per frame:

- arena_cask_fall fall: 5.07 / 8.56; 5.07 / 8.56
- arena_cask_fall burst: 5.07 / 10.91; 9.45 / 9.45; 8.56 / 13.15; 9.45 / 9.45; 6.08 / 9.45; 8.56 / 9.45
- arena_cask_fall shadow: 3.19 / 5.49; 3.19 / 6.08; 5.49 / 6.08; 5.49 / 6.08
- arena_shelf idle: 3.21 / 10.91
- arena_shelf creak: 3.21 / 10.91; 3.21 / 10.91; 3.21 / 13.15; 3.21 / 13.15; 3.21 / 13.15; 3.21 / 13.15
- arena_shelf break: 3.21 / 13.15; 3.21 / 13.15; 3.21 / 10.91; 3.21 / 10.91; 3.21 / 8.56; 3.21 / 8.56; 3.21 / 8.56; 3.21 / 10.91; 3.21 / 8.56; 3.21 / 10.91
- arena_pulpit idle: 3.28 / 8.64; 3.28 / 8.64; 3.28 / 8.64; 3.28 / 8.64
- arena_pulpit topple: 3.28 / 8.64; 3.28 / 8.64; 3.28 / 8.64; 3.28 / 8.64; 3.28 / 8.64; 3.28 / 8.64; 3.32 / 8.64; 3.28 / 8.64; 4.56 / 8.64; 4.56 / 8.64; 4.56 / 8.64
- arena_chips fall: 3.31 / 11.33; 3.31 / 11.33
- arena_chips burst: 3.31 / 17.50; 4.58 / 11.33; 4.58 / 11.33; 4.58 / 11.33; 4.58 / 11.33; 5.71 / 11.33; 4.58 / 15.91; 4.58 / 15.91

Per-frame figure bounding boxes, break and topple (x0, y0, x1, y1, exclusive):

- arena_shelf break: (0, 0, 160, 34); (0, 0, 160, 39); (0, 2, 160, 42); (0, 9, 160, 54); (0, 13, 160, 60); (3, 13, 153, 60); (7, 27, 151, 57); (8, 36, 150, 62); (5, 36, 153, 62); (13, 36, 147, 62)
- arena_pulpit topple: (25, 11, 98, 96); (25, 12, 98, 96); (25, 8, 105, 96); (25, 8, 113, 96); (25, 12, 127, 96); (25, 20, 142, 96); (25, 34, 139, 96); (25, 35, 143, 96); (25, 55, 143, 96); (25, 55, 142, 96); (25, 55, 136, 96)
- arena_cask_fall burst: (9, 31, 71, 56); (9, 23, 72, 56); (6, 16, 74, 56); (3, 33, 77, 56); (2, 42, 77, 56); (3, 48, 78, 56)
- arena_chips burst: (11, 15, 53, 56); (17, 19, 47, 56); (20, 12, 44, 56); (20, 10, 53, 56); (11, 6, 60, 56); (6, 24, 58, 56); (1, 36, 62, 56); (1, 39, 63, 56)

## strip_check.py output

```
folder assets/art/sprites/arena_cask  cell 32x56  anchor [16, 0]  ramp M

idle: prop_arena-cask_idle_strip04.png  128x56 (cell x frames matches)  frames 4  fps 6.25  loop True  frame_ms [160, 160, 160, 160]
  off-palette 0  semi-alpha 0  colours 14
  frame 0: height 56  bottom row 55  x 4..27  single-pixel clusters 0
  frame 1: height 56  bottom row 55  x 3..27  single-pixel clusters 1
  frame 2: height 56  bottom row 55  x 4..27  single-pixel clusters 0
  frame 3: height 56  bottom row 55  x 4..28  single-pixel clusters 0
  top row range 0..0  bottom row range 55..55

creak: prop_arena-cask_creak_strip04.png  128x56 (cell x frames matches)  frames 4  fps 6.67  loop False  frame_ms [150, 150, 150, 150]
  off-palette 0  semi-alpha 0  colours 14
  frame 0: height 56  bottom row 55  x 5..29  single-pixel clusters 0
  frame 1: height 56  bottom row 55  x 2..26  single-pixel clusters 1
  frame 2: height 56  bottom row 55  x 5..29  single-pixel clusters 1
  frame 3: height 56  bottom row 55  x 2..26  single-pixel clusters 0
  top row range 0..0  bottom row range 55..55

spent: prop_arena-cask_spent_strip01.png  32x56 (cell x frames matches)  frames 1  fps 5.0  loop False  frame_ms [200]
  off-palette 0  semi-alpha 0  colours 6
  frame 0: height 23  bottom row 22  x 11..20  single-pixel clusters 0
  top row range 0..0  bottom row range 22..22

rearm_wait: prop_arena-cask_rearm_wait_strip04.png  128x56 (cell x frames matches)  frames 4  fps 0.25  loop False  frame_ms [4000, 4000, 4000, 4000]
  off-palette 0  semi-alpha 0  colours 6
  frame 0: height 23  bottom row 22  x 11..20  single-pixel clusters 0
  frame 1: height 29  bottom row 28  x 10..20  single-pixel clusters 0
  frame 2: height 32  bottom row 31  x 9..20  single-pixel clusters 0
  frame 3: height 35  bottom row 34  x 7..22  single-pixel clusters 0
  top row range 0..0  bottom row range 22..34

rearm: prop_arena-cask_rearm_strip06.png  192x56 (cell x frames matches)  frames 6  fps 6.67  loop False  frame_ms [150, 150, 150, 150, 150, 150]
  off-palette 0  semi-alpha 0  colours 14
  frame 0: height 49  bottom row 48  x 4..27  single-pixel clusters 0
  frame 1: height 50  bottom row 49  x 4..27  single-pixel clusters 0
  frame 2: height 52  bottom row 51  x 4..27  single-pixel clusters 0
  frame 3: height 55  bottom row 54  x 4..27  single-pixel clusters 0
  frame 4: height 56  bottom row 55  x 4..27  single-pixel clusters 0
  frame 5: height 56  bottom row 55  x 4..27  single-pixel clusters 0
  top row range 0..0  bottom row range 48..55
```

```
folder assets/art/sprites/arena_cask_fall  cell 80x56  anchor [40, 55]  ramp M

fall: prop_arena-cask-fall_fall_strip02.png  160x56 (cell x frames matches)  frames 2  fps 12.5  loop True  frame_ms [80, 80]
  off-palette 0  semi-alpha 0  colours 13
  frame 0: height 48  bottom row 49  x 25..54  single-pixel clusters 0
  frame 1: height 52  bottom row 51  x 25..54  single-pixel clusters 0
  top row range 0..2  bottom row range 49..51

burst: prop_arena-cask-fall_burst_strip06.png  480x56 (cell x frames matches)  frames 6  fps 12.0  loop False  frame_ms [60, 70, 70, 70, 90, 140]
  off-palette 0  semi-alpha 0  colours 15
  frame 0: height 25  bottom row 55  x 9..70  single-pixel clusters 0
  frame 1: height 33  bottom row 55  x 9..71  single-pixel clusters 0
  frame 2: height 40  bottom row 55  x 6..73  single-pixel clusters 0
  frame 3: height 23  bottom row 55  x 3..76  single-pixel clusters 0
  frame 4: height 14  bottom row 55  x 2..76  single-pixel clusters 0
  frame 5: height 8  bottom row 55  x 3..77  single-pixel clusters 0
  top row range 16..48  bottom row range 55..55

shadow: prop_arena-cask-fall_shadow_strip04.png  320x56 (cell x frames matches)  frames 4  fps 6.67  loop False  frame_ms [150, 150, 150, 150]
  off-palette 0  semi-alpha 0  colours 5
  frame 0: height 7  bottom row 55  x 23..56  single-pixel clusters 0
  frame 1: height 8  bottom row 55  x 20..59  single-pixel clusters 0
  frame 2: height 9  bottom row 55  x 17..62  single-pixel clusters 0
  frame 3: height 10  bottom row 55  x 14..65  single-pixel clusters 0
  top row range 46..49  bottom row range 55..55
```

```
folder assets/art/sprites/arena_shelf  cell 160x64  anchor [0, 14]  ramp M

idle: prop_arena-shelf_idle_strip01.png  160x64 (cell x frames matches)  frames 1  fps 5.0  loop True  frame_ms [200]
  off-palette 0  semi-alpha 0  colours 20
  frame 0: height 34  bottom row 33  x 0..159  single-pixel clusters 0
  top row range 0..0  bottom row range 33..33

creak: prop_arena-shelf_creak_strip06.png  960x64 (cell x frames matches)  frames 6  fps 4.0  loop False  frame_ms [250, 250, 250, 250, 250, 250]
  off-palette 0  semi-alpha 0  colours 20
  frame 0: height 34  bottom row 33  x 0..159  single-pixel clusters 0
  frame 1: height 34  bottom row 33  x 0..159  single-pixel clusters 0
  frame 2: height 37  bottom row 36  x 0..159  single-pixel clusters 0
  frame 3: height 42  bottom row 41  x 0..159  single-pixel clusters 0
  frame 4: height 47  bottom row 46  x 0..159  single-pixel clusters 0
  frame 5: height 52  bottom row 51  x 0..159  single-pixel clusters 0
  top row range 0..0  bottom row range 33..51

break: prop_arena-shelf_break_strip10.png  1600x64 (cell x frames matches)  frames 10  fps 12.2  loop False  frame_ms [80, 80, 80, 70, 70, 60, 60, 80, 100, 140]
  off-palette 0  semi-alpha 0  colours 20
  frame 0: height 34  bottom row 33  x 0..159  single-pixel clusters 0
  frame 1: height 39  bottom row 38  x 0..159  single-pixel clusters 0
  frame 2: height 40  bottom row 41  x 0..159  single-pixel clusters 1
  frame 3: height 45  bottom row 53  x 0..159  single-pixel clusters 1
  frame 4: height 47  bottom row 59  x 0..159  single-pixel clusters 0
  frame 5: height 47  bottom row 59  x 3..152  single-pixel clusters 0
  frame 6: height 30  bottom row 56  x 7..150  single-pixel clusters 0
  frame 7: height 26  bottom row 61  x 8..149  single-pixel clusters 0
  frame 8: height 26  bottom row 61  x 5..152  single-pixel clusters 0
  frame 9: height 26  bottom row 61  x 13..146  single-pixel clusters 0
  top row range 0..36  bottom row range 33..61
```

```
folder assets/art/sprites/arena_bell  cell 84x70  anchor [42, 0]  ramp T

idle: prop_arena-bell_idle_strip08.png  672x70 (cell x frames matches)  frames 8  fps 6.25  loop True  frame_ms [160, 160, 160, 160, 160, 160, 160, 160]
  off-palette 0  semi-alpha 0  colours 16
  frame 0: height 57  bottom row 56  x 23..60  single-pixel clusters 0
  frame 1: height 57  bottom row 56  x 23..59  single-pixel clusters 0
  frame 2: height 57  bottom row 56  x 22..58  single-pixel clusters 0
  frame 3: height 57  bottom row 56  x 23..59  single-pixel clusters 0
  frame 4: height 57  bottom row 56  x 23..60  single-pixel clusters 0
  frame 5: height 57  bottom row 56  x 24..60  single-pixel clusters 0
  frame 6: height 57  bottom row 56  x 25..61  single-pixel clusters 0
  frame 7: height 57  bottom row 56  x 24..60  single-pixel clusters 0
  top row range 0..0  bottom row range 56..56

toll: prop_arena-bell_toll_strip06.png  504x70 (cell x frames matches)  frames 6  fps 16.67  loop False  frame_ms [60, 60, 60, 60, 60, 60]
  off-palette 0  semi-alpha 0  colours 17
  frame 0: height 57  bottom row 56  x 30..66  single-pixel clusters 0
  frame 1: height 56  bottom row 55  x 15..51  single-pixel clusters 0
  frame 2: height 56  bottom row 55  x 10..49  single-pixel clusters 0
  frame 3: height 57  bottom row 56  x 13..62  single-pixel clusters 1
  frame 4: height 64  bottom row 63  x 12..77  single-pixel clusters 0
  frame 5: height 65  bottom row 64  x 8..75  single-pixel clusters 0
  top row range 0..0  bottom row range 55..64

recharge: prop_arena-bell_recharge_strip04.png  336x70 (cell x frames matches)  frames 4  fps 0.25  loop False  frame_ms [4000, 4000, 4000, 4000]
  off-palette 0  semi-alpha 0  colours 17
  frame 0: height 57  bottom row 56  x 23..60  single-pixel clusters 0
  frame 1: height 65  bottom row 64  x 8..75  single-pixel clusters 0
  frame 2: height 61  bottom row 60  x 12..71  single-pixel clusters 1
  frame 3: height 58  bottom row 57  x 16..67  single-pixel clusters 0
  top row range 0..0  bottom row range 56..64
```

```
folder assets/art/sprites/arena_pulpit  cell 144x96  anchor [72, 95]  ramp T

idle: prop_arena-pulpit_idle_strip04.png  576x96 (cell x frames matches)  frames 4  fps 6.25  loop True  frame_ms [160, 160, 160, 160]
  off-palette 0  semi-alpha 0  colours 19
  frame 0: height 85  bottom row 95  x 25..97  single-pixel clusters 0
  frame 1: height 85  bottom row 95  x 25..99  single-pixel clusters 0
  frame 2: height 85  bottom row 95  x 25..97  single-pixel clusters 0
  frame 3: height 85  bottom row 95  x 25..97  single-pixel clusters 0
  top row range 11..11  bottom row range 95..95

topple: prop_arena-pulpit_topple_strip11.png  1584x96 (cell x frames matches)  frames 11  fps 12.94  loop False  frame_ms [80, 80, 80, 70, 70, 60, 80, 60, 80, 70, 120]
  off-palette 0  semi-alpha 0  colours 19
  frame 0: height 85  bottom row 95  x 25..97  single-pixel clusters 0
  frame 1: height 84  bottom row 95  x 25..97  single-pixel clusters 0
  frame 2: height 88  bottom row 95  x 25..104  single-pixel clusters 0
  frame 3: height 88  bottom row 95  x 25..112  single-pixel clusters 0
  frame 4: height 84  bottom row 95  x 25..126  single-pixel clusters 0
  frame 5: height 76  bottom row 95  x 25..141  single-pixel clusters 0
  frame 6: height 62  bottom row 95  x 25..138  single-pixel clusters 0
  frame 7: height 61  bottom row 95  x 25..142  single-pixel clusters 0
  frame 8: height 41  bottom row 95  x 25..142  single-pixel clusters 0
  frame 9: height 41  bottom row 95  x 25..141  single-pixel clusters 1
  frame 10: height 41  bottom row 95  x 25..135  single-pixel clusters 0
  top row range 8..55  bottom row range 95..95
```

```
folder assets/art/sprites/arena_die  cell 56x48  anchor [28, 47]  ramp V

idle: prop_arena-die_idle_strip01.png  56x48 (cell x frames matches)  frames 1  fps 5.0  loop True  frame_ms [200]
  off-palette 0  semi-alpha 0  colours 16
  frame 0: height 33  bottom row 47  x 9..45  single-pixel clusters 2
  top row range 15..15  bottom row range 47..47

hit: prop_arena-die_hit_strip03.png  168x48 (cell x frames matches)  frames 3  fps 16.67  loop False  frame_ms [60, 60, 60]
  off-palette 0  semi-alpha 0  colours 16
  frame 0: height 36  bottom row 47  x 10..48  single-pixel clusters 0
  frame 1: height 41  bottom row 47  x 8..51  single-pixel clusters 2
  frame 2: height 44  bottom row 47  x 9..53  single-pixel clusters 2
  top row range 4..12  bottom row range 47..47

cracked1: prop_arena-die_cracked1_strip01.png  56x48 (cell x frames matches)  frames 1  fps 5.0  loop True  frame_ms [200]
  off-palette 0  semi-alpha 0  colours 16
  frame 0: height 33  bottom row 47  x 9..45  single-pixel clusters 2
  top row range 15..15  bottom row range 47..47

hit2: prop_arena-die_hit2_strip03.png  168x48 (cell x frames matches)  frames 3  fps 16.67  loop False  frame_ms [60, 60, 60]
  off-palette 0  semi-alpha 0  colours 16
  frame 0: height 36  bottom row 47  x 10..48  single-pixel clusters 0
  frame 1: height 41  bottom row 47  x 8..51  single-pixel clusters 2
  frame 2: height 44  bottom row 47  x 9..53  single-pixel clusters 2
  top row range 4..12  bottom row range 47..47

cracked2: prop_arena-die_cracked2_strip01.png  56x48 (cell x frames matches)  frames 1  fps 5.0  loop True  frame_ms [200]
  off-palette 0  semi-alpha 0  colours 16
  frame 0: height 33  bottom row 47  x 9..45  single-pixel clusters 2
  top row range 15..15  bottom row range 47..47

break: prop_arena-die_break_strip06.png  336x48 (cell x frames matches)  frames 6  fps 14.29  loop False  frame_ms [70, 70, 70, 70, 70, 70]
  off-palette 0  semi-alpha 0  colours 16
  frame 0: height 33  bottom row 47  x 9..45  single-pixel clusters 2
  frame 1: height 34  bottom row 47  x 8..47  single-pixel clusters 4
  frame 2: height 44  bottom row 47  x 1..54  single-pixel clusters 3
  frame 3: height 44  bottom row 47  x 0..55  single-pixel clusters 4
  frame 4: height 36  bottom row 47  x 0..55  single-pixel clusters 3
  frame 5: height 13  bottom row 47  x 0..55  single-pixel clusters 1
  top row range 4..35  bottom row range 47..47

form: prop_arena-die_form_strip06.png  336x48 (cell x frames matches)  frames 6  fps 12.5  loop False  frame_ms [80, 80, 80, 80, 80, 80]
  off-palette 0  semi-alpha 0  colours 16
  frame 0: height 15  bottom row 47  x 0..55  single-pixel clusters 1
  frame 1: height 45  bottom row 47  x 0..55  single-pixel clusters 3
  frame 2: height 36  bottom row 47  x 5..51  single-pixel clusters 4
  frame 3: height 33  bottom row 47  x 9..45  single-pixel clusters 2
  frame 4: height 36  bottom row 47  x 9..49  single-pixel clusters 2
  frame 5: height 35  bottom row 47  x 9..48  single-pixel clusters 2
  top row range 3..33  bottom row range 47..47
```

```
folder assets/art/sprites/arena_chips  cell 64x56  anchor [32, 55]  ramp V

fall: prop_arena-chips_fall_strip02.png  128x56 (cell x frames matches)  frames 2  fps 12.5  loop True  frame_ms [80, 80]
  off-palette 0  semi-alpha 0  colours 15
  frame 0: height 56  bottom row 55  x 21..42  single-pixel clusters 1
  frame 1: height 56  bottom row 55  x 22..41  single-pixel clusters 1
  top row range 0..0  bottom row range 55..55

burst: prop_arena-chips_burst_strip08.png  512x56 (cell x frames matches)  frames 8  fps 13.56  loop False  frame_ms [60, 60, 60, 70, 70, 70, 80, 120]
  off-palette 0  semi-alpha 0  colours 16
  frame 0: height 41  bottom row 55  x 11..52  single-pixel clusters 0
  frame 1: height 37  bottom row 55  x 17..46  single-pixel clusters 0
  frame 2: height 44  bottom row 55  x 20..43  single-pixel clusters 0
  frame 3: height 46  bottom row 55  x 20..52  single-pixel clusters 0
  frame 4: height 50  bottom row 55  x 11..59  single-pixel clusters 0
  frame 5: height 32  bottom row 55  x 6..57  single-pixel clusters 0
  frame 6: height 20  bottom row 55  x 1..61  single-pixel clusters 0
  frame 7: height 17  bottom row 55  x 1..62  single-pixel clusters 0
  top row range 6..39  bottom row range 55..55
```

