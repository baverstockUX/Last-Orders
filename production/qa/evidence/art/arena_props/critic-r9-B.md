# Critic B, round 9: arena_chips and arena_pulpit (technical artist and animation lens)

Rubric: art bible Appendix A, with 4 (colour), 5.5 (timing), 6 (environment) and 8.2 (pixel rules). Context: design/gdd/boss-arenas.md. Calibration: the shipped arena_cask, arena_cask_fall, arena_die, arena_bell and arena_shelf.

## Method

My own PIL script (/tmp/r9pb/m.py), run on the strips in assets/art/sprites/arena_chips and arena_pulpit and on sprite.json. Per frame: colours against the master 32 plus one accent ramp; alpha values; single-colour pixels (opaque, no 4-neighbour of the same colour) and eight-way singles; outer edge pixels that are Ink N1 or F3 (closure), and the non-Ink, non-F3 edge pixels away from the floor row (open); Ink pixels joined to the line only at a corner; body:bg as the WCAG ratio of the median and 90th percentile luminance of the non-Ink opaque pixels against the act's dominant background (ring #0A030C, basin #02090C); share of opaque pixels at 3:1; bounding box; share of the cell that changes from the previous frame. Visual checks: 4x frame sheets on the area background, a 4x crop of topple 5 to 7, the three r9 in-game captures and 4x crops of the held wreck (basin) and the pile (ring).

## Measurements

Both props: strips fit cell x frames exactly, alpha is 0 and 255 only, 0 off-palette pixels, one accent ramp each (chips V, pulpit T), fps in sprite.json matches frame_ms. metrics.md agrees with my numbers wherever we measured the same thing (singles, body:bg, bbox, change).

### arena_chips (cell 64 x 56, anchor 32,55, ring)

| Anim | Frame | ms | Opaque | Singles 4 / 8-way | Closure | Open edge px (not floor) | Ink corner-only | Body:bg med / p90 | 3:1 | Change |
|:-|-:|-:|-:|:-|-:|:-|-:|:-|-:|-:|
| fall | 0 | 80 | 922 | 15 / 1 | 84% (all F3) | 23 (N6 10, N7 13: speed streaks) | 0 | 3.31 / 11.33 | 60% | |
| fall | 1 | 80 | 884 | 15 / 1 | 95% (all F3) | 7 (streaks) | 0 | 3.31 / 11.33 | 59% | 21.1% |
| burst | 0 | 60 | 983 | 12 / 0 | 100% (all F3) | 0 | 0 | 3.31 / 17.50 | 61% | |
| burst | 1 | 60 | 884 | 0 / 0 | 100% Ink | 0 | 0 | 4.58 / 11.33 | 47% | 26.8% |
| burst | 2 | 60 | 745 | 0 / 0 | 100% | 0 | 0 | 4.58 / 11.33 | 52% | 26.3% |
| burst | 3 | 70 | 707 | 0 / 0 | 100% | 0 | 0 | 4.58 / 11.33 | 49% | 17.7% |
| burst | 4 | 70 | 713 | 0 / 0 | 100% | 0 | 0 | 4.58 / 11.33 | 45% | 19.4% |
| burst | 5 | 70 | 558 | 0 / 0 | 100% | 0 | 0 | 5.71 / 11.33 | 47% | 20.7% |
| burst | 6 | 80 | 631 | 0 / 0 | 100% | 0 | 0 | 4.58 / 15.91 | 48% | 18.8% |
| burst | 7 | 120 | 622 | 0 / 0 | 100% | 0 | 0 | 4.58 / 15.91 | 48% | 14.2% |

Colours: fall 15, burst 16 (N1, N3 to N8, F3 to F6, V2 to V6). Burst 590 ms, fall loop 160 ms. The singles on fall and burst 0 are the stepped diagonals of the F3 rim and the streaks (one eight-way single on each fall frame, none on burst 0).

### arena_pulpit (cell 144 x 96, anchor 72,95, basin)

| Anim | Frame | ms | Opaque | Singles 4 / 8-way | Closure | Open edge px (not floor) | Ink corner-only | Body:bg med / p90 | 3:1 | Change |
|:-|-:|-:|-:|:-|-:|:-|-:|:-|-:|-:|
| idle | 0 to 3 | 160 | 4255 to 4265 | 0 / 0 | 79 to 80% | 13 to 21 (T4, T5, T6 drips) | 0 | 3.28 / 8.64 | 51 to 52% | 0.9 to 1.0% |
| topple | 0 | 80 | 4243 | 0 / 0 | 83% | 0 | 0 | 3.28 / 8.64 | 51% | |
| topple | 1 | 80 | 4204 | 0 / 0 | 83% | 0 | 0 | 3.28 / 8.64 | 51% | 8.7% |
| topple | 2 | 80 | 4297 | 0 / 0 | 85% | 0 | 0 | 3.28 / 8.64 | 51% | 19.1% |
| topple | 3 | 70 | 4238 | 0 / 0 | 85% | 0 | 0 | 3.28 / 8.64 | 53% | 18.6% |
| topple | 4 | 70 | 4191 | 0 / 0 | 84% | 0 | 0 | 3.28 / 8.64 | 52% | 23.8% |
| topple | 5 | 60 | 4217 | 1 / 1 | 83% | 0 | 0 | 3.28 / 8.64 | 52% | 26.7% |
| topple | 6 | 80 | 3969 | 1 / 0 | 85% | 0 | 1 | 3.32 / 8.64 | 56% | 23.8% |
| topple | 7 | 60 | 3606 | 3 / 0 | 79% | 0 | 2 | 3.28 / 8.64 | 55% | 24.1% |
| topple | 8 | 80 | 2803 | 0 / 0 | 76% | 0 | 0 | 4.56 / 8.64 | 58% | 18.7% |
| topple | 9 | 70 | 2404 | 1 / 1 | 75% | 0 | 0 | 4.56 / 8.64 | 57% | 8.8% |
| topple | 10 | 120 | 1976 | 0 / 0 | 73% | 0 | 0 | 4.56 / 8.64 | 55% | 7.1% |

Colours: 19 in both anims (N1 to N8, C1 to C5, L1 to L3, T4 to T6), no W pixel. Topple 850 ms. Every non-Ink edge pixel in topple is on the floor row 95 (plinth and stair foot), so the outline is closed wherever it meets air; round 8 had 43 to 70 open C3 edge pixels and up to 46 corner-only Ink steps. The only unlined pixels are the idle drips.

## arena_chips

| # | Criterion | Score | Note |
|:-|:-|-:|:-|
| 1 | Palette | 8.5 | 16 colours, V only; F3 only on the damaging frames (fall, burst 0); the pile's Velvet top a tone up (V5, V6) separates it from the shed chips. |
| 2 | Silhouette | 8 | Stack, squash, lean, shed and pile all read in silhouette. Burst 2 (tip onset) reads as a staggered stack more than one tipping block at 1x. |
| 3 | Scale and technical | 8.5 | Exact strip fit, anchor 32,55, bottom row 55 every frame, binary alpha, timing data consistent. |
| 4 | Outline | 8 | Round 8 fix 1 done: the puff is closed (F3 on burst 0, Ink on burst 1); burst 100% closed, 0 corner-only Ink. Fall streaks unlined by rule, as on the shipped cask_fall. |
| 5 | Cleanliness | 8 | 0 singles from burst 1 on; burst 0 has 12, all rim diagonals, 0 eight-way. Every loose chip at least 2 px each way. |
| 6 | Light and form | 7.5 | The rotated block is shaded from the top key with a darker underside, a real gain; Bone chips now shade top to bottom. The upright column on fall and burst 0 to 1 is still a run of equal-width horizontal bands. |
| 7 | Value in context | 8 | Body:bg 3.31 to 5.71, 45 to 61% at 3:1; in ingame_r9_ring_p3 the pile and the face-up chips read at once against the floor; the F3-ringed stack reads in flight in ingame_r9_ring_fall. |
| 8 | Style and set | 8 | Sits with arena_die and cask_fall: same line weight, same 60 ms contact convention. |
| 9 | Animation | 8.5 | 8 frames, 590 ms, 60 ms damaging contact, squash, tip onset, rigid lean, last chip hanging, landing, 120 ms hold. Change 14 to 27% a frame, no frame holds still or jumps. |
| 10 | Originality | 8 | A chip tower going over off the gallery suits the Croupier's ring. |

**Overall 8.10. Ships (8.0 or better, no criterion below 6).** No fix is required; the top optional fix:

1. Break the band rhythm on the upright column (fall and burst 0 to 1): a V2 or N4 underside row on alternate chips, or a 1 px narrower band every third chip, so the stack reads as stacked discs and not stripes. Lifts 6.
2. Burst 2: close the gaps between the six tipped chips so the 8 degree block reads as one rigid piece at 1x. Lifts 2.

## arena_pulpit

| # | Criterion | Score | Note |
|:-|:-|-:|:-|
| 1 | Palette | 8.5 | 19 colours, cold N and C stone, T only on water, no warm pixel in the Act 2 basin (4.4). |
| 2 | Silhouette | 8 | Drum, cornice, hymnal and stair read; the tip arc is clear in silhouette; the held wreck keeps the cornice end standing proud. |
| 3 | Scale and technical | 8 | 73 x 85 figure, anchor 72,95, bottom row 95 in all 15 frames, binary alpha, strips fit. |
| 4 | Outline | 8 | Round 8 fix 3 done: no open edge off the floor row in topple, corner-only Ink 0 to 2 (was up to 46); tilted edges step in even runs. Idle drips unlined (13 to 21 px), acceptable at that size. |
| 5 | Cleanliness | 8 | Singles 0 to 3 per frame; the spray is now shaped, tapering spikes and 2 x 2 drops, not blocks. |
| 6 | Light and form | 8 | Top key kept through the rotation, flutes keep a C2 line, the lectern has its full N6 edge over a C4 row. In topple 6 the C4 and C5 flute foot sits on the T5 spray at close values and the two merge. |
| 7 | Value in context | 7.5 | Body:bg 3.28, rising to 4.56 in the wreck; 51 to 58% at 3:1, deliberately under the boss. In ingame_r9_basin_p3 the wreck reads under the water (hymnal, dark lectern wedge, cornice end), but the lectern is still the darkest, least legible piece. |
| 8 | Style and set | 8 | The spike crown now matches the shipped cask_fall's crown; stone and line weight match arena_bell. |
| 9 | Animation | 8 | 11 frames, 850 ms, 60 ms contact; crack, tip, strike, tallest crown in 6, drops falling back in 8 to 10. Topple 7 is meant to throw the hymnal clear, but it still sits on the cornice end, so the break-up beat is soft. Idle 4 x 160 is a quiet 1% drip, right for a set piece. |
| 10 | Originality | 8.5 | The open hymnal and upturned lectern on the drowned pulpit tell the Choirmaster's story. |

**Overall 8.05. Ships (8.0 or better, no criterion below 6), with little margin.** Optional fixes, ranked:

1. Topple 7: throw the hymnal clear, 3 px or more off the cornice end with its own closed Ink line and a 2 px spin, so the break-up beat lands. Lifts 9.
2. Topple 5 to 7: drop the flute foot to C3 and C2 where it meets the spray, so the stone stops merging with the T5 water. Lifts 6.
3. Held wreck: lift the lectern's lit edge from N6 to N7 so it survives the runtime water tint in the basin capture. Lifts 7.

## Verdict

| Prop | Overall | Lowest criterion | Ships |
|:-|-:|:-|:-|
| arena_chips | 8.10 | 7.5 (light and form) | Yes |
| arena_pulpit | 8.05 | 7.5 (value in context) | Yes |
