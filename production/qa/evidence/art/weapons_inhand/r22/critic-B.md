# Critic B: Newcomer Chain Flail in-hand strips (r22)

Scope: char_newcomer_chain-flail-attack1_strip04, -attack2_strip04, -attack3_strip05, -heavy_strip08 (128 x 80, anchor (64,79)). Judged from the 6x close-ups, the act 1 2x composite, check.md and pixel dumps of the smear frames. Calibrated against cleaver_attack_1_6x and rapier_heavy_6x_part1. Frames are 0-based. Body poses are the approved Shortsword poses and are not re-judged.

## Scores (Appendix A)

| # | Criterion | Score | Note |
|:-|:-|:-|:-|
| 1 | Palette discipline | 8 | 0 off-palette, 16 to 17 colours, Candle flash on heavy 2 and Straw-only player ticks are correct; but the handle is painted in the skin/leather ramp (#b07444, #85502f, #d9a066), so it reads as more forearm, not as a separate wooden haft. |
| 2 | Silhouette and readability | 7 | The spiked head reads clearly at 1x in every frame; the 1 to 2 px handle and chain disappear at 1x in the act 1 composite, and in heavy 3 the chain appears to grow out of the hair. |
| 3 | Scale, grid and technical fit | 9 | Correct canvas, frame counts, frame_ms, binary alpha, no edge contact; feet planted from the approved bodies. |
| 4 | Outline and line quality | 7 | Head outline is clean; the chain curves are stiff: attack_1 frame 0 is a rigid upward hook, heavy 5 a hard right-angle L; curve steps are uneven compared with the rapier blade. |
| 5 | Pixel cleanliness | 7 | Mostly clean, but there is an orphan Straw pixel at (100,56) in attack_3 frame 1 and both smears end in flat, square-cut 6 to 7 px stubs that look unfinished. |
| 6 | Light, form and material | 7 | Head has a 3-tone steel ramp, top highlight and a Straw rim tick on the top spike; the chain is flat and has no link structure, and the handle has no material separate from skin. |
| 7 | Value hierarchy in context | 7 | Head and smears pop over the act 1 wall; the handle and chain sit near the value of the skin and the shadowed brick and drop out. |
| 8 | Style and set consistency | 8 | Head scale and steel ramp match the Cleaver and Rapier; smear finish falls below those siblings (see 9). |
| 9 | Animation | 7 | Timings exact; heavy 2 ring, heavy 4 slam with ticks and heavy 5 chain at rest on the floor are good; the attack_1 and attack_3 held smears have construction faults and the chain has no drag or sag during the wind-ups. |
| 10 | Originality and world fit | 7 | A plain spiked-ball flail; fits the tavern-dungeon mood but adds no Tale detail. Nothing resembles existing IP. |

**Overall mean: 7.4 / 10.** Does **not** meet the 8.0 bar. No criterion is below 6, and the automated palette check passes, so this is a clean-up return, not a redesign.

## What works

- Heavy frame 2: the path-trace ring is clean and stays a separate device; the Candle head at the leading edge carries the 5.5 flash and reads well during the hold.
- Heavy frames 4 and 5: the slam lands in front with small Straw ticks and no extra smear, as briefed, and the chain lying on the floor in frame 5 sells weight.
- attack_3 frame 0: the head trailing on the floor behind the hero sets up the rising finisher well.

## Fixes (0-based frames)

1. **attack_1 frame 1 (held smear).** The top of the smear is fused to the hair rim (cell rows 38 to 40, x about 62 to 80), so in the held frame it reads as a Straw halo grown out of the head. Start the arc 2 to 3 px clear of the head and taper it to a point there. Replace the flat 7 px square end at row 63 with an end that wraps the top of the head, as the Cleaver smear wraps its blade.
2. **attack_3 frame 1 (held smear, finisher).** The smear stops with a flat 6 px cut at row 56, below the head, and leaves a gap; the orphan Straw pixel at (100,56) sits in that gap. Close the arc up into the back of the head, taper the end and delete the orphan. Then, as the biggest arc of the combo (5.5), it should visibly cover more than attack_1: extend the sweep from the floor behind the front foot up to at least head height, not only to arm height.
3. **Handle material, all strips.** Repaint the handle in a wood ramp distinct from the skin ramp (or add a 1 px ink break and a pommel cap at the grip) so that hand, handle and chain read as three things. Most visible in attack_3 frames 1 and 2 and heavy frames 0 and 1.
4. **Chain readability, all strips.** Give the chain a 2 px stepped link pattern (alternating light and dark steel) instead of a flat 1 to 2 px line so it survives at 1x; check against the act 1 composite.
5. **Chain physics in wind-ups.** attack_1 frame 0: the chain bows upward like a stiff wire; let it sag or trail behind the hand. heavy frame 5: soften the right-angle kink into a 2-step curve where the chain meets the floor.
6. **heavy frame 3.** The chain starts on top of the hair at about (66,30); move the visible start to the raised hand, or put the hair over the chain with a 1 px ink break so it does not read as coming out of the head.
7. **Optional (criterion 10).** One small detail (a tavern-style iron ring or tag on the haft) would lift world fit; art-director's call.

## Not judged

attack_2 is unused in play for this weapon: checked only for the automated pass (clean). The weapon icon is out of scope.
