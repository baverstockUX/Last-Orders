# Critic B: Newcomer in-hand weapons (r6)

Rubric: art-bible Appendix A. Bar 8.0 overall, no criterion under 6. Frames are 0-based.
Inputs: r6 4x sheets, hit-frame 8x sheets, check.md, the strips (pixel checks with PIL/numpy/scipy), and the three 24x24 icons.
Automated: every strip is binary alpha, 16-17 colours, no off-palette pixels and no edge contact (check.md).

## Scores

| # | Criterion | Rapier | Cleaver | Chain Flail |
|:-|:-|:-:|:-:|:-:|
| 1 | Palette discipline | 8 | 8 | 8 |
| 2 | Silhouette and readability | 8.5 | 8.5 | 8 |
| 3 | Scale, grid, technical fit | 8 | 7.5 | 7.5 |
| 4 | Outline and line quality | 7.5 | 7.5 | 7.5 |
| 5 | Pixel cleanliness | 8 | 7 | 7.5 |
| 6 | Light, form, material | 8 | 8 | 8 |
| 7 | Value hierarchy | 8.5 | 8 | 8 |
| 8 | Style and set consistency | 8 | 8 | 7.5 |
| 9 | Animation | 7.5 | 8 | 7.5 |
| 10 | Originality and world fit | 8 | 8.5 | 8 |
| **Overall** | | **8.0 (pass, at the bar)** | **7.9 (fail)** | **7.75 (fail)** |

## Rapier: 8.0
What works: the high line (attack1 f1) and low line (attack2 f1) are clearly different at 1x. The deep thrust (attack3 f1) has the tip glint. Reach is consistent: the rightmost pixel is 107/106 in attack1 f1-f2, 115/112 in attack3 f1-f2 and 119/115/113 in heavy f2-f4, so the blade does not change length between frames. The gold loop hilt matches the icon's swept guard. The hand closes on the grip in every frame. The bright blade counts as the one smear on each hit frame.
Fixes (each lifts its criterion to 8):
- C4: the long diagonal blades in attack1 f1 and attack2 f1 have uneven stair steps (runs of 2-3-2-4 px) and a notched tip. Use a regular 1:3 (attack1) or 1:2 (attack2) step and end on a single clean tip pixel.
- C9: heavy f2 is almost a copy of attack3 f1 (same body, glint and line). Only 4 px more reach separates them. Make the coiled lunge read as heavier: lower the blade in heavy f1 into a drawn-back coil at waist height (today it points up and over the head, which reads as a cut, not a coil), and give heavy f2 a longer glint or a 2-3 px thrust streak behind the guard. That keeps one smear per swing and still separates it from attack3.

## Butcher's Cleaver: 7.9
What works: the chop, the rising cut and the overhead finisher each read at 1x, with one arc smear per swing. The head is big and consistent from frame to frame. The punched hole matches the icon (attack2 f1). The heavy has clear anticipation (f0-f1 overhead), then impact (f2), a planted blade (f3-f4) and recovery.
Fixes:
- C5/C3: there are detached smear fragments, which are orphan clusters (scipy label, 1-3 px): **attack2 f1 at (90,62)**, the bottom tail of the rising smear, and **heavy f2 at (78,33)**, the top tail of the impact smear. Join each one to its arc or delete it.
- C5/C4: the Candle-flashed head in **heavy f2** is a near-white slab that runs into both the smear and the front shin. There is no ink line between the head and the smear, so at 1x the weapon's shape is lost in the flash. Keep a 1 px ink or dark-steel edge on the head's leading and bottom edges, and keep the hole visible, so the cleaver still reads as a cleaver inside the flash.
- C4 (minor): the smear tails in attack1 f1, attack3 f1 and heavy f2 thin to a 1 px grey dotted line over 6-10 px. Shorten them, or step the width 3, 2, 1 with no broken pixels.

## Chain Flail: 7.75
What works: the attack3 f1 flat sidearm sweep is the best frame in the set: taut chain, flat crescent smear, ball lit from the top. The attack1 swing from overhead (f0) to low (f1) reads, and f2-f3 show follow-through. The overhead spin ring in heavy f2 is legible at 1x.
Fixes:
- C9/contact: in **heavy f2** the haft stands straight up out of the crown of the head (through the shared grey wedge), and I could not see a hand or forearm on it at 8x. The weapon looks like it grows out of the skull. Draw at least the fist (2-3 px of skin plus ink) at the base of the haft, or tilt the haft so it starts at a visible hand above the head. Re-check heavy f3, which has the same overhead grip.
- C5: in **attack1 f1** the bottom spike of the ball is drawn as a 2 px near-white drip below the ball. It reads as a stray or a drip, not a spike. Make it steel with a single highlight pixel, matching the other spikes. Also **attack2 f1 at (98,69) and (99,67)**: detached smear-tail pixels. attack2 is not in the combo but ships in the strip, so clean them anyway.
- C8: the icon's haft is wood with a gold band. In hand (attack1 f0, attack3 f0, heavy f1) the short haft reads mostly grey. Use the wood ramp for the haft and keep steel only for the chain and ball, so the weapon matches its icon at 1x.
- C4: the chain links in attack1 f2-f3 and heavy f4-f6 are a uniform 1 px grey run. Alternate link and gap (or light and dark) every 1-2 px so the chain reads as links, not a rod.

## Light direction (all three)
The top key is consistent: steel heads are lit on top, and the smears carry the cream edge on the outer, leading side. I found no frame lit from below.

## Note on method
Hand contact was judged visually at 8x. The heavy-f2 flail grip finding should be confirmed against the layer source, because the shared body's raised arms may sit under the grey wedge.
