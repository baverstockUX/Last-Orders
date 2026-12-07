# Critic A: Chain Flail in-hand attack strips (r20)

**Asset:** Newcomer Chain Flail, attack_1, attack_2 (unused in play), attack_3 (rising-sweep finisher), heavy (overhead spin). 128 x 80 cells, anchor (64,79).
**Judged from:** the 6x close-ups in `r20/closeup/` (each Shortsword frame beside the flail frame), `r20/chain_flail_act1_2x.png` for the in-context read, `r20/check.md`. Calibration: `rapier_attack_1_6x.png` and `cleaver_heavy_6x_part1.png`.
**Bible sections applied:** 4.3, 4.6, 5.4, 5.5, Appendix A. Weapon icon out of scope. The body poses are the approved Shortsword poses, so I scored the weapon, the smears and how the weapon sits on those bodies.

## Automated check

All four strips: frame counts and frame_ms match 5.5 exactly (4/4/5/8; 50-80-80-80, 80-100-90-90-80, 90-90-80-60-60-120-110-110). Alpha is binary, 16 or 17 colours, 0 off-palette pixels, nothing opaque on the left, right or top cell edge. Passed.

## Scores

| # | Criterion | Score | Note |
|:-|:-|:-:|:-|
| 1 | Palette discipline | 8 | Master palette only. Steel head in grey tones, Oak haft, smears Candle core with Straw edge as 4.3 requires for player effects. Heavy frame 2 head goes fully Candle as 5.5 asks. I could not confirm the ring's darker orange band is Honey W5 and not Gold F5. If it is Gold, the ring plus the Candle head comes close to the reserved d20 trio, so it needs checking. |
| 2 | Silhouette and readability | 7 | The spiked head reads at once at 1x in every frame, which is the trait that matters. But attack_3 frame 1 draws the chain as a rigid horizontal bar at arm height, and at 1x in the Act 1 composite it reads as a spear or mace thrust, not a sweep. |
| 3 | Scale, grid and technical fit | 9 | Canvas, anchor, timings and alpha are exact. The weapon clears the cell edges even at full reach (heavy frame 3, attack_3 frame 1). The head stays the same size and has the same four spikes in every frame. |
| 4 | Outline and line quality | 7 | The head outline is clean. The 1 px chain is a smooth unbroken line with patchy Ink backing, so its edge is weaker than the rapier's blade. Heavy frame 5 has a hard 90 degree corner under the hand that makes the chain look like a bent rod. There are two tangents: heavy frame 3 (the haft crosses the hair crown outline) and attack_1 frame 1 (the head's Straw top spike butts into the smear's base). |
| 5 | Pixel cleanliness | 7 | No orphans, noise or AI artefacts on the head or haft. The heavy frame 4 contact ticks are about 1 px wide, below the 5.4 minimum cluster of 2 px, and they vanish at 1x. The two tangents above also count here. |
| 6 | Light, form and material | 7 | The head is lit from the top, has a darker underside and a Straw rim on the top spike in every frame, as 4.6.3 requires. The chain is one flat grey with no link rhythm, so it reads as wire or rope, not chain. The haft is only a few Oak pixels and does not read as a separate material. That is three materials where the cleaver and rapier each read cleanly. |
| 7 | Value hierarchy in context | 9 | Over the Act 1 Cellars the pale head and the Candle smears are the brightest things in each pose. The heavy frame 2 flash is clearly the peak. Nothing in the background competes. |
| 8 | Style and set consistency | 8 | The smears have the same shape, edge colours and taper as the Shortsword, Rapier and Cleaver sets. The head sits at the right scale for a one-handed weapon on the 48 px body. Reusing the bodies is the brief, but see 9 for the one place the reused pose works against the weapon. |
| 9 | Animation | 7 | Exact counts and timings, one smear per light attack, and the Candle flash is on heavy frame 2. The chain's drape after impact (attack_1 frame 3, heavy frames 5 to 7) adds real weight and follow-through. Three gaps: (a) attack_3 is "the biggest arc of the combo" (5.5), but its frame 1 smear is the smallest in the set, a short hook under the head. (b) The thrusting lunge body fights the rising-sweep read. (c) Heavy frame 4, the slam that ends the move, has almost no impact read at 1x. |
| 10 | Originality and world fit | 8 | A plain iron morning-star flail fits a borrowed, scavenged kit and the Act 1 mood. It does not resemble any existing IP. Nothing in it carries story. |

**Overall mean: 7.7 / 10** ((8+7+9+7+7+7+9+8+7+8) / 10)

**Meets the 8.0 bar: No.** No criterion is below 6 and the palette check passed, so this is a clean-up return, not a redraw. Measured against the Rapier and Cleaver close-ups, the flail head is as good as theirs. The chain, the attack_3 finisher and the heavy slam are where it falls short.

## Fixes (0-based frames)

1. **attack_3 frame 1 (the held finisher frame), most important.**
   - Redraw the smear as a full rising arc. Start it low behind the front foot, where the head sits in frame 0, and carry it up and forward to the head. Make it at least as long as the attack_1 frame 1 smear, so this is visibly the biggest arc of the combo.
   - Bow the chain slightly (a 2 to 3 px sag, or a slight lag behind the hand) so it no longer reads as a rigid spear.
2. **Chain material, all strips.**
   - Break the chain line into a regular link rhythm: alternate 2 px light and 1 px dark steps in Pewter and Ash, or similar.
   - Keep an Ink pixel on its underside so it holds against dark backgrounds.
   - Do this first on the held frames: attack_1 frame 1, attack_3 frame 1 and heavy frame 2. Then apply it to every other frame for consistency.
3. **heavy frame 5:** replace the 90 degree corner below the hand with a stepped curve of 1-2-3 px runs, so the chain hangs slack.
4. **heavy frame 4:**
   - Make the Straw contact ticks at least 2 x 2 px clusters, or 2 px wide 3 px long strokes angled away from the head.
   - Add a 1 to 2 px ground dip or dust pip under the head so the slam reads at 1x. Keep it a tick device, not a smear, as briefed.
5. **heavy frame 3:** move the haft 1 px off the hair crown, or put the chain behind the head outline, to remove the tangent.
6. **attack_1 frame 1:** leave a 1 px gap, or let Ink separate the head's top Straw spike from the base of the smear, so the head and smear read as two shapes.
7. **heavy frame 2, verification:** confirm the ring's darker band is Honey W5 (or another Hearthlight or Straw step), not Gold F5. If it is Gold, change it. With a Candle head beside it, Gold would put the reserved d20 colour trio (Gold, Spark, Candle) into a player attack.
8. **attack_2 (optional, unused in play):** no fixes needed. Frame 2's S-curve chain is the best chain drawing in the set and a good model for fix 2.

Expected result: fixes 1 to 4 alone should lift criteria 2, 4, 6 and 9 by about a point each, which would carry the set past 8.0.
