# Critic B3: Hedge Witch in-hand strips, round w3 (twin_daggers)

Scope: twin_daggers only (chain_flail passed in w2 and is not rescored). Weapon, smear and effect pixels and how they sit on her approved rig body, judged against the passed Newcomer n8 strips and her own staff strips. Frame_ms values are not scored (playback is stretched to data timings, hit frame held). Coordinates are cell-local (128 x 80 cells), frames 0-based.

Evidence used: `closeup/twin_daggers_attack_1_6x.png`, `closeup/twin_daggers_attack_3_6x.png`, `closeup/twin_daggers_heavy_6x_part1.png`, `closeup/twin_daggers_heavy_6x_part2.png`, `twin_daggers_act1_held_2x.png`, n8 `closeup/twin_daggers_attack_1_6x.png`, check.md, my w2 report, and a scan of the raw strips using the same method as w2 (isolated pixels per frame, meaning no 8-neighbour of the same colour; a diff against the same staff frame; character dumps of the back-blade region on attack1 f3 and the chest on heavy f0 and f4).

Automated check (check.md): all four twin_daggers strips pass (binary alpha, 0 off-palette, 19 colours, no cell-edge pixels).

Isolated-pixel counts this round: attack1 7/3/5/6, attack2 2/4/5/4, attack3 3/4/3/3/4, heavy 2/8/3/2/2/6/4/3. Range 2 to 8, most frames 2 to 5 (w2: 3 to 15, most frames 8 to 12; staff baseline 0 to 4). Roughly half the noise is gone and the remaining count sits just above her staff strips.

## What changed since w2

- w2 fix 1 (chest knot around the off-hand fist on every rest and recovery frame) is resolved. The off-hand dagger is now held low behind her body and only a short blade sliver shows past the cape at about x 43 to 52, y 63 to 68. None of the w2 chest coordinates (63,53), (65,53), (64,54), (55,54), (62,54), (61,55), (58,56) is isolated any more, and the ink run across (64-70,53) on attack2 f2 is gone.
- w2 fix 2 (attack3 f0 knot, 11 isolated pixels) is resolved: 3 isolated pixels now. The near blade is tucked behind her, so the wind-up reads as one cocked arm with the back blade showing past the cape.
- w2 fix 3 (heavy f0 stacked blades, 15 isolated pixels) is resolved: 2 isolated pixels now, and the frame no longer has two blades one row apart.
- The w2 lesser point on heavy f1 is not addressed: the raised tip is still 1 px wide at (67,22) `f4ede1` / (67,23) `cbbfb8`, and the grip still has its loose pixels, now 4 of them (see fix 2).
- New, smaller issue: heavy f3 to f5 keep a fist-at-chin knot (fix 1), and with the near blade fully hidden, heavy f0 now reads as an empty fist at the chest (fix 3).

## twin_daggers

| # | Criterion | Score |
|:-|:-|:-|
| 1 | Palette | 8 |
| 2 | Silhouette | 8.5 |
| 3 | Technical fit | 8.5 |
| 4 | Outline | 8 |
| 5 | Pixel cleanliness | 8 |
| 6 | Light and form | 8 |
| 7 | Value hierarchy | 8.5 |
| 8 | Set consistency | 8 |
| 9 | Animation | 8 |
| 10 | Originality | 8 |

**Mean: 8.15 (8.2). Verdict: ships (8.0 or better, no criterion below 6). Up from 7.75.**

Notes: the change of off-hand placement was the right call. Her body now reads as clean green and purple blocks in every rest and recovery frame, which was the main thing holding the strip down, and it is now cleaner across the chest than the passed Newcomer version, whose off-hand blade still crosses the tunic. The back-blade sliver past the cape is enough to say "two daggers" at 1x without cluttering the body. Hit frames are strong: the short crescent on attack_1 f1 and attack_3 f1, the clear horizontal thrust on attack_3 f2, and the attached X on heavy f2 all pop over the Act 1 brick and grille in the held 2x sheet. The smears match art bible 5.4 and her staff crescents in colour and taper. What keeps it from scoring higher is a handful of small, repeating fragments and one weak anticipation frame, listed below. None blocks.

Top 3 fixes:
1. **Fist-at-chin knot on heavy f3, f4 and f5.** The near hand sits against the chin as a purple block ringed with ink and cream: on f4, ink at (70,54), (69,55), (71,55) and (68,56) and cream at (70,55) and (69,56), with purple `a574c9` at (69-71,53), (68,54), (69,54), (71,54) and (68,55) caught inside. The isolated (71,56) `d9a066` and (72,57) `25381f` repeat on f3 and f4, and (71,55) `6b3f8c` on f5. At 1x this shows as a small dark "o" next to the face. Draw the hand as one solid skin block (`d9a066`/`b07444`) with the blade leaving it, and drop the inner ink where it lies on body pixels, as was done for the off-hand this round.
2. **heavy f1 raised blade and grip (unchanged from w2).** Tip still 1 px wide at (67,22) `f4ede1` / (67,23) `cbbfb8`, isolated (65,29) `f2cf8c` on the grip, and a loose cluster at the wrist: (63,36) `6b3f8c`, (65,36) `d9a066`, (64,37) `f2cf8c`, (65,37) `b07444`. With 8 isolated pixels this is now the noisiest frame in the set. Widen the top 3 px of the blade to 2 px, as on the attack_1 f0 raise, and merge the wrist pixels into a 2 x 2 skin block.
3. **Back-blade sliver changes shape frame to frame, and heavy f0 loses its blade.** The sliver ends in single pixels at different spots: (47,65) `cbbfb8` on attack1 f0 and heavy f1, (48,67) on attack2 f0, (48,68) on heavy f0 and f6, (49,65) and (51,64) on attack2 f3, attack3 f4 and heavy f7, (49,65)/(50,65) `cbbfb8`/`f2cf8c` on attack1 f3, and (50,65)/(51,65) on attack2 f2. Give it one fixed 2 px-thick wedge (the attack1 f3 shape, white and steel on row 65 x 47 to 50 under the `988c94` pairs at (50-51,63) and (49-50,64), is the best) and move it rigidly with the hip, so it does not flicker in loops. Separately, heavy f0 now shows only a fist at (62-65,58-61) with no blade in front of the body; let 3 to 4 px of the near blade's tip show past the back of the hood edge, so the anticipation still reads as a cocked dagger.

## Set-level observation (not scored)

As in w1 and w2: art bible 5.5 lists twin daggers as 5 light attacks of 3 frames. These strips use the shared 4/4/5/8 structure, as the passed Newcomer set does, so I have not marked it down. The owner of 5.5 should confirm the deviation is intended.
