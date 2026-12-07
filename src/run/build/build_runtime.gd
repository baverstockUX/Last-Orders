class_name BuildRuntime
extends RefCounted
## The live side of the build effects (design/gdd/scorecard/builds.md): what
## a hook result does to the player's swing and the room. The player calls
## it from marked lines (attack roll, damage taken, kill and cast), so new
## build actions live here, not in the player. Fumbles (the reroll, the
## on_fumble hooks and their bursts) stay with the dice tray's own code.
##
## Handled adjustment keys ([RelicHooks] results):
## [codeblock]
## fumble_max        widened fumble range (combat mods; Loaded Die, Light Feet, Loose Cobble)
## no_fumble         this attack cannot fumble (Bruiser 2 on heavies)
## force_crit        this attack is a crit (Gambler 2, Counting Board, Fumbler 3)
## burst_damage/_radius   damage every enemy near the player (shockwaves, retaliation, fumble bursts)
## hp_cost           the player pays HP, never the last point (Blood-Ink Quill)
## shrugged          a hit healed straight back (Iron Kettle Helm): a flash only
## [/codeblock]
## Pure helpers ([method shape_roll], [method in_burst], [method payable_hp])
## carry the rules and are unit tested; the rest is a thin view over them.

## Tag on burst hits (enemies and tests can tell them from swings).
const BURST_TAG: StringName = &"build_burst"
## How high above the feet a burst is centred, px.
const BURST_LIFT: float = 18.0


## Applies [param adj] (the on_attack_roll result) and the combat mods'
## fumble range to [param roll] in place, without rerolling: widened fumbles
## first, then no_fumble, then force_crit (a forced crit always wins).
static func shape_roll(roll: RollResult, adj: Dictionary, fumble_max: int) -> void:
	if roll == null:
		return
	if not roll.is_crit and roll.natural > 1 and roll.natural <= fumble_max:
		roll.is_fumble = true
		roll.success = false
	if bool(adj.get("no_fumble", false)) and roll.is_fumble:
		roll.is_fumble = false
		roll.success = true
	if bool(adj.get("force_crit", false)):
		roll.is_crit = true
		roll.is_fumble = false
		roll.success = true


## True when a point [param at] is inside a burst of [param radius] around [param centre].
static func in_burst(centre: Vector2, radius: float, at: Vector2) -> bool:
	return radius > 0.0 and centre.distance_to(at) <= radius


## HP actually paid for a cost of [param cost] with [param hp] left: never
## the last point.
static func payable_hp(hp: int, cost: int) -> int:
	return clampi(cost, 0, maxi(0, hp - 1))


## Called by the player right after [code]on_attack_roll[/code] (and the
## dice tray's Weighted Die reroll, before its fumble hooks): shapes the
## roll and applies the hook adjustments (per-swing bursts, HP costs, mana).
## Returns the roll the swing uses (the same object, changed in place).
static func resolve_swing(player: Node2D, roll: RollResult, adj: Dictionary) -> RollResult:
	var mods: Variant = player.get(&"mods")
	var fumble_max: int = int((mods as Dictionary).get("fumble_max", 1)) if mods is Dictionary else 1
	shape_roll(roll, adj, fumble_max)
	apply(player, adj)
	return roll


## Applies every adjustment of [param adj] for [param player]: the player's
## own heal and mana, then the build-only keys ([method apply_extras]).
static func apply(player: Node2D, adj: Dictionary) -> void:
	if adj.is_empty() or player == null:
		return
	if player.has_method(&"_apply_adjustments"):
		player.call(&"_apply_adjustments", adj)
	apply_extras(player, adj)


## Applies the build-only adjustment keys of [param adj] (bursts, HP costs,
## shrugs) for [param player]. Heal and mana stay with the player.
static func apply_extras(player: Node2D, adj: Dictionary) -> void:
	if adj.is_empty() or player == null or not player.is_inside_tree():
		return
	var fx: Variant = player.get(&"fx")
	var centre: Vector2 = player.global_position + Vector2(0, -BURST_LIFT)
	var cost: int = int(adj.get("hp_cost", 0))
	var health: Variant = player.get(&"health")
	if cost > 0 and health is Health:
		var paid: int = payable_hp((health as Health).hp, cost)
		if paid > 0:
			(health as Health).apply(paid)
			if fx != null:
				fx.call(&"word", centre + Vector2(0, -20), "-%d" % paid, CombatPalette.BLOOD, 1, 8.0, 0.6)
	var dmg: int = int(adj.get("burst_damage", 0))
	var radius: float = float(adj.get("burst_radius", 0.0))
	if dmg > 0 and radius > 0.0:
		_burst(player, centre, radius, dmg)
		if fx != null:
			fx.call(&"ring", centre, radius, CombatPalette.GOLD, 0.35, CombatPalette.SPARK)
	if bool(adj.get("shrugged", false)) and fx != null:
		fx.call(&"ring", centre, 22.0, CombatPalette.FROST, 0.3, CombatPalette.ICE)
		fx.call(&"word", centre + Vector2(0, -24), "SHRUG", CombatPalette.ICE, 1, 8.0, 0.6)


static func _burst(player: Node2D, centre: Vector2, radius: float, dmg: int) -> void:
	for n: Node in player.get_tree().get_nodes_in_group(&"enemies"):
		var e := n as Node2D
		if e == null or not is_instance_valid(e):
			continue
		if e.has_method(&"is_dead") and bool(e.call(&"is_dead")):
			continue
		if not in_burst(centre, radius, e.global_position + Vector2(0, -BURST_LIFT)):
			continue
		var box: Variant = e.get(&"hurtbox")
		if not (box is Hurtbox):
			continue
		var info := HitInfo.new()
		info.source = player
		info.team = &"player"
		info.damage = dmg
		info.raw_damage = float(dmg)
		info.knockback = Vector2(signf(e.global_position.x - centre.x) * 120.0, -60.0)
		info.tags = [BURST_TAG]
		(box as Hurtbox).receive(info)
