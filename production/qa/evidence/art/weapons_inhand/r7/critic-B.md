# Critic B: Newcomer in-hand weapons (r7)

Scope: char_newcomer_{rapier,cleaver,chain-flail}-{attack1,attack2,attack3,heavy}. Rubric: art-bible Appendix A (bar 8.0 overall, no criterion under 6).
Evidence I used: r7 `<weapon>_4x.png`, `<weapon>_hit-frames_8x.png`, `check.md`, the three 24x24 icons at 8x, and pixel checks on the strips. The pixel checks were: connected islands, islands of 2 px or less, the weapon-pixel diff against the matching shortsword frame, and where the small diff clusters sit.
Things I did not score as faults, per the brief: borrowed body poses, the grey wedge over the head in heavy frames, the fist under the shared raised arm in flail heavy f2, the hold frames, the bright-blade rapier smear, and flail attack2 (not in the combo). Frames are 0-based.

## Automated and pixel facts
- All 12 strips: binary alpha, 16 to 17 colours, 0 off-palette pixels, 0 pixels on the left, right or top cell edge (check.md).
- Every frame is a single 8-connected island apart from the shared front boot. 0 islands of 2 px or less, so no true orphans.
- Weapon pixel mass stays steady across frames: cleaver about 120 to 135 diff px outside hit frames, flail about 118 to 138, so no size drift. The rapier blade measures about 23 to 26 px on its horizontal and diagonal thrust frames.
- One smear or glint per swing: cleaver hit frames have 100 to 162 near-white px (a1 f1, a3 f1, heavy f2) and 13 to 17 elsewhere. Flail has 110 (a1 f1), 18 (a3 f1) and 57 (heavy f2), and 1 to 5 elsewhere. The rapier peaks only on its hit frames (a3 f1 30, heavy f2 39). No frame carries two smears.

## Scores

| # | Criterion | Rapier | Cleaver | Chain Flail |
|:-|:-|:-:|:-:|:-:|
| 1 | Palette discipline | 8 | 8 | 8 |
| 2 | Silhouette / swing reads | 9 | 8.5 | 7.5 |
| 3 | Scale, grid, technical fit | 8 | 8 | 8 |
| 4 | Outline and line quality | 8 | 7.5 | 7.5 |
| 5 | Pixel cleanliness | 8 | 8 | 7.5 |
| 6 | Light, form and material | 7.5 | 7.5 | 7.5 |
| 7 | Value hierarchy | 8.5 | 8.5 | 8 |
| 8 | Style / set consistency (icon match) | 8.5 | 8 | 7 |
| 9 | Animation | 8 | 8 | 8 |
| 10 | Originality / world fit | 7.5 | 8 | 8 |
| | **Overall (mean)** | **8.1 PASS** | **8.0 PASS (at the bar)** | **7.7 FAIL** |

No criterion falls below 6.

## Rapier (8.1)
- The swings read very well. a1 f1 is clearly a high-line thrust and a2 f1 a low-line thrust. a3 f1 is the deep, flat step-in with a small cross glint, and the heavy f2 lunge has the larger glint. The high and low lines are clearly different in silhouette at 1x.
- Hand contact is solid. The gold swept guard sits in the fist on every thrust frame and matches the icon's brass cup hilt, and the blade length holds steady.
- Under 8:
  - C6 (7.5): the hit-frame blades are flat near-white with no top or bottom value split, so the steel has no form while the frame is held. Keep the bright smear, but run a single darker underside row along the blade on a1 f1, a2 f1, a3 f1 and heavy f2 so it stays a blade lit from above.
  - C10 (7.5): the rapier is generic. One story pixel, such as a darker wrap on the grip, would help.
- Minor: a2 f1 has a lone light pixel just above and behind the guard, at about x61, y46 in the cell. Confirm it is part of the knuckle bow; if not, delete it.

## Cleaver (8.0, at the bar)
- Each cut has a distinct direction: a1 f1 chops down, a2 f1 rises with its smear trailing below the raised blade, a3 f0 to f1 brings it overhead and down, and heavy f2 is the flashed impact. There is one smear per swing, and the hole and wood handle match the icon (the hole is clearly visible in a2 f1).
- Under 8:
  - C4 (7.5): the heavy f2 flashed cleaver is a flat white slab with no ink edge or hole, so at 1x it merges into the smear crescent and stops reading as a cleaver. Keep the flash fill, but restore the 1 px ink outline on the spine and heel and the dark hole pixel.
  - C6 (7.5): on a1 f1 and a3 f1 the brightest steel runs along the lower and bottom edges of the blade. Under the top key light, the spine (top edge) should carry the highlight and the cutting edge the mid tone. Swap the highlight row to the spine on both frames.

## Chain Flail (7.7, below the bar)
- What works: the heavy f2 spin ring is the best single frame in the set, flat and elliptical with the head at its rim. a3 f1 is a clean flat sidearm sweep, and the chain trails the head through a1 f2 to f3, which gives real follow-through.
- Fixes:
  1. **C8 (7), icon match and consistent design.** The icon's head is a round grey ball with about 8 short spikes. In hand, a1 f1 draws an angular kite or star with 4 to 5 long points, while a3 f1 and heavy f2 are rounder, so the head changes design between moves. Redraw the head as one round 7 to 8 px ball with 6 to 8 one-pixel spikes and reuse that stamp, rotated only, in every frame: a1 f0 to f3, a3 f0 to f4 and heavy f0 to f7. This is the main fix.
  2. **C2 (7.5).** Because of the kite shape, a1 f1 reads at 1x as a pick or axe head on the end of the smear, not a ball on a chain. Fix 1 solves this. Also show 2 to 3 chain-link pixels between the handle tip and the head on a1 f1, so the gap between the hard handle and the loose chain is visible.
  3. **C5 (7.5).** On a1 f1 the smear passes behind the head and comes out below it as a 3 px-wide stub that runs to the cell bottom (y up to 79). Either end the smear at the head or let it taper to 1 px before y75 so it stops clipping at the cell floor. On heavy f3 the warm rim around the raised arm has broken into 1 to 2 px dashes at x65 to 74, y44 to 46. Join them into one continuous rim run.
  4. **C4 / C6 (7.5).** Give the head the icon's lighting: highlight upper-left, dark lower-right and a 1 px ink outline. On a3 f1 and heavy f2 the head is mostly flat mid-grey with no top-lit highlight.

## Top fixes in priority order
1. Flail: one round spiked-ball head stamp matching the icon, used in every frame (a1 f1 is the worst offender). Without it the flail does not pass.
2. Flail a1 f1: shorten or taper the smear tail below the head, and show the chain links.
3. Cleaver heavy f2: restore the ink outline and hole on the flashed blade.
4. Cleaver a1 f1 and a3 f1: move the steel highlight to the spine (top key).
5. Rapier hit frames a1 f1, a2 f1, a3 f1 and heavy f2: one darker underside row on the bright blade. Check the a2 f1 pixel at about x61, y46.
