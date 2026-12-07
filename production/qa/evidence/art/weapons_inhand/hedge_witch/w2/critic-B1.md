# Critic B1: Hedge Witch in-hand strips, round w2 (spear, warhammer)

Scope: weapons, smears, effects and how they sit on her approved body; judged against the passed Newcomer n8 versions and her own staff strips (8.0 bar). Coordinates are cell-local (128 x 80 cell, x right, y down), frames 0-based, measured from the raw strips in assets/art/sprites/hedge_witch/. Frame_ms values are not treated as a fault (the game stretches playback and holds the hit frame).

Automated checks (w2/check.md): binary alpha, 0 off-palette, 0 opaque pixels on left, right or top cell edges, frame counts and frame_ms per 5.5 for all four strips of both weapons. Not a fault source.

## What changed since w1

- Spear: the three lights are now distinct lines (attack_1 frame 0 held low at the hip, head (71..80, 63..65); attack_2 a high-to-low jab; attack_3 a level lunge with a white glint at the tip). Hit-frame heads now carry three steel tones (for example attack_3 frame 1: #988c94 at (107..113, 54..56), #cbbfb8 at (108..114, 53), #f4ede1 glint), which answers my w1 fix 3. Heavy recovery no longer borrows light-combo frames: heads step through (106..114, 51..54), (105..114, 55..58), (98..106, 50..53), (87..94, 37..43), (76..79, 27..36) across frames 3 to 7, which answers w1 fix 2. W1 fix 1 is only partly answered: attack_3 is now a different line, but its reach is 1 px longer than attack_1 (frame 1 max x 116 vs 115).
- Warhammer: attack_1 frame 0 and heavy frame 1 now raise the hammer clearly above the hood (heavy 1 head (61..72, 15..21)); this was my main silhouette complaint and it is fixed. The detached grey cluster in heavy frame 2 is gone; the smear now starts at (61..67, 32..33). Heavy frame 3 has Candle contact ticks and frame 5 differs from frame 4. Two w1 points remain: the hit-frame head is still lost in the smear (fix 2, second half) and recovery still barely moves (fix 3, see below).

## Spear

| # | Criterion | Score | Note |
|:-|:-|:-|:-|
| 1 | Palette | 8.5 | 19 colours, steel and oak ramps used correctly, glint uses the existing highlight. |
| 2 | Silhouette | 8.5 | Long horizontal line reads at 1x in every hit frame; heavy frame 1 vertical raise reads clearly above the hood. |
| 3 | Technical fit | 8.5 | Shorter shaft keeps tips clear of the cell edge (heavy frame 2 max x 119); feet planted. |
| 4 | Outline | 8.0 | Ink outline on head and shaft, consistent steps. |
| 5 | Pixel cleanliness | 8.0 | No orphans; 1 px speed lines identical to the passed n8 treatment. |
| 6 | Light and form | 8.0 | Up from 7.5: head now has shadow, mid and highlight in hit frames. |
| 7 | Value hierarchy | 8.0 | Steel head is the brightest non-effect cluster and leads the eye forward. |
| 8 | Set consistency | 8.5 | Same head, shaft and speed-line language as the Newcomer spear; bare-hand grip sits well. |
| 9 | Animation | 8.0 | Up from 7.5: three distinct lights, heavy anticipation (head back-low at (36..44, 61..65), then straight up) and a varied recovery. Attack_3 is still not visibly the biggest reach. |
| 10 | Originality | 7.5 | Fits the world; generic pickup, the lantern motif is (expectedly) absent. |

**Mean: 8.15. Verdict: ships.**

Top 3 fixes (polish, not blocking):
1. attack_3 frame 1 reaches only to x 116 against attack_1 frame 1 at x 115. Push the lunge 4 to 6 px further (head to about (111..121, 51..57), still 6 px inside the edge) and drop the wind-up in frame 0 back by 2 to 4 px (head currently (72..81, 54..57)) so the finisher is the biggest arc per 5.5 and the anticipation exaggeration per 5.4.
2. attack_3 frame 4 head (79..82, 28..37) and heavy frame 7 head (76..79, 27..36) are the same upright rest pose 3 px apart; tilt one of them (for example heavy 7 head leaning back to about x 72..76) so the two endings do not read as one shared recovery.
3. heavy frame 3 head (106..114, 51..54) has no Candle flash, which 5.5 asks of the heavy on frame 3. Add a 2 to 3 px Candle glint at the tip (about (113..115, 51..53)), matching the attack_3 glint, so the heavy's active window is marked.

## Warhammer

| # | Criterion | Score | Note |
|:-|:-|:-|:-|
| 1 | Palette | 8.5 | 20 colours, correct steel and wood ramps, Candle ticks on-palette. |
| 2 | Silhouette | 8.0 | Up from 7.0: anticipation raises now clear the hood at 1x. Frame 7 head still sits across the hood front. |
| 3 | Technical fit | 8.5 | Canvas, anchor and alpha correct. |
| 4 | Outline | 7.5 | Heavy frame 7 head outline runs into the hood outline; the hit-frame head has no Ink edge against the smear. |
| 5 | Pixel cleanliness | 8.0 | Up from 7.0: stray smear tail and the 1 px diagonal run are gone; ticks are 2 to 3 px clusters. |
| 6 | Light and form | 7.5 | Head shading matches n8, but the head is small for her frame. |
| 7 | Value hierarchy | 7.5 | Heavy frame 2 head is mostly smear-coloured: only 9 px of #988c94 at (84..88, 49..53) and 4 px of #6a5e6e separate it from the #f4ede1 smear (67..91, 32..51). The eye still gets the smear, not the hammer. |
| 8 | Set consistency | 8.0 | Same hammer and smear code as n8; one-handed grip with back hand at the satchel works. |
| 9 | Animation | 7.5 | Up from 7.0: clear raise, and frame 5 now differs. But the head is pixel-identical in frames 3 and 4 (#988c94 (69..90, 55..69), #6a5e6e (83..91, 64..70)), with only the ticks removed, and frame 5 shifts it 1 px: about 240 ms of a near-still hammer. The ticks float 6 to 8 px below the head. |
| 10 | Originality | 7.5 | Appropriate, generic. |

**Mean: 7.85. Verdict: does not ship** (on the mean; no criterion below 7.5).

Top 3 fixes:
1. Heavy frame 3: the head bottom sits at y 70 but the contact ticks are at about y 76..78 (Candle #f2cf8c reaching (97, 78)), so the ticks read as debris under nothing rather than an impact. Drop the head to the floor line (head about (83..91, 70..77)), put the ticks either side of it at y 76..78, and add a Candle flash on the head (5.5: the heavy flashes Candle on frame 3).
2. Heavy frames 4 and 5: give the recovery real travel. The head in frame 4 is identical to frame 3 and frame 5 moves 1 px. Make frame 4 a 1 to 2 px settle or bounce off the floor (head about (83..91, 66..73)) and frame 5 a 4 to 6 px lift towards the frame 6 pose (head about (80..88, 58..64)), so the 240 ms reads as weight being hauled back up rather than a freeze.
3. Heavy frame 2 (the held hit frame) and frame 7: in frame 2, put an Ink (#0e0a12) edge on the smear side of the head and swap the smear-tone #cbbfb8 pixels inside the head bounds (84..88, 49..53) to #988c94 or #6a5e6e so the head reads darker than its smear, as the n8 hammer does. In frame 7 the head (70..79, 38..43) overlaps the hood outline (64..76, 34..46); raise it 3 to 4 px (to about y 34..39) or tuck it lower behind the shoulder so it does not merge with the hood.

## Calibration note
Compared against the n8 warhammer heavy part 1 and the Newcomer spear. The spear now matches or exceeds n8 (three-tone head, varied recovery). The hammer's anticipation now matches n8's clear raise; the remaining gap is the impact and recovery, where her own staff heavy (sparks at the strike point, then a drag) sets a higher bar than the hammer currently meets.
