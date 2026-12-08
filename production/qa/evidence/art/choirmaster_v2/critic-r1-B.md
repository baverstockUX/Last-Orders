# Art critic verdict: The Drowned Choirmaster v2, round 1, critic B

Lens: technical artist and animation. Rubric: art bible Appendix A, with sections 4, 5.1, 5.4, 5.5 and 8.2. Calibrated against the shipped Cellar Warden and Croupier's Champion, and against version 1 (6.8 in `critic-acts23-r1-B.md`).

## 1. Overall

**Overall: 7.3. Does not ship** (bar 8.0, no criterion below 6, palette check passed). No criterion is below 6.

Version 2 is a real step up: the value problem that sank version 1 is fixed, the tells are now as big as the Warden's, every special move has its own tell at the GDD's length, and the figure is drawn in a confident, cohesive hand. What holds it under 8 is the thing the owner asked for: the animation is mostly rigid. The robe, hem, kelp and cope barely move in the loops, the move cycle is a glide with two near-duplicate frames, two of every four tell frames are a white Candle silhouette, Crescendo Slam does not slam, and the death is the standing figure lowered through the water line.

## 2. Scores

| # | Criterion | Score | Why |
|:-|:-|-:|:-|
| 1 | Palette discipline | 8 | 0 off-palette, one accent ramp (T), warm pixels only on eyes (F3) and tell glint (F3/F6) as 4.4 asks for Act 2. Cope (T) and inner robe (C) are both blue-green, so one hue family does nearly every job; no 9. |
| 2 | Silhouette and readability | 8 | The organ-pipe fan behind the hood is a strong, original dominant trait at 1x. Tell pose change 45 to 47% against the Warden's 49% (version 1: 23%). The lower two thirds is one trapezoid in every loop frame. |
| 3 | Scale, grid and technical fit | 6 | Canvas is 352 x 256; 5.1 says 320 x 224 for every boss but the Croupier, and no amendment is recorded. Anchor (176, 255) correct, hem centred at x 176. Idle bounding height 174 to 176 includes the ripple rows 251 to 255, so the figure itself is about 170, roughly 6 px under the 176 spec. Binary alpha, naming correct. |
| 4 | Outline and line quality | 8 | Every outer edge of the figure is Ink; all non-Ink edge pixels (157 in idle f0) are the floor ripples in rows 240 to 255. Selective interior lines on the cope folds. The hem is a dead-straight horizontal edge in every frame. |
| 5 | Pixel cleanliness | 7 | Single-pixel clusters 1.2 to 2.7% per strip (Warden 0.8 to 1.05%, Champion 2.1 to 3.6%). Drips under the hands are 1 px orphans; the inner robe ends in parallel wavy bands (bottom 20 rows), which reads as banding. |
| 6 | Light, form and material | 7 | Top key consistent (lit shoulders and hood). Cope and robe read as the same flat cloth; the pipes (N5 to N7) are the only material clearly different. Robe planes are pillowy flat fills with no fold form below the knees. |
| 7 | Value hierarchy in context | 7 | Edge pixels at 3:1 or better rose from 53 to 57% to 76 to 90%; body against background 3.55:1. Still 10 to 24% of edge pixels sit under 3:1 (10th percentile 1.76 to 1.81), mostly the dark lower robe against the dark cistern. |
| 8 | Style and set consistency | 7 | Same flat hand as the Warden and Champion. Canvas 32 x 32 px larger than both siblings, and he spends 17 strips against their 6, so the set no longer shares one template. |
| 9 | Animation | 7 | On paper this meets the 8 row: boss idle 8 x 120, move 6 x 100, every special has its own tell over 500 ms (Baton Wave 700, Undertow 1000, Crescendo 820 against 800, Final Verse 1220 against 1200), one smear per attack, no boiling, hem planted. In motion it is stiff; see section 3. |
| 10 | Originality and world fit | 8 | Organ pipes, kelp-hung cope, drowned surplice and sung-mark runes (no letters) belong to Act 2 and the Tale. No IP resemblance found. |

**Mean: 73 / 10 = 7.3.**

### Measurements (python PIL, all strips)

- **Shape change once the best rigid shift (up to 4 px) is removed**, per step: idle (P2) 4.0 to 4.9%; idle_p1 7.3 to 11.7%; idle_p3 6.2 to 8.2%; move 2.4 to 4.8%. So the P2 idle and the move cycle are almost entirely a whole-body bob or slide; the shape itself hardly changes. Idle figure centroid x stays at 184 in all 8 frames; top row moves 80 to 82.
- **Move**: raw change between frames 1 and 2 is 13.1% and between 4 and 5 is 14.0% (metrics.md), shape residual 2.7% and 2.4%. Those are near-duplicate pairs in a 6-frame cycle.
- **Tells**: frames 0 and 1 of all six windups are 87 to 93% Candle N8 (a white silhouette). The drawn tell is therefore two poses (f2, f3) in four frames, three poses in Final Verse's six.
- **Attack reuse**: attack f0 against attack_baton_wave f0 differs by 14.6% of silhouette; both are the same sideways crescent smear. Attack recovery f1 to f2 has a 6.8% shape residual (slam 10.8%): the last three frames are the same pose with the baton moved.
- **Death**: 10 frames; bounding height 183, 167, 153, 138, 113, 85, 55, 25. f0 to f3 shape residual 26 to 30%, almost all from the water line cropping the figure. The pose leans a little but never buckles.
- **Foot contact**: opaque span on row 250 is x 124 to 229 in idle (centre 176.5). Planted.

## 3. Three biggest problems, ranked

### 1. The cloth does not move: idle and move are rigid bobs (criterion 9, also 2 and 6)

A drowned figure in a heavy wet cope should be the most follow-through-rich sprite in the game, and here the hem, cope edges and kelp are frozen. Fixes:

- **idle (P2), all 8 frames**: offset the hem by a 2-frame lag behind the body bob (body peaks at f2, hem peaks at f4). Give the hem a 3-step travelling ripple: on f0 the left third dips 2 px, f2 the middle, f4 the right, f6 flat. Swing the three kelp strands 1 to 2 px laterally, lagging the bob by a further frame. Target a shape residual of 8 to 12% per step, as idle_p1 already gets.
- **move, 6 frames**: redraw f2 and f5 (the near-duplicates of f1 and f4). The cope's trailing edge should flare 4 to 6 px behind the direction of travel on f2 and f5 and settle on f0 and f3; the inner robe should lean 2 px forward of the cope. Water ripples at the hem should be left behind on the trailing side, not centred, so the glide reads as travel.
- **Cope lighting**: once the hem moves, add one fold shadow (T2) that runs from knee to hem and shifts with the ripple, which also breaks the pillow fill flagged under criterion 6.

### 2. Tells spend half their frames on a white flash, and Crescendo Slam does not slam (criterion 9)

The house Candle flash is fine, but two full white frames on every windup leave the anticipation with only one drawn pose before the hold. Fixes:

- **All six windups**: keep the full Candle flash on f0 only. Redraw f1 as a 2 to 4 px counter-move (5.4: anticipation exaggerates by 2 to 4 px): for Baton Wave and Crescendo Slam, sink 3 px and pull the baton arm back across the body; for Summon Wisps and Undertow, close the arms in before they open. Flash only the baton tip and the eyes with Candle on f1.
- **Crescendo Slam (windup f3 and attack f0 to f3)**: the GDD's P2 move is a slam. Today attack f0 is the same sideways crescent arc as the basic attack, and f1 to f3 are the standing pose with a small splash. Redraw attack f0 as a vertical smear from overhead to the floor (both arms, baton leading), f1 as the impact: body dropped 6 to 8 px, cope blown outward 8 px either side, a splash crown at least 40 px wide in C6/T6, f2 and f3 as a two-step rise back to idle with the cope settling after the body. Windup f3 should hold the arms and baton fully overhead with the body risen, so the slam has a top to come down from.
- **Basic and Baton Wave attacks f1 to f3**: give recovery one overshoot frame (baton 4 px past rest, body 2 px forward) instead of three near-identical frames.

### 3. Death is a lowering, not a death; and the canvas is off spec (criteria 9 and 3)

- **Death, 10 frames**: f0 to f3 are the standing figure being cropped by the water. Redraw f1 as a recoil (head back, arms out, baton dropping and leaving the hand), f2 and f3 as a buckle at the waist with the pipes tilting out of the fan one at a time, then let f4 to f7 sink. The baton should fall separately and land in the water on f5 or f6 with its own 2-frame splash. Two or three pipes left standing above the water on f8 and f9 would make a better final read than the current kelp blob.
- **Canvas**: either crop to 320 x 224 (the hold-frame heights of 225 to 229 px and the 226 px Baton Wave smear would need the effects split onto a separate layer) or have the art-director amend 5.1 to list the Choirmaster at 352 x 256 as the Croupier is listed. Until then criterion 3 stays at 6. Also lift the figure to the full 176 px (it is about 170 above the ripple band).

## 4. What works

- **Value fixed.** Edge pixels at 3:1 or better went from about 55% to 76 to 90%, and body contrast from 2.10:1 to 3.55:1. The pale face with F3 eyes in dark sockets now reads at 1x.
- **Tells.** 45 to 47% tell pose change (from 23%), an 8-ray glint of 48 to 59 pixels, a rise off the water and the pipes fanning on every hold. Each special has its own tell at the GDD's length, which the shipped siblings do not need but this fight does.
- **Phase coverage.** Separate idles for P1, P2 and P3 (P3 hovers with the rune halo), an 8-frame intro rising from the water and a phase shift. idle_p1 already has the shape movement asked of idle in problem 1.
- **Technical discipline.** Binary alpha, no off-palette pixel, Ink on every figure edge, correct names, the sprite.json timing template, and frame_ms in line with 5.5 and the GDD.
- **Design.** The organ-pipe fan as a crown is the strongest boss silhouette idea in Act 2, and the sung marks in the runes avoid text cleanly.
