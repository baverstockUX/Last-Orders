# Critic r2: boss splash cards and painted combat VFX

Calibrated against the shipped boss idle sprites (assets/art/sprites/*/boss_*idle*). Sources checked: all alpha 0/255, splash figures 12 to 26 colours, VFX 3 to 4 tones.

## Part 1: splash cards (verdict: clearly better than a plain name banner)

They give the boss a face before the fight, colour-code the act, and the figure breaking the frame top looks shipped. The text layout holds at 150%.

**Wardens (Cellar, Iron, Ratcatcher): 7 / 6 / 7.** Strong mass, with keys, padlock and moss reading at 1x. The in-game sprite has brown leather wraps that only the Ratcatcher's sack echoes, and the Iron Warden is a near-grey copy.
Fixes: put the sprite's brown wraps on the Cellar shoulder and forearm. Top-light the shoulder boulders, because the concentric shading counts as pillow shading under bible rule 4.6.2. Give the Iron Warden one accent, a rust or F5 rim.

**Rat Kings (Rat, Plague, Gilded): 7 / 6 / 6.** The profile, sceptre and crown match the sprite. The ermine collar reads as a row of boulders. The crown is orange flame where the sprite's is gold with jewels. The Plague cough is four flat circles, and the Gilded cape reads as lava.
Fixes: make the collar scalloped fur with black ermine tails. Change the crown to gold F5 with gem pixels. Give the ear an inner-shade step.

**Choirmasters (Drowned, Tidal, Bellwether): 8 / 7 / 7.** These have the best likeness of any family: hood ring, blue face and green tentacle beard all match the sprite. On the Bellwether, the bell is cropped and the grey hood drops the act's teal.
Fixes: show the bell whole. Add one shade step to the flat face plane. Add 1 to 2 px of throat inside the black mouth hole.

**Lantern-Keeper: 6.** The lantern is a strong focal point, but the face sits on the same brown ramp as the beard. It reads as a carved wooden mask with a stray blue brow band. His sprite signature, the hammer, is missing, and the book reads as a grey slab.
Fixes: put the skin on a lighter or warmer ramp than the beard. Remove the brow band. Swap the book for the hammer head.

**Croupier family (Croupier, Champion, Loan, High Roller): 8 / 7 / 7 / 7.** The Croupier is the best card in the set: mask grin, card in the hatband, raised hand and d20. The Champion matches its sprite, but its face is a grey slab under the cap, and the left epaulette floats like a comb at the edge. The variants differ only by props, so at 1x the name carries them.
Fixes: put a lit cheek and eye glint on the Champion. Attach the epaulette to the shoulder line. Enlarge each variant's prop.

## Part 2: painted VFX (verdict: painted beats code-drawn decisively)

The old effects were translucent soft circles that break bible rules 8.2 (alpha) and 4.6.5 (no gradients) and read as debug blobs. The painted strips are crisp and match the game's pixel style.

- **Hit sparks: 8.** The normal streak and frost shards read clearly, and the crit is a correct 8-ray starburst. The crit is missing from the contact sheet and the fight captures, so it is not yet shown in-game.
- **Dusts (step, land, kick): 6.** Solid grey lumps with lit tops read as pebbles. Left on the floor they look like rubble.
- **Puffs (dust, fumble, candle): 6.** They use the same lump shapes as the dusts, and the three colourways are barely distinct.
- **Arcane burst: 7.** The crescent swirl is distinctive.
- **Flame and ember bursts: 7.** The jagged rims are good, but the two are near twins.
- **Heal burst: 6.** Reads as blown leaves. It lacks the "+" glyph that bible section 4.3 requires as the shape backup for heals.

## Top five fixes

1. Redraw dusts and puffs as dust: trailing, fragmenting edges, shrinking fast. Tint the candle puff warm H5, and make the fumble puff droop.
2. Lantern-Keeper face: separate the skin's value from the beard's, and restore the hammer.
3. Rat King collar and crown: fur instead of boulders, and gold with jewels instead of flame orange.
4. Heal burst: add rising "+" glyphs.
5. Cellar and Iron Warden: add the leather wraps, remove the pillow shading, and give the Iron Warden an accent. Then capture the crit spark in-game.
