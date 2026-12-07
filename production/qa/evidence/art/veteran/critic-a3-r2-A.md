# Critic A: Act 3 veteran normals, round 2

Critic A (pixel-art art director). Date: 2026-12-07.
Assets: `chip_golem` (Chip Stack) and `loan_shark` (Loan Shark), from `assets/art/sprites/<id>/` and `production/qa/evidence/art/veteran/<id>/`.
Measured against: art bible sections 3, 4, 5 and 8 plus Appendix A, and the shipped cast (debt_collector, croupiers_champion, cellar_grunt, drowned_thrall).
My own measurements were made with throwaway scripts in `/tmp/critic_a3r2/`. As briefed, I did not read check.md, revision, selfreview, metrics or other critics' files.

## Measured facts

| Check | chip_golem | loan_shark | Shipped normals (grunt, thrall) |
|:-|:-|:-|:-|
| Palette lock | 18 colours: master plus Velvet only, 0 off-palette | 23 colours: master plus Velvet only, 0 off-palette | pass |
| Alpha | {0, 255} | {0, 255} | {0, 255} |
| Cell / anchor | 128 x 80 / (64, 79) | 128 x 80 / (64, 79) | **96 x 80** / (48, 79) |
| Idle height | 56 to 58 px | 56 to 57 px | 40 to 48 px (grunt band 40 to 52) |
| Frames (idle, move, windup, attack, hurt, death) | 4, 6, 4, 4, 2, 7 | 4, 6, 4, 4, 2, 7 | same |
| Windup timing | 60, 100, 100, 300 ms (560 ms; data 0.60 s) | 560 ms (data 0.50 s and 0.70 s) | same scheme |
| Isolated pixels per 1,000 opaque (idle and move) | 27.7 | 38.9 | 62.7 / 57.9 (Debt Collector 30.6) |
| Rim | V6 on top edges | V6 on head, fin and shoulders | act rim |
| Enemy eyes | F3 x2 in the face slot | F3, 1 to 2 px | F3 |

## Scores

| # | Criterion | chip_golem | loan_shark |
|:-|:-|:-:|:-:|
| 1 | Palette discipline | 8 | 7 |
| 2 | Silhouette and readability | 7 | 8 |
| 3 | Scale, grid and technical fit | 7 | 7 |
| 4 | Outline and line quality | 8 | 7 |
| 5 | Pixel cleanliness | 8 | 7 |
| 6 | Light, form and material | 7 | 7 |
| 7 | Value hierarchy in context | 7 | 8 |
| 8 | Style and set consistency | 7 | 7 |
| 9 | Animation | 8 | 7 |
| 10 | Originality and world fit | 7 | 7 |
| | **Overall (mean)** | **7.4** | **7.2** |
| | **Verdict** | **Does not ship** (below 8.0; no criterion below 6) | **Does not ship** (below 8.0; no criterion below 6) |

Neither is far off. Both are technically clean (palette, alpha, naming, frame counts and the tell sequence are all correct), and both are cleaner pixel for pixel than the Act 1 and Act 2 normals. What holds them back is identity and finish. The Chip Stack reads as a brick golem, and the Loan Shark's "dapper" never arrives. Both also miss the gold accent that gives the shipped Act 3 cast its look.

## Chip Stack (chip_golem): notes and fixes

**What works.** The windup silhouette (a whole chip stack hoisted overhead) is the best tell in the veteran set. It uses a 2-frame Candle flash, then an F3 diamond glint on the raised stack, exactly as 4.3 asks. The death is excellent: the tower topples as a rigid diagonal, then scatters into a pile of loose chips while the gold top chip spins. That is a small piece of story, and the best part of this sheet. Row seams use the local dark tones (V1, N3, N4) rather than Ink, which is correct selective outlining.

**Fixes for criteria under 8:**

1. **C2 and C10: it reads as bricks, not chips.**
   - The body rows alternate V3 and N6 slabs, with evenly spaced vertical N7 ticks staggered from row to row. That is a running-bond brick pattern, and at 1x in `context_act3_1x` the figure reads as a brick-and-mortar golem.
   - Make every row read as discrete stacked discs. Clip 1 px off each end corner of every row so each layer becomes a rounded capsule, like the loose chips in death frames 3 to 6, which already read as chips.
   - Stop staggering the edge ticks. Real chip edges carry evenly spaced 2 px inserts at the same x positions on every chip of a stack.
   - Break the stack into two or three vertical columns of slightly different widths, offset by 1 to 2 px, so the torso is a stack of stacks, not a wall.
2. **C2 and C8: not an enemy shape.**
   - The idle body is an upright, near-symmetric rectangle (x 36 to 103), which is the Act 1 "squat rectangle" family. 3 asks Act 3 for triangles and diamonds, and enemies for "hunched, forward-leaning, asymmetric".
   - Lean the whole stack 2 to 3 px forward: shift each upper row 1 px toward the facing side, every second row.
   - Make the front fist stack one chip taller than the back one, so the oversized feature is the slamming fist.
3. **C6: the arm is a different material.**
   - The visible arm is one continuous V3 tube with a V4 edge, the only non-chip part of the body, and its shading follows the outline on both sides (slight pillowing).
   - Build it from 3 or 4 small stacked chip segments (4 to 5 px each, with a V1 seam between them), lit from the top only.
   - Darken the lower two torso rows one ramp step (V3 to V2 and N6 to N5), so the 3-tone top-key falloff works across the whole mass, not just within each row.
4. **C7: velvet on velvet.**
   - The V2 and V3 rows sit on the V2 to V4 curtains, and only the grey rows and the V6 rim carry it in context.
   - Swap one or two torso rows to a master-palette denomination: Gold F5 with W4 underside, or Steel C3 with C4 light. That gives a mixed-denomination stack, a warm Act 3 accent, and the 3:1 separation from the curtains. Do not use F3, which is reserved for tells.
5. **C9 (8, minor).**
   - Windup frame 4 ends with the stack overhead. Attack frame 1 then has the arms thrust out level at head height, so the arc goes up, flat, then down.
   - Redraw attack frame 1 as the apex: the stack tipping forward from overhead, 2 to 4 px past the windup pose. Then frame 2 is the down-smear and impact.
6. **C3.** The anchor, naming and alpha are right. The 128 x 80 cell and 57 px height sit outside every 5.1 row: 5 px above the grunt band and 7 px below the elite band. The data body is 44 x 60, so the size looks deliberate. This needs a 5.1 row added by the art director ("Heavy normals, 56 to 60 px, 128 x 80"), not a redraw. Until then it scores 7.

## Loan Shark (loan_shark): notes and fixes

**What works.** The shark head with the dorsal fin rising through the suit back is unmistakable at 1x and at 50%. It is the strongest silhouette of the two, and the C3/C4 head with its V6 rim pops cleanly off the velvet set. The N8 tooth row and the F3 eye give the right enemy read. The windup is a clear hook-overhead pose, with the Candle flash and an F3 glint on the hook.

**Fixes for criteria under 8:**

1. **C1 and C5: the green pocket block.** The 2 x 3 L3/L2 block on the chest is the heal/success semantic colour (4.3), and at 1x it reads as a stray green speck. Make it a pocket square in N7 with an N8 top pixel, or a folded banknote in W5/W6.
2. **C8 and C10: no "dapper", no gold, no ledger.**
   - The suit is one undifferentiated V2/V3 mass. Add:
     - a V1 lapel line from collar to waist;
     - an N7 shirt-front wedge (3 to 4 px wide at the collar, narrowing to the tie);
     - two 1 px F5 buttons or cufflinks.
   - Gold is the Act 3 dominant colour, and the Debt Collector carries it on every trim. These normals carry almost none.
   - The attack is called `ledger_jab`, but there is no ledger. Replace the back-arm stub (see 3 below) with a small W2/W3 ledger with an N7 page edge, tucked under the back arm. That ties him to the Debt Collector's chained ledger and adds the "story detail" for a 10-row C10.
3. **C4 and C5: the back-arm stub.** The flat N5/N6 rectangle that sticks out left at waist height (about x 47 to 52, y 52 to 56 in idle) has a hard square end. At 1x it reads as a pipe or a gun barrel. Redraw it as a bent V1/V2 sleeve with a hand, or use it as the ledger above.
4. **C5: gill noise.** Under the snout, at the collar, there are scattered 1 px C2/C1 ticks. Consolidate them into two deliberate 1 x 3 C2 gill slits and remove the rest.
5. **C6: flat suit.** The suit has two tones, with no top light on the shoulders and no shadow under the jacket hem. Use V4 on the shoulder tops under the V6 rim, V3 for the body, and V2 for the lower jacket and the trouser fronts. Add a V1 band under the jacket hem, so the trousers read as a separate cloth layer.
6. **C4: the chain is not a chain.** The hook hangs from a solid N5/N6 bar. Alternate N6 and N5 links with 1 px N1 breaks (the Debt Collector's chain is a bead chain, so match that rhythm). Give the hook a sharpened barb tip (a 2 px triangle), so it reads as a repo hook, not an umbrella handle.
7. **C9: no follow-through.** Move frames 3 and 6 carry a 1 px body bob, but the hook and chain keep the same horizontal extent in all six frames (the bounding box is fixed at x 47 to 96). Lag the hook 1 to 2 px behind the stride on frames 2 to 3 and 5 to 6, as secondary motion. That is the one cheap move that makes him feel alive and weighted. Death frames 4 to 7 are nearly identical holds: add a final fin flop or hook clatter on frame 5.
8. **C3.** Same 128 x 80 / 57 px off-table issue as the Chip Stack. The body is 34 x 56 in data. It needs the same 5.1 row.

## Top fixes, in priority order

1. Chip Stack: round the chip ends, align the edge ticks and split the torso into offset columns, so it reads as chips, not bricks.
2. Both: add the Act 3 gold accent. That means F5 denomination rows on the Chip Stack, and F5 buttons or cufflinks plus a lapel and shirt front on the Loan Shark.
3. Loan Shark: replace the back-arm stub with a tucked W2/W3 ledger, and recolour the L3 pocket block.
4. Chip Stack: lean it forward and make it asymmetric (larger front fist), and build the arm from chip segments.
5. Loan Shark: add hook and chain lag in the move cycle, real chain links and a barbed hook tip.
6. Art director: add a 5.1 row for 56 to 60 px heavy normals at 128 x 80, or have the art downsized to the grunt band.
