class_name BossArena
extends Node2D
## A boss room's arena mechanics (design/gdd/boss-arenas.md): places the
## room's tools (casks, bells, dice), runs its phase changes (the shelf, the
## rising tide, chip rain) when the boss changes phase, and applies rule R1
## when a tool lands on the boss. Built by [CombatRoom] for rooms with an
## [code]arena[/code] field; numbers from balance.arenas via [ArenaRules].

## A tool or phase change bit; for tests and captures.
signal event(name: StringName)

var rules: ArenaRules
var ctx: HazardContext
var layout: RoomLayout
var oneway: TileMapLayer
var boss: EnemyBody = null
var player: Node2D = null
var phase: int = 1
## The cellar shelf's cells, claimed from the layout before the room is built.
var shelf_run: Array[Vector2i] = []
## Every prop by key ("cask", "bell", "die", "shelf", "tide", "chips", "pulpit").
var props: Dictionary = {}
var _inner: Rect2


## Before the room is built: claims layout cells the arena's props replace
## (the cellar shelf). Returns the claimed shelf run, or empty.
static func prepare_layout(p_rules: ArenaRules, p_layout: RoomLayout) -> Array[Vector2i]:
	for p: int in [2, 3]:
		if p_rules.phase_change(p) == "shelf":
			return ArenaShelf.claim_run(p_layout)
	return [] as Array[Vector2i]


## Builds the arena's props. [param p_oneway] is the room's one-way layer
## (the cellar shelf replaces its tiles).
func setup(p_rules: ArenaRules, p_ctx: HazardContext, p_layout: RoomLayout, p_oneway: TileMapLayer) -> void:
	rules = p_rules
	ctx = p_ctx
	layout = p_layout
	oneway = p_oneway
	var b: Rect2 = layout.bounds_px()
	_inner = Rect2(b.position + Vector2(RoomLayout.TILE_PX, RoomLayout.TILE_PX), b.size - Vector2(RoomLayout.TILE_PX * 2, RoomLayout.TILE_PX * 2))
	for t: String in rules.tools():
		match t:
			"cask":
				props["cask"] = _place_all(ArenaCask, "cask")
			"bell":
				props["bell"] = _place_all(ArenaBell, "bell")
			"die":
				props["die"] = _place_all(ArenaDie, "die")
	for p: int in [2, 3]:
		match rules.phase_change(p):
			"shelf":
				if not props.has("shelf"):
					var shelf := ArenaShelf.new()
					add_child(shelf)
					shelf.attach(self, "shelf")
					props["shelf"] = [shelf]
			"tide":
				if not props.has("tide"):
					var tide := ArenaTide.new()
					add_child(tide)
					tide.attach(self, "tide")
					props["tide"] = [tide]
			"chip_rain":
				var rain := ArenaChipRain.new()
				add_child(rain)
				rain.attach(self, "chip_rain")
				props["chips"] = [rain]


## The boss has entered: phase changes follow it from now on.
func set_boss(body: EnemyBody) -> void:
	boss = body
	if boss == null:
		return
	boss.phase_changed.connect(on_phase)
	if rules.pulpit_boss() != "" and boss.enemy_id == rules.pulpit_boss():
		var pulpit := ArenaPulpit.new()
		add_child(pulpit)
		pulpit.attach(self, "pulpit")
		# He stands just behind its far side, so the pulpit sits towards the
		# room's middle (or the hero) and never hides his torso.
		var bx: float = boss.global_position.x
		var toward: float = player.global_position.x if player != null else inner().get_center().x
		var px: float = bx + signf(toward - bx) * rules.num("pulpit", "offset_px", 0.0)
		pulpit.position = Vector2(px, floor_y_at(px))
		props["pulpit"] = [pulpit]


func set_player(p: Node2D) -> void:
	player = p


## The boss entered [param p] (from its 1.5 s PHASE_SHIFT): tools re-arm
## (R2) and the arena's phase change for [param p] starts (R3).
func on_phase(p: int) -> void:
	phase = p
	for list: Variant in props.values():
		for prop: Variant in list:
			if prop is Node and (prop as Node).has_method(&"on_phase"):
				prop.call(&"on_phase", p)
	event.emit(StringName("phase_%d" % p))


## True while a boss is alive in the room.
func has_boss() -> bool:
	return boss != null and is_instance_valid(boss) and not boss.is_dead()


## Applies R1 to [param b]: [param dmg] and a Daze of [param daze_s], both
## skipped while the boss cannot be hurt. Returns true when it landed.
func strike_boss(b: EnemyBody, dmg: int, daze_s: float) -> bool:
	if b == null or not is_instance_valid(b) or b.brain == null or not ArenaRules.can_hurt(b.brain.state):
		return false
	if b.hurtbox != null and dmg > 0:
		var info := HitInfo.new()
		info.damage = dmg
		info.source = self
		info.team = &"hazard"
		info.element = &"arena"
		info.tags = [&"hazard", &"arena"] as Array[StringName]
		b.hurtbox.receive(info)
	if daze_s > 0.0 and is_instance_valid(b) and not b.is_dead() and ArenaRules.can_daze(b.brain.state):
		b.brain.daze(daze_s)
	if ctx != null and ctx.on_shake.is_valid():
		ctx.on_shake.call(5.0, 0.25)
	event.emit(&"boss_struck")
	return true


## Floor surface y (px) below [param x], scanning down from the top of the arena.
func floor_y_at(x: float, from_y: float = -1.0) -> float:
	var col: int = clampi(int(x / RoomLayout.TILE_PX), 0, layout.width - 1)
	var start: int = 1 if from_y < 0.0 else int(from_y / RoomLayout.TILE_PX)
	for y: int in range(start, layout.height):
		if layout.tile_at(Vector2i(col, y)) == RoomLayout.TILE_SOLID:
			return float(y * RoomLayout.TILE_PX)
	return float((layout.height - 2) * RoomLayout.TILE_PX)


## The ground floor y (the lowest walkable surface) at [param x].
func ground_y_at(x: float) -> float:
	return floor_y_at(x)


## Arena x for a fraction of the inner width.
func x_at(frac: float) -> float:
	return _inner.position.x + _inner.size.x * frac


## The arena's inner rectangle (inside the walls).
func inner() -> Rect2:
	return _inner


## Every live enemy body in the room with id [param id].
func enemies_with_id(id: String) -> Array[EnemyBody]:
	var out: Array[EnemyBody] = []
	var root: Node = get_parent()
	if root == null:
		return out
	for n: Node in root.find_children("*", "EnemyBody", true, false):
		var e := n as EnemyBody
		if e != null and e.enemy_id == id and not e.is_dead():
			out.append(e)
	return out


func _place_all(script: GDScript, key: String) -> Array:
	var out: Array = []
	for f: float in rules.positions(key):
		var prop: ArenaProp = script.new()
		add_child(prop)
		prop.attach(self, key)
		prop.call(&"place", x_at(f))
		out.append(prop)
	return out
