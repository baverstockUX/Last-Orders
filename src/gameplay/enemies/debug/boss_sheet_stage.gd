extends "res://src/gameplay/enemies/debug/enemy_arena.gd"
## QA stage for the boss sprite sheets (debug builds): spawns one boss in the
## enemy arena, drives it through every state the sheet draws and saves a
## screenshot of each. User args (after --), on top of the arena's own:
##   --boss=<id>            rat_king, lantern_keeper or croupier (default rat_king)
##   --boss-form=<form id>  wear a Veteran boss form
##   --room=<room id>       fight in that boss room (the arena's own arg)
##   --out=<res path>       screenshot folder
##   --stage-only=<a,b>     only these steps: idle, attacks, phases, dazed, hurt, death
##   --boss-x=<0..1>        where the boss is stood before each step, as a fraction of the arena width
##                          (default 0.62; pick flat floor, e.g. 0.8 in the basin room)
##   --reach=<px>           how far in front of him the dummy stands (default 150)
## Run:
## godot --path . res://src/gameplay/enemies/debug/boss_sheet_stage.tscn -- --boss=croupier --room=a3_boss_champion_ring --out=res://production/qa/evidence/polish-b/p6-art/bosses/croupier/ingame

var _boss: EnemyBody
var _tag: String = ""
var _only: PackedStringArray = PackedStringArray()
var _home_x: float = 0.0
var _reach: float = 150.0


func _interactive() -> void:
	var id: String = String(args.get("boss", "rat_king"))
	var form: String = String(args.get("boss-form", ""))
	_only = String(args.get("stage-only", "")).split(",", false)
	_tag = id if form == "" else "%s_%s" % [id, form]
	var act: int = int(db.enemy(id).get("act", 1))
	await _reset(act, arena.position.x + arena.size.x * 0.3)
	var options: Dictionary = {} if form == "" else {"boss_form": form}
	_home_x = arena.position.x + arena.size.x * float(args.get("boss-x", "0.62"))
	_reach = float(args.get("reach", "150"))
	_boss = _spawn(id, _home_x, act, options)[0]
	await _wait(0.9)
	var brain: BossBrain = _boss.brain as BossBrain
	var phases: int = brain.phases.count()
	if _want("idle"):
		_boss.set_target(null)
		await _settle(brain)
		await _wait(0.6)
		await _shot("%s_p1_idle.png" % _tag, "%s: idle, phase 1" % _boss.def.display_name)
		_boss.set_target(dummy)
		if _boss.def.speed > 0.0:
			dummy.position.x = arena.position.x + 40.0
			await _wait(0.7)
			await _shot("%s_p1_move.png" % _tag, "%s: move, phase 1" % _boss.def.display_name)
			_go_home()
	for p: int in range(1, phases + 1):
		if _want("attacks"):
			for a: EnemyAttack in _boss.def.attacks:
				if a.in_phase(p) and (p == 1 or not a.in_phase(p - 1) or _tag.begins_with("rat_king")):
					await _attack_shots(brain, a, p)
		if p < phases and is_instance_valid(_boss):
			await _settle(brain)
			var need: int = _boss.health.hp - floori(float(_boss.health.max_hp) * brain.phases.thresholds[p - 1]) + 1
			# Strike from behind: the Croupier's phase 2 guard blocks the front.
			dummy.position.x = _boss.position.x - float(brain.facing) * 120.0
			_hit(_boss, need)
			await _wait(0.5)
			if _want("phases"):
				await _shot("%s_phase_%d_to_%d_a.png" % [_tag, p, p + 1], "%s: phase change %d to %d" % [_boss.def.display_name, p, p + 1])
			await _wait(0.55)
			if _want("phases"):
				await _shot("%s_phase_%d_to_%d_b.png" % [_tag, p, p + 1], "%s: phase change %d to %d (late)" % [_boss.def.display_name, p, p + 1])
			await _wait(0.9)
			if _want("idle"):
				_boss.set_target(null)
				await _settle(brain)
				await _wait(0.6)
				await _shot("%s_p%d_idle.png" % [_tag, p + 1], "%s: idle, phase %d" % [_boss.def.display_name, p + 1])
				_boss.set_target(dummy)
	await _settle(brain)
	_go_home()
	await _wait(0.3)
	if _want("hurt"):
		_hit(_boss, 1)
		await _wait(0.06)
		await _shot("%s_hurt.png" % _tag, "%s: hurt" % _boss.def.display_name)
		await _wait(0.5)
	if _want("dazed"):
		await _settle(brain)
		brain.daze(2.0)
		await _wait(0.7)
		await _shot("%s_dazed.png" % _tag, "%s: dazed" % _boss.def.display_name)
		await _wait(1.6)
	if _want("death"):
		await _settle(brain)
		_go_home()
		await _wait(0.2)
		_hit(_boss, 999999)
		for k: int in 6:
			_hit(_boss, 999999)
		await _wait(0.35)
		await _shot("%s_death_a.png" % _tag, "%s: death (early)" % _boss.def.display_name)
		var boss_name: String = _boss.def.display_name
		# Settled: after the body has dissolved (a never-killed boss stays), so the shot shows what is left in the room.
		var waited: float = 0.0
		while is_instance_valid(_boss) and waited < 5.0:
			await get_tree().physics_frame
			waited += 1.0 / 60.0
		await _wait(0.3)
		await _shot("%s_death_b.png" % _tag, "%s: after death (what stays in the room)" % boss_name)
	print("BOSS STAGE done: %d shots" % _shots)
	get_tree().quit()


func _want(step: String) -> bool:
	return _only.is_empty() or _only.has(step)


func _settle(brain: BossBrain) -> void:
	var waited: float = 0.0
	while is_instance_valid(_boss) and (brain.is_attacking() or brain.state == EnemyBrain.State.PHASE_SHIFT or brain.state == EnemyBrain.State.RECOVER) and waited < 6.0:
		await get_tree().physics_frame
		waited += 1.0 / 60.0


func _attack_shots(brain: BossBrain, a: EnemyAttack, p: int) -> void:
	await _settle(brain)
	_go_home()
	var seen: Array = [false]
	var cb := func(_body: EnemyBody, told: EnemyAttack, _tell: float) -> void:
		if told.id == a.id:
			seen[0] = true
	_boss.telegraphed.connect(cb)
	var waited: float = 0.0
	while not seen[0] and waited < 14.0 and is_instance_valid(_boss):
		# The boss's own special can take the forced slot: keep asking.
		if not brain.is_attacking():
			brain.forced = a
			if dummy.health.is_dead():
				dummy.health.hp = dummy.health.max_hp
			if not _boss.senses.engaged():
				_boss.set_target(dummy)
			if absf(dummy.position.x - _boss.position.x) > 220.0 or absf(dummy.position.y - _boss.position.y) > 40.0:
				_go_home()
		await get_tree().physics_frame
		waited += 1.0 / 60.0
	_boss.telegraphed.disconnect(cb)
	var ok: bool = seen[0]
	if ok:
		await _wait(brain.current_tell * 0.9)
	if not ok:
		print("BOSS STAGE: no tell for %s (phase %d, state %d, engaged %s, cd %s)" % [a.id, brain.phase, brain.state, _boss.senses.engaged(), brain.cooldown_left(a.id)])
		return
	await _shot("%s_p%d_%s_tell.png" % [_tag, p, a.id], "%s: %s tell (phase %d)" % [_boss.def.display_name, a.id, p])
	await _wait(brain.current_tell * 0.1 + 0.09)
	await _shot("%s_p%d_%s_strike.png" % [_tag, p, a.id], "%s: %s strike (phase %d)" % [_boss.def.display_name, a.id, p])
	await _wait(0.4)


## Stands the boss back on his mark (flat floor, in frame) with the dummy in
## front of him, so no shot is taken off-screen or with him in the basin.
func _go_home() -> void:
	if not is_instance_valid(_boss):
		return
	if absf(_boss.position.x - _home_x) > 12.0 or absf(_boss.position.y - floor_y) > 4.0:
		_boss.position = Vector2(_home_x, floor_y)
		_boss.velocity = Vector2.ZERO
	dummy.position = Vector2(_home_x - _reach, floor_y)
	dummy.velocity = Vector2.ZERO
