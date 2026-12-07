class_name ArenaRules
extends RefCounted
## Boss arena numbers and pure decisions (design/gdd/boss-arenas.md), built
## from the [code]balance.arenas[/code] section. Testable without a scene.
##
## [codeblock]
## var r := ArenaRules.new(db.balance("arenas"), "basin", 2)
## r.tools()                  # ["bell"]
## r.tide_level_px(3)         # 24.0
## [/codeblock]

var section: Dictionary
var arena_id: String
var act: int


func _init(p_section: Dictionary, p_arena_id: String, p_act: int) -> void:
	section = p_section
	arena_id = p_arena_id
	act = maxi(1, p_act)


## True when the section names [member arena_id].
func is_known() -> bool:
	return _arena().size() > 0


## The tool ids this arena places ("cask", "bell", "die").
func tools() -> Array[String]:
	var out: Array[String] = []
	for t: Variant in _arena().get("tools", []):
		out.append(str(t))
	return out


## The phase change that starts when the boss enters [param phase], or "".
func phase_change(phase: int) -> String:
	return str(_arena().get("phase_changes", {}).get(str(phase), ""))


## The boss id that conducts from the pulpit in this arena, or "".
func pulpit_boss() -> String:
	return str(_arena().get("pulpit_boss", ""))


## Hazard rules for [param key] (cask, shelf, chip_rain): player damage and
## saves follow rooms-and-floors.md F6 through [HazardRules].
func hazard(key: String) -> HazardRules:
	return HazardRules.new(section, key, act, false)


## A number from the [param key] block.
func num(key: String, field: String, fallback: float = 0.0) -> float:
	return float(section.get(key, {}).get(field, fallback))


## The positions of a tool as fractions of the inner arena width.
func positions(key: String) -> Array[float]:
	var out: Array[float] = []
	for v: Variant in section.get(key, {}).get("at", []):
		out.append(float(v))
	return out


## R1: a tool Dazes the boss only outside PHASE_SHIFT, INTRO, SPAWNING,
## DOWNED and DEAD.
static func can_daze(state: EnemyBrain.State) -> bool:
	return state != EnemyBrain.State.PHASE_SHIFT and state != EnemyBrain.State.INTRO \
		and state != EnemyBrain.State.DEAD and state != EnemyBrain.State.SPAWNING \
		and state != EnemyBrain.State.DOWNED


## R1: tool damage is discarded while the boss cannot be hurt.
static func can_hurt(state: EnemyBrain.State) -> bool:
	return can_daze(state)


## Rising Tide: the water line above the floor (px) in [param phase].
func tide_level_px(phase: int) -> float:
	var levels: Array = section.get("tide", {}).get("levels_px", [0])
	return float(levels[clampi(phase - 1, 0, levels.size() - 1)]) if not levels.is_empty() else 0.0


## Rising Tide: wading speed multiplier in [param phase].
func tide_speed_mult(phase: int) -> float:
	var mults: Array = section.get("tide", {}).get("speed_mult", [1.0])
	return float(mults[clampi(phase - 1, 0, mults.size() - 1)]) if not mults.is_empty() else 1.0


## Chip Rain: drop [param index] (0 based) aims at the player on even drops
## and at the boss on odd ones; with no boss it always aims at the player.
static func chip_target_x(index: int, player_x: float, boss_x: float, has_boss: bool) -> float:
	return boss_x if has_boss and index % 2 == 1 else player_x


## True when [param point] is inside a bell toll of [param radius] at [param centre].
static func in_toll(point: Vector2, centre: Vector2, radius: float) -> bool:
	return point.distance_to(centre) <= radius


## Re-arm progress 0..1 for a tool spent [param elapsed] seconds ago.
static func rearm_progress(elapsed: float, rearm_s: float) -> float:
	return clampf(elapsed / maxf(0.01, rearm_s), 0.0, 1.0)


func _arena() -> Dictionary:
	var v: Variant = section.get("rooms", {}).get(arena_id, {})
	return v if v is Dictionary else {}
