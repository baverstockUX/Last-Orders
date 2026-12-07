# Critic B, Act 3 veterans, round 3

Reviewer: Critic B (player-facing read: 1x and 3x in the Act 3 room, beside the Newcomer and Debt Collector).
Inputs: design/gdd/veterans-and-classes.md Core Rule 1, data/enemies.json, art bible sections 3, 4, 5.1, 5.3 to 5.5, 8.2 and Appendix A, the shipped cast (debt_collector, croupiers_champion, drowned_thrall, cellar_grunt), the evidence folders and the sprite files.
I did not read check.md, revision, selfreview, metrics or other critic files.

My own measurements (idle frame 1 unless noted): every pixel is in master plus Velvet, alpha is binary, every edge pixel is Ink N1, and the isolated-pixel rate is in the shipped range (chip 5.7%, shark 3.9%; shipped cast 2.6 to 5.2%).
Heights: chip_golem 53 to 54 px, loan_shark 56 to 57 px. Both use a 128 x 80 canvas. Section 5.1 gives normals 96 x 80. Keg Hound, Bilge Crab and Bell Ringer kept the 96 px width.

## Scores

| # | Criterion | chip_golem "Chip Stack" | loan_shark "Loan Shark" |
|:-|:-|:-:|:-:|
| 1 | Palette discipline | 7 | 8 |
| 2 | Silhouette and readability | 6 | 9 |
| 3 | Scale, grid and technical fit | 7 | 7 |
| 4 | Outline and line quality | 7 | 8 |
| 5 | Pixel cleanliness | 6 | 8 |
| 6 | Light, form and material | 6 | 7 |
| 7 | Value hierarchy in context | 7 | 8 |
| 8 | Style and set consistency | 6 | 8 |
| 9 | Animation | 7 | 7.5 |
| 10 | Originality and world fit | 8 | 8 |
| | **Overall (mean)** | **6.7** | **7.85** |
| | **Verdict** | Does not ship (under 8.0) | Does not ship (just under 8.0; nothing below 6) |

## chip_golem: what I see in play

- **At 1x it reads as a pink, striped lump, not as a creature.** In context_act3_1x it is the busiest figure on screen, and its face is hard to find. The face is a small orange chip with 2 x 2 px red eyes, pushed onto the right shoulder. The idea of a stack of chips reads. That this is the thing about to hit you reads less well.
- **Every chip is drawn as alternating 1 px pink and grey rows,** about 20 of them stacked. This makes a flat, even texture over the whole body, close to banding. No dark underside, no lit top, and no shadow between the stacks. The shipped cast (Debt Collector, Thrall) uses big flat blocks with a few large clusters, so this sprite stands out as noisier than its siblings.
- The tell works. The tallest stack rises (52 to 70 px), there is a 2-frame Candle flash, then a red diamond glint on top. You can see it coming at 1x. The slam has a good smear and chip debris. The death, where the stack collapses into scattered chips and the head chip rolls off, is the best moment in the set.
- Idle and move are stiff: a 1 px bob and a small shuffle of the legs. The stacks do not sway or lag behind. Hurt is nearly the idle pose with a 1 to 2 px lean.

### chip_golem: remaining fixes (priority order)
1. **Make the silhouette and face read at 1x.** Either merge the four columns into two or three clear stacks with a gap of shadow between them, or make the head bigger and move it to the top centre so it is the focal point (6 to 8 px wide, with the F3 eyes on the head, not lost in the stack).
2. **Shade the stacks, do not stripe them.** Each stack needs a lit top chip (V5/V6 rim), mid tones, and a dark V1/V2 underside and base. Use the stripe pattern only on chip edges, every other chip or less, so you get 2 px clusters instead of 1 px rows.
3. **Animate the secondary motion.** In move, the top chips should lag 1 frame and wobble 1 px. In idle, let one top chip tip and settle. In hurt, knock the top chip off-axis by 2 to 3 px so the hit reads.
4. Pull the canvas back to the 96 x 80 grunt spec, or record why 128 is needed. The attack frame is 76 px wide, so that is a fair reason, but it needs to be written down.

## loan_shark: what I see in play

- **You know what it is in one glance.** The shark head, dorsal fin, suit and hanging hook all survive as a silhouette at 1x and at 50%. The Steel head stands out against the Velvet room. The dominant trait (shark head) is clearly different from the Debt Collector's top hat.
- The tell is strong. A 2-frame Candle flash, then the hook swings overhead with a glint, then the throw has a smear and the chain is fully stretched. The death fall flat with the fin up is clear and a little funny, which suits the Tale.
- What holds it under the bar: the suit is two big flat magenta areas with almost no fold or form, and it is the same velvet colour as the Debt Collector's coat, so the two lenders merge as one magenta mass when they stand together. Idle is only a 1 px bob with a small hook sway. Hurt barely moves.
- "Shark in a suit" is a common gag, but this is no particular known character.

### loan_shark: remaining fixes (priority order)
1. **Separate it from the Debt Collector in colour.** Move the suit to a darker V2/V3 base with V4 lights, or give it a pinstripe or lapel block in another tone, so the two do not merge into one magenta shape when they share a room.
2. **Give the suit form.** Add a V1/V2 shadow under the arms and jacket hem, and a lit shoulder edge, so it has 3 tones plus a highlight, not 2 flat ones.
3. **Add life to idle and hurt.** In idle, add a jaw open-and-close (teeth show 1 px more on frames 2 and 3) and let the hook lag the bob by 1 frame. In hurt, snap the head back 2 to 3 px and kick the hook.
4. Canvas is 128 x 80 against the 96 x 80 spec (same note as chip_golem). The attack reach of 72 px supports the wider canvas, but the reason needs to be recorded.
