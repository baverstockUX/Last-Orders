# Critic B, Act 3 veteran enemies, round 2

Reviewer: Critic B (player-facing; reads sprites in play at 1x and 3x, against the room, beside the hero).
Date: 2026-12-07.
Assets: `chip_golem` "Chip Stack" and `loan_shark` "Loan Shark" (`assets/art/sprites/<id>/`).
Inputs: GDD `design/gdd/veterans-and-classes.md` rule 1; `data/enemies.json` (stack_slam / chip_wave; ledger_jab / repo_hook); art bible sections 3, 4.3 to 4.6, 5.1, 5.3 to 5.5, 8.2, 8.3 and Appendix A; evidence in `production/qa/evidence/art/veteran/<id>/` (contact sheets, context 1x / 3x / tight 3x). I did not read check.md, revision, self-review, metrics or other critic files.
Calibration set: debt_collector, croupiers_champion (Act 3), drowned_thrall, cellar_grunt. I also built my own 1x lineup and Ink silhouette test (1x and 50%) of newcomer, cellar_grunt, drowned_thrall, debt_collector, chip_golem, loan_shark, bilge_crab and bell_ringer.

## My own measurements (from the source PNGs)

| Check | chip_golem | loan_shark | Shipped reference |
|:-|:-|:-|:-|
| Off-palette pixels | 0 (master + V ramp) | 0 (master + V ramp) | 0 |
| Alpha | binary | binary | binary |
| Outer edge pixels in Ink N1 | 100% | 100% | debt_collector 100% |
| Idle standing height | 56 to 58 px | 56 to 57 px | Grunt row 40 to 52; Debt Collector (elite) 76 to 79 |
| Idle width | 67 px | 49 px | Debt Collector 50, Thrall 46 |
| Canvas | 128 x 80 | 128 x 80 | Grunt row 96 x 80 |
| Frame counts and ms | idle 4x150, move 6x100, windup 60/100/100/300, attack 70/70/80/80, hurt 2x80, death 7 (last 400) | same | same as debt_collector |
| Act 3 rim V6 present | yes | yes | — |
| Windup Candle flash frames | 2 | 2 | 2 |

## Scores

| # | Criterion | chip_golem | loan_shark |
|:-|:-|:-:|:-:|
| 1 | Palette discipline | 8 | 8 |
| 2 | Silhouette and readability | 7 | 9 |
| 3 | Scale, grid and technical fit | 7 | 7 |
| 4 | Outline and line quality | 8 | 8 |
| 5 | Pixel cleanliness | 7 | 8 |
| 6 | Light, form and material | 7 | 8 |
| 7 | Value hierarchy in context | 8 | 7 |
| 8 | Style and set consistency | 7 | 8 |
| 9 | Animation | 7 | 8 |
| 10 | Originality and world fit | 7 | 8 |
| | **Overall (mean)** | **7.3** | **7.9** |
| | **Verdict** | **Does not ship** (below 8.0; no criterion below 6) | **Does not ship** (0.1 under the bar; no criterion below 6) |

## chip_golem "Chip Stack"

**What works.** It is technically clean: on palette, binary alpha, full Ink outline, correct frame counts and timings. The tell is the best part. Two Candle flash frames, then a stack hoisted overhead and held for 300 ms with the F3 diamond glint on top. You can read it at 1x across the room. The death, where the stack topples into a spread pile of chips with a couple flying off, is the most "Act 3" moment in the sheet. The pale grey bands make it pop against the velvet curtains.

**What fails in play.**

- **It reads as a brick golem, not chips (criteria 2, 10).** The body bands are staggered like brickwork, and the white edge spots alternate like mortar joints. At 1x in `context_act3_1x.png` my first read was "masonry / wall golem". The only parts that say "chips" straight away are the two short fist stacks with the pink centre stripe and the gold-rimmed cap.
- **The silhouette is a generic gorilla (criterion 2).** As a solid Ink shape at 1x and 50% it is a squared ape with a knuckle-dragging arm. That is close to Drowned Thrall's dominant trait (long dragging arms). Nothing in the outline says "stacked discs".
- **Wrong shape family (criteria 8, 10).** The bible gives Act 3 "sharp triangles, diamonds, perfect symmetry, polished edges". The golem is all rounded rectangles, which is closer to the Act 1 "squat rectangles" family. Debt Collector and Croupier's Champion carry hard angles; this does not.
- **Elite mass on a normal (criterion 3).** At 58 px tall and 67 px wide it outweighs the Debt Collector elite (50 px wide) beside it in `context_act3_3x.png`. Players read size as threat rank. The height is 6 px above the grunt row's ceiling of 52, and there is no 5.1 row covering a 58 px normal on a 128 x 80 canvas. The `body` [44, 60] in enemies.json explains the height, but the bible has not been updated to match.
- **Flat, repeated material (criterion 6).** Every band gets the same top-light / rounded-end treatment, so the torso reads as a stack of identical pillowed tubes. There is no change of material between body, arms and fists.
- **Tilted attack frames get noisy (criteria 4, 5).** In attack frames 2 and 3 the rotated bands have uneven diagonal stair-steps, and their edge spots turn into scattered single pixels (grey and pink dots) that read as noise at 1x.
- **Hurt is too close to idle (criterion 9).** The two hurt frames are about a 2 px lean. Compare loan_shark or drowned_thrall, where the head snaps back. Through the windup the body also collapses from 67 px wide to 46 px. That reads as anticipation, but the second fist simply disappears.

**Fixes to reach 8.**

1. **Make it chips.**
   - Stop staggering the band widths. Build the torso from 2 or 3 visible vertical columns with flush ends.
   - Line the edge spots up as evenly spaced chip-edge inserts, the same spacing on every band, not alternated like mortar.
   - Give each column top a visible chip face: a flat ellipse 2 to 3 px tall with an inner ring, like the cap already has.
   - Alternate chip colours per denomination (V3/V4 body, N7 bone, one F5-rimmed "high-roller" chip) rather than a two-tone grey/purple, which reads as stone.
2. **Fix the silhouette.**
   - Notch the outer contour so the stacked discs show as small steps of 1 to 2 px per chip on the column sides.
   - Lean one column off-true so the outline is an asymmetric leaning tower, not an ape. That leaning stack becomes the dominant trait.
   - Shorten the dragging arm so it stops echoing the Thrall.
3. **Add Act 3 shape language.** Add a diamond chip-inlay or a diamond-cut "eye" chip on the chest or head, and sharpen the cap into a polished faceted disc.
4. **Rank by scale.**
   - Bring the idle width down to about 52 to 56 px so the golem sits visibly under the elite in mass. Height can stay if design keeps the 60 px body.
   - Ask the art-director to add a "heavy normal" row to bible 5.1 (height up to 58, canvas 128 x 80) so this is a ruled exception, not drift.
5. **Clean the tilted frames.** Redraw attack frames 2 and 3 with consistent 1-2-3 diagonal runs on the bands, and drop the edge spots on rotated bands, or make them 2 px clusters.
6. **Hurt.** Make frame 1 a real recoil:
   - the head stack knocked back 3 to 4 px;
   - one or two top chips jolted off-axis;
   - fists lifted off the floor.
7. **Material.** Give the arms a different read from the torso, for example arms as fanned or loose chips with darker V2/V1 undersides, and remove the rounded-end shading on every band so the stack reads as flat discs under a top key.

## loan_shark "Loan Shark"

**What works.**

- **Instant read.** This is the stronger of the two by a margin. The shark head, dorsal fin and hook give the best silhouette in the lineup: identifiable as Ink at 1x and at 50%, with triangles (snout, fin) squarely in Act 3 shape language. The grin of N8 teeth is the first thing the eye finds.
- **Fits the Act 3 cast.** It pairs well with the Debt Collector: two money men in velvet, one tall hat and one fin, with no shared dominant trait.
- **Animation is lively and planted.** The idle breathing alternates, the 6-frame stride keeps a constant width with feet planted, and the attack has the house smear on frame 2 like every shipped melee enemy. The death falls flat, with the fin still poking up as the last read. Hurt snaps the head back.
- **Clean tell.** 2 Candle flash frames, then the hook raised overhead on a chain with the F3 glint, held for 300 ms.

**What fails in play.**

- **The suit sinks into the room (criterion 7).** The suit is V2/V3, the same Velvet as the curtains and the Debt Collector's coat. At 1x (`context_act3_1x.png`) and in `context_act3_tight_3x.png` the body is held apart only by its Ink outline and a thin V6 rim. Only the head truly pops. Compare the Debt Collector, which gets an elite F5 rim, and the hero, who is Steel/Honey.
- **The hook disappears (criteria 7, 2).** The repo hook, the thing that names its second attack, is drawn in N4/N5 greys at about 1 to 2 px thickness. Against the dark wainscot at 1x it is nearly invisible in idle and move. A player cannot see "this one has reach" before the tell fires.
- **Scale off-table (criterion 3).** At 56 to 57 px on a 128 x 80 canvas it is 4 to 5 px over the grunt-row ceiling, with no 5.1 row. That is less severe than the golem, since its width (49 px) keeps it under the elite in mass.
- **Small semantic leaks (criterion 1, still an 8).** An L2/L3 Lichen pocket square (Lichen means heal/success in 4.3) and F2 Blood on the tie. Both are tiny, but Lichen on an enemy is the wrong signal, however small.

**Fixes to reach 8 or more.**

1. **Separate the suit from the velvet.**
   - Push the suit one value step apart from the curtains: either a darker V1/N2 suit with a stronger V5/V6 lapel and shoulder rim, or a pinstripe of V4 at 2 px spacing so it reads as "suit" rather than "curtain".
   - Thicken the rim on head-side shoulder and back to a full 1 px V6 run along the top edge, per 4.6.3.
2. **Make the hook a readable prop.**
   - Draw the hook 2 px thick in N6/N7 with an N8 highlight on the curve, so it is the brightest non-face element.
   - Keep it carried a few px away from the leg so it has its own silhouette gap at 1x.
3. **Swap the pocket square** from Lichen to F5 Gold (money) or N7. Keep F2 out of the tie, or make it V4.
4. **Ask the art-director for the same 5.1 "heavy normal" row** as for the golem, so both new Act 3 normals are covered by spec.

## Top fixes, ranked

1. chip_golem: rebuild the torso as aligned chip columns with chip-face tops and stepped contours, so it reads as chips (not bricks or an ape) at 1x.
2. chip_golem: cut its width to sit under the Debt Collector elite in mass, and add Act 3 diamond / faceted shape language.
3. loan_shark: separate the suit's value from the velvet curtains and strengthen the V6 rim.
4. loan_shark: make the repo hook a 2 px, light-value prop that reads at 1x before the tell.
5. Both: get a 5.1 scale row for 56 to 58 px normals on a 128 x 80 canvas, and fix the golem's noisy tilted attack frames and weak hurt.
