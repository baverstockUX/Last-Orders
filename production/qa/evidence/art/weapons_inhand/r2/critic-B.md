# Critic B: Newcomer in-hand weapons, round 2

Scope: rapier, cleaver and chain-flail attack1/2/3 and heavy strips (128 x 80 cells), compared with the Shortsword set and the 24x24 icons. Rubric: art-bible Appendix A. Bar: 8.0 overall, no criterion below 6.
Evidence looked at: `<weapon>_4x.png`, `<weapon>_act1_2x.png`, and my own 6x crops of the hit frames.
Pixel checks run on the strips:
- Alpha is binary (0/255) on all 12 strips.
- No isolated single pixels in any frame.
- Steel pixels counted per frame, to check that weapon size holds steady.
- Opaque pixels counted on the cell edges, to look for clipping and baseline drift.

Criterion 1 (palette) is my visual read only. I did not run the automated palette check.

## Scores

| # | Criterion | Rapier | Cleaver | Chain Flail |
|:-|:-|:-:|:-:|:-:|
| 1 | Palette discipline | 8 | 8 | 8 |
| 2 | Silhouette and readability | 8 | 8.5 | 8 |
| 3 | Scale, grid, technical fit | 8 | 8 | 6.5 |
| 4 | Outline and line quality | 7 | 7.5 | 7.5 |
| 5 | Pixel cleanliness | 7.5 | 8 | 7.5 |
| 6 | Light, form and material | 7.5 | 7 | 7.5 |
| 7 | Value hierarchy in context | 8 | 8 | 8 |
| 8 | Style and set consistency (incl. icon match) | 8 | 8 | 7.5 |
| 9 | Animation | 7 | 7.5 | 8 |
| 10 | Originality and world fit | 8 | 8 | 8.5 |
| | **Overall (mean)** | **7.70** | **7.85** | **7.70** |

None of the three reaches 8.0. Every criterion is 6.5 or above, so the floor of 6 holds. All three are close, and the fixes are local.

## What works

- **Hand contact.** The weapon stays in the hand in every frame I checked. I saw no floating weapons and no leftover Shortsword pixels in any strip.
- **Weapon size holds steady.** Steel pixels per frame, smear frames excluded:
  - Rapier: 38 to 59.
  - Cleaver: 80 to 103.
  - Flail: varies more. See the chain note below.
- **Icon match.**
  - Rapier: the gold guard and long thin blade match its icon.
  - Cleaver: the rectangular blade with its hole matches its icon (attack1 f2, heavy f2).
  - Flail: the spiked ball matches its icon.
- **Smears.** There is one smear per swing, on the hit-hold frame (frame 1 of attack1/2/3, frame 2 of heavy):
  - Cleaver: chop arcs.
  - Flail: a long whip arc, plus a horizontal spin ring on heavy f2. The ring sells "hits both sides" well.
  - Rapier: a straight streak, which is the right choice for a thrust.
- **In the scene.** All three weapons read at 2x in the Act 1 composite. The steel stands out from the brick.

## Fixes, by weapon

### Rapier (7.70)
1. **Smear edge (criteria 4 and 5).** The thrust streak has dark notch pixels along its underside near the tip, in attack1 f1, attack2 f1, attack3 f1 and heavy f2. At 6x they read as a broken lower edge or a stray dark dot under the blade. Fix: make the underside one clean run and remove the dark pixels inside the streak.
2. **The four thrusts look the same (criterion 9).** The combo plays attack1, attack2, attack1, attack3. All three hit frames are the same horizontal lunge, and their steel counts (87/88/87) confirm near-identical blades. The player cannot tell the hits apart. Fix:
   - attack2 f1: angle the blade 1 to 2 px upward (high line).
   - attack3 f1: angle it 1 to 2 px downward (low line), or give the streak a longer tail than attack1.
   - attack2 f3 and attack3 f4: make these recoveries differ so the hit after them reads as a reset.
3. **Smear tint (criterion 6).** The streak warms toward gold near the guard, which picks up the hilt colour. Keep it in the cool steel or white highlight ramp so the light reads as coming off the blade, not the hilt.

### Cleaver (7.85)
1. **Flat steel (criterion 6).** The blade is mostly one mid grey, with weak top-light on the spine and edge. This shows most at attack3 f2 and heavy f5, where the cleaver hangs at the feet and reads as a grey block or bucket. Fix:
   - Add a 1 px highlight on the top (spine) edge and the cutting edge.
   - Use a darker lower-right tone, giving 3 tones plus a highlight.
   - Keep the dark hole pixel visible in those two frames, as the icon shows it.
2. **attack2 copies attack1 (criterion 9).** Frames 1 to 3 of attack2 match attack1 (steel counts 178/85/83 against 178/85/80). Only f0 differs. For a 3-chop combo, the middle chop needs its own arc. Fix: in attack2 f1, put the smear on a shallower or diagonal path and the blade at a different angle, and end attack2 f2 on a different cleaver angle.
3. **Blade corner (criterion 4).** The lower-right corner of the blade has a stepped notch in attack1 f2 and attack2 f2. Fix: square it off, or make it one deliberate 1 px bevel.

### Chain Flail (7.70)
1. **Clipping and baseline (criterion 3). Highest priority. These are measured; confirm visually.**
   - attack3 f1, heavy f0 and heavy f4 have about 6 to 7 more opaque pixels on the cell edge than the Shortsword frames for the same body pose. The ball or its spikes appear to be cut off by the cell's bottom edge. Fix: raise the ball 2 to 3 px so its full spike silhouette fits inside the cell.
   - heavy f5 has 0 opaque pixels on the bottom row. The Shortsword heavy f5 has 2, and the cleaver heavy f5 has 4. The figure may have been lifted off the baseline, which would pop when played. Fix: check the foot position against the Shortsword f5.
2. **Chain length changes between frames (criterion 8).**
   - attack1 f1: the chain between handle and ball is about 2 px, so the ball almost touches the hand.
   - heavy f2 and attack3 f2: the chain is a long visible run.
   - The steel count drops to 31 to 33 in heavy f1 and f3, where the head is largely hidden.
   - The icon shows visible chain links.

   Fix: set one chain length, about 6 to 8 px, and keep it in every frame where the ball is out.
3. **Chain line quality (criterion 4).** On heavy f2 the diagonal chain from hand to ball is a thin line with uneven steps. Fix: use an even 1:1 or 2:1 pixel step, with alternating light and dark link pixels.
4. **Optional (criterion 9).** The attack1 f1 smear starts behind the head and runs about 200 degrees. That is longer than any other smear in the set, but it fits a flail, so I would keep it. Taper its start so it does not touch the hair outline.

## Top fixes overall
1. Flail: fix the ball clipped at the cell's bottom edge (attack3 f1, heavy f0, heavy f4), and check the baseline on heavy f5.
2. Rapier: give attack1, attack2 and attack3 different thrust angles or recoveries, and clean the dark notch pixels under the thrust streak.
3. Cleaver: give the attack2 swing its own frames 1 to 3, and add spine and edge highlights to the blade (worst at attack3 f2 and heavy f5).
4. Flail: one fixed chain length in every frame, drawn with even pixel steps.
