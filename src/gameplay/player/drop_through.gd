class_name DropThrough
extends RefCounted
## Drop-through rules (player-controller.md R6) as pure functions, shared by
## [PlayerMotor] (when to drop), [PlayerBody] (what is under the feet) and the
## tests. Pressing down while standing on a one-way platform drops through it;
## down plus jump does too. Solid floor never gives way.
##
## Usage:
## [codeblock]
## var down: bool = DropThrough.is_down(f.down, f.down_strength, f.move_x, params.drop_stick_ratio)
## latched = DropThrough.latch(latched, down, on_floor)
## if DropThrough.wants_drop(on_floor, on_one_way, free, down, latched, jump_buffer > 0.0, f.drop_pressed):
##     start_drop()
## [/codeblock]


## True when down counts for a drop: [code]move_down[/code] is held and points
## at least [param stick_ratio] times as much down as sideways. Keys, the
## d-pad and the touch arrow report full strength, so they always count; at
## ratio 1 a stick must point 45 degrees or more below level, so running with
## the stick a little low never drops. A held down with no strength reported
## (a scripted frame) counts as a full press.
static func is_down(down: bool, down_strength: float, move_x: float, stick_ratio: float) -> bool:
	if not down:
		return false
	var strength: float = down_strength if down_strength > 0.0 else 1.0
	return strength >= absf(move_x) * stick_ratio


## True when every floor contact of this tick is a one-way platform.
## [param floor_layers] holds the collision layer of each contact; any solid
## one (a plank meeting stone at the same height) blocks the drop, and so
## does no contact at all.
static func floor_is_one_way(floor_layers: PackedInt32Array) -> bool:
	if floor_layers.is_empty():
		return false
	for layer: int in floor_layers:
		if layer & PhysicsLayers.WORLD_SOLID or not (layer & PhysicsLayers.WORLD_ONEWAY):
			return false
	return true


## The down latch after this tick: true while a down that was already held in
## the air (or through a menu or a lock) is still held. A latched down does
## not drop on its own until it is let go and pressed again, so holding down
## to pogo, or through one drop, never carries through the next platform.
static func latch(latched: bool, down: bool, on_floor: bool) -> bool:
	if not down:
		return false
	return latched or not on_floor


## True when a drop starts this tick. [param free] is false during hurt stun,
## attack startup and active frames, and casting (the same lock as a jump).
## [param jump_buffered] is a buffered jump (down plus jump) and
## [param drop_pressed] the optional [code]drop[/code] action; both drop even
## when down is latched.
static func wants_drop(on_floor: bool, on_one_way: bool, free: bool, down: bool, latched: bool,
		jump_buffered: bool, drop_pressed: bool) -> bool:
	if not (on_floor and on_one_way and free):
		return false
	if drop_pressed:
		return true
	return down and (not latched or jump_buffered)


## True when a jump press is the second half of a down plus jump drop that
## already started on the down: the hero is falling through
## ([param drop_timer] above 0, not on a floor) with down still held. The
## press is dropped, so "down, then jump" never turns into a double jump.
static func swallows_jump(drop_timer: float, down: bool, on_floor: bool) -> bool:
	return drop_timer > 0.0 and down and not on_floor
