# Boss-arena props: critic A, round 3

Lens: art director. Rubric: art bible Appendix A, read with sections 3, 4, 6 and 8.2. Context: `design/gdd/boss-arenas.md` (the die is a deliberate 32 px hip-high block).

## Method

- Read `contact_sheet_2x.png`, `metrics.md` (including strip_check output) and every `sprite.json` note.
- Cut my own key frames at 4x to 6x with PIL over the act background colour (cask idle, creak, rearm_wait; cask_fall fall f1, burst f0 and f2, shadow f3; shelf idle, creak f5, break f4; bell idle, toll f2 and f4, recharge f0; pulpit idle, topple f5 and f8; die idle, cracked2, break f5, form f3; chips fall, burst f0, f1, f5).
- Context: `mock_die_crop1_3x`, `mock_shelf_crop1_3x`, `mock_cask_crop1_3x`, `mock_bell_1x`, `mock_pulpit_1x` with the 48 px hero, calibrating against the Act 1 and Act 2 tiles visible in them. I did not open the tavern prop files one by one; tavern calibration comes from the metrics table (critic B's 0.0 to 0.9 orphans per 100 px).
- GIFs not played frame by frame; I scored animation from the strips, the timings and the change figures.
- Automated palette check: 0 off-palette and binary alpha on every strip. Ignored as instructed: the chip-rain floor ring and earlier critiques.
- Folder hygiene: strip_check lists only the strips in sprite.json, but stale strips are still in the sprite folders: `arena_cask_fall` (fall_strip01, burst_strip07), `arena_shelf` (break_strip08), `arena_bell` (idle_strip06, toll_strip08) and `arena_pulpit` (topple_strip10). They break the naming rule that one anim has one file, and the importer will pick them up. I mark criterion 3 down for each of these sets.

Ship rule: mean of 8.0 or better and no criterion below 6.

## arena_cask (Act 1, hanging cask)

| # | Criterion | Score | Note |
|:-|:-|-:|:-|
| 1 | Palette | 8 | Oak ramp in order, Pewter hoops, Honey rope, M ramp only |
| 2 | Silhouette | 8 | Barrel in a rope cradle on a hook reads at 1x against the brick |
| 3 | Technical fit | 8 | Anchor on the hook, 56 px, clean folder, rows steady |
| 4 | Outline | 8 | 94% Ink edge, rope steps consistent |
| 5 | Cleanliness | 8 | 0.0 orphans per 100 px |
| 6 | Light and material | 8 | Top key, staves dark at the base, hoops lit on top; wood and iron distinct |
| 7 | Value in context | 8 | Clear of the Act 1 brick in the mock |
| 8 | Style | 8 | Sits with the Act 1 cask stacks and the tavern kegs |
| 9 | Animation | 8 | Creak shake with dust motes in 0.6 s; rearm_wait coil grows a turn a quarter, reads as a timer |
| 10 | World fit | 8 | Cellar cask on a frayed rope; the spent stub tells the story |

**Overall 8.0. Ships.** Optional: one Straw pixel of wet sheen on the top stave would lift the material.

## arena_cask_fall (falling cask, burst, floor tell)

| # | Criterion | Score | Note |
|:-|:-|-:|:-|
| 1 | Palette | 9 | F3 rim on the fall and contact frames exactly per 4.3; ale turns to spill at frame 3 |
| 2 | Silhouette | 8 | Stretched second fall frame and the jagged crown read as a hazard |
| 3 | Technical fit | 7 | 80 x 56 and anchor correct; stale fall_strip01 and burst_strip07 in the folder |
| 4 | Outline | 8 | Ink sits inside the F3 rim; the 0% Ink edge is by design |
| 5 | Cleanliness | 8 | 0.0 orphans |
| 6 | Light and material | 7 | The burst flash is a flat cream starburst; the staves in frame 2 are near-identical sticks |
| 7 | Value in context | 8 | Contact frame dominates the floor |
| 8 | Style | 8 | Same cask as arena_cask |
| 9 | Animation | 8 | 60 ms contact frame, 6-frame burst, the shadow tell grows over the creak |
| 10 | World fit | 7 | Burst frame 2 is a symmetrical firework fan of staves around a hoop halo; generic explosion, not a cask splitting on stone |

**Overall 7.8. Does not ship.**

Fixes:
1. Burst frames 1 and 2: break the radial symmetry. Staves splay low and sideways along the floor, two or three lift and tumble at different angles, the hoop bounces off one side, and a front-facing ale slosh replaces part of the cream star.
2. Give the staves in the burst a lit edge (W4 or W5 along the top) and a W1 underside so they read as curved oak, not sticks.
3. Delete `prop_arena-cask-fall_fall_strip01.png` and `prop_arena-cask-fall_burst_strip07.png`.

## arena_shelf (Act 1, breaking shelf platform)

| # | Criterion | Score | Note |
|:-|:-|-:|:-|
| 1 | Palette | 8 | Oak plank, M-ramp lip, master bottles and mugs |
| 2 | Silhouette | 6 | The plank reads, but the object hanging under its centre is an unreadable dark blob with orange strands (claw, tassel or lantern?), and the end brackets read as loose glyphs |
| 3 | Technical fit | 7 | Anchor, walking row 14 and the 2 px lip are correct; stale break_strip08 in the folder |
| 4 | Outline | 6 | The creak sag is drawn as a staircase of uneven runs (a jagged V), not a stepped curve; the end brackets are odd D-and-triangle shapes |
| 5 | Cleanliness | 7 | 0.3 orphans per 100 px (42 in the creak strip), the worst in the set; within the tavern range but not clean |
| 6 | Light and material | 8 | Lit lip, oak grain, glass and pewter distinct |
| 7 | Value in context | 7 | The lip reads; the red and green bottles are the brightest saturated pixels in the room and pull the eye off the hero |
| 8 | Style | 7 | The brackets float under the plank with no wall fixing, so the shelf looks suspended in air in the mock, unlike the Act 1 planks |
| 9 | Animation | 7 | Creak timing matches the 1.5 s shift; in break frame 4 the two halves stand upright like posts instead of hinging down from the brackets |
| 10 | World fit | 8 | Cellar dressing (kegs, mugs, bottles) belongs |

**Overall 7.1. Does not ship.**

Fixes:
1. Replace the hanging centre object with something that reads at 1x (a lantern, or a clear frayed rope and peg), or remove it.
2. Redraw the brackets as solid iron knee braces that meet the plank and run back to a wall plate or bolt, so the shelf is visibly held up.
3. Redraw the creak sag as a stepped curve in consistent runs (1, 2, 3 from each end), with one crack opening at the centre, not a staircase.
4. Break: the halves hinge down from the outer brackets and the goods slide off the slope; no half rises above the plank line.
5. Knock the bottle colours down a step (F1 and L1 bodies, one F2 or L2 highlight each) so the dressing sits under the hero.
6. Run the despeckle pass on creak and break again, then delete `prop_arena-shelf_break_strip08.png`.

## arena_bell (Act 2, tolling bell)

| # | Criterion | Score | Note |
|:-|:-|-:|:-|
| 1 | Palette | 8 | T ramp in order, a moss sprig, the ring has no red (correct for a player tool) |
| 2 | Silhouette | 8 | Bell, clapper and hook read at 1x; the strike flash is an unmistakable silhouette |
| 3 | Technical fit | 7 | Anchor and 60 px correct; stale idle_strip06 and toll_strip08 in the folder |
| 4 | Outline | 8 | Clean Ink outline, steady shoulder curve |
| 5 | Cleanliness | 8 | 0.0 to 0.2 orphans |
| 6 | Light and material | 6 | Bronze reads as flat teal plastic: two mid tones and a lit shoulder band, no vertical specular down the waist, no dark core band, lip hardly turned |
| 7 | Value in context | 7 | In the mock the bells sit close to the Cistern wall value; only the ring separates the live bell |
| 8 | Style | 8 | Fits the Cistern pieces |
| 9 | Animation | 8 | 6 x 60 ms toll with the flash on frame 2 and expanding rings; the stepped recharge relights from the lip up |
| 10 | World fit | 7 | The plaque is a blank grey rectangle with two dashes; generic bell |

**Overall 7.5. Does not ship.**

Fixes:
1. Shade the bell as cast metal: a 1 to 2 px T6 or C6 specular stripe down the waist just left of centre, a T2 core band right of it, and a lit lip ring with a T1 underside.
2. Push the bell off the wall: a 1 px T5 rim on the shoulders and outer edges per 4.6, so the idle bell clears 3:1 without the ring.
3. Give the plaque a mark (a choir sigil or a line of notation) so it tells the Cistern's story.
4. Delete `prop_arena-bell_idle_strip06.png` and `prop_arena-bell_toll_strip08.png`.

## arena_pulpit (Act 2, toppling choir pulpit)

| # | Criterion | Score | Note |
|:-|:-|-:|:-|
| 1 | Palette | 8 | Neutral stone, steel and T water, moss accents |
| 2 | Silhouette | 8 | Book, cornice, bowl and stem read; the boss stands clear behind it in the mock |
| 3 | Technical fit | 7 | 144 x 96 and floor anchor correct; stale topple_strip10 in the folder |
| 4 | Outline | 7 | Rotated frames 3 to 5: the tilted cornice edge has irregular step runs |
| 5 | Cleanliness | 7 | In frame 5 the book shreds into noisy pixels and the moss scatters into singles; rotation artefacts |
| 6 | Light and material | 8 | Stone, steel stem and paper are distinct; top key holds |
| 7 | Value in context | 8 | Deliberately under the boss, and it works |
| 8 | Style | 8 | Arches and moss match the Cistern |
| 9 | Animation | 8 | 9 frames, clear lean, contact frame with a spray sheet, sunk wreck holds |
| 10 | World fit | 8 | Drowned choir pulpit with a lyre emblem and an open hymnal |

**Overall 7.7. Does not ship.**

Fixes:
1. Hand-clean topple frames 3 to 5: redraw the cornice edge in consistent runs at the tilt angle; do not use raw rotation.
2. Redraw the book in frames 4 and 5 as two or three clean clusters (pages, spine) and merge the scattered moss into 2 px clusters.
3. Delete `prop_arena-pulpit_topple_strip10.png`.

## arena_die (Act 3, loaded die)

| # | Criterion | Score | Note |
|:-|:-|-:|:-|
| 1 | Palette | 8 | Bone body, V-ramp side, F5 seal, Ink pips |
| 2 | Silhouette | 8 | Wide casino block in a brass cradle; the pips make it a die at 1x in the mock |
| 3 | Technical fit | 8 | 32 px hip-high per the GDD, anchor on the floor, clean folder |
| 4 | Outline | 8 | 100% Ink edge, crisp bevels |
| 5 | Cleanliness | 8 | 0.2 to 0.3 orphans, no noise in the cracks |
| 6 | Light and material | 7 | The front face is one flat Bone field; a little more form (a W-free shadow step at the base, a lit bevel) would help |
| 7 | Value in context | 8 | Pops clearly against the velvet without beating the hero |
| 8 | Style | 8 | Matches the Vault's symmetry and polish |
| 9 | Animation | 8 | Hit flash, readable crack stages, rubble on the cradle, form with gold seams |
| 10 | World fit | 9 | The lead plug in a gold seal and the gold-seam re-form tell the story of a loaded house die |

**Overall 8.0. Ships.** Optional: a one-step N6 shadow row along the base of the front face for form.

## arena_chips (Act 3, chip rain)

| # | Criterion | Score | Note |
|:-|:-|-:|:-|
| 1 | Palette | 8 | F3 rim on fall and contact, V-ramp chips |
| 2 | Silhouette | 8 | Tall stack with speed lines, then a squash and a scatter |
| 3 | Technical fit | 8 | Anchor and canvas correct, clean folder |
| 4 | Outline | 8 | Ink inside the hazard rim |
| 5 | Cleanliness | 8 | 0.0 orphans |
| 6 | Light and material | 7 | The stack has no cylinder shading (edges as light as the centre); it reads as a striped tube |
| 7 | Value in context | 8 | Strong hazard read |
| 8 | Style | 8 | Matches the die and the Vault |
| 9 | Animation | 8 | Contact frame, squash on frame 1, the scatter settles |
| 10 | World fit | 7 | Generic chip stack: every chip the same two colours |

**Overall 7.8. Does not ship.**

Fixes:
1. Shade the stack as a cylinder: a V2 step on the left and right edges of each chip, the lit face just left of centre.
2. Vary the stack: two or three denominations (a Bone chip, an F5 gold chip near the top) so it reads as a gambled pile.
3. Make the scatter chips land as flat ellipses with one lit edge rather than single-colour bars.

## Summary

| Prop | Overall | Lowest | Verdict |
|:-|-:|-:|:-|
| arena_cask | 8.0 | 8 | Ships |
| arena_cask_fall | 7.8 | 7 | Returns |
| arena_shelf | 7.1 | 6 | Returns |
| arena_bell | 7.5 | 6 | Returns |
| arena_pulpit | 7.7 | 7 | Returns |
| arena_die | 8.0 | 7 | Ships |
| arena_chips | 7.8 | 7 | Returns |

Cheap fix across the set: delete the six stale strips. That alone lifts criterion 3 on cask_fall, bell and pulpit, but none of them reaches 8.0 without its drawing fixes.
