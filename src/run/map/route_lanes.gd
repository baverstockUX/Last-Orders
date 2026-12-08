class_name RouteLanes
extends RefCounted
## The two marked routes of an act map (design/gdd/scorecard/map-routes.md):
## the greedy way (more Elites, a purse of gold on each of its rooms, a
## Treasure with a guaranteed relic at its end) down one edge column of
## rows [code]map.lanes.rows[/code], and the safe way (a Hearth, a Merchant,
## one Fight, no Elites) down the other. Every chamber still links to its
## neighbours, so a lane is a column the player may join or leave at any
## row; staying in it is what pays.
##
## Pure rules: [MapGenerator] calls [method assign] while it builds a map;
## [RunFlow] calls [method node_state_extras] and [method pay_purse] through
## two marked hooks; the map view reads [method summary] for the lane signs.
##
## Usage:
## [codeblock]
## var lanes := RouteLanes.new(db)
## if lanes.enabled(): lanes.assign(graph, rng, &"map", {"fewer_hearths": 0})
## var greedy: Dictionary = RouteLanes.summary(graph, RouteLanes.GREEDY)
## [/codeblock]

## Lane id of the risky column.
const GREEDY: StringName = &"greedy"
## Lane id of the safe column.
const SAFE: StringName = &"safe"
## MapNode.content key holding the lane id (String).
const KEY_LANE: String = "lane"
## MapNode.content key: gold paid when the node is completed (cleared rooms).
const KEY_PURSE: String = "purse"
## MapNode.content key: true on the last chamber of the greedy lane.
const KEY_LANE_END: String = "lane_end"
## RunData.run_flags key: the purse just paid (read once by the map toast).
const FLAG_PAID: String = "lane_purse_paid"

var _db: GameDb


func _init(db: GameDb) -> void:
	_db = db


## The balance block progression.map.lanes ({} when absent).
func config() -> Dictionary:
	var v: Variant = _db.balance_value("progression", "map.lanes", {})
	return v if v is Dictionary else {}


## True when the data turns lanes on.
func enabled() -> bool:
	return bool(config().get("enabled", false))


## First and last lane rows, [3, 6] by default.
func rows() -> Vector2i:
	var r: Variant = config().get("rows", [3, 6])
	if r is Array and (r as Array).size() == 2:
		return Vector2i(int(r[0]), int(r[1]))
	return Vector2i(3, 6)


## True when every lane row of [param graph] is wide enough for two lanes and
## a middle (at least 3 chambers).
func fits(graph: MapGraph) -> bool:
	var rr: Vector2i = rows()
	for r: int in range(rr.x, rr.y + 1):
		if graph.row_nodes(r).size() < 3:
			return false
	return true


## Weight multiplier for a non-lane chamber of [param type] while lanes are on
## (map.lanes.middle_weight_mult; 1.0 when unlisted).
func middle_mult(type: StringName) -> float:
	var m: Variant = config().get("middle_weight_mult", {})
	return float((m as Dictionary).get(String(type), 1.0)) if m is Dictionary else 1.0


## The side of the greedy lane for [param graph]: 0 = left column, 1 = right.
## Marks every lane chamber in rows map.lanes.rows with content.lane and
## returns the lane nodes as {"greedy": [MapNode], "safe": [MapNode]} (top
## row first). Types are set by [method type_lanes].
func mark(graph: MapGraph, greedy_right: bool) -> Dictionary:
	var out: Dictionary = {GREEDY: [], SAFE: []}
	var rr: Vector2i = rows()
	for r: int in range(rr.x, rr.y + 1):
		var nodes: Array = graph.row_nodes(r)
		var left: MapNode = nodes[0]
		var right: MapNode = nodes[nodes.size() - 1]
		var g: MapNode = right if greedy_right else left
		var s: MapNode = left if greedy_right else right
		g.content[KEY_LANE] = String(GREEDY)
		s.content[KEY_LANE] = String(SAFE)
		(out[GREEDY] as Array).append(g)
		(out[SAFE] as Array).append(s)
	return out


## Sets the types (and purses) of the lane chambers in [param lanes] (from
## [method mark]) with draws from [param rng] stream [param stream].
## [param fewer_hearths] (House Stakes rank, 0 = off) replaces the safe
## lane's Hearth with map.lanes.safe.no_hearth_slot from rank 1.
func type_lanes(lanes: Dictionary, act: int, rng: RngStreams, stream: StringName, fewer_hearths: int = 0) -> void:
	var cfg: Dictionary = config()
	# Greedy: elites spaced apart in every row but the last, the end chamber last.
	var greedy: Array = lanes.get(GREEDY, [])
	var g_cfg: Dictionary = cfg.get("greedy", {})
	if not greedy.is_empty():
		var body: int = greedy.size() - 1
		var wanted: int = _draw_count(g_cfg.get("elites", {"1": 1}), rng, stream)
		var elite_rows: Array[int] = spaced_slots(body, wanted, rng, stream)
		for i: int in greedy.size():
			var n: MapNode = greedy[i]
			if i == body:
				n.type = StringName(str(g_cfg.get("end_type", "treasure")))
				n.content[KEY_LANE_END] = true
			else:
				n.type = MapNode.ELITE if elite_rows.has(i) else MapNode.FIGHT
			var p: int = purse_for(n.type, act)
			if p > 0:
				n.content[KEY_PURSE] = p
	# Safe: a shuffled slot list; a Hearth never lands on the last row.
	var safe: Array = lanes.get(SAFE, [])
	var s_cfg: Dictionary = cfg.get("safe", {})
	if not safe.is_empty():
		var slots: Array = (s_cfg.get("slots", ["hearth", "merchant", "fight", "event"]) as Array).duplicate()
		var fill: String = str(s_cfg.get("fill", "event"))
		while slots.size() < safe.size():
			slots.append(fill)
		slots.resize(safe.size())
		if fewer_hearths >= 1:
			var swap: String = str(s_cfg.get("no_hearth_slot", "event"))
			for i: int in slots.size():
				if str(slots[i]) == "hearth":
					slots[i] = swap
		var order: Array = shuffle(slots, rng, stream)
		var last: int = order.size() - 1
		if str(order[last]) == "hearth":
			var j: int = rng.range_int(stream, 0, last - 1)
			order[last] = order[j]
			order[j] = "hearth"
		for i: int in safe.size():
			(safe[i] as MapNode).type = StringName(str(order[i]))


## Gold on a greedy chamber of [param type] in [param act]:
## round(map.lanes.greedy.purse[type] x map.lanes.purse_act_mult[act - 1]); 0
## for unlisted types.
func purse_for(type: StringName, act: int) -> int:
	var cfg: Dictionary = config()
	var table: Variant = (cfg.get("greedy", {}) as Dictionary).get("purse", {})
	if not (table is Dictionary) or not (table as Dictionary).has(String(type)):
		return 0
	var mults: Array = cfg.get("purse_act_mult", [1.0])
	var m: float = float(mults[clampi(act - 1, 0, mults.size() - 1)]) if not mults.is_empty() else 1.0
	return roundi(float(table[String(type)]) * m)


## [param count] slot indices out of [param slots] with no two adjacent,
## drawn uniformly from the valid sets (count is clamped to what fits).
static func spaced_slots(slots: int, count: int, rng: RngStreams, stream: StringName) -> Array[int]:
	var fit: int = clampi(count, 0, (slots + 1) / 2)
	var sets: Array = []
	_spaced(0, slots, fit, [], sets)
	var out: Array[int] = []
	if sets.is_empty():
		return out
	var pick: Array = sets[rng.range_int(stream, 0, sets.size() - 1)]
	for v: Variant in pick:
		out.append(int(v))
	return out


static func _spaced(from: int, slots: int, left: int, acc: Array, out: Array) -> void:
	if left == 0:
		out.append(acc.duplicate())
		return
	for i: int in range(from, slots):
		acc.append(i)
		_spaced(i + 2, slots, left - 1, acc, out)
		acc.pop_back()


## A Fisher-Yates shuffle of a copy of [param items] on [param stream].
static func shuffle(items: Array, rng: RngStreams, stream: StringName) -> Array:
	var out: Array = items.duplicate()
	for i: int in range(out.size() - 1, 0, -1):
		var j: int = rng.range_int(stream, 0, i)
		var t: Variant = out[i]
		out[i] = out[j]
		out[j] = t
	return out


static func _draw_count(weights: Variant, rng: RngStreams, stream: StringName) -> int:
	if not (weights is Dictionary) or (weights as Dictionary).is_empty():
		return 1
	var keys: Array = (weights as Dictionary).keys()
	keys.sort()
	var w: Array = []
	for k: Variant in keys:
		w.append(float(weights[k]))
	var i: int = rng.pick_weighted(stream, w)
	return int(str(keys[maxi(i, 0)]))


## What a lane pays, for the lane sign and the card: {"elites": int,
## "purse": int (gold on its chambers), "relic": bool (a Treasure or Elite
## end), "hearth": int, "merchant": int, "fights": int, "rows": Vector2i,
## "nodes": Array[MapNode]}. Empty when [param graph] has no such lane.
static func summary(graph: MapGraph, lane: StringName) -> Dictionary:
	var nodes: Array[MapNode] = lane_nodes(graph, lane)
	if nodes.is_empty():
		return {}
	var out: Dictionary = {"elites": 0, "purse": 0, "relic": false, "hearth": 0, "merchant": 0, "fights": 0,
		"rows": Vector2i(nodes[0].row, nodes[nodes.size() - 1].row), "nodes": nodes}
	for n: MapNode in nodes:
		out["purse"] = int(out["purse"]) + int(n.content.get(KEY_PURSE, 0))
		match n.type:
			MapNode.ELITE:
				out["elites"] = int(out["elites"]) + 1
				out["relic"] = true
			MapNode.TREASURE:
				out["relic"] = true
			MapNode.HEARTH:
				out["hearth"] = int(out["hearth"]) + 1
			MapNode.MERCHANT:
				out["merchant"] = int(out["merchant"]) + 1
			MapNode.FIGHT:
				out["fights"] = int(out["fights"]) + 1
	return out


## The chambers of [param lane] in [param graph], top row first.
static func lane_nodes(graph: MapGraph, lane: StringName) -> Array[MapNode]:
	var out: Array[MapNode] = []
	for n: MapNode in graph.all_nodes():
		if str(n.content.get(KEY_LANE, "")) == String(lane):
			out.append(n)
	return out


## The lane id of [param n] (&"" when off the lanes).
static func lane_of(n: MapNode) -> StringName:
	return StringName(str(n.content.get(KEY_LANE, ""))) if n != null else &""


## RunFlow hook (run_flow.gd _node_state): copies the lane, purse and lane
## end of [param node] into the node state [param state].
static func node_state_extras(node: MapNode, state: Dictionary) -> void:
	for k: String in [KEY_LANE, KEY_PURSE, KEY_LANE_END]:
		if node.content.has(k):
			state[k] = node.content[k]


## The purse a finished node pays: node_state.purse when the node was a
## room cleared ([param result].cleared, default true) or any other node
## kind; 0 otherwise.
static func purse_due(node_state: Dictionary, result: Dictionary) -> int:
	var purse: int = int(node_state.get(KEY_PURSE, 0))
	if purse <= 0:
		return 0
	var kind: String = str(node_state.get("kind", ""))
	if ["fight", "elite", "boss", "final"].has(kind) and not bool(result.get("cleared", true)):
		return 0
	return purse


## RunFlow hook (run_flow.gd complete_node): pays the purse due through
## [method RunFlow.grant_gold] (gold modifiers apply) and leaves the amount in
## run_flags.lane_purse_paid for the map's toast. Returns the gold added.
static func pay_purse(flow: Object, run: RunData, result: Dictionary) -> int:
	var due: int = purse_due(run.node_state, result)
	if due <= 0 or flow == null or not flow.has_method(&"grant_gold"):
		return 0
	var got: int = int(flow.call(&"grant_gold", due, false))
	run.run_flags[FLAG_PAID] = got
	return got


## Takes the purse toast text once: "" when nothing was paid since the last
## call. [param template] holds "{gold}".
static func take_paid_toast(run: RunData, template: String) -> String:
	if run == null or not run.run_flags.has(FLAG_PAID):
		return ""
	var gold: int = int(run.run_flags[FLAG_PAID])
	run.run_flags.erase(FLAG_PAID)
	return template.replace("{gold}", str(gold)) if gold > 0 else ""
