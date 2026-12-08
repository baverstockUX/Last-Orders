# Critic A: in-hand weapon strips n2 (Warhammer, Spear, Twin Daggers)

Rubric: art bible Appendix A, with sections 4.3 to 5.5. Calibration: rapier attack_1, cleaver heavy
part 1 and chain_flail heavy part 1 (passed at about 8.0 to 8.3). Automated check (check.md): all 12
strips binary alpha, 16 to 17 colours, 0 off-palette, 0 opaque pixels on the left, right or top cell
edge. Per the brief, shared frame counts and frame_ms are not a timing fault (runtime stretches each
strip to the weapon's own windows), so criterion 9 here judges poses, smears and holds only.

Pixel positions are cell coordinates (0 to 127 by 0 to 79, anchor 64,79) read off the 6x closeups,
accurate to about 1 to 2 px. Frames are 0-based. The held frames are frame 1 of each attack and
frame 2 of the heavy. Warhammer attack_2 is unused in play and was not scored.

| Weapon | Overall | Ship (8.0, no criterion below 6) |
|:-|:-|:-|
| Warhammer | 8.2 | Yes |
| Spear | 7.7 | No |
| Twin Daggers | 6.9 | No (criterion 9 below 6) |

---

## 1. Warhammer: 8.2

A clear step up from n1 (7.8). The finisher now has its own read: attack_3 frame 1 is a straight-arm
overhead chop with the head vertical at full reach, quite unlike the crouched low sweep of heavy
frame 2. The smear no longer eats the head, heavy frame 3 has been lifted off the floor line, the held
heavy head is lit pale so it flashes, and heavy frame 4 plants the head flat on the floor with real
weight. Head shape matches the icon (squared face, tapered back). It sits level with the Cleaver
heavy. What holds it at 8.2 rather than higher is a recovery pose that parks the head over the face
and a finisher smear that overshoots its own hammer.

| # | Criterion | Score | Note |
|:-|:-|:-|:-|
| 1 | Palette discipline | 8.5 | Steel ramp on head, wood on haft, Candle and Pewter smear; nothing wasted |
| 2 | Silhouette and readability | 8.5 | Hammer unmistakable at 1x and 2x; matches icon |
| 3 | Scale, grid and technical fit | 8.5 | Canvas, anchor, alpha clean; heavy f3 now clear of row 79 |
| 4 | Outline and line quality | 8 | Clean Ink on head; one muddled crossing in attack_3 f4 |
| 5 | Pixel cleanliness | 8 | Deliberate clusters; no orphans seen |
| 6 | Light, form and material | 8 | Top-lit steel with highlight; haft reads as wood |
| 7 | Value hierarchy in context | 8.5 | Head and smear are the brightest masses over the Act 1 brick |
| 8 | Style and set consistency | 8 | Construction and smear language match Cleaver and Shortsword |
| 9 | Animation | 8 | Finisher and heavy now distinct; strong heavy plant; recovery and finisher-smear faults below |
| 10 | Originality and world fit | 7.5 | Fits the cellar; no story detail |

### Fixes

1. **heavy frames 6 and 7 (recovery):** the hammer head (about x 71 to 86, y 35 to 45 in f6; x 74 to
   87, y 35 to 44 in f7) is drawn over the face (about x 66 to 72, y 37 to 44), hiding the eye and
   nose so it reads as the hammer striking the Newcomer's own face. Raise the head so its lower
   outline sits at y 31 or above (resting on the shoulder), or draw it behind the head layer.
2. **attack_3 frame 1 (held finisher):** the smear runs on to about (113, 46), 6 to 7 px beyond the
   leading face of the head (about x 98 to 106, y 38 to 54), so the arc ends in empty air rather than
   at the steel. End the arc at x 106, closing into the head's top-right corner, as attack_1 frame 1
   does at the head.
3. **attack_1 frame 1:** the smear starts at about (74, 32) but the head in frame 0 sits at about
   x 53 to 67, y 13 to 27. Add a 4 to 6 px Pewter tail up and back to about (68, 26) so the eye
   travels from wind-up to impact without a jump.
4. **attack_3 frame 4:** where the haft crosses the forearm (about x 75 to 78, y 57 to 61) the Ink
   and wood pixels form a small dark "X". Redraw as one continuous haft line passing behind the fist.
5. **heavy frame 2 (held):** keep the pale flash, but make sure the head's lower Ink outline at about
   y 74, x 85 to 97 is unbroken where the smear meets it; at present the smear and head merge for
   2 to 3 px on the right side (about x 96 to 98, y 66 to 70).

Top 3: fixes 1, 2 and 3.

---

## 2. Spear: 7.7

Improved from n1 (7.5). Tips now stay inside the cell, attack_2 frame 1 is a proper low jab (tip
about 12 px lower than attack_1), the heavy flashes its head pale, and reach reads instantly at 2x.
Three problems remain. The spear still flips end-for-end: in the wind-up frames the steel leaf head
sits at the rear by the feet and the shaft ends at the fist, then in frame 1 the head is in front.
The new smears hug the shaft but are blocky cream patches with steps and bumps, so they read as rags
tied to the shaft rather than motion. And the finisher is still the same level jab as attack_1.

| # | Criterion | Score | Note |
|:-|:-|:-|:-|
| 1 | Palette discipline | 8 | Wood and steel ramps correct; Candle and Straw smear |
| 2 | Silhouette and readability | 8 | Long horizontal line reads as reach at 1x; icon match |
| 3 | Scale, grid and technical fit | 8 | Tips now inside the cell (x 123 to 126); margin thin |
| 4 | Outline and line quality | 7.5 | Shaft clean; smear edges stepped |
| 5 | Pixel cleanliness | 7.5 | Smear blocks with 1 to 2 px steps and bumps |
| 6 | Light, form and material | 7.5 | Head has highlight; shaft top run present but faint |
| 7 | Value hierarchy in context | 8 | Reads over brick; shaft close to mortar value in places |
| 8 | Style and set consistency | 8 | Matches Rapier construction |
| 9 | Animation | 7 | Spear flips end-for-end f0 to f1; finisher not the biggest hit |
| 10 | Originality and world fit | 7 | Fits; generic |

### Fixes

1. **attack_1 frame 0, attack_3 frame 0, heavy frame 0:** a full steel leaf head sits at the rear
   lower left (attack_1 f0 about x 28 to 35, y 76 to 79; attack_3 f0 about x 23 to 30, y 72 to 78;
   heavy f0 about x 27 to 35, y 76 to 79) and the shaft stops at the fist (about x 53, y 63), so the
   spear turns end-for-end into frame 1 (head at about x 115 to 123). This was n1 fix 4 and is now
   worse, as the rear end is drawn as a true head. Replace the rear head with a 2 px Pewter butt cap
   kept off row 79 (y 77 or above), and let 6 to 10 px of shaft plus the leaf head project forward of
   the fist (about x 58 to 70, y 52 to 60) pointing at the target.
2. **attack_1 frame 1, attack_3 frame 1, heavy frame 2 (smears):** the cream blocks on the shaft
   (attack_1 f1 about x 98 to 110, y 42 to 46; attack_3 f1 about x 97 to 113, y 41 to 46 with a 2 px
   rectangular step at x 105 to 113; heavy f2 about x 91 to 125, y 39 to 44 with two sawtooth bumps)
   read as rags or paint. Redraw each as a clean tapered wedge: 1 px at the rear growing to 3 px just
   behind the head, straight top edge parallel to the shaft, Candle core with a Straw lower edge, no
   steps.
3. **attack_3 frame 1 (held finisher):** same height and near-same length as attack_1 frame 1 (tip
   x 126 against x 123). Make the finisher the biggest read: smear 3 to 4 px tall and about 24 px
   long, plus a 2 px Candle glint at the tip; optionally angle the tip 4 to 6 px upwards so the three
   held frames read level, low, high.
4. **attack_3 frame 1 and heavy frame 2:** tips at about x 126 and x 125 leave 1 to 2 px to the cell
   edge. Pull back so the Ink point ends at x 124 or less.
5. **attack_2 frame 0:** the tip at about (98, 78) touches the feet row and reads as digging in.
   Lift it to y 76 or above.

Top 3: fixes 1, 2 and 3.

---

## 3. Twin Daggers: 6.9

Little movement from n1 (6.9). A second dagger now exists at the chest, but it is a 1 px pale line
over the tunic that reads as a strap highlight, not a blade; at 1x and in the 2x composite the set
still reads as one dagger. attack_2 frame 1, the held frame for two of the five cuts, still has no
smear, which breaks 5.4 (one smear per swing) and leaves 40 percent of the combo without an active
read. The reverse-grip blade still lies along the forearm. The held heavy now has a two-stroke V
smear, which is the right idea but fragmented.

| # | Criterion | Score | Note |
|:-|:-|:-|:-|
| 1 | Palette discipline | 8 | Steel ramp, Straw guard; no off-palette |
| 2 | Silhouette and readability | 6 | Second blade present but invisible at 1x; icon shows two crossed blades |
| 3 | Scale, grid and technical fit | 8 | Canvas, anchor, alpha clean |
| 4 | Outline and line quality | 7 | Blades thin; off-hand dagger has no outline against the tunic |
| 5 | Pixel cleanliness | 7 | Guard fragments in attack_2 f2; broken heavy smear stroke |
| 6 | Light, form and material | 7 | Blades too thin to carry a ramp |
| 7 | Value hierarchy in context | 6.5 | Weapons barely register against the body at 2x |
| 8 | Style and set consistency | 7.5 | Construction matches siblings; detail level lower |
| 9 | Animation | 5.5 | attack_2 held frame has no smear; reverse grip unreadable |
| 10 | Originality and world fit | 6.5 | Generic; nothing ties it to tavern or Tale |

### Fixes

1. **attack_2 frame 1 (held):** add the missing smear, carried from n1 fix 1: a short arc opposite to
   attack_1's, from about (86, 32) down and back to about (72, 52), 2 to 3 px wide at its centre,
   Candle with a Straw inner edge, starting at the blade tip.
2. **All anims, off-hand reverse-grip dagger at the chest:** now a 1 px pale line over the tunic
   (attack_1 f0 about x 59 to 66, y 49 to 59; attack_1 f1 about x 64 to 69, y 49 to 59; the same line
   recurs in attack_2, attack_3 and heavy). Make it a 2 px blade with an Ink outline on its outer side,
   a 2 x 2 Straw guard cluster at the fist, and let the point break the torso silhouette by 3 to 4 px
   (for example ending at about x 55 to 57) so it reads against the background at 1x, matching the
   crossed gold-guarded blades of the icon.
3. **attack_2 frame 1, front blade:** the reverse-grip blade (about x 70 to 86, y 34 to 51) still runs
   along the forearm and merges with it. Angle it 15 to 20 degrees off the forearm with 1 px of
   background between blade and arm (carried from n1 fix 4).
4. **heavy frame 2 (held):** the V smear (about x 74 to 89, y 56 to 76) breaks at about (80, 70) and
   its two strokes do not meet. Draw two clean crossing arcs, one per dagger, each 2 to 3 px at the
   centre, and flash both blades Candle so the heavy is unmistakable against attack_3 frame 1 (about
   x 82 to 89, y 48 to 72).
5. **attack_1 frame 1:** the smear (about x 81 to 88, y 48 to 68) floats 1 to 2 px clear of the blade
   tip at about (85, 66). Join them so the arc grows out of the steel.
6. **attack_2 frame 2:** the Straw crossguard (about x 75 to 89, y 28 to 43) still breaks into 1 px
   fragments. Make it a 2 px cluster each side of the grip.

Top 3: fixes 1, 2 and 3.
