extends GdUnitTestSuite
## Round 3 map fixes that live in the art and the camera: the legend's
## 18 px row pitch and the 14 px Boss icon (horned skull over a portcullis),
## the symmetric rest heart, Tobin's quill mark, the ghost Event that keeps
## its glass case (and the ghost Hearth its flame), Act 3 card light capped
## at V3, the camera keeping chamber floors out of the key hint band, and
## steep stairs drawn as a ship's ladder.

const RUN_MAP := preload("res://src/run/map/run_map.gd")
const VIEW_H: float = 338.0
const BAND: float = 20.0
const SEEDS_PER_ACT: int = 20
## Neutral ramp steps of the ghost state (art bible 4: ghosts top out at N5).
const SOOT := Color("#1C1622")
const DUSK := Color("#463B4F")
const ASH := Color("#6A5E6E")
const INK := Color("#0E0A12")
const VELVET_HI: Array[Color] = [Color("#8E2C6E"), Color("#C04F8A"), Color("#F08CB4")]


func _region(t: AtlasTexture) -> Image:
	return t.atlas.get_image().get_region(Rect2i(t.region))


func _same(a: Color, b: Color) -> bool:
	return absf(a.r - b.r) < 0.01 and absf(a.g - b.g) < 0.01 and absf(a.b - b.b) < 0.01


func test_legend_rows_keep_an_18_px_pitch() -> void:
	assert_int(MapArt.ICON_SIZE.y + RUN_MAP._InfoCard.LEGEND_GAP).is_equal(18)


func test_boss_icon_is_14_px_tall_with_room_above() -> void:
	var img: Image = _region(MapArt.icon_texture(&"boss"))
	for y: int in 2:
		for x: int in img.get_width():
			assert_float(img.get_pixel(x, y).a).override_failure_message("boss icon pixel (%d, %d) is not clear" % [x, y]).is_equal(0.0)
	var top_row_used: bool = false
	for x: int in img.get_width():
		top_row_used = top_row_used or img.get_pixel(x, 2).a > 0.0
	assert_bool(top_row_used).is_true()


func test_rest_heart_is_symmetric() -> void:
	# The heart fills columns 0 to 10 of rows 4 to 11; the plus sits apart
	# in the top right corner, rows 0 to 3.
	var img: Image = _region(MapArt.reward_texture(&"rest"))
	for y: int in range(4, 12):
		for x: int in range(0, 5):
			var a: bool = img.get_pixel(x, y).a > 0.0
			var b: bool = img.get_pixel(10 - x, y).a > 0.0
			assert_bool(a == b).override_failure_message("rest heart row %d: column %d and %d differ" % [y, x, 10 - x]).is_true()


func test_quill_mark_is_on_the_marks_sheet_with_a_closed_outline() -> void:
	assert_bool(MapArt.MARK_ORDER.has(&"quill")).is_true()
	var r: Rect2i = MapArt.mark_region(&"quill")
	var sheet: Image = MapArt._MARKS.get_image()
	assert_int(sheet.get_width()).is_equal(MapArt.MARK_CELL * MapArt.MARK_ORDER.size())
	var img: Image = sheet.get_region(r)
	var opaque: int = 0
	for y: int in img.get_height():
		for x: int in img.get_width():
			var c: Color = img.get_pixel(x, y)
			if c.a == 0.0:
				continue
			opaque += 1
			if _same(c, INK):
				continue
			for d: Vector2i in [Vector2i.LEFT, Vector2i.RIGHT, Vector2i.UP, Vector2i.DOWN]:
				var p: Vector2i = Vector2i(x, y) + d
				var open: bool = p.x < 0 or p.y < 0 or p.x >= img.get_width() or p.y >= img.get_height() or img.get_pixel(p.x, p.y).a == 0.0
				assert_bool(open).override_failure_message("quill pixel (%d, %d) touches transparency" % [x, y]).is_false()
	assert_int(opaque).is_greater(30)


func test_ghost_event_keeps_its_glass_case_and_glyph() -> void:
	# Cell coordinates from props.event(): the "?" top row at (20, 11), the
	# glass at (17, 13), a cage bar at (16, 13), the cap lip at (22, 5).
	var r: Rect2i = MapArt.prop_region(&"event", MapArt.Look.GHOST)
	for act: int in [1, 2, 3]:
		var img: Image = MapArt._prop_sheet(&"event", act).get_image().get_region(r)
		assert_bool(_same(img.get_pixel(20, 11), ASH)).override_failure_message("act %d glyph" % act).is_true()
		assert_bool(_same(img.get_pixel(17, 13), SOOT)).override_failure_message("act %d glass" % act).is_true()
		assert_bool(_same(img.get_pixel(16, 13), DUSK)).override_failure_message("act %d bar" % act).is_true()
		assert_bool(_same(img.get_pixel(22, 5), ASH)).override_failure_message("act %d cap lip" % act).is_true()


func test_ghost_hearth_keeps_a_flame() -> void:
	var r: Rect2i = MapArt.prop_region(&"hearth", MapArt.Look.GHOST)
	for act: int in [1, 2, 3]:
		var img: Image = MapArt._prop_sheet(&"hearth", act).get_image().get_region(r)
		for y: int in range(19, 28):
			assert_float(img.get_pixel(20, y).a).override_failure_message("act %d flame row %d" % [act, y]).is_equal(1.0)


func test_act3_card_light_stays_at_v3() -> void:
	# V4 and brighter only as accents (swag folds, awning, banners), never a
	# wall pool: under 3 % of any card.
	var sheet: Image = MapArt.vignette_sheet(3).get_image()
	var w: int = MapArt.VIGNETTE_SIZE.x
	for i: int in MapArt.VIGNETTE_KINDS.size():
		var hi: int = 0
		for y: int in MapArt.VIGNETTE_SIZE.y:
			for x: int in range(i * w, i * w + w):
				var c: Color = sheet.get_pixel(x, y)
				for v: Color in VELVET_HI:
					if _same(c, v):
						hi += 1
		assert_float(float(hi) / float(w * MapArt.VIGNETTE_SIZE.y)).override_failure_message("%s card: %d bright velvet pixels" % [MapArt.VIGNETTE_KINDS[i], hi]).is_less(0.03)


func _plans() -> Array[CutawayLayout]:
	var gen := MapGenerator.new(RunFixture.db())
	var out: Array[CutawayLayout] = []
	for act: int in [1, 2, 3]:
		for s: int in SEEDS_PER_ACT:
			var g: MapGraph = gen.generate(s * 7919 + act, act, {}, {"final_hand": act == 3 and s % 4 == 0})
			var plan := CutawayLayout.new()
			plan.width = 466.0
			plan.build(g, s * 17 + act)
			out.append(plan)
	return out


## True when a floor of [param plan] (with its props in view) lies in the band.
func _floor_in_band(plan: CutawayLayout, y: float) -> String:
	for c: CutawayLayout.Chamber in plan.chambers.values():
		var reach: float = float(MapArt.prop_size(c.node.type if c.node != null else &"").y)
		var floor_y: float = c.rect.end.y
		if floor_y > y + VIEW_H - BAND and floor_y - reach < y + VIEW_H:
			return c.id
	return ""


func test_camera_keeps_chamber_floors_out_of_the_hint_band() -> void:
	var stuck: int = 0
	var tried: int = 0
	for plan: CutawayLayout in _plans():
		var max_y: float = maxf(0.0, plan.world_size.y - VIEW_H)
		var y: float = 0.0
		while y <= max_y:
			var out: float = MapView.clear_hint_band(plan, y, VIEW_H, BAND)
			tried += 1
			assert_float(out).is_between(0.0, max_y)
			if _floor_in_band(plan, out) != "":
				stuck += 1
			y += 23.0
	# A rare frame may have no clear scroll (two rows' floors a band apart
	# at the very bottom); nearly all must clear.
	assert_float(float(stuck) / float(tried)).override_failure_message("%d of %d scrolls leave a floor under the hints" % [stuck, tried]).is_less(0.02)


func test_camera_never_scrolls_past_the_hero_to_clear_the_band() -> void:
	for plan: CutawayLayout in _plans():
		var max_y: float = maxf(0.0, plan.world_size.y - VIEW_H)
		var y: float = 0.0
		while y <= max_y:
			var keep: float = y + 10.0
			var out: float = MapView.clear_hint_band(plan, y, VIEW_H, BAND, keep)
			assert_bool(out <= keep - 2.0 or out <= y).override_failure_message("scroll %.0f went to %.0f past the hero's chamber at %.0f" % [y, out, keep]).is_true()
			y += 41.0


func test_clear_band_leaves_a_clear_view_alone() -> void:
	assert_float(MapView.clear_hint_band(null, 42.0, VIEW_H, BAND)).is_equal(42.0)
	for plan: CutawayLayout in _plans().slice(0, 3):
		assert_float(MapView.clear_hint_band(plan, 37.0, VIEW_H, 0.0)).is_equal(37.0)


func _stair(dx: float, rise: float) -> CutawayLayout.Passage:
	var p := CutawayLayout.Passage.new()
	p.kind = CutawayLayout.STAIRS
	p.a = Vector2(100.0, 200.0)
	p.b = Vector2(100.0 + dx, 200.0 + rise)
	p.bore = 14.0
	return p


func test_steep_stairs_become_a_ship_ladder() -> void:
	# A 45 degree flight keeps its sawtooth: 5 to 6 px treads and risers.
	assert_float(CutawayTerrain.stair_riser(_stair(60.0, 60.0))).is_less_equal(CutawayTerrain.STEEP_RISE)
	assert_float(CutawayTerrain.stair_riser(_stair(-60.0, 60.0))).is_less_equal(CutawayTerrain.STEEP_RISE)
	# The Act 3 landing's offset shafts (critic B, round 2): 10 px across a
	# 56 px drop would cut two 28 px risers, so they lean as a ship's ladder.
	assert_float(CutawayTerrain.stair_riser(_stair(10.0, 56.0))).is_greater(CutawayTerrain.STEEP_RISE)
	assert_float(CutawayTerrain.stair_riser(_stair(-10.0, 56.0))).is_greater(CutawayTerrain.STEEP_RISE)
