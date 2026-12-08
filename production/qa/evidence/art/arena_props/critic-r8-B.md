# Critic B, round 8: arena_cask_fall, arena_chips, arena_pulpit

Lens: technical artist and animation. Rubric: art bible Appendix A, with 4 (colour), 5.5 (timing), 6 (environment) and 8.2 (pixel rules). Context: design/gdd/boss-arenas.md. Ship rule: overall 8.0 or better, no criterion below 6.

## Method

Own PIL script, scratch in /tmp/r8pb (m.py, e.py). Per frame of every strip: opaque colour count and off-palette count against the master 32 plus the declared ramp (M, V, T); alpha values present; singles (opaque pixels with no same-colour 4-neighbour, and with no same-colour 8-neighbour); outline closure (share of outer-edge opaque pixels that are Ink N1 or the F3 hazard rim, plus a breakdown of the others by palette ID); body:bg (WCAG ratio of the median luminance of non-Ink pixels against the median luminance of the act's mid.png) and the share of non-Ink pixels at 3:1 or better; change per frame as a share of cell pixels; timings from sprite.json. Visual review at 3x and 4x over the act mid layer, and the three r8 in-game 2x captures.

## Calibration (shipped props, same script)

| Prop | Colours | Singles (4-n) per frame | Singles (8-n) | Edge Ink/F3 | Body:bg median |
|:-|-:|:-|:-|:-|:-|
| arena_cask | 14 | 1 to 18 | 0 to 1 | 80 to 95% | 4.57 |
| arena_die | 16 | 4 to 41 | 0 to 7 | 65 to 100% | 5.87 to 16.25 |
| arena_bell | 16 to 17 | 6 to 14 | 0 | 53 to 95% | 1.29 to 3.49 |
| arena_shelf | 20 | 29 to 30 | 0 | 58 to 95% | 2.90 |

So "shipped" here means up to about 41 four-way singles a frame, 0 to 7 eight-way singles, and edge closure as low as the mid 50s where a platform or effect legitimately has no Ink.

## Measurements

All three: every strip has alpha {0, 255} only, 0 off-palette colours, frame count fits the strip width exactly, and frame_ms matches the anim's frame count. metrics.md agrees with my counts on colours, change per frame and bboxes; its "Ink edge 0%" on the fall anims counts Ink only, and the rim there is F3, which I count as closed.

### arena_cask_fall (ramp M, act 1, bg median 0.0094)

| Anim | Frames, ms | Colours | Singles 4-n / 8-n per frame | Edge Ink/F3 | Body:bg | 3:1 share | Change |
|:-|:-|-:|:-|:-|:-|:-|:-|
| fall | 2 x 80, loop (160) | 13 | 8, 7 / 0, 0 | 77%, 70% | 4.57 | 50 to 51% | 14% |
| burst | 60, 70, 70, 70, 90, 140 (500) | 15 | 18, 0, 0, 0, 1, 1 / all 0 | 68, 85, 83, 100, 94, 100% | 4.57 to 8.52 | 64 to 82% | 26, 26, 24, 15, 2% |
| shadow | 4 x 150 (600) | 5 | 0, 0, 0, 4 / all 0 | 95 to 97% | 2.88, 2.88, 4.96, 4.96 | 46 to 53% | 5, 6, 7% |

Breakdown: the fall's non-rim edge pixels are N6 and N7 (the speed streaks above the cask, correctly unlined); burst 0's 48 non-rim edge pixels are W5, the ale crown's floor row on cell row 55. Every single on fall and burst 0 is an F3 rim step or an Ink step (8 F3 on fall, 13 F3 plus 5 N1 on burst 0). No M ramp pixel is used. The shadow's 600 ms matches the GDD's 0.6 s creak exactly. Held pool (burst 5): 75 x 8 bbox, 100% closed, 1 single.

### arena_chips (ramp V, act 3, bg median 0.0055)

| Anim | Frames, ms | Colours | Singles 4-n / 8-n per frame | Edge Ink/F3 | Body:bg | 3:1 share | Change |
|:-|:-|-:|:-|:-|:-|:-|:-|
| fall | 2 x 80, loop (160) | 16 | 15, 15 / 1, 1 | 84%, 95% | 3.07 | 67 to 68% | 21% |
| burst | 60, 60, 70, 70, 70, 80, 120 (530) | 16 | 12, 2, 0, 0, 0, 0, 0 / all 0 | 79, 78, 100, 100, 100, 100, 100% | 3.07 to 4.26 | 52 to 75% | 27, 27, 19, 20, 21, 12% |

Breakdown: fall frame 0 has 23 edge pixels that are neither Ink nor F3 (13 N7, 10 N6): the chip edge inserts break through the hazard rim at the column's sides. Burst 0 has 30 (16 N6, 14 N8): the white impact puff under the stack has no line at all, and burst 1 carries the same puff unlined (78% closure). The singles are F3 rim stair steps (14 on fall, 12 on burst 0). Frames 2 to 6 are fully closed and clean.

### arena_pulpit (ramp T, act 2, bg median 0.0079)

| Anim | Frames, ms | Colours | Singles 4-n / 8-n per frame | Edge Ink/F3 | Body:bg | 3:1 share | Change |
|:-|:-|-:|:-|:-|:-|:-|:-|
| idle | 4 x 160, loop (640) | 19 | 22, 20, 20, 21 / all 0 | 79 to 80% | 2.97 | 42% | 1, 1, 1% |
| topple | 80, 80, 80, 70, 70, 60, 80, 60, 80, 70, 120 (850) | 19 | 20, 21, 30, 30, 33, 0, 29, 46, 28, 25, 28 / 0 to 2 | 72 to 85% | 2.97 to 4.12 | 41 to 52% | 9, 19, 19, 24, 28, 24, 24, 19, 9, 7% |

Breakdown: every four-way single is an N1 pixel (1 px Ink steps on the stair rail and on the rotated outline), so they are line steps, not orphans; topple 7 peaks at 46, a little above the shipped die's worst (41). The non-Ink edge is C3 on every frame (70 px idle, 43 to 58 tilted, 47 held) plus T4 to T6 on the drips and spray. No W pixel anywhere: the round 8 claim of cold drowned oak holds. Bottom row is 95 in all 15 frames.

## In-game (r8 captures, 2x)

- Cellar: the held cask pool is a thin warm strip on the floor left of the room decor barrel. It reads as debris, but at 1x the ale's amber is muted against the warm lit floor lip and the pool is only a few pixels tall; the eye finds it second or third, not first. Acceptable for a spent effect, not a strong read.
- Ring P3: the chip pile and shed chips sit bottom left by the player. Small but clearly chips, the Gold middle chip carries it. Good.
- Basin P3: the sunk pulpit wreck sits behind the boss's hem; the stair and rail read, the wreck body is mostly hidden, the drowned lectern is a dark shape that barely separates from the dark water. Staying under the boss is the design intent (GDD: never hides his torso), so this is acceptable, but the lectern adds nothing at play distance.

## arena_cask_fall

| # | Criterion | Score | Note |
|:-|:-|-:|:-|
| 1 | Palette | 8 | 15 colours, in range; oak in W, iron in N, ale its own amber. F5 for ale borrows the gold-coin colour, a mild semantic overlap. M ramp unused (allowed). |
| 2 | Silhouette | 8 | Cask, crown splash, flying staves and the flat pool each read as a black shape. |
| 3 | Scale and technical | 8 | Binary alpha, exact strip fit, anchor on row 55 in every burst and shadow frame. |
| 4 | Outline | 8 | 68 to 100% closure; the only open edges are the speed streaks and the crown's floor row, both correct by rule. Hazard rim F3 on fall and burst 0 only. |
| 5 | Cleanliness | 8 | 0 eight-way singles in any frame; four-way singles are rim and line steps only; drops are 2 px. |
| 6 | Light and form | 8 | Top-lit oak in four tones, ale with W6 lit band and W5 underside, N8 glint, hoops N6 over N7. |
| 7 | Value in context | 7 | Body:bg 4.57 to 8.52 in the burst. Shadow frames 0 and 1 sit at 2.88, under 3:1, and the held pool is weak in the cellar capture. |
| 8 | Style and set | 8 | Matches arena_cask in proportion, line weight and wood ramp. |
| 9 | Animation | 8.5 | 60 ms contact as the only damaging frame, crown rise and slump, hoop arc then roll then flat is genuine follow-through; shadow 4 x 150 = 600 ms equals the 0.6 s creak. Fall loop is only 2 frames, which is fine for a moved sprite. |
| 10 | Originality | 8 | An ale cask bursting into a pool is right for the Warden's cellar. |

**Overall 8.0. Ships (no criterion below 6), at the threshold.**

Fixes (criterion 7 under 8):
1. Lift shadow frames 0 and 1 above 3:1: give the N5 fill an N6 centre from frame 0, not frame 2 (body:bg 2.88 to about 4.9, as frames 2 and 3 already measure).
2. Held pool: let the W6 lit band run the full width of the pool's top, not 60%, so it separates from the warm floor lip in the cellar.

## arena_chips

| # | Criterion | Score | Note |
|:-|:-|-:|:-|
| 1 | Palette | 8 | 16 colours; Velvet chips, Gold chip, Bone and Pewter inserts; F3 rim only on hazard frames. |
| 2 | Silhouette | 8 | Stack, lean, topple and pile all read in silhouette. |
| 3 | Scale and technical | 8 | Binary alpha, exact strip fit, bottom row 55 every frame. |
| 4 | Outline | 7 | Burst 0 and 1: the white impact puff has no line (30 and about 26 open edge px, N8 and N6). Fall: the edge inserts break through the F3 rim (23 px). Frames 2 to 6 are fully closed. |
| 5 | Cleanliness | 8 | No eight-way singles after burst 0; the rim singles are diagonal steps. Every loose chip is at least 2 px each way. |
| 6 | Light and form | 7.5 | Lit V6 tops and a flat-ellipse top chip give form, but the column is a run of horizontal stripes of near-equal width, close to banding on the fall frames. |
| 7 | Value in context | 8 | Body:bg 3.07 to 4.26, 52 to 75% at 3:1; the pile reads in the ring capture. |
| 8 | Style and set | 8 | Sits with arena_die in the Vault set. |
| 9 | Animation | 8.5 | The round 8 topple works: only shed chips fly, the column runs 9, 7, 5, 4, 3, squash then lean. 530 ms, 60 ms damaging contact frame. |
| 10 | Originality | 8 | A chip tower toppling off the gallery suits "All In". |

**Overall 7.9. Does not ship (no criterion below 6, but under 8.0).**

Ranked fixes:
1. Close the outline on burst 0 and burst 1: put the F3 rim (frame 0, the hazard frame) and an Ink line (frame 1) round the white impact puff, or cut the puff to Ink-lined 2 px clusters. Expected: criterion 4 to 8, overall 8.0.
2. On the fall frames keep the edge inserts one pixel inside the column so the F3 rim runs unbroken down both sides (23 px gap now).
3. Vary the stripe rhythm on the fall stack (a darker V2 underside row on alternate chips) to break the banded look; lifts criterion 6.

## arena_pulpit

| # | Criterion | Score | Note |
|:-|:-|-:|:-|
| 1 | Palette | 8.5 | 19 colours; cold stone in N and C, T only on water, no warm pixel in the Act 2 basin, as 4.4 asks. |
| 2 | Silhouette | 8 | Drum, cornice, hymnal and stair read; the topple arc is clear in silhouette. |
| 3 | Scale and technical | 8 | 73 x 85 figure, anchor 72,95, bottom row 95 in all 15 frames, binary alpha. |
| 4 | Outline | 7 | Closure 72 to 85%: C3 edges on every frame (43 to 70 px) and unlined T spray. Tilted outlines step in mixed runs; up to 46 single Ink steps (topple 7). |
| 5 | Cleanliness | 7.5 | No eight-way orphans to speak of (0 to 2), but the contact spray in topple 5 to 7 is upright teal blocks rather than shaped splashes, and the singles in 7 run above the set's worst. |
| 6 | Light and form | 8 | Top key kept through the rotation, stone in N5 to N7 with C shadows, flutes keep a C2 line. |
| 7 | Value in context | 7 | Body:bg 2.97 and 42% at 3:1 by design (stays under the boss), but the N2 and N3 lectern vanishes on the dark basin, including in the held wreck that is meant to break the water line. |
| 8 | Style and set | 8 | Matches arena_bell's cistern stone and line weight. |
| 9 | Animation | 8 | 11 frames, 850 ms; crack, tip, 60 ms contact, break-up, mid-fall, sink is a clear sequence. Idle 4 x 160 is slightly off the 150 ms enemy baseline (within 20%), its change of 1% a frame is a quiet drip, appropriate for a set piece. |
| 10 | Originality | 8.5 | The open hymnal on the sunk wreck tells the Choirmaster's story. |

**Overall 7.85. Does not ship (no criterion below 6, but under 8.0).**

Ranked fixes:
1. Redraw the contact spray (topple 5 to 7) as rounded crowns and 2 px drops with a C6 crest and a T2 or Ink base, like the cask_fall crown, instead of upright teal blocks. Lifts 5 and 9.
2. Give the drowned lectern a visible lit edge on the dark water: its N6 top edge running the full 24 px of the wedge, and a C4 face row, so it reads in frames 8 to 10 and in the basin capture. Lifts 7.
3. Clean the tilted outline in topple 6 and 7 to consistent 1-2-3 runs (46 single Ink steps in frame 7) and close the C3 edge where it is not the floor contact row. Lifts 4.
