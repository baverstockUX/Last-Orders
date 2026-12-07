# Enemy sprites, critic round 2 (Cinder Guest, Card Knight, Dice Imp)

Calibration: Drowned Thrall and Loan Shark (shipped) sit at about 7.5 to 8. Mechanical checks on the shipped strips all pass: alpha is 0 or 255 only; Cinder Guest uses 20 colours (master + H), Card Knight 15 and Dice Imp 14 (master + V); each uses one ramp. Notes.md and critic-r1.md were not read.

## Cinder Guest: 6.5 / 10
A good idea that reads at once: a top hat, a round coat and a torch. The death (hat drops, body crumbles into embers) is the best animation in the set. But in the Act 1 lighting the charcoal head and hat sink into the wall, and the round coat reads more like a beetle shell than a guest's coat.
1. Add a Bone N7 rim (1px) on the hat crown, the brim and the back of the head, as Act 1 needs. At present the top third of the silhouette has no rim.
2. The ember marks on the coat are parallel diagonal dashes, which read as stripes or banding. Turn them into 2 or 3 branching cracks of different lengths, and add a dark H1 lapel or button line so it reads as a coat.
3. Make the torch flame about 6 px tall with an H6 core. Right now the torch reads as a club, and the flame is what makes it a threat.

## Card Knight: 6 / 10
The playing-card theme is strong: a diamond tabard, a card shield, a card held overhead as a roof in the up stance, and a death where he falls apart into cards. The animation lets it down. He is stiff, his arm is a flat grey bar, and the attack barely moves his body. Only a 1px lance pokes out from behind the shield.
1. Attack frames 2 and 3: move the torso and helmet forward 3 to 4 px and lower the front knee, so the lunge carries his weight. Make the lance shaft 2px, with a lit V6 top edge, so it reads at 1x.
2. Break up the plume's shape. In the white flash frames it looks like a rabbit ear: curve it back and give it 2 or 3 jagged tips.
3. The legs are dark grey (N3/N4) and vanish on dark velvet. Give them a V6 rim on the outer edge and a 2px pink garter or knee cop.
Check the anchor too: in fight_act3_a the knight appears to hang below the top platform.

## Dice Imp: 7 / 10
The most charming of the three, and the easiest to read at 1x. A white cube body stands out on velvet. Its held die shows a pip count 1 to 6 during the wind-up, and that tell reads in game. The split-cube death is good. Weak points: the wings vanish into the curtains, and the attack is a vague poke with a smear arc that floats apart from the body.
1. Make the eyes Ember red F3 instead of amber, as 5.3 requires for enemies. At present this imp breaks the rule the knight follows.
2. Attack frame 1: start the smear at the hand and have it trail the die. Then show the die leaving the hand on frame 2, so it is clear what hits the player.
3. Give the wing membranes a 1px V6 top edge. Also close the gap between the hand and the floating die in idle frames 1 to 3.

## Top five fixes, ranked
1. Card Knight: give the lunge some body commitment and a 2px lance. Its attack is its whole identity and right now it reads poorly.
2. Cinder Guest: add the Bone N7 rim on hat and head, so the top of the silhouette survives dark rooms.
3. Dice Imp: switch the eyes to F3 red to match the enemy colour language.
4. Cinder Guest: redraw the ember stripes as branching cracks and enlarge the torch flame.
5. Card Knight: re-shape the plume and rim the legs. Dice Imp: rim the wings and connect the smear to the die.
