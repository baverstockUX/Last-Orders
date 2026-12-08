# Drowned Choirmaster v2, round 2: critic B (technical-artist and animation lens)

Scored against art bible Appendix A, with sections 4, 5.1, 5.4, 5.5 and 8.2. Siblings for calibration: Cellar Warden and Croupier's Champion (shipped strips). Round 1 critiques were read for context only; this round is judged on what is in the strips now.

## 1. What I measured (PIL, my own script, not the build's)

- **Technical:** all 17 strips are 320 x 224 cells, anchor (160, 223); alpha values are 0 and 255 only in every strip; lowest opaque row is 222 or 223 in every frame of every animation (the hem never lifts off the floor line, so nothing floats except the deliberate idle_p3 hover). The metrics file's palette result (0 off-palette, one ramp T) was not re-run; the colours I sampled all match it.
- **Height:** idle f0 176 px (spec 176). idle dips to 171 on f4 and f5 (a 5 px breath), idle_p1 175 to 178, idle_p3 184 to 190 with the hover.
- **Outline change per step (rigid shift of up to 4 px removed):** idle 7.3 to 8.6%, idle_p1 6.5 to 11.1%, idle_p3 9.2 to 10.3%, move 7.3 to 12.2%. Warden idle 9.5 to 16.0% but with two near-holds (0.5%, 0.5%); Champion 6.3 to 8.6%. The Choirmaster's idles are now as alive as the best sibling and more even.
- **Tell against idle (held frame):** 34.9 to 43.8%. **Counter-move frame f1 against idle:** 11.3% (undertow) to 30.4% (final verse), so every tell has a drawn anticipation pose, not a second flash.
- **Held tell against held tell:** lowest pair 32.9% (summon wisps vs final verse), then 34.7% (crescendo vs summon wisps). All above the 30% target.
- **Smear frames:** each attack has exactly one, on f0 (Candle N8 count 412 / 479 / 657 on f0 against 49 to 84 after). The three smears differ from each other by 27.0 to 34.5%, so they are no longer one shared crescent.
- **Crescendo Slam:** the top of the figure drops from row 39 on the smear to row 67 on impact (about 20 px including the head dip), and the C6 splash count more than doubles on f1 and f2 (150 to 359 and 379).
- **Death:** changed pixels per step fall steadily from 12918 to 975, and the last frame is held 400 ms. There is no frozen stretch any more.
- **Isolated-colour pixels (no same-colour 4-neighbour), as a share of opaque pixels:** idle_p1 1.03%, idle 1.38%, move 1.68%, death 1.91%, crescendo attack 1.99%. Warden 0.76%, Champion 2.24%.
- **Near-duplicates:** basic `attack` f1 to f2 is 8.0% shape residual, the only attack step under 15%. In the idle, the baton arm and baton are pixel-identical in position between f0 and f4 (3x crop viewed).

## 2. Scores

| # | Criterion | Score | Why |
|:-|:-|-:|:-|
| 1 | Palette discipline | 8 | 0 off-palette, one accent ramp (T), warm only in the F3 eyes and the F3/F6 tell glint and hazard rims, as 4.3 and 4.4 ask for Act 2. The cope (T) and the surplice (C3 to C5) are still two blue-greens doing most of the figure, so there is no colour that adds meaning beyond the rules; not a 9. |
| 2 | Silhouette and readability | 8 | The organ-pipe fan is the dominant trait at 1x and at 50%. Tells move 35 to 44% of the silhouette against idle, and every pair of special tells is at least 32.9% apart, so each move is readable by shape. Summon Wisps and Final Verse are the closest pair and both read as "arms up", so not every state is obvious from the silhouette alone. |
| 3 | Scale, grid and technical fit | 8 | The round 1 canvas fault is gone: 320 x 224, anchor (160, 223), binary alpha, correct naming, no opaque pixel on the cell border. Idle f0 is exactly 176 px. Effects are fitted inside the cell rather than split to a layer, so the Baton Wave crest reaches x 310 of 320; that works but leaves no slack. |
| 4 | Outline and line quality | 8 | Clean 1 px Ink outer line, selective interior lines on the cope folds and pipes, steady curve steps on the hood and smear arcs. The hazards' Ink ring with an inner F3 rim follows 4.3. The hem is now a wavy edge, not a ruler line. |
| 5 | Pixel cleanliness | 7 | No AI artefacts, no soft pixels, no banding left in the lower robe. Isolated pixels run at 1.0 to 2.0%, between the Warden (0.76%) and the Champion (2.24%). They gather where a senior hand would not leave them: single-pixel droplets in the hem ripple band, the 1 px glint flecks around the death splashes, and broken 1 px kelp ends on the cope. |
| 6 | Light, form and material | 7 | The top key is consistent (lit hood crown, shoulders and pipe caps), and the boss rim is on the hood and shoulders. The new T2 fold lines break up the flat cope. But the cope, the sleeves and the surplice still read as one wet-cloth material in two hues. The pipes (N5 to N7, metal) are the only clearly different material, and the face mask has no form shadow under the brow. |
| 7 | Value hierarchy in context | 8 | Edge pixels at 3:1 or better are 93 to 96% at all three stage positions, with the 10th percentile above 3.4, which meets 4.5. idle_p1's body median against the background is only 2.37:1, so in phase 1 the eye goes to the pipes and face and the robe mass sinks into the cistern. Acceptable, not exemplary. |
| 8 | Style and set consistency | 8 | Same flat hand, same Ink and rim conventions and the same canvas as the Warden and Champion. He has 17 strips against their 6, but that follows from his moveset, not from drift. Detail density in the cope is a notch above the siblings. |
| 9 | Animation | 8 | Counts and timings meet 5.5's boss row: idle 8 x 120, move 6 x 100, and every special tell is at least 500 ms (660 to 1220), with the hold on the last frame (300 to 520 ms). One smear per attack, distinct per move. The anticipation is real: a Candle flash on f0, then a 2 to 4 px counter-move, then the rise. The idles now breathe through the hem and cope (8 to 11% per step) with no boiling. Death is the best strip in the set: recoil, the baton thrown and landing with its own splash, a buckle, a sink, and the pipes left standing. It holds back from 9 for three reasons. The baton arm is frozen through the idle cycle. The basic attack's recovery f1 to f2 is a near-duplicate (8.0%). The crescendo smear is a side crescent beside the body rather than an overhead-to-floor arc, so the slam's weight comes from the impact frame alone. idle_p3 at 100 ms is off the boss row; that is deliberate, and I am not docking for it. |
| 10 | Originality and world fit | 9 | Organ pipes, a kelp-hung cope and a rune circle of sung marks (notes, a rest, a fermata, no letters) belong to the Drowned Choir Tale. The pipes standing alone in the water at the end of death tell a story in one frame. No IP resemblance found. |

**Overall: 79 / 10 = 7.9.**

**Ship: no.** The overall is 0.1 under 8.0. No criterion is below 6, and the automated palette check passes per metrics.md.

This is a large step from round 1, and most of it is in the animation the owner asked for. What is left is cleanup and material work, plus two animation details, not a redraw.

## 3. Top three fixes

1. **Pixel cleanliness (criterion 5).** Do a hand pass on every strip to remove single-pixel clusters:
   - Merge or delete the 1 px droplets in the hem ripple band (rows 215 to 223).
   - Give each kelp strand a 2 px tip instead of a broken 1 px end.
   - Turn the 1 px sparkle flecks in death f8 and f9 into 2 px plus-shapes or remove them.
   - Target: isolated-colour pixels at or under 1.0% per strip, which is Warden level.
2. **Material separation (criterion 6).** Make the cope and surplice read as two materials:
   - Keep the cope in T with T2 folds and a T5 lit edge.
   - Push the surplice to a lighter, flatter linen read: C5/C6 lights and fewer fold lines, with a 1 px C2 shadow under the cope's inner edge so the cope visibly overlaps it.
   - Add a 2 px N6 shadow under the mask's brow and nose, so the face sits under the hood rather than on it.
3. **Animation details (criterion 9).**
   - **Idle:** move the baton hand and baton through the cycle, 1 to 2 px of drift lagging the body breath by one frame, with the tip tracing a small arc as if keeping time.
   - **Basic attack:** redraw f2 as an overshoot, with the baton 4 px past rest and the cope edge still swinging, so f1 and f2 differ by 15% or more.
   - **Crescendo Slam f0:** redraw the smear as a vertical arc from overhead to the water in front of the body, starting from the windup's raised pose, so the smear carries the slam rather than leaving it to the impact frame.
