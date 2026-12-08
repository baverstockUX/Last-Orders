# In-hand weapon strips, round n5: critic B

Scope: Spear and Twin Daggers, attack_1, attack_2, attack_3 and heavy (128 x 80 cells, anchor
(64, 79)). Body pixels reused from the approved Shortsword strips are not scored against the
weapon. Timing is stretched per weapon from data, so shared frame counts and frame_ms are not
treated as faults. Calibration: rapier attack_1, cleaver heavy, chain flail heavy and warhammer
heavy closeups (about 8.0 to 8.3).

Method: 6x closeups for every anim, plus a pixel diff of each key frame against the matching
Shortsword frame (attack_1 f1, attack_2 f1, attack_3 f1, heavy f2, heavy f3) to locate weapon
pixels. Coordinates below are cell pixels, x right and y down, frames 0-based.

Automated check (check.md): all eight strips binary alpha, 16 to 17 colours, 0 off-palette, 0
edge pixels. Pass.

Pipeline note (not scored): the Spear and Twin Daggers strips have no `.import` sidecar yet,
unlike the Shortsword strips. Open the project once in the editor so they import with the same
pixel-art settings (no filter, no mipmaps) before integration.

---

## Spear: 8.1 / 10 (ships from this critic)

The Spear does its job: a long, readable thrust weapon. The leaf head uses three steel tones
plus a Bone glint and a 2 px Straw socket ring that matches the icon. The shaft is a clean
two-tone Wood line (Wood top, darker Wood under) inside a 1 px Ink outline. Hit frames reach
x117 to x121 against the Shortsword's x~95, so the reach difference reads at 1x. Attack_1 and
attack_2 alternate a level and a slightly falling thrust. The heavy has a proper overhead
wind-up on f1, the longest reach of the set on f2 (tip at about x121, 6 px clear of the edge)
and a settled hold on f3. It sits level with the calibration weapons. The remaining gap is the
motion lines in the held heavy frame, which still hug the shaft (the n4 note).

| # | Criterion | Score | Note |
|:-|:-|:-|:-|
| 1 | Palette discipline | 8.5 | Wood, steel and a Straw socket used correctly; Bone held back for the glint and streaks. |
| 2 | Silhouette and readability | 8.5 | Reach is the dominant trait and it reads in every hit frame. |
| 3 | Scale, grid and technical fit | 8 | Clean check; tip stays inside the cell; import sidecars pending (pipeline note). |
| 4 | Outline and line quality | 8 | Straight shaft steps are even; streaks have flat ends. |
| 5 | Pixel cleanliness | 7.5 | Heavy f2 stacks streaks directly on the shaft outline and leaves a floating Straw block by the face. |
| 6 | Light, form and material | 8 | Wood and steel clearly different; top light consistent along the shaft. |
| 7 | Value hierarchy in context | 8 | Bone glint at the tip leads the eye to the hit point. |
| 8 | Style and set consistency | 8 | Matches the Rapier's thrust language and the set's line weight. |
| 9 | Animation | 8 | Clear anticipation on heavy f1; finisher too close to attack_1 (fix 2). |
| 10 | Originality and world fit | 8 | A plain, workmanlike boar-spear that suits the Newcomer. |

### Fixes (Spear)

1. **heavy f2 (held): lift the motion lines off the shaft.** The shaft occupies y51 to y54 (Ink,
   Wood, dark Wood, Ink) from about x80 to x105. Streaks currently sit on y48 and y50 (x91 to
   x105) and y55 to y56 (x92 to x105), so y50 and y55 touch the shaft's Ink outline and the
   bundle reads as one thick pole. There is also a 5 px Straw run at (86 to 90, 49), 2 px in
   front of the face outline. Keep one streak above at y47 and one below at y58, each about 14
   px long (x90 to x104), Straw at the tail and Bone at the front, tapered to 1 px at both ends.
   Delete the rows at y48 to y50 and y55 to y56 and the Straw run at y49. That leaves a clean
   2 px gap of background on each side of the shaft, as on the Rapier.
2. **attack_3 f1 (finisher): make it a different thrust from attack_1 f1.** Both put the head at
   about x104 to x118, y45 to y54, on the same line, so the combo's ending does not read as an
   ending. Either push the finisher head 4 px further (tip at about x122) or raise its line by
   2 to 3 px so the head sits at about y42 to y50. Then let the two diagonal streak groups
   (upper about (81, 51) to (107, 46), lower about (93, 55) to (103, 52)) converge on the new
   tip, so they form a single chevron, not two separate staircases.
3. **attack_1 f1 and attack_2 f1: taper the short streaks.** The 5 px Bone streaks (attack_1 f1
   at about x102 to x106, y49 and x101 to x105, y55) end square and touch the head's Ink
   outline. Move each 1 px off the outline and drop the first and last pixel to Straw so they
   taper like the calibration smears.
4. Minor: heavy f3 keeps a Straw rim run along the top of the shaft at about (86 to 90, 51)
   that reads as part of the shaft; turn it to Wood so the rim stays on the arm.

Top 3: fixes 1, 2 and 3.

---

## Twin Daggers: 7.7 / 10 (returns to clean-up)

Real progress since n4. The far-hand reverse-grip blade is now about 8 px (attack_1 f1 about
x59 to x67, y54 to y57) with a Straw guard at the fist, so the pair reads as matched. The
attack_3 finisher blade has been cut to about 6 to 7 px (x82 to x88, y52 to y53). Light attacks
have quick, small crescents that suit five fast cuts, and heavy f0 to f1 shows both blades
loading. What keeps the set under the bar is the heavy's held frame: the crossing slash still
does not cross. It is the one frame the game holds for the whole heavy, and it is the X on
the icon. Two n4 smear-tidy notes (attack_2 tail, attack_3 head contact) also remain.

| # | Criterion | Score | Note |
|:-|:-|:-|:-|
| 1 | Palette discipline | 8 | Steel, Straw guard and Bone smears used correctly. |
| 2 | Silhouette and readability | 7 | Light cuts read; heavy f2 reads as a slash running into a crescent, not an X. |
| 3 | Scale, grid and technical fit | 8 | Clean check; import sidecars pending (pipeline note). |
| 4 | Outline and line quality | 7.5 | Flat smear ends on attack_2 f1 and attack_3 f1. |
| 5 | Pixel cleanliness | 7.5 | Smear contact with the hair outline on attack_3 f1; blocky steel tail on attack_2 f1. |
| 6 | Light, form and material | 7.5 | Near-hand blade on attack_1 f1 fuses into its smear, so the steel loses its tones. |
| 7 | Value hierarchy in context | 7.5 | Heavy f2 far slash is Bone over the Straw cape and skin for most of its length. |
| 8 | Style and set consistency | 8 | Blade lengths now matched; fits the set. |
| 9 | Animation | 8 | Snappy and light; good two-blade load on heavy f0 to f1. |
| 10 | Originality and world fit | 8 | A cutpurse's pair; suits the Newcomer. |

### Fixes (Twin Daggers)

1. **heavy f2 (held): carry the far slash through the crescent.** The far-hand slash runs from
   about (65, 59) down to (86, 69) and stops at the near crescent (x84 to x88, y57 to y78),
   making a K or arrowhead join at about (85, 68). The diagonal should keep going: extend it
   4 to 6 px past the crescent to about (92, 72), taper the end to 1 px, and pull its start up
   and forward to about (70, 55) so less of it lies over the torso. Raise the crossing point to
   the crescent's middle at about (86, 64) by shifting the whole diagonal up 3 to 4 px. Each
   stroke then runs past the other and the frame shows the X.
2. **heavy f2: separate the far slash from the cape and skin.** Wherever it still lies over the
   body after fix 1 (about x66 to x80), give it a continuous 1 px Ink underside so the Bone
   holds 3:1 against the Straw cape and light skin. Right now the Ink edge is broken at about
   (69 to 73, 59 to 60), where Straw and Bone touch.
3. **attack_3 f1 (finisher): clear the head and taper the smear's tail.** The smear's rear end
   meets the hair outline at about (78, 41) to (82, 43). Start it 1 px clear of the outline.
   Its lower end finishes as a flat 6 px Bone edge at about x90 to x95, y51 just above the
   blade. Taper that end to a 1 px point over 4 px so it hands off cleanly to the blade tip at
   about (88, 52).
4. **attack_2 f1: finish the smear tail.** The upward crescent still ends in a 2 to 3 px wide
   light-steel block at about x88 to x91, y54 to y57. Taper it over 4 px to a single pixel at
   about (89, 58), as asked in n4.
5. **attack_1 f1: let the near blade show before the smear.** The blade (Pewter x74 to x76 and
   light steel x77, y64 to y67) runs straight into the Straw edge and Bone body of the smear at
   x78 to x86, so the steel is about 4 px and fuses with the smear. Put 1 px of Ink at x78 on
   y64 to y67 between blade and smear, and keep the Bone tip glint at the blade end, so the
   dagger keeps its three tones.

Top 3: fixes 1, 2 and 3.

---

## Shared notes

- Spear ships from this critic at 8.1. Fix 1 is the last of the n4 shaft note and is worth doing
  before lock.
- Twin Daggers is at 7.7. The blade-length work landed. Fix 1 (a true crossing in heavy f2,
  with both strokes running past each other) is the single change most likely to lift it past
  8.0, with fixes 2 and 3 as polish.
- No text, watermarks or IP resemblance in either set.
