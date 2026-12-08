extends GdUnitTestSuite
## Art round 4 (lane combat): the pure rules behind the round 4 combat
## fixes (design/gdd/scorecard/combat-art-round4.md): the hero's screen
## margin, the shown floor edges, the floor candle pool, boss rims, the
## figure ring that leaves the floor out, the edge plate clearing a half
## visible attacker, the tell glyph over the health bar, the painted flash
## frames, the crit numeral and the natural 1 crack.

const VIEW: Vector2 = Vector2(640, 360)


# --- Camera ---------------------------------------------------------------

func test_hero_keeps_the_margin_from_every_screen_edge() -> void:
	var f := CameraFraming.new({"hero_margin_px": 24})
	var hero := Rect2(Vector2(100, 200), Vector2(24, 48))
	# A focus that leans far right would put the hero off the left edge.
	var focus: Vector2 = f.keep_in_view(Vector2(600, 224), hero, 1.5, VIEW)
	var half: Vector2 = VIEW * 0.5 / 1.5
	var left_gap: float = (hero.position.x - (focus.x - half.x)) * 1.5
	assert_float(left_gap).is_equal_approx(24.0, 0.01)


func test_a_focus_that_already_fits_is_left_alone() -> void:
	var f := CameraFraming.new({})
	var hero := Rect2(Vector2(300, 200), Vector2(24, 48))
	assert_that(f.keep_in_view(Vector2(312, 220), hero, 1.5, VIEW)).is_equal(Vector2(312, 220))


func test_margin_defaults_to_24_view_px() -> void:
	assert_float(CameraFraming.new({}).hero_margin_px).is_equal(24.0)


# --- Lighting -------------------------------------------------------------

func _cfg() -> RoomLightingConfig:
	return RoomLightingConfig.new({
		"plane": {"gain": 1.2, "gain_by_act": {"2": 1.0},
			"edge_shown": {"2": ["#4FA9A0", "#23787A", "#4C7F94"], "3": ["#C04F8A", "#8E2C6E", "#85502F"]}},
		"pool": {"radius_px": 64, "floor_scale": 0.6, "floor_lift": 0.8},
	})


func test_acts_two_and_three_show_their_capped_edge_colours() -> void:
	var c: RoomLightingConfig = _cfg()
	assert_bool(c.edge_is_shown(1)).is_false()
	assert_bool(c.edge_is_shown(2)).is_true()
	assert_int(c.shown_edge_rows(3)).is_equal(3)
	assert_that(c.shown_edge_colours(2)[0]).is_equal(Color("#4FA9A0"))
	assert_that(c.shown_edge_colours(3)[0]).is_equal(Color("#C04F8A"))


func test_the_shown_top_row_is_the_brightest_of_its_rows() -> void:
	var c: RoomLightingConfig = _cfg()
	for act: int in [2, 3]:
		var rows: Array[Color] = c.shown_edge_colours(act)
		var top: float = ReadabilityProbe.luma(rows[0])
		for i: int in range(1, rows.size()):
			assert_float(ReadabilityProbe.luma(rows[i])).is_less_equal(top)


func test_plane_gain_can_differ_per_act() -> void:
	var c: RoomLightingConfig = _cfg()
	assert_float(c.plane_gain_for(1)).is_equal(1.2)
	assert_float(c.plane_gain_for(2)).is_equal(1.0)


func test_a_floor_candle_pool_is_smaller_and_lifted_clear_of_the_floor() -> void:
	var c: RoomLightingConfig = _cfg()
	var radii: PackedInt32Array = c.floor_pool_band_radii()
	assert_int(radii[radii.size() - 1]).is_equal(38)
	var centre: Vector2 = RoomLighting.floor_pool_centre(Vector2(88, 309), 64.0, 0.6, 0.8)
	assert_that(centre).is_equal(Vector2(88, 278))
	assert_float(centre.y).is_equal(roundf(centre.y))


# --- Rims and figure contrast --------------------------------------------

func test_boss_rims_take_step_six_of_their_act_ramp() -> void:
	var P = preload("res://src/gameplay/enemies/visuals/enemy_palette.gd")
	# Art round 8 ([lane:combat]): the Act 1 boss rim is the act rim, Bone N7
	# (M6 read as a pale Spark yellow); Acts 2 and 3 keep T6 and V6.
	assert_that(EnemyVisual.boss_rim_for(1)).is_equal(P.BONE)
	assert_that(EnemyVisual.boss_rim_for(2)).is_equal(P.TEAL[5])
	assert_that(EnemyVisual.boss_rim_for(3)).is_equal(P.VELVET[5])
	assert_int(EnemyVisual.rim_px_for(true)).is_equal(2)


func test_behind_ring_leaves_out_the_band_under_the_feet() -> void:
	var r := Rect2i(20, 20, 10, 20)
	for band: Rect2i in ReadabilityProbe.behind_rects(r, 4):
		assert_int(band.end.y).is_less_equal(r.end.y)
		assert_bool(band.intersects(r)).is_false()


func test_a_lit_floor_no_longer_drags_the_figure_ratio_down() -> void:
	var img := Image.create(60, 60, false, Image.FORMAT_RGB8)
	img.fill(Color(0.1, 0.1, 0.1))
	img.fill_rect(Rect2i(0, 40, 60, 20), Color(0.9, 0.9, 0.9))  # lit floor
	img.fill_rect(Rect2i(25, 20, 10, 20), Color(0.6, 0.6, 0.6))  # figure
	var fig := Rect2i(25, 20, 10, 20)
	var old: Dictionary = ReadabilityProbe.figure(img, fig, 4, 1)
	var behind: Dictionary = ReadabilityProbe.figure(img, fig, 4, 1, [], true)
	assert_float(float(behind["ratio"])).is_greater(float(old["ratio"]))
	assert_float(float(behind["ring"])).is_equal_approx(0.1, 0.01)


# --- Edge plate and glyphs ------------------------------------------------

func test_edge_plate_steps_inward_past_a_half_visible_attacker() -> void:
	# Body centre 6 px past the right edge, 16 px half width: 10 px show.
	var x: float = RoomOverlay.clear_of_body(620.0, 646.0, 16.0, 22.0, 640.0)
	assert_float(x).is_equal(646.0 - 16.0 - 22.0)
	# Wholly off screen: unchanged.
	assert_float(RoomOverlay.clear_of_body(620.0, 700.0, 16.0, 22.0, 640.0)).is_equal(620.0)
	# Left edge mirrors it.
	assert_float(RoomOverlay.clear_of_body(20.0, -6.0, 16.0, 22.0, 640.0)).is_equal(-6.0 + 16.0 + 22.0)


func test_tell_glyph_sits_over_the_health_bar_whatever_the_glint() -> void:
	var t := Telegraph.new()
	t.glint = Vector2(10, -20)  # a glint low at the bow
	t.glyph_floor_y = -48.0 - 13.0
	assert_float(t.glyph_y()).is_equal(-61.0)
	t.glint = Vector2(0, -90)
	assert_float(t.glyph_y()).is_equal(-106.0)
	t.free()


func test_painted_candle_frames_count_as_flash_frames() -> void:
	var flash := Image.create(16, 16, false, Image.FORMAT_RGBA8)
	flash.fill(Color(0, 0, 0, 0))
	flash.fill_rect(Rect2i(1, 1, 14, 14), Color("#0E0A12"))
	flash.fill_rect(Rect2i(2, 2, 12, 12), Color("#F4EDE1"))
	var body := Image.create(16, 16, false, Image.FORMAT_RGBA8)
	body.fill(Color(0, 0, 0, 0))
	body.fill_rect(Rect2i(1, 1, 14, 14), Color("#5C5A2A"))
	var sf := SpriteFrames.new()
	sf.add_animation(&"windup")
	sf.add_frame(&"windup", ImageTexture.create_from_image(flash))
	sf.add_frame(&"windup", ImageTexture.create_from_image(body))
	assert_int(EnemyVisual.painted_flash_frames(sf, &"windup")).is_equal(1)
	assert_bool(EnemyVisual.is_flash_frame(ImageTexture.create_from_image(body))).is_false()


func test_absolute_z_adds_relative_parents() -> void:
	var a := Node2D.new()
	a.z_index = 3
	var b := Node2D.new()
	b.z_index = 1
	a.add_child(b)
	assert_int(TellMarks.absolute_z(b)).is_equal(4)
	b.z_as_relative = false
	assert_int(TellMarks.absolute_z(b)).is_equal(1)
	a.free()


# --- Dice -----------------------------------------------------------------

func test_two_digit_crit_numeral_is_wide_only_on_a_small_die() -> void:
	assert_bool(D20Glyph.wide_numeral("20", 2, 32)).is_true()
	assert_bool(D20Glyph.wide_numeral("7", 2, 32)).is_false()
	assert_bool(D20Glyph.wide_numeral("20", 1, 32)).is_false()
	assert_bool(D20Glyph.wide_numeral("20", 2, 64)).is_false()


func test_natural_one_crack_runs_beside_the_stem_then_crosses_the_foot_once() -> void:
	# 2x "1" on the 32 px die: stem x 15 to 18 rows 8 to 19, foot x 13 to 20 rows 20 to 21.
	var beside: int = 0
	var through_stem: int = 0
	for q: Vector2i in DiceTrayHud.crack_pixels(32, 1):
		if q.x >= 11 and q.x <= 12 and q.y >= 12 and q.y <= 19:
			beside += 1
		if q.x >= 15 and q.x <= 18 and q.y >= 8 and q.y <= 19:
			through_stem += 1
	assert_int(beside).is_greater_equal(4)
	assert_int(through_stem).is_equal(0)
