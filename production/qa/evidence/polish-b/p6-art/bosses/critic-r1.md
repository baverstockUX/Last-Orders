# Boss sprites, critic round 1 (2026-12-07)

Calibration: the shipped Cellar Warden and Drowned Choirmaster idles, which are clean, chunky and about a 7. notes.md was not read. All three source sets pass the palette check (23 to 25 colours) and use binary alpha only. The in-game shots I sampled were idle, tells, strikes, phase changes, hurt and death for each boss.

## Lantern-Keeper (Act 2): 6/10
Strong silhouette with a hood, hook-pole and hammer, the warm lantern sits well against the cold teal, and the boss is the right size beside the Newcomer. Below the head, though, the figure is a box: the apron looks like a wooden board, the two boots are flat bricks, and the raised arm in the hammer_fall wind-up merges into the hood as one orange blob.
- Wind-up: draw the upper arm and elbow as a distinct 3-tone shape clear of the hood, and move the shoulder up 2 to 4 px.
- Boots and legs: add a heel and toe split and a one-tone shadow under the apron hem. Change the foot pose across idle and move frames, because both boots are identical in every frame.
- Line up the lantern socket with the hook tip in every frame. In the hammer_fall strike the lantern floats over the chest. In the hammer_fall strike and in death, the hammer head is drawn below the floor line.

## Croupier (Act 3): 5/10
The top hat, mask, collar and diamond hem make a memorable ringmaster read, and the headless-suit death is a good idea. Against the arena, though, it is purple on purple: the coat and arms disappear into the curtains, so at 1x the gloves float with no visible arm. The limbs are stick-thin and do not change shape between poses.
- Lift the coat one step (V4 to V5 lights) and give the sleeves a 2 px V6 rim along the top and outer edge so each arm reads against the V2 and V3 curtains.
- Give the forearm a 1 to 2 px taper and a cuff break, so the gloves attach to something.
- Props: the dice and cards have a lilac outer outline, which breaks the Ink N1 rule. The die pips sit off-grid (one face shows 5 irregular pips). Draw one suit pip per card instead of a pip row across the fan.

## Rat King throne and litter (Act 1): 6/10
The fanned stave throne gives the boss a big, readable crown-like silhouette, and the litter carried by rats is charming. In the arena, though, the dark brown staves and grey-violet rat sink into the brick. The bearer rats are 1 to 2 tone grey blobs, lost among the swarm. The king stands on the plank instead of sitting in the throne.
- Give the staves a lit top cap (H4 or H5, 2 px) and darken the iron bands to separate them from the wall.
- Bearers: give each rat an Ember red eye and a bone rim, and add an alternating 1 px leg cycle in move frames so the litter visibly walks.
- Seat him: put a cape fold over the cushion and a bent haunch line, so the rise animation has somewhere to rise from.

## Evidence gaps
- The Croupier death captures are off-screen at the right edge. Recapture with the boss centred.
- In the Rat King and Croupier "death (settled)" shots nothing remains in the arena. Confirm whether a corpse or an empty throne is intended to stay.

## Top five fixes, ranked
1. Croupier: lift the coat values and add a V6 arm rim so the arms separate from the curtains.
2. Lantern-Keeper: fix the lantern anchor and the hammer clipping below the floor in strike and death.
3. Lantern-Keeper: redraw the wind-up arm so it is clear of the hood.
4. Rat King: add a lit top cap to the staves and give the bearers eyes and a rim.
5. Croupier props: Ink outline, pips on the grid, and one pip per card.

Also (staging, not art): in several Lantern-Keeper shots and one Croupier shot, the one-way platforms draw over the boss's head. Check the boss's z-index.
