class_name ArenaProp
extends RoomHazard
## Base for boss arena props (design/gdd/boss-arenas.md): a sprite from
## assets/art/sprites/<id>/, a link to the arena (boss, player, rules) and the
## shared "a tool lands on the boss" rule R1. Player damage goes through
## [method RoomHazard.strike] so saves and roll i-frames match room hazards.

var arena: BossArena
var key: String = ""


## Wires the prop; [param p_key] is its block in balance.arenas.
func attach(p_arena: BossArena, p_key: String) -> void:
	arena = p_arena
	key = p_key
	setup(p_arena.rules.hazard(p_key), p_arena.ctx, [] as Array[Vector2i])


func _build() -> void:
	pass


## A number from this prop's block.
func n(field: String, fallback: float = 0.0) -> float:
	return arena.rules.num(key, field, fallback)


## An animated sprite for art id [param art_id], anchored at the node origin,
## or null when the art is missing.
func make_sprite(art_id: String, anim: StringName = &"idle") -> AnimatedSprite2D:
	var frames: SpriteFrames = SpriteLibrary.frames(art_id)
	if frames == null:
		return null
	var s := AnimatedSprite2D.new()
	s.sprite_frames = frames
	s.centered = true
	s.offset = SpriteLibrary.offset(art_id)
	if frames.has_animation(anim):
		s.play(anim)
	add_child(s)
	return s


## Plays [param anim] on [param s] when it exists.
static func play_on(s: AnimatedSprite2D, anim: StringName) -> void:
	if s != null and s.sprite_frames != null and s.sprite_frames.has_animation(anim):
		s.play(anim)


## A neutral hurtbox the player's attacks can hit (like the barrel rack);
## [param on_hit] receives the [HitInfo].
func make_target(rect: Rect2, on_hit: Callable) -> Hurtbox:
	var hb := Hurtbox.new()
	hb.team = &"neutral"
	hb.collision_layer = PhysicsLayers.ENEMY_HURTBOX
	hb.collision_mask = 0
	var shape := CollisionShape2D.new()
	var box := RectangleShape2D.new()
	box.size = rect.size
	shape.shape = box
	shape.position = rect.get_center()
	hb.add_child(shape)
	add_child(hb)
	hb.hurt.connect(on_hit)
	return hb


## True when a hit came from the player (R1: tools are the player's).
static func from_player(info: HitInfo) -> bool:
	return info != null and info.team == &"player"


## The [EnemyBody] that owns [param hb], or null.
static func body_of(hb: Hurtbox) -> EnemyBody:
	var n: Node = hb
	while n != null:
		if n is EnemyBody:
			return n as EnemyBody
		n = n.get_parent()
	return null


## Lands this tool on whatever stands in [param area]: the boss takes
## [code]boss_damage[/code] and a Daze of [code]daze_s[/code] (R1), the
## player rolls a save, other enemies take [code]enemy_damage[/code].
## Returns true when the boss was struck.
func land(area: Area2D, boss_damage: int, daze_s: float, knock: Vector2 = Vector2(0, -200)) -> bool:
	var hit_boss: bool = false
	for hb: Hurtbox in hurtboxes_in(area):
		var b: EnemyBody = body_of(hb)
		if b != null and b.is_boss:
			hit_boss = arena.strike_boss(b, boss_damage, daze_s) or hit_boss
		else:
			strike(hb, "damage", knock)
	return hit_boss
