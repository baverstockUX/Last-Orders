class_name ChamberArt
extends RefCounted
## What each cutaway chamber shows (run-map.md "Presentation"): a little room
## in cross-section whose hand-made prop (assets/art/map/, see [MapArt])
## tells its type at a glance: crossed blades over a scuffed floor (Fight), an
## iron-banded door with a horned skull and the gold elite rim (Elite), a
## lantern burning with a strange "?" (Event), a lit market stall (Merchant),
## a campfire and bedroll (Hearth), a banded chest (Treasure), a great sealed
## door under the act's emblem (Boss) and a dice-sealed vault door (Final).
##
## Every chamber is in one [enum State]; the state picks the picture
## ([enum MapArt.Look]) and the dressing: a reachable chamber is lit and hangs
## a lantern, the current one is the room just won, a visited one is dimmed
## with a chalk tally, an unreachable one fades to Ash, and an unknown one
## (beyond the lantern) shows only a chalked "?". The state logic is pure and
## unit tested (tests/unit/map/chamber_art_test.gd).
##
## Usage:
## [codeblock]
## var ahead: Dictionary = ChamberArt.descendants(graph, current_id)
## var s: ChamberArt.State = ChamberArt.state_of(node, tier, cursor.is_reachable(node), ahead.has(node.id()))
## ChamberArt.draw_chamber(self, node.type, base, act, s)
## [/codeblock]

## The look of a chamber on the map.
enum State { UNKNOWN, UNVISITED, REACHABLE, CURRENT, VISITED, UNREACHABLE }

## Flavour lines (side card), one per type.
const FLAVOUR: Dictionary = {
	&"fight": "Something growls in the dark. Steel settles it.",
	&"elite": "An iron-banded door. Something waits behind it.",
	&"event": "A strange light, and a choice to make.",
	&"merchant": "A lantern-lit stall. Coin talks, and so does Charm.",
	&"hearth": "A fire someone left burning. Rest a while.",
	&"treasure": "A chest, alone and locked. Too easy?",
	&"boss": "A sealed door. The floor's master waits.",
	&"final": "The Croupier's table. One last hand.",
}


## The state of [param node] for the map: [param tier] from [method
## CutawayCursor.tier], [param reachable] when the hero can go there now,
## [param ahead] when it can still be reached later (a descendant of the
## hero's chamber, see [method descendants]).
static func state_of(node: MapNode, tier: CutawayCursor.Tier, reachable: bool, ahead: bool) -> State:
	match tier:
		CutawayCursor.Tier.CURRENT:
			return State.CURRENT
		CutawayCursor.Tier.VISITED:
			return State.VISITED
		CutawayCursor.Tier.PASSED:
			return State.UNREACHABLE
	if reachable:
		return State.REACHABLE
	if not CutawayCursor.type_known(node, tier):
		return State.UNKNOWN
	return State.UNVISITED if ahead else State.UNREACHABLE


## The picture a chamber in [param state] shows (UNKNOWN shows none).
static func look_of(state: State) -> MapArt.Look:
	match state:
		State.CURRENT, State.VISITED:
			return MapArt.Look.SPENT
		State.UNREACHABLE:
			return MapArt.Look.GHOST
	return MapArt.Look.LIT


## Ids of every node that can still be reached from [param current_id]
## ("" for the landing, from which every node is ahead), the node itself
## excluded. Values are true.
static func descendants(graph: MapGraph, current_id: String) -> Dictionary:
	var out: Dictionary = {}
	var frontier: Array[MapNode] = []
	if current_id == "":
		for n: MapNode in graph.row_nodes(1):
			frontier.append(n)
			out[n.id()] = true
	else:
		var here: MapNode = graph.node(current_id)
		if here == null:
			return out
		frontier.append(here)
	while not frontier.is_empty():
		var n: MapNode = frontier.pop_back()
		for child: MapNode in graph.children_of(n):
			if not out.has(child.id()):
				out[child.id()] = true
				frontier.append(child)
	return out


## Draws the prop of a chamber of [param type] in [param state] standing on
## [param base] (the centre of the floor). Nothing for UNKNOWN.
static func draw_chamber(ci: CanvasItem, type: StringName, base: Vector2, act: int, state: State) -> void:
	if state == State.UNKNOWN:
		return
	MapArt.draw_prop(ci, type, base, act, look_of(state))


## Where the hearth's animated flame stands, for a prop on [param base].
static func fire_point(base: Vector2) -> Vector2:
	return MapArt.prop_origin(base, MapArt.PROP_SIZE) + Vector2(MapArt.HEARTH_FIRE)


## Brazier flame feet of the boss lair on [param base].
static func brazier_points(base: Vector2) -> Array[Vector2]:
	var o: Vector2 = MapArt.prop_origin(base, MapArt.LAIR_SIZE)
	var out: Array[Vector2] = []
	for p: Vector2i in MapArt.LAIR_BRAZIERS:
		out.append(o + Vector2(p))
	return out


## Where the event lantern's glass glows, for a prop on [param base].
static func event_glow_point(base: Vector2) -> Vector2:
	return MapArt.prop_origin(base, MapArt.PROP_SIZE) + Vector2(22, 17)
