# Critic A: Newcomer in-hand weapon strips (r7)

Scope: `char_newcomer_{rapier,cleaver,chain-flail}-{attack1,attack2,attack3,heavy}_strip0N.png`.
Evidence read: `check.md`, `<weapon>_4x.png`, `<weapon>_hit-frames_8x.png`, `<weapon>_act1_2x.png` (all three).
Rubric: art bible Appendix A, with 4.3, 4.6 rule 3, 5.4, 5.5, 8.2. Frames are 0-based.
Things the brief puts out of scope and that I did not mark down: stretched playback, the held frame, reused body poses, and the grey wedge on the shared heavy body.

Automated check: every strip passes (frame counts and ms match 5.5, binary alpha, 0 off-palette, 16 to 17 colours, no opaque pixels on the cell edges).

## Scores

| # | Criterion | Rapier | Cleaver | Chain Flail |
|:-|:-|:-:|:-:|:-:|
| 1 | Palette discipline | 8 | 8 | 8 |
| 2 | Silhouette and readability | 8 | 9 | 7 |
| 3 | Scale, grid and technical fit | 9 | 9 | 9 |
| 4 | Outline and line quality | 7 | 7 | 7 |
| 5 | Pixel cleanliness | 7 | 8 | 7 |
| 6 | Light, form and material | 7 | 8 | 7 |
| 7 | Value hierarchy in context | 8 | 8 | 8 |
| 8 | Style and set consistency | 8 | 8 | 7 |
| 9 | Animation | 7 | 8 | 7 |
| 10 | Originality and world fit | 8 | 8 | 8 |
| | **Overall (mean)** | **7.7** | **8.1** | **7.5** |

No criterion is below 6. **Cleaver passes (8.1). Rapier (7.7) and Chain Flail (7.5) go back for clean-up.**

## Rapier: 7.7 (FAIL)

What works: the cup-hilt and long 1 px blade make it clearly a different weapon from the Shortsword at 1x. You can tell the high line (attack1 frame 1) from the low line (attack2 frame 1) by the blade angle. The heavy has a strong structure: a coil with the blade back over the head (frame 1), then a full-extension lunge with a cross glint (frame 2) held through frames 3 and 4. In the Act 1 scene it reads well against the dark brick.

Fixes:
1. **heavy frame 2 (outline, cleanliness):** the quillon is drawn as a separate 3 to 4 px bar floating about 1 px above the hand and guard. Join it to the cup-guard, or remove it. At the moment it reads as a stray mark right on the most important frame.
2. **attack2 frame 1 (cleanliness):** there is a lone grey pixel between the face and the guard, just in front of the chin (8x panel, upper right). Delete it, or merge it into the guard as a 2 px cluster (5.4 minimum cluster).
3. **Thrust smear (animation, all hit frames: attack1 frame 1, attack2 frame 1, attack3 frame 1, heavy frame 2):** a bright blade on its own reads as a flash, not as motion. Add a 2 to 3 px wide Straw or Candle speed streak running back along the blade line from the guard for 6 to 10 px, with an Ink-free taper. That gives each thrust a real smear shape (5.4: exactly one smear frame per swing) and still keeps the round, smooth player-effect language (4.3).
4. **Rim on the weapon (light, 4.6 rule 3):** on frames where the blade is not flashed (for example attack1 frame 0, attack1 frame 3, attack3 frames 3 and 4, heavy frames 5 to 7), the blade is plain Pewter or Bone. Put a 1 px Straw W6 top edge on the blade's upper side so the weapon carries the Newcomer's rim, as the rule requires for the top of the weapon.
5. **Blade end (outline):** the Ink outline breaks unevenly at the tip on attack1 frame 1 and attack2 frame 1, where the last 2 to 3 px are unoutlined Candle. Either outline the tip consistently or end it on one deliberate Candle pixel inside the Ink.

## Cleaver: 8.1 (PASS)

What works: the boldest silhouette of the three. The heavy rectangular head with its hang-hole reads as a butcher's cleaver at 1x and at 50%. The arcs are correct: attack1 chops down, the attack2 frame 1 smear trails downward from a rising cut, and attack3 frame 0 makes a clear overhead wind-up. The heavy runs from the wind-up behind the head (frame 0), to overhead (frame 1), to the impact smear (frame 2), then plants (frames 3 and 4). It suits the tavern: it is a kitchen tool turned weapon.

Notes that would lift it further (not blocking):
1. **heavy frame 2 (outline):** the Candle-flashed head has lost its Ink outline on the lower left, so it merges with the front boot and the smear into one white mass at the bottom of the cell. Restore the 1 px Ink round the flashed head. If the pose allows, raise the head 1 to 2 px so a dark line separates it from the boot.
2. **attack2 frame 1 (line):** the smear ends in a square grey 2 x 3 block. Taper it in 3, 2, 1 runs like the other smears (8.2 curve steps).
3. **Weapon rim (4.6 rule 3):** add a 1 px Straw W6 line to the cleaver's spine (top edge) on its non-flashed frames.

## Chain Flail: 7.5 (FAIL)

What works: the spiked head reads as a flail at 1x in scene, and the attack3 frame 1 sidearm sweep is the clearest frame in the set. The heavy's idea, a ring round the head that hits both sides, is right for the description.

Fixes:
1. **attack1 frame 1 (cleanliness, animation):** the smear is in two parts. The main arc ends at the head, and a separate 3 x 4 Candle fragment sits under the head on the feet row. Join them into one continuous arc that ends at the head, or delete the fragment.
2. **attack2 frame 1 (cleanliness):** a detached Candle rectangle sits above and left of the head. In the Act 1 composite it reads as a scrap of paper. Make it the start of the smear arc and attach it to the head, or remove it. (The strip is shipped even though the combo does not use it.)
3. **heavy frame 2 (silhouette):** the handle stands straight up through the ring, with a spiky shape at its tip and a chain running off to a second head on the right. At 1x it reads as a halo or a propeller with two heads. Keep one head: tilt the handle 30 to 45 degrees forwards, run the chain from its tip to the single head on the ring's front edge, and drop the spike at the handle tip. Give the ring's back half 1 tone darker (Bone N7 or Honey W5) so it reads as a horizontal ellipse passing behind the head and in front of it.
4. **Head consistency (set consistency, outline; all strips):** the head changes shape from frame to frame. Compare the 5-point star in attack1 frame 3 and attack3 frame 2 with the rounder head in heavy frames 5 to 7. Its single-pixel spikes break the 2 px cluster rule. Fix one head sprite (about 7 x 7: a 5 x 5 core plus four 1 x 2 spikes on the diagonals, 3 Pewter tones and a Candle highlight top-left) and reuse it rotated in 90-degree steps only.
5. **Chain physics (animation):** in the wind-ups (attack1 frame 0, attack3 frame 0, heavy frame 1) the chain is drawn as a straight rigid rod, so it reads like a mace. Draw it slack, as a 2 to 3 link sag. In recovery frames (attack1 frame 2 and frame 3, attack3 frame 3, heavy frames 5 and 6), let the head lag one frame behind the hand. That follow-through is the dominant trait of a flail.
6. **Material (light):** the head is close to a single flat Pewter. Use Ash N5 underneath, Pewter N6 for the mid tone, Bone N7 and a Candle pixel on top (key light from above, 4.6 rule 1). Give the top link of the chain a Straw rim.

## Shared observations

- None of the three weapons shows a consistent 1 px Straw W6 rim on the weapon's top edge (4.6 rule 3). Decide once for all weapon sets whether the rim applies to the weapon, and apply it.
- Value hierarchy in Act 1 is good for all three: the steel and Candle weapons are the brightest pixels in the composite, and the hero stays the warmest figure.
- Nothing resembles existing IP, and no text appears in any strip.
