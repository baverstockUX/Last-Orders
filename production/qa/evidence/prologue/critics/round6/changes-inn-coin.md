# Prologue art, round 6: inn, coin-a, coin-b changes

Targeted fixes only, from the inn, coin-a and coin-b sections of `critics/round5/critic-a.md` and `critic-b.md`. Scripts: `assets/art/_wip/prologue/inn.py`, `coin.py`. Built with `python3 build_prologue.py inn coin check`. Coordinates are 1x pixels; numbers measured in the output PNGs after the final build. Nothing else in the three frames was touched.

## Global checks

| Check | Result |
|:-|:-|
| Size, alpha | 640 x 360, alpha binary (check.py). |
| Palette | 0 off-palette colours, 0 orphans (check.py). |
| d20 trio | False for all three. |
| Determinism | Rebuilt twice; MD5 of all three files identical. |
| coin-b lock | Build log: "coin-b differs from coin-a in 49,355 px; outside the mask: 0 px". Coin-a's trail change is made by the shared `wet_trail`, so it is mirrored in coin-b. |

## Inn

| # | Change (critic item) | Measured |
|:-|:-|:-|
| 1 | **Purse: one slack lobe, mouth to camera** (A 1.1, B 1.1). The two-bump peanut is gone. 26 x 12 at x 372, y 264: one low Tan lobe whose top is a single shallow curve (4 px of rise), wider at the bottom than the top, sagging into the neck; three 2 px Oak crease steps running from the neck back across the Tan; a gathered Ink neck; the mouth flared at the right end and turned up to the camera as a 3 x 2 Ink void with a 3 px Honey far lip and an Oak near lip; Char cast shadow. Every pixel has a 4-connected neighbour of its own colour, so the orphan sweep no longer eats the outline. | Box x 372 to 397, y 264 to 275: N1 83, W4 57, W3 122, W2 28, W1 18, **W5 4** (3 px lip and the cord's first pixel; round 5 had 15, two Honey crests). |
| 2 | **Cord ends at a sleeve cuff** (B 1.3). The hand stub is removed. A Steel sleeve end (C4 top light, C2 underside, Ink outline open towards the coat) reaches the table at x 421 to 430, y 266 to 272; the Honey cord runs from the mouth with a 1 px sag to it and ends in a 4 x 3 Tan loop over the cuff. | Seen at 1x and 2x: the cord now belongs to the Newcomer's sleeve. |
| 3 | **Floor speckle** (A 1.2, B 1.2). New `floor_clean` on x 150 to 330, y 250 to 300 (above y 250 the box is furniture: the barrel and the tinker's kit are left whole). Along each row every Ash/Pewter run under 4 px takes the commonest board tone in the 15 px about it; of the longer runs only the 6 nearest the window stay, cut to 10 px; the window's light patch (x over 255, y 285 down) is left. | N5 in x 150 to 330, y 250 to 300: 884 to **522**; N6 114 to 111. No grey run under 5 px is left outside the patch and the furniture. |

## Coin-a (critic A only)

| # | Change | Measured |
|:-|:-|:-|
| 1 | **Knuckle creases** (A 2a.1). In `plane_hand`, dark pockets of 14 to 100 px (and small non-skin holes enclosed by the hand) are filled with the finger's planes and redrawn as a soft 1 px Dark oak line 4 px long along the pocket's long axis (4-connected, so it survives the sweep), with a 2 px Honey upper lip where it lies on the Tan plane. The old 3 px horizontal crease stamps are removed. The long finger gaps (over 100 px) stay. | 24 pockets redrawn. Char (W1) in the hand box x 100 to 300, y 60 to 210: 3,997 to 3,620. No hole or bruise reads at 1x or 2x. |
| 2 | Trail glints joined (A 2a.3), shared with coin-b: one 4 px Ash run by the coin, one 3 px Dusk run further back, each on a single row. | - |

## Coin-b (critic B only)

| # | Change | Measured |
|:-|:-|:-|
| 1 | **Cloaks redrawn** (B 2b.1). Each hangs from the peg by its collar: a 3 px gathered collar, shoulders sloping out at once to 6 px each side with a Dusk top light down the left shoulder, a pointed hood flap hanging down the back (Umbra lit left edge, Ink right edge and Ink under its point), two Umbra folds spreading from under the hood to the hem, Ink shadow edge and hem; the hems are uneven (left cloak's right side 3 px longer, right cloak's left side); the right cloak hangs 5 px lower on a strap. Wainscot joints now at 11, 14, 12, 15, 13, 11, 14 px (B 2b.3). | Wall still N1 to N4 only. |
| 2 | **Stray greys removed** (B 2b.2). Inside the mask, x 0 to 262, y 115 to 225, outside the trail's own box, every Dusk/Ash/Pewter pixel takes the wood tone voted along the plank slope. | 96 px cleared. Greys in x 0 to 200, y 115 to 225: N5 24 and N6 41 to **0**. |
| 3 | **Trail continuous for 20 px** (B 2b.3; same code in coin-a). For the first 20 px from the coin the smear is 6 px tall, with no top jitter and no breaks in its Umbra upper band (Ink seams no longer cut it); past 20 px it breaks up as before. | N3 per column, x 232 to 251: 2,2,2,2,2,1,1,1,2,2,2,2,2,2,2,1,1,1,1,2 (the 1s are where the glints sit on the top row); no gap. Identical in both frames. |

## Not done / known limits

- Critic A's other inn notes (scarf tail taper, 1.3) and coin-a hand top light (2a.2) were not in this round's brief and are unchanged.
- The trail's widened Char body sits on a mostly Char board, so its added height reads mainly through the continuous Umbra band.
- A grey shape at x 312 to 330, y 250 to 258 (88 px, at the box's right edge, under the Newcomer's table) is untouched; it reads as part of the window-side floor light rather than speckle.
