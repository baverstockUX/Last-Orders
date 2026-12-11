# Prologue art, round 4: traveller and props lane

Answers the traveller (item 8) and props (item 7, plus the far light from item 6) sections of `critics/round3/critic-a.md` (A) and `critic-b.md` (B), applying the union of both critics' fixes. Scripts: `assets/art/_wip/prologue/traveller.py` and `props.py`. Rebuilt with `python3 build_prologue.py traveller props check`. Round 3 outputs are kept in `assets/art/_wip/prologue/r3_backup/`.

All coordinates are 1x pixels in the shipped file. Every note below was checked by reading the pixels of the shipped PNG (palette-name dumps), not the script.

Previews in this folder: `traveller-small_strip_6x.png`, `traveller-small_strip_4x.png`, `props_6x.png`, `props_4x.png` (props on an N4 ground).

## Invariants (check.py and own scan)

| Check | Result |
|:-|:-|
| Names and sizes | Unchanged: strip 192 x 48, idle 48 x 48, shrine 36 x 55, waymarks 24 x 32, far light 48 x 24, cart 72 x 51, signpost 36 x 55, tree 60 x 101. |
| Alpha, palette, trio | Binary alpha, 0 off-palette pixels, no F5/F6/N8 trio, in every traveller and prop file. |
| Orphans | 0 in every traveller and prop file. |
| Traveller anchor | Heights 35, 34, 35, 35 px (top row 13, 14 on the down frame); bottom row 47 in every frame; faces right. |
| Determinism | Two rebuilds give byte-identical files (md5). |
| Untouched | Cart, signpost, signpost-wet, tree and tree-wet are byte-identical to round 3. |

## 8. Arrival traveller

| Fix | Change and pixel check |
|:-|:-|
| A8.1 / B8.1 hood (no beak) | The hood is a rounded dome (crown row 14, full width by row 18) with a flat, near-vertical front. The brow's H5 rim is at x 28 on rows 17 and 18 (frame 0); under it the face slot is Ink at x 26 to 27, rows 19 to 21, with a Tan W4 cheek at x 27 on rows 20 and 21. The brow overhangs the cheek by 1 px and nothing projects further forward. The back of the hood rounds into the shoulders with no point. Same in all frames and the idle. |
| A8.2 / B8.2 scarf | The tail now leaves a 3 x 2 knot at the back of the neck (x 18 to 20, row 24; Oak W3 shade at x 19), hangs down behind the sloped back, Tan W4 with a W3 tip, 2 px tall at the root and 1 px at the tip. Measured from the knot's rear pixel (18, 24) to the tip: contact 45 degrees, 5.7 px; down 45 degrees, 5.7 px; passing 37 degrees, 5.0 px; up 37 degrees, 5.0 px (lifted about 8 degrees); idle 45 degrees. With the knot it is 6 to 7 px. The kink differs per frame: a hook at the tip (contact), a vertical drop mid-tail (down), a level step mid-tail (passing), a flat root (up). It never sits level with the shoulder. Its Ink edge is closed (no lone pixels) and the orphan sweep no longer eats or grows it. |
| B8.3 narrower hem | The bell is 13 to 14 px at the hem (15 to 16 px with the outline, rows 36 to 41) against 21 to 22 px in round 3. |
| B8.3 lean | Hood and shoulders 1 px forward in every frame; the back slopes from x 18 at the shoulder (row 26) to x 15 or 16 at the hem, while the front stays at x 29 down to the hem. |
| A8.3 stride | The front hem is 1 px shorter than the back (front row 40, back row 41). Leg (N2) shows on rows 41 to 45 in contact, passing and up, and on rows 42 to 45 on the down frame: 4 to 5 px above the boots. Boots keep the W3 top and toe pixel. |
| A8.4 folds | Two N3 folds of different lengths that curve into the hem (rows 28 to 39 and 31 to 38), not parallel verticals. |
| Tunic | The Steel tunic (C3 with a C4 pixel) moved inside the narrower front edge (x 27 to 28, rows 25 to 27), so the H4 front rim stays continuous. |

Not changed: the walk timing (planted foot 3 px back a frame, 12 px a cycle, as in round 3). The lane placement (B8.4) is game layout, not art.

## 7. Props

| Fix | Change and pixel check |
|:-|:-|
| A7.2 / B7.1 shrine identity | Rebuilt as a stone wayside pillar, no wooden post or box. Bottom up: a two-step stone base (rows 48 to 54, 28 px wide at the ground row 54); a coursed N4 shaft (x 8 to 27) lit N5 on the left 2 columns, N3 on the right 2, with two N3 course lines and offset joints; a lit ledge (N6 row 30, N3 underside rows 31 to 32) projecting to x 3 to 32; the pillar head with a round-arched niche (rows 15 to 29; arch rows 15 to 16 narrow to 6 px at the top) ringed by a 1 px N2 voussoir line, Ink under the arch (rows 15 to 18), N2 back wall, a lit N3 right jamb; a carved roundel (a raised boss, N6 top left, N5 face, N3 lower right) at x 15 to 20, rows 10 to 14, under a low N2 to N4 slate cap; and a stone ball finial on top. |
| B7.1 ribbon | A Wine ribbon round the shaft (row 35, F1 with an F2 lit run at x 8 to 12) with a knot (F2 at x 23 to 24) and two F1 tails hanging on the right to row 39: 21 F1 and 7 F2 pixels. |
| B7.1 candle | The dead candle is centred: Bone N7 / Pewter N6 at x 17 and 18 (the canvas centre is 17.5), rows 23 to 28, a 2 px Ink wick at x 17 rows 21 to 22, no flame, and a drip down its right side pooling on the sill to x 20 (row 29). |
| A7.2 / B7.2 dice cup and die | Left of the candle, a flared leather cup lies tipped on the ledge: Bark W1 base end raised 1 px (rows 24 to 28), Dark oak W2 body with an Oak W3 top, widening from 4 to 7 px to the mouth, which faces right as an open oval: Tan W4 rim (x 8 to 11, rows 23 to 29), Ink inside (x 9 to 10, rows 24 to 28), and 2 Honey W5 pixels on its top lip. An Ink edge separates it from the stone. The die (N7 top, N6 front, N5 side, a 1 x 2 Ink pip) sits at x 13 to 15, rows 26 to 29, one clear column from the mouth. It is a cup with a die rolled out of it, not a log. |
| A7.1 / B7.3 tallies | The notches are now N3 cuts, 3 px deep from the lit left edge (the edge pixel included, so the silhouette stays whole), each with a 3 px N6 lip on the row below, then 2 rows of lit stone before the next: cuts every 4 rows. Shipped cut rows: 7-stone 5, 9, 13, 17 (gate) and 22, 26; 5-stone 8, 12, 16, 20; 3-stone 10, 14, 19; 1-stone 14. The five-gate slash is a 1 px Ink diagonal from the upper right of the first cut down across cuts 2 and 3 to the fourth cut, with an N5 lip where it crosses plain stone. All four gate cuts keep their N3 and their N6 lip. No Ink bites and no numerals. |
| A7.3 stone undersides | The 2 stone rows above the grass in each column are N3, so each stone sits in the ground (for example, the 7-stone row 28 is N3 right across). The wet waymark-1 follows, as it is derived from the dry one. |
| A6.3 / B6.1 far light | Every opening lit: the main window is now 3 x 3 (x 12 to 14, rows 14 to 16; H5 with 2 H6 pixels top left) with a 1 px H3 sill line under it (row 17); the gable window 2 x 2 H5 has an H3 spill row under it (row 10); a new lit door slot 2 x 5 (x 21 to 22, rows 15 to 19, H5 over H4) with an H3 then H2 spill on the ground in front of it (rows 20 and 21); the byre door keeps its H4/H3 and gains an H2 ground spill (row 20). Warm pixels H3 to H6: 18 in round 3, 40 now. The four openings differ in size and height, so they do not make a face. |

For the game code (B6.1, not art): a runtime Hearthlight point light, low energy, about 40 px radius, centred on the far light's door, still gives the halo.
