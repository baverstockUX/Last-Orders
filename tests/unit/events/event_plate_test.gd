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
