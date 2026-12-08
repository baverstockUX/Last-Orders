class_name EnemyAnimVariants
extends RefCounted
## State-named sprite animations (art manifest, "Notes for code"): a few
## enemies show live state that a plain idle / windup / attack set would
## hide. Their sheets carry extra strips named [code]<anim>_<variant>[/code]
## and [EnemyVisual] plays one when the sheet has it, else the plain
## animation. Variants:
## [br]- Card Knight: [code]up[/code] while its card guards overhead,
## [code]broken[/code] while its guard is broken (stagger).
## [br]- Dice Imp: [code]blink[/code] for the blink's tell and release,
## [code]f1[/code] to [code]f6[/code] for the rolled face during the throw's tell.
## [br]Visual only: nothing here feeds back into a brain or a hitbox.

const UP: StringName = &"up"
const BROKEN: StringName = &"broken"
const BLINK: StringName = &"blink"
const BLINK_ATTACK_ID: String = "blink"
const FACES: Array[StringName] = [&"f1", &"f2", &"f3", &"f4", &"f5", &"f6"]


## The variant [param brain] asks for right now, or an empty name.
static func for_brain(brain: EnemyBrain) -> StringName:
	if brain is CardKnightBrain:
		return card_knight(brain.state == EnemyBrain.State.STAGGER, (brain as CardKnightBrain).guard_up)
	if brain is DiceImpBrain:
		var attack_id: String = brain.current.id if brain.current != null else ""
		return dice_imp(attack_id, brain.state == EnemyBrain.State.WINDUP, (brain as DiceImpBrain).die_face)
	return &""


## Card Knight: a broken guard wins over a raised one.
static func card_knight(guard_broken: bool, guard_up: bool) -> StringName:
	if guard_broken:
		return BROKEN
	return UP if guard_up else &""


## Dice Imp: the blink, else the rolled [param die_face] (1 to 6) while
## [param winding_up] the throw.
static func dice_imp(attack_id: String, winding_up: bool, die_face: int) -> StringName:
	if attack_id == BLINK_ATTACK_ID:
		return BLINK
	if winding_up and die_face >= 1 and die_face <= FACES.size():
		return FACES[die_face - 1]
	return &""


## The animation to play for [param anim] with [param variant] on
## [param frames]: [code]<anim>_<variant>[/code] when the sheet has it, else
## [param anim] when the sheet has that, else idle.
static func resolve(anim: StringName, variant: StringName, frames: SpriteFrames) -> StringName:
	if frames == null:
		return anim
	if variant != &"":
		var named := StringName("%s_%s" % [anim, variant])
		if frames.has_animation(named):
			return named
	return anim if frames.has_animation(anim) else &"idle"
