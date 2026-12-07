extends GdUnitTestSuite
## TitleThreat: the cellar's beats under the title. The same seed gives the
## same night; calm, a hint, calm, the big beat; reduced motion never
## rattles; Reduce flashing asks for no lightning and fades the glimpse.
## The large-scale threat: the underglow never goes dark and swells before
## a beat, the first big beat comes early, a pulse runs the cracks, puddles
## ring, tendrils come out and go back in whole steps, windows turn green,
## the sign swings and the logo takes the green.

const STEP: float = 1.0 / 30.0
const CFG: Dictionary = {"first_s": 2.0, "calm_s": [3.0, 5.0]}


func _threat(seed_value: int, reduced: bool = false, flashes: bool = true) -> TitleThreat:
	var r := RandomNumberGenerator.new()
	r.seed = seed_value
	var t := TitleThreat.new(r)
	t.configure(CFG, reduced, flashes)
	return t


# Runs a night: every strike asked for is answered, as the title does.
func _run(t: TitleThreat, seconds: float) -> Array[String]:
	var log: Array[String] = []
	for i: int in int(seconds / STEP):
		t.step(STEP)
		for e: StringName in t.events.duplicate():
			log.append("%d:%s" % [i, e])
			if e == TitleThreat.EV_STRIKE:
				t.on_lightning()
	return log


func test_same_seed_same_night() -> void:
	var a: Array[String] = _run(_threat(7), 90.0)
	var b: Array[String] = _run(_threat(7), 90.0)
	assert_array(a).is_equal(b)
	assert_int(a.size()).is_greater(6)


func test_other_seed_other_night() -> void:
	assert_array(_run(_threat(7), 90.0)).is_not_equal(_run(_threat(8), 90.0))


func test_rhythm_is_hint_then_big() -> void:
	var t: TitleThreat = _threat(3)
	_run(t, 120.0)
	assert_int(t.history.size()).is_greater_equal(6)
	for i: int in t.history.size():
		if i % 2 == 1:
			assert_int(t.history[i]).is_equal(TitleThreat.Beat.BIG)
		else:
			assert_bool(t.history[i] in TitleThreat.HINTS).is_true()
	# The hints take turns, in their fixed order.
	assert_int(t.history[0]).is_equal(TitleThreat.Beat.EYES)
	assert_int(t.history[2]).is_equal(TitleThreat.Beat.TENDRILS)
	assert_int(t.history[4]).is_equal(TitleThreat.Beat.WINDOW)


func test_nothing_before_the_first_calm_ends() -> void:
	var t: TitleThreat = _threat(3)
	assert_array(_run(t, 1.9)).is_empty()
	assert_int(t.beat()).is_equal(TitleThreat.Beat.CALM)


func test_big_beat_thuds_growls_strikes_and_slams() -> void:
	var t: TitleThreat = _threat(5)
	t.force(&"big")
	var names: Array[String] = ["0:thud"]
	for e: String in _run(t, 4.0):
		names.append(e)
	var order: Array[String] = []
	for e: String in names:
		order.append(e.get_slice(":", 1))
	assert_array(order).is_equal(["thud", "growl", "thud", "strike", "slam"])
	assert_float(t.peek_alpha()).is_equal(0.0)


func test_peek_lasts_only_the_flash() -> void:
	var t: TitleThreat = _threat(5)
	t.force(&"peek")
	assert_float(t.peek_alpha()).is_equal(1.0)
	assert_int(t.glow_level()).is_equal(TitleCellarArt.MAX_GLOW)
	t.step(t.peek_flash_s * 0.5)
	assert_float(t.peek_alpha()).is_equal(1.0)
	t.step(t.peek_flash_s)
	assert_float(t.peek_alpha()).is_equal(0.0)
	assert_bool(t.events.has(TitleThreat.EV_SLAM)).is_true()


func test_reduce_flashing_asks_for_no_strike_and_fades_in_steps() -> void:
	var t: TitleThreat = _threat(5, false, false)
	t.force(&"big")
	var seen: Dictionary = {}
	for i: int in int(8.0 / STEP):
		t.step(STEP)
		assert_bool(t.events.has(TitleThreat.EV_STRIKE)).is_false()
		seen[snappedf(t.peek_alpha(), 0.01)] = true
	# Whole steps only: 0, 0.25, 0.5, 0.75, 1.
	assert_array(seen.keys()).contains_exactly_in_any_order([0.0, 0.25, 0.5, 0.75, 1.0])


func test_slow_alpha_is_stepped() -> void:
	assert_float(TitleThreat.slow_alpha(-0.1, 1.0, 1.0, 1.0, 4)).is_equal(0.0)
	assert_float(TitleThreat.slow_alpha(0.1, 1.0, 1.0, 1.0, 4)).is_equal(0.25)
	assert_float(TitleThreat.slow_alpha(0.6, 1.0, 1.0, 1.0, 4)).is_equal(0.75)
	assert_float(TitleThreat.slow_alpha(1.5, 1.0, 1.0, 1.0, 4)).is_equal(1.0)
	assert_float(TitleThreat.slow_alpha(2.9, 1.0, 1.0, 1.0, 4)).is_equal(0.25)
	assert_float(TitleThreat.slow_alpha(3.0, 1.0, 1.0, 1.0, 4)).is_equal(0.0)


func test_reduced_motion_never_rattles() -> void:
	var t: TitleThreat = _threat(9, true, true)
	for i: int in int(120.0 / STEP):
		t.step(STEP)
		for e: StringName in t.events.duplicate():
			if e == TitleThreat.EV_STRIKE:
				t.on_lightning()
		assert_that(t.leaf_offsets()).is_equal(Vector2i.ZERO)
		assert_int(t.lantern_dx()).is_equal(0)
		assert_float(t.dust_age()).is_equal(-1.0)
		assert_array(t.rats()).is_empty()
		assert_int(t.sign_dx()).is_equal(0)
		assert_int(t.ripple_ring()).is_equal(-1)
		assert_float(t.tendril_reach()).is_equal(0.0)
		assert_float(t.crack_head()).is_equal(-1.0)
		assert_float(t.logo_gutter()).is_equal(1.0)
	assert_bool(t.history.has(TitleThreat.Beat.RATS)).is_false()
	assert_bool(t.history.has(TitleThreat.Beat.TENDRILS)).is_false()
	assert_bool(t.history.has(TitleThreat.Beat.WINDOW)).is_true()
	assert_bool(t.history.has(TitleThreat.Beat.BIG)).is_true()


func test_jolt_lifts_the_doors_by_whole_pixels_then_settles() -> void:
	var t: TitleThreat = _threat(1)
	t.force(&"jolt")
	assert_that(t.leaf_offsets()).is_equal(Vector2i(-1, -2))
	assert_int(t.glow_level()).is_equal(TitleCellarArt.MAX_GLOW)
	t.step(1.0)
	assert_that(t.leaf_offsets()).is_equal(Vector2i.ZERO)
	# The lantern is still swinging after the doors settle.
	assert_bool(t.dust_age() < 0.0).is_true()
	t.step(2.0)
	assert_int(t.lantern_dx()).is_equal(0)


func test_lightning_puts_the_eyes_out() -> void:
	var t: TitleThreat = _threat(1)
	t.peek_storm_chance = 0.0
	t.force(&"eyes")
	var open: int = 0
	for s: int in t.eye_spots:
		if t.eye_state(s) == TitleThreat.Eye.OPEN:
			open += 1
	assert_int(open).is_greater_equal(1)
	t.on_lightning()
	for s: int in t.eye_spots:
		assert_int(t.eye_state(s)).is_equal(TitleThreat.Eye.SHUT)


func test_eye_opens_blinks_and_shuts() -> void:
	assert_int(TitleThreat.eye_at(-0.1, 2.0, 1.0, 0.1, 0.1)).is_equal(TitleThreat.Eye.SHUT)
	assert_int(TitleThreat.eye_at(0.05, 2.0, 1.0, 0.1, 0.1)).is_equal(TitleThreat.Eye.HALF)
	assert_int(TitleThreat.eye_at(0.5, 2.0, 1.0, 0.1, 0.1)).is_equal(TitleThreat.Eye.OPEN)
	assert_int(TitleThreat.eye_at(1.15, 2.0, 1.0, 0.1, 0.1)).is_equal(TitleThreat.Eye.SHUT)
	assert_int(TitleThreat.eye_at(1.5, 2.0, 1.0, 0.1, 0.1)).is_equal(TitleThreat.Eye.OPEN)
	assert_int(TitleThreat.eye_at(2.15, 2.0, 1.0, 0.1, 0.1)).is_equal(TitleThreat.Eye.HALF)
	assert_int(TitleThreat.eye_at(2.3, 2.0, 1.0, 0.1, 0.1)).is_equal(TitleThreat.Eye.SHUT)


func test_rats_run_left_on_whole_pixels_and_are_gone() -> void:
	var t: TitleThreat = _threat(2)
	t.force(&"rats")
	var last_x: int = 9999
	var seen: bool = false
	for i: int in int(4.0 / STEP):
		t.step(STEP)
		for r: Vector3i in t.rats().slice(0, 1):
			seen = true
			assert_int(r.x).is_less_equal(last_x)
			last_x = r.x
			assert_bool(r.z == 0 or r.z == 1).is_true()
	assert_bool(seen).is_true()
	assert_array(t.rats()).is_empty()


func test_rat_pauses_to_sniff() -> void:
	var to_pause: float = (TitleThreat.RAT_FROM_X - TitleThreat.RAT_PAUSE_X) / 40.0
	assert_float(TitleThreat.rat_x(to_pause + 0.1, 40.0, 0.5)).is_equal(TitleThreat.RAT_PAUSE_X)
	assert_float(TitleThreat.rat_x(to_pause + 0.6, 40.0, 0.5)).is_less(TitleThreat.RAT_PAUSE_X)
	assert_float(TitleThreat.rat_x(99.0, 40.0, 0.5)).is_equal(TitleThreat.RAT_TO_X)
	assert_float(TitleThreat.rat_x(99.0, 40.0, 0.0)).is_equal(TitleThreat.RAT_TO_X)


func test_glow_breathes_in_whole_levels() -> void:
	var pattern: PackedInt32Array = [1, 2, 3, 2]
	assert_int(TitleThreat.glow_base(0.0, pattern, 4.0)).is_equal(1)
	assert_int(TitleThreat.glow_base(1.5, pattern, 4.0)).is_equal(2)
	assert_int(TitleThreat.glow_base(2.5, pattern, 4.0)).is_equal(3)
	assert_int(TitleThreat.glow_base(4.1, pattern, 4.0)).is_equal(1)
	assert_int(TitleThreat.glow_base(1.0, PackedInt32Array(), 4.0)).is_equal(0)
	var t: TitleThreat = _threat(4)
	for i: int in 600:
		t.step(STEP)
		assert_int(t.glow_level()).is_between(0, TitleCellarArt.MAX_GLOW)


func test_disabled_does_nothing() -> void:
	var r := RandomNumberGenerator.new()
	var t := TitleThreat.new(r)
	t.configure({"enabled": false}, false, true)
	assert_array(_run(t, 60.0)).is_empty()
	assert_int(t.glow_level()).is_equal(0)


func test_art_maps_are_rectangular_and_use_known_characters() -> void:
	for map: PackedStringArray in [TitleCellarArt.HATCH_FRAME, TitleCellarArt.LEAF_LEFT, TitleCellarArt.LEAF_RIGHT,
			TitleCellarArt.PEEK_LEFT, TitleCellarArt.PEEK_RIGHT, TitleCellarArt.LURKER, TitleCellarArt.CLAWS_LEFT,
			TitleCellarArt.CLAWS_RIGHT, TitleCellarArt.CHEEK, TitleCellarArt.POOL, TitleCellarArt.REFLECTION,
			TitleCellarArt.GRATE, TitleCellarArt.EYES_HALF, TitleCellarArt.EYES_OPEN, TitleCellarArt.RAT_A, TitleCellarArt.RAT_B]:
		for row: String in map:
			assert_int(row.length()).is_equal(map[0].length())
			for i: int in row.length():
				assert_bool(row[i] == "." or TitleCellarArt.PALETTE.has(row[i]) or TitleCellarArt.GLOW.has(row[i])).is_true()
	for k: String in TitleCellarArt.GLOW:
		assert_int(TitleCellarArt.GLOW[k].length()).is_equal(TitleCellarArt.MAX_GLOW + 1)
	var img: Image = TitleCellarArt.image(TitleCellarArt.GRATE, 3)
	assert_that(img.get_size()).is_equal(Vector2i(20, 13))
	assert_bool(TitleCellarArt.glows(TitleCellarArt.GRATE)).is_true()
	assert_bool(TitleCellarArt.glows(TitleCellarArt.RAT_A)).is_false()


# The threat at the size of the picture.

const NIGHT: Dictionary = {"first_s": 3.0, "first_big_by_s": 12.0, "calm_s": [6.0, 11.0]}


func _night(seed_value: int, reduced: bool = false, flashes: bool = true) -> TitleThreat:
	var r := RandomNumberGenerator.new()
	r.seed = seed_value
	var t := TitleThreat.new(r)
	t.configure(NIGHT, reduced, flashes)
	return t


func test_first_hint_and_first_big_beat_come_early() -> void:
	for seed_value: int in [1, 2, 3, 40417, 99]:
		var t: TitleThreat = _night(seed_value)
		var first_hint_s: float = -1.0
		var first_big_s: float = -1.0
		for i: int in int(20.0 / STEP):
			t.step(STEP)
			for e: StringName in t.events.duplicate():
				if e == TitleThreat.EV_STRIKE:
					t.on_lightning()
			if first_hint_s < 0.0 and not t.history.is_empty():
				first_hint_s = float(i) * STEP
			if first_big_s < 0.0 and t.history.has(TitleThreat.Beat.BIG):
				first_big_s = float(i) * STEP
		assert_float(first_hint_s).is_between(2.9, 4.0)
		assert_float(first_big_s).is_between(6.0, 15.0)


func test_later_calms_are_not_cut_short() -> void:
	var t: TitleThreat = _night(6)
	var starts: Array[float] = []
	var ends: Array[float] = []
	var was: TitleThreat.Beat = TitleThreat.Beat.CALM
	for i: int in int(90.0 / STEP):
		t.step(STEP)
		for e: StringName in t.events.duplicate():
			if e == TitleThreat.EV_STRIKE:
				t.on_lightning()
		if t.beat() != was:
			if t.beat() == TitleThreat.Beat.CALM:
				ends.append(float(i) * STEP)
			else:
				starts.append(float(i) * STEP)
			was = t.beat()
	# From the second calm on, every calm lasts at least calm_s[0].
	assert_int(starts.size()).is_greater_equal(4)
	for k: int in range(2, mini(starts.size(), ends.size() + 1)):
		assert_float(starts[k] - ends[k - 1]).is_greater_equal(5.9)


func test_underglow_never_goes_dark_and_swells_before_a_beat() -> void:
	var t: TitleThreat = _night(3)
	var before_big: int = -1
	var before_hint: int = -1
	var last: int = 0
	for i: int in int(40.0 / STEP):
		var n: int = t.history.size()
		last = t.under_level()
		t.step(STEP)
		for e: StringName in t.events.duplicate():
			if e == TitleThreat.EV_STRIKE:
				t.on_lightning()
		assert_int(t.under_level()).is_between(1, TitleThreat.MAX_UNDER)
		if t.history.size() > n:
			if t.history[n] == TitleThreat.Beat.BIG and before_big < 0:
				before_big = last
			elif t.history[n] != TitleThreat.Beat.BIG and before_hint < 0:
				before_hint = last
	assert_int(before_hint).is_equal(t.under_build_hint)
	assert_int(before_big).is_equal(t.under_build_big)


func test_build_level_climbs_in_whole_levels() -> void:
	assert_int(TitleThreat.build_level(5.0, 3.0, 1, 4)).is_equal(1)
	assert_int(TitleThreat.build_level(2.9, 3.0, 1, 4)).is_equal(2)
	assert_int(TitleThreat.build_level(1.5, 3.0, 1, 4)).is_equal(3)
	assert_int(TitleThreat.build_level(0.1, 3.0, 1, 4)).is_equal(4)
	assert_int(TitleThreat.build_level(0.0, 3.0, 2, 4)).is_equal(4)
	# Never below the breath, and no swell without a build time.
	assert_int(TitleThreat.build_level(0.1, 3.0, 4, 3)).is_equal(4)
	assert_int(TitleThreat.build_level(0.1, 0.0, 1, 4)).is_equal(1)


func test_big_beat_holds_the_underglow_at_the_top_until_the_strike() -> void:
	var t: TitleThreat = _threat(5)
	t.force(&"big")
	for i: int in int(t.strike_s / STEP) - 1:
		t.step(STEP)
		assert_int(t.under_level()).is_equal(TitleThreat.MAX_UNDER)
	# Afterwards it falls back a level at a time.
	var seen: Dictionary = {}
	for i: int in int(8.0 / STEP):
		t.step(STEP)
		for e: StringName in t.events.duplicate():
			if e == TitleThreat.EV_STRIKE:
				t.on_lightning()
		seen[t.under_level()] = true
	assert_bool(seen.has(4) and seen.has(3)).is_true()


func test_a_pulse_runs_out_along_the_cracks_then_they_fade() -> void:
	var t: TitleThreat = _threat(5)
	assert_float(t.crack_reach()).is_equal_approx(t.crack_rest, 0.001)
	assert_float(t.crack_head()).is_equal(-1.0)
	t.force(&"big")
	var last: float = 0.0
	for i: int in int(t.crack_pulse_s / STEP) - 1:
		t.step(STEP)
		assert_float(t.crack_head()).is_greater_equal(last)
		last = t.crack_head()
	assert_float(last).is_greater(0.8)
	t.step(STEP * 3.0)
	assert_float(t.crack_head()).is_equal(-1.0)
	assert_float(t.crack_reach()).is_equal(1.0)
	# Long after the beat only the stub is left.
	t.peek_storm_chance = 0.0
	t.calm_s = Vector2(60.0, 60.0)
	_run(t, 14.0)
	assert_int(t.beat()).is_equal(TitleThreat.Beat.CALM)
	assert_float(t.crack_reach()).is_less(0.3)


func test_crack_rest_grows_with_the_underglow() -> void:
	assert_float(TitleThreat.crack_rest_for(0, 0.1, 0.4)).is_equal(0.0)
	assert_float(TitleThreat.crack_rest_for(1, 0.1, 0.4)).is_equal_approx(0.1, 0.001)
	assert_float(TitleThreat.crack_rest_for(2, 0.1, 0.4)).is_equal_approx(0.1, 0.001)
	assert_float(TitleThreat.crack_rest_for(3, 0.1, 0.4)).is_equal_approx(0.25, 0.001)
	assert_float(TitleThreat.crack_rest_for(5, 0.1, 0.4)).is_equal_approx(0.4, 0.001)


func test_reduced_motion_fills_the_cracks_slowly_with_no_pulse() -> void:
	var t: TitleThreat = _threat(5, true, true)
	t.force(&"big")
	t.step(STEP)
	assert_float(t.crack_head()).is_equal(-1.0)
	assert_float(t.crack_reach()).is_less(0.5)
	for i: int in int(1.5 / STEP):
		t.step(STEP)
	assert_float(t.crack_reach()).is_greater(0.7)


func test_puddles_ring_on_a_thud() -> void:
	assert_int(TitleThreat.ring_at(-1.0, 0.1, 5)).is_equal(-1)
	assert_int(TitleThreat.ring_at(0.0, 0.1, 5)).is_equal(0)
	assert_int(TitleThreat.ring_at(0.25, 0.1, 5)).is_equal(2)
	assert_int(TitleThreat.ring_at(0.5, 0.1, 5)).is_equal(-1)
	var t: TitleThreat = _threat(1)
	assert_int(t.ripple_ring()).is_equal(-1)
	t.force(&"jolt")
	assert_int(t.ripple_ring()).is_equal(0)
	t.step(t.ripple_step_s * float(t.ripple_rings) + 0.1)
	assert_int(t.ripple_ring()).is_equal(-1)


func test_tendrils_come_out_and_go_back_in_whole_steps() -> void:
	assert_float(TitleThreat.tendril_at(-0.1, 1.0, 1.0, 1.0, 4)).is_equal(0.0)
	assert_float(TitleThreat.tendril_at(0.05, 1.0, 1.0, 1.0, 4)).is_equal(0.25)
	assert_float(TitleThreat.tendril_at(1.5, 1.0, 1.0, 1.0, 4)).is_equal(1.0)
	assert_float(TitleThreat.tendril_at(2.9, 1.0, 1.0, 1.0, 4)).is_equal(0.25)
	assert_float(TitleThreat.tendril_at(3.0, 1.0, 1.0, 1.0, 4)).is_equal(0.0)
	var t: TitleThreat = _threat(2)
	t.force(&"tendrils")
	assert_int(t.beat()).is_equal(TitleThreat.Beat.TENDRILS)
	var seen: Dictionary = {}
	var peak: float = 0.0
	for i: int in int(4.0 / STEP):
		t.step(STEP)
		var r: float = t.tendril_reach()
		peak = maxf(peak, r)
		seen[snappedf(r * float(t.tendril_steps), 0.001)] = true
	assert_float(peak).is_equal(1.0)
	for k: float in seen.keys():
		assert_float(k).is_equal_approx(roundf(k), 0.001)
	assert_float(t.tendril_reach()).is_equal(0.0)
	assert_int(t.beat()).is_equal(TitleThreat.Beat.CALM)


func test_a_window_burns_green_and_goes_back() -> void:
	assert_float(TitleThreat.green_at(-0.1, 1.0, 0.1)).is_equal(0.0)
	assert_float(TitleThreat.green_at(0.05, 1.0, 0.1)).is_equal(1.0)
	assert_float(TitleThreat.green_at(0.15, 1.0, 0.1)).is_equal(0.0)
	assert_float(TitleThreat.green_at(0.5, 1.0, 0.1)).is_equal(1.0)
	assert_float(TitleThreat.green_at(0.85, 1.0, 0.1)).is_equal(0.0)
	assert_float(TitleThreat.green_at(0.95, 1.0, 0.1)).is_equal(1.0)
	assert_float(TitleThreat.green_at(1.0, 1.0, 0.1)).is_equal(0.0)
	var t: TitleThreat = _threat(2)
	t.force(&"window")
	var lit: int = 0
	for i: int in t.window_count:
		if t.window_green(i) > 0.0:
			lit += 1
	assert_int(lit).is_equal(1)
	_run(t, t.window_on_s + 0.2)
	for i: int in t.window_count:
		assert_float(t.window_green(i)).is_equal(0.0)
	assert_int(t.beat()).is_equal(TitleThreat.Beat.CALM)


func test_green_window_fades_in_steps_under_reduce_flashing() -> void:
	var t: TitleThreat = _threat(2, false, false)
	t.force(&"window")
	var seen: Dictionary = {}
	for i: int in int(4.0 / STEP):
		t.step(STEP)
		for w: int in t.window_count:
			seen[snappedf(t.window_green(w), 0.01)] = true
	assert_array(seen.keys()).contains_exactly_in_any_order([0.0, 0.25, 0.5, 0.75, 1.0])


func test_big_beat_turns_both_windows_and_sends_tendrils() -> void:
	var t: TitleThreat = _threat(5)
	t.force(&"big")
	var green: Dictionary = {}
	var tendrils: bool = false
	var rats: int = 0
	for i: int in int(4.0 / STEP):
		t.step(STEP)
		for e: StringName in t.events.duplicate():
			if e == TitleThreat.EV_STRIKE:
				t.on_lightning()
		for w: int in t.window_count:
			if t.window_green(w) > 0.0:
				green[w] = true
		tendrils = tendrils or t.tendril_reach() > 0.0
		rats = maxi(rats, t.rats().size())
	assert_int(green.size()).is_equal(t.window_count)
	assert_bool(tendrils).is_true()
	assert_int(rats).is_greater_equal(2)


func test_natural_big_beat_announces_itself() -> void:
	var t: TitleThreat = _threat(3)
	var log: Array[String] = _run(t, 30.0)
	var names: Array[String] = []
	for e: String in log:
		names.append(e.get_slice(":", 1))
	var at: int = names.find("big")
	assert_int(at).is_greater_equal(0)
	assert_str(names[at + 1]).is_equal("thud")


func test_shadow_is_whole_on_a_flash_and_rises_slowly_without() -> void:
	assert_float(TitleThreat.slow_rise(-0.1, 1.0, 1.0, 1.0)).is_equal(0.0)
	assert_float(TitleThreat.slow_rise(0.5, 1.0, 1.0, 1.0)).is_equal(0.5)
	assert_float(TitleThreat.slow_rise(1.5, 1.0, 1.0, 1.0)).is_equal(1.0)
	assert_float(TitleThreat.slow_rise(2.75, 1.0, 1.0, 1.0)).is_equal(0.25)
	assert_float(TitleThreat.slow_rise(3.0, 1.0, 1.0, 1.0)).is_equal(0.0)
	var t: TitleThreat = _threat(5)
	assert_float(t.shadow_amount()).is_equal(0.0)
	t.force(&"peek")
	assert_float(t.shadow_amount()).is_equal(1.0)
	assert_bool(t.shadow_slow()).is_false()
	var slow: TitleThreat = _threat(5, false, false)
	slow.force(&"shadow")
	assert_bool(slow.shadow_slow()).is_true()
	var last: float = 0.0
	for i: int in int(slow.peek_fade_in_s / STEP) - 1:
		slow.step(STEP)
		# No jump: it climbs a little each step.
		assert_float(slow.shadow_amount() - last).is_between(0.0, 0.1)
		last = slow.shadow_amount()
	assert_float(last).is_greater(0.8)


func test_sign_swings_by_whole_pixels_and_settles() -> void:
	var t: TitleThreat = _threat(1)
	assert_int(t.sign_dx()).is_equal(0)
	t.force(&"big")
	assert_int(t.sign_dx()).is_equal(TitleThreat.SIGN_SWING[0])
	var moved: bool = false
	for i: int in int(1.2 / STEP):
		t.step(STEP)
		moved = moved or t.sign_dx() < 0
		assert_int(absi(t.sign_dx())).is_less_equal(2)
	assert_bool(moved).is_true()
	# A plain jolt (no big beat) leaves the sign alone.
	var j: TitleThreat = _threat(1)
	j.force(&"jolt")
	assert_int(j.sign_dx()).is_equal(0)


func test_logo_takes_the_green_and_its_glow_gutters() -> void:
	var t: TitleThreat = _threat(5)
	assert_int(t.logo_under()).is_equal(0)
	assert_float(t.logo_gutter()).is_equal(1.0)
	t.force(&"big")
	assert_int(t.logo_under()).is_equal(1)
	assert_float(t.logo_gutter()).is_less(1.0)
	var deepest: int = 0
	for i: int in int(3.0 / STEP):
		t.step(STEP)
		for e: StringName in t.events.duplicate():
			if e == TitleThreat.EV_STRIKE:
				t.on_lightning()
		deepest = maxi(deepest, t.logo_under())
	assert_int(deepest).is_equal(2)
	_run(t, t.logo_under_s + 1.0)
	assert_int(t.logo_under()).is_equal(0)
	assert_float(t.logo_gutter()).is_equal(1.0)
	# The gutter pattern never flashes more than three times a second.
	var dips: int = 0
	for i: int in range(1, TitleThreat.LOGO_GUTTER.size()):
		if TitleThreat.LOGO_GUTTER[i] < 0.5 and TitleThreat.LOGO_GUTTER[i - 1] >= 0.5:
			dips += 1
	assert_int(dips + (1 if TitleThreat.LOGO_GUTTER[0] < 0.5 else 0)).is_less_equal(2)


func test_reduce_flashing_never_gutters_the_logo() -> void:
	var t: TitleThreat = _threat(5, false, false)
	t.force(&"big")
	for i: int in int(4.0 / STEP):
		t.step(STEP)
		assert_float(t.logo_gutter()).is_equal(1.0)


func test_held_poses_freeze() -> void:
	var t: TitleThreat = _threat(5)
	t.force(&"build", true)
	assert_int(t.under_level()).is_equal(t.under_build_big)
	t.force(&"big", true)
	var before: Array = [t.under_level(), t.crack_reach(), t.tendril_reach(), t.shadow_amount(), t.window_green(0)]
	t.step(5.0)
	assert_array([t.under_level(), t.crack_reach(), t.tendril_reach(), t.shadow_amount(), t.window_green(0)]).is_equal(before)
	assert_int(t.under_level()).is_equal(TitleThreat.MAX_UNDER)
	assert_float(t.shadow_amount()).is_equal(1.0)
	assert_bool(t.force(&"nonsense")).is_false()


func test_underglow_art_maps_are_sound() -> void:
	for map: PackedStringArray in [TitleUnderglowArt.FOUND, TitleUnderglowArt.ROAD, TitleUnderglowArt.WINDOW,
			TitleUnderglowArt.SHADOW, TitleUnderglowArt.PANE_MIDDLE, TitleUnderglowArt.PANE_RIGHT,
			TitleUnderglowArt.REFLECTION_MIDDLE, TitleUnderglowArt.REFLECTION_RIGHT]:
		assert_int(map.size()).is_greater(0)
		for row: String in map:
			assert_int(row.length()).is_equal(map[0].length())
	for row: String in TitleUnderglowArt.WINDOW:
		for i: int in row.length():
			assert_bool(row[i] == "." or TitleUnderglowArt.PALETTE.has(row[i]) or TitleUnderglowArt.GLOW.has(row[i])).is_true()
	for k: String in TitleUnderglowArt.GLOW:
		var ramp: String = TitleUnderglowArt.GLOW[k]
		assert_int(ramp.length()).is_equal(TitleUnderglowArt.MAX_LEVEL + 1)
		assert_str(ramp[0]).is_equal(".")
		for i: int in ramp.length():
			assert_bool(ramp[i] == "." or TitleUnderglowArt.PALETTE.has(ramp[i])).is_true()
	assert_int(TitleUnderglowArt.MAX_LEVEL).is_equal(TitleThreat.MAX_UNDER)
	assert_int(TitleUnderglowArt.CRACKS.size() % 3).is_equal(0)
	assert_int(TitleUnderglowArt.TENDRILS.size() % 4).is_equal(0)
	assert_int(TitleUnderglowArt.RIPPLES.size() % 4).is_equal(0)
	assert_int(TitleUnderglowArt.EYE_SPOTS.size()).is_greater_equal(12)
	# Nothing of the threat sits under the menu's signs or the key hints.
	for i: int in range(0, TitleUnderglowArt.CRACKS.size(), 3):
		assert_int(TitleUnderglowArt.CRACKS[i]).is_between(100, 484)
		assert_int(TitleUnderglowArt.CRACKS[i + 1]).is_less(352)
	for i: int in range(0, TitleUnderglowArt.TENDRILS.size(), 4):
		assert_int(TitleUnderglowArt.TENDRILS[i]).is_between(100, 484)
	# The calm level already lights something: a still shows the threat.
	var calm: Image = TitleUnderglowArt.image(TitleUnderglowArt.FOUND, 1)
	var swell: Image = TitleUnderglowArt.image(TitleUnderglowArt.FOUND, TitleUnderglowArt.MAX_LEVEL)
	assert_int(_lit(calm)).is_greater(200)
	assert_int(_lit(swell)).is_greater(_lit(calm) * 2)


func _lit(img: Image) -> int:
	var n: int = 0
	for y: int in img.get_height():
		for x: int in img.get_width():
			if img.get_pixel(x, y).a > 0.5:
				n += 1
	return n


func test_chimney_coughs_on_the_big_beat() -> void:
	var r := RandomNumberGenerator.new()
	r.seed = 7
	var p := SmokePlume.new(r)
	p.configure({"puff_s": 1000.0}, false)
	p.clear()
	var before: int = p.alive()
	p.burst(6)
	p.step(0.05, 0.2)
	assert_int(p.alive()).is_greater_equal(before + 6)
	var calm := SmokePlume.new(r)
	calm.configure({"puff_s": 1000.0}, true)
	calm.clear()
	var still: int = calm.alive()
	calm.burst(6)
	assert_int(calm.alive()).is_equal(still)
