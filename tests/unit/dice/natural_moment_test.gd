extends GdUnitTestSuite
## NaturalMoment: which presentation a d20 gets (natural 20, natural 1 or
## none), how the settings gate it, the caps per context and the curves the
## views follow. Read against the shipped balance.d20.moments.

const D20_PATH: String = "res://data/balance/d20.json"
## The task's ceilings: combat under this, panels up to this.
const COMBAT_LIMIT_S: float = 0.35
const PANEL_LIMIT_S: float = 0.8
const MOTION_KEYS: Array[String] = ["pop_px", "ring_px", "sparks", "drop_px", "dust_px", "shake_px"]

var _d20: Dictionary = {}


func before() -> void:
	_d20 = (JSON.parse_string(FileAccess.get_file_as_string(D20_PATH)) as Dictionary)["d20"]


func _roll(natural: int, kind: StringName = &"check") -> RollResult:
	var r := RollResult.new()
	r.kind = kind
	r.natural = natural
	r.dice = [natural]
	return r


func _plan(kind: StringName, context: StringName, settings: Dictionary = {}) -> Dictionary:
	return NaturalMoment.plan(kind, context, _d20, settings)


func test_only_a_natural_20_or_1_gets_a_moment() -> void:
	assert_str(String(NaturalMoment.for_roll(_roll(20), _d20))).is_equal("nat20")
	assert_str(String(NaturalMoment.for_roll(_roll(1), _d20))).is_equal("nat1")
	for n: int in range(2, 20):
		assert_str(String(NaturalMoment.for_roll(_roll(n), _d20))).is_equal("")
	assert_str(String(NaturalMoment.for_roll(null, _d20))).is_equal("")


func test_every_kind_of_roll_gets_the_moment() -> void:
	for kind: StringName in [&"check", &"save", &"attack", &"fortune"]:
		assert_str(String(NaturalMoment.for_roll(_roll(20, kind), _d20))).is_equal("nat20")
		assert_str(String(NaturalMoment.for_roll(_roll(1, kind), _d20))).is_equal("nat1")


func test_looks_and_plaque_words() -> void:
	assert_str(String(NaturalMoment.look(NaturalMoment.NAT20))).is_equal("crit")
	assert_str(String(NaturalMoment.look(NaturalMoment.NAT1))).is_equal("fumble")
	assert_str(String(NaturalMoment.look(NaturalMoment.NONE, &"velvet"))).is_equal("velvet")
	assert_str(NaturalMoment.plaque_text(NaturalMoment.NAT20)).is_equal("NATURAL 20")
	assert_str(NaturalMoment.plaque_text(NaturalMoment.NAT1)).is_equal("NATURAL 1")
	assert_str(NaturalMoment.plaque_text(NaturalMoment.NONE)).is_equal("")


func test_no_moment_has_no_plan() -> void:
	assert_bool(_plan(NaturalMoment.NONE, NaturalMoment.PANEL).is_empty()).is_true()


func test_natural_20_plan_pops_rings_sparks_and_tints() -> void:
	var p: Dictionary = _plan(NaturalMoment.NAT20, NaturalMoment.PANEL)
	assert_str(String(p["cue"])).is_equal("nat20")
	assert_int(int(p["pop_px"])).is_greater(0)
	assert_float(float(p["ring_px"])).is_greater(32.0)
	assert_int(int(p["sparks"])).is_greater(0)
	assert_float(float(p["tint_alpha"])).is_greater(0.0)
	assert_float(float(p["desaturate"])).is_equal(0.0)
	assert_int(int(p["drop_px"])).is_equal(0)


func test_natural_1_plan_drops_greys_and_dusts() -> void:
	var p: Dictionary = _plan(NaturalMoment.NAT1, NaturalMoment.PANEL)
	assert_str(String(p["cue"])).is_equal("nat1")
	assert_int(int(p["drop_px"])).is_between(1, 2)
	assert_float(float(p["desaturate"])).is_greater(0.0)
	assert_float(float(p["dust_px"])).is_greater(0.0)
	assert_float(float(p["tint_alpha"])).is_equal(0.0)
	assert_int(int(p["sparks"])).is_equal(0)


func test_combat_stays_under_its_limit_and_panels_under_theirs() -> void:
	for kind: StringName in [NaturalMoment.NAT20, NaturalMoment.NAT1]:
		var c: Dictionary = _plan(kind, NaturalMoment.COMBAT)
		assert_float(float(c["duration_s"])).is_greater(0.0)
		for key: String in ["duration_s", "pop_s", "ring_s", "spark_s", "tint_s", "desaturate_s", "dust_s"]:
			assert_float(float(c[key])).override_failure_message("combat %s %s" % [kind, key]).is_less(COMBAT_LIMIT_S)
		for context: StringName in [NaturalMoment.PANEL, NaturalMoment.FORTUNE]:
			var p: Dictionary = _plan(kind, context)
			assert_float(float(p["duration_s"])).is_between(0.3, PANEL_LIMIT_S)


func test_the_caps_hold_whatever_the_data_says() -> void:
	var greedy: Dictionary = {"moments": {"contexts": {"combat": {"max_s": 5.0}, "panel": {"max_s": 5.0}},
		"nat20": {"ring_s": 4.0, "spark_s": 4.0, "tint_s": 4.0}}}
	assert_float(float(NaturalMoment.plan(NaturalMoment.NAT20, NaturalMoment.COMBAT, greedy)["duration_s"])).is_less_equal(NaturalMoment.COMBAT_CAP_S)
	assert_float(float(NaturalMoment.plan(NaturalMoment.NAT20, NaturalMoment.PANEL, greedy)["duration_s"])).is_less_equal(NaturalMoment.PANEL_CAP_S)


func test_combat_uses_the_quieter_cue_and_smaller_marks() -> void:
	var c: Dictionary = _plan(NaturalMoment.NAT20, NaturalMoment.COMBAT)
	var p: Dictionary = _plan(NaturalMoment.NAT20, NaturalMoment.PANEL)
	assert_str(String(c["cue"])).is_equal("nat20_combat")
	assert_str(String(_plan(NaturalMoment.NAT1, NaturalMoment.COMBAT)["cue"])).is_equal("nat1_combat")
	assert_float(float(c["ring_px"])).is_less(float(p["ring_px"]))
	assert_int(int(c["sparks"])).is_less(int(p["sparks"]))


func test_reduce_motion_drops_everything_that_moves_and_keeps_the_colour() -> void:
	for context: StringName in [NaturalMoment.PANEL, NaturalMoment.FORTUNE, NaturalMoment.COMBAT]:
		for kind: StringName in [NaturalMoment.NAT20, NaturalMoment.NAT1]:
			var p: Dictionary = _plan(kind, context, {"reduce_motion": true})
			for key: String in MOTION_KEYS:
				assert_float(float(p[key])).override_failure_message("%s %s %s" % [context, kind, key]).is_equal(0.0)
			assert_str(String(p["look"])).is_equal(String(NaturalMoment.look(kind)))
			assert_str(String(p["cue"])).is_not_empty()
	assert_float(float(_plan(NaturalMoment.NAT20, NaturalMoment.PANEL, {"reduce_motion": true})["tint_alpha"])).is_greater(0.0)
	assert_float(float(_plan(NaturalMoment.NAT1, NaturalMoment.PANEL, {"reduce_motion": true})["desaturate"])).is_greater(0.0)


func test_reduce_flashing_softens_the_tint_eases_it_in_and_drops_the_flash() -> void:
	var full: Dictionary = _plan(NaturalMoment.NAT20, NaturalMoment.PANEL)
	var soft: Dictionary = _plan(NaturalMoment.NAT20, NaturalMoment.PANEL, {"reduce_flashing": true})
	assert_float(float(soft["tint_alpha"])).is_less(float(full["tint_alpha"]))
	assert_float(float(soft["tint_alpha"])).is_greater(0.0)
	assert_float(float(soft["tint_in_s"])).is_greater(0.0)
	assert_bool(bool(soft["flash"])).is_false()
	assert_bool(bool(full["flash"])).is_true()
	# It eases in from nothing instead of landing at full strength.
	assert_float(NaturalMoment.tint_at(0.0, soft)).is_equal(0.0)
	assert_float(NaturalMoment.tint_at(0.0, full)).is_equal_approx(float(full["tint_alpha"]), 0.0001)


func test_the_tint_is_never_a_full_screen_flash() -> void:
	for settings: Dictionary in [{}, {"reduce_flashing": true}]:
		var p: Dictionary = _plan(NaturalMoment.NAT20, NaturalMoment.PANEL, settings)
		var t: float = 0.0
		while t < 1.0:
			assert_float(NaturalMoment.tint_at(t, p)).is_less_equal(0.25)
			t += 0.02


func test_screen_shake_setting_scales_the_thud() -> void:
	var full: float = float(_plan(NaturalMoment.NAT1, NaturalMoment.COMBAT, {"screen_shake_pct": 100})["shake_px"])
	assert_float(full).is_greater(0.0)
	assert_float(float(_plan(NaturalMoment.NAT1, NaturalMoment.COMBAT, {"screen_shake_pct": 50})["shake_px"])).is_equal_approx(full * 0.5, 0.0001)
	assert_float(float(_plan(NaturalMoment.NAT1, NaturalMoment.COMBAT, {"screen_shake_pct": 0})["shake_px"])).is_equal(0.0)


func test_pop_is_whole_pixels_and_ends() -> void:
	var p: Dictionary = _plan(NaturalMoment.NAT20, NaturalMoment.PANEL)
	assert_int(NaturalMoment.pop_px_at(0.0, p)).is_equal(int(p["pop_px"]))
	assert_int(NaturalMoment.pop_px_at(float(p["pop_s"]), p)).is_equal(0)
	assert_int(NaturalMoment.pop_px_at(-0.1, p)).is_equal(0)
	var last: int = 99
	var t: float = 0.0
	while t < float(p["pop_s"]):
		var px: int = NaturalMoment.pop_px_at(t, p)
		assert_int(px).is_less_equal(last)
		last = px
		t += 0.01


func test_the_cracked_die_drops_after_its_delay_and_stays_down() -> void:
	var p: Dictionary = _plan(NaturalMoment.NAT1, NaturalMoment.PANEL)
	assert_int(NaturalMoment.drop_px_at(0.0, p)).is_equal(0)
	assert_int(NaturalMoment.drop_px_at(float(p["drop_delay_s"]), p)).is_equal(int(p["drop_px"]))
	assert_int(NaturalMoment.drop_px_at(10.0, p)).is_equal(int(p["drop_px"]))


func test_ring_opens_from_the_die_edge_and_goes() -> void:
	var p: Dictionary = _plan(NaturalMoment.NAT20, NaturalMoment.PANEL)
	assert_float(NaturalMoment.ring_radius_at(0.0, p, 32.0)).is_equal_approx(32.0, 0.001)
	var mid: float = NaturalMoment.ring_radius_at(float(p["ring_s"]) * 0.5, p, 32.0)
	assert_float(mid).is_between(32.0, float(p["ring_px"]))
	assert_float(NaturalMoment.ring_radius_at(float(p["ring_s"]), p, 32.0)).is_equal(0.0)
	assert_float(NaturalMoment.fade_at(0.0, p)).is_equal(1.0)
	assert_float(NaturalMoment.fade_at(float(p["ring_s"]), p)).is_equal(0.0)


func test_desaturation_starts_full_and_returns_to_colour() -> void:
	var p: Dictionary = _plan(NaturalMoment.NAT1, NaturalMoment.PANEL)
	assert_float(NaturalMoment.desaturate_at(0.0, p)).is_equal_approx(float(p["desaturate"]), 0.0001)
	assert_float(NaturalMoment.desaturate_at(float(p["desaturate_s"]), p)).is_equal(0.0)


func test_sparks_fly_from_the_centre_on_whole_pixels_and_expire() -> void:
	var p: Dictionary = _plan(NaturalMoment.NAT20, NaturalMoment.PANEL)
	var coins: int = 0
	for i: int in int(p["sparks"]):
		assert_vector(NaturalMoment.spark_offset(i, 0.0, p)).is_equal(Vector2.ZERO)
		var mid: Vector2 = NaturalMoment.spark_offset(i, float(p["spark_s"]) * 0.3, p)
		assert_vector(mid).is_equal(mid.round())
		assert_float(mid.length()).is_between(1.0, float(p["spark_travel_px"]) * 2.0)
		assert_vector(NaturalMoment.spark_offset(i, float(p["spark_s"]), p)).is_equal(Vector2.INF)
		if NaturalMoment.is_coin(i):
			coins += 1
	assert_int(coins).is_greater(0)
	assert_int(coins).is_less(int(p["sparks"]))


func test_same_inputs_give_the_same_shower() -> void:
	var p: Dictionary = _plan(NaturalMoment.NAT20, NaturalMoment.PANEL)
	for i: int in int(p["sparks"]):
		assert_vector(NaturalMoment.spark_offset(i, 0.2, p)).is_equal(NaturalMoment.spark_offset(i, 0.2, p))


func test_combat_moment_only_for_a_natural_crit_or_fumble() -> void:
	var crit := HitInfo.new()
	crit.is_crit = true
	crit.roll = _roll(20, &"attack")
	assert_str(String(HitFeedback.spark_style(crit))).is_equal("nat20")
	var widened := HitInfo.new()
	widened.is_crit = true
	widened.roll = _roll(18, &"attack")
	assert_str(String(HitFeedback.spark_style(widened))).is_equal("crit")
	var fumble := HitInfo.new()
	fumble.is_fumble = true
	fumble.roll = _roll(1, &"attack")
	assert_str(String(HitFeedback.spark_style(fumble))).is_equal("nat1")
	var no_roll := HitInfo.new()
	no_roll.is_crit = true
	assert_str(String(HitFeedback.spark_style(no_roll))).is_equal("crit")
	var plain := HitInfo.new()
	plain.roll = _roll(12, &"attack")
	assert_str(String(HitFeedback.spark_style(plain))).is_equal("normal")


func test_plaque_face_is_gold_for_20_and_pewter_for_1() -> void:
	assert_bool(VerdictPlaque.natural_face(NaturalMoment.NAT20).is_equal_approx(UiPalette.GOLD)).is_true()
	assert_bool(VerdictPlaque.natural_face(NaturalMoment.NAT1).is_equal_approx(UiPalette.PEWTER)).is_true()
	for kind: StringName in [NaturalMoment.NAT20, NaturalMoment.NAT1]:
		for safe: bool in [false, true]:
			var face: Color = VerdictPlaque.natural_face(kind, safe)
			assert_float(UiPalette.contrast_ratio(VerdictPlaque.text_colour(face), face)).is_greater_equal(4.5)


func test_the_popped_die_grows_by_whole_pixels_about_its_middle() -> void:
	var body: Image = D20Glyph.body_image(64, &"crit")
	var grown: Image = D20Glyph.stretched(body, 4)
	assert_int(grown.get_width()).is_equal(68)
	assert_int(grown.get_height()).is_equal(68)
	# Corners of the outline are where they were, moved out with the edges.
	assert_bool(grown.get_pixel(0, 0).is_equal_approx(body.get_pixel(0, 0))).is_true()
	assert_bool(grown.get_pixel(67, 67).is_equal_approx(body.get_pixel(63, 63))).is_true()
	# Every pixel is a pixel of the sprite: nothing is blended.
	var seen: Dictionary = {}
	for y: int in 64:
		for x: int in 64:
			seen[body.get_pixel(x, y).to_html()] = true
	for y: int in 68:
		for x: int in 68:
			assert_bool(seen.has(grown.get_pixel(x, y).to_html())).is_true()
	assert_int(D20Glyph.stretched(body, 0).get_width()).is_equal(64)
