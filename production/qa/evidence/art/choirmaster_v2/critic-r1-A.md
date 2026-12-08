# Drowned Choirmaster v2: critic r1, lane A

Art-director lens. Rubric: art bible Appendix A, with sections 4, 5.1, 5.3 to 5.5 and 8.2.
Inputs examined: all 17 strips in `assets/art/sprites/drowned_choirmaster/` (cropped and zoomed to 3x and 5x), `sprite.json`, `keyframes_1x_act2.png`, `metrics.md`, and idle frame 0 of the shipped Cellar Warden and Croupier's Champion at the same scale for calibration. The GIFs were not opened; motion was judged frame by frame from the strips.

## Verdict

**Overall 6.8. Does not ship** (the bar is 8.0, no criterion below 6). Version 2 fixes what version 1 was measured on: contrast (80 to 86% of edge pixels at 3:1, against 56%), tell pose change (45 to 47%, against 23%), and a real glint. But the drawing and the motion are still below the house standard. At 1x he stands still, then flashes white, then waves a stick while the body stays put. The owner's "art and animation" complaint still stands for the animation.

## Scores

| # | Criterion | Score | Why |
|:-|:-|:-:|:-|
| 1 | Palette discipline | 7 | 0 off-palette pixels, binary alpha, one ramp (T), warm pixels limited to the F3 eyes and F3/F6 glint as 4.4 asks. Against: every hazard the boss throws (the baton-wave crest, the crescendo splash cone, the undertow geysers) is plain T/C6 with a Candle base and **no Ember red F3 rim**, which 4.3 requires on any enemy projectile or hazard. F3 counts on the attack strips are 4 px a frame, all of it the eyes. T does nearly every cloth job, so cope, sleeves and hood read as one material. |
| 2 | Silhouette and readability | 7 | The cone of the cope with the fan of organ pipes is a strong dominant trait and reads at 1x and 50%. Against: the special-move tells share one skeleton (left arm out, right arm up with the baton). `windup_baton_wave` f3 and `windup_crescendo_slam` f3 differ only in the baton angle; `windup_undertow` f3 and `windup_summon_wisps` f3 have the same body pose and differ only in their effects. Idle and move are indistinguishable as silhouettes. |
| 3 | Scale, grid and technical fit | 6 | Naming, anchor convention and alpha are correct. The cell is 352 x 256 where 5.1 specifies 320 x 224 for this group and both sibling bosses use 320 x 224, and nothing in the bible authorises the bigger cell. Height: idle bbox is 175 px including the 5 rows of floor ripple, so the figure is about 170 px against the 176 spec (within 6, not exact). |
| 4 | Outline and line quality | 7 | Clean 1 px Ink outer line, no doubled corners on the pipes or hood. Interior lines are selective (darker T, not Ink). Against: the long fold lines on the cope are dead-straight 1 px verticals that describe no drape, and the sleeve curves step unevenly at the elbow and cuff. |
| 5 | Pixel cleanliness | 7 | No AI artefacts, no noise fields. Against: single-pixel clusters break the 2 px minimum of 5.4: the column of 1 px light studs down the cope's front edge, the 1 px drips under the left cuff and baton hand, isolated 1 to 2 px moss specks on the lower cope, and 1 px sparkles on the waterline. |
| 6 | Light, form and material | 6 | Top key is present (hood and shoulders lightest, hem darkest), but the cope is mostly two flat tones per panel. The inner robe is stacked horizontal bands with wavy borders (C3/C2/C1), which reads as banding rather than form. Sleeves are uniform-width tubes lit on both edges (pillow rim). The pipes are two flat greys with a teal lip, with no metal highlight, so they do not read as metal. The face is one flat Bone plane. Two materials really read (cloth, skin); the Warden carries four. |
| 7 | Value hierarchy in context | 7 | It now separates from the Act 2 wall: body 3.5 to 3.65:1, edge median 7 to 11. The pale face and pipes pull the eye first, which is right. Against: the 10th-percentile edge ratio is 1.81, so about a fifth of the outline (the shadow side of the cope against the dark teal floor and portcullis) merges, and a teal boss on a teal room still competes for hue. |
| 8 | Style and set consistency | 7 | Same rig family, outline rule and detail density as the Champion. It is denser than both siblings, and a 352 cell makes him visibly bigger than the bible's boss row intends. The sausage arms read the same as the Champion's, which is consistent but also the weakest shared trait. |
| 9 | Animation | 6 | Counts and timings fit 5.5 (boss idle 8 at 120; every special tell 620 to 1220 ms, over the 500 minimum; 2-frame Candle flash; hurt 2 at 80). The idle_p3 strip runs at 100 ms rather than 120 (a deliberate phase change, but off spec). Quality is the problem. **Idle**: the only motion is a 1 px bob and the ripples; the cope does not sway and the pipes do not move. **Move**: frames 1 and 4 change by only 13 to 14% (near-duplicates). It is a glide with no step, lean or trailing hem. **Attacks**: on all three, f1 to f3 are the idle body with the arm lowered. No crouch, lunge or cope flare. The smear crescent is the same shape in `attack_baton_wave` f0 and `attack_crescendo_slam` f0. **Hurt**: barely departs from idle. **Death**: the pose freezes from f4, and the figure is clipped by the waterline like a lift going down. |
| 10 | Originality and world fit | 8 | A drowned conductor with an organ-pipe crown, moss-draped hood, baton and a rune circle of sung marks (notes, rest, fermata, bell) belongs to Act 2 and adds story. Risks: at 1x the black eye band with red pupils reads as **sunglasses**, and the narrow grey pipes with a dark tip read as syringes or test tubes more than organ pipes. |

Mean: (7 + 7 + 6 + 7 + 7 + 6 + 7 + 7 + 6 + 8) / 10 = **6.8**. Criteria 3, 6 and 9 sit exactly on the 6 floor.

## The three biggest problems, ranked, with fixes

### 1. The body does not act: idle, move, attacks, hurt and death are a static figure with a moving arm (criterion 9, also 2)

- **Idle (`idle`, `idle_p1`, 8 frames):** make the cope breathe. Push the hem flare out 2 px on frames 2 to 3 and pull it in 2 px on frames 6 to 7. Delay the hem by one frame from the shoulders so it reads as follow-through. Rock the pipe fan as a group: plus 1 px outward on frames 1 to 3, back on 5 to 7, outer pipes leading. Lift and drop the baton tip 3 to 4 px across the loop, as if beating time, so the idle tells you who he is.
- **Move (6 frames):** replace the two near-duplicate frames (f1 and f4, 13 to 14% change). Lean the upper body 3 to 4 px forward in the travel direction. Trail the hem 4 to 6 px behind with a one-frame lag, and add a wake: a V of 2 px ripple clusters behind him on the waterline.
- **Attacks (`attack`, `attack_baton_wave`, `attack_crescendo_slam`, f1 to f3):** commit the whole body. On crescendo slam f1, drop the shoulders and hood 6 to 8 px, squash the cope wider by 6 px a side, tip the pipe fan forward, and spread the splash across the full hem width, not a 20 px cone at the baton tip. Settle back over f2 to f3. On baton wave f1, twist the torso with the stroke (the front edge of the cope travels 4 to 6 px with it) and lean the hood into the throw.
- **Hurt (2 frames):** knock him back. Hood and pipes rock 4 to 6 px away from the hit on f0, the cope hem lags on f1, and the baton arm flies up.
- **Death (10 frames):** stop sinking him like a lift. On f2 to f5 the body has to break: the pipe crown splays and pipes drop off one by one, the hood falls back, and the arms go up. Then the sinking cope spreads out flat on the water (it is cloth and should float and fan) while the body goes under. Keep the bubbles of f8 to f9.

### 2. The four special tells and the two attack smears are one pose with different props (criteria 2 and 9)

The tell timings are correct, but a player has to read which move is coming from the silhouette, and here only the effects differ.
- `windup_baton_wave` f3: a sideways cock instead of an overhead pose. Baton arm drawn back across the body to the far shoulder, torso twisted, cope swept to one side.
- `windup_crescendo_slam` f3: both arms straight up with the baton held two-handed overhead, risen 10 to 12 px, cope hanging long and narrow (tall spike).
- `windup_undertow` f3: arms down and spread low with palms to the water, body crouched 6 to 8 px, cope hem spread wide and flat (low wide wedge).
- `windup_summon_wisps` f3: one hand raised palm up at chest height, the other cupped near the mouth as if singing a note, hood tipped back (head and chest lead).
- `windup_final_verse` keeps the full arms-wide pose and the rune circle; it is the only one that should own that shape.
- Smears: draw the baton-wave smear as a flat horizontal sweep at chest height, and keep the crescent only for the overhead crescendo.

Target: tell-to-tell silhouette difference of at least 30% between any two special tells, measured the way metrics.md measures idle-to-tell.

### 3. Thin form and missing hazard semantics: flat two-tone cloth, pillow sleeves, unreadable pipes, no F3 on hazards (criteria 1, 6, 5)

- **Hazards (4.3):** give every hazard an Ember red F3 rim and a jagged edge. That covers the baton-wave crest (`attack_baton_wave` f1 to f3: replace the smooth curl with 3 to 4 serrated tips, rim F3 along the leading edge), the crescendo splash and the undertow geysers (F3 tick marks at their base, as ground telegraphs are). Right now a player cannot tell his water from the room's water.
- **Cope:** replace the ruler-straight 1 px fold lines with 3 to 4 curved folds per side that start at the shoulder and widen to the hem. Give each panel a third tone (T3 under folds, T5 on the lit ridge). Break up the banded inner robe: one diagonal shadow from the cope's overlap instead of horizontal stripes.
- **Sleeves:** light the top edge only (T5) and shade the underside T2 with no rim, per the top-key rule. Taper the sleeves from elbow to cuff by 2 to 3 px so they stop being tubes.
- **Pipes:** these are organ pipes. Give each one a metal ramp (N5 body, N6 lit side, N7 one-pixel-wide highlight run of at least 2 px, N3 shadow side), a cut mouth (the flat lip with the notch) about a third of the way up, and staggered lengths: longest in the centre, shortest at the ends. That should end the syringe read.
- **Eyes:** remove the black band joining them. Put two 2 x 1 F3 pupils in N2 sockets with Bone between them, and the sunglasses read goes.
- **Cleanliness:** merge the 1 px studs on the cope front into 2 x 2 clasps every 12 px or delete them, and delete the single moss specks and lone drip pixels.
- **Technical:** either redraw into 320 x 224 (anchor 160, 223) or get the bible amended to name a 352 x 256 cell for this boss, then bring the standing figure to 176 px, excluding ripples.

## What already works

- The concept and silhouette: hooded conductor, organ-pipe crown, cope widening into the water. It is the most memorable of the three act bosses at 1x.
- Contrast is fixed: 80 to 86% of edge pixels at 3:1 against 56% in version 1, and the pale face pulls the eye first in the Act 2 composite.
- Tell grammar matches the house: 2-frame Candle flash, a held pose of at least 500 ms on every special, an 8-ray F3/F6 glint (40 to 59 px) that is visible at 1x, and the rise off the water on held tells.
- Phase identity: `idle_p3` with the hover and the sung-mark rune halo, plus `windup_final_verse` with the full circle, gives the last phase a distinct look without text.
- Palette and pixel hygiene: zero off-palette pixels, binary alpha, a single accent ramp, warm colour only where 4.4 allows it.
- The intro (rising out of the water) and the bubbles at the end of death are good ideas worth keeping in the rework.
