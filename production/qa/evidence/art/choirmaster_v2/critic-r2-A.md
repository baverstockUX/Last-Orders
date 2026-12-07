# Drowned Choirmaster v2, round 2: critic A

Art-director lens. Scored against `design/art/art-bible.md` Appendix A, with sections 4, 5.1, 5.3 to 5.5 and 8.2.
Judged on what is on disk now (17 strips in `assets/art/sprites/drowned_choirmaster/`, `sprite.json`, the
evidence in this folder), not on how far it has come since round 1. Calibrated against the shipped
`cellar_warden` and `croupiers_champion` strips. I looked at the frames myself: idle f0 at 4x, every idle frame,
every tell and attack, move, hurt, death, and the Act 2 keyframe composite.

## 1. Overall

**Overall 7.5. Does not ship** (bar 8.0 with no criterion below 6; palette check passed; no criterion below 6).

The technical faults are fixed: the cell is 320 x 224 with the anchor at (160, 223), the height sits on the 176
spec, hazards carry the Ember F3 rim and jagged edge, and the figure reads in the Act 2 room. Several pieces of
animation are now good: the Final Verse tell (arms spread, halo of sung marks drawing on over six frames) is the
best boss tell in the game, the idle has real conducting in it, and the death (a slump, the baton dropped, the
pipes toppling, the water closing) tells a story. What holds it under 8 is the same thing the owner asked about:
the attacks do not commit the body, the move is still a glide, and the drawing of the arms and cloth is a level
below the figure's design.

## 2. Scores

| # | Criterion | Score | Why |
|:-|:-|:-:|:-|
| 1 | Palette discipline | 8 | 0 off-palette, binary alpha, one ramp (T). Warm pixels only on the F3 eyes and the F3/F6 glint, as 4.4 asks for Act 2. Hazards (baton-wave crest, crescendo splash crown, undertow geysers) now carry the F3 rim and tick marks per 4.3. Against: cope (T) and inner robe (C) are both blue-green, so one hue family still does almost every cloth job. |
| 2 | Silhouette and readability | 8 | The organ-pipe fan behind the hood is a strong dominant trait at 1x and at 50%. Held tells are now different skeletons: baton across the body (Baton Wave), arm straight up (Crescendo Slam), baton low and geysers (Undertow), arm out with wisps (Summon), arms spread in the halo (Final Verse); lowest pair 32.9%. Against: idle and move share one silhouette; the lower two thirds is the same trapezoid in nearly every non-death frame. |
| 3 | Scale, grid and technical fit | 8 | 320 x 224 cell, anchor (160, 223), as 5.1 and both siblings. idle_p1 figure 175 to 178 px against 176. Naming correct, nothing clipped on the cell border. The plain idle breathes down to 171 px, a 6 px drop that is larger than a breath and reads as a sag. |
| 4 | Outline and line quality | 7 | Clean 1 px Ink outer line, no doubled corners on pipes or hood, selective interior lines. Against: cope folds are long dead-straight diagonals that do not break at the knee or the hem, so they describe no drape; the arms are drawn with two parallel edges from shoulder to wrist; the hem is a regular saw-tooth repeated round the whole base. |
| 5 | Pixel cleanliness | 7 | No AI artefacts, no noise. Against: the floor ripple and move wake are runs of 1 px dashes; the 1 px studs along the cope's front edge and the 1 px drips under the hands remain; kelp ends taper to single pixels. Not a senior hand yet on the cluster level. |
| 6 | Light, form and material | 7 | Top key consistent (hood, shoulders and pipe caps lit, hem darkest); pipes now read as hollow metal with mouths. Against: sleeves are constant-width tubes lit flat along the top, with no elbow, no cuff weight, no fold; the face is one flat Bone plane with no shadow from the hood brow, which is what makes it read as a mask; cope and robe are the same flat wet cloth. Two materials read clearly (cloth, metal); the Warden sells four. |
| 7 | Value hierarchy in context | 8 | 93 to 96% of edge pixels at 3:1 or better in the room, body 3.06 to 3.46:1. In the keyframe composite the pale mask and pipes take the eye first, which is right, and the portcullis gives him a dark backing. A teal boss in a teal room still leans on the outline to separate. |
| 8 | Style and set consistency | 7 | Same flat-cel hand, outline rule and scale logic as the Warden and Champion, now on the same cell. Against: he is visibly more detailed than both siblings (cope striping, kelp, rune halos), and 17 strips against their 6, so he looks like the start of a richer set rather than a member of this one. |
| 9 | Animation | 7 | Counts and timings meet 5.5 (idle 8 x 120 for p1 and p2, move 6 x 100, hurt 2 x 80, every special tell over 500 ms, one smear frame per attack). Tells now have a real counter-move on f1 and a rise on f2; Final Verse, Summon and the death are 8 to 9 quality. Against: (a) on all three attacks f1 to f3 are the idle body with the arm moved; no crouch, no lunge, no cope flare, and the Crescendo Slam body does not drop when the splash hits; (b) the generic attack and Crescendo Slam use the same crescent smear; (c) the move is six near-identical frames of the same standing pose sliding over a wake, with only the baton arm swinging; (d) hurt is two arm poses on an unchanged body; (e) idle_p3 runs at 100 ms, off the boss 120 ms row with no amendment. |
| 10 | Originality and world fit | 8 | A drowned choirmaster with an organ-pipe crown, kelp-hung cope, baton and sung-mark runes (no letters) belongs to Act 2 and adds story, and the death (pipes left standing in the water) is a strong final image. No IP resemblance found. The face still reads as a mask rather than a drowned man; that may be intended, but it costs expression. |

Mean: (8 + 8 + 8 + 7 + 7 + 7 + 8 + 7 + 7 + 8) / 10 = **7.5**.

## 3. Top three fixes (concrete)

### Fix 1: make the attacks commit the whole body (criterion 9, also 2)

- `attack_crescendo_slam`: f0 (smear) raise the whole figure 3 to 4 px and pull the pipes up with it; f1 (impact)
  drop the torso and hood 6 to 8 px, pitch the head forward, flare the cope hem out 8 to 12 px each side and let
  the pipes jolt 3 px down; f2 hold low with the cope still spread; f3 recover half-way, cope edges trailing 1 frame
  behind the torso. The splash crown should sit under a body that has visibly landed on it.
- `attack_baton_wave`: f0 twist the shoulders and hood 4 to 6 px toward the sweep; f1 lean the whole figure 3 to
  4 px into the wave with the far sleeve swinging across; f2 to f3 the cope swings back past centre (overshoot)
  before settling.
- `attack`: give it its own smear. Generic: a short diagonal wedge from shoulder to hip; Baton Wave: a flat
  horizontal arc (already close); Crescendo Slam: a vertical downward wedge ending in the floor. Today the generic
  and slam crescents are the same shape.
- Target: f1 to f3 shape residual above 20% on every attack, from the body, not the effect.

### Fix 2: redraw the move as a wading step, not a glide (criterion 9)

- Pitch the whole figure 2 to 3 px forward in the direction of travel on every frame.
- Add a 2 px dip and rise across the cycle (low on f0 and f3, high on f1 to f2 and f4 to f5), the two wading steps.
- Trail the cope hem 3 to 6 px behind the body with a one-frame lag, and pass a bulge along the hem from front to
  back, so the water drags the cloth.
- Swing the off-hand against the baton hand, and let the kelp and pipes lag the head by one frame.
- Target: per-step shape residual 12% or more on every step (now 7.3 to 12.2, with three steps under 8).

### Fix 3: draw the arms, face and cloth as forms (criteria 4, 6, 5)

- Sleeves: taper from shoulder, break at the elbow with a 2 to 3 px fold, and widen into a heavy bell cuff 4 to 6
  px wider than the forearm that hangs below the wrist and lags the hand by a frame. Light the top plane only,
  shadow the underside (4.6 rule 1), no rim on the lower edge.
- Face: a 3 to 4 px band of T2 or N3 shadow under the hood brow across the eyes, and one darker step down the
  shadow side of the jaw, so the face sits inside the hood rather than on it.
- Cope: break each long fold line at the knee and curve it into the hem; vary the hem into 3 or 4 uneven dripping
  points instead of a regular saw-tooth; move the inner robe one value step darker or onto the neutral ramp (N3 to
  N5) so cope and robe are two materials. Merge the 1 px studs, drips and ripple dashes into 2 px clusters or
  remove them.

## 4. Smaller notes

- `hurt`: push it: hood thrown back 4 px, the whole figure knocked 3 to 4 px away from the hit, cope lifting on the
  near side. Two arm poses on an unchanged body do not read as a hit on a 176 px boss.
- `idle`: limit the breath to 2 to 3 px of height; 171 to 177 reads as sagging.
- `idle_p3` at 100 ms: either move it to 120 ms or record the phase-3 tempo as an amendment to 5.5.
- `windup_*` f0 is a full Candle silhouette on one frame; that meets 4.3, but check it in motion at 60 to 80 ms
  that the flash does not hide the first drawn pose of the counter-move.
- `death` f6 in the Act 2 composite shows a dark upright block where the pipes stand in shadow; check it reads as
  pipes and not as a hole in the portcullis.

## 5. What already meets the bar

- Final Verse tell, Summon Wisps tell, the death and the phase shift: clear story, distinct silhouettes, good timing.
- Technical fit (cell, anchor, height, alpha, palette, hazard rims) and in-room contrast.
