extends GdUnitTestSuite
## Non-boss tell presentation (scorecard lane room-readability): TellStyle
## parsing and threat types, the TellRim state machine following the real
## telegraph time (including an assist multiplier), Reduce flashing, the
## Telegraph driving the rim, and the aim line maths.

const CFG_PATH: String = "res://data/balance/enemies.json"
const DT: float = 1.0 / 60.0


static func _shipped_block() -> Dictionary:
	var parsed: Variant = JSON.parse_string(FileAccess.get_file_as_string(CFG_PATH))
	return (parsed as Dictionary).get("enemies", {}).get("tells", {}) if parsed is Dictionary else {}


static func _run(rim: TellRim, seconds: float) -> void:
	var left: float = seconds
	while left > 0.0:
		rim.tick(minf(DT, left))
		left -= DT


func test_threat_types_cover_every_kind() -> void:
	for k: StringName in [&"melee", &"hook", &"emerge", &"charge", &"line_dash", &"blink", &"cone"]:
		assert_str(String(TellStyle.threat_type(k))).is_equal("melee")
	for k: StringName in [&"projectile", &"shockwave"]:
		assert_str(String(TellStyle.threat_type(k))).is_equal("ranged")
	for k: StringName in [&"lob", &"die", &"ground_aoe", &"ring", &"something_new"]:
		assert_str(String(TellStyle.threat_type(k))).is_equal("area")


func test_shipped_style_uses_three_distinct_palette_colours() -> void:
	var s := TellStyle.new(_shipped_block())
	assert_bool(s.enabled).is_true()
	var seen: Array[Color] = []
	for t: StringName in [TellStyle.MELEE, TellStyle.RANGED, TellStyle.AREA]:
		var c: Color = s.colour(t)
		assert_bool(seen.has(c)).is_false()
		seen.append(c)
	assert_bool(s.colour(TellStyle.MELEE).is_equal_approx(EnemyPalette.EMBER_RED)).is_true()
	assert_bool(s.colour(TellStyle.RANGED).is_equal_approx(EnemyPalette.FLAME)).is_true()
	assert_bool(s.colour(TellStyle.AREA).is_equal_approx(EnemyPalette.SPARK)).is_true()
	assert_int(s.imminent_rim_px).is_greater(s.rim_px)


func test_bad_values_fall_back_or_clamp() -> void:
	var s := TellStyle.new({"colours": {"melee": 12, "area": "#zzzzzz"}, "rim_px": 9, "imminent_rim_px": 0, "pulse_hz": 99, "imminent_share": -1})
	assert_bool(s.colour(TellStyle.MELEE).is_equal_approx(Color("#B3322F"))).is_true()
	assert_int(s.rim_px).is_equal(3)
	assert_int(s.imminent_rim_px).is_equal(3)
	assert_float(s.pulse_hz).is_equal(15.0)
	assert_float(s.imminent_share).is_equal(0.0)


func test_legacy_or_disabled_style_is_off() -> void:
	assert_bool(TellStyle.new({}, {"readability_legacy": true}).enabled).is_false()
	assert_bool(TellStyle.new({"enabled": false}).enabled).is_false()


func test_rim_winds_up_then_turns_imminent_then_ends_on_release() -> void:
	var style := TellStyle.new({"imminent_share": 0.25, "imminent_min_s": 0.1, "rim_px": 1, "imminent_rim_px": 2, "pulse_hz": 0})
	var rim := TellRim.new(style)
	assert_bool(rim.is_active()).is_false()
	assert_int(rim.width_px()).is_equal(0)
	rim.begin(0.8, TellStyle.RANGED)
	assert_int(rim.phase).is_equal(TellRim.Phase.WIND)
	assert_int(rim.width_px()).is_equal(1)
	assert_bool(rim.colour().is_equal_approx(style.colour(TellStyle.RANGED))).is_true()
	_run(rim, 0.55)
	assert_int(rim.phase).is_equal(TellRim.Phase.WIND)
	_run(rim, 0.1)
	assert_int(rim.phase).is_equal(TellRim.Phase.IMMINENT)
	assert_int(rim.width_px()).is_equal(2)
	# A release that comes late keeps the rim on until it arrives.
	_run(rim, 0.5)
	assert_bool(rim.is_active()).is_true()
	rim.end()
	assert_bool(rim.is_active()).is_false()
	assert_float(rim.colour().a).is_equal(0.0)


func test_rim_follows_an_assisted_longer_tell() -> void:
	# Gentle Nights multiplies the tell the brain hands to the body (x1.5 here).
	var style := TellStyle.new({"imminent_share": 0.35, "imminent_min_s": 0.15})
	var base_s: float = 0.4
	var rim := TellRim.new(style)
	rim.begin(base_s * 1.5, TellStyle.MELEE)
	# Past the unassisted length's imminent point, still winding up.
	_run(rim, base_s * 0.85)
	assert_bool(rim.is_active()).is_true()
	assert_int(rim.phase).is_equal(TellRim.Phase.WIND)
	assert_float(rim.progress()).is_between(0.55, 0.6)
	_run(rim, base_s * 0.25)
	assert_int(rim.phase).is_equal(TellRim.Phase.IMMINENT)


func test_short_tell_still_gets_the_imminent_floor() -> void:
	var style := TellStyle.new({"imminent_share": 0.1, "imminent_min_s": 0.15})
	assert_float(style.imminent_s(0.4)).is_equal_approx(0.15, 0.0001)
	assert_float(style.imminent_s(2.0)).is_equal_approx(0.2, 0.0001)
	assert_float(style.imminent_s(0.1)).is_equal_approx(0.1, 0.0001)


func test_hit_stop_holds_the_rim() -> void:
	var rim := TellRim.new(TellStyle.new())
	rim.begin(0.5, TellStyle.MELEE)
	rim.tick(0.0)
	rim.tick(-1.0)
	assert_float(rim.t).is_equal(0.0)


func test_imminent_pulse_and_reduce_flashing() -> void:
	var style := TellStyle.new({"pulse_hz": 6.0, "imminent_share": 1.0})
	var rim := TellRim.new(style)
	rim.begin(1.0, TellStyle.MELEE)
	var bright: int = 0
	for i: int in 60:
		rim.tick(DT)
		if rim.pulse_on():
			bright += 1
			assert_bool(rim.colour().is_equal_approx(TellRim.CANDLE)).is_true()
	assert_int(bright).is_between(20, 40)
	var calm := TellRim.new(TellStyle.new({"pulse_hz": 6.0, "imminent_share": 1.0}, {"reduce_flashing": true}))
	calm.begin(1.0, TellStyle.MELEE)
	for i: int in 60:
		calm.tick(DT)
		assert_bool(calm.pulse_on()).is_false()
	assert_int(calm.width_px()).is_equal(calm._style.imminent_rim_px)


func test_telegraph_drives_rim_and_threat_shape() -> void:
	var tel: Telegraph = auto_free(Telegraph.new())
	tel.style = TellStyle.new({"pulse_hz": 0})
	tel.begin(0.6, &"", &"projectile")
	assert_bool(tel.styled()).is_true()
	assert_str(String(tel.threat)).is_equal("ranged")
	assert_bool(tel.rim.is_active()).is_true()
	assert_bool(tel.tell_colour().is_equal_approx(tel.style.colour(TellStyle.RANGED))).is_true()
	for i: int in 40:
		tel.tick(DT)
	assert_bool(tel.imminent()).is_true()
	tel.end()
	assert_bool(tel.rim.is_active()).is_false()
	assert_bool(tel.is_active()).is_false()


func test_unstyled_telegraph_keeps_the_old_look() -> void:
	var tel: Telegraph = auto_free(Telegraph.new())
	tel.begin(0.6, &"", &"lob")
	assert_bool(tel.styled()).is_false()
	assert_object(tel.rim).is_null()
	assert_bool(tel.tell_colour().is_equal_approx(EnemyPalette.TELL)).is_true()


func test_dash_segments_tile_the_line() -> void:
	var segs: Array[Vector2] = TellMarks.dash_segments(30.0, 5.0, 0.0)
	assert_int(segs.size()).is_equal(3)
	assert_vector(segs[0]).is_equal(Vector2(0, 5))
	assert_vector(segs[2]).is_equal(Vector2(20, 25))
	var marched: Array[Vector2] = TellMarks.dash_segments(30.0, 5.0, 3.0)
	assert_vector(marched[0]).is_equal(Vector2(3, 8))
	for s: Vector2 in marched:
		assert_float(s.x).is_greater_equal(0.0)
		assert_float(s.y).is_less_equal(30.0)
	assert_int(TellMarks.dash_segments(0.0, 5.0, 0.0).size()).is_equal(0)


func test_reticle_closes_over_the_tell() -> void:
	assert_float(TellMarks.reticle_radius(0.0, 9.0)).is_equal(18.0)
	assert_float(TellMarks.reticle_radius(1.0, 9.0)).is_equal(9.0)
	assert_float(TellMarks.reticle_radius(4.0, 9.0)).is_equal(9.0)
