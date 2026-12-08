# Critic B, round 7: arena props (technical art and animation lens)

Date: 2026-12-07. Rubric: art bible Appendix A, with 4 (palette, semantic colours, temperature), 5.5 (timing), 6 (boss arenas: at most 3 gameplay props) and 8.2 (pixel rules). Context: design/gdd/boss-arenas.md. Calibration: shipped arena_cask, arena_die, arena_bell. Ship rule: overall 8.0 or better, no criterion below 6.

All numbers below are my own PIL measurements (scripts in /tmp/r7pb). metrics.md was not used as a source.

## Measurements

Method: strips cut into cells from sprite.json; every opaque pixel matched to the 32 master colours plus the four accent ramps; "iso" is an opaque pixel with no opaque 8-neighbour; "single" is a pixel with no 4-neighbour of the same colour (a proxy for 1 px clusters); "Ink edge" is the share of silhouette-edge pixels that are N1; frame change is the share of cell pixels that differ from the previous frame; body luminance is the median relative luminance of non-Ink pixels, set against the median of the mock background (0.006 to 0.009).

| Check | cask_fall | shelf | chips | pulpit |
|:-|:-|:-|:-|:-|
| Strip sizes against cell x frames | all correct | all correct | all correct | all correct |
| Alpha values | 0 and 255 only | 0 and 255 only | 0 and 255 only | 0 and 255 only |
| Off-palette pixels | 0 | 0 | 0 | 0 |
| Colours (accent ramp) | 16 (none, master only) | 20 (M: M5, M6) | 16 (V: V2 to V6) | 21 (T: T4 to T6) |
| Isolated pixels (iso) | 0 in every frame | 0 | 0 | 0 |
| Single-colour pixels per frame | fall 7 to 8; burst 18, 27, 23, 28, 1, 1; shadow 0 to 4 | 29 to 31 still; break 30 to 43 (f0 to f4), 11 to 19 after | fall 9; burst 8, 17, 25, 31, 38, 26 | idle 20 to 22; topple 20 to 35, **125 at f5 (contact)**, 60 at f7 |
| Ink edge | fall 0.00 (F3 rim outside, by spec); burst f0 0.30 (rim), f1 to f3 0.83 to 0.85, pool 0.69 to 0.72; shadow 0.75 to 0.80 | still and creak 0.55 to 0.59 (no-Ink walking lip, by spec); break 0.93 to 1.00 | fall 0.00 and burst f0 0.01 (F3 rim, by spec); f1 0.71; f2 to f5 1.00 | 0.71 to 0.85 |
| Body luminance against background | fall 0.221 (about 4.6:1); crown 0.41 to 0.46 (about 8:1); pool 0.221 but 3 rows tall | 0.122 (about 2.9:1 on the body; the M6 lip is far above) | 0.186 (about 4.2:1) | 0.122 to 0.189 (about 3.0 to 4.2:1) |
| Timing (ms) | fall 2 x 80 loop; burst 60, 70, 70, 70, 90, 140 = 500; shadow 4 x 150 = 600 | creak 6 x 250 = 1500; break 80, 80, 80, 70, 70, 60, 60, 80, 100, 140 = 820 | fall 2 x 80; burst 60, 60, 70, 70, 70, 120 = 450 | idle 4 x 160 = 640; topple 80, 80, 80, 70, 70, 60, 80, 60, 80, 70, 120 = 850 |
| Frame change | burst 26, 26, 22, 14, 2.5 % | creak 8 to 10 % each step; break 19, 22, 28, 31, 30, 32, 28, then 6, 3 % | burst 26, 29, 15, 17, 12 % | idle 0.9 to 1.0 %; topple 9, 19, 19, 24, 27, 23, 24, 19, 10, 8 % |

Calibration (same script): arena_cask 14 colours, single-colour pixels 1 to 18 per frame; arena_die 16 colours, 4 to 41 (form f1 41, break 17 to 30); arena_bell 18 colours, 5 to 56 (toll ring frames). All three binary alpha and 0 off-palette.

Timing against 5.5: the burst and topple frames sit in the enemy attack band (60 to 80 ms) with longer holds on the settle, as the die and bell do. The cask tell (shadow 600 ms, with the hanging cask's creak) and the shelf tell (creak 1500 ms) both clear the 500 ms boss special-move tell.

In-game (2x captures): the shelf wreck reads cleanly on the cellar floor by its lit plank tops and the keg heads; the cask burst is hidden under the boss in ingame_r7_cellar_cask and the held pool is only a few amber pixels round its feet; the chip pile in the ring reads as a red, gold and bone stack under the red wash, but the shed chips nearly vanish; the pulpit wreck sits under the water line as intended, with the stair and rail standing.

## arena_cask_fall

| # | Criterion | Score | Note |
|:-|:-|:-|:-|
| 1 | Palette discipline | 8 | Master only, oak ramp for staves, F5 to W6 ale, F3 rim only on the damaging frames as 4.3 asks. |
| 2 | Silhouette and readability | 8 | Falling cask with rim and drop lines is unmistakable; the crown reads at 1x. |
| 3 | Scale, grid and technical fit | 8 | Cells, anchor, binary alpha, palette all correct. |
| 4 | Outline and line quality | 8 | Crown and slats closed in Ink (83 to 85 % of the edge); hoop cleanly drawn. |
| 5 | Pixel cleanliness | 7 | 23 to 28 single-colour pixels in burst f1 to f3 on under 1000 opaque pixels, the highest density in the set after chips; the spray flecks are 1 to 2 px. |
| 6 | Light, form and material | 8 | W6 lit crests and top edge, W5 floor rows, oak slats keep their own ramp. |
| 7 | Value hierarchy in context | 7 | Crown about 8:1; the held pool is 3 rows and almost disappears in-game. |
| 8 | Style and set consistency | 8 | Same oak and hoop treatment as arena_cask. |
| 9 | Animation | 8 | Contact 60 ms, rise and fall of the crown, hoop arc and roll give follow-through; 500 ms total. |
| 10 | Originality and world fit | 8 | Ale burst and rolling hoop belong to the cellar. |

**Overall 7.8. Does not ship** (lowest 7).

Ranked fixes:
1. Make the held pool (burst f4 and f5) read: 5 rows not 3 at the centre, the staves lying 1 px proud of it with their lit W5 tops, so the end state survives the boss standing over it.
2. Merge the single-pixel spray flecks in burst f1 to f3 into 2 px drops (target under 15 per frame, in line with arena_cask creak).

## arena_shelf

| # | Criterion | Score | Note |
|:-|:-|:-|:-|
| 1 | Palette discipline | 8 | One accent ramp (M) on the lip, dropped from the wreck; bottles in L1 and F1, glints in C6. |
| 2 | Silhouette and readability | 8 | Plank on knee braces, the bow, then a clear V and a heap. |
| 3 | Scale, grid and technical fit | 8 | 160 x 64, anchor and walking row as noted; boards touch x 0 and 159 only in break f0 to f4, before the stock leaves the line. |
| 4 | Outline and line quality | 8 | Falling boards closed in Ink (93 to 100 %); the lip correctly has no Ink as a platform. |
| 5 | Pixel cleanliness | 8 | 30 to 43 single-colour pixels on 2100 to 2300 opaque pixels (about 2 %), lower density than arena_die break. |
| 6 | Light, form and material | 8 | Lit lip, oak body, darker wreck planks with W4 tops; iron braces in N4 to N6. |
| 7 | Value hierarchy in context | 8 | Body median only about 2.9:1, but the lip and keg heads carry the read and the wreck sits clearly on the cellar floor in-game. |
| 8 | Style and set consistency | 8 | Kegs and oak match arena_cask. |
| 9 | Animation | 8 | Creak 6 x 250 = the 1.5 s shift, steady 8 to 10 % per frame; break ramps 19 to 32 % then settles at 6 and 3 %, a good ease. |
| 10 | Originality and world fit | 8 | Cellar stock (kegs, bottles, tankard) tells the room. |

**Overall 8.0. Ships** (no criterion below 8).

Optional polish: one more lit row on the plank body would lift the body contrast over 3:1.

## arena_chips

| # | Criterion | Score | Note |
|:-|:-|:-|:-|
| 1 | Palette discipline | 8 | V ramp in Act 3, Gold and Bone chips, F3 rim on fall and contact only. |
| 2 | Silhouette and readability | 8 | The tower and its rim read at 1x; the pile reads as chips. |
| 3 | Scale, grid and technical fit | 8 | Cells, anchor, binary alpha correct. |
| 4 | Outline and line quality | 8 | Ink closed on every post-contact frame (100 % from f2). |
| 5 | Pixel cleanliness | 6 | 25 to 38 single-colour pixels on about 570 opaque pixels (5 to 7 %), the worst in the set; the edge-on shed chips are 1 to 2 px slivers. |
| 6 | Light, form and material | 7 | Lit caps on the stack; the slivers lose all form. |
| 7 | Value hierarchy in context | 7 | About 4.2:1 in the mock; in the ring the shed chips sink into the red wash. |
| 8 | Style and set consistency | 8 | Matches arena_die's Velvet and Bone treatment. |
| 9 | Animation | 7 | The stack jumps from nine (squashed f1) to five in one 60 ms step while the shed chips appear high above it with no path from the stack (29 % change); the rest is well timed at 450 ms. |
| 10 | Originality and world fit | 8 | A chip tower from the gallery is right for the Vault. |

**Overall 7.5. Does not ship** (lowest 6).

Ranked fixes:
1. Redraw the shed chips as 4 x 2 or 3 x 3 clusters with an Ink line and one lit face (two face-up chips as ellipses), so no chip is under 2 px in any dimension; this also clears most single-colour pixels.
2. Bridge f1 to f2: shed two chips in f2 still touching the stack top, then the rest, so the count runs 9, 7, 5, 4, 3 rather than 9, 5.
3. Lift the shed chips' lit face to N8 or F6 so they survive the ring's red wash.

## arena_pulpit

| # | Criterion | Score | Note |
|:-|:-|:-|:-|
| 1 | Palette discipline | 8 | Cold stone (C and N), one accent ramp (T) for water; 516 W1 pixels on the lectern are warm in an Act 2 arena where 4.4 keeps warmth to the player and loot. |
| 2 | Silhouette and readability | 8 | Drum, plinth and stair read at 1x; every topple frame is legible. |
| 3 | Scale, grid and technical fit | 8 | 144 x 96, anchor stable, idle bbox fixed. |
| 4 | Outline and line quality | 8 | 71 to 85 % Ink edge; the re-lit tilted frames keep clean steps. |
| 5 | Pixel cleanliness | 7 | Clean except the contact frame: 125 single-colour pixels at topple f5 (others 20 to 60), concentrated in the spray. |
| 6 | Light, form and material | 8 | Top key holds through the tilt; stone, iron rail, moss and paper are distinct. |
| 7 | Value hierarchy in context | 7 | Cosmetic, so sitting at about 3:1 is right; the sunk wreck reads under the water. |
| 8 | Style and set consistency | 8 | Matches arena_bell's Act 2 palette and weight. |
| 9 | Animation | 8 | Topple 850 ms with an even 19 to 27 % build and an 8 to 10 % sink; the new mid-fall frame bridges the old gap. Idle drips are subtle (1 % change) but loop cleanly. |
| 10 | Originality and world fit | 9 | The open hymnal on the drowned wreck adds story. |

**Overall 7.9. Does not ship** (lowest 7).

Ranked fixes:
1. Clean topple f5: gather the spray into 2 px drops and rows (target under 40 single-colour pixels, as the other frames).
2. Swap the lectern's W1 and W2 for N2 and C1 shadows with one N6 light, so the only warm pixels in the basin stay the player's and the loot's.

## Summary

| Prop | Overall | Lowest | Verdict | Top fix |
|:-|:-|:-|:-|:-|
| arena_cask_fall | 7.8 | 7 | No | Thicken the held pool to 5 rows with the staves proud of it |
| arena_shelf | 8.0 | 8 | Ships | None required |
| arena_chips | 7.5 | 6 | No | Shed chips as Ink-lined clusters of 2 px or more |
| arena_pulpit | 7.9 | 7 | No | Gather the contact-frame spray into 2 px drops |
