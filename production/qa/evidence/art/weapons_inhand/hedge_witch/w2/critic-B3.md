# Critic B3: Hedge Witch in-hand strips, round w2 (chain_flail, twin_daggers)

Scope: weapon, smear and effect pixels and how they sit on her approved rig body. Judged against the passed Newcomer n8 strips and her own staff strips. Frame_ms values are not scored (playback is stretched to data timings, hit frame held). Coordinates are cell-local (128 x 80 cells), frames 0-based.

Evidence used: `closeup/twin_daggers_attack_1_6x.png`, `closeup/twin_daggers_attack_3_6x.png`, `closeup/twin_daggers_heavy_6x_part1.png`, `closeup/chain_flail_attack_1_6x.png`, `closeup/chain_flail_heavy_6x_part1.png`, `twin_daggers_act1_held_2x.png`, n8 `closeup/twin_daggers_attack_1_6x.png`, check.md, art bible 5.4, and a scan of the raw strips: isolated pixels per frame (no 8-neighbour of the same colour), a diff of each weapon frame against the same staff frame, and character dumps of the dagger chest region.

Automated check (check.md): all eight strips pass (binary alpha, 0 off-palette, 19 to 20 colours, no cell-edge pixels).

Isolated-pixel baseline this round: staff strips 0 to 4 per frame; chain_flail 2 to 6 (w1: 2 to 6); twin_daggers 3 to 15, most frames 8 to 12 (w1: 3 to 14). I did not scan the n8 strips, so the Newcomer comparison below is visual only.

## What changed since w1

- chain_flail: w1 fix 1 (chain broken into single pixels) is largely resolved; the chain now reads as a continuous link line hand to head in attack_1 and the heavy. w1 fix 2 (heavy f1 ring over the hat and face) is resolved: the ring now spins clear above the hood. The heavy f3 contact ticks I asked for as a lesser point are in, and heavy f5 now differs from f4 (101 px). w1 fix 3 (1 px handle stub) is only partly addressed: the stub is unchanged at attack3 f4 (73,51)/(74,52), the exact w1 coordinates.
- twin_daggers: w1 fix 1 is addressed in the sense asked by the brief, not as I proposed: the off-hand dagger no longer sits on the satchel, it rides at her chest as on the Newcomer. w1 fix 2 is resolved: the front blade survives recovery (attack2 f2 is now a 2 px-wide `cbbfb8`/`988c94` blade x 72 to 74, y 35 to 44, tip `f4ede1`). The heavy f2 X now touches the blade tip (blade ends at (82,50), X arm at (82,49)/(84,48)). w1 fix 3 (attack3 f0 knot) is not resolved. Net isolated-pixel count did not fall: the noise moved from the satchel to the chest.

## chain_flail

| # | Criterion | Score |
|:-|:-|:-|
| 1 | Palette | 8 |
| 2 | Silhouette | 9 |
| 3 | Technical fit | 8.5 |
| 4 | Outline | 8 |
| 5 | Pixel cleanliness | 7.5 |
| 6 | Light and form | 8 |
| 7 | Value hierarchy | 8.5 |
| 8 | Set consistency | 8.5 |
| 9 | Animation | 8.5 |
| 10 | Originality | 8 |

**Mean: 8.25 (8.3). Verdict: ships (8.0 or better, no criterion below 6). Up from 8.1.**

Notes: the strongest weapon of her set. The spiked head reads at 1x and over the brick; attack_1 f0 now lifts the head above the hood with a clean sag of chain, and the heavy is a readable spin (f1 ring above the hood), strike (f2 crescent) and landing (f3 ticks). Smears match the Newcomer and her staff crescent. Remaining noise is concentrated in attack3 f4, the recovery frame (6 isolated pixels, the most of any chain_flail frame).

Top 3 fixes (all small, none blocking):
1. **Handle stub persists on recovery.** attack3 f4 (73,51) `f2cf8c` / (74,52) `d9a066`, and the same 1 px diagonal on heavy f7. Draw a 2 x 3 px grip in the wood ramp so it shows past the knuckles as on the other frames.
2. **Single chain links on attack3 f4.** (76,45) and (78,50) `988c94` stand alone. Join them into the 2 px alternating `988c94`/`6a5e6e` run used elsewhere in this round.
3. **Stray pair at the hip on attack3 f4.** (72,58) `5c3324` and (71,59) `6a5e6e` are isolated against the robe. Either merge them into the fist/pommel cluster or drop them (art bible 5.4: minimum cluster 2 px, no single-pixel noise).

## twin_daggers

| # | Criterion | Score |
|:-|:-|:-|
| 1 | Palette | 8 |
| 2 | Silhouette | 8 |
| 3 | Technical fit | 8 |
| 4 | Outline | 7.5 |
| 5 | Pixel cleanliness | 6.5 |
| 6 | Light and form | 7.5 |
| 7 | Value hierarchy | 8 |
| 8 | Set consistency | 8 |
| 9 | Animation | 8 |
| 10 | Originality | 8 |

**Mean: 7.75 (7.8). Verdict: does not ship (below 8.0; no criterion below 6). Up from 7.6.**

Notes: real progress. The hit frames are good and the held frames pop over the Act 1 brick and grille. The front blade now reads in every recovery frame, and the X on heavy f2 is attached. What holds it under the bar is the chest: the off-hand fist and blade sit across green hood, purple bodice and ink, and their outline breaks the body into a checker of 1 px fragments. Most of the 8 to 12 isolated pixels per frame are there, and they repeat on every rest and recovery frame, so the noise is on screen most of the time. The Newcomer's chest dagger lies over a flatter tunic block and reads cleaner in the n8 closeup.

Top 3 fixes:
1. **Chest knot around the off-hand fist (every rest and recovery frame).** attack1 f1 (63,53) `4f6b2e`, (65,53) `4f6b2e`, (64,54) `f2cf8c` sit between ink pixels at (61,53), (64,53), (66,53) in an outline/green checker. The rest pose repeats (55,54) `f4ede1`, (62,54) `b07444`, (61,55) `3d2459`, (58,56) `94b04a` on attack2 f2 and f3, attack3 f4 and heavy f7, with an ink run across (64-70,53) on attack2 f2. Draw the off-hand as one solid 3 x 2 fist block with the blade leaving it, and drop the blade's inner ink row where it lies on body pixels (keep ink only against background). Lowering the blade 2 px onto the belt line would also take it off the hood edge.
2. **attack3 f0 wind-up is still a knot (unchanged from w1).** 11 isolated pixels in (46-63, 50-60): (55,51) `f2cf8c`, (56,50) `4f6b2e`, (61,52) `b07444`, (49,55) `f4ede1`, (47,57) `f2cf8c`, (49,57) `4f6b2e`, (55,57) `cbbfb8`, (63,57) `f4ede1`, (48,60) `b07444`. Separate the two blades by at least 2 px, or tuck one behind the body, so the anticipation reads as one cocked arm.
3. **heavy f0 stacks both blades one row apart.** 15 isolated pixels, the noisiest frame in the set. The blades run at y 55 to 58 and y 59 to 62 with broken ink between them (row 58 `#####` with (59,58) `94b04a` caught inside; (54,59) `4f6b2e`, (53,61) `f4ede1`, (61,61) `cbbfb8`). Fan them (one angled up past x 66, one down past the cape edge) with 2 px of clear space between. Lesser: heavy f1 raised blade tip is 1 px wide at (67,22) `f4ede1` / (67,23) `cbbfb8` with an isolated (65,29) `f2cf8c` on the grip; widen the tip to 2 px.

## Set-level observation (not scored)

As in w1: art bible 5.5 lists twin daggers as 5 light attacks of 3 frames. These strips use the shared 4/4/5/8 structure, as the passed Newcomer set does, so I have not marked it down. The owner of 5.5 should confirm the deviation is intended.
