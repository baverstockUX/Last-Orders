# Critic A: Chain Flail in-hand attack strips (r17)

Asset: Newcomer Chain Flail attack_1, attack_2, attack_3, heavy. 128 x 80 cells, anchor (64,79).
Body poses are the approved Shortsword poses; judged here: the weapon, its smears and how it sits
with the body.

Evidence viewed: `closeup/chain_flail_attack_1_6x.png`, `chain_flail_attack_3_6x.png`,
`chain_flail_heavy_6x_part1.png`, `chain_flail_heavy_6x_part2.png`, `chain_flail_act1_2x.png`,
`check.md`; calibration against `closeup/rapier_attack_1_6x.png` and `closeup/cleaver_attack_1_6x.png`.
Not viewed at 6x: `chain_flail_attack_2_6x.png` (unused in play for this weapon; judged on
`check.md` only). Art bible sections read: 4.3, 4.6, 5.1, 5.4, 5.5, Appendix A.

## Automated check

All four strips pass: frame counts and frame_ms match 5.5 exactly (4/4/5/8; 50-80-80-80,
80-100-90-90-80, 90-90-80-60-60-120-110-110), binary alpha, 16 to 17 colours, 0 off-palette,
no opaque pixels on the left, right or top cell edges.

## Scores

| # | Criterion | Score | Note |
|:-|:-|:-|:-|
| 1 | Palette discipline | 8 | Master palette only, 0 off-palette; wood haft, pewter chain, pale steel head and Straw/Candle smears all in the right groups. The heavy f2 ring pairs a warm orange-gold edge with Candle and a Candle star; confirm the edge is Straw/Honey and not Gold F5, or it brushes the d20 trio (Principle 2). |
| 2 | Silhouette and readability | 8 | The spiked head reads at 1x in the Act 1 composite in every frame, and the overhead ring makes the heavy's spin obvious from silhouette alone. |
| 3 | Scale, grid and technical fit | 8 | Canvas, anchor, timings, alpha and edges all correct; grip sits in the reused hand without shifting the body. Heavy f5 drops chain pixels onto the feet row (y=79); legal under the check but it reads as debris on the floor line. |
| 4 | Outline and line quality | 7 | Head and haft carry a clean Ink outline, but the 1px chain loses its outline in places and its curves step unevenly (attack_1 f0 kink, heavy f6 and f7 droop). Attack_3 f1's lower speed streak floats free of the weapon. |
| 5 | Pixel cleanliness | 7 | The alternating pewter/ink link pattern produces single-pixel noise (heavy f5, f7; attack_3 f4), and heavy f5 has a broken chain at its base with isolated dots near y=78 to 79. The rapier's 1px blade, by contrast, is one unbroken run. |
| 6 | Light, form and material | 7 | Top key light holds on the head (Candle top spike, darker underside) and the haft has its Straw rim, but the chain has no rim and barely differs in value from the head, so steel chain and steel head do not read as separate parts. The cleaver's blade shows clearer 3-tone-plus-highlight steel. |
| 7 | Value hierarchy in context | 8 | Over the Act 1 cellar wall the head and smears are the brightest marks after the Straw rim on the hero; they do not compete with the background. |
| 8 | Style and set consistency | 8 | Proportions, outline weight and smear language match the rapier and cleaver; the attack_1 f1 arc is a sensible shorter radius for the chain. The attack_3 f1 smear (two thin streaks) is noticeably weaker than any sibling smear. |
| 9 | Animation | 7 | Exact counts and timings and one smear per swing, with good gravity follow-through in recovery (chain droops and the head drags). Attack_3 f1 thrusts a rigid, straight chain like a spear, which a flail cannot do; heavy f3 to f4 jumps the head about 40 px from overhead to the floor in 60 ms with no hint of the downward path. |
| 10 | Originality and world fit | 7 | A competent, generic ball-and-chain that fits the Newcomer's plain kit; nothing ties it to the tavern or a Tale, and nothing resembles existing IP. |

**Overall mean: 7.5 / 10.** No criterion below 6; palette check passed.
**Verdict: does not meet the 8.0 ship bar.** Return to clean-up with the fixes below.

## Fixes (0-based frame numbers)

1. **attack_3 f1 (active, held):** redraw the thrust as a whipped throw. Let the chain sag or arc
   slightly from hand to head, not ruler-straight, and replace the two parallel 1px streaks with
   one tapered Straw/Candle smear attached to the head's path (Pewter tail, Candle lead), matching
   the weight of the cleaver's f1 smear. Delete the detached lower streak.
2. **heavy f5:** rejoin the chain from hand to head as one continuous line; remove the isolated
   dots at y=78 to 79 under the head so nothing but the head and feet touch the floor row.
3. **Chain line across all strips (attack_1 f0, f3; attack_3 f0, f2 to f4; heavy f0, f1, f3 to
   f7):** replace the alternating pewter/ink single-pixel links with a continuous run (Pewter core,
   Ink outline on the shadow side) in the rapier blade's manner; smooth the curve steps so
   each segment length changes by at most 1 px per step.
4. **Chain material (same frames):** give the chain a Straw rim pixel on its upper edge every few
   links and drop it one value step below the head, so chain and head read as two parts under the
   top key light.
5. **heavy f2 (active, held, Candle flash):** confirm the ring's orange edge is Straw W6 or Honey W5,
   not Gold F5. Shorten the Candle star on the head from long 4-point rays to a compact flash so it
   cannot be mistaken for the crit starburst; keep the Candle flash itself, which is correct per 5.5.
6. **heavy f4:** add a short vertical motion cue to the head (a 2 to 3 px Pewter drag line above it,
   not a second smear) or lift the head a few px off the floor with the chain angled down, so the
   slam's downward path reads after f3's overhead pose.
7. **attack_1 f0:** smooth the chain kink above the hand into a single curve so the hanging head
   reads as swung back, not bent on a hinge.

Fixes 1, 2 and 3 are the ones that move criteria 4, 5 and 9 to 8; with them done, I would expect
the set to reach the bar.
