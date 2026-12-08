# Drowned Choirmaster v2: critic B, round 5

Lens: technical-artist and animation. Scored against `design/art/art-bible.md` Appendix A, with sections 4, 5.1, 5.4, 5.5 and 8.2.
Inputs: the 17 strips and `sprite.json` in `assets/art/sprites/drowned_choirmaster/`, the in-game shots `basin_p1.png` and `basin_bell.png` (2x),
and the Cellar Warden and Croupier's Champion as calibration. My own PIL measurements; earlier critiques read as background only.

## Measurements (mine)

| Check | Choirmaster | Cellar Warden | Croupier's Champion |
|:-|:-|:-|:-|
| Off-palette pixels / partial alpha | 0 / 0 | 0 / 0 | 0 / 0 |
| Colours, accent ramps | 21, T only | 16, M only | 22, V only |
| Orphan pixels (no opaque neighbour) | 0 | 0 | 0 |
| Isolated-colour pixels per 1000 opaque | 0.10 | 0.40 | 1.66 |
| Figure height (idle, idle_p1) | 174 to 177 against 176 | 143 to 144 against 144 | 157 to 163 against 160 |
| Idle silhouette change per frame | 8 to 11% | 0.5 to 16% | 7 to 10% |
| Idle pixel change per frame | 30 to 36% | 11 to 37% | 23 to 37% |

- Cell 320 x 224, anchor (160, 223), 17 strips, names follow 8.4. idle_p3 rises to 198 px with its hover and halo (a phase choice).
- Timings: idle 8 x 120, move 6 x 100, hurt 2 x 80, attacks 60 to 80 ms; every tell totals 620 to 1220 ms (boss rule: at least 500 ms per special).
- Tells: frames 0 and 1 of every windup carry about 11,600 to 12,200 N8 pixels (the 2-frame Candle flash), and the held frame carries the F3/F6 glint (70 to 512 px), exactly as 4.3 asks.
- Smear: each attack has one smear frame (f0: 396 to 916 N8 pixels with an F3 rim), then the hazard frames.
- Rim: on idle f0 the outer edge carries T6 on both sides from row 112 to row 208 (hem). The hood carries a 2 px T6 rim. The crown pipes carry C5/C6 (metal highlight), not T6.
- Contact: in idle and move the cope now runs unbroken into the waterline band (rows 213 to 223 filled; no empty rows between hem and ripple). The round 4 float is fixed.
- Attack follow-through: crescendo slam silhouette change f1 to f2 is 18.8%; the cope cone holds nearly the same shape through all attack frames.

## Scores

| # | Criterion | Score | Evidence |
|:-|:-|-:|:-|
| 1 | Palette discipline | 8.5 | 0 off-palette, binary alpha, one accent ramp, 21 colours. T6 boss rim, F3 eyes and hazard rims, warm pixels limited to tells and eyes (4.3, 4.4). Four materials (bone mask N7, linen N4/N5, cope T, pipes C), each 3 tones plus a highlight. Not 10: the crown pipes rim in C5 rather than the act colour. |
| 2 | Silhouette and readability | 8.0 | The organ-pipe crown is the dominant trait at 1x and at 50%, in sheet and in game. Windups move 25 to 51% from their first frame. The cope cone barely changes across attack frames, so the action reads from the arm and the effect, not the body. |
| 3 | Scale, grid and technical fit | 8.5 | 174 to 177 px against 176, correct cell, anchor and naming, binary alpha, nothing clipped at the cell edges. Sits on the tile floor in both shots without adjustment. |
| 4 | Outline and line quality | 7.5 | Ink outline clean; pipes step in even runs; interior lines selective (T2 creases, no Ink). The waterline band beyond the hem has no outer edge treatment and breaks into 1 to 2 px T5/C6 dashes. At 5x the mask still breaks into blocky value patches, and the light patch right of the right eye reads as a smudge, not a cheekbone. |
| 5 | Pixel cleanliness | 8.0 | 0 orphans; 0.10 isolated-colour pixels per 1000, the cleanest of the three bosses. The ripple dashes flicker frame to frame; otherwise every cluster is 2 px or larger. |
| 6 | Light, form and material | 8.0 | Up from round 4. Top key consistent (hood shadows the upper mask, collar shadows the linen), no pillow shading, and the outer rim now runs from shoulder to hem on both sides with the 2 px boss rim on head and shoulders (4.6.3). Below 9 for the mask's flat patches and the pipes' off-group rim. |
| 7 | Value hierarchy in context | 7.5 | In `basin_bell.png` the boss leads the frame. In `basin_p1.png` the runtime area tint drops the T3 and T4 cope close to the room's teal wall; the mask, pipes and eye carry the read, and the lectern prop overlaps the body's centre so the body's value competes with it. Edge contrast meets 3:1 with little margin (Ink outline does the work). Placement of the lectern is a level issue, but the sprite has no spare value for it. |
| 8 | Style and set consistency | 8.0 | Same build as the Warden and the Champion: Ink outline, flat 4-tone materials, chunky clusters, similar idle motion range. Fold and pipe detail is a little denser than the Warden's but inside the set. |
| 9 | Animation | 8.0 | Up from round 4. Counts and timings exact for the boss rule and enemy baseline (idle 8 x 120, move 6 x 100, hurt 2 x 80, attacks 60 to 80 ms, every tell 500 ms or more); one smear frame per attack; 2-frame Candle flash then a held glint; idle change in the siblings' band, no boiling; the hem is now planted in the water in idle and move. Not higher: weak body follow-through on attacks (18.8% on the slam's f1 to f2), and the 10-frame death sits outside the enemy baseline of 6 to 8 (the boss row is silent, so noted, not docked hard). |
| 10 | Originality and world fit | 8.5 | A drowned conductor with a pipe-organ crown and a baton belongs in the Cistern's eerie-song row; the death ending on the crown sinking into the water adds story. No IP resemblance, no text in the sprite. |

## Overall

Sum 80.5 over 10 criteria: **mean 8.05, reported as 8.1.** No criterion below 6. Automated palette check passed (0 off-palette, 0 partial alpha).

**Verdict: ship.** The two round 4 faults I weighed most (floating hem, broken outer rim) are fixed and measured as fixed. The margin is thin: criteria 4 and 7 sit at 7.5.

## Fixes for the next pass (advisory; not needed to ship)

1. **Clean the mask.** Replace the light patch right of the right eye with a 2 px cheekbone highlight stepping from N7 to N8, and merge the mask's small value patches into three clear planes (brow, cheek, jaw) under the top key.
2. **Give the attacks body follow-through.** On each attack f1 to f2, flare or swing the cope 2 to 4 px in the swing direction so the body silhouette change exceeds 20%, and let it settle on f3.
3. **Buy value margin in the arena.** Lift the cope's lit side one step (T4 to T5 on the top planes) or move the lectern prop clear of the boss's spawn line in the basin, so the body, not only the mask and pipes, reads at 3:1 under the Act 2 tint. Tidy the waterline band into 2 px or larger clusters so it stops flickering.
