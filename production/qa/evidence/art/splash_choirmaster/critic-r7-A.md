# Critic A (art director lens), round 7: Tidal Choirmaster splash figure

Asset: `assets/art/ui/splash/ui_splash-tidal-choirmaster_figure_128x120.png` on its backdrop.
Viewed: `sheet_tidal_r6_r7_1x_3x.png`, `ingame_entrance_tidal_choirmaster.png`, `metrics.md` (Round 7), plus my own
crops in `/tmp/sp7a/` (wave at 4x, curl at 6x, banner at 2x, and a set row at 3x of Cellar Warden, Croupier's Champion,
Drowned Choirmaster and Tidal). Rubric: art bible Appendix A, read with 4.4 to 4.6, 5.3, 5.4 and 8.2.

## Summary

Round 7 is a clear step up from round 6. The curl now reads as a hollow under a thinning lip rather than a pale ring
round a dark mouth, the lower card is lighter and holds against the banner panel, and the four combed streaks have
become three swells. The boss itself (crown, skull, red eyes, teal hood, baton) is unchanged from the passed Drowned
card and still leads at 1x and in the banner. What holds it under 8 is the wave's material: below the curl it is
still a broad flat C3 field (52 percent of the wave) with a stepped C5/C6 top edge, and at 1x and in the banner it
reads as a draped blue sheet or slab over the boss's lap more than as moving water. The three ridges read as short
dark dashes at 1x rather than swells, and the curl's tip ends in three pale specks against the cope rim instead of a
clear landing.

## Criteria

| # | Criterion | Score | Notes |
|:-|:-|:-|:-|
| 1 | Palette discipline | 8 | 23 colours, 0 off-palette, master plus T only. Frost C for the wave keeps Act 2 cold (4.4); C ramp used in order, C1 to C2 in the hollow, C5 and C6 on the lip. Red throat and F3 eyes kept as on the sprite. |
| 2 | Silhouette and readability | 8 | Pipe crown and hood dominate at 1x and at banner scale, as on the passed siblings. The curl adds a readable hump at lower left without breaking the crown read. |
| 3 | Scale, grid and technical fit | 8 | 128 x 120, binary alpha, 0 orphans, bbox 0,2,127,118, open foot row as both siblings, same rig and shadow cut. |
| 4 | Outline and line quality | 7.5 | Ink outline closed. The curl's outer arc steps cleanly. The wave's top edge from x 40 to 125 is better than r6 (no shelf over 7) but the runs still go up and down (5, 5, 5, 3, 3, 4, 4, 7, 7, 5, 5, 6, 7, 3), so it reads as a stiff hem rather than one swelling line. |
| 5 | Pixel cleanliness | 8 | No orphans; the two C1 separators at (36,74) and (37,75) are a deliberate diagonal. The tip's break clusters (2 x 2 and 2 x 1) are within the 2 px rule but read as specks at 1x. |
| 6 | Light, form and material | 7 | Top key consistent; curl has real form now (lit lip, C2 back wall, C2 turn-under). But the water body is one flat C3 plane with three short lit-over-dark dashes; there is no sense of water mass rolling towards the curl, and next to the hood's teal cloth folds the wave reads as another cloth. Water and cloth are not yet clearly different materials. |
| 7 | Value hierarchy in context | 8 | Face and red eyes lead, wave second; under-1.5:1 share 22.6 percent, in line with the passed Drowned (23.3). In the banner the lower card holds against the dark panel. |
| 8 | Style and set consistency | 7.5 | Same rig, outline, rim and head as the passed Drowned and Bellwether. Large flat lower fields exist in set (Warden's coat, Champion's plum coat), but those carry crisp fold streaks; the wave's flat plane is the least drawn area of any shipped card and sits a notch under them in hand. |
| 10 | Originality and world fit | 8 | The Veteran wave adds story to the Drowned base and belongs to Act 2 and the choir basin; nothing resembles existing IP; no text. |

Criterion 9 not applicable (still asset).

**Overall: 7.8** (70.0 / 9). No criterion below 7. Does not ship under the 8.0 rule.

## Ranked fixes

1. **Make the wave body read as water, not a sheet (criteria 6 and 8).** Turn the three ridges into swells that
   travel towards the curl: longer, gently curved lit backs (C4, with a C5 highlight run of 2 to 3 px on the
   crest of each) that sweep up and left into the curl's back, with the dark faces below them following the same
   curve. Break the big C3 field with one broader C2 trough between the near and middle swells so the plane has
   rise and fall. Aim for the body to look like it is feeding the curl, so the motion reads at 1x.
2. **Give the top edge a cresting foam line (criteria 4 and 6).** Replace the even C5/C6 hem from x 40 to 125 with
   a single steady slope (monotone runs) carrying two or three broken foam caps (C6 clusters of 2 to 3 px with a C5
   underside), so the edge reads as water breaking along its length and not as the fold of a blanket.
3. **Land the curl's tip (criterion 5 and 6).** Make the hook's end one clear C6/C5 foam splash of 3 to 4 px
   where it hits the face, rather than three separate specks; keep the hollow open below it. Check it at 1x in the
   banner, where the specks currently vanish against the cope's T6 rim.
4. **Minor:** the lit band on the curl's back runs straight down the left edge for about 10 rows; bend it with the
   form so it does not read as a vertical stripe.
