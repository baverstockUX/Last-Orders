class_name ArenaPulpit
extends ArenaProp
## The Choirmaster's pulpit (boss-arenas.md, Choir Basin, cosmetic): he
## conducts from behind it in phase 1; when phase 1 ends it topples into the
## water with a splash and a shake, which sells his descent. Blocks nothing.

var toppled: bool = false
var _sprite: AnimatedSprite2D


func attach(p_arena: BossArena, p_key: String) -> void:
	super.attach(p_arena, p_key)
	z_index = 4
	_sprite = make_sprite("arena_pulpit")


func on_phase(p: int) -> void:
	if p >= 2 and not toppled:
		toppled = true
		play_on(_sprite, &"topple")
		if ctx.on_shake.is_valid():
			ctx.on_shake.call(4.0, 0.4)
		if ctx.on_sfx.is_valid():
			ctx.on_sfx.call(&"hazard_barrel_burst")
		arena.event.emit(&"pulpit_topple")
