# Critic B: Newcomer Chain Flail in-hand attack strips (r14)

Scope: attack_1 (4), attack_2 (4), attack_3 (5), heavy (8); 128 x 80 cells, anchor (64,79). Body poses are the approved Shortsword poses, so this judges the weapon, its smears and how it sits with the body. Calibrated against r14 rapier_4x.png and cleaver_4x.png. Weapon icon out of scope. Frame numbers are 0-based.

## Evidence used

- Art bible 4.3, 4.6, 5.4, 5.5, Appendix A.
- chain_flail_4x.png, chain_flail_act1_2x.png, chain_flail_hit-frames_8x.png, rapier_4x.png (calibration).
- check.md: all four strips have correct frame counts and frame_ms, binary alpha, 16 to 17 colours, 0 off-palette, 0 opaque pixels on the left, right or top cell edge.
- My own PIL pass on the raw strips: cell bounds all inside 128 x 80 with feet on y=79; isolated same-colour pixel counts per frame (71 to 114) sit in the same range as the approved Rapier (68 to 113), so the weapon adds no measurable noise; Candle (244,237,225) appears in bulk only on the smear frames and heavy frame 2 (2 to 4 px highlights elsewhere).

## Scores

| # | Criterion | Score | Note |
|:-|:-|:-|:-|
| 1 | Palette discipline | 8 | All in palette, steel on the Pewter ramp, haft on the leather browns, no red on a player effect, Candle flash on heavy 2 as 5.5 asks; the heavy 2 ring's near edge also spends Candle, which dilutes the flash. |
| 2 | Silhouette and readability | 7 | The spiked head and the heavy 2 ring read at 1x, but the 1 px chain vanishes in recovery frames and the attack_1 smear is too small to carry the swing. |
| 3 | Scale, grid and technical fit | 9 | Exact canvas, anchor, naming, binary alpha, nothing clipped; sits beside Rapier and Cleaver without adjustment. |
| 4 | Outline and line quality | 7 | Head outline clean, but a dark ink notch where the attack_1 frame 1 smear meets the head, and a lumpy, oversized fist outline on attack_2 frame 1. |
| 5 | Pixel cleanliness | 7 | No noise beyond the Rapier baseline; the two artefacts above (attack_1 f1 notch, attack_2 f1 fist blob) are the kind the 8 column excludes. |
| 6 | Light, form and material | 7 | Head is top-lit with a highlight and the haft reads as wood/leather, but the chain is a single flat tone and the weapon top lacks a clear Straw rim per 4.6.3 in the held frames. |
| 7 | Value hierarchy in context | 7 | Over the Act 1 brick the Pewter head pops, the chain does not: in attack_1 f2 to f3, attack_3 f3 to f4 and heavy f5 to f7 the head looks detached from the hand. |
| 8 | Style and set consistency | 7 | Presentation matches Rapier and Cleaver, but the light-attack smears are markedly thinner and shorter than the Shortsword/Cleaver crescents, so the flail feels lighter than a flail should. |
| 9 | Animation | 7 | Counts and timings exact, one smear per swing, heavy arc reads (wind-up behind, spin, up and forward, down in front, settle); held frames have small physics faults: attack_3 f1 chain is a rigid rod, heavy f2 head sits off its own ring path. |
| 10 | Originality and world fit | 8 | A plain tavern-brawler flail that fits the dungeon mood and the Newcomer; nothing resembles existing IP, but no story detail. |

**Overall mean: 74 / 10 = 7.4.** Lowest single criterion: 7 (no criterion below 6). Palette check passed.

**Verdict: does not meet the 8.0 bar.** Return to clean-up. The gap to the Rapier and Cleaver is concentrated in the held (active) frames, which are exactly the frames the player sees longest, so the fixes below are small in pixel count but high in value.

## Fixes (0-based frames)

1. **attack_1 frame 1 (held smear).** Enlarge the smear to the Shortsword/Cleaver crescent scale: it should sweep from above and behind the head down to the flail head, roughly twice its current height and 3 to 4 px at its widest. Remove the dark ink triangle where the smear's lower end meets the head; the smear should flow into the head's trailing side.
2. **attack_2 frame 1.** Redraw the raised grip fist: it is a brown blob several px larger than the body's other hand and outlines lumpily. Match the hand size of the approved Shortsword pose. Unused in play for this weapon, but the strip ships under the same rule.
3. **attack_3 frame 1 (held smear).** The chain is drawn dead straight from fist to head like a spear shaft. Give it a 1 to 2 px snap kink or slight curve near the head, and move the smear streak so it trails the head's path rather than running detached beneath the chain.
4. **heavy frame 2 (held, Candle flash).** (a) Put the head on the ring: the ring's right end stops about 3 to 4 px short of the head (local x about 44 versus head at 47 to 53); extend the ellipse or pull the head in. (b) Take Candle off the ring's near edge (use Straw or Bone) so Candle belongs to the head alone and the 5.5 flash reads as the weapon, not the effect. (c) The fist and haft sit over the face so only hair shows; shift the grip 2 to 3 px so some face skin survives, as in the Shortsword heavy frame 2.
5. **Chain legibility, attack_1 f2 to f3, attack_3 f3 to f4, heavy f4 to f7.** Add a Pewter highlight link every 2 to 3 px along the chain (or a 2 px cluster near the head) so it reads against Act 1 brick at 1x; the head currently floats free of the hand in the act composite.
6. **Weapon rim, all held frames.** Add a 1 px Straw W6 rim on the top edge of the flail head per 4.6.3 (heavy f2 excepted, where Candle replaces it).

Fixes 1, 3 and 4 alone should lift criteria 2, 4, 5, 8 and 9 to 8; fixes 5 and 6 address 6 and 7.
