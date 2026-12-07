# Critic B1: Hedge Witch in-hand strips, round w3 (spear, warhammer)

Scope: weapons, smears, effects and how they sit on her approved body; judged against the passed Newcomer n8 versions and her own staff strips (8.0 bar). Coordinates are cell-local (128 x 80 cell, x right, y down), frames 0-based, measured from the raw strips in assets/art/sprites/hedge_witch/. Frame_ms values are not treated as a fault.

Automated checks (w3/check.md): binary alpha, 0 off-palette, 0 opaque pixels on left, right or top cell edges, correct frame counts for all four strips of both weapons (spear 19 colours, warhammer 20). Not a fault source.

## What changed since w2

- Spear, w2 fix 1 (lunge reach): answered. attack_3 frame 1 now reaches x 120 (steel head (111..118, 54..56)) against attack_1 frame 1 at x 114 (head (105..111, 49..51)), 6 px further, and the attack_3 frame 0 wind-up head is pulled back to (72..79, 54..57). The finisher is now visibly the biggest reach.
- Spear, w2 fix 3 (heavy frame 3 Candle/glint): answered. Heavy frame 3 carries a 5 px glint at the tip (111..113, 51..53), and frame 4 drops the head 4 px to (103..110, 56..58), so the active window is marked and moves.
- Spear, w2 fix 2 (shared rest pose): partly answered. attack_3 frame 4 head (77..79, 29..36) and heavy frame 7 head (81..84, 29..37) now differ by 4 px and heavy 7 leans forward, but both are still an upright spear at the shoulder.
- Spear, new attack_2 wind-up: the change is small. attack_2 frame 0 (head (68..75, 66..69)) differs from attack_1 frame 0 (head (69..76, 63..65)) by only 142 px in the whole cell; at 1x the two jabs start from the same pose.
- Spear edges: heavy frame 2 max x 118, heavy frame 1 top y 8; both clear.
- Warhammer, w2 fix 1 (impact): mostly answered. Heavy frame 3 head now sits at (70..88, 53..74) between a left tick at (75, 78) and a right tick at (91..94, 76..78), so the ticks read as the impact rather than debris. The head bottom (y 74) is still 4 to 5 px above the feet line (y 79).
- Warhammer, w2 fix 2 (recovery travel): answered. Frame 4 settles (225 px differ from frame 3, head 1 px up), frame 5 lifts the head to (69..91, 55..68), 5 to 6 px up and forward, then frames 6 and 7 haul it back. The 240 ms no longer reads as a freeze.
- Warhammer, w2 fix 3 (hit-frame head and frame 7): answered in form. Heavy frame 2 head now has an Ink (#0e0a12) edge on both sides (x 81..82 and x 89, y 41..53) separating it from the smear; frame 7 head (76..85, 38..46) now sits forward of the hood instead of across its outline.

## Spear

| # | Criterion | Score | Note |
|:-|:-|:-|:-|
| 1 | Palette | 8.5 | 19 colours, steel and oak ramps correct; glints reuse the existing highlight. |
| 2 | Silhouette | 8.5 | Long horizontal line reads at 1x in every hit frame; heavy raise (head to y 8) is clear above the hood. |
| 3 | Technical fit | 8.5 | All tips and the raise clear of the cell edges; feet planted. |
| 4 | Outline | 8.0 | Ink outline on head and shaft, consistent steps. |
| 5 | Pixel cleanliness | 8.0 | No orphans; speed lines match the passed n8 treatment. |
| 6 | Light and form | 8.0 | Three steel tones on most hit heads; heavy frame 2 head (109..116, 54..56) has only #988c94 plus glint, no #cbbfb8 top row. |
| 7 | Value hierarchy | 8.0 | Steel head is the brightest non-effect cluster and leads the eye forward. |
| 8 | Set consistency | 8.5 | Same head, shaft and speed-line language as the Newcomer spear; bare-hand grip sits well. |
| 9 | Animation | 8.5 | Up from 8.0: lunge is now the biggest reach, heavy frame 3 is marked and frame 4 moves. Attack_1 and attack_2 still share a wind-up. |
| 10 | Originality | 7.5 | Fits the world; a generic pickup, as expected. |

**Mean: 8.20 (w2: 8.15). Verdict: ships.**

Top 3 fixes (polish, not blocking):
1. attack_2 frame 0 head (68..75, 66..69) is 1 px left and 3 px below attack_1 frame 0 (69..76, 63..65). Give attack_2 its own wind-up: since its hit lands lower (frame 1 head (104..111, 59..61)) than attack_1's (49..51), start it high, head at about (66..73, 42..46), so 5.4's exaggerated anticipation shows and the two jabs read as different moves at 1x.
2. Heavy frame 2 (the held hit frame) head (109..116, 54..56): add the #cbbfb8 top row at about (110..115, 53), as attack_3 frame 1 has at (112..116, 53), so the held frame has the same three-tone head as the lights.
3. attack_3 frame 4 head (77..79, 29..36) and heavy frame 7 head (81..84, 29..37) are still both upright at the shoulder. Lean heavy 7 further, for example head at about (86..91, 32..38) with the shaft angled 30 to 40 degrees forward, or rest attack_3 frame 4 with the head low, so the two endings separate.

## Warhammer

| # | Criterion | Score | Note |
|:-|:-|:-|:-|
| 1 | Palette | 8.5 | 20 colours, correct steel and wood ramps, Candle ticks on-palette. |
| 2 | Silhouette | 8.5 | Up from 8.0: raises clear the hood, frame 7 head now sits forward of the hood. |
| 3 | Technical fit | 8.5 | Canvas, anchor and alpha correct. |
| 4 | Outline | 8.0 | Up from 7.5: hit-frame head has an Ink edge against the smear; frame 7 head no longer merges with the hood outline. |
| 5 | Pixel cleanliness | 8.0 | Clean overall; the left contact tick in heavy frame 3 is a single pixel at (75, 78) butting the cloak's Ink outline at (74, 78), so it reads as outline noise (5.4: minimum cluster 2 px). |
| 6 | Light and form | 7.5 | Head shading matches n8, but the head stays small for her frame and the hit-frame head interior is almost one tone. |
| 7 | Value hierarchy | 7.5 | The Ink edge helps, but the frame 2 head interior (82..88, 43..53) is mostly #cbbfb8 with one #988c94 row at y 49, one value step from the #f4ede1 smear. In the held frame over the Act 1 brick (act1_held_2x, panel 4) the eye still gets the smear first. |
| 8 | Set consistency | 8.0 | Same hammer and smear code as n8; one-handed grip with back hand at the satchel works. |
| 9 | Animation | 8.0 | Up from 7.5: impact lands between the ticks, frame 4 settles, frame 5 lifts, frames 6 and 7 recover. Impact still stops 4 to 5 px short of the floor. |
| 10 | Originality | 7.5 | Appropriate, generic. |

**Mean: 8.00 (w2: 7.85). Verdict: ships, at the bar with no margin.** Any regression in the fixes below would take it under.

Top 3 fixes:
1. Heavy frame 2 (held through the active window): darken the head so it sits below its smear in value, as the n8 hammer does. Swap the #cbbfb8 interior at (83..88, 44..48) to #988c94, keep a 1 px #cbbfb8 rim on the top row (y 44), and push the lower rows (y 50..53) towards #6a5e6e. Target: head reads as the darkest mass inside the smear at 2x over the brick.
2. Heavy frame 3: drop the head 3 to 4 px so its striking face bottoms out at y 77 to 78 (head about (70..88, 57..78)), level with the right tick (91..94, 76..78), and make the left tick a 2 to 3 px cluster clear of the cloak, for example (76..77, 76..77) with a 1 px gap from the Ink at (74, 78).
3. Heavy frame 3 Candle flash (5.5: the weapon flashes Candle on frame 3): at 6x the head in frame 3 shows no flash, and its few Candle-coloured pixels at (80..83, 66..68) carry on into frame 4 at (82..85, 65..66). Add a 2 to 3 px Candle glint on the striking face, about (84..86, 70..72), in frame 3 only, so the flash marks the contact and does not persist.

## Calibration note
Compared against the n8 warhammer heavy part 1 and the Newcomer spear. The spear now exceeds n8 on reach progression and heavy marking; its last gap is the shared jab wind-up. The hammer now matches n8's raise and its recovery has weight; the remaining gap is the held hit frame, where both n8 and this version put a light head inside a cream smear, and her own staff heavy (sparks at the strike point, then a drag) still reads more clearly at the impact than the hammer does.
