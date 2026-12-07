# Drowned Choirmaster v2: metrics

Round 5. Observations from `assets/art/_wip/choirmaster_v2/build.py`, not verdicts. Cell 320 x 224, anchor (160, 223).

## Palette and alpha

- Off-palette colours (master 32 plus Drowned Teal T): **0** across 96 frames.
- Pixels with alpha other than 0 or 255: **0**.
- Accent ramps used: ['T'] (one allowed).
- Colours used (21): C1, C2, C3, C4, C5, C6, F3, F6, N1, N2, N4, N5, N6, N7, N8, T1, T2, T3, T4, T5, T6.
- Warm colours present: F3, F6 (eyes F3 per art bible 5.3, glint F3/F6 per 4.3).

## Height

Figure height is measured on the loop frames redrawn without the floor ripples (the hem bottom row to the top of the centre pipe). Bounding height includes the ripples and, in idle_p3, the hover and halo.

- idle_p1: figure heights 175 175 174 172 172 173 174 175 (frame 0 rows 49 to 223); bounding heights 175 176 176 177 177 176 175 175.
- idle: figure heights 175 176 176 172 173 173 174 175 (frame 0 rows 48 to 222); bounding heights 176 177 177 177 176 175 174 175.
- idle_p3: figure heights 190 189 187 185 183 184 186 189 (frame 0 rows 30 to 219); bounding heights 194 197 198 197 194 192 190 192.

Opaque pixels on the top, left or right border of the 320 x 224 cell (clipped effects): **none** in any frame.

## Tell pose change (silhouette, idle against the held tell frame)

Share of pixels in the union of the two silhouettes that are in only one of them (effects included).

| Tell | Compared with | Change | Glint pixels (F3 + F6) on the held frame | Total ms |
|:-|:-|-:|-:|-:|
| windup | idle f0 | 38.9% | 72 | 620 |
| windup_baton_wave | idle_p1 f0 | 35.8% | 72 | 700 |
| windup_summon_wisps | idle_p1 f0 | 39.2% | 72 | 660 |
| windup_undertow | idle_p1 f0 | 40.3% | 512 | 1000 |
| windup_crescendo_slam | idle f0 | 36.4% | 70 | 820 |
| windup_final_verse | idle_p3 f0 | 47.0% | 92 | 1220 |

Version 1 measured 23% (critic-acts23-r1-B.md); round 1 45 to 47%; the shipped Warden 49%.

## Silhouette difference between special tells (held frames)

Same measure, held tell frame against held tell frame, both on the same anchor. Lead target: 30% or more for every pair.

| | baton_wave | crescendo_slam | undertow | summon_wisps | final_verse |
|:-|-:|-:|-:|-:|-:|
| baton_wave |  | 43.6% | 45.5% | 41.5% | 51.5% |
| crescendo_slam | 43.6% |  | 44.5% | 36.8% | 35.6% |
| undertow | 45.5% | 44.5% |  | 56.2% | 52.5% |
| summon_wisps | 41.5% | 36.8% | 56.2% |  | 48.4% |
| final_verse | 51.5% | 35.6% | 52.5% | 48.4% |  |

Lowest pair: **35.6%**.

## Outline change per step (shape residual)

Critic B's measure: share of the silhouette union that differs between consecutive frames once the best whole-figure shift of up to 4 px is removed, so a rigid bob scores near 0. Loops include last to first. Lead target for the idles: 8 to 12% per step.

| Animation | Per step (%) | Mean |
|:-|:-|-:|
| idle_p1 | 9.3 10.7 8.1 11.1 10.2 10.0 9.2 8.2 | 9.6 |
| idle | 10.7 8.4 9.3 8.8 8.3 8.3 10.0 9.3 | 9.1 |
| idle_p3 | 9.6 10.1 9.5 10.8 11.2 9.5 9.2 8.9 | 9.9 |
| move | 13.4 10.8 13.7 10.9 9.7 12.2 | 11.8 |
| attack | 32.4 21.3 37.5 | 30.4 |
| attack_baton_wave | 30.3 31.3 33.6 | 31.7 |
| attack_crescendo_slam | 47.1 18.0 19.1 | 28.1 |
| hurt | 24.7 | 24.7 |
| death | 35.8 29.8 29.1 40.2 45.1 42.2 31.6 43.1 34.5 | 36.8 |

## Attack body change (effects removed)

Each attack frame redrawn without its smear, hazard, ripples and glint, so only the body is measured. Shape residual as above (best shift of up to 4 px removed). Target: above 20% across frames 1 to 3.

| Attack | f0 to f1 | f1 to f2 | f2 to f3 | f1 to f3 | f1 against idle f0 |
|:-|-:|-:|-:|-:|-:|
| attack | 28.6% | 22.0% | 38.4% | 26.1% | 24.3% |
| attack_baton_wave | 22.2% | 25.0% | 29.5% | 24.1% | 26.9% |
| attack_crescendo_slam | 43.4% | 20.1% | 19.1% | 25.0% | 30.4% |

## Isolated pixels per strip

Opaque pixels with no same-colour 4-neighbour, as a share of opaque pixels (critic B's measure, Ink outline included). The shipped Cellar Warden idle measures 0.76%, the Croupier's Champion idle 2.24%. Target: 1.0% or under per strip.

| Strip | Isolated, all colours | Isolated, Ink excluded |
|:-|-:|-:|
| idle_p1 | 0.50% | 0.04% |
| idle | 0.71% | 0.02% |
| idle_p3 | 1.14% | 0.04% |
| move | 0.72% | 0.02% |
| windup | 0.69% | 0.01% |
| attack | 0.88% | 0.13% |
| windup_baton_wave | 0.66% | 0.02% |
| attack_baton_wave | 0.81% | 0.12% |
| windup_crescendo_slam | 0.54% | 0.01% |
| attack_crescendo_slam | 1.04% | 0.16% |
| windup_undertow | 0.94% | 0.06% |
| windup_summon_wisps | 0.78% | 0.02% |
| windup_final_verse | 0.97% | 0.04% |
| phase_shift | 0.72% | 0.02% |
| intro | 0.88% | 0.03% |
| hurt | 0.74% | 0.01% |
| death | 0.87% | 0.01% |

## Per-frame pixel change

Percentage of pixels in the union of two consecutive frames that differ (loops include last to first). 0 to 5% would be a duplicated frame. Death also lists the changed pixel count per step.

| Animation | Frames | frame_ms | Changes (%) |
|:-|-:|:-|:-|
| idle_p1 | 8 | 120,120,120,120,120,120,120,120 | 32.1 31.2 34.2 29.9 35.5 30.0 36.1 24.5 |
| idle | 8 | 120,120,120,120,120,120,120,120 | 36.2 32.4 32.9 33.0 34.4 35.5 30.4 30.2 |
| idle_p3 | 8 | 120,120,120,120,120,120,120,120 | 38.7 35.9 29.9 36.9 42.2 34.9 30.0 36.2 |
| move | 6 | 100,100,100,100,100,100 | 52.5 52.7 50.1 53.5 47.6 48.0 |
| windup | 4 | 60,120,140,300 | 19.7 97.7 63.4 |
| attack | 4 | 70,70,80,80 | 76.7 77.0 86.2 |
| windup_baton_wave | 4 | 80,120,180,320 | 25.3 99.0 78.3 |
| attack_baton_wave | 4 | 60,80,80,80 | 79.7 69.2 81.3 |
| windup_crescendo_slam | 4 | 80,120,200,420 | 25.6 99.0 57.4 |
| attack_crescendo_slam | 4 | 60,80,80,80 | 85.8 63.3 76.1 |
| windup_undertow | 4 | 80,140,260,520 | 18.9 98.3 60.1 |
| windup_summon_wisps | 4 | 80,120,160,300 | 25.2 98.4 68.6 |
| windup_final_verse | 6 | 80,120,200,240,260,320 | 22.5 98.1 38.3 70.2 63.1 |
| phase_shift | 8 | 120,160,200,220,220,220,200,160 | 60.4 76.0 59.3 42.2 31.5 61.6 67.3 |
| intro | 8 | 200,160,140,140,140,160,200,300 | 95.1 92.3 88.3 81.3 77.1 46.3 38.1 |
| hurt | 2 | 80,80 | 67.0 |
| death | 10 | 100,100,100,100,100,100,100,100,100,400 | 77.6 69.6 74.8 84.8 83.7 82.5 69.7 77.8 46.7 |

Death changed pixels per step: 12389, 9911, 9126, 8448, 5454, 3333, 2129, 2242, 1099.

## Contrast against the Act 2 background

Method as critic-acts23-r1-B.md: the frame stands with its feet on the floor line (row 328) of far + mid at stage x 160, 320 and 480. Edge pixels are the first non-Ink pixels inside the outer Ink outline; each is compared with the background pixel behind it (WCAG ratio).

| Frame | Edge pixels at 3:1 or better (x 160 / 320 / 480) | Median edge ratio | 10th percentile | Body median L | Body vs background |
|:-|:-|-:|-:|-:|-:|
| idle_p1 f0 | 93% / 93% / 93% | 11.81 | 5.70 | 0.122 | 3.11:1 |
| idle f0 | 94% / 94% / 94% | 8.17 | 5.62 | 0.122 | 3.11:1 |
| idle_p3 f0 | 93% / 93% / 93% | 11.44 | 3.27 | 0.122 | 3.11:1 |
| move f0 | 94% / 94% / 94% | 8.17 | 5.84 | 0.122 | 3.11:1 |
| windup_final_verse f5 | 90% / 87% / 89% | 11.44 | 3.03 | 0.152 | 3.46:1 |
| version 1 idle f0 | 56% / 53% / 57% | 3.72 | 1.40 | 0.066 | 2.10:1 |

## Boss rim thickness (4.6.3)

Every T6 pixel in the top 60 rows of the figure (pipes, hood, shoulders) whose pixel above is not T6 starts a top edge; the table gives the T6 run down from it. Edges against open air and against the pipes behind both count. Side edges are not in this count.

| Frame | Top edges | T6 run 2 px or more | Median run |
|:-|-:|-:|-:|
| idle_p1 f0 | 139 | 94% | 2 |
| idle f0 | 51 | 98% | 2 |
| idle_p3 f0 | 111 | 91% | 2 |

## Hem contact with the water (round 5)

Each frame is redrawn without its water (figure only) to find the hem: every column whose lowest figure pixel lies in the figure's bottom 12 rows is a hem column. Gap = transparent rows between that pixel and the water below it in the shipped frame. Target: 0 in every column of idle, idle_p1 and move.

| Animation | Hem columns per frame | Columns with a gap | Largest gap (px) |
|:-|:-|-:|-:|
| idle_p1 | 104 104 110 114 114 114 110 104 | 0 | 0 |
| idle | 80 90 99 124 125 124 115 104 | 0 | 0 |
| move | 109 109 115 109 109 115 | 0 | 0 |

## Outer rim down the cope's sides (round 5, 4.6.3)

Rows 140 to 200 of the cell (elbow to hem): the first non-Ink pixel inside the outer Ink outline on the left and on the right edge of the figure. Share of rows where it is T6.

Rows where the edge is not T6 are listed by what stands there instead: bone (a hand or the baton passing the edge) or T5 (the bounce light on a sleeve's underside).

| Frame | Left edge T6 | Right edge T6 | Other rows (left / right) |
|:-|-:|-:|:-|
| idle_p1 f0 | 100% | 100% | none / none |
| idle f0 | 90% | 70% | T5 6 / bone 17, open 1 |
| move f0 | 80% | 34% | bone 12 / T5 3, bone 36, open 1 |
| idle f4 | 89% | 67% | T5 7 / T2 1, bone 18, open 1 |

## Notes for the critics

- Sources: `assets/art/_wip/choirmaster_v2/cm.py` (figure and effects), `anims.py` (poses and timings), `build.py`
  (strips, sprite.json, this file). They import the shared acts23 `pix.py` and `enemies/rig.py` unchanged.
  `v1_reference/` holds the version 1 strips, `r1_reference/` the round 1 strips and sprite.json.
- Cell 320 x 224, anchor (160, 223), art bible 5.1. Poses are drawn on a 352 x 256 working grid and cropped by
  (16, 32). Round 5 stands the figure 2 px lower so the hem reaches the water; figure height is unchanged.
- Materials (5.4), four in all, each 3 tones plus a highlight under the top key (4.6.2): teal cope (sleeves, hood,
  lining, bands and weed hair belong to it), linen alb (N4 shadow, N5 body, N6 lit chest and fold lips, N7
  highlight), bone (mask, hands, baton), steel pipes on the C ramp. Mid values: bone N7, linen N5, pipes C4.
- Round 5 sleeves (critic A fix 1): each sleeve is an upper arm tapering from the shoulder into the elbow, a cloth
  point that breaks the outline on the outer side of the elbow, a narrow forearm, and a bell cuff that opens to
  about 2.5 times the forearm's width at the wrist (a heavy lower lip droops when the forearm is level). The base
  is flat T4; a T3 band and then a T2 band run along each part's hanging side, and the T1 cuff mouth shows where
  the hand comes out. The sleeve's underside edge pixel takes T5, light bounced up off the water, instead of the
  T6 rim, so the underside reads as shadow and still stands off the room (4.5).
- Round 5 hands: the fist round the baton is a knuckled bone block (three knuckle bumps along its top) and the
  open hand is a palm with three chunky 2 to 3 px fingers fanned so Ink shows between their tips, plus a thumb.
  Both are flat N7 with an N6 shadow side (the side facing down) and 2 px N8 highlights on the knuckles.
- Round 5 cloth (critic A fix 2): the linen is flat N5; the per-column tone steps that made parallel vertical
  N4/N5 strips in the lower third are gone. Below the knee the centre fold splits into one broad N4 wedge that
  sweeps to the left drip (with a short N6 lit lip) and one short narrow wedge low on the right, both widening to
  the hem. Cope folds now range from a 9 px trough to a 2 px pleat, and only the broad folds carry a T5 ridge.
  The collar and lining open in a short V under the chin, where the linen takes the chin's N4 cast shadow. The
  soft N8 patch beside the eye is replaced by one 2 px N8 cheekbone highlight on N7 and a 2 px nose ridge.
- Round 5 water (critic B fix 1): he wades in a shallow T3 pool whose top passes behind the hem and whose T4 front
  lip curves under it, with T4 foam where the hem's points dip; the hem contact table above shows no gap in any
  hem column of idle, idle_p1 or move. The hem's underside is not lit: its edge pixel is T4, the cope's body
  tone, and the C6 foam band and foam clusters are gone. Ripple rings are 1.7 px so they stay unbroken lines.
  When he hovers (idle_p3, tells) the pool stays on the water and the gap under the hem is meant.
- Rim (4.6.3): T6 is 2 px thick on top- and side-facing cloth edges above the shoulder line; round 5 adds a 1 px
  T6 outer rim down both side edges of the cope from the shoulder line to the hem (critic B fix 2, table above).
- Round 5 motion (critic A fix 3, critic B fix 3): the plain idle's baton hand beats two beats to the bar, a 3 px
  downbeat and rebound one frame behind the breath, and the baton tip swings 9 to 12 degrees a frame behind the
  hand. Tells move the cope: summon wisps draws it in tight, crescendo slam sweeps it out to the strike side,
  final verse flares it wide; the lowest pair between special tells rises from 32.3% to the value above. The
  crescendo slam's cope swings through the blow between impact and overshoot (f1 to f2 body change in the attack
  table).
- Tells (4.3): the full Candle flash covers f0 and f1 of every tell; the 2 to 4 px counter-move happens on f1
  under the flash; f2 rises into the pose; f3 holds it with the Ember glint. Tell totals are unchanged.
- Attacks (5.5): every frame 60 to 80 ms; round 5 brings the last (recovery) frame from 100 ms to 80 ms. Totals:
  attack 300 ms, baton wave 300 ms, crescendo slam 300 ms. Smears carry the Ember F3 rim inside their Ink ring.
- Hazards drawn into the sprite (baton-wave crest, crescendo splash crown, undertow geysers) have a jagged edge, an
  Ember F3 rim inside the Ink ring and F3 tick marks on the waterline (4.3). The splash when the dropped baton lands
  in death is room water and carries no red.
- The rune circle and halo use sung marks (notes, a rest, a fermata, a bell), not letters, with 2 px strokes.
- Cleanliness: effect fragments under 4 px grow to 2 x 2 clusters; ripple fragments under 8 px beside the figure
  are dropped; a last pass recolours any non-Ink pixel with no same-colour 4-neighbour. Fold wedges start at least
  2 px wide so they no longer break into 1 px dashes.
- Death f6 in the Act 2 composite: the dark-then-teal block behind the sinking figure is the base of the
  background portcullis, not the sprite.

