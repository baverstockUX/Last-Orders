# Critic B: Newcomer Chain Flail in-hand attack strips (r18)

Asset: `char_newcomer_chain-flail-attack1_strip04.png`, `-attack2_strip04.png`, `-attack3_strip05.png`, `-heavy_strip08.png`; 128x80 cells, anchor (64,79).
Judged from the 6x close-ups (attack_1, attack_3, heavy parts 1 and 2), the Act 1 2x in-context composite and `check.md`. Calibrated against `rapier_heavy_6x.png` and `cleaver_attack_1_6x.png`. Body poses are the approved Shortsword poses and are not re-scored; only the weapon, its smears and its fit with the body are. attack_2 is unused in play and was seen only in the in-context composite, not at 6x.

## Automated check (r18/check.md)

All four strips: frame counts and frame_ms match 5.5 exactly (4/4/5/8; 50-80-80-80, 80-100-90-90-80, 90-90-80-60-60-120-110-110), binary alpha, 0 off-palette pixels, 16 to 17 colours, no opaque pixels on left, right or top cell edges. Passes.

## Scores (Appendix A)

| # | Criterion | Score | Note |
|:-|:-|:-|:-|
| 1 | Palette discipline | 8 | Steel head on the Pewter/Bone ramp, wooden haft on the brown ramp, smears and spin ring Straw/Candle with no red (player-owned per 4.3); heavy frame 2 head flashes Candle as 5.5 asks. |
| 2 | Silhouette and readability | 8 | The spiked ball is unmistakable at 1x and the chain arc tells you it is a flail in every frame; the 1px chain thins out against busy brick in context but the head carries the read. |
| 3 | Scale, grid and technical fit | 8 | Correct canvas, anchor, counts, binary alpha and no edge contact; the weapon never crowds the cell edge even on the heavy frame 3 high point. |
| 4 | Outline and line quality | 7 | Head outline clean, but chain curves step unevenly at kinks (attack_1 f0 hook, heavy f1 bend, attack_3 f3 droop) and the attack_3 f1 smear is a detached flat bar. |
| 5 | Pixel cleanliness | 7 | No AI artefacts or stray marks, but the heavy f4 Straw contact accent and the inner edge of the heavy f2 ring break into 1px bits, under the 2px cluster minimum in 5.4. |
| 6 | Light, form and material | 8 | Ball lit from the top with a dark underside and a Straw rim tip on the upper spike (correct rim group per 4.6); steel, wood and chain read as different materials. |
| 7 | Value hierarchy in context | 8 | In the Act 1 composite the pale steel head and the Candle smears pop clearly over the brick, and nothing in the background competes. |
| 8 | Style and set consistency | 8 | Detail level, head size and ramp use sit with the rapier and cleaver; the attack_1 f1 smear is shorter than the Shortsword arc but in line with the cleaver's. |
| 9 | Animation | 7 | Timings exact and the chain follow-through on recovery frames (attack_1 f2 to f3, attack_3 f2 to f3) is good, but the heavy slam on f4 lands with almost no impact read after a ~50 px jump from f3. |
| 10 | Originality and world fit | 7 | A plain spiked flail that fits the tavern-dungeon mood and resembles no existing IP, but adds no story detail of its own. |

**Overall mean: 7.6 / 10.** No criterion below 6 and the palette check passes, but the mean is **below the 8.0 bar. Does not ship; return to clean-up.** It is close: the fixes below are local and should lift criteria 4, 5 and 9 to 8.

## Fixes (0-based frame numbers)

1. **attack_3 frame 1 (held smear):** the Straw smear is a flat 1px bar sitting a pixel or two below the straight chain, and it does not touch the head. It reads as a separate line, not as motion. Redraw it as a tapered streak that trails directly behind the head along the chain axis and joins the head, at least 2px thick at the head end, thinning towards the hand.
2. **heavy frame 4 (slam):** the head simply appears on the floor in front, with the haft pointing straight down and the chain at a hard right angle along the floor. Give the slam weight: draw the chain as one continuous diagonal from the hand to the head, squash the head by 1 px against the floor line, and make the Straw contact accent a deliberate 2px-cluster shape (for example two short ticks either side of the contact point) instead of a 1 to 2 px fleck. Keep it a contact accent, not a smear.
3. **heavy frame 2 (Candle flash, spin ring):** clean the ring's inner dark band where the arm and chain cross it. At present it breaks into irregular ink fragments, so the ring reads in places as a disc with a hole torn in it. Keep the inner edge as one consistent curve step, and let the arm and chain occlude it cleanly.
4. **Chain line quality:** even out the curve steps on the chain at attack_1 frame 0 (the hook behind the head), heavy frame 1 (the kink just past the hand) and attack_3 frame 3 (the droop to the head). Use regular step runs (for example 3-2-1) instead of the current mixed steps, which jag at 1x.
5. **attack_1 frame 1 (held smear), optional:** the arc only covers roughly the last quarter of the head's travel from frame 0. Extending its start back towards the frame 0 head position would make the active frame show the full swing, as the Shortsword arc does. This is the lowest-priority fix; the current smear is already acceptable next to the cleaver's.

## Strengths worth keeping

- Recovery frames let the head swing low and lag the hand (attack_1 f3, attack_3 f3 and f4, heavy f5 to f7), which sells a flexible weapon well.
- Heavy frame 3 (head up and forward on a taut chain) is a strong, clear anticipation of the slam.
- The material separation of steel, wood and chain holds up in the busy Act 1 composite.
