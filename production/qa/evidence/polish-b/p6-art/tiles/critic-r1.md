# Critic R1: Act 2 (cistern) and Act 3 (vault) tiles and platforms

Calibrated against `assets/art/tiles/act1/tiles.png`, which I'd score 7. Both new sheets pass the palette lock (Act 2 uses master + T, Act 3 uses master + V) and the alpha rule (only 0 or 255). notes.md not read.

## Act 2 solid tiles (cistern brick): 7/10
They match Act 1's brick language and read cleanly as solid ground on the cistern-steps blocks, and they sit well against the dark teal background.
On the downside, the brick faces are flat with one stamped highlight dash each, and the drain and `~~` carvings repeat at a visible interval along long floors.
- Add a second, darker brick variant (T1/C1 face) on about 1 in 6 bricks, as Act 1 does, to break the evenness.
- Vary the length and position of the highlight dashes: 2, 3 or 4 px, offset from each other, not centred every time.
- Use the drain and wave-carving tiles about half as often, and never two in one 8-tile run.

## Act 2 platforms (teal grate): 6/10
The grate is true to the act and to the bible (4.4: no warm pixels), and the slots and brackets are crisp.
In play it is thin and teal on teal, so it reads worse than the old orange planks did, especially away from a candle pool.
- Make the whole top lip row A6E0CC (step 6), not broken dashes, so the standable edge always reads.
- Add a 1 px T1 underside shadow row so the grate separates from the background below it.
- Thicken the frame by 1 px or brighten the slot surrounds a step. Right now it nearly vanishes at 1x.

## Act 3 solid tiles (vault panelling): 5/10
These read as flat-filled drawers or cabinets, not a vault. Big untextured V3 fields sit next to the busy, hand-rendered curtains and wheel, and they look like placeholder art.
The saturated magenta blocks are the loudest thing on screen, and they share a hue with the Card Knight standing in front of them.
- Drop the panel fill to V2 (#3A1238) with a V3 bevel top and left, plus a 1 px V1 shadow bottom and right. That gives depth and frees the magenta for the characters.
- Add a dither-free grain or a velvet nap: 2 to 3 scattered V4 flecks per panel, varied by tile.
- Replace the upward-pointing diamond marks, which read as "jump here" arrows, with a lozenge or keyhole inlay, and cut the nail-dot noise on the rails by half.

## Act 3 platforms (brass shelf): 7/10
This is a clear win over the old planks. The pink and gold lip and the bracket legs read instantly against the dark wheel, and they fit the gaming-hall fantasy.
The lip's gold dashes are a bit regular, and the shelf has no underside.
- Add a 1 px #3A1F1A underside row so the shelf has thickness.
- Break the gold dash rhythm. Space the dashes irregularly, or use a single continuous F2CF8C highlight with 2 to 3 bright glints.
- Give the bracket a 1 px darker inner line so it doesn't read as a flat triangle.

## Top five fixes (ranked)
1. Act 3 panel fill: V3 to V2, with a bevel. This fixes both the flat look and the clash with Card Knight.
2. Act 2 grate: make the top lip continuous and add an underside shadow, so it stays readable outside candle light.
3. Act 3 inlays: replace the arrow-like diamonds and thin out the nail dots.
4. Act 2 bricks: add a dark variant and vary the highlight dashes. This kills the visible repetition.
5. Act 3 shelf: add an underside row and break the gold dash rhythm.

Verdict: Act 2 is shippable (tiles 7, platforms 6). Act 3's platforms are shippable (7), but its solid tiles (5) need one more pass before they can sit beside the room art.
