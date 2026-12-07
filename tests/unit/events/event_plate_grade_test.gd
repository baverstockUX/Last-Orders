extends GdUnitTestSuite
## The draw-time regrade of the painted plates (polish A p3): config
## fallbacks, per-event overrides, clamping, and what the grade does to a
## colour.

const DEFAULT: Dictionary = {"black": 0.02, "white": 0.9, "gamma": 1.25, "tint": [1.04, 1.0, 0.94]}


func test_no_config_is_the_identity() -> void:
	for cfg: Variant in [null, {}, "nonsense", 3, []]:
		var g: Dictionary = EventPlateGrade.resolve(cfg, "a1_strongbox")
		assert_bool(EventPlateGrade.is_identity(g)).is_true()


func test_disabled_is_the_identity() -> void:
	var g: Dictionary = EventPlateGrade.resolve({"enabled": false, "default": DEFAULT}, "a1_strongbox")
	assert_bool(EventPlateGrade.is_identity(g)).is_true()


func test_default_block_applies_to_every_event() -> void:
	var g: Dictionary = EventPlateGrade.resolve({"default": DEFAULT}, "any_event")
	assert_float(g["black"]).is_equal_approx(0.02, 0.0001)
	assert_float(g["white"]).is_equal_approx(0.9, 0.0001)
	assert_float(g["gamma"]).is_equal_approx(1.25, 0.0001)
	assert_array(g["tint"]).is_equal([1.04, 1.0, 0.94])
	assert_bool(EventPlateGrade.is_identity(g)).is_false()


func test_per_event_overrides_key_by_key() -> void:
	var cfg: Dictionary = {"default": DEFAULT, "per_event": {"a2_bell_chamber": {"tint": [1.0, 1.0, 1.0], "gamma": 1.4}}}
	var g: Dictionary = EventPlateGrade.resolve(cfg, "a2_bell_chamber")
	assert_array(g["tint"]).is_equal([1.0, 1.0, 1.0])
	assert_float(g["gamma"]).is_equal_approx(1.4, 0.0001)
	assert_float(g["black"]).is_equal_approx(0.02, 0.0001)
	assert_float(EventPlateGrade.resolve(cfg, "a1_strongbox")["gamma"]).is_equal_approx(1.25, 0.0001)


func test_missing_default_keys_fall_back_to_the_identity_values() -> void:
	var g: Dictionary = EventPlateGrade.resolve({"default": {"gamma": 1.3}}, "x")
	assert_float(g["black"]).is_equal(0.0)
	assert_float(g["white"]).is_equal(1.0)
	assert_array(g["tint"]).is_equal([1.0, 1.0, 1.0])


func test_bad_values_are_ignored_and_wild_ones_clamped() -> void:
	var g: Dictionary = EventPlateGrade.resolve({"default": {"black": "dark", "white": null, "gamma": [], "tint": [1.0, "x", 1.0]}}, "x")
	assert_bool(EventPlateGrade.is_identity(g)).is_true()
	g = EventPlateGrade.resolve({"default": {"tint": [1.0, 1.0]}, "per_event": "nope"}, "x")
	assert_bool(EventPlateGrade.is_identity(g)).is_true()
	g = EventPlateGrade.resolve({"default": {"black": 5.0, "white": -1.0, "gamma": 99.0, "tint": [9.0, 0.0, 1.0]}}, "x")
	assert_float(g["black"]).is_equal(EventPlateGrade.BLACK_MAX)
	assert_float(g["white"]).is_equal(EventPlateGrade.WHITE_MIN)
	assert_float(g["gamma"]).is_equal(EventPlateGrade.GAMMA_RANGE.y)
	assert_array(g["tint"]).is_equal([EventPlateGrade.TINT_RANGE.y, EventPlateGrade.TINT_RANGE.x, 1.0])
	assert_float(float(g["white"]) - float(g["black"])).is_greater(0.0)


func test_resolve_never_changes_the_identity_constant() -> void:
	EventPlateGrade.resolve({"default": DEFAULT}, "x")
	assert_array(EventPlateGrade.IDENTITY["tint"]).is_equal([1.0, 1.0, 1.0])
	assert_float(EventPlateGrade.IDENTITY["gamma"]).is_equal(1.0)


func test_the_grade_lifts_mid_tones_and_keeps_black_black() -> void:
	var g: Dictionary = EventPlateGrade.resolve({"default": DEFAULT}, "x")
	var mid := Color(0.3, 0.3, 0.3)
	var out: Color = EventPlateGrade.apply(mid, g)
	assert_float(out.g).is_greater(mid.g)
	# Warm: red above green above blue.
	assert_float(out.r).is_greater(out.g)
	assert_float(out.g).is_greater(out.b)
	assert_float(EventPlateGrade.apply(Color(0, 0, 0), g).g).is_equal(0.0)
	var white: Color = EventPlateGrade.apply(Color(1, 1, 1), g)
	assert_float(white.r).is_equal(1.0)
	assert_float(white.a).is_equal(1.0)


func test_the_identity_grade_changes_nothing() -> void:
	var c := Color(0.21, 0.47, 0.83, 0.5)
	var out: Color = EventPlateGrade.apply(c, EventPlateGrade.IDENTITY)
	assert_float(out.r).is_equal_approx(c.r, 0.0001)
	assert_float(out.g).is_equal_approx(c.g, 0.0001)
	assert_float(out.b).is_equal_approx(c.b, 0.0001)
	assert_float(out.a).is_equal(0.5)


func test_material_carries_the_grade() -> void:
	var g: Dictionary = EventPlateGrade.resolve({"default": DEFAULT}, "x")
	var m: ShaderMaterial = EventPlateGrade.material(g)
	assert_object(m.shader).is_not_null()
	assert_float(m.get_shader_parameter(&"gamma")).is_equal_approx(1.25, 0.0001)
	assert_float(m.get_shader_parameter(&"black_point")).is_equal_approx(0.02, 0.0001)
	assert_vector(m.get_shader_parameter(&"tint")).is_equal_approx(Vector3(1.04, 1.0, 0.94), Vector3(0.0001, 0.0001, 0.0001))


func test_ui_json_default_is_a_modest_lift() -> void:
	var doc: Dictionary = JSON.parse_string(FileAccess.get_file_as_string("res://data/balance/ui.json"))
	var cfg: Dictionary = doc["ui"]["events"]["plate_grade"]
	var g: Dictionary = EventPlateGrade.resolve(cfg, "a1_strongbox")
	assert_bool(EventPlateGrade.is_identity(g)).is_false()
	assert_float(g["gamma"]).is_between(1.0, 1.5)
	assert_float(g["black"]).is_less_equal(0.08)
	assert_float(g["white"]).is_greater_equal(0.8)
	# Every per-event id is a real event.
	var events: Dictionary = {}
	for e: Dictionary in JSON.parse_string(FileAccess.get_file_as_string("res://data/events.json"))["events"]:
		events[str(e["id"])] = true
	for id: String in cfg.get("per_event", {}):
		assert_bool(events.has(id)).override_failure_message(id).is_true()


func test_a_painted_plate_wears_the_grade_and_says_so() -> void:
	var p: EventPlate = auto_free(EventPlate.new())
	p.setup("a1_rat_dice", 1, {}, {"plate_grade": {"default": DEFAULT}}, false, 7)
	assert_bool(p.painted).is_true()
	assert_bool(EventPlateGrade.is_identity(p.grade)).is_false()
	var plain: EventPlate = auto_free(EventPlate.new())
	plain.setup("a1_rat_dice", 1, {}, {}, false, 7)
	assert_bool(EventPlateGrade.is_identity(plain.grade)).is_true()
