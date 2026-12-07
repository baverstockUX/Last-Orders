extends GdUnitTestSuite
## TitleThreat: the cellar's beats under the title. The same seed gives the
## same night; calm, a hint, calm, the big beat; reduced motion never
## rattles; Reduce flashing asks for no lightning and fades the glimpse.
## The large-scale threat: the underglow never goes dark and swells before
## a beat, the first big beat comes early, puddles ring, tendrils come out
## and go back in whole steps, windows turn green, the sign swings and the
## logo's glow gutters (its letters stay gold). The calm's own small cues:
## a pair of eyes within the first seconds, only behind bars or in the gap
## of the door's broken planks, glancing by whole pixels with the light
## behind them pulsing; a shape crossing behind a cellar window and dimming
## it; the lights going out in turn along the wall as something large
## passes under the building; the slow feeler; the doors straining a pixel.
## Reduced motion and Reduce flashing never hold the big beat.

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
		assert_float(t.feeler_reach()).is_equal(0.0)
		for g: int in t.grille_span_px.size():
			assert_int(t.passer(g)).is_equal(TitleThreat.PASS_NONE)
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
	var last_count: int = 0
	var seen: bool = false
	for i: int in int(4.0 / STEP):
		t.step(STEP)
		# When the leader is gone the next rat takes its place in the list.
		if t.rats().size() < last_count:
			last_x = 9999
		last_count = t.rats().size()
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
			TitleCellarArt.CLAWS_RIGHT, TitleCellarArt.CHEEK, TitleCellarArt.EYES_HALF, TitleCellarArt.EYES_OPEN,
			TitleCellarArt.RAT_A, TitleCellarArt.RAT_B]:
		for row: String in map:
			assert_int(row.length()).is_equal(map[0].length())
			for i: int in row.length():
				assert_bool(row[i] == "." or TitleCellarArt.PALETTE.has(row[i]) or TitleCellarArt.GLOW.has(row[i])).is_true()
	for k: String in TitleCellarArt.GLOW:
		assert_int(TitleCellarArt.GLOW[k].length()).is_equal(TitleCellarArt.MAX_GLOW + 1)
	var img: Image = TitleCellarArt.image(TitleCellarArt.HATCH_FRAME, 3)
	assert_that(img.get_size()).is_equal(Vector2i(36, 38))
	assert_bool(TitleCellarArt.glows(TitleCellarArt.HATCH_FRAME)).is_true()
	# Eyes: two px of Cellar Mould 6 and one Ember red pupil each, a Mould 5
	# lid, on Ink; a glance moves the pupils and nothing else.
	for map: PackedStringArray in [TitleCellarArt.EYES_OPEN, TitleCellarArt.EYES_LEFT, TitleCellarArt.EYES_RIGHT]:
		assert_int(map.size()).is_equal(TitleCellarArt.EYES_HALF.size())
		assert_int(map[0].length()).is_equal(TitleCellarArt.EYES_HALF[0].length())
		assert_int(map[0].count("R")).is_equal(2)
		assert_int(map[0].count("5")).is_equal(4)
		assert_str(map[1]).is_equal(TitleCellarArt.EYES_OPEN[1])
		for row: String in map:
			for i: int in row.length():
				assert_bool(row[i] in ["K", "4", "5", "R"]).is_true()
	assert_bool(TitleCellarArt.EYES_LEFT != TitleCellarArt.EYES_RIGHT).is_true()
	# The left door has a gap of Ink wide and tall enough for a pair, and the
	# door's eye spot is inside it.
	var gap := Rect2i(1, 1, 10, 6)
	var ink: int = 0
	for y: int in range(gap.position.y, gap.end.y):
		for x: int in range(gap.position.x, gap.end.x):
			if TitleCellarArt.LEAF_LEFT[y][x] == "K":
				ink += 1
	assert_int(ink).is_greater(45)
	var door: Vector2 = TitleUnderglowArt.EYE_SPOTS[TitleUnderglowArt.DOOR_SPOT] - TitleCellarLayer.LEAF_LEFT_AT
	for y: int in TitleCellarArt.EYES_OPEN.size():
		for x: int in TitleCellarArt.EYES_OPEN[0].length():
			assert_str(TitleCellarArt.LEAF_LEFT[int(door.y) + y][int(door.x) + x]).is_equal("K")
	# What looks out has two eyes and a Bone rim on its head and shoulders.
	var pupils: int = 0
	var rim: int = 0
	for row: String in TitleCellarArt.LURKER:
		pupils += row.count("R")
		rim += row.count("B")
	assert_int(pupils).is_equal(2)
	assert_int(rim).is_greater(12)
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


func test_first_eyes_open_while_the_painting_still_plays_alone() -> void:
	# The hook must not arrive late: a pair of eyes within the first two
	# seconds on every seed, before the first hint, with no beat begun.
	for seed_value: int in [1, 2, 3, 40417, 99]:
		var t: TitleThreat = _night(seed_value)
		var first_s: float = -1.0
		for i: int in int(2.5 / STEP):
			t.step(STEP)
			if first_s < 0.0 and _open_pairs(t) > 0:
				first_s = float(i) * STEP
		assert_float(first_s).is_between(0.5, 2.0)
		assert_array(t.history).is_empty()
		assert_int(t.under_level()).is_greater_equal(1)


func _open_pairs(t: TitleThreat) -> int:
	var n: int = 0
	for s: int in t.eye_spots:
		if t.eye_state(s) != TitleThreat.Eye.SHUT:
			n += 1
	return n


func test_never_more_than_four_pairs_of_eyes() -> void:
	var t: TitleThreat = _night(11)
	t.configure({"first_s": 3.0, "calm_s": [6.0, 11.0], "eyes": {"pairs": [2, 3]}}, false, true)
	var most: int = 0
	for i: int in int(120.0 / STEP):
		t.step(STEP)
		for e: StringName in t.events.duplicate():
			if e == TitleThreat.EV_STRIKE:
				t.on_lightning()
		most = maxi(most, _open_pairs(t))
	assert_int(most).is_between(2, 4)
	# The held evidence pose shows hold_pairs of them, no more.
	t.force(&"eyes", true)
	assert_int(_open_pairs(t)).is_equal(t.eyes_hold_pairs)
	assert_int(TitleUnderglowArt.EYE_SPOTS.size()).is_equal(4)


func test_eyes_glance_by_whole_pixels() -> void:
	assert_int(TitleThreat.look_at(-0.1, 0.4)).is_equal(0)
	assert_int(TitleThreat.look_at(0.1, 0.4)).is_equal(0)
	var seen: Dictionary = {}
	for i: int in 40:
		seen[TitleThreat.look_at(float(i) * 0.1, 0.4)] = true
	assert_array(seen.keys()).contains_exactly_in_any_order([-1, 0, 1])
	var t: TitleThreat = _threat(1)
	t.force(&"eyes")
	var looks: Dictionary = {}
	for i: int in int(1.6 / STEP):
		t.step(STEP)
		for s: int in t.eye_spots:
			looks[t.eye_look(s)] = true
	assert_bool(looks.has(1) or looks.has(-1)).is_true()


func test_a_shape_crosses_behind_the_bars_and_dims_that_window() -> void:
	assert_int(TitleThreat.pass_x(0.0, 0.1, 5, 16, 1)).is_equal(-5)
	assert_int(TitleThreat.pass_x(1.0, 0.1, 5, 16, 1)).is_equal(5)
	assert_int(TitleThreat.pass_x(0.0, 0.1, 5, 16, -1)).is_equal(16)
	assert_int(TitleThreat.pass_x(2.1, 0.1, 5, 16, -1)).is_equal(-5)
	var t: TitleThreat = _night(4)
	var crossed: bool = false
	var dimmed: bool = false
	var last: Dictionary = {}
	for i: int in int(6.0 / STEP):
		t.step(STEP)
		var out: int = 0
		for g: int in t.grille_span_px.size():
			var x: int = t.passer(g)
			if x == TitleThreat.PASS_NONE:
				last.erase(g)
				continue
			out += 1
			crossed = true
			# One px at a time, never a jump.
			if last.has(g):
				assert_int(absi(x - int(last[g]))).is_less_equal(1)
			last[g] = x
			if t.grille_level(g) < t.under_level():
				dimmed = true
			assert_int(t.grille_level(g)).is_greater_equal(0)
		assert_int(out).is_less_equal(1)
	assert_bool(crossed).is_true()
	assert_bool(dimmed).is_true()


func test_feeler_curls_out_slowly_and_is_snatched_back_by_a_jolt() -> void:
	var t: TitleThreat = _night(4)
	t.calm_s = Vector2(60.0, 60.0)
	t.first_s = 60.0
	t.configure({"first_s": 60.0, "calm_s": [60.0, 60.0], "first_big_by_s": 0.0}, false, true)
	var seen: Dictionary = {}
	for i: int in int((t.feeler_first_s + t.feeler_out_s + t.feeler_hold_s + t.feeler_back_s + 0.5) / STEP):
		t.step(STEP)
		seen[snappedf(t.feeler_reach(), 0.001)] = true
		# Whole steps only.
		assert_float(fmod(t.feeler_reach() * float(t.feeler_steps) + 0.0001, 1.0)).is_less(0.001)
	assert_bool(seen.has(1.0)).is_true()
	assert_int(seen.size()).is_greater(6)
	assert_float(t.feeler_reach()).is_equal(0.0)
	_run(t, t.feeler_gap_s.y + 1.0)
	t.force(&"calm", true)
	assert_float(t.feeler_reach()).is_equal(1.0)
	t.force(&"jolt")
	assert_float(t.feeler_reach()).is_equal(0.0)


func test_doors_strain_a_pixel_in_the_calm() -> void:
	var t: TitleThreat = _night(4)
	t.configure({"first_s": 60.0, "calm_s": [60.0, 60.0], "first_big_by_s": 0.0}, false, true)
	var strained: int = 0
	for i: int in int(20.0 / STEP):
		t.step(STEP)
		var lift: Vector2i = t.leaf_offsets()
		assert_bool(lift == Vector2i.ZERO or lift == Vector2i(0, -1)).is_true()
		if lift != Vector2i.ZERO:
			strained += 1
		assert_array(t.events).is_empty()
	assert_int(strained).is_greater(0)
	assert_int(strained).is_less(int(20.0 / STEP) / 4)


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


func test_logo_glow_gutters_and_recovers() -> void:
	var t: TitleThreat = _threat(5)
	assert_float(t.logo_gutter()).is_equal(1.0)
	t.force(&"big")
	assert_float(t.logo_gutter()).is_less(1.0)
	_run(t, 6.0)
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
	var before: Array = [t.under_level(), t.tendril_reach(), t.shadow_amount(), t.window_green(0)]
	t.step(5.0)
	assert_array([t.under_level(), t.tendril_reach(), t.shadow_amount(), t.window_green(0)]).is_equal(before)
	assert_int(t.under_level()).is_equal(TitleThreat.MAX_UNDER)
	assert_float(t.shadow_amount()).is_equal(1.0)
	# The held calm is a moment the calm passes through: a shape behind the
	# bars, the feeler out, one pair of eyes.
	t.force(&"calm", true)
	var calm: Array = [t.passer(0), t.feeler_reach(), _open_pairs(t), t.under_level()]
	t.step(5.0)
	assert_array([t.passer(0), t.feeler_reach(), _open_pairs(t), t.under_level()]).is_equal(calm)
	assert_int(t.passer(0)).is_not_equal(TitleThreat.PASS_NONE)
	assert_int(_open_pairs(t)).is_equal(1)
	assert_bool(t.force(&"nonsense")).is_false()


func test_underglow_art_maps_are_sound() -> void:
	var grilles: Array[PackedStringArray] = [TitleUnderglowArt.GRILLE_A, TitleUnderglowArt.GRILLE_B, TitleUnderglowArt.GRILLE_C]
	var bars: Array[PackedStringArray] = [TitleUnderglowArt.GRILLE_A_BARS, TitleUnderglowArt.GRILLE_B_BARS, TitleUnderglowArt.GRILLE_C_BARS]
	var spills: Array[PackedStringArray] = [TitleUnderglowArt.SPILL_0, TitleUnderglowArt.SPILL_1, TitleUnderglowArt.SPILL_2, TitleUnderglowArt.SPILL_3]
	var streaks: Array[PackedStringArray] = [TitleUnderglowArt.STREAK_0, TitleUnderglowArt.STREAK_1, TitleUnderglowArt.STREAK_2, TitleUnderglowArt.STREAK_3]
	var all: Array[PackedStringArray] = [TitleUnderglowArt.SHADOW, TitleUnderglowArt.PANE_MIDDLE, TitleUnderglowArt.PANE_RIGHT,
			TitleUnderglowArt.REFLECTION_MIDDLE, TitleUnderglowArt.REFLECTION_RIGHT]
	all.append_array(grilles)
	all.append_array(bars)
	all.append_array(spills)
	all.append_array(streaks)
	for map: PackedStringArray in all:
		assert_int(map.size()).is_greater(0)
		for row: String in map:
			assert_int(row.length()).is_equal(map[0].length())
			for i: int in row.length():
				assert_bool(row[i] == "." or TitleUnderglowArt.PALETTE.has(row[i]) or TitleUnderglowArt.GLOW.has(row[i])).is_true()
	for k: String in TitleUnderglowArt.GLOW:
		var ramp: String = TitleUnderglowArt.GLOW[k]
		assert_int(ramp.length()).is_equal(TitleUnderglowArt.MAX_LEVEL + 1)
		# Unlit is nothing at all, or the dark of a cellar window.
		assert_bool(ramp[0] in [".", "K", "S", "U"]).is_true()
		for i: int in ramp.length():
			assert_bool(ramp[i] == "." or TitleUnderglowArt.PALETTE.has(ramp[i])).is_true()
	assert_int(TitleUnderglowArt.MAX_LEVEL).is_equal(TitleThreat.MAX_UNDER)
	assert_int(TitleUnderglowArt.TENDRILS.size() % 5).is_equal(0)
	assert_int(TitleUnderglowArt.RIPPLES.size() % 4).is_equal(0)
	assert_int(TitleUnderglowArt.SOURCES.size()).is_equal(4)
	assert_int(TitleUnderglowArt.GRILLES_AT.size()).is_equal(3)
	# Nothing of the threat sits under the menu's signs or the key hints.
	for i: int in range(0, TitleUnderglowArt.TENDRILS.size(), 5):
		assert_int(TitleUnderglowArt.TENDRILS[i]).is_between(100, 484)
		assert_int(TitleUnderglowArt.TENDRILS[i + 1]).is_less(352)
	# The three cellar windows are three different drawings, same ironwork nowhere.
	assert_bool(grilles[0] != grilles[1] and grilles[1] != grilles[2] and grilles[0] != grilles[2]).is_true()
	assert_bool(bars[0] != bars[1] and bars[1] != bars[2] and bars[0] != bars[2]).is_true()
	for g: int in grilles.size():
		# Dark inside: at the calm level most of the opening is Ink, and the
		# light is at its foot, not a flat fill.
		var img: Image = TitleUnderglowArt.image(grilles[g], 2)
		var inner: Rect2 = TitleUnderglowArt.GRILLES_INNER[g]
		var at: Vector2 = TitleUnderglowArt.GRILLES_AT[g]
		var ink: int = 0
		var top_lit: int = 0
		var foot_lit: int = 0
		for y: int in int(inner.size.y):
			for x: int in int(inner.size.x):
				var c: Color = img.get_pixel(int(inner.position.x - at.x) + x, int(inner.position.y - at.y) + y)
				var dark: bool = c.is_equal_approx(UiPalette.INK) or c.get_luminance() < 0.1
				if dark:
					ink += 1
				elif y < int(inner.size.y) / 2:
					top_lit += 1
				else:
					foot_lit += 1
		assert_int(ink).is_greater(int(inner.size.x * inner.size.y) / 2)
		assert_int(foot_lit).is_greater(8)
		assert_int(top_lit).is_equal(0)
		# Every eye spot is inside an opening or behind the door's plank.
	for i: int in TitleUnderglowArt.EYE_SPOTS.size():
		var gi: int = TitleUnderglowArt.EYE_GRILLE[i]
		if gi < 0:
			assert_int(i).is_equal(TitleUnderglowArt.DOOR_SPOT)
			continue
		var eyes := Rect2(TitleUnderglowArt.EYE_SPOTS[i], Vector2(TitleCellarArt.EYES_OPEN[0].length(), TitleCellarArt.EYES_OPEN.size()))
		assert_bool(TitleUnderglowArt.GRILLES_INNER[gi].grow_individual(1, 0, 1, 0).encloses(eyes)).is_true()
	# The calm level already lights something under every source, and the
	# streaks mirror only those four sources: nothing else is lit.
	for i: int in streaks.size():
		assert_int(_lit(TitleUnderglowArt.image(streaks[i], 1))).is_greater(20)
		assert_int(_lit(TitleUnderglowArt.image(streaks[i], TitleUnderglowArt.MAX_LEVEL))).is_greater(_lit(TitleUnderglowArt.image(streaks[i], 1)))
		assert_int(_lit(TitleUnderglowArt.image(spills[i], 2))).is_between(3, 40)
		assert_float(absf(TitleUnderglowArt.STREAKS_AT[i].x + 8.0 - TitleUnderglowArt.SOURCES[i].x)).is_less(1.0)
	# The flash lights the ground storey only: nothing above the rail.
	var top_rows: int = int(219.0 - TitleUnderglowArt.SHADOW_AT.y)
	for y: int in top_rows:
		var row: String = TitleUnderglowArt.SHADOW[y]
		assert_bool(row.contains("4") or row.contains("n")).is_false()


func test_lights_go_out_in_turn_along_the_wall_and_come_back() -> void:
	assert_bool(TitleThreat.sweep_hits(-0.1, 100.0, 100.0, 100.0, 0.5)).is_false()
	assert_bool(TitleThreat.sweep_hits(0.0, 100.0, 100.0, 100.0, 0.5)).is_true()
	assert_bool(TitleThreat.sweep_hits(0.9, 200.0, 100.0, 100.0, 0.5)).is_false()
	assert_bool(TitleThreat.sweep_hits(1.2, 200.0, 100.0, 100.0, 0.5)).is_true()
	assert_bool(TitleThreat.sweep_hits(1.6, 200.0, 100.0, 100.0, 0.5)).is_false()
	# Right to left, the far light is the first.
	assert_bool(TitleThreat.sweep_hits(0.1, 200.0, 200.0, 100.0, 0.5)).is_true()
	for reduced: bool in [false, true]:
		var t: TitleThreat = _night(4, reduced)
		t.configure({"first_s": 60.0, "calm_s": [60.0, 60.0], "first_big_by_s": 0.0}, reduced, true)
		var first_dim: Dictionary = {}
		var last_dim: Dictionary = {}
		# Long enough for the first pass (slowed under reduced motion), too
		# short for the second.
		for i: int in int(10.0 / STEP):
			t.step(STEP)
			for s: int in t.source_x.size():
				assert_int(t.source_level(s)).is_between(0, TitleThreat.MAX_UNDER)
				if t.sweep_dim_at(s) > 0:
					assert_int(t.sweep_dim_at(s)).is_equal(t.sweep_dim)
					if not first_dim.has(s):
						first_dim[s] = i
					last_dim[s] = i
		# Every light dips, one after another in the order they stand along
		# the wall (either way), and every dip ends.
		assert_int(first_dim.size()).is_equal(t.source_x.size())
		var order: Array = first_dim.keys()
		order.sort_custom(func(a: int, b: int) -> bool: return int(first_dim[a]) < int(first_dim[b]))
		var by_x: Array = order.duplicate()
		by_x.sort_custom(func(a: int, b: int) -> bool: return t.source_x[a] < t.source_x[b])
		var reversed: Array = by_x.duplicate()
		reversed.reverse()
		assert_bool(order == by_x or order == reversed).is_true()
		for s: int in t.source_x.size():
			assert_int(t.sweep_dim_at(s)).is_equal(0)
	# A jolt ends the pass at once: the lights leap.
	var j: TitleThreat = _night(4)
	j.configure({"first_s": 60.0, "calm_s": [60.0, 60.0], "first_big_by_s": 0.0, "sweep": {"first_s": 0.1}}, false, true)
	for i: int in int(0.3 / STEP):
		j.step(STEP)
	assert_int(j.sweep_dim_at(0) + j.sweep_dim_at(3)).is_greater(0)
	j.force(&"jolt")
	for s: int in j.source_x.size():
		assert_int(j.sweep_dim_at(s)).is_equal(0)


func test_a_glance_pulses_the_light_behind_the_eyes() -> void:
	var t: TitleThreat = _threat(1)
	t.configure({"first_s": 60.0, "calm_s": [60.0, 60.0], "sweep": {"first_s": 600.0}, "passer": {"first_s": 600.0}}, false, true)
	assert_int(TitleUnderglowArt.EYE_SOURCE.size()).is_equal(TitleUnderglowArt.EYE_SPOTS.size())
	assert_int(TitleUnderglowArt.EYE_SOURCE[TitleUnderglowArt.DOOR_SPOT]).is_equal(TitleUnderglowArt.SOURCES.size() - 1)
	t.eye_source = TitleUnderglowArt.EYE_SOURCE
	var pulsed: bool = false
	var straight: bool = false
	for i: int in int(4.0 / STEP):
		t.step(STEP)
		for spot: int in t.eye_spots:
			var src: int = t.eye_source[spot]
			var glancing: bool = t.eye_state(spot) == TitleThreat.Eye.OPEN and t.eye_look(spot) != 0
			if glancing:
				pulsed = true
				assert_int(t.eye_pulse(src)).is_equal(t.eyes_pulse)
				assert_int(t.source_level(src)).is_equal(mini(t.under_level() + t.eyes_pulse, TitleThreat.MAX_UNDER))
			elif t.eye_state(spot) == TitleThreat.Eye.OPEN:
				straight = true
				assert_int(t.eye_pulse(src)).is_equal(0)
	assert_bool(pulsed).is_true()
	assert_bool(straight).is_true()
	# The held calm shows it: its pair is caught glancing.
	t.force(&"calm", true)
	assert_int(t.eye_pulse(t.eye_source[0])).is_equal(t.eyes_pulse)


func test_reduced_settings_never_hold_the_big_beat() -> void:
	for flags: Array in [[true, true], [false, false], [true, false]]:
		var reduced: bool = flags[0]
		var flashes: bool = flags[1]
		for what: StringName in [&"big", &"peek", &"shadow"]:
			var t: TitleThreat = _threat(5, reduced, flashes)
			t.configure({"first_s": 60.0, "calm_s": [60.0, 60.0], "first_big_by_s": 0.0}, reduced, flashes)
			t.force(what, true)
			var shown: bool = false
			for i: int in int(12.0 / STEP):
				t.step(STEP)
				for e: StringName in t.events.duplicate():
					if e == TitleThreat.EV_STRIKE:
						t.on_lightning()
				if t.shadow_amount() > 0.0 or t.peek_alpha() > 0.0:
					shown = true
			# It showed, and it is over: the wall is dark again, the doors
			# are shut and the night is back in its calm.
			assert_bool(shown).is_true()
			assert_float(t.shadow_amount()).is_equal(0.0)
			assert_float(t.peek_alpha()).is_equal(0.0)
			assert_int(t.beat()).is_equal(TitleThreat.Beat.CALM)
			assert_int(t.under_level()).is_between(1, 2)
	# A whole night under each setting: the slow beat never outstays its
	# rise, hold and fall.
	for flags: Array in [[true, true], [false, false], [true, false]]:
		var t: TitleThreat = _night(9, flags[0], flags[1])
		var up: float = 0.0
		var longest: float = 0.0
		for i: int in int(90.0 / STEP):
			t.step(STEP)
			for e: StringName in t.events.duplicate():
				if e == TitleThreat.EV_STRIKE:
					t.on_lightning()
			up = up + STEP if t.shadow_amount() > 0.0 else 0.0
			longest = maxf(longest, up)
		assert_bool(t.history.has(TitleThreat.Beat.BIG)).is_true()
		assert_float(longest).is_less_equal(t.peek_fade_in_s + t.peek_hold_s + t.peek_fade_out_s + STEP * 2.0)


func test_pools_are_hard_rings_not_gradients() -> void:
	var rings: Array[Vector2] = [Vector2(1.0, 0.2), Vector2(0.7, 0.5), Vector2(0.4, 0.8)]
	var img: Image = TitleUnderglowLayer.pool_image(20, 12, rings)
	assert_that(img.get_size()).is_equal(Vector2i(40, 24))
	var alphas: Dictionary = {}
	for y: int in img.get_height():
		for x: int in img.get_width():
			alphas[snappedf(img.get_pixel(x, y).a, 0.05)] = true
	# Nothing but the rings' own levels and clear.
	assert_array(alphas.keys()).contains_exactly_in_any_order([0.0, 0.2, 0.5, 0.8])
	assert_float(img.get_pixel(0, 0).a).is_equal(0.0)
	assert_float(snappedf(img.get_pixel(20, 12).a, 0.05)).is_equal(0.8)
	# The talons are shadows: Umbra and Soot, never Ink, and never over a
	# pane of a lit window.
	var umbra: int = 0
	for row: String in TitleUnderglowArt.SHADOW:
		assert_bool(row.contains("K")).is_false()
		umbra += row.count("U")
	assert_int(umbra).is_greater(60)
	for p: int in 2:
		var pane := Rect2(TitleUnderglowArt.PANES_AT[p] - TitleUnderglowArt.SHADOW_AT, Vector2(TitleUnderglowArt.PANE_MIDDLE[0].length(), TitleUnderglowArt.PANE_MIDDLE.size())).grow(-3)
		for y: int in range(int(pane.position.y), int(pane.end.y)):
			for x: int in range(int(pane.position.x), int(pane.end.x)):
				assert_bool(TitleUnderglowArt.SHADOW[y][x] in ["U", "S"]).is_false()
	# No tendril strays further than about thirty px from its root.
	var roots: Dictionary = {}
	var td: PackedInt32Array = TitleUnderglowArt.TENDRILS
	for i: int in range(0, td.size(), 5):
		if td[i + 2] == 0:
			roots[td[i + 3]] = Vector2(td[i], td[i + 1])
	for i: int in range(0, td.size(), 5):
		assert_float(Vector2(td[i], td[i + 1]).distance_to(roots[td[i + 3]])).is_less_equal(32.0)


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
