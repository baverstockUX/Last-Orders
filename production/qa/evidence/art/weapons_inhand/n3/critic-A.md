# Critic A: in-hand weapon strips n3 (Warhammer, Spear, Twin Daggers)

Rubric: art bible Appendix A, with sections 4.3 to 5.5. Calibration: rapier attack_1, cleaver heavy
part 1 (both viewed this round) and chain_flail heavy part 1, which passed at about 8.0 to 8.3.
Automated check (check.md): all 12 strips binary alpha, 16 to 17 colours, 0 off-palette, 0 opaque
pixels on the left, right or top cell edge. Per the brief, shared frame counts and frame_ms are not
a timing fault (the runtime stretches each strip to the weapon's own windows), so criterion 9 judges
poses, smears and holds only. Body pixels are approved and not scored.

Pixel positions are cell coordinates (0 to 127 by 0 to 79, anchor 64,79) read off the 6x closeups,
accurate to about 1 to 2 px. Frames are 0-based. Held frames: frame 1 of each attack, frame 2 of the
heavy. Warhammer attack_2 is unused in play and was not scored. Twin Daggers heavy part 2 and all
three 2x Act 1 composites were also viewed.

| Weapon | n2 (A) | n3 (A) | Ship (8.0, no criterion below 6) |
|:-|:-|:-|:-|
| Warhammer | 8.2 | 8.2 | Yes |
| Spear | 7.7 | 7.9 | No (one focused fix away) |
| Twin Daggers | 6.9 | 7.6 | No |

---

## 1. Warhammer: 8.2

Holds its pass. The n2 recovery fault is fixed: heavy frames 6 and 7 now carry the head beside the
face (about x 83 to 94, y 36 to 52) rather than over it. The finisher smear in attack_3 frame 1 now
closes on the head (head about x 99 to 108, y 43 to 59) instead of running on into empty air. The
heavy is the strongest of the three sets: a clear overhead wind-up in frame 1 (head about x 53 to 66,
y 16 to 29), a big pale flash arc in the held frame and a planted head on the floor in frames 4 and
5. Head design (flat face with a tapered back spike) is now consistent across strips and matches the
icon. It sits level with the Cleaver heavy. What keeps it at 8.2 is the two arcs that still have no
source in their anticipation frames, and a messy outline where the held heavy head meets its smear.

| # | Criterion | Score | Note |
|:-|:-|:-|:-|
| 1 | Palette discipline | 8.5 | Pewter ramp on the head, wood on the haft, Candle and Pewter smear; nothing wasted |
| 2 | Silhouette and readability | 8.5 | Unmistakable hammer at 1x and in the 2x composite; matches icon |
| 3 | Scale, grid and technical fit | 8.5 | Clean canvas, anchor and alpha; heavy f4 plant sits just above row 79 |
| 4 | Outline and line quality | 8 | Closed head outlines except heavy f2 right side; small dark crossing in attack_3 f4 |
| 5 | Pixel cleanliness | 8 | Deliberate clusters; a few single Ink pixels at the heavy f2 head and smear seam |
| 6 | Light, form and material | 8 | Top-lit steel with a highlight; haft reads as wood |
| 7 | Value hierarchy in context | 8.5 | Head and smears are the brightest masses over the Act 1 brick |
| 8 | Style and set consistency | 8.5 | Head now locked to one design; construction matches Cleaver |
| 9 | Animation | 8 | Heavy excellent; attack_1 and attack_3 arcs jump from their wind-ups |
| 10 | Originality and world fit | 7.5 | A plain tavern-forge hammer; fits the cellar, no story detail |

### Fixes

1. **attack_3 frame 0 (finisher anticipation):** the head sits behind the body at shoulder height
   (about x 39 to 47, y 43 to 54) and its Ink outline is fragmented so it reads as a small grey claw,
   while frame 1's smear starts high at about (76, 27). Raise the frame 0 head over the rear shoulder
   (about x 48 to 60, y 18 to 30) with a closed outline, so the overhead arc in frame 1 has a source.
   Carried from n2 (critic B fix 2).
2. **attack_1 frame 1 (held):** the smear starts at about (76, 34), pressed against the back of the
   hair, but the head in frame 0 is at about x 53 to 67, y 13 to 27. Add a 4 to 6 px Pewter tail up
   and back to about (68, 24), kept 1 px clear of the hair outline, so the eye travels from wind-up
   to impact. Carried from n2 fix 3.
3. **heavy frame 2 (held):** where the smear meets the head's right side (about x 94 to 97,
   y 57 to 66) the Ink outline breaks into single dark pixels. Close the outline as one unbroken
   1 px line, keep the head body Pewter with Candle only on its top row and leading edge, so the
   flash reads as metal, as on the Cleaver heavy.
4. **attack_3 frame 4:** the haft still crosses the forearm in a small dark X at about x 76 to 79,
   y 55 to 59. Redraw as one continuous haft line passing behind the fist.

Top 3: fixes 1, 2 and 3.

---

## 2. Spear: 7.9

Clearly better than n2 (7.7). The end-for-end flip is fixed: in every wind-up the leaf head now
points forward (attack_1 f0 about x 76 to 91, y 66 to 73) with only a short butt behind the fist.
The finisher now has its own line: attack_3 frame 1 rises 4 to 5 px over its length (head about
x 113 to 125, y 40 to 45), and the heavy has a real overhead chamber in frame 1 (head about x 69 to
80, y 11 to 18) before an upward thrust in frame 2. The spearhead keeps its Pewter body and Ink
outline under the heavy flash. Reach reads instantly in the 2x composite. One fault holds it just
under the bar: the thrust streaks. In the two strongest frames they are now 1 px white lines
separated by single Ink pixels, which read as a checkerboard or a fork rather than speed; in
attack_1 frame 1 the streak is a single flat dash that reads as a shaft highlight.

| # | Criterion | Score | Note |
|:-|:-|:-|:-|
| 1 | Palette discipline | 8 | Wood ramp with Straw rim on shaft, Pewter head, Candle streaks |
| 2 | Silhouette and readability | 8.5 | Reach obvious at 1x; level, low, rising and overhead lines now all distinct |
| 3 | Scale, grid and technical fit | 8 | Clean; tips at about x 125 leave 1 to 2 px margin; attack_2 f0 tip on the feet row |
| 4 | Outline and line quality | 7.5 | Shaft and head clean; streak edges broken by Ink pixels |
| 5 | Pixel cleanliness | 7 | Checkered 1 px streak in heavy f2 and attack_3 f1 is below the 2 px cluster rule |
| 6 | Light, form and material | 8 | Head keeps its material under the flash; wood and steel distinct |
| 7 | Value hierarchy in context | 8 | Reads over brick; streaks sparkle rather than lead the eye |
| 8 | Style and set consistency | 8 | Construction matches the Rapier; streak language does not |
| 9 | Animation | 8 | Flip fixed, finisher and heavy distinct; wind-ups have little draw-back |
| 10 | Originality and world fit | 7.5 | A practical boar spear; fits, generic |

### Fixes

1. **heavy frame 2 and attack_3 frame 1 (held), streaks:** heavy f2 has alternating white and Ink
   pixels at about x 99 to 110, y 34 to 38; attack_3 f1 has three stacked 1 px white lines with Ink
   gaps at about x 96 to 108, y 40 to 45 that read as a fork. Replace each with two solid tapered
   lines (Candle core, Straw trailing end), one 1 px above and one 1 px below the shaft, thickest
   (2 px) just behind the head and tapering back over 12 to 16 px, with no Ink pixels between them.
2. **attack_1 frame 1 (held, most-seen thrust):** the streak is a single flat cream dash on the shaft
   top at about x 97 to 109, y 40 to 41, which reads as a shaft highlight. Give it the same tapered
   pair as fix 1, slightly shorter (about 10 px) so the finisher still out-reads it.
3. **attack_2 frame 0:** the tip still sits at about (98, 78), on the feet row, and reads as digging
   in. Lift the head so its lowest pixel is at y 76 or above. Carried from n2 fix 5.
4. **attack_1, attack_3 and heavy frame 0:** the forward head (about x 76 to 91, y 66 to 73) lies over
   the front boot top. Draw the whole spear back 3 to 4 px and raise the head to about y 62 to 66 so
   it clears the boot and the thrust has a visible draw-back (5.4 anticipation).
5. **attack_3 frame 1 and heavy frame 2:** tips at about x 125. Pull back so the Ink point ends at
   x 124 or less.

Top 3: fixes 1, 2 and 3.

---

## 3. Twin Daggers: 7.6

The biggest gain of the round (n2: 6.9). All three n2 blockers are addressed. attack_2 frame 1 now
has a real smear (about x 89 to 98, y 27 to 49) and the blade sits beyond the raised fist (about
x 78 to 91, y 28 to 38) instead of along the forearm. The off-hand reverse-grip dagger is now a
visible steel blade at the chest in every frame. The heavy is its own move: a raised near-hand
dagger in frame 1, a low lunge in frame 2 that no longer copies attack_3, and recovery frames 4 to
7 that differ from the light combo. attack_3 frame 1 now carries the biggest arc of the combo, high
and forward (about x 82 to 106, y 31 to 47). What holds it under 8 is the heavy's signature: the
brief and the icon call for a crossing slash with both blades, but the held frame shows one crescent
plus a parallel inner arc, and the off-hand dagger lies across the torso without a smear or flash.
The blades are also still thin enough to vanish at 1x in several frames.

| # | Criterion | Score | Note |
|:-|:-|:-|:-|
| 1 | Palette discipline | 8 | Pewter blades, Candle smears; no off-palette |
| 2 | Silhouette and readability | 8 | attack_1 and attack_2 now read; second blade visible at 2x, faint at 1x |
| 3 | Scale, grid and technical fit | 8 | Clean |
| 4 | Outline and line quality | 7.5 | Blades clean but 1 px; smear tail in attack_3 f1 blocky |
| 5 | Pixel cleanliness | 7.5 | No noise; blades below the 2 px cluster minimum in places |
| 6 | Light, form and material | 7.5 | Steel highlights present; blades too thin for 3 tones |
| 7 | Value hierarchy in context | 7.5 | Smears pop; off-hand blade reads as a pale strap in the 2x composite |
| 8 | Style and set consistency | 8 | Now has its own heavy like the passed weapons |
| 9 | Animation | 7.5 | Every swing has its smear; heavy lacks the crossing that defines it |
| 10 | Originality and world fit | 7 | A cutpurse's knives; nothing yet ties it to tavern or Tale |

### Fixes

1. **heavy frame 2 (held): make the crossing slash read.** Today there is one crescent (about x 73
   to 92, y 48 to 74) with a parallel inner arc, and the off-hand blade lies across the torso at
   about x 59 to 71, y 52 to 57 with no smear. Swing the off-hand blade out and give it its own arc
   from about (62, 46) down and forward to about (86, 70), 2 to 3 px at mid-arc, so it crosses the
   near-hand crescent at about (80, 60) and forms an X that matches the icon. Flash both blades
   Candle on their edges per 5.5, keeping their Pewter bodies.
2. **Off-hand reverse-grip dagger, all anims (for example attack_1 f1 about x 58 to 67, y 45 to 52;
   attack_3 f1 about x 58 to 68, y 55 to 58):** the blade is visible now but is 1 px wide with no
   guard, so in the 2x composite it reads as a pale strap. Make it a 2 px blade with an Ink outline
   on its outer side, add a 2 x 2 Straw guard cluster at the fist, and let the point break the torso
   silhouette by 3 to 4 px, matching the gold guards on the icon.
3. **attack_1 frame 1 (held, half of the five-cut chain):** the smear (about x 81 to 91, y 40 to 64)
   is 1 to 2 px wide, lighter than attack_2's (about 3 px). Widen it to 3 px at mid-arc and taper
   both ends so the alternating cuts feel even.
4. **attack_3 frame 1:** the smear's tail is a flat Pewter block about 7 x 2 px at about x 82 to 89,
   y 32 to 34. Taper it to a 1 px point over 4 to 5 px.
5. **Near-hand blade, all held frames:** grow it to at least 2 x 6 px with an Ink outline and a
   Pewter or Candle edge highlight (for example attack_1 f1 about x 75 to 87, y 57 to 64) so it
   survives at 1x and at 50 percent.

Top 3: fixes 1, 2 and 3.

---

## Shared notes

- Warhammer ships. Spear is one streak pass from 8: fixes 1 and 2 alone would lift criteria 4, 5
  and 7. Twin Daggers needs the crossing heavy and a stronger off-hand blade; the rest is polish.
- The calibration weapons keep their material under the flash and draw smears as solid tapered
  shapes. That rule is now the main gap for the Spear streaks and the Twin Daggers heavy.
