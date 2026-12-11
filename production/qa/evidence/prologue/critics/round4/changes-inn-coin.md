# Prologue art, round 4: inn, coin-a, coin-b changes

Answers the inn, coin-a and coin-b sections of `critics/round3/critic-a.md` and `critic-b.md` (the union). Scripts: `assets/art/_wip/prologue/inn.py`, `coin.py`. Built with `python3 build_prologue.py inn coin check`. Round 3 outputs are in `assets/art/_wip/prologue/r3_backup/`. Coordinates are 1x pixels in the shipped files. Every number below was measured in the output PNGs after the final build.

## Global checks (all three files)

| Check | Result |
|:-|:-|
| Size, alpha | 640 x 360, alpha 255 everywhere (check.py: "alpha binary"). |
| Palette | 0 off-palette colours (check.py and own scan). |
| d20 trio | False for all three. No N8, F6 or W6-on-coin anywhere. |
| Orphans | 0 (check.py). |
| Determinism | Rebuilt twice; MD5 of all three files identical. |

## Inn

| # | Change (critic item) | Pixel-verified note |
|:-|:-|:-|
| 1 | **Purse reads as empty** (A 1.2, B 1.1). Redrawn flat on its side: Dark oak top face with a 1 px Tan top light along the upper edge and a dip in the middle where it has collapsed, Char front, a 2 px Pewter glint on the fold, an Ink outline with no frill. Gathered neck at the right end (Ink pleats) and the mouth an open Ink slit between an Oak upper lip and a Dark oak lower lip. Char cast shadow under it, 2 rows, reaching 2 px past its right end. | Purse body x 372 to 393, y 265 to 273; with shadow 22 x 11 (y 265 to 275). Colours in its box: W2 55, N1 54, W1 33, W4 16, N6 2. No Ink frill: the top outline is a single Ink row. |
| 2 | **Drawstring to the traveller's hand** (B 1.1). A Honey line from the mouth straight along the board with a 1 px sag to the Newcomer's fingers, now drawn at the table edge (W4/W5 knuckles, W3 fingers, Slate cuff joining his sleeve). | Cord runs x 394 to 417, y 269 to 271, and touches the hand's Ink outline at (417, 271). Hand x 417 to 429, y 268 to 273. |
| 3 | **Tinker is a tinker** (B 1.2). The pointed hat is erased (wall filled back from neighbouring N4/N5/N6) and replaced by a battered round-crowned hat: dented crown (Ink crease), Oak/Tan top light from the lantern, Char band, a brim that droops at both ends with a nick. A small pot hangs from an Oak strap on his near shoulder: Ash/Dusk body, Pewter rim, a 1 px Bone glint. | Hat x 186 to 221, y 90 to 102; no hat pixel above y 90 (old peak reached y 84). Pot x 180 to 188, y 119 to 127, strap from (184, 119) to (192, 111). Beard and eyes untouched. |
| 4 | **Scarf in 3 tones plus a highlight, vertical folds** (A 1.1). Wrap: Straw rim on its top edge only, Honey 2 rows, Tan body, Oak in the bottom 3 rows and on the far side, one Oak crease with a Honey lip. Tail: four vertical folds of 10, 13, 10 and 15 px (Oak trough, Tan body, 2 px Honey crest), phased from the tail's smoothed left edge so they run straight. | Tail box x 540 to 590, y 210 to 330: W4 2221, W3 1348, W5 677, W2 22 (edge leftovers), the rest is coat and outline. Clusters of 2 px or fewer in x 480 to 640, y 90 to 270: 202 px in round 3, **8 px** now. |
| 5 | **Window stepped down** (A 1.3). Panes to Ash N5, with Pewter N6 only on the top row of each pane and the pane edges beside the mullions and frame. | Window box x 333 to 406, y 38 to 112: N5 4701, N6 205, **N7 0**. The lantern (F4/F5) is now the only bright warm block behind the figures. |
| 6 | **Speckle merged** (A 1.4, A 1.5, B 1.3). New `despeckle`: a 1 x 7 mode filter along the floorboards (y 250 and down, off the drawn figures), a 3 x 3 mode filter on the hearth stones (x 556 to 640, y 100 to 280), then every same-colour cluster of 2 px or fewer outside the stamped details (purse, hand, hat, face, pot, lantern, fire, steam, crowd faces) takes the commonest colour round it. | 4-connected same-colour clusters of 2 px or fewer, whole frame: **254 before, 57 after** (the same count method gives 254 on the round 3 file, matching critic A). In x 480 to 560, y 90 to 180: 100 px before, 4 px after. |

## Coin-a

| # | Change (critic item) | Pixel-verified note |
|:-|:-|:-|
| 1 | **Coin resized to the hand** (A 2a.1). Centre (284, 232), under the index and middle fingertips. | Face x 253 to 314 (**62 px across**), y 216 to 247. |
| 2 | **Thin edge, no brown band** (B 2a.1). The source's coin footprint (ellipse centre (300, 248), 58 x 36) is repainted as table copied from the board 70 px below it, then the coin is drawn: 2 px milled Ash side (Dusk ticks every third column) over a 1 px Ink contact shadow. | Column x 294 from the face down: N5 (lower rim), W2 (tarnish), N5, N5, N5, N4, N4, **N1**, then W1 table. No W2/W3 band under the coin. Edge 3 px including the Ink line. |
| 3 | **Worn face** (B 2a.2, A 2a.3). Pewter face, Bone upper rim, Ash lower rim and a dished Ash crescent, a broken Dark oak tarnish arc in the lower third, four Ash scuffs, and the tankard relief redrawn at coin scale (22 x 11) as a struck relief: Bone on its upper-left edges, Ash on its lower-right, Pewter fill, Char only in the handle hole. | Relief box x 274 to 295, y 226 to 236. |
| 4 | **Coin is the brightest thing** (brief). The window's remaining Bone rows go to Pewter (in both frames, so the lock holds). | coin-a N7 pixels: 84, all inside x 277 to 311, y 216 to 234 (the coin). No colour brighter than N7 in the frame. |
| 5 | **Hand by planes** (A 2a.2). Finger gaps (Char runs of 14 px or more) become Dark oak lines with a Char core; all other skin is Oak, with a Tan top plane (the 4 rows under any edge or gap above) and a Dark oak underside (2 rows over any edge below); clusters of 2 px or fewer inside the hand are merged; three short Dark oak knuckle creases; the Honey rim limited to the knuckle box x 140 to 262, y 60 to 122. | Tan now sits in bands along the upper edge of the back of the hand and of each finger (seen at 3x); the free-floating Tan blots of round 3 are gone. Small clusters in coin-a: 116 in round 3, **79** now (hand area x 0 to 245, y 0 to 200: 266 px after the plane pass alone, 32 px after the in-hand merge). |
| 6 | **Push trail as a sheen in both frames** (B 2a.3). A Soot smear from the coin's left edge back 44 px (3 px wide tapering to 1), its far edge broken with 2 to 3 px Ash runs, and four flat glint runs: Pewter 5 px by the coin, then Ash 4, 6 and 3 px. Only the hand's skin is protected, so it shows in coin-a. | Trail x 209 to 251, y 228 to 236. Glint runs: N6 x 247 to 251 at y 235; N5 x 239 to 242 at y 234, x 228 to 233 at y 232, x 219 to 221 at y 230. Trail pixels compared row by row: identical in coin-a and coin-b. |

## Coin-b

| # | Change (critic item) | Pixel-verified note |
|:-|:-|:-|
| 1 | **Lock kept**. coin-b is coin-a outside MASK_B. The mask now also takes in the hand's cast shadow on the table (the arm mask grown 18 px on the table, plus the heel shadow box x 0 to 130, y 140 to 228), because a shadow with no hand is the light-logic error critic A names. | Build log: "coin-b differs from coin-a in 46,904 px; **outside the mask: 0 px**; mask bbox x 0 to 362, y 0 to 267 (69,889 px)". Round 3's mask was 40,383 px, bbox x 0 to 352, y 0 to 270. |
| 2 | **Revealed table repainted** (A 2b.1, B 2b.1). Every Ink and Soot pixel on the table inside the mask goes to Char; the table there is rebuilt as Char with Dark oak and a few Oak grain streaks from a fixed-seed noise field stretched along the boards and sheared to their slope (0.27), then the 1 x 9 grain mode filter. | Ink in x 0 to 230, y 115 to 215 (table only): round 3 **21.2%**, now **0.0%**. Untouched coin-a table right of the mask (x 363 and up, mug excluded): 3.7%. No coin-a seam meets the mask edge at the board slope, so no seam was carried in (build log: "seams carried into the revealed table: 0"); the revealed board is seam-free rather than given invented seams. |
| 3 | **Wet trail as a smear** (A 2b.2). Same trail as coin-a (item 6 above): a tapering Soot smear with broken Ash edge runs and flat glints, not a dashed line. | Same pixels as coin-a outside the coin. |
| 4 | **Die face scaled, solid pip** (A 2b.3). Parallelogram about 18 x 11 (corners (4,0), (18,1), (16,10), (1,9) from x 275, y 226), Bone face with Ash/Pewter bevels and a Char recess; pip a solid 3 x 2 Ink block at x 283 to 285, y 230 to 231. | Checked in the file: 6 N1 pixels at x 283 to 285, y 230 to 231, no eased corners. |
| 5 | Lit seat edge on the empty chair (B 2b.3, optional): **not done**. The seat is hidden by the table edge in this framing; adding one would mean redrawing the chair. | - |

## Known limits

- Coin-a still has 2 px clusters by design on the coin: the milling ticks (Dusk, 2 rows by 1 px) and the scuffs account for most of the 72 px counted in x 245 to 325, y 200 to 250.
- The coin-b revealed grain is a little more striated than coin-a's untouched lower-left table, though it has no Ink.
- The Newcomer's hand at the inn table is small (13 x 6) and partly behind the jug; the cord reads as running to his sleeve at play size.
