# Tiles critic, round 2: Act 2 cistern and Act 3 vault

Calibrated against `assets/art/tiles/act1/tiles.png` and the shipped Act 2 and 3 backgrounds. Palette check (script): act2 uses 22 colours, master plus T only; act3 uses 24, master plus V only. Alpha is 0 or 255 in both. Both pass the palette lock.

## Act 2 solids: 7/10
The bricks are bigger and calmer than in `before/`, the teal moss lip reads at 2x, and the wall now sits clearly in front of the dark backdrop. But every brick has the same top-left highlight dash and a mid-blue face, so at 2x the wall looks stamped, and the stone carries almost no teal, so the act colour lives only in the moss.
- Vary the highlight: about a third of bricks get no dash, and a few get a 2 px dash on the right instead.
- Remove the `~~` glyph brick or use it only rarely. It reads as a repeating stamp at the pillar foot in `cistern_steps`.
- Swap one darker brick per tile to T2 `#0F3036`, a wet stain, so the stone itself says cistern.

## Act 2 platforms: 7/10
It reads as a riveted iron catwalk and suits the cistern. The pale top line keeps it readable. But it is teal on teal-lit rooms, so it pops less than the old orange plank did, especially inside the candle glows in `choir_loft`.
- Add a 1 px T1 `#08181C` underside line along the whole deck so it separates from green glows.
- Space the rivets evenly. The gap at each 16 px seam shows the tile repeat.
- Thicken the bracket diagonal to 2 px where it meets the deck. At 1x it nearly disappears.

## Act 3 solids: 5/10
The gilt top lip is strong, but the faces are large flat V2/V3 fields with a few scattered 2 px speckles. Next to the painted curtains and wheel, they look unfinished, like cardboard. The stiles are offset row to row like brickwork, which is wrong for joinery, and the faces sit close in value to the background wainscot.
- Line the stiles up vertically and give each panel a 1 px lit bevel: a V4 top-left edge and a darker bottom-right edge. That makes it read as a raised panel.
- Replace the speckles with a 2-tone vertical woodgrain run or a quiet diamond inlay echoing the background. No isolated pixels.
- Redraw the coin decal so it reads as a coin: round, with a rim and a highlight. It is currently an ambiguous brown lozenge.

## Act 3 platforms: 7/10
This is the clearest platform silhouette in either act. The bright gilt lip reads instantly at 1x, and the brackets match the room's brass. Its three full-length parallel stripes (pink, gold, orange) border on banding, and it is hot enough to swallow the candle sitting on it.
- Break up the gold stripe with 1 to 2 px darker gaps between boards every 12 to 20 px.
- Drop the pink top line to V5 for part of its length, or stop it short at the ends, so it is not one ruler-straight stripe.
- Add a 1 px dark gap under the deck before the brackets so the bracket reads as hanging.

## Top five fixes, ranked
1. Act 3 solids: align the stiles and add a raised-panel bevel plus woodgrain in place of the speckle (the largest gain).
2. Act 2 platforms: add a dark underside line so the deck separates from the teal glows.
3. Act 2 solids: vary the brick highlights and retire or rarify the `~~` glyph brick.
4. Act 3 platforms: break the gold stripe into boards to kill the banding.
5. Act 2 solids: add T-ramp wet stains to the stone so the solids themselves carry the act's colour.
