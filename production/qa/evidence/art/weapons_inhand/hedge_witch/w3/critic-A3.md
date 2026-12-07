# Critic A3: Hedge Witch in-hand strips, round w3

Scope: twin_daggers only (chain_flail passed in w2 and is not re-scored). Scored against the 8.0 bar, judged against the passed Newcomer version (n8) and her own staff strips. Body pixels come from the approved rig and are not scored on their own merits; frame_ms values are not treated as a fault.

Evidence read this round: my w2 report, check.md, twin_daggers_4x.png, twin_daggers_act1_held_2x.png, all five w3 closeups (attack_1, attack_2, attack_3, heavy part1, heavy part2) and the n8 twin_daggers heavy part1 closeup. Not read: the hit-frames 8x sheet, act1_2x, the raw strips and art bible section 5.4 (no search or shell tool in this run, tight call budget). Smear comments are made against the passed Newcomer smears and her staff smears.

Coordinates are cell-local (128x80), frames 0-based, measured off the 6x closeups (about 5.25 display px per cell px); treat them as accurate to about +/-2 px.

check.md: all 4 twin_daggers strips are clean on palette (19 colours, 0 off-palette), binary alpha, and have no opaque pixels on the left, right or top cell edges. Technical fit is not in question.

## What changed since w2

- **Off-hand carry (my w2 fix 2): fixed in substance.** The off-hand dagger no longer lies across the green tunic. In attack_1 f0, f2, f3, attack_2 f0, f2, f3, attack_3 f3, f4, heavy f0, f1, f6 and f7 it shows only as a short grey blade poking out behind the cloak hem at about x 42-51, y 57-65. The light-grey stripe on the chest is gone in every frame, and her front reads as green tunic and purple robe again.
- **Heavy f0 stack (part of my w2 fix 2): fixed.** The two-blade knot at about (52-62, 50-57) is gone; there is no blade over the chest, belt or sleeve.
- **Wind-ups tuck the near blade.** attack_2 f0, attack_3 f0 and heavy f0 now hide the near blade behind her. The stacking problem is solved, but these frames now read close to unarmed (see fix 2).
- **Heavy f2 X slash (my w2 fix 1): not changed.** Still about (80-97, 34-55), constant-width cream, crossing back over the blade near the tip at about (84-86, 42-45). It was not in this round's change list.
- **Hit-frame blade versus smear (my w2 fix 3): not changed.** attack_1 f1 blade at about (78-89, 51-54) still runs into the smear's lower tail at about (80-93, 34-54).

## twin_daggers

| Criterion | w1 | w2 | w3 |
|---|---|---|---|
| Palette | 8.5 | 8.5 | 8.5 |
| Silhouette | 7.0 | 7.5 | 8.0 |
| Technical fit | 9.0 | 9.0 | 9.0 |
| Outline | 7.5 | 7.5 | 8.0 |
| Pixel cleanliness | 7.5 | 7.5 | 8.0 |
| Light and form | 7.5 | 7.5 | 7.5 |
| Value hierarchy | 7.0 | 7.5 | 8.0 |
| Set consistency | 8.0 | 8.0 | 8.0 |
| Animation | 7.5 | 8.0 | 8.0 |
| Originality | 7.5 | 7.5 | 7.5 |
| **Mean** | **7.70** | **7.85** | **8.05** |

**Verdict: ships (8.05 >= 8.0), narrowly.**

Why it now clears the bar: the w2 fault was a light-grey shape on her torso that read as a fleck or a stripe rather than a weapon. Moving the off-hand blade behind her body removes that clutter. Her figure now has one clear light accent (the front blade) set against the green and violet masses, which is the same value hierarchy as the passed Newcomer strips. The raised blades in attack_1 f0 (about (54-60, 15-25)) and heavy f1 (about (66-70, 11-21)) still clear the hood. The resting frames (attack_1 f3, attack_2 f3, attack_3 f4, heavy f7) give a consistent reverse-grip blade at about (73-81, 36-47) with the off-hand stub behind her, and that pose suits her. In act1_held the front blade and smear read cleanly against the brick.

What holds it at the bar rather than above it: the heavy X is unchanged and is still the flattest effect in her set, the hit-frame blades still merge into their smears, and the "twin" part of the weapon disappears in exactly the frames the game holds longest.

Top 3 fixes (none blocks shipping; fix 1 and 2 are the ones most worth a round):

1. **Hit frames (attack_1 f1, attack_2 f1, attack_3 f1, heavy f2 to f5), off-hand blade missing:** in every held hit frame the off-hand dagger is fully hidden by the cloak, so during the active window she reads as holding a single dagger. The n8 Newcomer heavy f2 keeps a second, point-down blade visible below the X. Let the off-hand blade tip show 4 to 6 px beyond her rear silhouette in these frames, at about (40-46, 58-63) in attack_1 f1 and heavy f2, matching the stub position used in the neutral frames, with a 1 px dark outline on its upper edge so it does not merge with the light cloak hem.
2. **Wind-up frames (attack_2 f0, heavy f0, attack_3 f0), near blade tucked out of sight:** attack_2 f0 and heavy f0 show an empty fist at the chest (about (63-70, 52-56)) and only the off-hand stub at about (43-48, 61-64), so the wind-up reads as unarmed. attack_3 f0 shows two parallel grey stubs at about (38-45, 49-51) and (37-45, 59-63), which read as fins on her back. Keep the near blade behind her body, but let 3 to 4 px of its pommel or tip show beyond the silhouette (for example the tip at about (44-47, 46-49) in heavy f0). In attack_3 f0, angle the two stubs apart, the upper one about 30 degrees up, so they read as two blades held back rather than one shape.
3. **heavy f2, X slash (carried over from w1 and w2):** the cross at about (80-97, 34-55) is still constant-width cream with no taper and no warm edge, and one stroke still crosses the blade near (84-86, 42-45). The n8 Newcomer X tints one arm gold-tan and tapers its ends. Taper all four ends to 1 px, add a gold edge row on the trailing (lower-left) side of each stroke, and stop the stroke that crosses the blade at about x 87 so the steel stays visible. If a round is spent here, also start the attack_1 f1 smear 2 px beyond the blade tip (lower end at about (91-92, 50)) so the blade reads before the effect.

Minor, not scored as a fix: in heavy f3 to f5 the back hand at the chest shows a pale lavender ring at about (69-73, 47-51) that reads as a loop or bangle rather than a fist. If it is rig output, ignore it; if it comes from the weapon pass, fill it with the hand tone.

## Summary

| Weapon | w1 mean | w2 mean | w3 mean | Verdict |
|---|---|---|---|---|
| twin_daggers | 7.70 | 7.85 | 8.05 | Ships |
