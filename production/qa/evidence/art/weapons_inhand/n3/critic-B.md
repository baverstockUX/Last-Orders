# Critic B: Newcomer in-hand weapons, set n3 (Warhammer, Spear, Twin Daggers)

Scope: weapon pixels only. Body poses come from approved strips and are not scored against the
weapon. Timing is not scored as a fault: the game stretches each strip to the weapon's own windows,
so the shared frame counts and frame_ms in check.md are accepted. Held frames are frame 1 of each
attack and frame 2 of the heavy. Warhammer attack_2 is unused and not scored.

Calibration: rapier attack_1, cleaver heavy and chain flail heavy (passed at about 8.0 to 8.3). I
re-viewed the cleaver heavy sheet: its heavy f2 is a pale, flash-lit head under a big crescent that
reaches the floor. I hold the three weapons below to that standard.

Method: I viewed the three hit-frames sheets, the closeups for warhammer attack_3, spear heavy
(part 1), twin daggers heavy (part 1) and cleaver heavy (part 1). I diffed every raw strip frame
against the matching Shortsword frame and against the other strips of the same weapon, and printed
pixel maps of each held frame. Coordinates are cell-local (x 0 to 127, y 0 to 79); frames are
0-based. I did not re-open the icons this round; icon remarks refer to the n2 reading.

check.md: all 12 strips pass (alpha 0/255, off-palette 0, no edge pixels, 16 to 17 colours).

| Weapon | n2 (B) | n3 (B) | Ship at 8.0 |
|:-|:-|:-|:-|
| Warhammer | 7.8 | 7.8 | No |
| Spear | 7.8 | 7.7 | No |
| Twin Daggers | 7.0 | 7.7 | No |

---

## 1. Warhammer: 7.8 / 10

Progress on two of the n2 notes. The attack_3 f1 smear now runs over the top (x77 to 85, y34 to
36) and lands on the top of the head (head now x95 to 101, y49 to 62, 4 px lower than n2), so the
blow reads as arriving from above. The attack_3 f0 head has moved up to chest height behind the
back (x41 to 52, y47 to 58). The heavy f2 head is now pewter (light pewter with mid and dark pewter,
x84 to 88, y63 to 74) rather than solid Candle, which is on par with the cleaver heavy. What still
holds it under 8: the finisher's held frame has a horizontal haft (y54 to 56, x84 to 95) on a
straight-arm lunge, so in silhouette it is a mallet held out at arm's length, not a slam; and the
head still changes shape between strips. With a two-hit combo, attack_3 is half of every light
string, so its held frame weighs heavily.

| # | Criterion | Score | Note |
|:-|:-|:-|:-|
| 1 | Palette discipline | 8 | Pewter ramp on the head, leather browns on the haft, Candle smear with a Straw inner edge. |
| 2 | Silhouette and readability | 7 | attack_1 and heavy read as hammer blows at 1x. attack_3 f1 still reads as a level reach with the head hanging off the haft. |
| 3 | Scale, grid and technical fit | 8 | Clean canvas, anchor and alpha; nothing clipped on y=79. |
| 4 | Outline and line quality | 8 | Head outlines closed; haft a clean line with an Ink underside. |
| 5 | Pixel cleanliness | 8 | No orphans; smear tails taper in grey as on the passed weapons. |
| 6 | Light, form and material | 8 | 3 tones plus highlight on the head in attack_1 f1 and attack_3 f1; heavy f2 now keeps pewter under the flash. |
| 7 | Value hierarchy in context | 8 | Smears and heads pop over the Act 1 background. |
| 8 | Style and set consistency | 7 | Head drift: tapers to 3 px at the bottom in attack_1 f1 (Ink x83 to 87 at y74, CCC at y75), a 7 x 13 rounded block in attack_3 f1, a narrow 5 px pale block in heavy f2. |
| 9 | Animation | 8 | Each move has its one smear; attack_3 f2 to f4 carry real follow-through down and forward. The f0 to f1 path still has a gap (see fix 3). |
| 10 | Originality and world fit | 8 | A plain forge hammer that suits the Newcomer. |

Mean 7.8. No criterion below 6.

### Fixes (Warhammer)

1. **attack_3 f1 (held finisher): angle the haft down.** Keep the approved arm and fist (about
   x84, y54). Run the haft down to a head centred near (99,65), so the head fills about x95 to
   102, y59 to 71 instead of x95 to 101, y49 to 62. Carry the existing smear's end (x96 to 103,
   y44 to 49) down the outside of the new head to about y58. The finisher then reads as a downward
   slam in silhouette, distinct from attack_1's low sweep.
2. **Lock one head design across all strips.** Use one flat-faced block of about 6 x 8 px with a
   2 to 3 px back spike (the icon's shape as read in n2). Apply it to attack_1 f1 (replace the
   tapered bottom at x83 to 87, y72 to 75, which reads as an axe bit), attack_3 f1, heavy f2
   (x84 to 88, y63 to 74, currently only 5 px wide) and the recovery frames attack_1 f2 to f3,
   attack_3 f2 to f4 and heavy f7.
3. **attack_3 f0 to f1: close the arc.** f0 holds the head behind the back at x41 to 52, y47 to
   58; f1's smear starts in front of the face at x77 to 85, y34 to 36. Extend the smear's grey
   tail back over the head to begin around x62 to 70, y28 to 32, or raise the f0 head to about
   x44 to 54, y30 to 40, so one continuous path joins the two frames (5.4).
4. **heavy f2: separate the head from the smear.** The head's right edge (Candle at x89) touches
   the smear with only a 1 px Ink column at x90. Make x89 Ink from y64 to y72 and keep Candle to
   the head's top row (y63) and leading corner, as the cleaver does.

---

## 2. Spear: 7.7 / 10

The spear is the cleanest of the three in line work: a 2 to 3 px shaft with a Straw rim on top, a
leaf head of about 10 x 5 px with pewter ramp and an Ink tip, and long reach in every held frame
(tip at x114 to 118). The read is right for long-reach thrusts. Two things hold it down. First,
the two most common attacks barely have a smear: attack_1 f1 has one 1 px Candle streak along the
shaft (x100 to 105, y49) and attack_2 f1 one 4 px and one 3 px streak (x97 to 100, y55; x100 to
102, y56), against stacked speed lines on attack_3 f1 and heavy f2. Second, the heavy is attack_3
with a patch: heavy f2 differs from attack_3 f1 in only 207 px, heavy f0 from attack_3 f0 in 132
px, and heavy f6 and f7 are pixel-identical to attack_3 f3 and f4. This is the same fault n2
flagged on the daggers' heavy.

| # | Criterion | Score | Note |
|:-|:-|:-|:-|
| 1 | Palette discipline | 8 | Wood ramp on the shaft, pewter head, Candle flash on heavy f2 per 5.5. |
| 2 | Silhouette and readability | 8 | Every held frame is an unmistakable long thrust at 1x. |
| 3 | Scale, grid and technical fit | 8 | Tip stops at x117 to 118, clear of the edge; clean alpha. |
| 4 | Outline and line quality | 8 | Shaft and head lines clean and consistent across strips. |
| 5 | Pixel cleanliness | 7 | Heavy f2 speed lines are broken into 2 to 3 px dashes stepping up the shaft (x61 to 75, y44 to 50); attack_1 f1's streak is 1 px thick. |
| 6 | Light, form and material | 8 | Head has pewter mid, light and dark; heavy f2 flash keeps grey in its lower rows (y45 to 47). |
| 7 | Value hierarchy in context | 8 | Head and Straw rim pop; the shaft sits under them correctly. |
| 8 | Style and set consistency | 7 | The heavy is not its own move, unlike all three passed weapons. |
| 9 | Animation | 7 | attack_1 f1 and attack_2 f1 lack a real smear (5.4: one smear frame per melee move). Heavy body order f0 lunge crouch, f1 upright overhead wind-up, f2 lunge reads as a pop. |
| 10 | Originality and world fit | 8 | A plain boar spear; fits. |

Mean 7.7. No criterion below 6.

### Fixes (Spear)

1. **heavy: make it its own thrust.** Today heavy f2 is attack_3 f1 tilted up (207 px different)
   and f6, f7 equal attack_3 f3, f4. For f2, draw a bigger lunge: the spear driven further and
   flatter with the tip at about x120 to 121 (still clear of the edge), the head flashed Candle,
   and a heavier smear of two or three stacked 2 px speed lines from about x70 to x106 at y44,
   y47 and y51. Redraw f5 to f7 as a recovery that drags the spear back low (head near x96 to
   104, y62 to 68) so it does not share attack_3's recovery.
2. **attack_1 f1 and attack_2 f1 (held): add the smear.** attack_1 f1: replace the single streak
   at x100 to 105, y49 with two 2 px thick Candle speed lines with Straw leading ends, one above
   the shaft (x86 to 104, y46 to 47) and one below (x88 to 102, y55 to 56), tapering into grey
   at the back ends, matching attack_3 f1's lines (about x87 to 102, y44 to 47). attack_2 f1: the
   same along its down-angled shaft, above it from about (86,52) to (104,58) and below it from
   about (88,60) to (102,64).
3. **heavy f2 speed lines: make them continuous.** The current dashes ("II", "III" stepping at
   x61 to 75, y44 to 50) read as noise at 1x. Draw two unbroken 2 px lines parallel to the shaft,
   each tapering to a single grey pixel at the back end, and end them 3 px behind the head.
4. Minor: heavy f0 uses the lunge-crouch body and f1 the upright overhead wind-up. If another
   approved heavy f0 body exists (the cleaver's), use it so f0 to f1 does not pop.

---

## 3. Twin Daggers: 7.7 / 10

The biggest gain of the set. All three blocking n2 fixes are done. attack_2 f1 now has a proper
outside crescent (Candle x89 to 93, y38 to 57, 3 to 4 px thick with a Straw inner edge and a
grey tail) and the blade sits above the fist, pointing up and forward (x78 to 85, y39 to 50). The
primary blade in attack_1 f1 is now 3 px wide with pewter, light pewter and Straw (x76 to 82, y63
to 69). The heavy is no longer attack_3: it uses the passed weapons' overhead heavy body, with
both blades raised in f1 and a floor-reaching crescent in f2 (x83 to 88, y56 to 78) much like the
cleaver's. What remains: the heavy's crossing slash barely reads, and the primary dagger is much
longer in attack_3 than elsewhere.

| # | Criterion | Score | Note |
|:-|:-|:-|:-|
| 1 | Palette discipline | 8 | Pewter blades, leather grips, Candle smears with Straw inner edges. |
| 2 | Silhouette and readability | 8 | Every held frame reads as a cut at 1x; attack_1 and attack_2 alternate clearly. |
| 3 | Scale, grid and technical fit | 8 | Clean. |
| 4 | Outline and line quality | 7 | Blade diagonals are clean but the reverse-grip blade at the chest is a thin pewter line on the tunic with no Ink on its lower side (attack_1 f1 x58 to 64, y55 to 60). |
| 5 | Pixel cleanliness | 8 | No orphans; clusters 2 px or more now. |
| 6 | Light, form and material | 7 | Blades carry 2 to 3 tones; still too small to read as steel against the tunic in heavy f2. |
| 7 | Value hierarchy in context | 8 | All held-frame smears pop. |
| 8 | Style and set consistency | 7 | Primary blade length drifts: about 7 px in attack_1 f1 (x76 to 82) but about 12 px in attack_3 f1 (x87 to 99, y51 to 53), which reads as the shortsword. |
| 9 | Animation | 8 | Each move has its smear; the heavy is a distinct move with a clear tell in f1. |
| 10 | Originality and world fit | 8 | A cutpurse's pair, reverse grip at the chest; suits the Newcomer. |

Mean 7.7. No criterion below 6.

### Fixes (Twin Daggers)

1. **heavy f2 (held): make the crossing slash read as an X.** The far-hand slash is a short
   Candle streak of 7 px (x60 to 66, y57 to 63), half hidden by the near arm, and it never meets
   the main crescent (x83 to 88, y56 to 78). Run it as a 3 px thick arc from about (56,52) down to
   about (86,72), so it crosses the main crescent near x84 to 87, y68 to 72, tapering at both ends
   with a Straw inner edge. Show the reverse-grip blade's tip beyond the body at its end with an
   Ink outline. The heavy's defining trait, both blades, then reads in the held frame.
2. **attack_3 f1 (finisher): shorten the blade to the dagger.** Trim the blade at x87 to 99,
   y51 to 53 to about 7 to 8 px (tip near x94), keep the Ink tip and the light-pewter edge, and end
   the smear (now ending near x96 to 99, y48 to 50) at the new tip. Check attack_3 f2 for the same
   length (blade runs to about x98).
3. **attack_3 f1: make the finisher's arc the biggest.** Its smear spans about x81 to 99, y39 to
   50 (12 px tall) against attack_1 f1's 21 px tall crescent (x79 to 86, y50 to 70). Start it
   higher and further back, about (74,32), and widen its middle to 4 to 5 px, so the fifth cut
   reads as the finisher (5.5).
4. Minor: give the chest dagger an Ink lower edge in all frames where it lies over the tunic
   (for example attack_1 f1 x58 to 64, y56 to 61), so it separates from the teal cloth at 1x.

---

## Shared notes

- All three are now within 0.3 of the bar and each is one focused pass away: Warhammer, the
  finisher's haft angle and one head design; Spear, real smears on attack_1 and attack_2 and its
  own heavy; Twin Daggers, the heavy's X and the attack_3 blade length.
- Keep Candle flashes on heavy f2 to edges and glints so the material survives, as the cleaver
  and the n3 warhammer now do.
