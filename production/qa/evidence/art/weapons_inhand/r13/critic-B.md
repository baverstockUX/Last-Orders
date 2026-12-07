# Critic B: Newcomer Chain Flail in-hand strips (r13)

Scope: weapon, smears and weapon-to-body fit on attack_1, attack_2, attack_3 and heavy (128x80 cells, anchor (64,79)). Body poses are the approved Shortsword poses and are not re-judged. Calibrated against r13 Rapier and Cleaver. Frame numbers are 0-based.

## Evidence used
- r13/chain_flail_4x.png, chain_flail_act1_2x.png, chain_flail_hit-frames_8x.png; cleaver_hit-frames_8x.png and rapier_4x.png for calibration.
- r13/check.md: all four strips pass (counts 4/4/5/8, Section 5.5 timings exact, binary alpha, 16 to 17 colours, 0 off-palette, 0 cell-edge pixels).
- Own pixel diff of each flail frame against the matching Shortsword frame (so only weapon and smear pixels counted): weapon steel ramp 6a5e6e / 988c94 / cbbfb8 with Ink 0e0a12 and a Straw f2cf8c rim; haft b07444 / 85502f. Light pixels touching alpha occur only on the smear frames (attack_1 f1, attack_2 f1, attack_3 f1, heavy f2), which matches the sibling convention of unoutlined smears. Heavy f2 drops the dark steel tone entirely and paints the head Candle f4ede1, as 5.5 requires. Isolated same-colour pixels in the weapon layer: 1 to 5 in most frames, 8 in attack_2 f2 and 9 in attack_3 f0 (single-pixel chain links).

## Scores (Appendix A)

| # | Criterion | Score | Note |
|:-|:-|:-|:-|
| 1 | Palette discipline | 8 | Steel ramp in order, Straw rim, Candle flash on heavy f2 exactly per 5.5, smears Candle/Straw with no red; the spin ring's back half borrows the weapon's 988c94 steel, so the effect and the weapon share a ramp. |
| 2 | Silhouette and readability | 8 | Four-point spiked head reads as a flail at 1x in most frames; attack_1 f0 (head beside the raised fist with a short hooked stub) reads closer to a pick or hand axe than a chain weapon. |
| 3 | Scale, grid and technical fit | 9 | Counts, timings, canvas, binary alpha, palette and cell edges all clean; feet row matches the Shortsword; head rests on y=79 in recovery without crossing the cell edge. |
| 4 | Outline and line quality | 7 | Head is outlined cleanly, but the 1px chain steps unevenly on diagonals (heavy f1, heavy f3, attack_2 f2) and the attack_1 f0 stub has a doubled corner where it meets the fist. |
| 5 | Pixel cleanliness | 7 | No noise or AI artefacts, but chain links are drawn as lone single pixels (8 in attack_2 f2, 9 in attack_3 f0), against the 5.4 2px minimum cluster; Rapier and Cleaver have no equivalent. |
| 6 | Light, form and material | 8 | Steel in 3 tones plus highlight with a top Straw rim, haft wood distinct from steel; the head is small enough that its top light reads mostly as a single highlight pixel. |
| 7 | Value hierarchy in context | 8 | In the Act 1 composite the light steel head and the smears pop clearly over the brick; the chain itself thins out over mid bricks in attack_1 f3 and heavy f5 to f7. |
| 8 | Style and set consistency | 7 | Weapon detail level matches the set, but the light smears are much thinner than the sibling crescents: attack_1 f1 is roughly half the Cleaver arc's mass, and attack_3 f1 is a 1 to 2px streak that reads weaker than the Rapier lunge. |
| 9 | Animation | 7 | Exact counts and timings, clear anticipation, heavy f3 (head up and forward) and f4 (head down in front) follow the brief, and the f2 ring reads as an overhead spin. But the chain is rigid after impact: attack_1 f2 holds the head level on a dead-straight horizontal chain, so the head shows no lag or drop until f3, which loses the flail's characteristic overlap. |
| 10 | Originality and world fit | 8 | A plain iron morning star with a leather-wrapped haft suits Act 1 and the tavern-brawler tone; no IP resemblance, no text. |

**Overall mean: 7.7 / 10 (77 / 10 criteria).**
**Meets the 8.0 bar: No.** No criterion is below 6, and the automated palette check passes, so this is a clean-up return, not a rework.

## Fixes (0-based frames)
1. **attack_1 f2 (animation, line):** let the chain sag and trail. Drop the head 3 to 5 px below hand height with a slight downward curve so it reads as still decelerating; f3 then completes the drop. Gains criterion 9.
2. **attack_1 f1 and attack_2 f1 (set consistency):** thicken the smear crescent to sibling mass: 3 to 4 px at the widest point with the Candle core and Straw edge, tapering to 1 px at the tail, roughly the Cleaver arc's length. Keep the head drawn solid at the leading end.
3. **attack_3 f1 (set consistency, readability):** widen the lunge streak to 2 to 3 px with a tapered tail, so the held active frame reads as strongly as the Rapier thrust.
4. **attack_1 f0 (silhouette, line):** let the chain hang a few links from the raised fist so the head swings below or behind the hand, rather than sitting level with a short hooked stub. Remove the doubled Ink corner where the stub meets the fist.
5. **Chain links, all frames, worst in attack_2 f2 and attack_3 f0 (cleanliness, outline):** draw the chain as a consistent 2 px alternating link pattern (for example a 988c94 and 6a5e6e pair per link) with even curve steps on diagonals, so no link is a lone pixel. Clean the uneven diagonal steps in heavy f1 and heavy f3.
6. **heavy f2 (palette, minor):** paint the ring's back half in a Pewter or Ash value, or a darker Straw, instead of the weapon's 988c94 steel, so the path trace cannot be mistaken for a steel disc and stays a player-owned effect per 4.3.
7. **heavy f5 to f7 and attack_1 f3 (value, minor):** add a cbbfb8 highlight pixel pair along the top of the resting chain so it holds against mid-value brick.

Fixes 1 to 3 together should lift criteria 8 and 9 to 8 and bring the mean to the bar; fix 5 is needed to take criteria 4 and 5 to 8.
