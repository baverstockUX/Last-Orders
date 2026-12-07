# Critic B3: Hedge Witch in-hand strips, round w1 (chain_flail, twin_daggers)

Scope: weapon, smear and effect pixels and how they sit on her approved rig body. Judged against the passed Newcomer n8 strips and her own staff strips. Frame_ms values are not scored (playback is stretched to data timings). Coordinates are cell-local (128 x 80 cells), frames 0-based.

Evidence used: `<weapon>_4x.png`, `twin_daggers_hit-frames_8x.png`, `closeup/chain_flail_heavy_6x_part1.png`, `chain_flail_act1_held_2x.png`, n8 `twin_daggers_attack_1_6x.png` and `twin_daggers_heavy_6x_part1.png`, check.md, and a per-frame isolated-pixel scan of the raw strips (a pixel with no 8-neighbour of the same colour). Baseline from that scan: her staff strips carry 0 to 4 such pixels per frame, chain_flail 2 to 6, twin_daggers 3 to 14.

Automated check: all eight strips pass (binary alpha, 0 off-palette, 19 to 20 colours, no cell-edge pixels).

## chain_flail

| # | Criterion | Score |
|:-|:-|:-|
| 1 | Palette | 8 |
| 2 | Silhouette | 9 |
| 3 | Technical fit | 8 |
| 4 | Outline | 8 |
| 5 | Pixel cleanliness | 7 |
| 6 | Light and form | 8 |
| 7 | Value hierarchy | 8.5 |
| 8 | Set consistency | 8 |
| 9 | Animation | 8.5 |
| 10 | Originality | 8 |

**Mean: 8.1. Verdict: ships (8.0 or better, no criterion below 6).**

Notes: the spiked head is the strongest read of the set; it is unmistakable at 1x and over the Act 1 brick (the held hit frames in `chain_flail_act1_held_2x.png` pop cleanly against the grille and wall). Smears match the Newcomer's language and the staff strip's crescent. The heavy reads as wind-up spin (f1 ring) into a lunge strike (f2 crescent), which suits the weapon. Weaknesses are all in the thin parts: chain and handle.

Top 3 fixes:
1. **Chain breaks into single pixels.** The `988c94` chain links stand alone, e.g. attack1 f1 (84,58), attack1 f2 (84,63) and (91,68), attack3 f2 (93,55), heavy f3 to f5 (81,64). At 1x the chain flickers in and out between frames. Draw it as a continuous 1 px line from hand to head, alternating `988c94` and `6a5e6e` in 2 px runs, so every link cluster is 2 px or more.
2. **Heavy f1 spin ring runs across the hat and face.** The ring's near arc is painted over the hat brim around y 36 to 39, leaving fragments such as (53,39) `94b04a`, (61,39) and (63,39) `d9a066`. Split the ring: the far half passes behind the hat (masked by body pixels), and only the near half from about x 64 to the head at (72,36) draws in front. The head then stays readable on the windup frame.
3. **The handle reads as a 1 px stub in her fist.** The `f2cf8c`/`d9a066` handle pair is a one-pixel diagonal in nearly every frame: attack1 f1 (78,56)/(77,57), attack2 f1 (75,49)/(75,50), attack3 f1 (91,54)/(91,55), heavy f3 to f5 (76,60)/(76,61), heavy f7 (73,51)/(74,52). Extend it to a 2 x 3 px grip with the wood ramp so it shows past the knuckles as it does on the Newcomer. Lesser point: heavy f3 to f5 hold the head off the ground with no impact mark, where her staff heavy f4 throws sparks; a 2-frame dust puff at about (86-100, 70-78) would give the recovery weight.

## twin_daggers

| # | Criterion | Score |
|:-|:-|:-|
| 1 | Palette | 8 |
| 2 | Silhouette | 7 |
| 3 | Technical fit | 8 |
| 4 | Outline | 7.5 |
| 5 | Pixel cleanliness | 6.5 |
| 6 | Light and form | 7.5 |
| 7 | Value hierarchy | 7.5 |
| 8 | Set consistency | 8 |
| 9 | Animation | 8 |
| 10 | Originality | 8 |

**Mean: 7.6. Verdict: does not ship (below 8.0; no criterion below 6).**

Notes: the hit frames are fine. The crescents in attack 1 to 3 and the crossed X on heavy f2 match the passed Newcomer versions (`n8` heavy f2 uses the same X). The problem is the frames between. The blades are 4 to 6 px and, unlike the Newcomer, the back-hand blade sits on top of her satchel, belt and dark cape, so it dissolves into noise. This strip has the most isolated pixels of anything I scanned (up to 14 per frame against 0 to 4 on her staff strips). The rig is unchanged, so the noise is weapon pixels.

Top 3 fixes:
1. **The back-hand dagger at the satchel is built from isolated pixels.** It shows in every frame: attack1 f0 (48,64) `f4ede1`, (55,64) `b07444`, (57,64) `3a1f1a`, (52,60), (54,60); attack1 f1 (53,68), (60,68), (57,64), (59,64); heavy f3 to f5 (51,69), (58,69), (57,65), (63,66). Redraw it as a solid 2 px-tall reverse-grip blade with a 1 px Ink outline, pointing back and down past the cape edge (tip near x 44 to 46). Keep it clear of the satchel so its silhouette lands on background, not on brown. This one fix removes about 5 to 7 isolated pixels per frame.
2. **The front dagger vanishes on recovery frames.** On attack2 f2 it is a 2-pixel fleck above the hand at (72,39) `f2cf8c` and (73,38) `cbbfb8`, and the same holds at attack2 f3 (73,47)/(74,46), attack3 f4 (74,48)/(75,47), heavy f6 (77,54)/(80,53) and heavy f7 (74,47)/(74,46). Give the blade a 4 to 5 px length with a 2 px-wide `cbbfb8`/`f4ede1` edge and a `6a5e6e` spine so it survives at 1x the way the Newcomer's recovery blades do.
3. **The attack3 f0 wind-up is a knot of noise.** It has 14 isolated pixels across (44-61, 57-65), including (55,60) `0e0a12`, (52,61) `3a1f1a`, (54,61) and (56,62) `b07444`, and (55,61) `f2cf8c`, where both daggers cross at the hip. Separate the two blades by at least 2 px, or draw one of them hidden behind the body, so the anticipation reads as one cocked arm. Also check heavy f2: the X smear should start at the blade tip near (80,50), not float detached ahead of it. The `n8` X touches the blade.

## Set-level observation (not scored)

Art bible 5.5 specifies twin daggers as 5 light attacks of 3 frames (40, 60 smear, 70). These strips use the shared 4/4/5/8 shortsword structure, the same as the passed Newcomer set, so I have not marked it down. Whoever owns 5.5 should confirm the deviation is intended.
