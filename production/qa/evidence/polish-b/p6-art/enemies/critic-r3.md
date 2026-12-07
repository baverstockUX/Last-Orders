# Critic r3: Cinder Guest, Card Knight, Dice Imp

Calibrated against shipped Cellar Grunt and Drowned Thrall idles (solid, modest: about a 7 by this game's standard). Source files checked: alpha is 0/255 only; 20 / 15 / 12 colours. Scores are for a player at 1x to 2x in motion.

## Cinder Guest: 7/10
The silhouette is strong (top hat, torch, hunched coat with lava cracks), the attack arc smear is good and the death, where the hat lands last, is charming. The head is an unreadable near-Ink blob against the dark brick, and in-game two guests merge into one red-black mass.
Fixes:
1. Put a 2 px F3 ember eye on the face plus a 1 px H5 rim along the brow and beak so the face separates from the wall.
2. Make hurt different from idle: tilt the torso back 2 to 3 px, lift the hat 1 to 2 px and add a white-frame flash. At present it reads as idle.
3. Add a 1 px lit edge (H4/H5) along the coat's back contour on the torch side, so overlapping guests split.

## Card Knight: 6/10
The idea is right (playing-card shield, pip tabard, plume). The card-shield-overhead variant and the card-scatter death are the best moments. But the magenta body sits on magenta velvet curtains, so in-game only the white card and grey helm read. The limbs are 1 to 2 px thin and the lance thrust is short and limp for a 128 px cell.
Fixes:
1. Value-separate the body from Act 3 backgrounds: darken the tabard mid to V3, lift its rim to V6 on the light side and make the plume V5/V6 with an Ink core. Right now plume, body and curtain share V4/V5.
2. Extend attack frame 1 to the full reach the bible grants (about 60 px past the anchor) with a 2 px bright smear. Hold the extended frame 1 tick longer and add a forward lean of 2 to 3 px.
3. Thicken the forearm and the legs below the knee by 1 px and give the boots a lit top edge. The legs vanish into the floor in-game.

## Dice Imp: 7.5/10
This is the most readable of the three. A white cube head on a small body is unmistakable at 1x, and showing the pip count on the die it holds overhead is a clever, legible telegraph. The death that breaks into pieces is good. The wings and tail are V4 on V4 curtains, and the held die in idle is a 5 px speck.
Fixes:
1. Give the wings a V6 leading-edge rim and an Ink membrane line so they read against the curtains.
2. Enlarge the idle and move-held die to 7 x 7 px with one visible pip, so the attack payload reads before the windup.
3. On the death frames 3 to 4, move the scattered cube faces closer together; at 1x the two halves read as separate objects.

## Top five fixes, ranked
1. Card Knight: value-separate the body and plume from the Act 3 velvet (V3 mid, V6 rim). This is the biggest readability loss in play.
2. Cinder Guest: an F3 eye and an H5 face rim, so the head stops disappearing into the cellar walls.
3. Card Knight: a full-reach lance thrust with a held smear frame.
4. Cinder Guest: a hurt pose that actually differs from idle.
5. Dice Imp: a wing rim against the curtains.
