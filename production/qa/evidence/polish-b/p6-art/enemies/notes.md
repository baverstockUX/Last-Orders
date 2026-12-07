# Lane 6B: Cinder Guest, Card Knight, Dice Imp sprite sheets

How they were drawn before: Cinder Guest borrowed the Cellar Grunt sheet under a 55 % Hearth tint
(`params.tint: ember`); Card Knight and Dice Imp were code-drawn by `ProceduralEnemyArt` (kept as the
fallback) because a plain sheet would have hidden their live state (card overhead, broken guard, rolled face).

Rigs: `assets/art/_wip/polish_b/enemies/<id>.py`, build `python3 assets/art/_wip/polish_b/enemies/build.py <id>`.
Per enemy here: `contact_1x.png`, `contact_4x.png` (on the act's room backdrop and floor lip), a 4x GIF per strip,
`check.md` (height, bottom row, off-palette, semi-alpha, 1 px clusters). In game: `ingame/`.

State strips (picked by `EnemyAnimVariants`, plain strip when a sheet lacks one):
Card Knight `idle_up`, `move_up`, `windup_up`, `attack_up`, `hurt_broken`; Dice Imp `windup_f1` to `windup_f6`,
`windup_blink`, `attack_blink`.

## Self-review rounds

### Dice Imp (64 x 48, anchor 32, 47; Velvet)
- Round 1: cube with lit top, front and shadowed side face, carved face, horns, wings, tail. Faults: wings and
  limbs were V2 on a V1 room and vanished; side-face pip was noise; the tell die floated off the hands and was flat.
- Round 2: hide ramp lifted one step (V3 to V5, V6 hands); wing rebuilt as a membrane with a lit arm bone and a
  scallop; side pip removed; tell die given a top and side face and seated on the hands; tail thickened to 2 px.
- Round 3: death redrawn (the first halves read as two small robots): tumble on a corner, land cracked, part as
  two upright halves, fall open as two bowls with the horns beside them, pips roll out.
- Still weak: limbs are 2 px sticks; the two pip-only frames of `attack_blink` are sparse; 1 to 4 lone pixels a frame.

### Card Knight (128 x 80, anchor 64, 79; Velvet). Cell is the Chip Stack's, not the table's 96 x 80: the lance reaches +60 px.
- Round 1: thin knight, card tabard, card shield, spade lance. Faults: too spindly for a 132 HP guard, shaft
  V2 on V1 unreadable, helm tiny, idle lance head hidden behind the helm and plume.
- Round 2: helm 12 px, thicker limbs and sabatons, tabard to the knee with a pale card border, tower card 16 x 28,
  Pewter shaft, lance one fixed length in every pose, smear starts past the card.
- Round 3: idle lance leans forward over the card so the spade clears the plume and the drop to level is the tell;
  overhead card raised clear of the helm and its arm passed behind the helm; whole rig dropped 1 px onto the anchor row.
- Still weak: rear leg is a soft tube; the tabard lattice makes several lone pixels a frame; the final death
  frame is a thin scatter; one suit only (the brain never sets a suit).

### Cinder Guest (96 x 80, anchor 48, 79; Hearthlight, the ramp allowed in Ember Wedding rooms)
- Round 1: charred pear in a Wine tailcoat, top hat, burning table leg. Faults: head a dark blot, hat a Bone
  wireframe, the brand hidden behind the body in idle, the glint sat on the wood instead of the coal.
- Round 2: head a step lighter and larger with a socket and jaw, hat larger with no rim on the brim, brand carried
  across the chest, windup re-posed so the coal sits on `params.glint`.
- Round 3: coat lifted a step (F1, F2 with an H3 light) after the in-room capture read too dark; larger cravat.
- Still weak: the cravat is nearly hidden by the front arm; legs are dark stumps; the face is small.
  The 55 % ember tint is removed from data: the sheet is authored in its own colours.

## Revision round (after critic-r1.md)

Calibrated on the Cellar Grunt and Debt Collector strips at 4x: large flat clusters, one bright edge, a crescent smear.

### Dice Imp
- Round 1: attack smear redrawn as a V5 crescent with a V6 edge (the grey slab is gone). Wing rebuilt; the first try was three thin spikes.
- Round 2: wing is two filled wedge membranes (V4 upper, V3 lower) with a V6 top edge and a 1 px notch between them; the tail is lower and kept 1 px clear of the wing. Idle: the cube sinks 1 px on frame 0 and rises 1 px on frames 2 and 3.
- Round 3: the wing-down pose read as speed lines, so it was raised. Eye sparks are 2 px rows.

### Cinder Guest
- Round 1: face lifted to N3 and N4 with an H5 rim on the brow and cheek, a smaller socket and an N2 shadow line under the brim. Hat: crown 1 px narrower a side and 2 px taller, band at the foot of the crown. Cracks: three 2 px clusters on one diagonal. Idle: body sinks 1 px, shoulders and head rise 1 px.
- Round 2: the hat was still dark on the dark wall, so it went to Pewter N4 with an N6 top edge and N5 key side; tilt cut from 12 to 7 degrees so the band stays a clean bar.
- Round 3: checked in the cask hall at 2x; no further change.

### Card Knight
- Round 1: tabard V4 with two V2 lozenges (7 x 9 px), V6 rim on the shoulder and back edge, lattice and border removed. Greaves N3 to N5 and 5 px wide. Lance shaft 2 px (N5 with a V6 top line), 2 px Candle point on the two thrust frames, smear in V6.
- Round 2: the lower lozenge was hidden by the thighs, so the tabard now hangs over both legs to the knee.
- Round 3: checked in the card room at 2x; no further change.

### Lone pixels
`fix.py` merges every lone pixel into its neighbours as the last step of each rig. check.md now shows 0 on every frame except the glint frames, where the 1 is the Candle hot pixel at the centre of the tell glint (art bible 4.3).

Still weak: Imp limbs are 2 px sticks; the Knight's death and the Guest's cravat are unchanged; the Knight's lower shaft row is dim on Velvet.

## Revision round 2 (after critic-r2.md)

Calibrated on the Drowned Thrall and Loan Shark strips at 4x: in their attacks the whole body travels and leans
(the Shark steps into a wide stance, the Thrall folds over its arm), limbs are 4 to 6 px thick, and one accent rim
runs along every top edge.

### Card Knight
- Round 1: attack rebuilt as a lunge. The body is thrown 8 then 11 px forward (the helm travels about 19 px with
  the lean) over a deep front knee, the rear leg trails; the card is lifted so the whole lance shows under it.
  Windup rocks back 5 px first; recovery steps back through two poses. Shaft is a true 2 px (Pewter N6, V6 top
  row). Plume redrawn as a crest with three ragged tails. Front arm: Velvet sleeve, steel vambrace and elbow cop,
  with a bent elbow instead of a straight bar. Legs: V6 rim on the outer edges, Velvet knee cop.
- Round 2: the thrust smear read as a laser; cut to a short wedge behind the spade head, which stays visible.
- Round 3: the plume now streams back in the lunge and flops forward in the windup; the rear knee cop was removed
  (two pink cops read as noise).
- Anchor: checked in the card room beside the Chip Stack and Loan Shark (`--poses`): the feet sit on the same
  floor row. The frame the critic saw was the knight in mid hop (`params.hop`); the new fight captures are grounded.

### Cinder Guest
- Round 1: Bone N7 rim on the hat's top, back edge and brim. The coat is now a tailcoat cut away at the front:
  char belly showing, a dark lapel line, two swallowtails behind. Three branching cracks of different lengths.
  Flame about 10 px with an H3 skirt and a 2 x 3 H6 core; the brand's head is slimmer so it reads as a torch.
- Round 2: the brand across the chest cluttered the body, so idle and move carry it upright in front. Cracks thinned.
  Attack leans further (body 7 px forward), windup rocks back 3 px.
- Round 3: the coat's light tone went from H3 to Ember F3 so only the cracks and fire are orange; buttons removed.

### Dice Imp
- Round 1: eyes are Ember F3 with no amber. Limbs 3 px with 3 x 3 fists.
- Round 2: wing redrawn as one scalloped bat wing with a finger bone and a V6 rim on its whole top edge. The die
  rests on the palm in idle and move. Attack: the smear ends at the hand, the die sits on the fist on frame 0 and
  has left it on frame 1, with a short streak between.
- Round 3: tail crumbs under the larger wing removed; the die no longer lifts off the palm on idle frame 2.

Still weak: the Knight's last death frame is a thin scatter; the Guest's face is small and dark under the brim
and the back of its skull is hidden by the collar, so the rim there sits on the shoulder line instead;
the Imp's wing-down pose reads a little like a leaf.

## Revision round 4 (after critic-r3; targeted fixes only)
- Card Knight: tabard V2/V3 (mid V3) with its V6 rim on the top and light side; plume V5/V6 with an Ink quill line;
  forearms and lower legs 1 px thicker; a lit top edge on both boots.
- Cinder Guest: the eye is a full 2 x 2 Ember F3 block; the H5 brow rim runs the whole width of the face. Hurt is
  thrown 3 px further back (lean -18), the hat lifts 6 px and tips, the rear arm flings out.
- Dice Imp: V6 on the wing's leading (outer) edge as well as its top; the idle and move die is 7 x 7 with one pip.
- Contact sheets, GIFs, check.md, the three `*_poses.png` and the Act 3 and Cinder fight captures rebuilt
  (`fight_imp_c.png` and the two ledger shots are from the round before).
