# Prologue art, round 5: inn, coin-a, coin-b changes

Answers the inn, coin-a and coin-b sections of `critics/round4/critic-a.md` and `critic-b.md` (the union), led by the round 5 brief's six top issues. Scripts: `assets/art/_wip/prologue/inn.py`, `coin.py`. Built with `python3 build_prologue.py inn coin check`. Coordinates are 1x pixels in the shipped files; every number was measured in the output PNGs after the final build.

## Global checks (all three files)

| Check | Result |
|:-|:-|
| Size, alpha | 640 x 360, alpha binary (check.py). |
| Palette | 0 off-palette colours (check.py). |
| d20 trio | False for all three. |
| Orphans | 0 (check.py). |
| Determinism | Rebuilt twice; MD5 of all three files identical. |
| coin-b lock | Build log: "coin-b differs from coin-a in 49,263 px; outside the mask: 0 px". |

## Coin-a and coin-b (shared)

| # | Change (critic item) | Pixel-verified note |
|:-|:-|:-|
| 1 | **Flagon relief, no box** (brief 1, A 2a.1, B 2a.1). The old 22 x 11 framed glyph is replaced by an 18 x 14 tankard silhouette (`FLAGON`, at x 276 to 293, y 227 to 240): a bumpy Bone foam lip overhanging the rim, an Ash line under the foam, a body lit Bone on its left two thirds and Pewter on its right, a 1 px Ash right edge with a Dusk cast shadow, an open D-handle (Bone top, Pewter loop, Ash outer edge) round a 2 x 3 Char hole, and a flared foot. No straight frame round it; it stands on the coin's Pewter face. | In the relief box: N7 82, N5 43, N4 8, W1 6 (the hole). Clear of the fingertips (no skin pixel in the box). Handle and hole visible at 1x. |
| 2 | **Wet trail as a smear** (brief 2, A 2a.2, B 2a.2). The 1 px Soot core and the alternating dashes are gone. Now a broad, broken Char (W1) smear 40 px back from the coin, 5 px tall for 16 px, 4 px to 30 px, then 3 px, ragged top and bottom edges (fixed per-column pattern), gaps at 23, 24 and 34 px; its upper 1 to 2 rows are Umbra (N3, the window's grey in the water, broken every 11 px); three sparse Ash glints of 6, 4 and 4 px on its upper edge. Same code and pixels in both frames (only the hand's skin is protected in coin-a). | x 212 to 252, y 226 to 240. coin-b: W1 196, N3 34, N5 10 in that box. In coin-a most of it lies in the hand's shadow, so it reads there mainly by the glints and the cool upper rows. |
| 3 | **Right-hand table calmed, squiggle removed** (B 2a.3). A 1 x 9 mode filter along the plank slope (0.27) over the wood tones in x 330 to 530, y 130 to 300; the Ink squiggle box x 420 to 456, y 100 to 122 to Char. Done in coin-a's base, so coin-b inherits it outside the mask. | Ink in the squiggle box: **0**. |

## Coin-b

| # | Change (critic item) | Pixel-verified note |
|:-|:-|:-|
| 1 | **Revealed table in coin-a's hand** (brief 3, A 2b.1, B 2b.1). The noise grain is gone. Each pixel of the revealed table is copied from coin-a's own untouched table along its plank line (slope 0.27, down and right): the first clean run of coin-a table right of the mask (16 px or longer, never the coin, trail or mug) is mirrored back across the mask, so the plank tones, blotch shapes and coin-a's Ink board seams continue across without a join. Then x < about 112 (ragged along the planks) drops one step (Oak to Dark oak, Dark oak to Char), so the left falls off as in coin-a. | Every plank line found a clean source (build log: 0 missing). Tone shares, coin-b revealed x 120 to 340, y 130 to 215: W1 40.9%, W2 55.6%, W3 1.0%, Ink 2.1%; coin-a right table x 380 to 520, y 150 to 260: W1 31.1%, W2 61.8%, W3 4.0%, Ink 3.0%. Ink in x 0 to 230, y 115 to 215: 2.3% (seams, not blots). |
| 2 | **Wall block broken up** (brief 3, A 2b.2, B 2b.3). Umbra plaster with a peg rail (Soot over a Dusk lit row) and two hung cloaks (Soot silhouettes with a hood, Dusk shoulders, an Umbra lit left edge, an Ink fold); a 2 px Dusk dado rail at y 70 (sloping -0.045 with the room) over a Soot shadow row; Soot wainscot boards under it with an Ink joint and an Umbra lit edge every 13 px. Nothing above Dusk. | Wall in the mask x 0 to about 145, y 0 to 115. Colours there: N1 to N4 only. |
| 3 | Die face and empty chair as round 4. | - |

## Inn

| # | Change (critic item) | Pixel-verified note |
|:-|:-|:-|
| 1 | **Purse separated by value** (brief 4, A 1.2, B 1.1). 26 x 11 with its shadow: Tan (W4) leather with Honey (W5) top lights either side of a clear Ink notch (the collapsed dip), Oak lower side, a closed 4-connected 1 px Ink outline (round 4's diagonal outline steps were being eaten by the orphan sweep), a gathered neck and the mouth open towards the camera as an Ink void with a Honey upper lip and an Oak lower lip, a Char cast shadow two rows deep. The Honey cord runs from the mouth to the Newcomer's fingers. (Round 4's key had no entry for Honey, so the top light was never drawn: fixed.) | Box x 372 to 397, y 265 to 275: N1 85, W4 75, W3 62, W1 40, W5 15. The board round it is W3/W2, so the body is one to two steps lighter and outlined. |
| 2 | **Window is a window again** (brief 5, A 1.1). Upper sash panes Pewter (N6), leaded into small lights by 1 px Ash cames (x 345, 371, 382, 393; y 50, 61, 72), six small Bone (N7) glints (5 px L shapes) in the top left of a few lights; lower sash, behind the crowd, Ash with Dusk cames; the mullion (x 358 to 360) and transom (y 82 to 83) Dark oak with an Umbra shadow side. Only pane pixels are repainted, so the heads in front keep their shapes. | Upper sash x 334 to 403, y 38 to 81: N6 2487, N5 362, **N7 30** (glints only). W2 in the window 324. The lantern (F4/F5, 191 px, warm and saturated) stays the key; no Bone block. |
| 3 | **Scarf wrap folded** (brief 6). Two long turn lines across the wrap (a Honey ridge, an Oak band with a Dark oak core in the middle third, 2 px of Oak under it, gently bowed round the neck) and six creases of different length and slope with 2 px Honey upper lips and a Dark oak pocket where each dives under the next turn. | Wrap box x 486 to 570, y 170 to 200: W5 338, W4 629, W3 595, W2 51 (round 4: almost all W4 with two 10 px creases). |
| 4 | **Scarf tail less regular** (A 1.3, B 1.3). Fold widths 8, 14, 9, 16; fold troughs start 0, 6, 3 and 8 px down; two Honey crests stop 8 and 10 px short of the hem; one diagonal Oak twist (Honey lip) crosses two folds at y about 262. | Seen at 2x. |

## Not done / known limits

- Critic A's window light patch on the floor and sill line, and critic B's floor speckle pass (x 150 to 330, y 225 to 300): not done this round.
- The cord still ends at the small hand at the table edge rather than a separately drawn sleeve cuff (B 1.1, last bullet).
- Coin-a knuckle creases (A 2a.3) unchanged.
- In coin-a the trail lies mostly in the hand's own shadow, so it is quiet there by design; it reads fully in coin-b.
