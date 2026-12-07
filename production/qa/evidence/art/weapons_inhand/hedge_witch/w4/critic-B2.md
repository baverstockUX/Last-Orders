# Critic B2: Hedge Witch in-hand strips, round w4 (rapier)

The brief asks for the rapier only. The cleaver passed earlier and I have not scored it again. The bar is 8.0 overall. I calibrated against the passed Newcomer n8 rapier (closeup/rapier_heavy_6x_part1) and her own staff strips. I treated the body pixels as approved rig output and did not score frame timings, as the brief says.

Coordinates are cell-local (128 x 80 cell, x right, y down). Frames are 0-based.

Evidence I used: rapier_4x, rapier_act1_held_2x, closeup/rapier_attack_2_6x, closeup/rapier_heavy_6x_part1, check.md, the n8 rapier heavy closeup, and the raw strips' pixels (palette census across all four strips, steel-tone counts and colour maps of a1 f0, a1 f1, a2 f0, a2 f1, a3 f1, heavy f0, f1 and f2).

Tone key: W = 244,237,225 (cream), l = 203,191,184, m = 152,140,148, d = 106,94,110 (dark steel), c = 242,207,140 (warm rim), # = Ink.

## What changed since w3

- **Dark steel in the hit frames (my w3 fix 1): done.** All four held frames now split the underside. a3 f1 row 55 is d at x 91 to 98 and l at x 99 to 106; heavy f2 row 55 is d at x 93 to 100 and l at x 101 to 108; a1 f1 has d at (93 to 96,54), (97 to 98,53) and (91 to 92,55); a2 f1 has d at (92 to 93,56), (93 to 96,57) and (97 to 98,58). The cream top stays as the hit flash. The held frames now have the same lit top, mid and shadowed root as the travel frames.
- **Heavy f2 motion effect (my w3 fix 2): done.** Two speed lines, row 51 x 95 to 109 and row 58 x 95 to 108, warm c for the first four pixels then cream. Rows 52 and 57 are empty, so they sit a pixel clear of the blade's Ink lines at rows 53 and 56. With the star at (114,51 to 57) the heavy hit is now the only thrust with an effect, which is how her staff heavy works. On the Act 1 brick it reads at once as the heaviest of the four held frames.
- **Leftovers (my w3 fix 3): done.** The guard top on heavy f2 is capped: (91,52) c with Ink at (91,51). The heavy f0 steel chip in front of the hand is gone; the hilt is warm k and h tones. One cream pixel remains in the hand at (62,61) (see fix 3).
- **New anticipations.** a1 f0 now chambers the blade up and back over her shoulder (blade from about (50,56) to the tip at (34 to 35,48), c rim over m and d), and a2 f0 draws it low past her hip (blade (64 to 70, 63 to 66), c over m). Both are clear changes of direction against the hit frames that follow, which helps both silhouette and animation. heavy f1 now tilts the raised blade, tip at (73,17), clear of the top edge.
- check.md: 0 off-palette, 20 colours, binary alpha, nothing on a left, right or top edge, frame counts correct.

## Rapier: 8.2, ships

| # | Criterion | Score | Note |
|:-|:-|:-|:-|
| 1 | Palette | 8.5 | Up from 8. Every frame now carries rim, mid and dark steel where the blade is visible. 0 off-palette, 20 colours |
| 2 | Silhouette | 8 | Up from 7.5. The two new anticipations (blade over the shoulder, blade low at the hip) and the heavy's speed lines give the four hit frames and their wind-ups distinct shapes. The body is still the same lunge in all four hits (rig output, not marked down) |
| 3 | Technical fit | 9 | Unchanged. Binary alpha, correct cells and counts, edges clear, heavy f1 tip at y 17 |
| 4 | Outline | 8.5 | Up from 8. Clean 1 px Ink above and below every blade, guard top now capped |
| 5 | Pixel cleanliness | 8 | Unchanged. The heavy f0 chip is gone, but two single-pixel specks remain: the l pixel at (46,56) on a2 f0, boxed in Ink, and the cream pixel at (62,61) in the hand on heavy f0. Both read as specks at 1x and the bible (5.4) asks for no single-pixel noise. The speed lines are 1 px tall but they are deliberate lines, not noise |
| 6 | Light and form | 8.5 | Up from 7.5. The held frames now have form, and that is where the player looks longest |
| 7 | Value hierarchy | 8 | Unchanged. On the Act 1 brick the blades and the heavy star and lines read clearly without fighting her face; the heavy star is still the brightest accent |
| 8 | Set consistency | 8 | Unchanged. Blade, guard, star and cream flash match n8; the grey pommel on heavy f1 matches the n8 heavy f1 grey pommel. Her free hand rests at the satchel |
| 9 | Animation | 8 | Up from 7.5. The heavy now reads heavier than attack_3, and the anticipations exaggerate in the opposite direction to each hit, as 5.4 asks. a2 f0 is the weakest key: the blade appears from behind her hip with no visible hilt, so it reads as a short stub |
| 10 | Originality | 7.5 | Unchanged. Well fitted to her, but nothing specific to the Hedge Witch |

**Mean 8.20. It ships.** No criterion is below 7.5. All three of my w3 fixes landed, which moves palette, form, outline, silhouette and animation up and takes the weapon from 7.9 to 8.2.

Top 3 fixes (polish, not blocking):
1. **Remove the speck on a2 f0 (cleanliness).** The single l pixel at (46,56) sits in its own Ink box ((45,55) to (48,57)). If it is meant as the pommel, make it a 2 px cluster (for example l at (46,56) and m at (47,56)) so it meets the 2 px minimum; otherwise remove it and its Ink.
2. **Connect the low draw on a2 f0 (animation, silhouette).** The blade starts at (64,63) straight out of the robe with no guard. A 2 to 3 px warm guard (c over k) at about (62 to 63, 62 to 63), capped in Ink, would show the hilt passing her hip and stop the blade reading as a stub.
3. **Recolour the cream pixel in the heavy f0 hand (cleanliness).** (62,61) is a lone W between k at (61,61) and h at (63,61). Make it h, or extend it to a 2 px highlight with (62,62), so it does not flash as a speck at her belt.
