class_name CutawayLayout
extends RefCounted
## Lays an act's [MapGraph] out as the cellar cutaway (run-map.md
## "Presentation"): a side-on slice through the earth below the Hollow
## Flagon, with the tavern floor at the top and the act's depth going down.
## Each map node becomes a [CutawayLayout.Chamber] (a cavity cut into the
## rock) and each edge a [CutawayLayout.Passage] (ladder, rope drop, stairs
## or crawl tunnel, chosen by the offset between the two chambers).
##
## Pure presentation: the graph is never changed, and the result is a pure
## function of the graph and [param look_seed], so the same run always
## draws the same cellars. Coordinates are world pixels of the cutaway
## (x 0 to [member width], y 0 at the top of the tavern).
##
## Guarantees (tests/unit/run/cutaway_layout_test.gd): chambers lie inside
## the bounds and never overlap; every passage leaves its parent through the
## floor and enters its child through the ceiling, crosses only the rock
## band between the two rows, never crosses another passage, and has a
## drawable kind. Mouths and hatches keep clear of each chamber's prop (the
## prop has the middle of the floor, the ways in and out use the lanes on
## either side of it) and the hero's stand spot keeps off the floor mouths
## (tests/unit/map/cutaway_lanes_test.gd).
##
## Usage:
## [codeblock]
## var plan := CutawayLayout.new()
## plan.build(graph, run.map_seed ^ run.act)
## var room: CutawayLayout.Chamber = plan.chamber(node.id())
## for p: CutawayLayout.Passage in plan.passages:
##     print(p.from_id, " -> ", p.to_id, " by ", p.kind)
## [/codeblock]

## Id of the landing below the cellar door, where every act starts.
const START_ID: String = "start"

## Passage kinds.
const LADDER: StringName = &"ladder"
const ROPE: StringName = &"rope"
const STAIRS: StringName = &"stairs"
const TUNNEL: StringName = &"tunnel"
const KINDS: Array[StringName] = [LADDER, ROPE, STAIRS, TUNNEL]

## Chamber shapes.
const ARCH: StringName = &"arch"
const VAULT: StringName = &"vault"
const LAIR: StringName = &"lair"
const LANDING: StringName = &"landing"

## Cavity widths per node type (world px): the prop in the middle and a lane
## for the ways in and out on each side of it. Four of the widest still fit
## a row of the 466 px view.
const WIDTHS: Dictionary = {
	&"fight": 96.0, &"elite": 96.0, &"event": 96.0, &"merchant": 98.0,
	&"hearth": 96.0, &"treasure": 96.0, &"boss": 228.0, &"final": 132.0,
}
## Prop widths (world px): the MapArt cells, 44 px for an ordinary chamber,
## the 128 px lair and the 64 px Final Hand vault. The landing has none.
const PROP_W: float = 44.0
const PROP_WIDTHS: Dictionary = {&"boss": 128.0, &"final": 64.0}
## Minimum distance between two mouth (or two hatch) centres on one floor
## (or ceiling): a 12 px bore and a column of rock.
const MOUTH_PITCH: float = 14.0
## Half the width of the hero's body on the map (the 1x map figure), and how
## far the hero's stand spot keeps from a floor mouth's centre.
const HERO_HALF: float = 8.0
const STAND_CLEAR: float = 12.0
## How far the stand spot keeps from a ceiling hatch's centre when it can
## (half the figure plus half a ladder and a pixel).
const LADDER_CLEAR: float = 14.0
## Room the hero leaves between himself and the prop for the lantern he
## holds out on his leading side.
const LANTERN_ROOM: float = 3.0
## The landing's crate stack (x from the room's left) and cask (x from its
## right), drawn by CutawayTerrain; mouths keep clear of them.
const LANDING_CRATES := Vector2(15.0, 31.0)
const LANDING_CASK := Vector2(-29.0, -11.0)

## World width (the map view's width).
var width: float = 468.0
## Left strip kept clear for the depth gauge.
var left_gutter: float = 30.0
## Right margin kept clear of chambers.
var right_margin: float = 12.0
## Top of the row 1 chambers.
var top_y: float = 180.0
## Vertical distance between rows: 48 px of rock between two rows, so a
## crawl tunnel that passes beside a neighbouring chamber clears it.
var row_pitch: float = 98.0
## Height of an ordinary chamber cavity.
var chamber_h: float = 50.0
## Preferred horizontal distance between chamber centres (rows of four
## pack tighter, down to [member min_gap] of rock).
var column_spacing: float = 128.0
## Deterministic jitter (world px) that keeps the cellars from looking gridded.
var jitter_x: float = 6.0
var jitter_y: float = 6.0
## Minimum rock between two chambers of a row.
var min_gap: float = 10.0
## Width of a vertical shaft (ladders and rope drops).
var shaft_w: float = 12.0
## Mouths closer than this horizontally are joined by a vertical shaft.
var snap_px: float = 10.0
## A vertical drop with more rock than this between the rooms takes a rope.
var rope_gap: float = 52.0
## A sloping passage flatter than this (dx / dy) is a crawl tunnel.
var tunnel_ratio: float = 1.7
## Distance from a floor mouth's centre to a prop or a side wall: the
## mouth's timber frame is 18 px wide.
var mouth_clear: float = 9.0
var floor_wall: float = 10.0
## Distance from a ceiling hatch's centre to a prop: the ladder or the rope
## coil that hangs from it to the floor is up to 14 px wide. Hatches keep
## [member ceiling_wall] from the side walls, clear of the vault corners.
var hatch_clear: float = 7.0
var ceiling_wall: float = 12.0
## Furthest a prop slides off the chamber's centre to give one lane room
## for a second mouth (three ways out, or three ways in).
var prop_slide: float = 8.0
## Extra rock above the boss lair and below it before the Final Hand.
var boss_drop: float = 22.0
var boss_h: float = 86.0
var final_h: float = 70.0
## Rock left below the deepest chamber.
var bottom_margin: float = 56.0

## Chambers by id ([constant START_ID] for the landing).
var chambers: Dictionary = {}
## Every passage, sorted by parent row then left to right.
var passages: Array[Passage] = []
## Total size of the cutaway in world px.
var world_size: Vector2 = Vector2.ZERO


## One cavity cut into the rock.
class Chamber:
	extends RefCounted
	## Node id, or [constant CutawayLayout.START_ID].
	var id: String = ""
	## The node, or null for the landing.
	var node: MapNode = null
	## Map row (0 for the landing).
	var row: int = 0
	## The air space of the chamber; the floor is its bottom edge.
	var rect: Rect2 = Rect2()
	## One of ARCH, VAULT, LAIR, LANDING.
	var shape: StringName = &"arch"
	## A small per-chamber number for decoration choices.
	var look: int = 0
	## Centre x of the prop standing on the floor (whole pixels).
	var prop_x: float = 0.0
	## Width of the prop (0 for the landing, which has none in the middle).
	var prop_w: float = 0.0
	## x of the hero's stand spot, chosen once the floor mouths are placed
	## (negative until then).
	var stand_x: float = -1.0

	## Centre of the cavity.
	func centre() -> Vector2:
		return rect.get_center()

	## The floor line's y.
	func floor_y() -> float:
		return rect.end.y

	## Left and right x of the prop's cell (x and y of the result).
	func prop_span() -> Vector2:
		return Vector2(prop_x - prop_w * 0.5, prop_x + prop_w * 0.5)

	## Where the prop stands: the middle of its foot, on the floor.
	func prop_base() -> Vector2:
		return Vector2(prop_x, rect.end.y - 4.0)

	## Where the hero waits in this chamber (feet on the floor), beside the
	## prop and off the floor mouths.
	func stand() -> Vector2:
		var x: float = stand_x if stand_x >= 0.0 else rect.get_center().x - rect.size.x * 0.3
		return Vector2(roundf(x), rect.end.y - 4.0)


## One physical connection between a parent chamber and a child below it.
class Passage:
	extends RefCounted
	var from_id: String = ""
	var to_id: String = ""
	## One of [constant CutawayLayout.KINDS].
	var kind: StringName = &"ladder"
	## Mouth in the parent's floor.
	var a: Vector2 = Vector2.ZERO
	## Mouth in the child's ceiling.
	var b: Vector2 = Vector2.ZERO
	## Width of the bore (vertical shafts) or its height (sloping passages).
	var bore: float = 12.0

	## True for ladders and rope drops.
	func is_vertical() -> bool:
		return kind == CutawayLayout.LADDER or kind == CutawayLayout.ROPE

	## Centre line from the parent's floor to the child's ceiling.
	func points() -> PackedVector2Array:
		return PackedVector2Array([a, b])


## Builds the cutaway of [param graph]. [param look_seed] varies only the
## look (jitter, shapes), never the graph.
func build(graph: MapGraph, look_seed: int) -> void:
	chambers.clear()
	passages.clear()
	var lo: float = left_gutter
	var hi: float = width - right_margin
	var mid: float = (lo + hi) * 0.5
	# The landing below the cellar door.
	var start := Chamber.new()
	start.id = START_ID
	start.shape = LANDING
	start.rect = Rect2(roundf(mid - 120.0), top_y - row_pitch + 14.0, 240.0, 36.0)
	start.prop_x = roundf(start.centre().x)
	chambers[START_ID] = start
	var bottom: float = start.rect.end.y
	var boss_top: float = 0.0
	for r: int in range(1, graph.row_count() + 1):
		var nodes: Array = graph.row_nodes(r)
		if nodes.is_empty():
			continue
		var first: MapNode = nodes[0]
		var big: bool = first.type == MapNode.BOSS or first.type == MapNode.FINAL
		if big:
			var rc := Chamber.new()
			rc.node = first
			rc.id = first.id()
			rc.row = r
			rc.look = _hash(look_seed, rc.id)
			var w: float = minf(float(WIDTHS.get(first.type, 200.0)), hi - lo)
			var h: float = boss_h if first.type == MapNode.BOSS else final_h
			var y: float = (bottom + row_pitch - chamber_h + boss_drop) if boss_top == 0.0 else bottom + row_pitch - chamber_h + 6.0
			if first.type == MapNode.BOSS:
				boss_top = y
			rc.rect = Rect2(roundf(mid - w * 0.5), roundf(y), w, h)
			rc.shape = LAIR if first.type == MapNode.BOSS else VAULT
			rc.prop_x = roundf(rc.centre().x)
			rc.prop_w = float(PROP_WIDTHS.get(first.type, PROP_W))
			chambers[rc.id] = rc
			bottom = rc.rect.end.y
			continue
		_place_row(nodes, r, look_seed, lo, hi, mid)
		for n: MapNode in nodes:
			bottom = maxf(bottom, (chambers[n.id()] as Chamber).rect.end.y)
	world_size = Vector2(width, ceilf(bottom + bottom_margin))
	_build_passages(graph)


## The chamber of [param id], or null.
func chamber(id: String) -> Chamber:
	return chambers.get(id) as Chamber


## The landing below the cellar door.
func start_chamber() -> Chamber:
	return chambers[START_ID] as Chamber


## Passages leaving [param from_id].
func passages_from(from_id: String) -> Array[Passage]:
	var out: Array[Passage] = []
	for p: Passage in passages:
		if p.from_id == from_id:
			out.append(p)
	return out


## The passage from [param from_id] to [param to_id], or null.
func passage(from_id: String, to_id: String) -> Passage:
	for p: Passage in passages:
		if p.from_id == from_id and p.to_id == to_id:
			return p
	return null


## The hero's route from the stand spot of [param from_id] to the stand
## spot of [param to_id]: across the floor to the mouth, down the passage,
## through the ceiling hatch to the floor, then to the new stand spot.
## Empty when no passage joins them.
func walk_path(from_id: String, to_id: String) -> PackedVector2Array:
	var p: Passage = passage(from_id, to_id)
	var src: Chamber = chamber(from_id)
	var dst: Chamber = chamber(to_id)
	if p == null or src == null or dst == null:
		return PackedVector2Array()
	var feet_a: float = src.floor_y() - 4.0
	var feet_b: float = dst.floor_y() - 4.0
	var out := PackedVector2Array([src.stand(), Vector2(p.a.x, feet_a), Vector2(p.a.x, p.a.y + 6.0)])
	out.append(Vector2(p.b.x, p.b.y + 6.0))
	out.append(Vector2(p.b.x, feet_b))
	out.append(dst.stand())
	return out


# --- Placement ---------------------------------------------------------------

func _place_row(nodes: Array, r: int, look_seed: int, lo: float, hi: float, mid: float) -> void:
	var n: int = nodes.size()
	var max_w: float = 0.0
	for node: MapNode in nodes:
		max_w = maxf(max_w, float(WIDTHS.get(node.type, 80.0)))
	var spacing: float = column_spacing
	if n > 1:
		spacing = minf(column_spacing, (hi - lo - max_w - 2.0 * jitter_x) / float(n - 1))
	var row_top: float = top_y + float(r - 1) * row_pitch
	var placed: Array[Chamber] = []
	for i: int in n:
		var node: MapNode = nodes[i]
		var c := Chamber.new()
		c.node = node
		c.id = node.id()
		c.row = r
		c.look = _hash(look_seed, c.id)
		var w: float = float(WIDTHS.get(node.type, 80.0))
		var jx: float = _unit(c.look, 0) * jitter_x
		var jy: float = _unit(c.look, 1) * jitter_y
		var cx: float = mid + (float(i) - float(n - 1) * 0.5) * spacing + jx
		c.rect = Rect2(roundf(cx - w * 0.5), roundf(row_top + jy), w, chamber_h)
		c.shape = ARCH if posmod(c.look >> 8, 3) != 0 else VAULT
		placed.append(c)
	# Keep rock between neighbours, then pull the row back inside the bounds.
	for i: int in range(1, placed.size()):
		var prev: Rect2 = placed[i - 1].rect
		var cur: Rect2 = placed[i].rect
		if cur.position.x < prev.end.x + min_gap:
			placed[i].rect.position.x = prev.end.x + min_gap
	var over: float = placed[placed.size() - 1].rect.end.x - hi
	if over > 0.0:
		for c: Chamber in placed:
			c.rect.position.x -= over
	var under: float = lo - placed[0].rect.position.x
	if under > 0.0:
		for c: Chamber in placed:
			c.rect.position.x += under
	for c: Chamber in placed:
		c.prop_x = roundf(c.centre().x)
		c.prop_w = PROP_W
		chambers[c.id] = c


# --- Passages ----------------------------------------------------------------

func _build_passages(graph: MapGraph) -> void:
	# Mouths: each parent's floor gets one slot per child (left to right),
	# each child's ceiling one slot per parent. Slots lie in the lanes beside
	# the prop, are disjoint and ordered, and edges never cross in index
	# order, so no two straight passages can cross.
	var edges: Array[Array] = []  # [parent_id, child_id]
	for n: MapNode in graph.row_nodes(1):
		edges.append([START_ID, n.id()])
	for n: MapNode in graph.all_nodes():
		for child: MapNode in graph.children_of(n):
			edges.append([n.id(), child.id()])
	var outs: Dictionary = {}
	var ins: Dictionary = {}
	for e: Array in edges:
		if not outs.has(e[0]):
			outs[e[0]] = []
		(outs[e[0]] as Array).append(e[1])
		if not ins.has(e[1]):
			ins[e[1]] = []
		(ins[e[1]] as Array).append(e[0])
	for k: Variant in outs:
		(outs[k] as Array).sort_custom(func(x: String, y: String) -> bool: return chamber(x).centre().x < chamber(y).centre().x)
	for k: Variant in ins:
		(ins[k] as Array).sort_custom(func(x: String, y: String) -> bool: return chamber(x).centre().x < chamber(y).centre().x)
	var floor_slots: Dictionary = {}
	var ceiling_slots: Dictionary = {}
	for id: Variant in chambers:
		var c: Chamber = chambers[id]
		var down: Array[float] = _wanted(outs.get(id, []))
		var up: Array[float] = _wanted(ins.get(id, []))
		_slide_prop(c, down, up)
		floor_slots[id] = _slots(c, true, down)
		ceiling_slots[id] = _slots(c, false, up)
	var floor_mouths: Dictionary = {}
	var hatches: Dictionary = {}
	for e: Array in edges:
		var pa: Chamber = chamber(e[0])
		var ch: Chamber = chamber(e[1])
		if pa == null or ch == null:
			continue
		var i: int = (outs[e[0]] as Array).find(e[1])
		var j: int = (ins[e[1]] as Array).find(e[0])
		var po: Vector2 = (floor_slots[e[0]] as Array)[i]
		var ci: Vector2 = (ceiling_slots[e[1]] as Array)[j]
		var p := Passage.new()
		p.from_id = e[0]
		p.to_id = e[1]
		var top: float = pa.floor_y()
		var bot: float = ch.rect.position.y
		var gap: float = bot - top
		var lo_x: float = maxf(po.x, ci.x)
		var hi_x: float = minf(po.y, ci.y)
		var x: float = roundf((lo_x + hi_x) * 0.5)
		var vertical: bool = hi_x >= lo_x
		if not vertical and lo_x - hi_x <= snap_px:
			# Mouths that nearly line up (a stair could not show a step that
			# small) share one shaft, when it still keeps clear of the props
			# and of the neighbouring mouths.
			vertical = _fits(pa, true, floor_slots[e[0]], i, x) and _fits(ch, false, ceiling_slots[e[1]], j, x)
		if vertical:
			p.a = Vector2(x, top)
			p.b = Vector2(x, bot)
			p.kind = ROPE if gap > rope_gap else LADDER
			p.bore = shaft_w if p.kind == LADDER else shaft_w - 2.0
		else:
			var ends: Vector2 = _sloped_ends(pa, ch, po, ci)
			p.a = Vector2(ends.x, top)
			p.b = Vector2(ends.y, bot)
			var dx: float = absf(p.b.x - p.a.x)
			p.kind = TUNNEL if dx > gap * tunnel_ratio else STAIRS
			p.bore = 14.0 if p.kind == STAIRS else 11.0
		passages.append(p)
		if not floor_mouths.has(e[0]):
			floor_mouths[e[0]] = []
		(floor_mouths[e[0]] as Array).append(p.a.x)
		if not hatches.has(e[1]):
			hatches[e[1]] = []
		(hatches[e[1]] as Array).append(p.b.x)
	for id: Variant in chambers:
		var c: Chamber = chambers[id]
		c.stand_x = _stand_spot(c, floor_mouths.get(id, []), hatches.get(id, []))


## The mouth and hatch x (x and y of the result) of a sloped passage from
## slot [param po] of [param pa]'s floor to slot [param ci] of [param ch]'s
## ceiling: the nearest ends of the two slots, unless another chamber sits
## so close to that line that the bore would cut it; then the pair of slot
## points that keeps the most rock between the bore and every other chamber.
func _sloped_ends(pa: Chamber, ch: Chamber, po: Vector2, ci: Vector2) -> Vector2:
	var left: bool = ci.y < po.x
	var best := Vector2(po.x if left else po.y, ci.y if left else ci.x)
	var best_room: float = _bore_room(pa, ch, best)
	if best_room >= 2.0:
		return best
	for ax: float in [po.x, roundf((po.x + po.y) * 0.5), po.y]:
		for bx: float in [ci.x, roundf((ci.x + ci.y) * 0.5), ci.y]:
			if absf(bx - ax) < 1.0:
				continue
			var room: float = _bore_room(pa, ch, Vector2(ax, bx))
			if room > best_room + 0.01:
				best_room = room
				best = Vector2(ax, bx)
	return best


## The least distance between a sloped bore from [param pa]'s floor at x
## [param ends].x to [param ch]'s ceiling at x [param ends].y and any other
## chamber, less half the bore (negative when the bore would cut one).
func _bore_room(pa: Chamber, ch: Chamber, ends: Vector2) -> float:
	var a := Vector2(ends.x, pa.floor_y())
	var b := Vector2(ends.y, ch.rect.position.y)
	var room: float = INF
	for c: Chamber in chambers.values():
		if c == pa or c == ch:
			continue
		if c.rect.end.y < a.y - 16.0 or c.rect.position.y > b.y + 16.0:
			continue
		for i: int in range(1, 40):
			var q: Vector2 = a.lerp(b, float(i) / 40.0)
			var dx: float = maxf(c.rect.position.x - q.x, q.x - c.rect.end.x)
			var dy: float = maxf(c.rect.position.y - q.y, q.y - c.rect.end.y)
			room = minf(room, maxf(dx, dy) - 7.0)
	return room


## The x each passage of a sorted list of ids would like to reach: the
## centre of the chamber at its other end.
func _wanted(ids: Array) -> Array[float]:
	var out: Array[float] = []
	for id: String in ids:
		out.append(chamber(id).centre().x)
	return out


## The things standing on [param c]'s floor that mouths keep clear of, as
## x ranges: the prop, and on the landing the crates, the ladder foot from
## the cellar door and the cask (CutawayTerrain draws them there).
func keep_outs(c: Chamber) -> Array[Vector2]:
	var out: Array[Vector2] = []
	if c.prop_w > 0.0:
		out.append(c.prop_span())
	if c.shape == LANDING:
		var x: float = c.rect.position.x
		var mid: float = roundf(c.centre().x)
		out.append(Vector2(x + LANDING_CRATES.x, x + LANDING_CRATES.y))
		out.append(Vector2(mid - 7.0, mid + 7.0))
		out.append(Vector2(c.rect.end.x + LANDING_CASK.x, c.rect.end.x + LANDING_CASK.y))
	out.sort_custom(func(u: Vector2, v: Vector2) -> bool: return u.x < v.x)
	return out


## The stretches [lo, hi] (x and y) of [param c]'s floor ([param on_floor])
## or ceiling where a mouth or hatch centre may go, left to right: clear of
## the walls and of every [method keep_outs] range.
func lanes(c: Chamber, on_floor: bool) -> Array[Vector2]:
	var lo: float = c.rect.position.x + (floor_wall if on_floor else ceiling_wall)
	var hi: float = c.rect.end.x - (floor_wall if on_floor else ceiling_wall)
	if c.shape == LAIR or c.shape == LANDING:
		# Big rooms keep their mouths over the open floor, clear of the walls.
		lo += 6.0
		hi -= 6.0
	var clear: float = mouth_clear if on_floor else hatch_clear
	var out: Array[Vector2] = []
	var x: float = lo
	for k: Vector2 in keep_outs(c):
		if k.x - clear >= x:
			out.append(Vector2(x, minf(k.x - clear, hi)))
		x = maxf(x, k.y + clear)
	if hi >= x:
		out.append(Vector2(x, hi))
	return out


## How many mouths a lane [lo, hi] can hold [constant MOUTH_PITCH] apart.
static func lane_capacity(lane: Vector2) -> int:
	return floori((lane.y - lane.x) / MOUTH_PITCH) + 1 if lane.y >= lane.x else 0


## Slides an ordinary chamber's prop off centre when one lane must hold two
## mouths (or hatches), by the least that makes room for both lists.
func _slide_prop(c: Chamber, down: Array[float], up: Array[float]) -> void:
	if c.node == null or c.shape == LAIR or c.node.type == MapNode.FINAL:
		return
	var home: float = c.prop_x
	var best: float = INF
	var best_x: float = home
	for k: int in range(0, int(prop_slide) * 2 + 1):
		# 0, +1, -1, +2, -2, ...
		var s: float = ceilf(float(k) * 0.5) * (1.0 if k % 2 == 1 else -1.0)
		c.prop_x = home + s
		var cost: float = _assign_cost(lanes(c, true), down) + _assign_cost(lanes(c, false), up)
		if cost < INF:
			cost += absf(s) * 10.0
			if cost < best:
				best = cost
				best_x = c.prop_x
	c.prop_x = best_x


## The cheapest ordered assignment of mouths wanting [param wanted] x to
## [param lanes] ([method _assign]), as its cost; INF when they do not fit.
func _assign_cost(lane_list: Array[Vector2], wanted: Array[float]) -> float:
	var a: Array[int] = _assign(lane_list, wanted)
	if a.size() != wanted.size():
		return INF
	var cost: float = 0.0
	for i: int in a.size():
		cost += _lane_distance(lane_list[a[i]], wanted[i])
	return cost


## Lane index per mouth: non-decreasing left to right, no lane over its
## capacity, and the least total distance from each mouth's lane to the x it
## wants. Empty when the mouths do not fit.
func _assign(lane_list: Array[Vector2], wanted: Array[float]) -> Array[int]:
	var best: Array[int] = []
	var best_cost: float = INF
	var n: int = wanted.size()
	var m: int = lane_list.size()
	if n == 0:
		return best
	if m == 0:
		return best
	# Enumerate the non-decreasing sequences of lane indices (at most 4
	# mouths over at most 4 lanes, so a few dozen at most).
	var seq: Array[int] = []
	seq.resize(n)
	seq.fill(0)
	while true:
		var counts: Array[int] = []
		counts.resize(m)
		counts.fill(0)
		var ok: bool = true
		var cost: float = 0.0
		for i: int in n:
			counts[seq[i]] += 1
			if counts[seq[i]] > lane_capacity(lane_list[seq[i]]):
				ok = false
				break
			cost += _lane_distance(lane_list[seq[i]], wanted[i])
		if ok and cost < best_cost - 0.001:
			best_cost = cost
			best = seq.duplicate()
		# Next non-decreasing sequence.
		var k: int = n - 1
		while k >= 0 and seq[k] == m - 1:
			k -= 1
		if k < 0:
			break
		seq[k] += 1
		for t: int in range(k + 1, n):
			seq[t] = seq[k]
	return best


static func _lane_distance(lane: Vector2, x: float) -> float:
	return maxf(0.0, maxf(lane.x - x, x - lane.y))


## The mouth slots of [param c]'s floor ([param on_floor]) or ceiling for
## mouths wanting [param wanted] x, left to right: each an x range [lo, hi]
## on whole pixels, at least [constant MOUTH_PITCH] from the next. When the
## lanes cannot hold them all (a very busy room) the slots share the whole
## floor as before the lanes, prop or not.
func _slots(c: Chamber, on_floor: bool, wanted: Array[float]) -> Array[Vector2]:
	var out: Array[Vector2] = []
	var n: int = wanted.size()
	if n == 0:
		return out
	var lane_list: Array[Vector2] = lanes(c, on_floor)
	var a: Array[int] = _assign(lane_list, wanted)
	if a.size() != n:
		var wall: float = floor_wall if on_floor else ceiling_wall
		var lo: float = c.rect.position.x + wall
		var per: float = floorf((c.rect.size.x - wall * 2.0 + MOUTH_PITCH) / float(n))
		for k: int in n:
			out.append(Vector2(lo + per * float(k), lo + per * float(k + 1) - MOUTH_PITCH))
		return out
	var i: int = 0
	while i < n:
		var lane: Vector2 = lane_list[a[i]]
		var count: int = 0
		while i + count < n and a[i + count] == a[i]:
			count += 1
		var free: int = int(lane.y - lane.x) - int(MOUTH_PITCH) * (count - 1)
		for k: int in count:
			var s0: float = lane.x + MOUTH_PITCH * float(k) + floorf(float(free * k) / float(count))
			var s1: float = lane.x + MOUTH_PITCH * float(k) + floorf(float(free * (k + 1)) / float(count))
			out.append(Vector2(s0, s1))
		i += count
	return out


## True when a shaft at [param x] for slot [param i] of [param slots] keeps
## inside one of [param c]'s lanes and [constant MOUTH_PITCH] from the
## neighbouring slots.
func _fits(c: Chamber, on_floor: bool, slots: Array, i: int, x: float) -> bool:
	var inside: bool = false
	for lane: Vector2 in lanes(c, on_floor):
		if x >= lane.x and x <= lane.y:
			inside = true
	if not inside:
		return false
	if i > 0 and x - (slots[i - 1] as Vector2).y < MOUTH_PITCH:
		return false
	if i < slots.size() - 1 and (slots[i + 1] as Vector2).x - x < MOUTH_PITCH:
		return false
	return true


## The hero's stand spot in [param c]: off the floor [param mouths] (x
## centres), then off the ladders and ropes that come down from the ceiling
## [param hatches] (a figure in front of oak rails of his own hue loses his
## outline), then as little in front of the prop as the floor allows, then
## as near the spot just left of the prop as possible.
func _stand_spot(c: Chamber, mouths: Array, hatches: Array = []) -> float:
	var lo: int = int(c.rect.position.x + HERO_HALF + 4.0)
	var hi: int = int(c.rect.end.x - HERO_HALF - 4.0)
	var keep: Array[Vector2] = keep_outs(c)
	var want: float = c.prop_span().x - HERO_HALF - LANTERN_ROOM if c.prop_w > 0.0 else c.centre().x - c.rect.size.x * 0.3
	var best: float = INF
	var best_x: float = want
	for xi: int in range(lo, hi + 1):
		var x: float = float(xi)
		var cost: float = absf(x - want) * 0.25
		for m: Variant in mouths:
			var d: float = absf(x - float(m))
			if d < mouth_clear:
				cost += 1000.0
			elif d < STAND_CLEAR:
				cost += 20.0
		for h: Variant in hatches:
			if absf(x - float(h)) < LADDER_CLEAR:
				cost += 40.0
		for k: Vector2 in keep:
			cost += maxf(0.0, minf(x + HERO_HALF, k.y) - maxf(x - HERO_HALF, k.x)) * 4.0
		if cost < best:
			best = cost
			best_x = x
	return best_x


static func _hash(look_seed: int, id: String) -> int:
	return StableHash.fnv1a64("%d:cut:%s" % [look_seed, id])


## A value in [-1, 1] from bits of [param h] (channel picks the bits).
static func _unit(h: int, channel: int) -> float:
	var bits: int = posmod(h >> (channel * 12), 4096)
	return float(bits) / 2047.5 - 1.0
