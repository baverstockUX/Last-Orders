class_name DamageProbe
extends RefCounted
## Reads one hit the player is about to take and writes it to the run's
## [DamageLog] (design/gdd/scorecard/recap-restart.md, "Damage log"). Called
## from the single place player damage is applied
## ([code]PlayerBody._apply_damage_to_hp[/code]) by one marked hook line:
## [codeblock]
## DamageProbe.record(self, info, dmg)  # [lane:recap-restart]
## [/codeblock]
## Cheap: a few property reads and one small dictionary per hit. Never
## changes the hit, never fails: with no run (the debug arena, the tavern) it
## does nothing.
##
## Everything is duck typed against the public contracts (EnemyBody
## [code]enemy_id[/code], projectiles' [code]owner_body[/code], hazards'
## [code]team[/code] and [code]element[/code]), so it survives the enemy
## module changing its internals: a missing property just leaves its field at
## the default.

## Player motor state names (PlayerMotor.state_name) to log states.
const MOTOR_STATES: Dictionary = {
	"attack": "swing", "cast": "cast", "roll": "roll", "air_dash": "roll",
	"rise": "air", "fall": "air", "hurt": "stagger",
}


## Logs the hit [param info] dealing [param dmg] to [param player] on the
## live run ([code]RunState.data[/code]).
static func record(player: Node2D, info: HitInfo, dmg: int) -> void:
	if dmg <= 0 or player == null:
		return
	var tree: SceneTree = Engine.get_main_loop() as SceneTree
	if tree == null:
		return
	var state: Node = tree.root.get_node_or_null(^"RunState")
	var data: Node = tree.root.get_node_or_null(^"GameData")
	var run: RunData = state.get(&"data") as RunData if state != null else null
	if run == null or not run.is_active():
		return
	var db: GameDb = data.get(&"db") as GameDb if data != null else null
	var margin: float = db.balance_float("recap", "log.off_screen_margin_px", 4.0) if db != null and db.balance_sections().has("recap") else 4.0
	DamageLog.push(run, read(player, info, dmg, run, Time.get_ticks_msec(), margin), DamageLog.max_hits(db))


## The [DamageLog] hit for [param info] dealing [param dmg] to
## [param player] (pure apart from reading the nodes).
static func read(player: Node2D, info: HitInfo, dmg: int, run: RunData, now_ms: int, margin: float) -> Dictionary:
	var fields: Dictionary = source_fields(info)
	var health: Variant = player.get(&"health")
	var hp: int = int((health as Health).hp) if health is Health else (run.hp if run != null else 0)
	var max_hp: int = int((health as Health).max_hp) if health is Health else (run.max_hp if run != null else 0)
	fields["dmg"] = dmg
	fields["hp"] = hp
	fields["hp_after"] = maxi(0, hp - dmg)
	fields["max_hp"] = max_hp
	fields["st"] = player_states(player)
	var seen_from: Node = fields.get("_body") as Node if is_instance_valid(fields.get("_body")) and fields.get("_body") is Node else (info.source if info != null and is_instance_valid(info.source) else null)
	fields["on"] = on_screen(seen_from, margin)
	fields.erase("_body")
	if run != null:
		fields["t"] = DamageLog.room_seconds(run, now_ms)
		fields["node"] = run.node_id
		fields["act"] = run.act
		fields["row"] = run.row
	return DamageLog.make(fields)


## Who dealt [param info] and with what: src, kind, tier, atk, akind, via,
## tell, and "_body" (the enemy node, for the on-screen test).
static func source_fields(info: HitInfo) -> Dictionary:
	var out: Dictionary = {"src": "", "kind": DamageLog.KIND_UNKNOWN, "via": ""}
	if info == null:
		return out
	var src: Object = info.source if is_instance_valid(info.source) else null
	var body: Object = null
	if src != null and _str(src, &"enemy_id") != "":
		body = src
		out["via"] = "body"
	elif src != null:
		var owner_body: Variant = src.get(&"owner_body")
		# is_instance_valid first: "is" on a freed instance is a script error.
		if is_instance_valid(owner_body) and owner_body is Object and _str(owner_body as Object, &"enemy_id") != "":
			body = owner_body as Object
			out["via"] = "patch" if src.get(&"half_width") != null else "projectile"
	if body != null:
		out["src"] = _str(body, &"enemy_id")
		out["kind"] = DamageLog.KIND_ENEMY
		out["tier"] = "boss" if body.get(&"is_boss") == true else ""
		out["_body"] = body
		var brain: Variant = body.get(&"brain")
		var attack: Variant = (brain as Object).get(&"current") if is_instance_valid(brain) and brain is Object else null
		if is_instance_valid(attack) and attack is Object:
			out["atk"] = _str(attack as Object, &"id")
			out["akind"] = _str(attack as Object, &"kind")
			var tell: Variant = (brain as Object).get(&"current_tell")
			out["tell"] = float(tell) if (tell is float or tell is int) else float((attack as Object).get(&"telegraph_s") if (attack as Object).get(&"telegraph_s") != null else 0.0)
		return out
	if info.team == &"hazard" or info.has_tag(&"hazard"):
		out["kind"] = DamageLog.KIND_HAZARD
		out["src"] = String(info.element)
		out["via"] = "hazard"
	elif info.element != &"" and info.element != &"physical":
		out["src"] = String(info.element)
		out["kind"] = DamageLog.KIND_HAZARD
	return out


## The log states of [param player] at the hit: its motor state, and "air"
## whenever it is off the floor.
static func player_states(player: Node2D) -> Array:
	var out: Array = []
	var motor: Variant = player.get(&"motor")
	if motor is Object and (motor as Object).get(&"state") != null:
		var name: String = PlayerMotor.state_name(int((motor as Object).get(&"state")) as PlayerMotor.State).to_lower()
		if MOTOR_STATES.has(name):
			out.append(MOTOR_STATES[name])
	if player is CharacterBody2D and player.is_inside_tree() and not (player as CharacterBody2D).is_on_floor() and not out.has("air") and not out.has("roll"):
		out.append("air")
	return out


## True when [param node] stands inside the visible screen, at least
## [param margin] px in from the edge (true when it cannot be told).
static func on_screen(node: Object, margin: float) -> bool:
	if not (node is CanvasItem) or not (node as CanvasItem).is_inside_tree():
		return true
	var item: CanvasItem = node as CanvasItem
	var at: Vector2 = item.get_global_transform_with_canvas().origin
	var rect: Rect2 = item.get_viewport_rect().grow(-margin)
	return rect.has_point(at)


static func _str(o: Object, prop: StringName) -> String:
	var v: Variant = o.get(prop)
	return str(v) if v != null else ""
