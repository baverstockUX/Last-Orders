# Drowned Choirmaster v2: critic A, round 4

Critic A, art-director lens. Scored against art bible Appendix A, with sections 4, 5.1, 5.3 to 5.5 and 8.2.
Looked at: all 17 strips (idle, idle_p1, idle_p3, move, the six tells, three attacks, hurt, phase_shift, intro, death), zoomed 3x to 4x with nearest neighbour; `keyframes_1x_act2.png`; `metrics.md`; idle f0 side by side with the shipped Cellar Warden and Croupier's Champion. Earlier critiques were not used for scoring.

## Scores

| # | Criterion | Score | Notes |
|:-|:-|-:|:-|
| 1 | Palette discipline | 8.5 | 21 colours, master 32 plus Drowned Teal only, binary alpha. Materials on sensible ramps (cope T2 to T5, linen N4 to N7, bone mask, pipes on C3 to C6). Warm pixels limited to F3 eyes and the F3/F6 glint, F3 rims on hazards and smears, all per 4.3. T6 rim is the right Act 2 colour. Not 10: the bone mask and linen both sit in the neutral greys, so the face does not separate from the alb as strongly as a material contrast could. |
| 2 | Silhouette and readability | 8.0 | The fanned pipe crown over a bell cope is the trait and it reads at 1x and at half size. Tells are distinct, mostly carried by the arms and baton; the cope cone stays almost the same shape in every tell, so the body does not tell the move. Lowest tell pair (summon_wisps against final_verse) is only 32.3%. |
| 3 | Scale, grid and technical fit | 8.0 | 176 px figure, 320 x 224 cell, anchor (160, 223), names per 8.4, no clipping at the cell edges, no soft pixels. idle_p3 hovers to 190 px by design. Sits on the floor line cleanly in the Act 2 composite. |
| 4 | Outline and line quality | 7.0 | Ink outer outline is clean and the pipe edges step evenly. Weak spots: the sleeves are tubes of near-constant width with no elbow or cuff, their outline bends in soft kinks rather than describing a forearm; hands are small pill shapes with little readable structure; the hem ripple edge is a run of 1 px Ink steps. |
| 5 | Pixel cleanliness | 7.5 | No orphans of note, isolated pixels at or under about 1%, no AI artefacts. Remaining issues: the alb's lower third carries parallel vertical N4/N5 strips that read as banding at 4x, and the off hand is a tiny 2 to 3 px bone blob in several frames. |
| 6 | Light, form and material | 7.0 | Top key is consistent and the 2 px T6 rim on hood and shoulders is in place (4.6.3). Hood shadow over the mask works. But the cope and alb read as large flat fills with thin fold wedges; the sleeves have almost no underside shadow, so the arms lack volume; cloth (cope) and linen are told apart by hue more than by how they take light. Steel pipes are the best material on the figure. |
| 7 | Value hierarchy in context | 8.0 | Over the Act 2 background the figure pops (about 93% of edge pixels at 3:1 or better), and the eye lands on the mask and red eyes, then the glint in tells. The pale pipes sit in front of the portcullis bars and compete with them a little at 1x. |
| 8 | Style and set consistency | 7.5 | Same flat-cluster language and proportions as the Warden and the Champion; recognisably the same game. Slightly finer line detail in the pipes than either sibling, and less chunky form shading than the Warden, which is the stronger of the two references. |
| 9 | Animation | 7.5 | Boss idle 8 x 120 ms exact, hurt 2 x 80, every special tell 620 to 1220 ms (over the 500 ms minimum) with a two frame Candle flash and a held F3 glint; exactly one smear per attack. Death is the best strip: baton flung, a sinking arc, pipes last to go under. Against: in the plain idle the baton arm is near static and the life comes mostly from hem and sleeve wobble; attack recovery frames hold 100 ms, outside the 60 to 80 ms enemy band; the tells do not move the cope. |
| 10 | Originality and world fit | 8.5 | A drowned conductor crowned with organ pipes, sung-mark rune circle, dropped baton at death: clearly Act 2 and adds story. Nothing resembles existing IP; no text or marks. |

## Overall

Mean: (8.5 + 8.0 + 8.0 + 7.0 + 7.5 + 7.0 + 8.0 + 7.5 + 7.5 + 8.5) / 10 = **7.8**

Lowest criterion: 7.0 (no criterion below 6). Automated palette check: passed.

**Verdict: does not ship** (below the 8.0 bar). It is close: the gap is draughtsmanship on arms and cloth form, not concept, palette or readability.

## Top three fixes

1. **Arms and hands (criteria 4, 6).** Taper each sleeve from shoulder to a flared bell cuff, put a visible break at the elbow, and give the underside of each sleeve a T2/T3 shadow band under the top key. Redraw both hands as 3 to 4 px bone clusters with an N6 shadow side and N8 knuckle highlight, so the fist round the baton and the open off hand read at 1x.
2. **Cloth form on the cope and alb (criteria 5, 6).** Replace the parallel vertical N4/N5 strips in the alb's lower third with one or two shaped fold wedges that follow the cope's drape and widen towards the hem; vary the cope fold widths so the large teal panels stop reading as flat fills; add a short N4 cast shadow under the mask chin on the linen.
3. **Motion in the body, not only the arms (criteria 2, 9).** Give the plain idle a 2 to 3 px conducting beat on the baton with the hand lagging a frame; make each tell change the cope too (flare it outwards for crescendo slam and final verse, draw it in tight for summon wisps) so the held poses separate more, lifting summon_wisps against final_verse well above 32%; bring the attack recovery frames to 80 ms or agree the 100 ms hold with gameplay.
