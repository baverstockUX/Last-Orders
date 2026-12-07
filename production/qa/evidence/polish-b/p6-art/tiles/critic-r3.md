# Critic round 3: Act 2 (cistern) and Act 3 (vault) tiles and platforms

How I scored: the Act 1 tiles (`assets/art/tiles/act1/tiles.png`) are the yardstick and score about 7. I checked both new sheets by script. Every pixel is in the master 32 colours plus T (Act 2) or V (Act 3), and alpha is only 0 or 255. Both pass the palette lock and the alpha rule.

## Act 2 solids: 7/10
These sit comfortably beside Act 1. The bricks are clean, the 2 px lip (T6 then T4) reads at 1x, and the drips sell "wet". The before version was flatter blue noise. Two weak spots. The T1/T2 "dark brick" cells read as holes. Every lip carries the same drip run, so wide floors show a stamp rhythm.
- Raise the dark brick cells to T2/T3 with a 1 px T1 bottom edge, so they read as wet stone, not voids.
- Make 2 or 3 lip variants with drips at different x positions, and put them in the 8 variant slots.
- Drop the lone 1 to 2 px mortar highlight dashes on bricks that already have a lit top edge. They are orphan pixels at 1x.

## Act 2 platforms: 6/10
The cold temperature is right; the old orange plank broke rule 4.4. The plank is 6 px and the brackets are neat. In the rooms, though, the plank body (T1, T2 and T3, with T1 rivet holes) sits on the dark gate and wall and disappears. At 2x only the 1 px T6 line reads, so the platform looks like a wire, not something to stand on.
- Lift the plank body to T3/T4 and keep T1 only for the 1 px underside.
- Turn the rivets into T4/T5 highlight dots, not T1 holes, so they catch light instead of punching through.
- Make row 1 of the lip T5, not T5 over T1. A lip a full 2 px bright reads the way the solids do.

## Act 3 solids: 6/10
Panelled cabinet wood fits a counting house, and the plinths read as furniture you can stand on. But the top reads as a ribbon, not a lit lip. The rows go V6 pink, then V4 dark magenta, then F5 gold, so a dark band sits between two bright ones. The 1 px vertical grain streaks repeat in every panel, which is close to banding and busy on wall columns. The motif is also close to the card tables in the background layer behind it.
- Lip: make the brightest step the top row (F5 or V6), make row 2 one step down, and drop the dark V4 band between them.
- Halve the grain streaks and turn them into 2 px clusters at varied heights. Leave some panels plain.
- The V1 inner frame line works like an ink outline (rule 8.2: interior lines use the darkest wood tone). Change it to wood W1 `#3A1F1A` or N2.

## Act 3 platforms: 7/10
This is the clearest collision read in either act: a gold plank with lit ends and small brackets, unmistakable at 1x. It has the same stripe problem as the solids (V5 over V4 over gold). In the candle-lit rooms it is the hottest thing on screen and competes with the light sources.
- Fix the lip order as for the solids.
- Pull the plank body down one step (F4 or W4 instead of F5/Spark) and keep Spark for the lip and the ends only.
- Cut the board seams from every 8 px to every 16 px, to calm the run on long platforms.

## Top five fixes
1. Act 2 platform body: lift it to T3/T4 so it separates from the gate and wall behind. This is the worst readability problem in the set.
2. Act 3 lip order on solids and platforms: brightest row on top, no dark V4 band.
3. Act 3 solid grain: fewer streaks, made of clusters, with some plain panels.
4. Act 3 platform: drop the body one step so the candles stay the brightest thing.
5. Act 2 solids: lip drip variants, and the dark brick cells as wet stone, not holes.
