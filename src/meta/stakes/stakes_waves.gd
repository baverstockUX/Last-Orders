class_name StakesWaves
extends RefCounted
## House Stakes rules on a room's wave plan (design/gdd/scorecard/house-stakes.md),
## called once from [method WavePlanner.plan] after its own champion rolls.
## Every draw is on the planner's [code]rooms[/code] stream, so a resumed
## room replays the same waves. Champions keep every rule of
## veterans-and-classes.md rule 3 (never in the first room, never a boss).
##
## ctx key read: [code]stakes[/code] (the night's wagers, {id: rank}).
## [br]Champions rank 2: a second pass rolls each normal that is not yet a
## champion at [code]champion_chance[act] x extra_chance_mult[/code], at most
## [code]extra_cap[/code] more a wave.
## [br]Champion Escort: an elite room's first wave gains one normal from the
## act's pool, always a champion.

const STREAM: StringName = &"rooms"


## Applies the night's wagers to [param waves] of a [param kind] room in [param act].
static func apply(planner: WavePlanner, db: GameDb, streams: RngStreams, waves: Array[Dictionary], ctx: Dictionary, kind: String, act: int) -> void:
	var sel: Variant = ctx.get("stakes", {})
	if not (sel is Dictionary) or (sel as Dictionary).is_empty() or kind == "boss" or waves.is_empty():
		return
	var first_room: bool = bool(ctx.get("first_room", false)) or (act == 1 and int(ctx.get("row", 1)) <= 1)
	if first_room:
		return
	var run := RunData.new()
	run.run_flags[Stakes.RUN_KEY] = sel
	if Stakes.rank(run, Stakes.CHAMPIONS) >= 2:
		extra_champions(db, streams, waves, act, Stakes.value(run, db, Stakes.CHAMPIONS, "extra_chance_mult", 0.0),
			int(Stakes.value(run, db, Stakes.CHAMPIONS, "extra_cap", 0.0)), int(ctx.get("budget", 0)) > 0)
	if kind == "elite" and Stakes.has(run, Stakes.ELITE_ESCORT):
		escort(planner, db, streams, waves, act, str(ctx.get("tale_id", "")))


## Champions rank 2: rolls the normals of each wave that are not champions
## yet. [param skip_first_wave] spares a scripted fight's first wave.
static func extra_champions(db: GameDb, streams: RngStreams, waves: Array[Dictionary], act: int, chance_mult: float, cap: int, skip_first_wave: bool) -> int:
	var p: float = VeteranMods.champion_chance(db, act) * chance_mult
	var made_total: int = 0
	if p <= 0.0 or cap <= 0:
		return 0
	for wi: int in waves.size():
		if wi == 0 and skip_first_wave:
			continue
		var made: int = 0
		for s: Variant in waves[wi]["spawns"]:
			if made >= cap:
				break
			var spawn: Dictionary = s
			if str(spawn.get("champion", "")) != "":
				continue
			var id: String = str(spawn.get("enemy_id", ""))
			if not db.has_entry(&"enemies", id) or str(db.enemy(id).get("tier", "")) != "normal":
				continue
			if streams.range_float(STREAM, 0.0, 1.0) >= p:
				continue
			var affix: String = VeteranMods.roll_affix(db, streams, STREAM)
			if affix != "":
				spawn["champion"] = affix
				made += 1
				made_total += 1
	return made_total


## Champion Escort: one normal from the act's pool joins the first wave as a
## champion. Returns the escort's enemy id ("" when the pool is empty).
static func escort(planner: WavePlanner, db: GameDb, streams: RngStreams, waves: Array[Dictionary], act: int, tale_id: String) -> String:
	var pool: Array[Dictionary] = planner.pool_for(act, [], tale_id)
	var ids: Array[String] = []
	var bodies: Array[int] = []
	var weights: Array = []
	for e: Dictionary in pool:
		var id: String = str(e.get("id", ""))
		if id != "" and db.has_entry(&"enemies", id) and str(db.enemy(id).get("tier", "")) == "normal":
			ids.append(id)
			bodies.append(maxi(1, int(e.get("bodies", 1))))
			weights.append(maxf(float(e.get("weight", 1.0)), 0.0))
	if ids.is_empty():
		return ""
	var i: int = streams.pick_weighted(STREAM, weights)
	var pick: String = ids[maxi(i, 0)]
	var count: int = bodies[maxi(i, 0)]
	var affix: String = VeteranMods.roll_affix(db, streams, STREAM)
	var spawn: Dictionary = {"enemy_id": pick, "spawn_point": "", "bodies": count}
	if affix != "":
		spawn["champion"] = affix
	(waves[0]["spawns"] as Array).append(spawn)
	return pick
