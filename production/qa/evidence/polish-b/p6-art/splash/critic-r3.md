# Critic r3: boss splash cards and painted combat VFX

Scale: the dialogue portraits (hal, brenna) are about 7.5. All 28 source files pass the palette lock (no off-palette colours, at most one ramp each) and have binary alpha.

## Splash cards (128x120 figure)
| Card | Score | Reason / fixes |
|:-|:-|:-|
| Croupier | 8 | Strongest card. Grin, hat card, d20 and gloved hand read at 1x, and the likeness to the idle sprite is exact. Fixes: break up the flat purple of the collar spikes with one V2 fold; add a 1px V6 rim to the hat brim. |
| Croupier's Champion | 7 | Cap, epaulette, rake and card fan match the idle sprite. The face is bone-white, but the in-game face is slate grey. Fixes: shade the face one step darker toward the idle's grey; add a 1px Ink gap between the card fan and the cuff. |
| Loan Champion | 7 | The contract and wax seal make a clear variant. Fix: the contract covers the rake head, so show 2-3 tines above it. |
| High Roller | 6.5 | The lower die sits on the card fan and they merge into one white mass. Fix: move that die 6px up or right, clear of the fan. |
| Lantern Keeper | 7 | Hood, lantern on the line, hammer and chain all match. The face and beard share one brown ramp, so the face reads as a wooden mask (the Hal portrait solves this). Fixes: shift the face 1 step warmer or lighter than the beard; add a 1px dark line under the moustache. |
| Drowned Choirmaster | 7 | Good likeness: a pale mask in a teal hood with a weed beard. The hood is a lumpy ring that reads as a diving helmet. Fix: flatten the hood's top lobe, and add a 2px T6 rim on the head and shoulders as §4.6.3 asks. |
| Tidal Choirmaster | 6.5 | The wave band and foam give the variant a clear idea. The blue-grey hood loses the teal identity. Fix: keep the hood in T3/T4 and put the variant colour into the wave alone. |
| Bellwether | 6 | The bell reads, but the mauve-grey hood matches neither Act 2 nor the in-game sprite, which stays teal. Fix: make the hood teal again and keep the grey on the bell housing only. |
| Rat King | 7 | Crown, sceptre and ermine match the idle sprite. The ermine band is the brightest, biggest shape on the card and outweighs the head. Fixes: shrink the ermine by 4px; add an M step-5 rim on the head; give the snout one more plane change. |
| Plague King | 6.5 | The mould crown and green clump read. The clump is a noisy blob that covers the snout. Fix: cluster it into 3 clear lumps per §8.2. |
| Gilded King | 6 | The gold robe under the white trim reads as pie crust. Fix: put 2-3 dark H2 fold lines in the gold and make the scallops irregular. |
| Cellar Warden | 6.5 | The mould hump, red eyes and padlock carry over. The idle sprite is mostly brown leather with a small head in profile, but the card is grey armour with a large frontal face. Fixes: bring the brown apron or torso back into the lower third; shrink the head by about 15%. |
| Ratcatcher Warden | 6 | The net's white knot dots are noise at 1x, and the rat on top is too small to read. Fix: draw the knots in a mid tone and enlarge the rat to about 14px. |
| Iron Warden | 5.5 | It has only 12 colours and a flat grey-on-grey look. The orange outer halo reads as a sticker outline and breaks the §8.2 Ink outline. Fixes: make the halo an inner 2px rim; add one warm accent (rivets); separate the head from the pauldron. |

Variants share the base sprite in game, so a variant card that recolours the whole figure (Iron, Bellwether, Tidal) loses likeness. Variant cards should change props, not the body.

## Painted VFX
The painted strips replace the code-drawn circles, a big improvement: they read clearly in all three acts.
| Family | Score | Reason / fixes |
|:-|:-|:-|
| Hit spark, normal and frost | 7 | Directional slashes with good shard breakup. Fix: frame 0 of the normal spark is a shapeless blob, so give it a point toward the hit direction. |
| Hit spark, crit | 6.5 | Big and readable, but its uniform 1px rays look like a vector lens flare. Fixes: taper the rays (2px then 1px); vary the ray lengths; in frames 4-6 keep the ray tips together instead of letting them break into loose sticks. |
| Dust (land, kick, step) | 6 | Correct and quiet. The dissolve frames turn into line-art arcs. Fix: dissolve into pixel clusters, not outlines. |
| Puffs (dust, fumble, candle) | 5.5 | Fumble frame 4 reads as the letter "M" and candle frame 4 as a "?". Fix: redraw both frames as broken clusters. |
| Arcane | 7 | The star-to-crescent swirl has character. Fix: frame 5 is nearly empty, so hold one more cluster. |
| Flame burst | 6.5 | Fix: the yellow square in frame 2's core reads as a UI glyph, so round it. |
| Ember burst | 6 | Fine, but too close to the flame burst. Fix: make it smaller and more trailing. |
| Heal | 6 | Almost invisible at 1x on dark floors. Fix: make the crosses 1px larger and add a 2px ground band in the bright green. |

## Top five fixes
1. Iron Warden: change the halo to an inner rim, add a warm accent, separate the head.
2. Bellwether and Tidal: put the teal hood back and change props only.
3. Cellar Warden: bring the brown body back and shrink the head to match the sprite.
4. Puff glyph frames (fumble "M", candle "?") and the flame burst's square core.
5. Crit spark: taper the rays and tie the late frames together; make the heal readable.
