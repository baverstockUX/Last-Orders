# Prologue art, round 6: traveller and props lane

Answers the shrine ribbon (A 7.1, B 7 polish) and the arrival traveller (A 8.1 to 8.3, B 8.1 to 8.3) items of `critics/round5/critic-a.md` (A) and `critic-b.md` (B). Scripts: `assets/art/_wip/prologue/props.py` (shrine only) and `traveller.py`. Rebuilt with `python3 build_prologue.py traveller props check`. Coordinates are shipped PNG pixels, read back with PIL.

Previews here, on Umbra N3: `props_1x/4x/6x.png` (shrine, waymarks 7, 5, 3, 1, wet 1); `traveller-small_strip_1x/4x/6x.png` (4 walk frames, then the idle); `arrival_crop1x/4x.png` (flipped on the title exterior, as round 5's crop).

## Invariants

| Check | Result |
|:-|:-|
| Names and sizes | Unchanged: strip 192 x 48, idle 48 x 48, shrine 36 x 55, waymarks 24 x 32. |
| Alpha, palette, trio, orphans | Binary alpha, 0 off-palette, no trio, 0 orphans in every traveller and prop file (check.py). |
| Determinism | Second rebuild byte-identical (md5) for every traveller and prop file. |
| Kept as passed | Waymark code untouched (tallies 7, 5, 3, 1 and top light as round 5). Cup, candle, die, cap and the shrine's top light untouched. |
| Traveller anchor | Heights 34, 34, 35, 34, idle 34 (top rows 14, 14, 13, 14, 14); bottom row 47 every frame; faces right. |

## 7. Shrine ribbon

| Fix | Change and pixel check |
|:-|:-|
| No blood read | The tails no longer run down the stone. The band stays (Wine F2 over Maroon F1, rows 34 and 35 across the shaft) and now carries a tied bow at the front: two loops (rows 33 to 36, x 13 to 16 and 19 to 22) with a 2 px Scarlet F3 lit top each and a 1 x 2 Ink hole, round a Maroon knot. Two short tails leave the knot sideways at about 25 to 30 degrees (rows 37 to 40): the left one droops to x 10, the right one lifts out to x 25. Each ends in a forked cut: two prongs round a 1 px notch of bare stone. Longest vertical red run in a tail: 3 px; the only taller red is the compact bow itself (6 rows). Kept Wine as cloth, not a new tone, so the offering note stays. |

## 8. Arrival traveller

| Fix | Change and pixel check |
|:-|:-|
| Scarf reads (A 8.1, B 8.1) | Back-edge Straw W6 stopped from row 19 to 31 (0 W6 pixels there in any frame); that edge is Ash N5. The wrap is now a 3-row band across the whole neck and shoulder: 2 Honey W5 rows over a Tan W4 row (rows 22 to 24 on contact), with a 2 px Oak knot at its back end. The tail is 3 px wide (W5 outer, W4 middle, W3 against the cloak) from row 25 to 31, stepping back 1 px every 2 rows; its last 2 rows are one step down (W4, W3, W2) and break the silhouette. 25 W5 pixels a frame. At 1x the Honey band between hood and cloak is the clearest warm mark on the figure. |
| Hood and shoulders (B 8.2) | Hood lowered 1 row (crown row 14 against 13; the hood drops a crown row, the cowl is unchanged), so it is 10 of 34 rows. Shoulders 1 px wider each side over rows 24 to 28 (front H4 rim moves out with them). |
| Tunic (A 8.3, B 8.2) | Steel C3 2 x 2 at the chest with Damp C4 lights, then a 1 px C3 strip down the front opening to row 32 (10 blue pixels a frame), matching the Newcomer's Steel tunic and Damp lights (art bible 5.2, palette C3, C4). |
| Walk life (A 8.2, B 8.3) | The whole hem sways 1 px (forward on contact, back on passing, centred on down and up), folds included. The tail tip swings opposite (back on contact and down). Hood bob: the crown rises 1 px on passing (top 13) and holds row 14 on the down frame while the body drops. The swing leg lifts higher: foot 3 rows off the lane on passing (knee row 40) and reaching to x 29 on up, so the two legs alternate clearly. |

## Not changed

Walk timing (planted foot 3 px back a frame, 12 px a cycle), lean, outline, the H5 hood rim, boots. Cart, signpost, tree, far light, glint, waymarks.

## Known limits

The down frame keeps the crown on row 14 (not dropped with the body), because a dropped crown would make the figure 33 px, under the 34 px floor. The bow's loops are 4 rows over a 2-row band, so at 1x it is a small red knot with two flicks rather than a legible bow; the drip read is gone at every scale.
