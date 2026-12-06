extends GdUnitTestSuite
## EventPlate: a painted plate takes its flames from the balance table, an
## unpainted one falls back to the drawn vignette, Act 2 keeps no warm glow,
## and Reduce motion can be switched while the plate is showing.

const CFG: Dictionary = {
	"motes": {"dust": 6, "drip": 4, "gilt": 5, "ember": 7},
	"mote_speed_px_s": {"dust": 3.0, "drip": 6.0, "gilt": 2.5, "ember": 5.0},
	"reduced_motes_scale": 0.0,
	"glow_alpha": 0.2,
	"flicker_rate_hz": 3.0,
	"flicker_smoothing_s": 0.12,
	"flicker_depth": 0.2,
	"reduced_flicker_scale": 0.35,
	"plate_lights": {"a1_rat_dice": [[90, 79, 30]], "no_such_event_here": [[20, 20, 10]]},
}


func _plate(id: String, act: int, event: Dictionary = {}, reduced: bool = false) -> EventPlate:
	var p: EventPlate = auto_free(EventPlate.new())
	p.setup(id, act, event, CFG, reduced, 7)
	return p


func test_plate_is_the_picture_plus_its_frame() -> void:
	var p: EventPlate = _plate("a1_rat_dice", 1)
	var frame: int = EventPlate.FRAME * 2
	assert_vector(p.size).is_equal(Vector2(EventArt.PLATE_SIZE + Vector2i(frame, frame)))


func test_painted_plate_reads_its_flames() -> void:
	var p: EventPlate = _plate("a1_rat_dice", 1)
	assert_bool(p.painted).is_true()
	assert_int(p.flames().size()).is_equal(1)
	assert_vector(p.flames()[0]).is_equal(Vector3(90, 79, 30))


func test_unpainted_plate_falls_back_and_lights_nothing() -> void:
	var p: EventPlate = _plate("no_such_event_here", 1)
	assert_bool(p.painted).is_false()
	assert_int(p.flames().size()).is_equal(0)


func test_act_two_keeps_no_warm_glow() -> void:
	var p: EventPlate = _plate("a1_rat_dice", 2)
	assert_str(String(p.kind)).is_equal("drip")
	assert_int(p.flames().size()).is_equal(0)


func test_reduce_motion_applies_at_setup_and_can_be_switched() -> void:
	var p: EventPlate = _plate("a1_rat_dice", 1, {}, true)
	assert_bool(p.is_motion_reduced()).is_true()
	p.set_reduced_motion(false)
	assert_bool(p.is_motion_reduced()).is_false()
	p.set_reduced_motion(true)
	assert_bool(p.is_motion_reduced()).is_true()


func test_glow_is_full_at_its_centre_and_gone_by_its_end() -> void:
	assert_float(EventPlate.glow_falloff(0.0, 0.85)).is_equal_approx(1.0, 0.0001)
	assert_float(EventPlate.glow_falloff(0.85, 0.85)).is_equal(0.0)
	assert_float(EventPlate.glow_falloff(1.0, 0.85)).is_equal(0.0)


func test_glow_falls_smoothly_without_a_step() -> void:
	# Monotonic, and the last stop before the end is already faint: no rim.
	var prev: float = 2.0
	for i: int in 21:
		var v: float = EventPlate.glow_falloff(float(i) / 20.0, 0.85)
		assert_float(v).is_less_equal(prev)
		prev = v
	assert_float(EventPlate.glow_falloff(0.8, 0.85)).is_less(0.01)


func test_glow_texture_stops_follow_the_falloff() -> void:
	var tex: GradientTexture2D = EventPlate.glow_texture(32, 0.85)
	assert_int(tex.fill).is_equal(GradientTexture2D.FILL_RADIAL)
	var g: Gradient = tex.gradient
	assert_int(g.get_point_count()).is_equal(EventPlate.GLOW_STOPS)
	assert_float(g.get_color(g.get_point_count() - 1).a).is_equal(0.0)


func test_edge_falloff_leaves_the_middle_and_darkens_the_corners() -> void:
	assert_float(EventPlate.edge_falloff(0.3, 0.6, 0.3)).is_equal(0.0)
	assert_float(EventPlate.edge_falloff(0.6, 0.6, 0.3)).is_equal(0.0)
	assert_float(EventPlate.edge_falloff(1.0, 0.6, 0.3)).is_equal_approx(0.3, 0.0001)
	var mid: float = EventPlate.edge_falloff(0.8, 0.6, 0.3)
	assert_float(mid).is_greater(0.0)
	assert_float(mid).is_less(0.3)


func test_edge_falloff_is_off_at_zero_alpha() -> void:
	var p: EventPlate = auto_free(EventPlate.new())
	var cfg: Dictionary = CFG.duplicate()
	cfg["edge_falloff_alpha"] = 0.0
	p.setup("a1_rat_dice", 1, {}, cfg, false, 7)
	var with_edge: EventPlate = auto_free(EventPlate.new())
	cfg["edge_falloff_alpha"] = 0.3
	with_edge.setup("a1_rat_dice", 1, {}, cfg, false, 7)
	# The clip holds one more child (the fall-off) when it is on.
	assert_int(with_edge.get_child(0).get_child_count()).is_equal(p.get_child(0).get_child_count() + 1)
