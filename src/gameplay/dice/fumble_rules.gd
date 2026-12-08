class_name FumbleRules
extends RefCounted
## What a natural 1 on an attack does (d20-resolution.md R4, combat.md R5;
## design/gdd/scorecard/dice-tray.md). Pure static helpers so the player,
## spells, [DamageCalc] and [HitFeedback] agree on one rule set.
## [param cfg] is the [code]balance.d20[/code] section.
##
## Two modes, [code]balance.d20.fumble_mode[/code]:
## [code]stagger[/code] (the old fumble: half damage, no knockback, no poise,
## no hit-stop or shake, so the foe never flinches and keeps swinging) and
## [code]glance[/code] (the shipped default: a glancing blow with the
## [code]balance.d20.glance[/code] numbers; the foe still flinches by its
## poise rules). In both modes the [RollResult] stays a fumble
## ([member RollResult.is_fumble]), so the HUD, the Ledger and every
## [code]on_fumble[/code] relic and perk hook see it. Only the hit changes:
## a glance is built with [member HitInfo.is_fumble] false and
## [member HitInfo.is_glance] true.
## [codeblock]
## var cfg: Dictionary = db.balance("d20")
## info.is_fumble = FumbleRules.hit_is_fumble(roll, cfg)
## info.is_glance = FumbleRules.is_glance(roll, cfg)
## [/codeblock]

## The old fumble.
const MODE_STAGGER: StringName = &"stagger"
## A natural 1 is a glancing blow.
const MODE_GLANCE: StringName = &"glance"
## The mode a section without [code]fumble_mode[/code] keeps (the pre-tray rule).
const DEFAULT_MODE: StringName = MODE_STAGGER


## The fumble mode of [param cfg]; anything unknown reads as [constant DEFAULT_MODE].
static func mode(cfg: Dictionary) -> StringName:
	var m := StringName(str(cfg.get("fumble_mode", String(DEFAULT_MODE))))
	return m if m == MODE_GLANCE or m == MODE_STAGGER else DEFAULT_MODE


## True when [param roll] is a fumble that lands as a glancing blow.
static func is_glance(roll: RollResult, cfg: Dictionary) -> bool:
	return roll != null and roll.is_fumble and mode(cfg) == MODE_GLANCE


## True when the hit built from [param roll] is an old style fumble (no
## flinch, no hit-stop): a fumble under [constant MODE_STAGGER].
static func hit_is_fumble(roll: RollResult, cfg: Dictionary) -> bool:
	return roll != null and roll.is_fumble and mode(cfg) == MODE_STAGGER


## The glance section of [param cfg].
static func glance_cfg(cfg: Dictionary) -> Dictionary:
	var g: Variant = cfg.get("glance", {})
	return g if g is Dictionary else {}


## R in combat.md F1 for a fumble [param roll]: 1.0 with
## [code]fumble_full_damage[/code] (Graceful Recovery, Steady Grip), the
## glance damage under glance, else [code]fumble_damage_mult[/code] (a mods
## override wins over the data).
static func damage_mult(roll: RollResult, mods: Dictionary, cfg: Dictionary) -> float:
	if bool(mods.get("fumble_full_damage", false)):
		return 1.0
	if is_glance(roll, cfg):
		return float(mods.get("glance_damage_mult", glance_cfg(cfg).get("damage_mult", 0.5)))
	return float(mods.get("fumble_damage_mult", cfg.get("fumble_damage_mult", 0.5)))


## k_R in combat.md F5 for a fumble [param roll].
static func knock_mult(roll: RollResult, cfg: Dictionary) -> float:
	if is_glance(roll, cfg):
		return float(glance_cfg(cfg).get("knock_mult", 0.0))
	return float(cfg.get("fumble_knock_mult", 0.0))


## Factor on the hit's poise points for a fumble [param roll] (0 for the old fumble).
static func poise_mult(roll: RollResult, cfg: Dictionary) -> float:
	if is_glance(roll, cfg):
		return maxf(0.0, float(glance_cfg(cfg).get("poise_mult", 0.5)))
	return 0.0


## Factor on the move's hit-stop for a glance (the old fumble has none).
static func stop_mult(cfg: Dictionary) -> float:
	return maxf(0.0, float(glance_cfg(cfg).get("hit_stop_mult", 0.5))) if mode(cfg) == MODE_GLANCE else 0.0


## Factor on the move's shake for a glance (the old fumble has none).
static func shake_mult(cfg: Dictionary) -> float:
	return maxf(0.0, float(glance_cfg(cfg).get("shake_mult", 0.0))) if mode(cfg) == MODE_GLANCE else 0.0


## The world word for a glance ("Glancing blow").
static func glance_text(cfg: Dictionary) -> String:
	return str(glance_cfg(cfg).get("text", "Glancing blow"))


## Sets the fumble and glance flags of [param hit] from [param roll] and
## lets a glance stagger by poise. Damage, knockback and poise come from
## [DamageCalc], which already applies the mode.
static func mark_hit(hit: HitInfo, roll: RollResult, cfg: Dictionary) -> void:
	hit.is_fumble = hit_is_fumble(roll, cfg)
	hit.is_glance = is_glance(roll, cfg)
