# Critic A: Chain Flail in-hand attack strips (r19)

Asset: Newcomer Chain Flail strips attack_1 (4), attack_2 (4, unused in play), attack_3 (5), heavy (8); 128 x 80 cells, anchor (64,79).
Inputs viewed: the four 6x close-ups for the flail (attack_1, attack_2, attack_3, heavy part1 and part2), the calibration close-ups cleaver_attack_1_6x and rapier_heavy_6x_part1, r19/chain_flail_act1_2x.png and r19/check.md. Art bible sections 4.3, 4.6, 5.1, 5.4, 5.5, 8.2 and Appendix A.
Not viewed: chain_flail_heavy part1/part2 against cleaver_heavy (rapier_heavy_part1 used for the heavy calibration instead). File naming was not visible to me and is not scored.

## Automated check (r19/check.md)

All four flail strips: frame counts and frame_ms exactly match 5.5 (4 x [50, 80, 80, 80]; 5 x [80, 100, 90, 90, 80]; 8 x [90, 90, 80, 60, 60, 120, 110, 110]); alpha {0, 255}; 16 to 17 colours; 0 off-palette; 0 opaque pixels on the left, right or top cell edges. Passed.

## What works

- The ball-and-chain trait is unmistakable at 1x in the Act 1 composite: the grey spiked head is the brightest neutral in each pose and pops off the brick.
- Follow-through is better than the Shortsword it borrows from: the head trails past the hit (attack_1 frame 2, attack_3 frame 3), the chain drops slack into a hanging loop in recovery (attack_1 frame 3, attack_2 frame 3) and the head drags on the floor after the heavy slam (heavy frames 5 to 7). This is the weight the weapon needs.
- The heavy reads as intended: head trailing low behind (frame 0), lifted behind (frame 1), spin ring with the head flashing Candle (frame 2, held), head up and forward on a taut chain (frame 3), slam in front (frame 4).
- Smears match the approved siblings: Straw edge, Candle core, tapered crescents that end on the head (attack_1 frame 1, attack_2 frame 1). No red anywhere, so player-owned effect rule 4.3 holds.
- Head shading is top-lit with a Straw rim on the upper spike (4.6 rules 1 and 3); the body reuse sits seamlessly, with the grip in the hand in every frame.

## Problems found

1. **Chain reads as rope in the slack frames.** Where the chain curves, long runs are drawn in the Oak/Tan haft colour rather than steel (attack_1 frame 0 overhead arc, attack_1 frame 3, attack_2 frame 2 and 3, heavy frame 5 vertical drop). A wooden haft cannot bend, so a curved brown line reads as cord or a whip. The straight frames (attack_3 frame 1, heavy frame 3) show the intended short brown haft and grey chain, so this is an inconsistency, not a design choice.
2. **The chain has no link read and an inconsistent outline.** It is a 1 px line of alternating single pixels, with Ink present along some runs and absent on others. The Rapier's blade is also thin but is one clean material with a steady Ink edge; the flail chain is noisier than that standard and breaks the 2 px minimum cluster rule (5.4) more than a thin weapon needs to.
3. **Heavy frame 4 contact accent fuses with the head.** The two Straw flecks sit directly against the left and right spikes, so the head's silhouette becomes a lamp or crown shape instead of a ball striking the floor. They also sit close to orphan-pixel size.
4. **Heavy frame 2 spin ring reads partly as a halo.** The ellipse sits flat just above the hair with the hand inside it, and the left end finishes in a blunt, thick Straw cap. It works as a spin, but the halo reading is present at 1x, and the cap looks heavier than the trailing end of the sibling crescents, which taper to a point.
5. **attack_3 frame 1 (lunge smear).** The taut horizontal chain plus the Straw speed line beneath it briefly reads as a spear or a second shaft. It is acceptable, and the Shortsword does the same, but the head is the only thing saying "flail" in this held frame.

## Scores (Appendix A)

| # | Criterion | Score | Note |
|:-|:-|:-|:-|
| 1 | Palette discipline | 8 | 0 off-palette, steel greys for the head, Straw rim, Candle flash on heavy frame 2, but Oak spills into the curved chain runs |
| 2 | Silhouette and readability | 8 | Ball and chain obvious at 1x and in the composite; heavy frame 4 head shape and the rope read in slack frames weaken it |
| 3 | Scale, grid and technical fit | 9 | Exact canvas, anchor, timings, binary alpha, clean cell edges; sits beside the Shortsword body without adjustment |
| 4 | Outline and line quality | 7 | Head outline clean; chain outline intermittent; spin-ring left cap blunt and heavy |
| 5 | Pixel cleanliness | 7 | Chain is single-pixel alternation below the 2 px cluster rule; near-orphan Straw flecks on heavy frame 4 |
| 6 | Light, form and material | 8 | Head top-lit with rim, smears correct; chain carries no form and blurs steel with wood |
| 7 | Value hierarchy in context | 8 | Head pops at 3:1 or better on Act 1 brick; thin chain falls back but stays legible at 1x |
| 8 | Style and set consistency | 8 | Smear language and body integration match Cleaver and Rapier; chain treatment is below their line standard |
| 9 | Animation | 8 | Exact counts and timings, one smear per swing, excellent slack and drag follow-through; slam frame 4 lacks a clean impact read |
| 10 | Originality and world fit | 7 | Fits the borrowed-gear tavern look but is a generic flail with no story detail |

**Overall mean: 78 / 10 = 7.8.** No criterion is below 6 and the palette check passed, but **it does not meet the 8.0 bar.** It is close: fixes 1 to 3 below should lift criteria 1, 4, 5 and 6 enough to clear it.

## Fixes (0-based frame numbers)

1. **Chain material, all strips.** Keep Oak/Tan only on a short, straight haft of 3 to 4 px out of the fist. Redraw every curved run in steel: attack_1 frames 0 and 3, attack_2 frames 2 and 3, attack_3 frames 0, 3 and 4, heavy frames 0, 1, 5, 6 and 7. Check heavy frame 0 and 1 hafts are straight.
2. **Chain line, all strips.** Draw the chain as a consistent link pattern (for example 2 px Pewter link, 1 px Bone glint on the upper side, repeat) with a steady Ink edge on the underside, so it reads as metal links rather than single-pixel noise. Match the Rapier blade's line discipline.
3. **heavy frame 4.** Move the Straw contact accent off the head: two short angled ticks on the floor line, each at least 2 px and separated from the spikes by a 1 px gap (or one small Straw shard pair splaying outward), so the head keeps its round spiked silhouette.
4. **heavy frame 2.** Taper the ring's left end to a point like the sibling crescents, thin it to 1 to 2 px, and either tilt the ellipse a few degrees or raise it 2 to 3 px off the hair so it reads as a whirling path rather than a halo. Keep the head's Candle flash.
5. **attack_3 frame 1 (optional).** Shorten or break the Straw speed line beneath the chain so it does not parallel the chain for its whole length; let the head carry the read.
6. **attack_2 (optional, unused in play).** Apply fixes 1 and 2 for consistency if the strip ships in the files.
