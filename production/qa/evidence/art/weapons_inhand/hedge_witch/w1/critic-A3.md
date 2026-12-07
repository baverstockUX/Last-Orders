# Critic A3: Hedge Witch in-hand strips, round w1

Scope: chain_flail and twin_daggers, scored against the 8.0 bar, judged against the passed Newcomer versions (n8 closeups) and her own staff strips. Body pixels are from the approved rig and are not scored on their own merits.

Evidence read: check.md, chain_flail_4x.png, twin_daggers_4x.png, closeup attack_1 and heavy part1 for both weapons, n8 calibration closeups (twin_daggers attack_1, chain_flail heavy part1), twin_daggers_act1_held_2x.png. Art bible section 5.4 was not read (no search tool available in this run and a tight call budget); smear comments are made against the passed Newcomer smears instead.

Coordinates are cell-local (128x80), frames 0-based, measured off the 6x closeups; treat them as accurate to about +/-2 px.

check.md: all 8 strips are clean on palette (0 off-palette, 19 to 20 colours), binary alpha, no opaque pixels on left, right or top cell edges. Technical fit is not in question for either weapon.

## chain_flail

| Criterion | Score |
|---|---|
| Palette | 8.5 |
| Silhouette | 8.0 |
| Technical fit | 9.0 |
| Outline | 8.0 |
| Pixel cleanliness | 8.0 |
| Light and form | 8.0 |
| Value hierarchy | 8.5 |
| Set consistency | 8.0 |
| Animation | 7.5 |
| Originality | 7.5 |
| **Mean** | **8.10** |

**Verdict: ships (8.10 >= 8.0), narrowly.**

Strengths: the spiked ball is the brightest, hardest-edged shape in every frame and reads instantly against her green and violet, even at gameplay scale. The hit frames (attack_1 f1, heavy f2) match the Newcomer's flail in ball size, chain value and the cream and gold smear, so the set holds together. The chain-length reach is noticeably shorter than her staff, which correctly tells the player the weapon has changed.

Weaknesses: the overhead whirl in heavy f1 reads as a halo round her hood rather than something her hand is swinging; the anticipation in attack_1 f0 leaves the ball floating with no chain; recovery frames hold the chain in a rigid hook that echoes the staff crook instead of hanging.

Top 3 fixes:
1. **heavy f1, whirl ring:** the ring spans roughly x 37-94, y 21-30 and runs straight through the hood crown at about (52-62, 26-29), with no raised forearm visible. Compare n8 heavy f1, where the ring sits clear above a raised fist. Lift the ring 6 to 8 px (to about y 13-21), draw the raised hand and forearm to its centre at about (62, 22), and put the back half of the ring behind the hood layer so the hood tip at about (40-46, 33-38) is not cut.
2. **attack_1 f0, ball:** the ball sits at about (31-36, 33-43) and touches the hood-tip outline at about (37, 38), with no chain visible back to the hand. It reads as a growth on the hood. Either open a 2 px gap from the hood outline and show 3 to 4 chain links running back towards the hidden hand, or move the wind-up to the low-back position used in heavy f0 (ball at about (38-44, 62-70)).
3. **attack_1 f3 (and the matching attack_3 f4 recovery):** the chain rises from the hand at about (76, 52) in a stiff upward hook to the ball at about (85-93, 37-46). A flail in recovery should sag. Drop the ball to about (86-92, 52-58) below the hand with a slack catenary chain, which also stops the shape rhyming with the staff crook it replaces.

## twin_daggers

| Criterion | Score |
|---|---|
| Palette | 8.5 |
| Silhouette | 7.0 |
| Technical fit | 9.0 |
| Outline | 7.5 |
| Pixel cleanliness | 7.5 |
| Light and form | 7.5 |
| Value hierarchy | 7.0 |
| Set consistency | 8.0 |
| Animation | 7.5 |
| Originality | 7.5 |
| **Mean** | **7.70** |

**Verdict: does not ship (7.70 < 8.0).**

Strengths: the blades, smears and timing match the passed Newcomer daggers, and the heavy X slash gives the heavy a distinct read at gameplay scale (visible in act1_held). The palette is correct.

Weaknesses: the problem is context rather than code. The Newcomer is compact, with a dark body and light-skinned arms, so his 5 to 7 px blades stand out against him. The Hedge Witch is a large cloak-and-robe mass, so the same blades disappear into the green and violet. In act1_held, the smear carries the whole read and the daggers themselves are barely visible. The back-hand dagger rests over the satchel and cloak in most frames, which adds clutter without adding information. The heavy wind-up puts a blade over the hood.

Top 3 fixes:
1. **attack_1 f1 (hit frame, and the matching attack_2 and attack_3 hit frames), front blade versus smear:** the blade at about (78-86, 51-53) runs into the inner edge of the smear at about (80-94, 35-55) and fuses with it, so the weapon itself does not read. Lengthen the blade by 2 px, give its underside a 1 px dark outline so it separates from the lavender sleeve, and start the smear 2 px beyond the tip.
2. **heavy f1, wind-up:** the raised dagger at about (50-56, 28-33) is painted over the hood crown and reads as hood noise. The back dagger at about (45-52, 59-62) sits over the satchel. Move the raised blade clear of the hood silhouette (above y 24, or behind the hood layer with only the tip showing) and give it a highlight pixel. Angle the low blade so it reads against the background rather than against the satchel.
3. **heavy f2, X slash:** the cross at about (80-97, 35-57) is two straight, constant-width cream strokes that start about 2 to 3 px clear of the blade tip at about (83, 45). It has no taper and no warm edge, unlike the cream and gold two-tone arcs in her other smears and in the Newcomer's. Anchor one stroke to the blade tip, taper both ends to 1 px, and add the gold edge row on the trailing side so it belongs to the same smear family.

## Summary

| Weapon | Mean | Verdict |
|---|---|---|
| chain_flail | 8.10 | Ships |
| twin_daggers | 7.70 | Does not ship |
