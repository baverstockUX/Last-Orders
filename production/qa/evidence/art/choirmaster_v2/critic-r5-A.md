# Drowned Choirmaster v2, round 5: critic A

Lens: art director. Scored against art bible Appendix A, with sections 4, 5.1, 5.3 to 5.5 and 8.2.
Inputs looked at directly: contact_sheet_2x.png, keyframes_1x_act2.png, metrics.md, idle_p1 f0 and idle f2
at 2x beside the shipped Cellar Warden and Croupier's Champion idles, zooms of the head, hands and hem
(idle_p1 f0, 4x), and the three in-game screenshots (basin_p1, basin_p3, basin_bell) with the face zoomed.
Earlier critiques were not used to set scores.

## Scores

| # | Criterion | Score | Notes |
|:-|:-|-:|:-|
| 1 | Palette discipline | 8.5 | 0 off-palette, binary alpha, one accent ramp (T). Semantic use is right: F3 eyes, F3/F6 tell glint, F3 rims on hazards, T6 boss rim, T5 bounce light under the sleeves. Linen on N4 to N7 and pipes on C keep the materials apart. |
| 2 | Silhouette and readability | 8.0 | The organ-pipe crown over a bell-shaped cope is a strong, ownable black-silhouette read at 1x and 50%. Special tells differ from each other by 35.6% or more and from idle by 36 to 47%. Thin forearms and the 1 px baton vanish at 1x in game, so the action is carried by the cope and crown more than by the arms. |
| 3 | Scale, grid and technical fit | 8.0 | 320 x 224 cell, anchor (160, 223), 175 px against the 176 px spec, nothing clipped at the cell edges, naming per 8.4, hem meets the water in every loop frame. |
| 4 | Outline and line quality | 7.5 | Clean Ink outer line and selective interior lines. The hem's wave steps consistently. Pipe tops and the sleeve points carry a few uneven runs, and the cope has long 1 px T2 interior hairlines that read as drawn lines, not folds. |
| 5 | Pixel cleanliness | 7.0 | Isolated-pixel counts are good (0.5 to 1.14%). In the 4x hem zoom, though, the lower alb still has 1 px vertical N6 and N4 streaks, and the cope has 1 px dark hairlines. Section 5.4 asks for clusters of 2 px or more. These are the most visible clean-up debt left. |
| 6 | Light, form and material | 7.5 | Top key is consistent, the rim is 2 px on the head and shoulders (4.6.3), and the four materials are distinct. The cope folds now vary in width. The linen still reads as streaked rather than as hanging cloth, and the cope's lit planes are close in value to its mids, so the form flattens in game. |
| 7 | Value hierarchy in context | 6.5 | The offline far plus mid composite passes (93% of edge pixels at 3:1). In the shipped in-game shots it does not hold up. Under the Basin's runtime tint the cope drops to a dull grey-teal, the T6 rim nearly disappears, and the F3 eyes are 1 to 2 dim pixels. In basin_p3 the eye goes first to the Newcomer and the bells, not to the boss. In basin_p1 the pulpit covers his centre mass, which leaves the crown to carry him. |
| 8 | Style and set consistency | 7.5 | Proportions and the 2.5x rule are met, and he sits in the same family as the Warden and Champion. He is noticeably busier, though: thin pipes, many narrow folds and hairlines against the siblings' broad, flat clusters. |
| 9 | Animation | 7.5 | Counts and timings meet 5.5: idle 8 x 120, every special tell 660 to 1220 ms (500 ms minimum), generic tell 620 ms, two Candle flash frames, attacks 60 to 80 ms, hurt 2 x 80. Attacks change the body pose and not only the effects. Two concerns: 30 to 36% of pixels change between consecutive idle frames while the outline changes only about 9%, which shows interior shading being redrawn every frame (a risk of boiling at 2x). The death runs 10 frames, longer than the 6 to 8 enemy baseline, which is acceptable for a boss but unstated in the bible. |
| 10 | Originality and world fit | 8.0 | A drowned choirmaster crowned with organ pipes, conducting with a bone baton, wading in a teal pool: it clearly belongs to Act 2 and its Tale. One watch item: the long pale mask with a dark open O mouth inside a dark hood loosely echoes a well-known horror mask at a glance in game. The small red eyes and pipe crown keep it on the right side, so I did not mark it down. |

## Overall

Mean of 10: **7.6**. Lowest criterion: 6.5 (value in context), so the floor of 6 is met.

**Ship: no.** It is below the 8.0 bar.

## Top three fixes

1. **Make him win the value fight in game, not only in the offline composite.** Measure contrast on the real
   screenshots (basin_p3 and basin_bell), not only on far plus mid. Either exempt the boss from the area modulate
   or make the art survive it: lift the cope's lit planes one step (T4 to T5 on the hood top, shoulders and the
   front of the cope), and keep the T6 rim unbroken on the crown, hood and shoulders. Make the eyes a 2 x 2 F3
   pair with an N1 socket so they read at 1x. Target: the boss is the brightest large mass in the frame after the
   Newcomer's light pool, with 3:1 or better at the edges in the shipped screenshot.
2. **Finish the cloth clean-up.** Remove the remaining 1 px vertical N6/N4 streaks in the lower alb and the 1 px
   T2 hairlines in the cope. Merge them into 2 px or wider fold shapes, or flat areas, to match the broad clusters
   of the Warden and Champion (5.4, 8.2). This also lowers the detail density that pulls him away from his siblings.
3. **Stop the idle interior from redrawing every frame.** Move the fold and shading shapes with the cloth (shift or
   deform them) rather than recomputing them each frame. Run the same per-frame pixel-change script on the Warden's
   idle and bring the Choirmaster's idle to within a few points of it, then check the 2x GIF for shimmer on the
   cope and linen.
