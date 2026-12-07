# Critic r3: Rat King, flame wall, sanity pass (2026-12-07)

Benchmark: Cellar Warden idle (about 7). Evidence used: contact_1x, sheets for throne_idle, throne_phase, idle and attack at 4x, props_4x, and 10 in-game captures (p1 idle, summon tell, phase 1-2 a and b, p2 tail lash, p2 plague cough, p2 crown toss, p1 rat tide, hurt, death a and b). notes.md and check.md were not read.

## Rat King, throne/litter (seated P1): 7/10
A strong, readable boss silhouette. The crown, cape and Mould rim hold up against the brick at 2x, and the four bearer rats (grey/brown, shuffling on even frames) sell the litter idea. The weak part is the throne itself: the plank back reads more like a palisade or packing crate than a seat of a king.
Fixes:
1. Put 2 to 3 gilt finials or a crude crown cut-out (H5/H6 pixels) on the tallest back posts so the throne says "royal" with the king gone.
2. The lap bar crosses his thighs at the same value as the cape shadow. Add a 1 px lit top lip so the bar reads in front of him.
3. Give each bearer one leg-swap frame offset from its neighbours, so they don't all bob in sync.

## Rat King, dismounted P2 (rising, attacks, hurt, death): 6.5/10
Rising/phase frames 4 to 7 (lunge off the litter, cape flung flat) are the best poses in the set, and the death slump reads clearly. In-game, P2 stands in front of the abandoned litter and still has the same hunched seated mass, so the phase change reads as "slid forward" rather than "stood up".
Fixes:
1. The feet are flat brown slabs with white tips that read as wooden clogs or skis. Redraw them as 3 to 4 px splayed toes with claws in the skin/tail ramp.
2. Raise the P2 idle hip line 6 to 10 px and show one thigh/knee under the cape, so the dismount reads as a change of stance.
3. The hurt flash in-game is a flat lilac fill of an upright tail-curl pose that doesn't match the hunched idle. Flash the current frame's silhouette, or keep the Ink outline and interior break during the flash.

## Flame wall (hazard_flame-wall_strip06): 6/10
On palette (4 master colours, alpha is clean), and it reads as danger at once. But it looks like flat vector wallpaper beside the game's shaded art. The tongues are the same height at a regular pitch, the inner bands repeat the outer contour (banding, 8.2), and the bottom quarter is a solid pale-yellow slab.
Fixes:
1. The in-game banked_fire capture shows the wall's base painted over the floor tiles, about 15 px below the walk line. Anchor the base to the floor surface and fade it into a dark-red ember bed, not pale yellow.
2. The wall stops at both ends in a hard vertical cut. Add tapered end-cap tongues (one short cell variant).
3. Vary tongue height by ±6 to 10 px across the 64 px cell, and break the parallel inner bands with offset cores and 1 to 2 dark gaps.

## Sanity (lightly touched sets)
- Lantern-Keeper: 7/10. Still holds; lantern glow, hammer and strap read well. The only regression seen is the flame wall at his feet (above).
- Croupier: 7/10. Still holds; strong Velvet silhouette. In the wheel_sweep strike capture he is half cut off at the screen's left edge. Check that this is intended.

## Top five fixes (ranked)
1. Flame wall: sit the base on the floor surface, add a dark ember bed, add end caps.
2. Rat King P2 feet: replace the plank/clog feet with clawed toes.
3. Flame wall: vary tongue heights and break the banded inner contours.
4. Rat King P2 stance: raise the hips and show a leg, so dismounted differs from seated.
5. Throne: gilt finials and a lit lap-bar lip, so the empty litter reads as royal after death.
