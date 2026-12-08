class_name FumbleBurst
extends RefCounted
## The on_fumble burst (Snake Eyes Charm, weapons-and-relics.md: "A fumble
## bursts for 20 + 2 per level damage to enemies within 96 px"). The relic
## hook ([RelicHooks]) decides the amount and radius; this deals it: one
## flat hit, no roll, no knockback, no stagger, to every enemy whose centre
## is within the radius.
## [codeblock]
## FumbleBurst.strike(player, centre, 96.0, 26, get_tree().get_nodes_in_group(&"enemies"))
## [/codeblock]

## Tag on the burst's [HitInfo], for relic hooks and the damage log.
const TAG: StringName = &"fumble_burst"


## The burst hit of [param damage] from [param source].
static func hit(source: Node2D, damage: int) -> HitInfo:
	var info := HitInfo.new()
	info.source = source
	info.team = &"player"
	info.damage = maxi(1, damage)
	info.can_stagger = false
	info.move_id = TAG
	info.tags = [TAG]
	return info


## True when [param target_centre] lies within [param radius] of [param centre].
static func in_reach(centre: Vector2, target_centre: Vector2, radius: float) -> bool:
	return centre.distance_to(target_centre) <= radius


## Deals the burst to each live enemy of [param enemies] in reach (its
## [code]hurtbox[/code] receives the hit). Returns how many were struck.
static func strike(source: Node2D, centre: Vector2, radius: float, damage: int, enemies: Array) -> int:
	var struck: int = 0
	for e: Variant in enemies:
		if not (e is Node2D) or not is_instance_valid(e):
			continue
		var body: Node2D = e
		var box: Variant = body.get(&"hurtbox")
		if not (box is Hurtbox):
			continue
		var hurt: Hurtbox = box
		var at: Vector2 = hurt.global_position
		if not in_reach(centre, at, radius):
			continue
		if hurt.receive(hit(source, damage)):
			struck += 1
	return struck
