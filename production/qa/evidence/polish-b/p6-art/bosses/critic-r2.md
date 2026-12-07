# Boss sprites, critic round 2 (independent)

Calibrated against the shipped Cellar Warden and Drowned Choirmaster strips. All three sets are clean on source rules: alpha 0/255 only, 23 to 24 colours, Ink outline. Sampled 12 in-game shots per boss: tells, strikes, both phase changes, hurt, death, after death.

## Lantern-Keeper (Act 2): 8/10
Best of the three. The hooded, bearded bulk, hook pole and hanging lantern make a silhouette you know at once. The hammer-fall smear and the death slump onto the lantern both land. It sits above the Warden's standard.
Fixes:
1. The right arm is one tan tube from shoulder to fist with no elbow. Add a 2 px elbow break and a darker underside tone on the forearm.
2. Below the apron, the legs merge into the purple-grey cloak. Put a T5 rim or a value step on the front thigh so the stance reads.
3. Phase strip: frames 4 and 5 are only the hammer raised. Add 1 or 2 frames of the head snapping up or the shoulders heaving so the phase change feels like a beat, not just another windup.
Observation: in the hammer-fall and chain-lash tell captures the boss faces away from the player. Check facing at windup start. Separately, the banked-fire strike hazard is flat orange and yellow rectangles that look like placeholders (VFX, outside this set).

## The Croupier (Act 3): 8/10
Strong character design: the top hat, the collar spikes, the pale grin, and the gold diamonds along the hem. Gold and white keep it readable against the purple curtains. The card-deal and wheel-sweep strike poses have real snap.
Fixes:
1. In idle and move, the near-side glove floats at hip height with no sleeve or cuff linking it to the body. Draw 3 to 4 px of sleeve or a cuff.
2. The skirt pleats are ruler-straight single-pixel lines from waist to hem. That looks vector-cut. Taper or break them, and add one mid-tone fold per panel.
3. The coat's main purple sits near the curtain's value. Add a 2 px V6 rim across the shoulders and hat brim, which the bible requires for bosses, so the upper body separates from the backdrop.
Death frame 2 to 3: the head disappears with the hat. Keep the face visible for one more frame so it doesn't read as decapitation by mistake.

## Rat King throne and litter (Act 1): 7/10
The concept is good: a king carried on a litter of rats, then dismounting with the tail free in phase 2. The empty throne left in the room is a nice story beat. The execution is flatter than the other two. Torso, arm and haunch are large grey cylinders with 2 tones each, and the fanned plank back reads as a turkey tail more than a throne.
Fixes:
1. The litter rats are a 6 to 7 px grey band that is noise at 1x. Use fewer, larger bearers (4, about 10 px each) with a clear head and ears and N7 rim, so "carried by rats" reads.
2. Break up the fan back: cross-brace or lash the planks unevenly, and add a crude seat or arm-rest silhouette so it says junk throne, not plumage.
3. Add a third tone and some fur texture (2 to 3 px tufts along the spine and haunch) to the grey body. The rim on the crown and ears is missing. Bosses need a 2 px act-colour rim on the head.

## Top five fixes (ranked)
1. Rat King: replace the litter-rat band with fewer, larger readable bearers.
2. Rat King: add fur breakup and a third tone to the grey body, plus the 2 px head rim.
3. Croupier: connect the floating glove with a sleeve or cuff.
4. Lantern-Keeper: add an elbow and forearm shading to the tube arm.
5. Croupier: add a V6 shoulder and brim rim, and soften the ruled skirt pleats.

Verdict: the Lantern-Keeper and the Croupier meet the 8 bar. The Rat King throne set does not yet.
