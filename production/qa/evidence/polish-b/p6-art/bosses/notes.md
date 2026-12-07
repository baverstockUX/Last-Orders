# Lane 6C: boss sheets (Lantern-Keeper, Croupier, Rat King throne)

Rigs: `assets/art/_wip/polish_b/bosses/` (`python3 build.py lantern_keeper croupier rat_throne`).
Per boss: `contact_1x.png`, `sheet_<anim>_4x.png` (on the boss room backdrop), `<anim>_3x.gif`,
`props_4x.png`, `check.md` (palette, alpha, anchor row, 1 px clusters), `ingame/` captures.
Veteran Rat King forms: `rat_king/forms/`.

## Round 1 (first full build, viewed at 4x and in game)
- Built all three sets, wired state-specific strips, lantern/chain/glow prop, hand emblem, empty litter.
- Found: off-palette H1 in the Keeper's apron line and the throne staves (palette test, 21 failures); the
  lantern floated beside the crook with no visible chain; the stave fan was first hidden by the king, then
  too wide; frames did not sit on the anchor row (Croupier 2 px, Keeper 1 px high); stage "idle" shots were
  taken mid-attack; the Croupier's forced phase 3 attacks were pre-empted.

## Round 2
- H1 replaced by N2; crook tip raised so the chain hangs in a straight line to the lantern ring; chain
  redrawn as dark tube with alternating light links and rust.
- Keeper: darker rear arm for depth, tunic folds, apron pocket, edge and scorch, larger hammer head, knuckles.
- Croupier: flat hat with sheen stripe, lapels, lit coat fold edges, no side rim (it muddied the coat).
- Throne: fan narrowed (9 degree steps), iron hoops clipped to the staves, cushion.
- Build: 1 px cluster clean-up (keeps eyes and glints) and per-frame grounding to the anchor row.

## Round 3
- Croupier hat read as a hollow outline on the dark room: crown lifted to V2 with V4 sheen and V1 shade.
- Throne: the king's tail ran down into the bearers' tail knot and read as a broom; it now curls up behind
  him on the platform and the knot is smaller.
- Keeper: rounded toe caps on the boots (were flat wedges).
- Stage: hits land from behind (the Croupier's phase 2 guard blocked the phase change, so earlier "phase 3"
  shots were really phase 2); the dummy is revived and re-targeted, so every attack in every phase is shot.

## Honest remaining weaknesses
- Keeper: legs and boots are still the simplest part of the figure; Chain Lash is drawn to about 158 px of
  its 240 px reach because the 320 px cell ends there (the hit shape is unchanged). Height with the crook is
  202 to 213 px, over the bible's 192 px figure; the body itself is about 150 px.
- Croupier: the dazed pose could bend further; the face is small at game scale.
- Throne: bearer rats are small and simple; the king reads as crouching on the litter more than seated.
- Veteran forms (plague_king, gilded_king) run every state on the same sheet; there is no per-form art and
  in the captures the two forms look the same as the base king apart from their name and attacks.

## For the lead (files outside this lane)
- `assets/art/manifest-characters.md` still says these three bosses stay procedural. Suggested rows:
  `lantern_keeper | 320x224 | anchor 160,223 | T ramp | sprite.json active`,
  `croupier | 384x256 | anchor 192,255 | V ramp | sprite.json active`,
  `rat_king | 320x224 | throne_* strips + throne_empty prop | sprite.json active (pending file removed)`.
- `enemy_arena.gd` PROCEDURAL_BOSSES still lists these three; its gallery caption is now out of date.

## Likeness (stable key features, for the splash cards; the revision round does not change these)
- Lantern-Keeper (Hal Coalhand, bound): faces right. Deep blue hood up (C2 to C4) with a short peaked brim and a
  2 px teal T6 rim on the hood and both shoulders; face in shadow, only two small Ember-red eyes and a wedge
  nose show; long brown forked beard with two grey strands down to the chest. Blue shoulder mantle and torn blue
  cloak down the back. Dark grey tunic, brown leather smith's apron with a belt and square iron buckle, two rusted
  iron chains crossed in an X over the chest. Bare tan forearms with broken iron manacles. Long wooden-hafted forge
  sledge with a big square iron head, held low in the front hand. A tall iron crook strapped to his back arcs over
  his head; the lantern hangs from its hook tip on a short chain: square iron frame, Ember/Gold panes, iron chain
  bands across it (the next band to break glows gold). Brown boots.
- The Croupier: tall thin ringmaster. Tall purple top hat, slightly flared at the crown, gold band, a playing card
  (white, red pip) tucked in the band, flat narrow brim, worn tilted back. Bone-white porcelain mask, an elongated
  egg, with one Ember-red eye slit, a red painted smile at the corner and a purple diamond on the cheek. High
  pointed purple collar wings to ear height, gold epaulettes, red bow tie, white shirt front, brown waistcoat.
  Long purple tailcoat flaring to a floor-length bell with a row of gold diamonds down the front panel and gold
  diamond tassels along a zigzag hem. White gloves; a gold cuff band on each sleeve.
- Rat King on his litter: the shipped Rat King (grey-violet rat, gold three-point crown with a red gem, bone-white
  ermine collar, deep red cape with a gold scalloped hem, sceptre) seated on a red cushion on a plank litter
  carried by four small rats; behind him a fan of seven tall barrel staves bound by two iron hoops (his throne back).

## Revision round (after critic-r1; references studied: Cellar Warden and Drowned Choirmaster idles at 3x)
Look 1 (sheets at 3x beside the references)
- Keeper: boots redrawn (cuffed shaft, rounded toe cap, heel and toe sole split by an arch notch; the rear boot is
  shorter and a step darker); the rear heel lifts through the idle; apron redrawn as leather (narrow bib, cinched
  belt, flared sagging skirt, fanned creases, pouch pocket, dark hem band, cast shadow on the legs) instead of a
  board with plank lines; front shoulder lifts 2 to 4 px in the wind-up.
- Croupier: coat, chest and sleeves lifted one step (V3 to V5), rear sleeve V2 to V4; sleeves have a padded shoulder,
  taper to the wrist, a gold band and a white cuff, and a lit V6 (front) or V5 (rear) edge along the top and outer
  side; dice are square or diamond only with 2 x 2 pips on whole pixels; fans show one centre pip on the front card
  and corner indices on the rest; props use the Ink outline (the lilac edge is gone).
- Throne: staves a step lighter with lit sawn caps, hoops darker and thicker; bearers get a Bone back rim, a 2 x 2
  Ember eye, lighter front row and a four-step leg cycle; the king sinks 8 px into the cushion with the cape pooled
  over it and a bent haunch in front; the phase change rises out of the seat; platform raised 5 px so the bearers show.
Look 2 (in game)
- Found that overlay details bled through parts drawn later (pix overlays are not depth-ordered): sleeve rims, boot
  details and rat rims are now real layers (`bosslib.flat`).
- Lantern: the crook tip is pinned over the lantern's data point in every standing frame (the rod flexes with the
  body), so the lantern hangs from the hook with a straight chain, high or low. Hurtbox points unchanged.
- Hammer Fall wind-up redesigned: any overhead heave crossed the lantern and the hood, so it is now a backswing over
  the rear shoulder with the front arm across the chest; the strike's first frame keeps the hand outside the lantern.
- Staging: the arena's world layer now sits at z 3 like a combat room's actors (platforms no longer draw over a boss);
  the "hammer below the floor" was the Keeper standing in the basin, so the stage has a mark (`--boss-x`, `--reach`)
  and puts the boss back on it before each step; the Croupier's death is on screen.
- After death: the empty litter now stays (it used to go with the body) and the Croupier leaves a `remains` prop (his
  last death frame). `*_death_b.png` is taken after the body has gone. The Keeper is never killed and stays kneeling.
Look 3
- Boot details lost their inner outlines (the toe cap read as an eye); Croupier dice hand moved clear of the mask;
  gold cuff band narrowed; stale `throne_rise` evidence removed.
Remaining weaknesses (honest)
- Keeper: face, beard, apron and arm are all Wood browns; the wind-up arm across the apron is brown on brown. In the
  real basin room he can still stand in the basin, where the hammer head overlaps the floor lip.
- Croupier: the white cuff merges with the glove; limbs are still capsule-built.
- Throne: bearers are about 22 px long and stay simple; Veteran forms differ only by tint.

## Revision round 2 (after critic-r2; all strips, sheets, gifs and in-game shots rebuilt under the same names)
Rat King throne and litter (the main job)
- Look 1: bearer band replaced by four large bearers in one file (about 30 px long, 17 px tall): humped body, round
  head with wedge snout, one big ear with a pink inside, 2 x 2 Ember eye, Bone N7 rim along the back and ear, own
  curled tail, a four-step walk (fore and hind on opposite beats, 2 px lift, body bob). One is brown so the file
  reads as individuals. The tail-knot broom is gone. The stave fan is gone: the back is five mismatched planks of
  uneven height (split board, cask staves, grey crate slat), a crooked nailed cross-brace, two rope lashings with
  knots and a loose end, a candle stub on the tallest plank. A crate seat with the cushion, and a near armrest on a
  post in front of his thigh; his near leg now bends over the seat edge with the shin hanging to the platform.
- Look 2: the king's grey read as two flat tones, so the rig's frames go through a fur pass (`FurFrame`): a lit band
  under the top edge, a shadow band on the lower right, saw-tooth tufts where the tones meet, sparse 3 px fur ticks,
  tufts breaking the haunch outline, and a solid 2 px M6 rim on every up-facing edge of the crown and both ears.
  First try shaded along the diagonal and turned the arm into one dark tube; the light now comes from above.
  The dismounted sheet (idle, move, windup, attack, hurt, death) is rebuilt through the same pass so the two
  phases stay the same drawing; without the pass the rebuild is pixel-identical to the staged sheet (checked).
- Look 3 (in game): the armrest was a bright table across his lap: narrowed and dropped to W1 to W3; lashing
  knot simplified from a starburst to a block with two ends.
Lantern-Keeper
- Elbow: the sleeve ends in a rolled cuff at the elbow with a dark break under it; the forearm's underside is a
  3 px darker tone. Front leg one step lighter than the rear, with a T5 edge down thigh and shin.
- Phase strip is now 8 frames (same 1.3 s total): strain, a heave with the shoulders hunched round a bowed head,
  the head snapping back into the roar, the roar held on a raised chest, the breath out, recover.
Croupier
- Rear forearm, a gold band, the cuff and the glove are drawn over the coat's flare when the hand rests by the hip,
  so the glove is joined to a sleeve. Pleats are broken, slightly bowed creases that widen into a tapered V3 wedge
  with a lit ridge. 2 px V6 rim on the brim, the crown top and across the shoulders. Death frame 4 keeps the cracked
  mask on the collar; it is gone from frame 5.
Non-art findings
- Facing: not a bug. The stage puts the dummy on the Keeper's left and he faces it; the Hammer Fall and Chain Lash
  wind-ups carry the weapon behind him, which is what read as facing away. `keeper_facing_test.gd` pins it on the
  shipped data (faces the player from either side when the tell starts, and holds that facing through the tell).
- Banked Fire (and the Roulette Floor, same code path): the flat rectangles are replaced by a painted looping fire
  wall, `assets/art/vfx/hazard_flame-wall_strip06.png` (64 x 96 cells, tiles sideways, F3 to F6, no outline),
  built by `flame_wall.py`, drawn by `FlameWallFx`; evidence in `flame_wall/` and the banked_fire / roulette shots.
Remaining weaknesses (honest)
- Throne: most of the back is hidden by the king's cloak, so only the left planks and the candle show while he sits;
  the fur ticks are anchored to the cell, so they shift by a pixel against the body on big leans.
- Fire wall draws in front of the boss, as the rectangles did. HazardPatch fire (Cinder Guest, kegs) is still
  code-drawn triangles: another lane's file.
- Veteran forms still differ only by tint.

## Revision round 3 (after critic-r3; targeted fixes only, evidence rebuilt under the same names)
- Flame wall: the strip is redrawn (`flame_wall.py`). Six tongues of uneven height (38 to 84 px) that flicker on their
  own beats, inner tongues off centre and on a different beat so the bands do not echo the outline, an Ember F3 cool
  flank, three dark pockets low in the body. The pale-yellow slab is gone: the bottom 8 rows of the cell are an ember
  bed (F2 with F1 coals under an F3/F4 crust). `FlameWallFx` now lays the bed on the floor surface under the band
  (a terrain ray per 16 px, `FlameWallFx.floors`; the arena's bottom edge is two tiles under the walk line) and sinks
  the flames over the last 20 px at each end, so a wall tapers. Hit shapes and timings are unchanged.
  Weakness: while a wall rises or sinks only the tips show, so it is thin for those frames; two red Roulette segments
  side by side each taper, which leaves a notch between them.
- Rat King, phase 2: stands 7 px taller off his haunches (`rat_king.STAND`), with a thigh, knee and shin under the
  cloak; the seated frames and the first four phase-change frames keep the old crouch, the landing frames stand up.
  Feet are a pad with three splayed toes (two on the far foot), each its own part with a Bone claw. Same feet seated.
- Keeper, Croupier and Rat King stage shots (and both Veteran forms) recaptured on the new tiles.
