class_name ArenaCask
extends ArenaProp
## Hanging Cask (boss-arenas.md, the Warden's Cellar tool). A player hit on
## the cradle starts a creak of [code]warning_s[/code] (a growing floor
## shadow), then the cask drops and bursts: the boss takes boss_damage and a
## Daze (R1), the player rolls a Finesse save, other enemies take
## enemy_damage. It re-arms after [code]rearm_s[/code] or on a phase change.
##
## States: READY --hit--> CREAK --warning_s--> FALLING --floor--> SPENT --rearm--> READY

enum State { READY, CREAK, FALLING, SPENT, REARMING }

var state: State = State.READY
var hang: Vector2
var floor_y: float = 0.0
var _t: float = 0.0
var _sprite: AnimatedSprite2D
var _fall: AnimatedSprite2D
var _shadow: AnimatedSprite2D
var _impact: Area2D
var _rope: Line2D


## Hangs the cask over x on a rope from the vault.
func place(x: float) -> void:
	floor_y = arena.ground_y_at(x)
	hang = Vector2(x, floor_y - n("hang_px", 200.0))
	_rope = Line2D.new()
	_rope.width = 2.0
	_rope.default_color = RoomPalette.ASH
	_rope.points = PackedVector2Array([Vector2(x, arena.inner().position.y), hang])
	add_child(_rope)
	_sprite = make_sprite("arena_cask")
	if _sprite != null:
		_sprite.position = hang
	_fall = make_sprite("arena_cask_fall", &"fall")
	if _fall != null:
		_fall.visible = false
	_shadow = make_sprite("arena_cask_fall", &"shadow")
	if _shadow != null:
		_shadow.position = Vector2(x, floor_y)
		_shadow.visible = false
	make_target(Rect2(hang + Vector2(-14, 8), Vector2(28, 48)), _on_hit)
	var hw: float = n("impact_half_width", 32.0)
	_impact = make_area(Rect2(Vector2(x - hw, floor_y - 48.0), Vector2(hw * 2.0, 48.0)))


func _on_hit(info: HitInfo) -> void:
	if state == State.READY and from_player(info):
		trigger()


## Starts the creak (no effect unless READY).
func trigger() -> void:
	if state != State.READY:
		return
	state = State.CREAK
	_t = n("warning_s", 0.6)
	play_on(_sprite, &"creak")
	if _shadow != null:
		_shadow.visible = true
		_shadow.play(&"shadow")
	if ctx.on_sfx.is_valid():
		ctx.on_sfx.call(&"hazard_barrel_creak")
	arena.event.emit(&"cask_creak")


func _physics_process(delta: float) -> void:
	match state:
		State.CREAK:
			_t -= delta
			if _t <= 0.0:
				state = State.FALLING
				play_on(_sprite, &"spent")
				if _fall != null:
					_fall.visible = true
					_fall.position = Vector2(hang.x, hang.y + 48.0)
					_fall.play(&"fall")
		State.FALLING:
			if _fall == null:
				_burst()
				return
			_fall.position.y += n("fall_speed", 720.0) * delta
			if _fall.position.y >= floor_y:
				_fall.position.y = floor_y
				_burst()
		State.SPENT:
			_t += delta
			var wait: float = maxf(0.0, n("rearm_s", 18.0) - n("rearm_anim_s", 0.9))
			if _sprite != null and _sprite.animation == &"rearm_wait":
				_sprite.frame = clampi(int(4.0 * ArenaRules.rearm_progress(_t, wait)), 0, 3)
			if _t >= wait:
				rearm()
		State.REARMING:
			_t -= delta
			if _t <= 0.0:
				state = State.READY
				play_on(_sprite, &"idle")


func _burst() -> void:
	state = State.SPENT
	_t = 0.0
	if _shadow != null:
		_shadow.visible = false
	if _fall != null:
		_fall.play(&"burst")
	var struck: bool = land(_impact, int(n("boss_damage", 70)), n("daze_s", 2.0))
	if ctx.on_shake.is_valid():
		ctx.on_shake.call(4.0, 0.2)
	if ctx.on_sfx.is_valid():
		ctx.on_sfx.call(&"hazard_barrel_burst")
	arena.event.emit(&"cask_boss" if struck else &"cask_burst")
	if _sprite != null and _sprite.sprite_frames.has_animation(&"rearm_wait"):
		_sprite.play(&"rearm_wait")
		_sprite.pause()
		_sprite.frame = 0


## Lowers a fresh cask (R2).
func rearm() -> void:
	if state == State.READY or state == State.CREAK or state == State.FALLING:
		return
	state = State.REARMING
	_t = n("rearm_anim_s", 0.9)
	play_on(_sprite, &"rearm")
	if _fall != null:
		_fall.visible = false


func on_phase(_p: int) -> void:
	rearm()
