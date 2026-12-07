# Critic A: Act 3 veteran enemies, round 3

Critic A (art director). Assets: `chip_golem` "Chip Stack" and `loan_shark` "Loan Shark".
Standard: art bible sections 3, 4, 5 and 8, and Appendix A. Calibrated against the shipped Debt Collector, Croupier's Champion, Drowned Thrall and Cellar Grunt.
Evidence used: `production/qa/evidence/art/veteran/<id>/` (contact sheets, strips, Act 3 composites) and the source strips in `assets/art/sprites/<id>/`.
Measured on the source files: both use only the master 32 plus the Velvet ramp, with no off-palette pixels. Alpha is binary (0 or 255). The canvas is 128 x 80 with the anchor at (64, 79). Idle bounding-box height is 54 px for chip_golem and 57 px for loan_shark.

## Scores

| # | Criterion | Chip Stack | Loan Shark |
|:-|:-|:-:|:-:|
| 1 | Palette discipline | 8.0 | 8.0 |
| 2 | Silhouette and readability | 6.5 | 8.0 |
| 3 | Scale, grid and technical fit | 7.0 | 7.0 |
| 4 | Outline and line quality | 7.0 | 7.5 |
| 5 | Pixel cleanliness | 6.5 | 7.0 |
| 6 | Light, form and material | 6.5 | 7.0 |
| 7 | Value hierarchy in context | 7.0 | 7.0 |
| 8 | Style and set consistency | 6.5 | 7.0 |
| 9 | Animation | 7.0 | 7.5 |
| 10 | Originality and world fit | 7.5 | 8.0 |
| | **Overall (mean)** | **6.95** | **7.40** |
| | **Verdict** | FAIL (below 8.0) | FAIL (below 8.0) |

No criterion is below 6 on either asset. Both still miss the 8.0 overall bar.

## Chip Stack: remaining fixes

1. **Silhouette (2).** As a solid silhouette at 1x it reads as a stepped rectangle. The "head" is a small orange chip set off to the right that looks like a separate prop. The F3 eyes under it are lost at 1x in the composite. Fixes:
   - Give it one oversized feature: either a much larger slam fist of chips, or a tall central stack that tops the head.
   - Push a forward lean so the mass tips towards the player. Act 3 symmetry can live in the chips, not in the posture.
2. **Cleanliness and banding (5).** Every chip edge is a 1 px light row (N7/N8 over V2/V3). Stacked together they make parallel stripes from head to feet. At 1x this reads as horizontal noise, which is the banding rule 8.2 forbids. Fixes:
   - Merge chip edges into 2 px clusters on the large stacks.
   - Drop the edge highlight entirely on stacks in shadow.
   - Keep crisp chip edges only on the top third of the figure.
3. **Light and form (6).** The lower stacks and legs are lit as brightly as the top, so there is no top-key falloff (4.6.1). Every chip is shaded the same way, which gives a per-chip pillow effect. Fixes:
   - Step the lower half down one ramp tone (V1/V2, N4/N5 edges).
   - Keep the N8 highlights for the top stacks and the fist.
   - Make the V6 rim continuous along the top and the outer arm.
4. **Value and focus (7).** Light pixels are spread evenly over the body, so there is no focal point. The eye should land on the face and fist first. Fix: concentrate contrast there (see fixes 2 and 3).
5. **Set consistency (8).** The detail density is well above the shipped cast. The Debt Collector and Drowned Thrall use large flat colour blocks. Fix: simplify the body to about 5 to 6 readable stacks instead of 10 or more small ones.
6. **Scale (3).**
   - At 54 px, a normal-tier enemy sits above the grunt band (40 to 52 px).
   - The 128 x 80 canvas is not in the 5.1 table, which gives 96 x 80 for grunts. Its shipped siblings use 96 x 80 and 160 x 112.
   - Fix: either trim to 52 px or get the scale row amended by the art director, and record that change in the bible.
7. **Animation (9).**
   - Idle is a 2-pose toggle: frames 1 and 3 differ from their neighbours by only about 150 px, so it reads as a twitch rather than breathing. Add a real settle on the stacks.
   - The windup is good: a 2-frame Candle flash, then the F3 glint held 300 ms.
   - The slam reads well.

## Loan Shark: remaining fixes

1. **Value in context (7).** The suit (V3/V4) sits on almost the same value and hue as the Act 3 curtains and wainscot, so the body melts into the scene. Only the head and teeth carry it. Fixes:
   - Darken the trousers and the suit's shadow side to V1/V2.
   - Make the V6 rim continuous on the shoulder, back and outer arm. It is currently only on the head and fin.
2. **Set consistency (8).** The suit is the same magenta block as the Debt Collector's coat, and both carry a ledger. They can share a room, so the two lenders will blur at a glance. Fix: change the suit material, for example:
   - a pinstripe suggested by a 2 px stripe cluster in the shadow tone, or
   - a darker V2 suit with a V4 waistcoat.
   Keep the teal head as the identifier.
3. **Cleanliness (5).**
   - The suit buttons and the lapel pin are single isolated pixels (F5 and N8). This breaks the 2 px minimum-cluster rule (5.4). Make them 2 px clusters or remove them.
   - The white collar/shirt strip has ragged 1 px steps where it meets the head.
4. **Scale (3).**
   - At 57 px it is 5 px over the grunt band, and the canvas is 128 x 80, which is off-table (same note as Chip Stack).
   - Its data body is 34 x 56. Either trim the fin by about 4 px, or amend the scale row.
5. **Animation (9).**
   - The death drops from kneeling to fully flat between frames 3 and 4 (about 2,150 px change), then barely moves for three frames. Redistribute the fall across frames 3 to 5.
   - The windup (Candle flash, hook overhead, F3 glint) and the hook swing are clear and good.
6. **Light (6).**
   - The trousers read as one flat tone plus outline. Add a shadow tone under the jacket hem and on the back leg.

Both assets pass the palette lock and the semantic tells: the 2-frame Candle flash, the F3 glint and the F3 eyes. Neither resembles existing IP. The Loan Shark is the closer of the two. Fixes 1 to 3 would likely take it past 8.0. Chip Stack needs a silhouette and density pass, not only polish.
