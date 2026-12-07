class_name MapGenerator
extends RefCounted
## Builds the act map (run-map.md "Generation Algorithm"): row sizes, the
## non-crossing staircase edges, fixed rows, weighted types, Tale pins,
## repair, validation V1 to V9 with retries, the fallback map, Tale overrides
## and content assignment.
##
## Determinism: the map of an act is a pure function of
## ([code]map_seed[/code], act, Tale). A private [RngStreams] is seeded with
## [code]StableHash.fnv1a64("<map_seed>:act<act>")[/code]; its
## [code]map[/code] stream draws the layout (retries continue it), and its
## [code]rooms[/code], [code]events[/code] and [code]loot[/code] streams
## draw content, so changing one system's draws never moves the map, and the
## map regenerated on resume is identical. (Deviation from run-map.md, which
## continues the run's own map stream: the run saves only the seed, so a
## derived per-act stream is what makes regeneration exact.)
##
## Usage:
## [codeblock]
## var gen := MapGenerator.new(db)
## var graph: MapGraph = gen.generate(run.map_seed, run.act, db.tale(run.tale_id))
## var problems: PackedStringArray = gen.validate(graph)   # [] for a valid map
## [/codeblock]

var _db: GameDb
var _flag_lookup: Callable
## Optional gameplay module that owns room selection (rooms-and-floors.md F5).
const ROOM_PICKER_PATH: String = "res://src/gameplay/rooms/room_picker.gd"

var _rng: RngStreams
var _fixed: Dictionary = {}
## House Stakes "fewer hearths" rank of the map being built (0 = off).
var _hearth_rank: int = 0
## The lane rules (map.lanes); lanes are drawn when the data enables them.
var _lanes: RouteLanes


## [param flag_lookup] (func(flag: String) -> Variant) evaluates event
## [code]requires[/code] conditions; leave it invalid to skip conditioned events.
func _init(db: GameDb, flag_lookup: Callable = Callable()) -> void:
	_db = db
	_flag_lookup = flag_lookup


## The acts.json entry for act [param act] ({} when missing).
func act_entry(act: int) -> Dictionary:
	for e: Dictionary in _db.pool(&"acts"):
		if int(e.get("number", 0)) == act:
			return e
	return {}


## Generates the map of [param act]. [param tale] is the run's tales.json
## entry ({} for none). [param options]: [code]final_hand[/code] (bool, adds
## the Final Hand above the Act 3 boss), [code]used_events[/code] (event ids
## already met this run, excluded when [code]once_per_run[/code]),
## [code]veteran[/code] (bool, Veteran Nights: boss pool and boss forms, see
## [method apply_veteran]), [code]fewer_hearths[/code] (int House Stakes
## rank: from 1 no Hearth above the last row, from 2 the last row keeps only
## map.lanes.fewer_hearths.row7_keep Hearths; read defensively).
func generate(map_seed: int, act: int, tale: Dictionary = {}, options: Dictionary = {}) -> MapGraph:
	_rng = RngStreams.new()
	_rng.begin_run(StableHash.fnv1a64("%d:act%d" % [map_seed, act]))
	var rank: Variant = options.get("fewer_hearths", 0)
	_hearth_rank = maxi(0, int(rank)) if (rank is int or rank is float) else 0
	_lanes = RouteLanes.new(_db)
	var entry: Dictionary = act_entry(act)
	var pins: Array[Dictionary] = tale_pins(tale, act)
	var max_attempts: int = _db.balance_int("progression", "map.max_attempts", 50)
	var graph: MapGraph = null
	var attempt: int = 0
	while attempt < max_attempts:
		attempt += 1
		var candidate: MapGraph = _build(act, entry, pins)
		if validate(candidate).is_empty():
			graph = candidate
			break
	if graph == null:
		graph = _fallback(act, entry)
		_apply_pins(graph, pins)
		graph.used_fallback = true
		push_warning("MapGenerator: act %d seed %d used the fallback map after %d attempts" % [act, map_seed, attempt])
	graph.attempts = attempt
	graph.hearth_rank = _hearth_rank
	_apply_overrides(graph, act, entry, tale, bool(options.get("final_hand", false)))
	if bool(options.get("veteran", false)):
		apply_veteran(graph, map_seed, act, entry, tale)
	_assign_content(graph, act, tale, options.get("used_events", []))
	_layout(graph)
	return graph


## Pins for [param act] from the Tale: its [code]map_pin[/code] run effects,
## plus every [code]extra_event_ids[/code] event without one (pinned in its
## first act, rows 2 to 5).
func tale_pins(tale: Dictionary, act: int) -> Array[Dictionary]:
	var out: Array[Dictionary] = []
	var pinned_ids: Dictionary = {}
	for e: Variant in tale.get("run_effects", []):
		if e is Dictionary and str(e.get("type", "")) == "map_pin":
			pinned_ids[str(e["event_id"])] = true
			if int(e.get("act", 0)) == act:
				out.append({"event_id": str(e["event_id"]), "row_min": int(e["row_min"]), "row_max": int(e["row_max"])})
	# The Tale's own events (tales.md "Changes": planned_events with their act
	# and rows), used only when the event exists in events.json.
	var planned: Variant = tale.get("planned_events", {})
	if planned is Dictionary:
		for id: Variant in planned:
			var place: Variant = planned[id]
			if pinned_ids.has(str(id)) or not (place is Dictionary) or not _db.has_entry(&"events", str(id)):
				continue
			pinned_ids[str(id)] = true
			var rows: Array = place.get("rows", [2, 5])
			if int(place.get("act", 1)) == act and rows.size() >= 2:
				out.append({"event_id": str(id), "row_min": int(rows[0]), "row_max": int(rows[1])})
	for id: Variant in tale.get("extra_event_ids", []):
		if pinned_ids.has(str(id)):
			continue
		var acts: Array = _db.event(str(id)).get("acts", [])
		var first: int = int(acts[0]) if not acts.is_empty() else 1
		if first == act:
			out.append({"event_id": str(id), "row_min": 2, "row_max": 5})
	return out


## Every validation failure of [param graph] (V1 to V9); [] when valid.
func validate(graph: MapGraph) -> PackedStringArray:
	var bad: PackedStringArray = []
	var rows: int = _content_rows(graph)
	var max_fan: int = _db.balance_int("progression", "map.max_fan", 3)
	# V1 to V3: fixed rows.
	var entry: Dictionary = act_entry(graph.act)
	for f: Variant in entry.get("fixed_rows", []):
		var row: int = int(f["row"])
		var t := StringName(str(f["type"]))
		var nodes: Array = graph.row_nodes(row)
		var count: int = 0
		for n: MapNode in nodes:
			if n.type == t:
				count += 1
		if str(f["rule"]) == "all" and count != nodes.size():
			if not (t == MapNode.HEARTH and graph.hearth_rank >= 2 and count >= mini(_hearth_keep(), nodes.size())):
				bad.append("V1/V3 row %d not all %s" % [row, t])
		elif str(f["rule"]) == "at_least_one" and count == 0:
			bad.append("V2 row %d has no %s" % [row, t])
	var boss_row: Array = graph.row_nodes(rows + 1)
	if boss_row.size() != 1 or (boss_row[0] as MapNode).type != MapNode.BOSS:
		bad.append("boss row must hold one Boss")
	# V4 and V9.
	for r: int in range(1, graph.row_count()):
		var nodes: Array = graph.row_nodes(r)
		var next: Array = graph.row_nodes(r + 1)
		var in_count: Array[int] = []
		in_count.resize(next.size())
		var pairs: Array = []
		for n: MapNode in nodes:
			if n.children.is_empty() or n.children.size() > max_fan:
				bad.append("V9 fan-out %s" % n.id())
			for c: int in n.children:
				in_count[c] += 1
				pairs.append([n.index, c])
				var child: MapNode = next[c]
				if n.type == child.type and (n.type == MapNode.ELITE or n.type == MapNode.MERCHANT):
					bad.append("V4 %s -> %s" % [n.id(), child.id()])
		for c: int in in_count.size():
			if in_count[c] == 0 or (in_count[c] > max_fan and r < rows):
				bad.append("V9 fan-in row %d node %d" % [r + 1, c])
		for a: Array in pairs:
			for b: Array in pairs:
				if int(a[0]) < int(b[0]) and int(a[1]) > int(b[1]):
					bad.append("V9 crossing row %d" % r)
	# V5 to V7 over every path through the content rows.
	var paths: Array[Array] = graph.paths(rows)
	if graph.path_count() < _db.balance_int("progression", "map.min_paths", 2):
		bad.append("V5 fewer than 2 paths")
	var min_combat: int = _db.balance_int("progression", "map.min_combat_per_path", 2)
	var max_elites: int = _db.balance_int("progression", "map.max_elites_per_path", 2)
	var seqs: Dictionary = {}
	for p: Array in paths:
		var combat: int = 0
		var elites: int = 0
		var seq: Array = []
		for r: int in p.size():
			var n: MapNode = graph.node_at(r + 1, int(p[r]))
			seq.append(n.type)
			if r + 1 < rows and (n.type == MapNode.FIGHT or n.type == MapNode.ELITE):
				combat += 1
			if n.type == MapNode.ELITE:
				elites += 1
		if combat < min_combat:
			bad.append("V6 path with %d combat nodes" % combat)
			break
		if elites > max_elites:
			bad.append("V7 path with %d elites" % elites)
			break
		seqs[str(seq)] = seq
	if not _has_distinct_pair(seqs.values(), _db.balance_int("progression", "map.min_distinct_rows", 2)):
		bad.append("V5 no two paths differ in 2 rows")
	# V8 map totals.
	var elites_total: int = 0
	var merchants: int = 0
	var extra_hearths: int = 0
	for n: MapNode in graph.all_nodes():
		if n.row > rows:
			continue
		match n.type:
			MapNode.ELITE:
				elites_total += 1
			MapNode.MERCHANT:
				merchants += 1
			MapNode.HEARTH:
				if n.row != rows:
					extra_hearths += 1
	var er: Array = _range("map.elites_per_map", [1, 3])
	var mr: Array = _range("map.merchants_per_map", [1, 2])
	if elites_total < int(er[0]) or elites_total > int(er[1]):
		bad.append("V8 %d elites" % elites_total)
	if merchants < int(mr[0]) or merchants > int(mr[1]):
		bad.append("V8 %d merchants" % merchants)
	if extra_hearths > _db.balance_int("progression", "map.max_extra_hearths", 1):
		bad.append("V8 %d extra hearths" % extra_hearths)
	if graph.hearth_rank >= 1 and extra_hearths > 0:
		bad.append("V8 fewer hearths: %d hearths above the last row" % extra_hearths)
	bad.append_array(validate_lanes(graph))
	return bad


## V10 (map-routes.md): when the map has lanes, each lane is one chamber per
## lane row joined by passages; the greedy lane holds at least one Elite and
## ends in its end chamber; the safe lane holds no Elite. [] when valid or
## when the map has no lanes.
func validate_lanes(graph: MapGraph) -> PackedStringArray:
	var bad: PackedStringArray = []
	for lane: StringName in [RouteLanes.GREEDY, RouteLanes.SAFE]:
		var nodes: Array[MapNode] = RouteLanes.lane_nodes(graph, lane)
		for i: int in range(1, nodes.size()):
			var a: MapNode = nodes[i - 1]
			var b: MapNode = nodes[i]
			if b.row != a.row + 1 or not a.children.has(b.index):
				bad.append("V10 %s lane broken at %s" % [lane, b.id()])
		if nodes.is_empty():
			continue
		var sum: Dictionary = RouteLanes.summary(graph, lane)
		if lane == RouteLanes.GREEDY:
			if int(sum["elites"]) < 1:
				bad.append("V10 greedy lane has no elite")
			if not bool(nodes[nodes.size() - 1].content.get(RouteLanes.KEY_LANE_END, false)):
				bad.append("V10 greedy lane has no end chamber")
		elif int(sum["elites"]) > 0:
			bad.append("V10 safe lane has an elite")
	return bad


## Hearths kept on the last row from fewer-hearths rank 2
## (map.lanes.fewer_hearths.row7_keep, default 1).
func _hearth_keep() -> int:
	return maxi(1, _db.balance_int("progression", "map.lanes.fewer_hearths.row7_keep", 1))


func _has_distinct_pair(seqs: Array, min_rows: int) -> bool:
	for i: int in seqs.size():
		for j: int in range(i + 1, seqs.size()):
			var a: Array = seqs[i]
			var b: Array = seqs[j]
			var diff: int = 0
			for k: int in mini(a.size(), b.size()):
				if a[k] != b[k]:
					diff += 1
			if diff >= min_rows:
				return true
	return false


func _range(path: String, fallback: Array) -> Array:
	var v: Variant = _db.balance_value("progression", path, fallback)
	return v if v is Array and (v as Array).size() == 2 else fallback


## Number of content rows (7), excluding Boss and Final Hand.
func _content_rows(graph: MapGraph) -> int:
	var rows: int = int(act_entry(graph.act).get("rows", 7))
	return mini(rows, graph.row_count() - 1)


func _build(act: int, entry: Dictionary, pins: Array[Dictionary]) -> MapGraph:
	_fixed.clear()
	var graph := MapGraph.new()
	graph.act = act
	graph.hearth_rank = _hearth_rank
	var rows: int = int(entry.get("rows", 7))
	var npr: Array = entry.get("nodes_per_row", [2, 4])
	var size_w: Dictionary = _db.balance_value("progression", "map.row_size_weights", {"3": 1})
	var sizes: Array[int] = []
	var size_w_list: Array = []
	for k: Variant in size_w.keys():
		var s: int = int(str(k))
		if s >= int(npr[0]) and s <= int(npr[1]):
			sizes.append(s)
			size_w_list.append(float(size_w[k]))
	# 1. Row sizes: a whole-map shape from map.row_shapes when the data has
	# one for this row count (map-routes.md: the cellars open out going
	# down), else one weighted draw per row.
	var shape: Array[int] = _draw_shape(rows, npr)
	for r: int in range(1, rows + 1):
		var n: int = shape[r - 1] if not shape.is_empty() else sizes[maxi(_rng.pick_weighted(&"map", size_w_list), 0)]
		var row: Array = []
		for i: int in n:
			row.append(MapNode.new(act, r, i))
		graph.rows.append(row)
	# 2. Edges: the branching lattice (map.edge_mode "lattice") or the
	# run-map.md staircase.
	var lattice: bool = _db.balance_string("progression", "map.edge_mode", "staircase") == "lattice"
	for r: int in range(1, rows):
		if not lattice or not _lattice(graph.row_nodes(r), graph.row_nodes(r + 1)):
			_staircase(graph.row_nodes(r), graph.row_nodes(r + 1))
	# 3. Boss.
	var boss := MapNode.new(act, rows + 1, 0)
	boss.type = MapNode.BOSS
	graph.rows.append([boss])
	for n: MapNode in graph.row_nodes(rows):
		n.children = [0]
		boss.parents.append(n.index)
	# 3b. Lanes (map-routes.md): mark the greedy and safe columns first so
	# the fixed Treasure of its row lands off them.
	var lanes: Dictionary = {}
	if _lanes.enabled() and _lanes.fits(graph):
		lanes = _lanes.mark(graph, _rng.range_int(&"map", 0, 1) == 1)
	# 4. Fixed types.
	for f: Variant in entry.get("fixed_rows", []):
		var nodes: Array = graph.row_nodes(int(f["row"]))
		if nodes.is_empty():
			continue
		var t := StringName(str(f["type"]))
		if str(f["rule"]) == "all":
			for n: MapNode in nodes:
				_set_fixed(n, t)
		else:
			var open: Array = nodes.filter(func(n: MapNode) -> bool: return RouteLanes.lane_of(n) == &"")
			var from: Array = open if not open.is_empty() else nodes
			_set_fixed(from[_rng.range_int(&"map", 0, from.size() - 1)], t)
	# 4b. Lane chambers take their lane's types and are locked like fixed rows.
	if not lanes.is_empty():
		_lanes.type_lanes(lanes, act, _rng, &"map", _hearth_rank)
		for key: StringName in [RouteLanes.GREEDY, RouteLanes.SAFE]:
			for n: MapNode in lanes[key]:
				_fixed[n.id()] = true
	# 5. Weighted types (the middle chambers lean away from what the lanes
	# carry: map.lanes.middle_weight_mult).
	var mults: Dictionary = {}
	if not lanes.is_empty():
		for t: StringName in MapNode.TYPES:
			mults[t] = _lanes.middle_mult(t)
	if _hearth_rank >= 1:
		mults[MapNode.HEARTH] = 0.0
	for r: int in range(1, rows + 1):
		for n: MapNode in graph.row_nodes(r):
			if not _fixed.has(n.id()):
				n.type = _draw_type(act, entry, r, [], mults)
	# 5b. House Stakes fewer hearths, rank 2: the last row keeps row7_keep Hearths.
	if _hearth_rank >= 2:
		_thin_last_row(graph.row_nodes(rows))
	# 6. Tale pins.
	_apply_pins(graph, pins)
	# 7. Repair.
	_repair(graph, act, entry, rows, mults)
	return graph


## A whole-map row-size shape from map.row_shapes ([{"sizes": [..], "weight"}])
## whose length is [param rows] and whose sizes fit [param npr]; [] when
## the data has none (then sizes are drawn per row).
func _draw_shape(rows: int, npr: Array) -> Array[int]:
	var shapes: Variant = _db.balance_value("progression", "map.row_shapes", [])
	var fit: Array = []
	var w: Array = []
	if shapes is Array:
		for s: Variant in shapes:
			if not (s is Dictionary) or not ((s as Dictionary).get("sizes") is Array):
				continue
			var sizes: Array = s["sizes"]
			if sizes.size() != rows:
				continue
			var ok: bool = true
			for v: Variant in sizes:
				ok = ok and int(v) >= int(npr[0]) and int(v) <= int(npr[1])
			if ok:
				fit.append(sizes)
				w.append(float(s.get("weight", 1.0)))
	var out: Array[int] = []
	if fit.is_empty():
		return out
	var i: int = _rng.pick_weighted(&"map", w)
	for v: Variant in fit[maxi(i, 0)]:
		out.append(int(v))
	return out


## The branching lattice between rows [param top] and [param bottom]
## (map-routes.md F1): a non-crossing staircase in which every step advances
## exactly one side, so the pair gets the most edges a non-crossing pair can
## hold (n + m - 1). The m - 1 child steps are spread so that as many
## parents as possible get two ways down; which parent keeps one is drawn.
## Returns false (no edges added) when the fan caps cannot be met.
func _lattice(top: Array, bottom: Array) -> bool:
	var n: int = top.size()
	var m: int = bottom.size()
	var max_fan: int = _db.balance_int("progression", "map.max_fan", 3)
	for attempt: int in 4:
		var extra: Array[int] = lattice_split(n, m, max_fan, _rng)
		if extra.is_empty() and n > 0:
			return false
		var plan: Array = lattice_edges(extra, m)
		var fan_in: Dictionary = {}
		var ok: bool = true
		for e: Variant in plan:
			fan_in[int(e[1])] = int(fan_in.get(int(e[1]), 0)) + 1
			ok = ok and int(fan_in[int(e[1])]) <= max_fan
		if not ok:
			continue
		for e: Variant in plan:
			_link(top[int(e[0])], bottom[int(e[1])])
		return true
	return false


## How many extra children (child steps) each of [param n] parents gets out
## of the [param m] - 1 child steps: everyone gets one while they last
## (chosen at random when there are fewer steps than parents), the rest go to
## random parents below the fan cap. [] when the steps cannot be placed.
static func lattice_split(n: int, m: int, max_fan: int, rng: RngStreams) -> Array[int]:
	var out: Array[int] = []
	out.resize(n)
	out.fill(0)
	var steps: int = m - 1
	var order: Array = []
	for i: int in n:
		order.append(i)
	order = RouteLanes.shuffle(order, rng, &"map")
	for i: int in mini(steps, n):
		out[int(order[i])] = 1
	steps -= mini(steps, n)
	var guard: int = 0
	while steps > 0:
		var room: Array = []
		for i: int in n:
			if out[i] + 1 < max_fan:
				room.append(i)
		if room.is_empty() or guard > 64:
			return [] as Array[int]
		out[int(room[rng.range_int(&"map", 0, room.size() - 1)])] += 1
		steps -= 1
		guard += 1
	return out


## The edges [parent, child] of a single-step staircase where parent i
## takes [param extra][i] child steps before the walk moves to parent i + 1.
static func lattice_edges(extra: Array[int], m: int) -> Array:
	var out: Array = [[0, 0]]
	var j: int = 0
	for i: int in extra.size():
		if i > 0:
			out.append([i, j])
		for k: int in extra[i]:
			j = mini(j + 1, m - 1)
			out.append([i, j])
	return out


func _thin_last_row(nodes: Array) -> void:
	var keep: int = mini(_hearth_keep(), nodes.size())
	var replacement := StringName(_db.balance_string("progression", "map.lanes.fewer_hearths.row7_replacement", "event"))
	var order: Array = RouteLanes.shuffle(range(nodes.size()), _rng, &"map")
	for i: int in range(keep, order.size()):
		var n: MapNode = nodes[int(order[i])]
		n.type = replacement


func _set_fixed(n: MapNode, t: StringName) -> void:
	n.type = t
	_fixed[n.id()] = true


func _staircase(top: Array, bottom: Array) -> void:
	var n: int = top.size()
	var m: int = bottom.size()
	var max_fan: int = _db.balance_int("progression", "map.max_fan", 3)
	var w: Dictionary = _db.balance_value("progression", "map.edge_step_weights", {})
	var step_w: Array = [float(w.get("advance_parent", 1)), float(w.get("advance_child", 1)), float(w.get("advance_both", 1))]
	var i: int = 0
	var j: int = 0
	_link(top[0], bottom[0])
	while i < n - 1 or j < m - 1:
		if i == n - 1:
			j += 1
		elif j == m - 1:
			i += 1
		else:
			var choice: int = _rng.pick_weighted(&"map", step_w)
			if choice == 0 and (bottom[j] as MapNode).parents.size() + 1 > max_fan:
				choice = 2
			elif choice == 1 and (top[i] as MapNode).children.size() + 1 > max_fan:
				choice = 2
			if choice == 0:
				i += 1
			elif choice == 1:
				j += 1
			else:
				i += 1
				j += 1
		_link(top[i], bottom[j])


func _link(a: MapNode, b: MapNode) -> void:
	if not a.children.has(b.index):
		a.children.append(b.index)
	if not b.parents.has(a.index):
		b.parents.append(a.index)


func _draw_type(act: int, entry: Dictionary, row: int, exclude: Array, mults: Dictionary = {}) -> StringName:
	var weights: Dictionary = entry.get("node_weights", {})
	var type_rows: Dictionary = _db.balance_value("progression", "map.type_rows", {})
	var types: Array[StringName] = []
	var w: Array = []
	for t: Variant in weights.keys():
		var tn := StringName(str(t))
		if exclude.has(tn):
			continue
		var rr: Variant = type_rows.get(str(t), null)
		if not (rr is Array) or row < int(rr[0]) or row > int(rr[1]):
			continue
		var wt: float = float(weights[t]) * float(mults.get(tn, 1.0))
		if wt <= 0.0:
			continue
		types.append(tn)
		w.append(wt)
	var pick: int = _rng.pick_weighted(&"map", w)
	return types[pick] if pick >= 0 else MapNode.FIGHT


func _apply_pins(graph: MapGraph, pins: Array[Dictionary]) -> void:
	var rows: int = _content_rows(graph)
	for pin: Dictionary in pins:
		var target: MapNode = _find_pin_target(graph, int(pin["row_min"]), mini(int(pin["row_max"]), rows), rows)
		if target == null:
			push_warning("MapGenerator: no node for Tale pin %s" % pin["event_id"])
			continue
		target.type = MapNode.EVENT
		target.pinned = true
		target.content["event_id"] = pin["event_id"]
		target.content["tale_pin"] = true


func _find_pin_target(graph: MapGraph, row_min: int, row_max: int, rows: int) -> MapNode:
	for wanted: StringName in [MapNode.EVENT, MapNode.FIGHT]:
		for r: int in range(maxi(row_min, 2), row_max + 1):
			for n: MapNode in graph.row_nodes(r):
				if n.type == wanted and not n.pinned and not _fixed.has(n.id()):
					return n
	for wanted: StringName in [MapNode.EVENT, MapNode.FIGHT]:
		for r: int in range(2, rows):
			for n: MapNode in graph.row_nodes(r):
				if n.type == wanted and not n.pinned and not _fixed.has(n.id()):
					return n
	return null


func _repair(graph: MapGraph, act: int, entry: Dictionary, rows: int, mults: Dictionary = {}) -> void:
	var redraws: int = _db.balance_int("progression", "map.repair_redraws", 5)
	for r: int in range(1, rows):
		for n: MapNode in graph.row_nodes(r):
			for c: int in n.children:
				var child: MapNode = graph.node_at(r + 1, c)
				if child.pinned or _fixed.has(child.id()):
					# A locked child (a lane chamber): redraw the free parent instead.
					if n.type == child.type and (n.type == MapNode.ELITE or n.type == MapNode.MERCHANT) \
							and not n.pinned and not _fixed.has(n.id()):
						n.type = _draw_type(act, entry, r, [child.type], mults)
					continue
				if n.type == child.type and (n.type == MapNode.ELITE or n.type == MapNode.MERCHANT):
					var bad_t: StringName = n.type
					var tries: int = 0
					while child.type == bad_t and tries < redraws:
						child.type = _draw_type(act, entry, r + 1, [bad_t], mults)
						tries += 1
					if child.type == bad_t:
						child.type = MapNode.FIGHT
	# Soft rule: a parent with 2+ children of one type redraws one child once.
	for r: int in range(1, rows - 1):
		for n: MapNode in graph.row_nodes(r):
			if n.children.size() < 2:
				continue
			var kids: Array[MapNode] = graph.children_of(n)
			var same: bool = true
			for k: MapNode in kids:
				if k.type != kids[0].type:
					same = false
			if not same:
				continue
			var free: Array[MapNode] = []
			for k: MapNode in kids:
				if not k.pinned and not _fixed.has(k.id()):
					free.append(k)
			if free.is_empty():
				continue
			var k: MapNode = free[_rng.range_int(&"map", 0, free.size() - 1)]
			k.type = _draw_type(act, entry, k.row, [kids[0].type], mults)


func _fallback(act: int, _entry: Dictionary) -> MapGraph:
	_fixed.clear()
	var graph := MapGraph.new()
	graph.act = act
	var template: Array = _db.balance_value("progression", "map.fallback_rows", [])
	for r: int in template.size():
		var row: Array = []
		for i: int in (template[r] as Array).size():
			var n := MapNode.new(act, r + 1, i)
			n.type = StringName(str(template[r][i]))
			row.append(n)
			if r == 0 or r == template.size() - 1:
				_fixed[n.id()] = true
		graph.rows.append(row)
	for r: int in range(1, template.size()):
		var top: Array = graph.row_nodes(r)
		var bottom: Array = graph.row_nodes(r + 1)
		for a: MapNode in top:
			for d: int in [0, 1]:
				var j: int = mini(a.index + d, bottom.size() - 1)
				_link(a, bottom[j])
		for b: MapNode in bottom:
			if b.parents.is_empty():
				_link(top[mini(b.index, top.size() - 1)], b)
	var boss := MapNode.new(act, template.size() + 1, 0)
	boss.type = MapNode.BOSS
	graph.rows.append([boss])
	for n: MapNode in graph.row_nodes(template.size()):
		n.children = [0]
		boss.parents.append(n.index)
	for n: MapNode in graph.all_nodes():
		n.children.sort()
		n.parents.sort()
	return graph


func _apply_overrides(graph: MapGraph, act: int, entry: Dictionary, tale: Dictionary, final_hand: bool) -> void:
	var boss: MapNode = graph.boss()
	var default_boss: String = str(entry.get("default_boss_id", ""))
	var overrides: Dictionary = tale.get("boss_overrides", {})
	var boss_id: String = str(overrides.get(str(act), overrides.get("act%d" % act, overrides.get(default_boss, default_boss))))
	# A Tale's planned boss (The Rat King, The Lantern-Keeper) when it exists.
	var planned: Variant = tale.get("planned_boss_overrides", {})
	if boss_id == default_boss and planned is Dictionary:
		var p: String = str(planned.get("act%d" % act, planned.get(str(act), "")))
		if p != "" and _db.has_entry(&"enemies", p):
			boss_id = p
	boss.content["boss_id"] = boss_id
	for e: Variant in tale.get("run_effects", []):
		if e is Dictionary and str(e.get("type", "")) == "map_swap_treasure" and int(e.get("act", 0)) == act:
			for n: MapNode in graph.row_nodes(int(e.get("row", 0))):
				if n.type == MapNode.TREASURE:
					n.type = MapNode.EVENT
					n.pinned = true
					n.content["event_id"] = str(e["event_id"])
					n.content["tale_pin"] = true
					break
	if final_hand and act == 3:
		var fin := MapNode.new(act, boss.row + 1, 0)
		fin.type = MapNode.FINAL
		fin.content["boss_id"] = _db.balance_string("progression", "final_hand_boss_id", "")
		boss.children = [0]
		fin.parents = [0]
		graph.rows.append([fin])


## Veteran Nights on the boss node (veterans-and-classes.md rules 4 and 5):
## with no Tale boss for the act, the boss is drawn from
## balance.veteran.boss_pools; then boss_form_chance rolls one of its forms
## into [code]content["boss_form"][/code]. Draws come from a private stream
## seeded from (map_seed, act, "veteran"), so the layout and the rooms of
## the map are the same as on any other night.
func apply_veteran(graph: MapGraph, map_seed: int, act: int, entry: Dictionary, tale: Dictionary) -> void:
	var boss: MapNode = graph.boss()
	if boss == null:
		return
	var rng := RngStreams.new()
	rng.begin_run(StableHash.fnv1a64("%d:act%d:veteran" % [map_seed, act]))
	var default_boss: String = str(entry.get("default_boss_id", ""))
	var boss_id: String = str(boss.content.get("boss_id", default_boss))
	if boss_id == default_boss and not _tale_names_boss(tale, act):
		var pool: Dictionary = VeteranMods.boss_pool(_db, act)
		var i: int = rng.pick_weighted(&"map", pool["weights"])
		if i >= 0:
			boss_id = str(pool["ids"][i])
			boss.content["boss_id"] = boss_id
	var form_id: String = VeteranMods.roll_form(_db, boss_id, rng, &"map")
	if form_id != "":
		boss.content["boss_form"] = form_id


func _tale_names_boss(tale: Dictionary, act: int) -> bool:
	for key: String in ["boss_overrides", "planned_boss_overrides"]:
		var o: Variant = tale.get(key, {})
		if o is Dictionary and ((o as Dictionary).has("act%d" % act) or (o as Dictionary).has(str(act))):
			return true
	return false


func _assign_content(graph: MapGraph, act: int, tale: Dictionary, used_events: Array) -> void:
	var used_rooms: Dictionary = {}
	var used_ev: Dictionary = {}
	for e: Variant in used_events:
		used_ev[str(e)] = true
	var tale_events: Dictionary = _tale_event_ids()
	var tale_id: String = str(tale.get("id", ""))
	for n: MapNode in graph.all_nodes():
		n.content["seed"] = _rng.range_int(&"rooms", 1, 0x7FFFFFFE)
		match n.type:
			MapNode.FIGHT, MapNode.ELITE:
				n.content["room_id"] = _pick_room(act, String(n.type), n.row, tale_id, used_rooms)
			MapNode.BOSS, MapNode.FINAL:
				n.content["room_id"] = _pick_room(act, "boss", n.row, tale_id, used_rooms)
			MapNode.EVENT:
				if not n.content.has("event_id"):
					n.content["event_id"] = _pick_event(act, tale_events, used_ev)
				used_ev[str(n.content["event_id"])] = true
			MapNode.TREASURE:
				n.content["loot_seed"] = _rng.range_int(&"loot", 1, 0x7FFFFFFE)


## Picks a room with the gameplay RoomPicker (row-aware weights) when that
## module is present, drawing from this map's private rooms stream so the map
## stays deterministic; otherwise a plain weighted pick of the act's rooms.
func _pick_room(act: int, kind: String, row: int, tale_id: String, used: Dictionary) -> String:
	if ResourceLoader.exists(ROOM_PICKER_PATH):
		var picker_script: Script = load(ROOM_PICKER_PATH) as Script
		if picker_script != null:
			var picker: Object = picker_script.new(_db, _rng)
			var picked: String = str(picker.call(&"pick", act, kind, row, used.keys(), tale_id))
			if picked != "":
				used[picked] = true
			return picked
	var candidates: Array[Dictionary] = []
	for r: Dictionary in _db.pool(&"rooms"):
		if int(r.get("act", 0)) != act or str(r.get("kind", "")) != kind:
			continue
		var rt: String = str(r.get("tale_id", ""))
		if rt != "" and rt != tale_id:
			continue
		candidates.append(r)
	if candidates.is_empty():
		return ""
	var fresh: Array[Dictionary] = []
	for r: Dictionary in candidates:
		if not used.has(str(r["id"])):
			fresh.append(r)
	if fresh.is_empty():
		fresh = candidates
	var w: Array = []
	for r: Dictionary in fresh:
		w.append(float(r.get("weight", 1.0)))
	var pick: int = _rng.pick_weighted(&"rooms", w)
	if pick < 0:
		return ""
	var id: String = str(fresh[pick]["id"])
	used[id] = true
	return id


func _pick_event(act: int, tale_events: Dictionary, used: Dictionary) -> String:
	var lookup: Callable = _flag_lookup if _flag_lookup.is_valid() else func(_f: String) -> Variant: return null
	var cond := ConditionEvaluator.new(lookup)
	var candidates: Array[Dictionary] = []
	for e: Dictionary in _db.pool(&"events"):
		var id: String = str(e["id"])
		if tale_events.has(id) or used.has(id) or not (e.get("acts", []) as Array).has(act):
			continue
		if float(e.get("weight", 0.0)) <= 0.0:
			continue
		if not (e.get("requires", []) as Array).is_empty() and (not _flag_lookup.is_valid() or not cond.evaluate_all(e["requires"])):
			continue
		candidates.append(e)
	if candidates.is_empty():
		return ""
	var w: Array = []
	for e: Dictionary in candidates:
		w.append(float(e["weight"]))
	var pick: int = _rng.pick_weighted(&"events", w)
	return str(candidates[pick]["id"]) if pick >= 0 else ""


func _tale_event_ids() -> Dictionary:
	var out: Dictionary = {}
	for t: Dictionary in _db.entries(&"tales"):
		for id: Variant in t.get("extra_event_ids", []):
			out[str(id)] = true
		for e: Variant in t.get("run_effects", []):
			if e is Dictionary and e.has("event_id"):
				out[str(e["event_id"])] = true
		var planned: Variant = t.get("planned_events", {})
		if planned is Dictionary:
			for id: Variant in planned:
				out[str(id)] = true
	return out


func _layout(graph: MapGraph) -> void:
	var row_px: float = _db.balance_float("progression", "map.row_spacing_px", 58.0)
	var node_px: float = _db.balance_float("progression", "map.node_spacing_px", 104.0)
	var jitter: Array = _db.balance_value("progression", "map.jitter_px", [0, 0])
	var jx: int = int(jitter[0]) if jitter.size() > 0 else 0
	var jy: int = int(jitter[1]) if jitter.size() > 1 else 0
	var rows: int = _content_rows(graph)
	for n: MapNode in graph.all_nodes():
		var count: int = graph.row_nodes(n.row).size()
		var x: float = (float(n.index) - float(count - 1) / 2.0) * node_px
		var y: float = -float(n.row - 1) * row_px
		if n.row <= rows:
			x += float(_rng.range_int(&"map", -jx, jx))
			y += float(_rng.range_int(&"map", -jy, jy))
		else:
			y -= row_px * 0.25
		n.pos = Vector2(x, y)
	graph.size = Vector2(node_px * 4.0, row_px * float(graph.row_count()))
