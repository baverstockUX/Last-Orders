# Boss-arena props: critic B, round 4 (technical-artist and animation lens)

Scored against art bible Appendix A, with sections 4, 6 and 8.2, and the boss-arenas GDD for tell lengths and behaviour. The chip-rain floor ring is out of scope. Earlier critiques are background only; every score below comes from the current files. Calibration: arena_cask (8.3 in round 3, shipped) and arena_die (shipped), plus Act 1 tiles (0.65 orphans per 100 px, 0% Ink by rule) and tavern props (0.0 to 0.9 orphans, 95 to 100% Ink).

## Method

My own PIL pass (script in /tmp, not shipped) over every strip named in each `sprite.json`: colours against the master 32 plus the four accent ramps, alpha, orphans (interior opaque pixel with no same-colour 4-neighbour) per 100 opaque px, Ink share of outer edge pixels, share of opaque pixels at 3:1 or better against the median luminance of the act's `mid.png`, per-frame change (share of the cell that differs from the previous frame) and per-frame bounding box. Frames viewed at 2x to 5x nearest neighbour over the act's mean background colour, with close crops of key frames.

Shared results: off-palette 0, semi-alpha 0, at most one accent ramp in every sprite, every strip matches its cell and frame count. The six stray strips from round 3 are gone: every PNG in the five folders is now named in its `sprite.json`.

| Sprite | Anim | Orphans /100 | Ink edge | 3:1 share | Change per frame (%) |
|:-|:-|-:|-:|-:|:-|
| cask_fall | fall / burst / shadow | 0.0 / 0.09 / 0.0 | 0 / 71 / 78% | 45 / 36 / 36% (per frame 31, 32, 36, 40) | 14 / 23,26,26,17,6 / 5,6,7 |
| shelf | idle / creak / break | 0.0 | 59 / 57 / 50% | 35 / 35 / 36% | creak 9,10,8,9,9; break 18,22,24,27,14,10,5,2 |
| bell | idle / toll / recharge | 0.0 / 0.09 / 0.03 | 94 / 42 / 39% | 45 / 57 / 34% (recharge frame 0: 8%) | 4 x7 / 25,22,27,31,25 / 16,23,17 |
| pulpit | idle / topple | 0.0 / 0.01 | 81 / 77% | 26 / 30% | 1,1,1 / 16,26,27,31,34,32,14,8 |
| chips | fall / burst | 0.0 / 0.0 | 0 / 33% | 57 / 56% | 21,16,12,10,9 |
| cask (shipped) | idle / creak / rearm | 0.03 / 0.06 / 0.0 | 94 / 81 / 93% | 47 / 48 / 47% | 18,18,17 / 42,42,39 / 19 to 31 |
| die (shipped) | idle / hit / break / form | 0.27 / 0.18 / 0.03 / 0.10 | 100 / 95 / 71 / 77% | 49 to 58% | hit 36,13; break 35 to 49 |

Low Ink figures on cask_fall fall, chips fall and the hazard frames are by design (the F3 rim sits outside the Ink line); the shelf plank carries no Ink by the tile rule.

## arena_cask_fall (falling cask, burst, floor tell, Act 1)

| # | Criterion | Score | Note |
|:-|:-|-:|:-|
| 1 | Palette | 8 | Master only. F3 hazard rim on fall and burst frames 0 to 2 per 4.3; the floor tell is Ink line, F3 rim with F4 inner row, N5 fill and N6 centre, F3 ticks, exactly as the note says |
| 2 | Silhouette | 8 | Stretched second fall frame and the crowned contact frame read at 1x |
| 3 | Technical fit | 8 | Cell, anchor on row 55 in every burst and shadow frame, binary alpha, strays removed |
| 4 | Outline | 7 | The hoop is now an Ink ring and reads as iron, but the splayed staves in frames 1 to 4 have no Ink and their 2 px runs step irregularly; at 1x they read as twigs |
| 5 | Cleanliness | 8 | 0.09 orphans (4 px across six frames); a few 1 px splinters in frames 3 and 4 |
| 6 | Light and form | 7 | Frame 2's ale wave (W5 and W6 with an F3 rim) finally reads as liquid, but frames 3 to 5, the 230 ms the player sees longest, are a 1 to 2 px Straw line under the planks: no pool, no foam shape, no W3 edge to speak of |
| 7 | Value | 8 | Floor tell now 31 to 40% at 3:1 per frame (round 3: 4%); frame 0 at 34 x 7 with 6 px ticks is visible at 1x |
| 8 | Style | 8 | Cask in fall matches arena_cask in hand and ramp |
| 9 | Animation | 8 | 60 ms contact, 6-frame ease-out (23 to 6% change), hold on frame 5; shadow 4 x 150 ms = the 0.6 s creak. The hoop sits at the same height in frames 2 and 3 instead of arcing down |
| 10 | World fit | 8 | A cellar ale cask that bursts into ale, Act 1 |

**Overall 7.8. Does not ship** (no criterion below 6).

Fixes:
1. Burst frames 3 to 5: paint a pool, about 40 x 4 px, W3 edge, W5 body, a few W6 foam clusters of 2 px or more, with the staves lying in it, so the spill holds after the hazard ends.
2. Give the flying staves an Ink outline (or at least an Ink underside) and consistent 1, 2, 3 steps so they read as planks at 1x.
3. Arc the hoop: frame 2 high, frame 3 lower and right, frame 4 rolling on the floor.

## arena_shelf (centre high shelf, Act 1 phase change)

| # | Criterion | Score | Note |
|:-|:-|-:|:-|
| 1 | Palette | 8 | Oak W ramp plank with an M lit lip, iron braces in N5 and N6, stock in L and F ramps; one accent ramp |
| 2 | Silhouette | 8 | Plank, knee braces and stock read at 1x; the bow and the V hinge are clear states |
| 3 | Technical fit | 7 | Anchor, row 14 lip and 160 x 6 collision are right; but break frames 4 and 7 run to row 63, so falling stock is cut off at the cell's bottom edge and vanishes mid-air in game |
| 4 | Outline | 8 | Plank follows the tile rule (darkest ramp edge, lit lip, no Ink); braces and stock carry Ink |
| 5 | Cleanliness | 8 | 0 orphans in every frame (round 3: 0.32); dust is 1 px particles, permitted by section 6 |
| 6 | Light and form | 8 | Lip, body and underside give the plank three tones; stock is top-lit; braces have a highlight edge |
| 7 | Value | 8 | 35% at 3:1, the lip and stock lead the eye against the Act 1 mid layer |
| 8 | Style | 8 | Plank matches the Act 1 one-way planks; stock matches the tavern props |
| 9 | Animation | 8 | Creak 6 x 250 ms = the 1.5 s PHASE_SHIFT, bow on a stepped curve with dust from the joint; break hinges down over 9 frames with ease-out (27 to 2%) and the stock tumbles and rotates |
| 10 | World fit | 8 | A cellar shelf of casks, mugs and bottles; fits the Warden's room |

**Overall 7.9. Does not ship** (no criterion below 6).

Fixes:
1. Keep falling stock inside the cell: either end its fall by frame 6 above row 60, or hand the falling items to the game as separate debris so nothing pops out at the cell edge.
2. Nothing else blocks; once fix 1 lands this is an 8.0.

## arena_bell (drowned bell, Act 2 tool)

| # | Criterion | Score | Note |
|:-|:-|-:|:-|
| 1 | Palette | 9 | T ramp only; a player tool, so no red: Candle strike flash and T5/T6 rings, exactly the player-owned row of 4.3 |
| 2 | Silhouette | 9 | Bell on its hook reads at 1x; spent (dull), charging (bands, ring) and tolling are all distinct in silhouette and value |
| 3 | Technical fit | 8 | Cell 84 x 70 keeps the rings 2 px clear of every edge; hook anchor; binary alpha |
| 4 | Outline | 8 | 94% Ink on idle; rings without Ink are correct for VFX |
| 5 | Cleanliness | 8 | 7 single pixels in the flash frame (toll frame 2), else clean |
| 6 | Light and form | 8 | Top-lit verdigris with banding at the waist and lip, moss on the crown, a dark mouth |
| 7 | Value | 8 | 45 to 57% at 3:1; recharge frame 0 drops to 8%, which is the intent (spent) and the Ink line still holds it |
| 8 | Style | 8 | Sits with the Act 2 set and the round props |
| 9 | Animation | 8 | Toll 6 x 60 ms = 0.36 s matching the 0.35 s ring, swing then flash then double ring; idle a calm 4% per frame; recharge steps by game time with the ring drawing in |
| 10 | World fit | 8 | Drowned choir bell with weed and a plaque, belongs to the basin |

**Overall 8.2. Ships.**

Polish (not blocking): clear the stray pixels in the flash frame; give recharge frame 0 one T3 highlight on the crown so the spent bell does not sink entirely into the Act 2 dark.

## arena_pulpit (Choirmaster's pulpit, Act 2, cosmetic)

| # | Criterion | Score | Note |
|:-|:-|-:|:-|
| 1 | Palette | 8 | Stone in N ramp, pedestal in T, moss in L, Candle hymn book; one accent ramp |
| 2 | Silhouette | 8 | Pulpit with book and pedestal reads at 1x; the topple direction is clear |
| 3 | Technical fit | 8 | Cell, anchor on row 95, final wreck 16 px tall as specified, binary alpha |
| 4 | Outline | 7 | The rotated frames (topple 2 to 5) show rotation artefacts: the cornice edges step in uneven runs (1, 3, 1, 2), and the moss breaks into scattered single pixels |
| 5 | Cleanliness | 8 | 0.01 orphans; contact frame has 3 |
| 6 | Light and form | 8 | Stone, blue pedestal and moss are clearly different materials, lit from the top |
| 7 | Value | 7 | 26% at 3:1, lowest in the set; the Umbra and Dusk body sits close to the Act 2 dark and reads mainly through the lit cornice band |
| 8 | Style | 8 | Matches the Act 2 set in hand |
| 9 | Animation | 7 | Idle drips are fine (1% change). The contact frame (5) is a flat 2 px teal sheet: the GDD sells the descent with "a splash and shake" and there is no vertical spray, no follow-up splash, and frames 6 to 8 jump straight to a sunk wreck |
| 10 | World fit | 8 | Drowned choir pulpit with a hymn book; the Choirmaster belongs behind it |

**Overall 7.7. Does not ship** (no criterion below 6).

Fixes:
1. Contact and after: add a vertical spray in frames 5 and 6 (T5/T6 columns 8 to 14 px tall, breaking into 2 x 2 droplets in frame 7) so the splash reads.
2. Hand-clean the rotated frames: redraw the cornice edges in consistent 1, 2, 3 steps and regroup the moss into clusters of 2 px or more.
3. Lift the stone one step (more N5 on the front face, N6 on the top band) so the body reaches about 35% at 3:1 on the Act 2 background.

## arena_chips (chip-rain stack, Act 3)

| # | Criterion | Score | Note |
|:-|:-|-:|:-|
| 1 | Palette | 8 | V ramp chips with Bone and Pewter edge spots and a gold band; F3 rim on fall and contact per 4.3 |
| 2 | Silhouette | 8 | A falling stack of casino chips, obvious at 1x |
| 3 | Technical fit | 8 | Cell, anchor on row 55, binary alpha |
| 4 | Outline | 7 | Burst Ink edge 33%: the scattered chips in frames 2 to 5 have no Ink and blur into the V background at 1x; frame 1's sheared stack steps unevenly down its left edge |
| 5 | Cleanliness | 8 | 0 orphans; chip edge spots are deliberate 2 px dashes |
| 6 | Light and form | 8 | Chips top-lit with a lit rim on the top chip; Candle contact puff |
| 7 | Value | 8 | 56 to 57% at 3:1, pops on Act 3 |
| 8 | Style | 8 | Shares ramp and hand with arena_die |
| 9 | Animation | 7 | One in-flight frame with no stretch (the cask has two and stretches 4 px); the squash in frame 1 is a sideways shear, not a shorter, wider stack; stack height jumps between frames 1 and 2 |
| 10 | World fit | 8 | Gaming-hall chips falling from the gallery, Act 3 |

**Overall 7.8. Does not ship** (no criterion below 6).

Fixes:
1. Frame 1: make it a true squash, the stack 2 to 3 px shorter and 2 px wider each side, upright, before the scatter.
2. Give the flying and lying chips an Ink underside or outline so they hold against the V background.
3. Add a second fall frame stretched about 4 px along the drop, as the cask does, so the fall reads as fast.

## Summary

| Prop | Overall | Lowest | Verdict |
|:-|-:|-:|:-|
| arena_cask_fall | 7.8 | 7 | Does not ship |
| arena_shelf | 7.9 | 7 | Does not ship (one fix from 8.0) |
| arena_bell | 8.2 | 8 | Ships |
| arena_pulpit | 7.7 | 7 | Does not ship |
| arena_chips | 7.8 | 7 | Does not ship |
