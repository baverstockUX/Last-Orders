# Critic B: Newcomer in-hand weapons, set n1 (Warhammer, Spear, Twin Daggers)

Rubric: art bible Appendix A, with 4.3, 4.6, 5.4, 5.5 and 8.2. Body pixels reused from the approved
Shortsword strips are not scored against the weapon. Calibration: rapier attack_1, cleaver heavy and
chain flail heavy (about 8.0 to 8.3). Ship bar: 8.0 overall, no criterion below 6.

Held frames judged most heavily: attack_1/2/3 frame 1, heavy frame 2 (0-based). Pixel positions
are cell-local (x 0 to 127, y 0 to 79). Measured with PIL on the raw strips in
`assets/art/sprites/newcomer/`.

Automated check (check.md): every strip has binary alpha, 16 or 17 colours, 0 off-palette pixels
and nothing on the left, right or top edges. Frame counts and timings copy the Shortsword table.

| Weapon | Overall | Verdict |
|:-|:-|:-|
| Warhammer | 7.4 | Return for clean-up |
| Spear | 7.6 | Return for clean-up |
| Twin Daggers | 6.7 | Return for clean-up (criteria 2 and 9 below 6) |

---

## 1. Warhammer: 7.4 / 10

The wind-ups are good: attack_1 f0 and heavy f0/f1 raise the hammer high, and the weight comes
across. But the head is small and changes shape from frame to frame. In the held frames it melts
into the smear and is clipped by the floor row. The heavy also cannot be told apart from the finisher.

| # | Criterion | Score | Note |
|:-|:-|:-|:-|
| 1 | Palette discipline | 8.0 | Steel and wood ramps used correctly. No Candle flash on the head in heavy f2 (5.5). |
| 2 | Silhouette and readability | 7.0 | Hammer reads at 1x in the wind-ups. In held frames the head merges into the smear. Heavy and finisher silhouettes match. |
| 3 | Scale, grid and technical fit | 7.0 | Canvas, anchor and alpha correct. The head runs into y=79 and is cut off (no bottom outline). |
| 4 | Outline and line quality | 6.5 | Head loses its Ink outline where it touches the smear (attack_1 f1, attack_3 f1, heavy f2). Flat cut on the floor row. |
| 5 | Pixel cleanliness | 7.5 | No noise. Head shape drifts between frames. |
| 6 | Light, form and material | 7.5 | Wood haft and steel head clearly separate, with a top-lit face. No Straw rim along the top of the head. |
| 7 | Value hierarchy in context | 8.0 | Pale steel head stands out against the dark wall. |
| 8 | Style and set consistency | 7.5 | Head is about 7x9 px, too small next to the icon's broad sledge. Lighter than the cleaver feels. |
| 9 | Animation | 7.0 | Good anticipation. Heavy f2 differs from attack_3 f1 by only 216 px, all in the smear box (62,40)-(91,69). Hammer pose is the same. |
| 10 | Originality and world fit | 7.5 | Plausible tavern-brawler sledge. Nothing derivative. |

### Fixes (Warhammer)

1. **heavy f2 (held), attack_3 f1:** Give the head a closed 1px Ink N1 outline on its leading
   (right) side, around x 86 to 91, y 70 to 79, so it separates from the cream smear. In heavy f2
   only, recolour the head's face to Candle N8 for the 5.5 flash.
2. **heavy f2 vs attack_3 f1:** Make the heavy its own move. Change the hammer pose, not just the
   smear: either a wider overhead arc ending further forward (head near x 96 to 104) or a
   two-handed ground strike with a 2 to 3 px impact chip at the floor. At the moment the only
   difference is inside (62,40)-(91,69).
3. **Floor clipping:** The head is cut by the cell bottom with no Ink edge on y=79 in attack_3 f2
   (x 81 to 89), heavy f3 (x 74 to 81) and heavy f4 (x 79 to 90). Raise the head 1 px and close it
   with Ink on its lowest row. You may also add a small Ink-outlined impact crack, but do not leave a
   flat-cut head.
4. **Head shape across all strips:** Lock one head design that matches the icon. It should have a
   broad flat striking face and a tapered back. Size about 8x10 px with a 2 px Straw W6 rim along
   the top edge. Right now attack_1 f0 (head about x 52 to 59, y 22 to 30) reads as a diamond/axe,
   while attack_1 f3 is a vertical block.
5. **attack_1 f1 (held):** The head at the smear's lower end (about x 88 to 95, y 70 to 79) has no
   Ink on 67 edge pixels shared with the smear. Re-outline the head so the smear tucks in behind it.
6. Minor: attack_2 is unused in game, so spend no time polishing it. Just apply fix 4 so a stray
   preview does not contradict the set.

---

## 2. Spear: 7.6 / 10

This is the cleanest of the three. The thrusts are long and level (tip at x 118 to 124 with a 3 to
4 px margin). The low trailing guard in attack_1 f0 sells the reach, and the line quality matches
the rapier. Two things hold it back. The heavy is a byte-for-byte copy of the attack_3 active
frames. And the spearhead is a 3 to 4 px nub, far from the icon's leaf blade with a brass collar.

| # | Criterion | Score | Note |
|:-|:-|:-|:-|
| 1 | Palette discipline | 8.0 | Wood ramp with Straw highlight, steel tip. No Candle flash on heavy f2. |
| 2 | Silhouette and readability | 7.5 | Reach is obvious at 1x. The tip is too small to read as a blade, so it looks like a staff. |
| 3 | Scale, grid and technical fit | 8.0 | Correct canvas and anchor. Tip clears the right edge. |
| 4 | Outline and line quality | 8.0 | Clean, consistent shaft diagonal in f0 and f3. |
| 5 | Pixel cleanliness | 8.0 | Thrust streak above the shaft is 1 px thin in places. |
| 6 | Light, form and material | 7.5 | Shaft lit on top. The tip has no highlight and no socket. |
| 7 | Value hierarchy in context | 8.0 | Reads cleanly over the wall. |
| 8 | Style and set consistency | 7.5 | Close to the rapier in quality, but the head does not match the icon. |
| 9 | Animation | 6.5 | heavy f2 and f3 are IDENTICAL to attack_3 f1 and f2. Light held frames are all the same level line. |
| 10 | Originality and world fit | 7.0 | Generic pike with no Tale detail. The icon's brass binding is missing. |

### Fixes (Spear)

1. **heavy f2 and f3:** These are pixel-identical to attack_3 f1 and f2, so the heavy has no read of
   its own. Redraw the heavy's active pair. Suggested: a two-handed braced thrust with a longer
   streak and a 2 px wider smear fan at the tip. heavy f2 must also carry the Candle N8 flash on
   the spearhead (5.5).
2. **Spearhead, every frame:** Grow it to the icon's leaf blade. That means about 7 to 8 px long
   and 3 px tall at the widest, with an Ink outline, a steel ramp and a Straw/brass 2 px socket band
   behind it. In the held frames the head sits about x 112 to 118, y 42 to 45 (attack_1 f1) and
   about x 118 to 124 (attack_3 f1). Keep the tip no further right than x 124.
3. **attack_1 f1 and attack_2 f1 thrust streaks:** The pale streak above the shaft (about x 76 to
   100, y 39 to 41 in attack_1 f1) breaks into 1 px runs. Rebuild it as 2 px minimum clusters that
   taper towards the tip (5.4 minimum cluster).
4. **attack_3 f1 (finisher):** Set it apart from attack_1 f1. Angle the shaft 1 to 2 px upward over
   its length, or extend the lunge, so the finisher reads as the biggest move of the combo (5.5,
   "biggest arc").
5. Minor: add a 1 px Straw W6 top rim along the shaft in the held frames to finish the 4.6 rim on
   the "top of weapon".

---

## 3. Twin Daggers: 6.7 / 10

At 1x the weapon barely exists. The blades are 1 px wide and 3 to 5 px long, and they often lie
inside the arm silhouette. The second dagger only appears in attack_2, so the "twin" identity
never shows in the opener or the finisher. The held frame of attack_2 has no smear at all.

| # | Criterion | Score | Note |
|:-|:-|:-|:-|
| 1 | Palette discipline | 8.0 | Correct steel and tan grip colours. No Candle flash on heavy f2. |
| 2 | Silhouette and readability | 5.5 | Blades vanish at 1x. attack_2 f1 blade sits inside the forearm. The twin read is absent. |
| 3 | Scale, grid and technical fit | 7.5 | Technically clean. Body f2 of attack_3 and heavy f4 lifts off the floor row (inherited). |
| 4 | Outline and line quality | 6.5 | Blades are outlined on one side only where they cross the arm. |
| 5 | Pixel cleanliness | 7.0 | Single-pixel blade runs. Stray tan pommel spike in attack_2 f2. |
| 6 | Light, form and material | 6.5 | Blades too small to carry 3 tones plus highlight. Grip and blade blur together. |
| 7 | Value hierarchy in context | 6.5 | The eye goes to the scarf and the smear, not the weapon. |
| 8 | Style and set consistency | 7.0 | Detail level is below the rapier and cleaver. Does not match the icon's crossed pair. |
| 9 | Animation | 5.5 | attack_2 f1 (active) has no smear (5.4 breach). heavy f2 differs from attack_3 f1 by only 73 px. Frame data does not follow 5.5's dagger row (see fix 6). |
| 10 | Originality and world fit | 6.5 | Fits, but generic. Nothing ties it to the icon's tan-wrapped grips. |

### Fixes (Twin Daggers)

1. **attack_2 f1 (held):** Add the smear. Only 1 non-Ink edge pixel exists, so there is effectively
   none. Draw an upward reverse-grip arc trailing the blade, about x 68 to 84, y 38 to 60, with a 2 px
   minimum width. Use the same cream ramp as the other smears.
2. **attack_2 f1 blade:** The reverse-grip blade runs diagonally inside the forearm, at about
   (73,53), (74,52), (75,51), (76,50) and (77,49). Pull it out of the arm silhouette so it angles
   down and back past the elbow. Make it 2 px wide and 5 to 6 px long, with an Ink outline on both
   sides and a 1 px Spark/steel highlight.
3. **Second dagger in attack_1, attack_3 and heavy:** The off hand is empty in every held frame
   except attack_2, so the twin identity is lost. Add the off-hand dagger in reverse grip at the
   off hand in attack_1 f0 to f3 and attack_3 f0 to f4, using the same 2 px wide blade spec. In
   heavy f2, show both blades with a crossed (X) smear that echoes the icon.
4. **heavy f2 vs attack_3 f1:** They differ only in (73,61)-(82,77), 73 px. Redraw the heavy's
   active pair as a distinct double cut, and put the Candle N8 flash on both blades in heavy f2.
5. **Blade size, all frames:** Bring the primary blade up to at least 2x6 px. In attack_1 f1 the
   blade is a 3 px cluster at about x 80 to 82, y 53 to 55 in front of the smear. Give the
   tan grip a 2 px wrap band matching the icon. Remove the stray tan pommel spike in attack_2 f2,
   around x 74 to 76, y 27 to 30.
6. **Frame data (flag for design and animation):** 5.5 specifies Twin Daggers as 5 light attacks
   of 3 frames (40, 60 smear, 70). These strips copy the Shortsword's 4/4/5 frames and
   50/80/80/80 timing. Confirm with the designer whether the gameplay windows were retuned. If
   not, the strips must be re-cut to the dagger row.

---

## Shared notes

- All three heavies break 5.5's "weapon flashes Candle on frame 3" (0-based f2). None of the
  heavy active frames recolours the weapon.
- All three reuse the attack_3 active pose for the heavy. The calibration cleaver and chain flail
  gave their heavies their own arcs, and that is a large part of why they scored 8+.
