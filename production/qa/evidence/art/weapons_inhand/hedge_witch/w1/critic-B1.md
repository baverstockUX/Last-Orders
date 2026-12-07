# Critic B1: Hedge Witch in-hand strips, round w1 (spear, warhammer)

Scope: weapons, smears, effects and how they sit on her approved body; judged against the passed Newcomer n8 versions and her own staff strips (Appendix A rubric, 8.0 bar, no criterion below 6). Coordinates are cell-local (128 x 80 cell, x right, y down), frames 0-based. Pixel positions were measured from the raw strips in assets/art/sprites/hedge_witch/.

Automated checks (check.md): binary alpha, 0 off-palette, no cell-edge pixels, frame counts and frame_ms match 5.5 for both weapons. Not a fault source.

## Spear

| # | Criterion | Score | Note |
|:-|:-|:-|:-|
| 1 | Palette | 8.5 | Steel and oak ramps used correctly; 19 colours, nothing wasted. |
| 2 | Silhouette | 8.5 | The long horizontal line reads instantly at 1x; the thrust is legible from silhouette alone in every hit frame. |
| 3 | Technical fit | 8.5 | Clean canvas use, head never clips the cell, feet planted. |
| 4 | Outline | 8.0 | Ink outline on head and shaft; shaft steps are consistent. |
| 5 | Pixel cleanliness | 8.0 | No orphans; speed lines are 1 px tall but identical to the passed Newcomer treatment. |
| 6 | Light and form | 7.5 | Head is about 22 px with effectively two steel tones plus a 1 to 2 px highlight; thin but matches n8. |
| 7 | Value hierarchy | 8.0 | Steel head is the brightest non-effect cluster and leads the eye forward. |
| 8 | Set consistency | 8.5 | Same head, shaft and smear language as the Newcomer spear; her bare-hand grip sits convincingly. |
| 9 | Animation | 7.5 | Exact counts and timings, good low wind-up in heavy 0 and raise in heavy 1. But attack_3 reuses attack_1 almost frame for frame, so the "biggest arc of the combo" lunge is not bigger. |
| 10 | Originality | 7.5 | Fits the world; loses the lantern motif that made her staff hers, which is expected for a pickup. |

**Mean: 8.05. Verdict: ships (narrowly).**

Top 3 fixes:
1. attack_3 is a copy of attack_1: frame 0 head at (76..83, 53..56) in both, frames 2 and 3 identical (head at (107..115, 52..55) and (100..107, 44..47)); frame 1 only lengthens the speed lines (x 97 vs 100). Push attack_3 frame 1 further: head out to about x 119..124 with a lower lunge, and pull frame 0 wind-up back 2 to 4 px (5.4 anticipation exaggeration) so the third hit reads as the finisher.
2. heavy frame 3 duplicates attack_1 frame 2 (head (107..115, 52..55)) and heavy frame 6 duplicates attack_3 frame 4 (head (81..83, 25..33)). Give heavy 3 to 5 a distinct follow-through (for example the head dipping 2 to 3 px, to (107..116, 55..58) as heavy 4 already does) so recovery does not look borrowed from the light combo.
3. Spear head form: add a third steel tone along the lower edge of the head in the hit frames (heavy 2 head (111..119, 52..56), attack_1 frame 1 (111..119, 53..56)) so the head has top light, mid and shadow per 4.6 rather than a flat grey with a single highlight pixel.

## Warhammer

| # | Criterion | Score | Note |
|:-|:-|:-|:-|
| 1 | Palette | 8.5 | Correct steel and wood ramps, 20 colours. |
| 2 | Silhouette | 7.0 | Attack_1 frame 0 hides the hammer behind her hood (only an 8 px sliver visible); heavy frame 1 sits the head on top of the hood point. The weapon's dominant trait (heavy head) disappears in key anticipation frames. |
| 3 | Technical fit | 8.5 | Canvas, anchor, alpha all correct. |
| 4 | Outline | 7.5 | Head outline merges with the hood outline where they overlap (heavy 1, attack_1 0), creating doubled Ink runs. |
| 5 | Pixel cleanliness | 7.0 | Detached 12 px grey fragment in the heavy hit frame (see fix 2); 1 px diagonal grey run in attack_1 frame 0. |
| 6 | Light and form | 7.5 | Head shading matches n8, but the head is small for her frame and reads lighter than the Newcomer's. |
| 7 | Value hierarchy | 7.5 | In heavy 2 the head (82..88, 42..53) sits inside the near-white smear and loses its edge; the eye gets the smear, not the hammer. |
| 8 | Set consistency | 8.0 | Same hammer and smear code as n8; one-handed grip with back hand at the satchel works. |
| 9 | Animation | 7.0 | Counts and timings exact, but heavy frames 3, 4 and 5 are pixel-identical (290 ms frozen), with no impact effect, where her staff heavy has ground sparks and a drag. Attack_1 anticipation does not show the weapon. |
| 10 | Originality | 7.5 | Appropriate, generic. |

**Mean: 7.60. Verdict: does not ship.** (No criterion below 6, palette check passed; fails on the mean.)

Top 3 fixes:
1. attack_1 frame 0: the hammer head is hidden behind the hood; visible steel is only (45..48, 33..35) plus single diagonal pixels at (41, 38), (42, 37), (43, 36). Move the wind-up so the head clears the silhouette, either raised behind and above the hood (about y 22..30, x 40..48) or dropped low behind her (as attack_2 frame 0 does at (47..54, 60..70)), and remove the 1 px diagonal run.
2. heavy frame 2 (hit frame, held through the active window): a detached 12 px grey cluster at (53..56, 43..47) floats left of the hood, separate from the smear (61..87, 32..43) and head (82..88, 42..53). Delete it or join it to the smear tail. In the same frame, outline the head on the smear side with Ink so it separates from the smear at (82..91, 42..53).
3. heavy frames 3, 4 and 5 are identical (head at (84..91, 60..67), shaft (82..85, 66..69)). Add a ground-impact effect on frame 3 (her staff heavy has sparks at the strike point, and the bible asks the heavy to flash Candle on frame 3), then a 1 to 2 px settle on frame 4 and a lift on frame 5 so recovery reads as weight rather than a freeze. Also move heavy frame 1 head (42..50, 29..39) off the hood point by 3 to 4 px up or back so the raise reads at 1x.

## Calibration note
Compared against n8 closeups for spear attack_1 and warhammer heavy part 1. The Newcomer hammer is shown clear of the head in its raise and its hit-frame head keeps a dark edge against the smear; that is the gap here. The spear matches n8 closely, apart from the combo reuse.
