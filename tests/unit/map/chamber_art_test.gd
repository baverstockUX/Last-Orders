extends GdUnitTestSuite
## ChamberArt (run-map.md "Presentation"): the state each chamber shows on the
## cellar cutaway, the picture each state draws, and which chambers are still
## ahead of the hero.


func _graph() -> MapGraph:
	return MapGenerator.new(RunFixture.db()).generate(20261206, 1)


func _first_of(g: MapGraph, type: StringName) -> MapNode:
	for n: MapNode in g.all_nodes():
		if n.type == type:
			return n
	return null


func _ordinary(g: MapGraph) -> MapNode:
	for n: MapNode in g.all_nodes():
		if n.type != MapNode.BOSS and n.type != MapNode.FINAL:
			return n
	return null


func test_current_and_visited_tiers_keep_their_state() -> void:
	var n: MapNode = _ordinary(_graph())
	assert_int(ChamberArt.state_of(n, CutawayCursor.Tier.CURRENT, false, false)).is_equal(ChamberArt.State.CURRENT)
	assert_int(ChamberArt.state_of(n, CutawayCursor.Tier.VISITED, true, true)).is_equal(ChamberArt.State.VISITED)


func test_passed_chamber_is_unreachable_whatever_the_flags() -> void:
	var n: MapNode = _ordinary(_graph())
	assert_int(ChamberArt.state_of(n, CutawayCursor.Tier.PASSED, true, true)).is_equal(ChamberArt.State.UNREACHABLE)


func test_reachable_chamber_is_reachable_even_beyond_the_lantern() -> void:
	var n: MapNode = _ordinary(_graph())
	assert_int(ChamberArt.state_of(n, CutawayCursor.Tier.LIT, true, true)).is_equal(ChamberArt.State.REACHABLE)
	assert_int(ChamberArt.state_of(n, CutawayCursor.Tier.DARK, true, true)).is_equal(ChamberArt.State.REACHABLE)


func test_lit_chamber_is_unvisited_when_ahead_and_unreachable_when_not() -> void:
	var n: MapNode = _ordinary(_graph())
	assert_int(ChamberArt.state_of(n, CutawayCursor.Tier.LIT, false, true)).is_equal(ChamberArt.State.UNVISITED)
	assert_int(ChamberArt.state_of(n, CutawayCursor.Tier.LIT, false, false)).is_equal(ChamberArt.State.UNREACHABLE)


func test_dark_ordinary_chamber_is_unknown_but_the_boss_is_always_known() -> void:
	var g: MapGraph = _graph()
	assert_int(ChamberArt.state_of(_ordinary(g), CutawayCursor.Tier.DARK, false, true)).is_equal(ChamberArt.State.UNKNOWN)
	var boss: MapNode = g.boss()
	assert_object(boss).is_not_null()
	assert_int(ChamberArt.state_of(boss, CutawayCursor.Tier.DARK, false, true)).is_equal(ChamberArt.State.UNVISITED)
	assert_int(ChamberArt.state_of(boss, CutawayCursor.Tier.DARK, false, false)).is_equal(ChamberArt.State.UNREACHABLE)


func test_each_state_draws_its_look() -> void:
	assert_int(ChamberArt.look_of(ChamberArt.State.REACHABLE)).is_equal(MapArt.Look.LIT)
	assert_int(ChamberArt.look_of(ChamberArt.State.UNVISITED)).is_equal(MapArt.Look.LIT)
	assert_int(ChamberArt.look_of(ChamberArt.State.CURRENT)).is_equal(MapArt.Look.SPENT)
	assert_int(ChamberArt.look_of(ChamberArt.State.VISITED)).is_equal(MapArt.Look.SPENT)
	assert_int(ChamberArt.look_of(ChamberArt.State.UNREACHABLE)).is_equal(MapArt.Look.GHOST)


func test_from_the_landing_every_node_is_ahead() -> void:
	var g: MapGraph = _graph()
	var ahead: Dictionary = ChamberArt.descendants(g, "")
	for n: MapNode in g.all_nodes():
		assert_bool(ahead.has(n.id())).override_failure_message("%s not ahead of the landing" % n.id()).is_true()


func test_descendants_are_the_closure_of_children_below_the_node() -> void:
	var g: MapGraph = _graph()
	var start: MapNode = g.row_nodes(1)[0]
	var ahead: Dictionary = ChamberArt.descendants(g, start.id())
	assert_bool(ahead.has(start.id())).is_false()
	for child: MapNode in g.children_of(start):
		assert_bool(ahead.has(child.id())).is_true()
	for id: String in ahead:
		var n: MapNode = g.node(id)
		assert_int(n.row).is_greater(start.row)
		var has_parent_ahead: bool = false
		for p: MapNode in g.all_nodes():
			if (p == start or ahead.has(p.id())) and g.children_of(p).has(n):
				has_parent_ahead = true
		assert_bool(has_parent_ahead).override_failure_message("%s has no parent on the way" % id).is_true()
	assert_object(g.boss()).is_not_null()
	assert_bool(ahead.has(g.boss().id())).is_true()


func test_descendants_of_an_unknown_node_are_empty() -> void:
	assert_int(ChamberArt.descendants(_graph(), "no-such-node").size()).is_equal(0)


func test_fx_points_sit_on_their_props() -> void:
	var base := Vector2(200, 120)
	var prop := Rect2(MapArt.prop_origin(base, MapArt.PROP_SIZE), Vector2(MapArt.PROP_SIZE))
	assert_bool(prop.has_point(ChamberArt.fire_point(base))).is_true()
	assert_bool(prop.has_point(ChamberArt.event_glow_point(base))).is_true()
	var lair := Rect2(MapArt.prop_origin(base, MapArt.LAIR_SIZE), Vector2(MapArt.LAIR_SIZE))
	var braziers: Array[Vector2] = ChamberArt.brazier_points(base)
	assert_int(braziers.size()).is_equal(MapArt.LAIR_BRAZIERS.size())
	for p: Vector2 in braziers:
		assert_bool(lair.has_point(p)).is_true()


func test_every_chamber_type_has_a_flavour_line() -> void:
	for t: StringName in MapNode.TYPES:
		assert_str(str(ChamberArt.FLAVOUR.get(t, ""))).is_not_empty()
	assert_object(_first_of(_graph(), MapNode.BOSS)).is_not_null()
