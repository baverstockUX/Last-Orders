extends GdUnitTestSuite
## CutawayLayout lanes (critic fix "passages and footprints off the props"):
## every chamber's prop keeps the middle of its floor, floor mouths and
## ceiling hatches sit in the lanes beside it, a prop slides only as far as
## it must, the hero's stand spot keeps off the floor mouths, and the
## layout's prop sizes agree with the art. Also the 1x map figure's frames.

const SEEDS_PER_ACT: int = 60
const WIDTH: float = 466.0


func _plans() -> Array[CutawayLayout]:
	var gen := MapGenerator.new(RunFixture.db())
	var out: Array[CutawayLayout] = []
	for act: int in [1, 2, 3]:
		for s: int in SEEDS_PER_ACT:
			var g: MapGraph = gen.generate(s * 104729 + act, act, {}, {"final_hand": act == 3 and s % 4 == 0})
			var plan := CutawayLayout.new()
			plan.width = WIDTH
			plan.build(g, s * 31 + act)
			out.append(plan)
	return out


## Distance from [param x] to the nearest keep-out of [param c] (negative inside one).
func _room(plan: CutawayLayout, c: CutawayLayout.Chamber, x: float) -> float:
	var room: float = INF
	for k: Vector2 in plan.keep_outs(c):
		room = minf(room, maxf(k.x - x, x - k.y))
	return room


func test_mouths_and_hatches_keep_clear_of_the_props() -> void:
	for plan: CutawayLayout in _plans():
		for p: CutawayLayout.Passage in plan.passages:
			var pa: CutawayLayout.Chamber = plan.chamber(p.from_id)
			var ch: CutawayLayout.Chamber = plan.chamber(p.to_id)
			var down: float = _room(plan, pa, p.a.x)
			var up: float = _room(plan, ch, p.b.x)
			var ok: bool = down >= plan.mouth_clear and up >= plan.hatch_clear
			assert_bool(ok).override_failure_message("%s > %s: mouth %.0f px, hatch %.0f px from a prop" % [p.from_id, p.to_id, down, up]).is_true()
			if not ok:
				return


func test_props_slide_no_further_than_they_must() -> void:
	for plan: CutawayLayout in _plans():
		for c: CutawayLayout.Chamber in plan.chambers.values():
			var span: Vector2 = c.prop_span()
			var inside: bool = span.x >= c.rect.position.x and span.y <= c.rect.end.x
			var slide: float = absf(c.prop_x - roundf(c.centre().x))
			var ok: bool = inside and slide <= plan.prop_slide and c.prop_x == roundf(c.prop_x)
			if c.node == null or c.shape == CutawayLayout.LAIR or c.node.type == MapNode.FINAL:
				ok = ok and slide == 0.0
			assert_bool(ok).override_failure_message("%s prop at %.1f in %s" % [c.id, c.prop_x, c.rect]).is_true()
			if not ok:
				return


func test_most_props_stay_in_the_middle() -> void:
	var slid: int = 0
	var total: int = 0
	for plan: CutawayLayout in _plans():
		for c: CutawayLayout.Chamber in plan.chambers.values():
			if c.node != null and c.prop_w == CutawayLayout.PROP_W:
				total += 1
				if c.prop_x != roundf(c.centre().x):
					slid += 1
	# Only rooms with three ways out (or in) need a slide.
	assert_int(slid).is_greater(0)
	assert_float(float(slid) / float(total)).is_less(0.25)


func test_stand_spot_keeps_off_the_floor_mouths() -> void:
	for plan: CutawayLayout in _plans():
		for c: CutawayLayout.Chamber in plan.chambers.values():
			var st: Vector2 = c.stand()
			var ok: bool = st.x - CutawayLayout.HERO_HALF >= c.rect.position.x and st.x + CutawayLayout.HERO_HALF <= c.rect.end.x
			ok = ok and is_equal_approx(st.y, c.floor_y() - 4.0)
			for p: CutawayLayout.Passage in plan.passages_from(c.id):
				ok = ok and absf(st.x - p.a.x) >= plan.mouth_clear
			assert_bool(ok).override_failure_message("%s stands at %s in %s" % [c.id, st, c.rect]).is_true()
			if not ok:
				return


func test_walk_path_crosses_the_floor_on_the_floor_line() -> void:
	var g: MapGraph = MapGenerator.new(RunFixture.db()).generate(4242, 2)
	var plan := CutawayLayout.new()
	plan.width = WIDTH
	plan.build(g, 9)
	var first: MapNode = g.row_nodes(1)[0]
	var path: PackedVector2Array = plan.walk_path(CutawayLayout.START_ID, first.id())
	var land: CutawayLayout.Chamber = plan.start_chamber()
	assert_float(path[0].y).is_equal(land.floor_y() - 4.0)
	assert_float(path[1].y).is_equal(land.floor_y() - 4.0)
	assert_float(path[path.size() - 1].y).is_equal(plan.chamber(first.id()).floor_y() - 4.0)


func test_layout_prop_sizes_match_the_art() -> void:
	assert_float(CutawayLayout.PROP_W).is_equal(float(MapArt.PROP_SIZE.x))
	assert_float(float(CutawayLayout.PROP_WIDTHS[&"boss"])).is_equal(float(MapArt.LAIR_SIZE.x))
	assert_float(float(CutawayLayout.PROP_WIDTHS[&"final"])).is_equal(float(MapArt.FINAL_SIZE.x))


func test_lanes_skip_the_keep_outs_and_hold_their_capacity() -> void:
	var plan := CutawayLayout.new()
	var c := CutawayLayout.Chamber.new()
	c.rect = Rect2(100, 100, 96, 50)
	c.prop_x = 148.0
	c.prop_w = CutawayLayout.PROP_W
	var floor_lanes: Array[Vector2] = plan.lanes(c, true)
	assert_int(floor_lanes.size()).is_equal(2)
	assert_vector(floor_lanes[0]).is_equal(Vector2(110, 117))
	assert_vector(floor_lanes[1]).is_equal(Vector2(179, 186))
	assert_int(CutawayLayout.lane_capacity(floor_lanes[0])).is_equal(1)
	assert_int(CutawayLayout.lane_capacity(Vector2(110, 124))).is_equal(2)
	assert_int(CutawayLayout.lane_capacity(Vector2(110, 109))).is_equal(0)


func test_ceiling_drop_follows_the_roof() -> void:
	var c := CutawayLayout.Chamber.new()
	c.rect = Rect2(100, 100, 96, 50)
	c.shape = CutawayLayout.VAULT
	assert_float(CutawayTerrain.ceiling_drop(c, 140, 150)).is_equal(0.0)
	c.shape = CutawayLayout.ARCH
	var middle: float = CutawayTerrain.ceiling_drop(c, 144, 152)
	var side: float = CutawayTerrain.ceiling_drop(c, 106, 114)
	assert_float(middle).is_less_equal(1.0)
	assert_float(side).is_greater(middle + 4.0)


func test_hero_map_figure_frames() -> void:
	var sf: SpriteFrames = MapArt.hero_frames()
	var want: Dictionary = {&"idle": 4, &"run": 8, &"fall": 2}
	for anim: StringName in want:
		assert_bool(sf.has_animation(anim)).is_true()
		assert_int(sf.get_frame_count(anim)).is_equal(int(want[anim]))
		for i: int in sf.get_frame_count(anim):
			var t := sf.get_frame_texture(anim, i) as AtlasTexture
			assert_vector(t.region.size).is_equal(Vector2(MapArt.HERO_CELL))
			assert_bool(t.region.end.x <= float(t.atlas.get_width()) and t.region.end.y <= float(t.atlas.get_height())).is_true()
	assert_bool(sf.has_animation(&"default")).is_false()
	# The anchor row lands on the row above the node's origin, like the props.
	assert_vector(MapArt.hero_offset() + Vector2(MapArt.HERO_ANCHOR)).is_equal(Vector2(0, -1))
