# Prologue art, round 5: door and road lane changes

Answers the door-open, road (dry) and road-wet sections of `critics/round4/critic-a.md` (A) and `critic-b.md` (B), the union of both. Scripts: `assets/art/_wip/prologue/door.py`, `road_far.py`, `road_ground.py` (`road_sky.py` not touched). Built with `python3 build_prologue.py door far ground check`. Round 4 files are in `_wip/prologue/r4_backup_door_road/`. Coordinates are on each file's own grid.

## Checks (observations from `tools/check.py` and PIL reads)

| Check | Result |
|:-|:-|
| Closed door | `bg_prologue-door_640x360.png` byte-identical to round 4 (cmp). |
| door-open lock | Differs from door only inside the doorway patch (build prints True). 4,478 px differ from round 4, all in the room. |
| Clock | door-open box x 340 to 361, y 116 to 139 byte-identical to round 4. |
| Size, alpha, palette | All files at their sizes, alpha binary, 0 off-palette, no d20 trio, 0 orphans (glint prop included). |
| Far layer cap | Dry: N1 to N4, L1, W1. Wet: N1 to N3, C1, C2. Nothing above N4. |
| Wet sky | Not rebuilt; N1, N2, N3, C1, C2 only (no warm pixel). |
| Wet near strip | 0 warm pixels (no H, no W3/W4). |
| Tiling | Wrap seam rows changed: near 9, near-wet 9, far 3, far-wet 3 (rows 45, 110, 111: the ridge lip and one cross-hedge pixel pair). Far seam viewed at 2x with the tile repeated: no field ends on the seam. |
| Determinism | Two consecutive builds give identical md5 for every file in this lane. |
| Unchanged | Both grass strips and the closed door are byte-identical to round 4. |

## 4. Door-open (polish; A 7.8, B 8.00)

| Fix | Done, as verified |
|:-|:-|
| A1, B: keeper (bottle) | Head 6 px (x 313 to 318), a 1 px neck notch each side (row 169, 4 px), square shoulders 14 to 16 px from row 170 (4 to 5 px wider than the head each side), H5 head top. One forearm holds a tankard that breaks his hearth-side outline: H4 rim on top (x 324 to 327, row 173), H2 body with an H4 right edge (x 325 to 327, rows 174 to 176). |
| A1, B: laugher | Head redrawn tilted back: the chin is the highest point (H5, row 168), a 1 px mouth notch, then a continuous H5 rim falling right over the nose and forehead to the back of the head. The flat hand on the bar is gone; his near hand is raised to his chest, a 6 x 4 fist breaking his outline at x 327 to 332, rows 183 to 189, H4 rim on top. |
| A1, B: near figure (jar) | Redrawn as a stamped figure (x 352 to 380, from row 236, cut by the sill): head turned to the hearth with an H4 brow, cheek, nose and jaw rim, a 2 x 2 ear (H3 and H4), a 1 px neck notch, the far shoulder sloping away in H2, the near shoulder squared with an H4 top (x 370 to 374, row 249) and rim. |
| A2: hearth (candle) | The room's corner moves 2 px left (x 391, bar end x 389) so the side wall is 13 px. A 12 px arched fire mouth sits on the floor (x 393 to 404, rows 212 to 224): N2 voussoir line, H1 throat, three H5 tongues with H6 cores, an H5 ember bed, an H1 mantel at rows 209 to 210. The floor in front takes three hard steps: H5 at the fire's foot, then H4, then H3, the board seams one step darker in each. |
| A3: chandelier (lampshade) | A ring seen from below: Ink hoop (back and front arcs) on two chains, seven small flames (2 px wide, the back three shorter). The light is four hard steps widening downward (half widths 10, 16, 22, 26, rows 70 to 98), then pulling in again in steps below the ring (bottom row 99 at the edges, 103, 107, 111 at the middle), so there is no straight bottom edge. H3 runs in the patch as before. |
| Clock | Not touched (identical, see Checks). |

Judged at 1x: the keeper and the laugher now read as people; the hearth reads as a small fire mouth at floor level with its light on the boards; the chandelier glow is a stepped diamond round the flames.

## 5. Road (dry)

| Fix | Done, as verified |
|:-|:-|
| B1, A2: calm far field band | Cross hedges 200 to 280 px apart (round 4: 90 to 160), so the fields are about twice as large. Tussock and tuft speckle removed (pasture plain L1, rough plain N2). Plough furrows every 4th row in long dashes (period 40, so they tile). Hedges 1 px (round 4: 2 to 3 px Ink), drawn in N2 (one step darker than L1 pasture and W1 plough); their L1 lit top only in pieces. Cross hedges are single stepped runs with no horizontal joining steps. |
| B1: band behind the prop line | Rows 97 to 119 (screen y 277 on) take one field value (N2) and quiet 1 px N3 hedges, so the stones and shrine stand on calm ground. |
| Kept | Gallows trees on the ridge, the far wood, hedgerow trees on 2 px trunks (now kept out of the quiet band), broken hedges with gates. |
| A3: bare stretches | 8 gravel and stone clusters per tile in the three bare stretches (3 to 5 px, N4 with an N5 top and an N3 underside). |
| B3: lower parallels | The shadow patches below the near rut and the near verge's W1 foot line each break for 30 to 60 px at staggered x. |
| Seam | Field cells are now counted on the wrapped tile (a field no longer ends on the seam; round 4 rows 85 to 96 differed across it). |
| B2: prop lighting | Props lane (`props.py`), not this lane. |

## 6. Road-wet

| Fix | Done, as verified |
|:-|:-|
| A1, B2: baked warm streaks | Removed. The near-wet strip has no warm pixel. |
| Puddle glint prop | New `assets/art/scenes/prologue/prop_prologue-puddle-glint.png`, 40 x 8, transparent, binary alpha: an N2 far bank, a C3 sky band, an H3 streak (14 px) on the far edge with an H4 core (8 px) and a fading H3 tail, a C2 body, a lobed C1 near lip. **Feet line: its bottom row lands on screen y 320 (near strip row 24, the wet bed between the ruts).** Placed by the game on the road layer under the far light (in the round 4 composite the light's centre is at screen x 494, so the glint's left edge at x 474). |
| A3, B1: water flecks | 13 water shapes per tile (round 4: 60): six puddles (52 x 7 and 44 x 7 deep, then 26, 24, 22, 20 px, 4 to 5 rows), each with a C3 top band, C2 body and 1 px C1 near lip, plus rut pools 15 to 42 px long. Every C2/C3 fragment under 6 px becomes W1; the wet lit lips and wear are C1 (they made most of the round 4 flecks). The C4 stone glints and the C3 blade sheen are removed. |
| A2: top line | The wet far verge is N2 with L1 only in pieces (no full-width green line). |
| B3: wet far furrows | C2 furrows halved (every 4th row, long dashes); the band behind the prop line is plain N1 with N2 hedges, so the farmhouse sits over quiet ground. |

## Known gaps

- The hearth is still small at 1x (the side wall is only 13 px); it reads as a fire, not a large inglenook.
- The near figure's ear can read as a bun at 4x; at 1x it is a small warm mark.
- The glint is placed on the road layer (parallax 1.0) and the far light on the far layer (0.35): the game has to keep it under the light or fade it as the light drifts; a runtime point light remains the better long-term answer (B2).
