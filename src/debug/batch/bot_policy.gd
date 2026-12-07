class_name BotPolicy
extends RefCounted
## Decisions for the batch play bot (debug only; design/gdd/scorecard/proof-kit.md).
##
## A policy is a skill level ([code]novice[/code], [code]average[/code],
## [code]skilled[/code]) plus a route policy ([code]safe[/code],
## [code]greedy[/code], [code]mixed[/code]). Every decision is a pure function
## of what is on screen and a roll in [0, 1) that the caller draws from the
## bot's own generator, so the policy never reads the game's random streams
## and unit tests can pin each branch.
## [codeblock]
## var p := BotPolicy.from_config("average", "", cfg)
## var i: int = p.pick_node([{"type": "fight"}, {"type": "hearth"}], 0.3)
## [/codeblock]
## Numbers live in [code]data/balance/debug.json[/code] under
## [code]bot_policies[/code]; [constant DEFAULTS] is the fallback.

const NAMES: Array[String] = ["novice", "average", "skilled", "oracle"]
const ROUTES: Array[String] = ["safe", "greedy", "mixed"]

## Fallback numbers, the same as the shipped debug.json.
const DEFAULTS: Dictionary = {
	"novice": {"read_chance": 0.3, "reaction_s": 0.35, "roll_share": 0.25, "attack_cd_s": 0.32,
		"heavy_share": 0.0, "cast_share": 0.0, "use_luck": false, "item_hp_frac": 0.2, "roll_lead_s": 0.22,
		"target": "nearest", "default_route": "safe"},
	"average": {"read_chance": 0.75, "reaction_s": 0.15, "roll_share": 0.6, "attack_cd_s": 0.2,
		"heavy_share": 0.2, "cast_share": 0.1, "use_luck": true, "item_hp_frac": 0.35, "roll_lead_s": 0.14,
		"target": "nearest", "default_route": "mixed"},
	"skilled": {"read_chance": 0.95, "reaction_s": 0.06, "roll_share": 0.8, "attack_cd_s": 0.16,
		"heavy_share": 0.25, "cast_share": 0.15, "use_luck": true, "item_hp_frac": 0.4, "roll_lead_s": 0.09,
		"target": "threat", "default_route": "greedy"},
	## Diagnostic ceiling, not a player: reads every tell at once and always
	## rolls on time. What it still loses is the game's, not the bot's skill.
	"oracle": {"read_chance": 1.0, "reaction_s": 0.0, "roll_share": 1.0, "attack_cd_s": 0.16,
		"heavy_share": 0.25, "cast_share": 0.15, "use_luck": true, "item_hp_frac": 0.4, "roll_lead_s": 0.09,
		"target": "threat", "default_route": "greedy"},
	"routes": {"mixed_greedy_hp_frac": 0.6, "greedy_heal_hp_frac": 0.3, "safe_heal_hp_frac": 0.5},
}

## Node preference, best first, per route mode and health.
const ORDER_SAFE: Array[String] = ["treasure", "event", "hearth", "merchant", "fight", "elite"]
const ORDER_SAFE_HURT: Array[String] = ["hearth", "merchant", "treasure", "event", "fight", "elite"]
const ORDER_GREEDY: Array[String] = ["elite", "treasure", "fight", "merchant", "event", "hearth"]
const ORDER_GREEDY_HURT: Array[String] = ["hearth", "treasure", "merchant", "event", "fight", "elite"]

## Words that mark a greedy or a safe option on a choice panel the bot does
## not know (stakes, trade-offs, keepsakes): matched against button text.
const GREEDY_WORDS: Array[String] = ["raise", "stake", "wager", "risk", "double", "all in", "greed", "gamble", "accept", "take the", "deal me"]
const SAFE_WORDS: Array[String] = ["decline", "skip", "pass", "no thanks", "refuse", "fold", "safe", "walk away", "leave it", "not tonight"]
## Lane tags a map node may carry (content.lane or similar): greedy, safe.
const RISKY_LANES: Array[String] = ["risky", "greedy", "danger", "bold"]
const SAFE_LANES: Array[String] = ["safe", "quiet", "calm"]

var name: String = "average"
var route: String = "mixed"
var read_chance: float = 0.75
var reaction_s: float = 0.15
var roll_share: float = 0.6
var attack_cd_s: float = 0.2
var heavy_share: float = 0.2
var cast_share: float = 0.1
var use_luck: bool = true
var item_hp_frac: float = 0.35
## &"nearest" or &"threat" (ranged and flying first).
var target_mode: String = "nearest"
## Distance discounts (px) threat mode gives ranged and flying foes.
var threat_ranged_px: float = 220.0
var threat_flying_px: float = 120.0
## Seconds before a tell ends that this policy starts its roll (the roll's
## invulnerability then covers the hit); larger is worse timing.
var roll_lead_s: float = 0.12
## Pixels added to an attack's range when judging whether a tell is a threat.
var melee_margin_px: float = 90.0
var mixed_greedy_hp_frac: float = 0.6
var greedy_heal_hp_frac: float = 0.3
var safe_heal_hp_frac: float = 0.5


## Builds a policy. Unknown names fall back to average; an empty or unknown
## [param route_name] takes the skill level's default route.
static func from_config(policy_name: String, route_name: String, cfg: Dictionary) -> BotPolicy:
	var p := BotPolicy.new()
	p.name = policy_name if NAMES.has(policy_name) else "average"
	var d: Dictionary = DEFAULTS[p.name]
	var c: Dictionary = cfg.get(p.name, {}) if cfg.get(p.name) is Dictionary else {}
	p.read_chance = float(c.get("read_chance", d["read_chance"]))
	p.reaction_s = float(c.get("reaction_s", d["reaction_s"]))
	p.roll_share = float(c.get("roll_share", d["roll_share"]))
	p.attack_cd_s = float(c.get("attack_cd_s", d["attack_cd_s"]))
	p.heavy_share = float(c.get("heavy_share", d["heavy_share"]))
	p.cast_share = float(c.get("cast_share", d["cast_share"]))
	p.use_luck = bool(c.get("use_luck", d["use_luck"]))
	p.item_hp_frac = float(c.get("item_hp_frac", d["item_hp_frac"]))
	p.target_mode = str(c.get("target", d["target"]))
	p.threat_ranged_px = float(c.get("threat_ranged_px", 220.0))
	p.threat_flying_px = float(c.get("threat_flying_px", 120.0))
	p.roll_lead_s = float(c.get("roll_lead_s", d.get("roll_lead_s", 0.12)))
	p.melee_margin_px = float(c.get("melee_margin_px", 90.0))
	var r: Dictionary = cfg.get("routes", {}) if cfg.get("routes") is Dictionary else {}
	var rd: Dictionary = DEFAULTS["routes"]
	p.mixed_greedy_hp_frac = float(r.get("mixed_greedy_hp_frac", rd["mixed_greedy_hp_frac"]))
	p.greedy_heal_hp_frac = float(r.get("greedy_heal_hp_frac", rd["greedy_heal_hp_frac"]))
	p.safe_heal_hp_frac = float(r.get("safe_heal_hp_frac", rd["safe_heal_hp_frac"]))
	p.route = route_name if ROUTES.has(route_name) else str(c.get("default_route", d["default_route"]))
	return p


## The route mode in force: [code]safe[/code] or [code]greedy[/code].
## Mixed plays greedy while health is at or above the mixed threshold.
func route_mode(hp_frac: float) -> String:
	if route == "mixed":
		return "greedy" if hp_frac >= mixed_greedy_hp_frac else "safe"
	return route


## Index into [param nodes] of the node to take. Each node is a Dictionary
## with [code]type[/code] (map node type) and optional [code]lane[/code].
## Returns -1 for an empty list.
func pick_node(nodes: Array, hp_frac: float) -> int:
	if nodes.is_empty():
		return -1
	var mode: String = route_mode(hp_frac)
	var order: Array[String]
	if mode == "greedy":
		order = ORDER_GREEDY_HURT if hp_frac < greedy_heal_hp_frac else ORDER_GREEDY
	else:
		order = ORDER_SAFE_HURT if hp_frac < safe_heal_hp_frac else ORDER_SAFE
	var best: int = 0
	var best_score: float = -INF
	for i: int in nodes.size():
		var n: Dictionary = nodes[i]
		var t: String = str(n.get("type", "fight"))
		var rank: int = order.find(t)
		var score: float = float(order.size() - rank) if rank >= 0 else 0.0
		var lane: String = str(n.get("lane", "")).to_lower()
		if lane != "":
			var risky: bool = RISKY_LANES.has(lane)
			var calm: bool = SAFE_LANES.has(lane)
			if (mode == "greedy" and risky) or (mode == "safe" and calm):
				score += 0.5
		if score > best_score:
			best_score = score
			best = i
	return best


## The route label a picked node counts as in telemetry.
func route_tag(node: Dictionary, hp_frac: float) -> String:
	var t: String = str(node.get("type", ""))
	if t == "elite":
		return "greedy"
	if t == "hearth":
		return "safe"
	return route_mode(hp_frac)


## True when the bot "sees" a tell this time. [param roll] in [0, 1).
func reads_tell(roll: float) -> bool:
	return roll < read_chance


## True once a tell has been up long enough for this policy to react.
func can_react(tell_elapsed_s: float) -> bool:
	return tell_elapsed_s >= reaction_s


## How to answer a read tell: &"roll" (dash away) or &"step_out" (walk out
## of reach). Ranged attacks are rolled through when the policy rolls at all.
func evade_kind(roll: float, ranged: bool) -> StringName:
	if ranged and roll_share > 0.0:
		return &"roll"
	return &"roll" if roll < roll_share else &"step_out"


## The attack input for the next swing: &"attack", &"heavy" or &"cast".
## [param has_mana] gates the spell.
func swing_kind(roll: float, has_mana: bool) -> StringName:
	if has_mana and roll < cast_share:
		return &"cast"
	if roll < cast_share + heavy_share:
		return &"heavy"
	return &"attack"


## Index of the enemy to fight. Each entry: [code]dist[/code] (px),
## optional [code]ranged[/code], [code]flying[/code]. Threat mode adds a
## distance discount for ranged and flying foes. Returns -1 when empty.
func pick_target(enemies: Array) -> int:
	var best: int = -1
	var best_d: float = INF
	for i: int in enemies.size():
		var e: Dictionary = enemies[i]
		var d: float = float(e.get("dist", INF))
		if target_mode == "threat":
			if bool(e.get("ranged", false)):
				d -= threat_ranged_px
			if bool(e.get("flying", false)):
				d -= threat_flying_px
		if d < best_d:
			best_d = d
			best = i
	return best


## True when the policy spends Luck to reroll a failed roll.
func wants_luck_reroll(success: bool, luck: int) -> bool:
	return use_luck and not success and luck > 0


## True when the policy drinks or uses its belt item at [param hp_frac].
func wants_item(hp_frac: float) -> bool:
	return hp_frac < item_hp_frac


## Index of the button to press on an unknown choice panel. Greedy mode
## prefers [constant GREEDY_WORDS], safe mode [constant SAFE_WORDS]; with no
## match it takes the first option. Returns -1 when empty.
func pick_choice(labels: Array, hp_frac: float) -> int:
	if labels.is_empty():
		return -1
	var words: Array[String] = GREEDY_WORDS if route_mode(hp_frac) == "greedy" else SAFE_WORDS
	for w: String in words:
		for i: int in labels.size():
			if str(labels[i]).to_lower().contains(w):
				return i
	return 0
