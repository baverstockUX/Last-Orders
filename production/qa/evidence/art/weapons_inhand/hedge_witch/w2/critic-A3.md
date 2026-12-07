# Critic A3: Hedge Witch in-hand strips, round w2

Scope: chain_flail and twin_daggers, scored against the 8.0 bar, judged against the passed Newcomer versions (n8) and her own staff strips. Body pixels come from the approved rig and are not scored on their own merits.

Evidence read this round: check.md, chain_flail_4x.png, twin_daggers_4x.png, closeup attack_1 and heavy part1 for both weapons, twin_daggers_act1_held_2x.png, and my w1 report. The n8 calibration closeups were read in w1 and not re-read; the shared weapon code is unchanged for these two weapons apart from the dagger length. Art bible section 5.4 was not read (no search tool in this run, tight call budget); smear comments are made against the passed Newcomer smears and her staff smears.

Coordinates are cell-local (128x80), frames 0-based, measured off the 6x closeups (about 5.25 display px per cell px); treat them as accurate to about +/-2 px.

check.md: all 8 strips for these two weapons are clean on palette (0 off-palette, 19 to 20 colours), binary alpha, no opaque pixels on left, right or top cell edges. Technical fit is not in question.

## What changed since w1

- chain_flail attack_1 f0: fixed. The ball now sits at about (37-49, 14-25), clear above the hood crown (about y 26), with the chain drawn back to the raised hand at about (62, 27). It reads as a wind-up, not a growth on the hood. This was my w1 fix 2.
- chain_flail heavy f1: fixed. The whirl ring now spans about x 43-94, y 9-18, clear of the hood, with the raised forearm drawn up to its centre at about (66, 19). It now reads as a swing, not a halo. This was my w1 fix 1.
- chain_flail heavy f3: contact ticks added at about (87-91, 73-76) and (108-111, 73-76), and f5 now differs from f4. Good for impact read.
- chain_flail recovery (attack_1 f3, attack_3 f4, heavy f7): not changed. Still the rigid upward hook. This was my w1 fix 3.
- twin_daggers attack_1 f0 and heavy f1: fixed. The raised blade now clears the hood (about (54-60, 15-25) and (66-70, 11-23)). This was half of my w1 fix 2.
- twin_daggers off-hand: moved from the satchel to the chest, and both blades are 2 px longer. The satchel clutter is gone, but the chest position creates a new cluster (see fix 2 below).
- twin_daggers heavy f2 X slash: the strokes now meet the blade tip, but they are still constant-width cream with no taper and no gold edge. My w1 fix 3 is only partly addressed.

## chain_flail

| Criterion | w1 | w2 |
|---|---|---|
| Palette | 8.5 | 8.5 |
| Silhouette | 8.0 | 8.5 |
| Technical fit | 9.0 | 9.0 |
| Outline | 8.0 | 8.0 |
| Pixel cleanliness | 8.0 | 8.0 |
| Light and form | 8.0 | 8.0 |
| Value hierarchy | 8.5 | 8.5 |
| Set consistency | 8.0 | 8.0 |
| Animation | 7.5 | 8.0 |
| Originality | 7.5 | 7.5 |
| **Mean** | **8.10** | **8.20** |

**Verdict: ships (8.20 >= 8.0).**

The two hood collisions were the main silhouette faults and both are gone; the ball is the brightest, hardest-edged shape in every frame and reads instantly against her green and violet. The hit frames (attack_1 f1, heavy f2) keep the smear anchored to the ball at about (98, 43), matching the Newcomer flail. The remaining weaknesses are in the recovery and the heavy landing.

Top 3 fixes:
1. **attack_1 f3 (and attack_3 f4, heavy f7), recovery hook:** carried over from w1. The chain rises from the hand at about (74, 48) in a stiff hook to the ball at about (88-99, 34-47). A flail in recovery should sag. Drop the ball to about (86-94, 54-62), below the hand, on a slack catenary chain; this also stops the shape rhyming with the staff crook it replaces.
2. **heavy f3, ball versus contact ticks:** the ticks sit on the floor line at about (87-91, 73-76) and (108-111, 73-76), but the ball is at about (92-105, 56-69), so it hovers about 4 to 6 px above the impact it is meant to cause. Lower the ball so its bottom spike touches about y 75 between the ticks (centre about (99, 69)), or raise the ticks to flank the ball at its current height.
3. **heavy f1, whirl ring value:** the ring at about (43-94, 9-18) is a flat ellipse of even cream and gold, so its front and back halves read at the same depth. Darken the back arc (the upper row, about y 9-11) one step to the gold or mid tone and keep the front arc (about y 16-18) cream, so the ring reads as horizontal rotation rather than a hat brim.

## twin_daggers

| Criterion | w1 | w2 |
|---|---|---|
| Palette | 8.5 | 8.5 |
| Silhouette | 7.0 | 7.5 |
| Technical fit | 9.0 | 9.0 |
| Outline | 7.5 | 7.5 |
| Pixel cleanliness | 7.5 | 7.5 |
| Light and form | 7.5 | 7.5 |
| Value hierarchy | 7.0 | 7.5 |
| Set consistency | 8.0 | 8.0 |
| Animation | 7.5 | 8.0 |
| Originality | 7.5 | 7.5 |
| **Mean** | **7.70** | **7.85** |

**Verdict: does not ship (7.85 < 8.0).** Improved, but still below the bar.

The wind-ups now read cleanly above the hood, and the front blade in attack_1 f2 (about (77-89, 55-58)) reads clearly on its own. The core w1 problem persists in a smaller form: on her large cloak-and-robe mass the daggers are still carried by the smears rather than by the blades, and in act1_held the off-hand blade at the chest reads as a light fleck on the torso rather than a second weapon. The heavy X is still the weakest piece of effect work across her weapon set.

Top 3 fixes:
1. **heavy f2, X slash:** the cross at about (80-97, 34-55) now meets the blade tip at about (84, 44), but both strokes are constant-width cream with no taper and no warm edge, unlike the cream and gold two-tone arcs in her staff smears and the Newcomer's. Taper all four ends to 1 px, add a gold edge row on the trailing (lower-left) side of each stroke, and drop the stroke that crosses back over the blade near (80-84, 50-55) so the blade itself stays visible.
2. **heavy f0 and all chest-carry frames, off-hand blade:** in heavy f0 both blades are stacked across the chest at about (52-62, 50-57), on top of the hands, belt and sleeve, which makes a light-grey knot with no clear shape. The same off-hand blade at about (51-66, 47-53) in attack_1 f0-f2 and heavy f1/f3 lies horizontally across the green tunic. Angle the off-hand blade point-down, about 45 degrees, tip to about (54, 60), with a 1 px dark outline on its upper edge, so it reads as a held reverse-grip dagger rather than a stripe; in heavy f0 separate the two blades by at least 3 px.
3. **attack_1 f1 (and the matching attack_2 and attack_3 hit frames), front blade versus smear:** the blade at about (79-89, 50-53) still sits inside the smear's lower tail at about (80-94, 34-54), so blade and smear fuse at gameplay scale. Start the smear 2 px beyond the tip (lower end at about (92, 50)) and give the blade's underside a 1 px dark outline where it crosses the lavender sleeve at about (79-83, 53), so the weapon reads before the effect does.

## Summary

| Weapon | w1 mean | w2 mean | Verdict |
|---|---|---|---|
| chain_flail | 8.10 | 8.20 | Ships |
| twin_daggers | 7.70 | 7.85 | Does not ship |
