# Boss-arena props: critic B, round 3 (technical-artist and animation lens)

Scored against art bible Appendix A, with sections 4, 6 and 8.2 and the 5.5 enemy baseline for tell lengths. The loaded die's 32 px height is deliberate (boss-arenas GDD) and is not penalised. The chip-rain floor ring is out of scope. Earlier critiques were background only; every score below comes from the current files.

## Method

My own PIL pass over every strip named in each `sprite.json` (script kept in /tmp, not shipped): colours against the master 32 plus the act ramp, alpha, orphans (interior opaque pixel with no same-colour 4-neighbour) per 100 opaque px, Ink share of outer edge pixels, share of opaque pixels at 3:1 or better against the median luminance of the act's `mid.png`, and per-frame change. Frames were viewed at 2x to 4x over the act's mean background colour. My numbers agree with `metrics.md` to within rounding (one difference: bell `toll` Ink edge measures 45% here, 62% there; the ring pixels count as edge in my pass).

Calibration: Act 1 tiles 0.65 orphans per 100 px, 0% Ink (by rule), 6% at 3:1. Tavern props 0.0 to 0.9 orphans, 95 to 100% Ink, 25 to 28% at 3:1.

Shared results: off-palette 0, semi-alpha 0, one accent ramp at most in every sprite. **Stray strips:** six PNGs sit in the sprite folders but are not named in any `sprite.json`: `arena_cask_fall` burst_strip07 and fall_strip01, `arena_shelf` break_strip08, `arena_bell` idle_strip06 and toll_strip08, `arena_pulpit` topple_strip10. They are old versions and break 8.4/8.5 hygiene (and an import will pick them up).

| Sprite | Anim | Orphans /100 | Ink edge | 3:1 share | Change per frame (%) |
|:-|:-|-:|-:|-:|:-|
| cask | idle / creak / rearm | 0.03 / 0.06 / 0.0 | 94 / 81 / 93% | 47 / 48 / 47% | 18,18,17 / 42,42,39 / 19 to 31 |
| cask_fall | fall / burst / shadow | 0.0 | 0 / 60 / 72% | 45 / 42 / 4% | 14 / 25,33,41,21,7 / 2,3,4 |
| shelf | idle / creak / break | 0.32 / 0.32 / 0.22 | 56 to 58% | 36 to 37% (plank 55%) | creak 9 to 16, break 22 to 34 |
| bell | idle / toll / recharge | 0.0 / 0.18 / 0.02 | 94 / 45 / 95% | 37 / 51 / 21% | 4 to 5 / 30 to 39 / 9,6,4 |
| pulpit | idle / topple | 0.0 / 0.01 | 83 / 77% | 23 / 27% | 1,1,1 / 8 to 33 |
| die | idle, cracked / hit / break / form | 0.27 / 0.18 / 0.03 / 0.10 | 100 / 95 / 71 / 77% | 49 to 58% | hit 36,13; break 35 to 49; form 44,46,40,14,6 |
| chips | fall / burst | 0.0 | 0 / 31% | 53 / 59% | 21,17,15,14,9 |

## arena_cask (hanging cask, Act 1)

| # | Criterion | Score | Note |
|:-|:-|-:|:-|
| 1 | Palette | 8 | Master only: oak W ramp, iron hoops in Ash/Pewter, rope Honey. Correct ramps; no M used for cool shadow, which Act 1 allows but does not need |
| 2 | Silhouette | 9 | Rope-slung cask on an iron hook is obvious at 1x; spent (rope stub) and rearm_wait (coil growing) are unmistakable states |
| 3 | Technical fit | 9 | Cell, hook anchor, binary alpha, all frames reach row 55, no strays |
| 4 | Outline | 8 | 94% Ink, selective interior lines on staves; rope crossing the hoops is clean |
| 5 | Cleanliness | 9 | 0.03 orphans, best in the set |
| 6 | Light and form | 8 | Top-lit lid, shadow under the belly, rope and wood clearly different |
| 7 | Value | 8 | Warm cask pops on the cool Act 1 mid layer; 47% at 3:1 |
| 8 | Style | 8 | Sits with the tavern barrels and Act 1 cask stacks |
| 9 | Animation | 8 | Creak 4 x 150 ms = 600 ms tell (meets the 300 ms floor) with dust and Straw rope sparks; rearm lowers in with settle. Idle sway at 17 to 18% change is a touch busy for a resting prop |
| 10 | World fit | 8 | Cellar cask on a frayed rope, clearly Act 1 |

**Overall 8.3. Ships.**

## arena_cask_fall (falling cask, burst, floor tell, Act 1)

| # | Criterion | Score | Note |
|:-|:-|-:|:-|
| 1 | Palette | 8 | F3 hazard rim on fall and burst frames 0 to 2 exactly per 4.3 |
| 2 | Silhouette | 8 | Stretched fall frame and the crowned burst read instantly |
| 3 | Technical fit | 7 | Two stray strips (burst_strip07, fall_strip01) left in the folder |
| 4 | Outline | 7 | The loose iron hoop floating above burst frames 1 to 3 is a flat grey ellipse that reads as a halo, not a hoop; debris lacks Ink (acceptable for debris) |
| 5 | Cleanliness | 8 | 0 orphans; final frames' plank fragments are 1 px tall in places |
| 6 | Light and form | 7 | Burst core is a Straw/Candle flash with a white centre: reads as an explosion, not spilt ale (no foam, no liquid shape) |
| 7 | Value | 6 | Floor tell: 4% of its pixels reach 3:1 on Act 1. The Ink fill vanishes into the dark floor and the read rests on a 1 px F3 rim plus ticks; frame 0 (14 x 3) is nearly invisible at 1x |
| 8 | Style | 8 | Cask matches arena_cask |
| 9 | Animation | 8 | Contact frame at 60 ms, 6-frame burst with ease-out timing, hold on the last frame |
| 10 | World fit | 7 | The ale spill never reads as ale |

**Overall 7.4. Does not ship.**

Fixes:
1. Floor tell: give the ellipse a lighter fill step (Ash N5 or M3 inner band) or a 2 px F3 rim, and start it at about 20 x 4 so frame 0 reads at 1x.
2. Burst frames 3 to 5: paint the spill as liquid, Honey W5 and Straw W6 foam with a W3 pool edge, not plank sticks alone.
3. Redraw the floating hoop as a tilted iron band with an Ink outline and a highlight, or drop it after frame 1.
4. Delete `prop_arena-cask-fall_burst_strip07.png` and `prop_arena-cask-fall_fall_strip01.png`.

## arena_shelf (wine shelf platform, Act 1)

| # | Criterion | Score | Note |
|:-|:-|-:|:-|
| 1 | Palette | 8 | M ramp plus oak; red and green bottles use Wine and Moss dark properly |
| 2 | Silhouette | 8 | Long plank with brackets; the V sag in creak is clear even at 1x |
| 3 | Technical fit | 7 | Platform anchor and 2 px lip with no Ink match the tile rule; stray break_strip08 in the folder |
| 4 | Outline | 7 | Plank correct by rule; the dressing (bottles 3 px wide, tankards) has outlines that eat most of each object |
| 5 | Cleanliness | 8 | 0.22 to 0.32 orphans, below the Act 1 tiles (0.65); concentrated in the tiny dressing |
| 6 | Light and form | 7 | Plank lip lit well; bottles are two flat tones with no top highlight; the honey object hanging under the plank reads as a flame or tassel, not a lantern |
| 7 | Value | 8 | Walking lip 55% at 3:1; the surface always reads |
| 8 | Style | 8 | Matches Act 1 plank tiles |
| 9 | Animation | 8 | Creak 6 x 250 ms = 1.5 s, progressive sag with dust; break 9 frames with tumbling dressing and a settled wreck |
| 10 | World fit | 8 | Cellar wine shelf, on brief |

**Overall 7.7. Does not ship.**

Fixes:
1. Give each bottle a 1 px top highlight (Candle or C6 glint) and a 2 px minimum body so they read as glass at 1x.
2. Redraw the under-plank hanging item as a lantern with an Ink cage and a Spark core, or remove it.
3. Delete `prop_arena-shelf_break_strip08.png`.

## arena_bell (drowned bell, Act 2)

| # | Criterion | Score | Note |
|:-|:-|-:|:-|
| 1 | Palette | 8 | T ramp body, Pewter plaque, Moss streak; correct |
| 2 | Silhouette | 9 | Bell on a hook, strong at 1x and 50% |
| 3 | Technical fit | 6 | Toll frames 4 and 5 run to row 59: the outer ring is cut flat by the cell bottom (a visible hard edge in game). Two stray strips (idle_strip06, toll_strip08) |
| 4 | Outline | 7 | Body Ink 94%; rings are unoutlined (fine for VFX) but the clipped arcs leave broken ends |
| 5 | Cleanliness | 8 | 14 orphans in toll (0.18), mostly along the ring arcs |
| 6 | Light and form | 7 | Body is three horizontal teal bands with little metal sheen; it reads as painted, not cast metal |
| 7 | Value | 7 | Idle 37%; the spent and recharge frames sit at 21% and their relight (9, 6, 4% change) is too subtle to read the charge at 1x |
| 8 | Style | 8 | Fits the Act 2 set |
| 9 | Animation | 7 | Idle swing good; toll swing, full Candle strike flash on frame 2 and rings are strong, but the clipped rings and a recharge you cannot read let it down |
| 10 | World fit | 8 | Moss-streaked drowned bell, on brief |

**Overall 7.5. Does not ship.**

Fixes:
1. Enlarge the cell (or shrink the rings) so no ring touches row 59; at least 2 px of clear margin.
2. Make recharge legible: relight in clear steps (lip band, mid band, shoulder) with a T5/T6 line moving up, so frames 0 to 3 differ visibly at 1x.
3. Add a 1 px T6 or C6 specular streak down the shoulder and a darker T2 band under the lip for cast metal.
4. Delete the two stray strips.

## arena_pulpit (choir pulpit, Act 2, cosmetic)

| # | Criterion | Score | Note |
|:-|:-|-:|:-|
| 1 | Palette | 8 | Stone neutrals, T ramp column and splash, Moss strands, Candle book |
| 2 | Silhouette | 8 | Pulpit with open book reads; topple arc clear in every frame |
| 3 | Technical fit | 7 | Anchor and floor contact correct (row 95 every frame); stray topple_strip10 |
| 4 | Outline | 8 | 77 to 83% Ink; rotated cornice keeps clean steps |
| 5 | Cleanliness | 9 | 0.0 to 0.01 orphans |
| 6 | Light and form | 7 | Recessed panels are near-flat Umbra blocks; the stone has two tones plus edge, not 3 plus highlight |
| 7 | Value | 8 | Deliberately low (23 to 27% at 3:1) so it stays under the boss; correct for a cosmetic prop |
| 8 | Style | 8 | Consistent with the Act 2 set |
| 9 | Animation | 8 | Topple 9 frames with a 60 ms contact frame and splash, settles sunk. Idle changes 1% per frame: four frames for almost nothing |
| 10 | World fit | 8 | Half-drowned choir loft, on brief |

**Overall 7.9. Does not ship (below 8.0).**

Fixes:
1. Give the panels and column a third stone tone and a top highlight (N5 or C4 on upper edges) so the masonry has form.
2. Idle: either give it a real loop (water dripping off the cornice, a moss strand swaying 1 px) or make it a single frame.
3. Delete `prop_arena-pulpit_topple_strip10.png`.

## arena_die (loaded die, Act 3)

| # | Criterion | Score | Note |
|:-|:-|-:|:-|
| 1 | Palette | 9 | Bone N7 die body exactly as 4.1 names it, V side face, F5 loaded weight, F6 reform sparkles |
| 2 | Silhouette | 9 | A die on a gilt plinth; cracked1 and cracked2 states readable at 1x |
| 3 | Technical fit | 8 | 32 px die (deliberate), anchor on row 47 every frame, no strays |
| 4 | Outline | 8 | 100% Ink at rest; cracks drawn in V dark, not Ink, correctly |
| 5 | Cleanliness | 7 | Highest orphan rate in the set (0.27 at rest); the lone 1 to 2 px chip flecks floating well above the die in hit frames 1 to 2 read as stray pixels |
| 6 | Light and form | 7 | Top face and front face are nearly the same value; the cube's top-key read is weak |
| 7 | Value | 9 | 49 to 58% at 3:1; it is the brightest object in the arena, as a solid blocker should be |
| 8 | Style | 8 | Matches the d20 language |
| 9 | Animation | 8 | Candle hit flash, progressive cracks, 6-frame shatter, reform with gold seam and sparkle |
| 10 | World fit | 9 | Loaded die with a visible weight spot: tells the Croupier's story |

**Overall 8.2. Ships.** (Worth doing anyway: push the top face to Candle N8 and the front to N7 with a N6 lower band; bring the hit flecks closer to the die.)

## arena_chips (chip stack drop, Act 3)

| # | Criterion | Score | Note |
|:-|:-|-:|:-|
| 1 | Palette | 8 | V chips, teal C chips, Pewter; F3 rim on fall and contact frames only, as specified |
| 2 | Silhouette | 8 | Falling column and squash read; scatter is a spray of chips |
| 3 | Technical fit | 8 | Anchor row 55, no strays |
| 4 | Outline | 7 | 31% Ink in burst: the scattering chips have no outline and thin to 1 px sticks when edge-on |
| 5 | Cleanliness | 9 | 0 orphans |
| 6 | Light and form | 7 | The stack is striped, not shaded: no left-to-right cylinder value change, grey cap flat |
| 7 | Value | 8 | 53 to 59% at 3:1 |
| 8 | Style | 8 | Fits the Vault set |
| 9 | Animation | 8 | Contact (60 ms), squash, scatter, settle, hold |
| 10 | World fit | 8 | Casino chips falling from the gallery, on brief |

**Overall 7.9. Does not ship (below 8.0).**

Fixes:
1. Shade the stack as a cylinder: V2 on the right edge, V4 body, V5/V6 highlight column left of centre, cap with an N7 top.
2. Give the larger scatter chips (frames 2 to 4) an Ink outline or at least a dark V1 underside so they hold on the Act 3 floor.
3. Final frame: leave a small settled pile, not only a scatter of single chips.

## Summary

| Prop | Overall | Lowest criterion | Ship |
|:-|-:|:-|:-|
| arena_cask | 8.3 | 8 | Yes |
| arena_cask_fall | 7.4 | 6 (value) | No |
| arena_shelf | 7.7 | 7 | No |
| arena_bell | 7.5 | 6 (technical fit) | No |
| arena_pulpit | 7.9 | 7 | No |
| arena_die | 8.2 | 7 | Yes |
| arena_chips | 7.9 | 7 | No |

Common fix across four sets: remove the six unreferenced strips.
