extends GdUnitTestSuite
## The title's "threat" painting and what animates it: TitleBreachArt (where
## the pieces sit and how the eyes behave), TitleBreachLayer (the light,
## the roots and the eyes follow the same TitleThreat rhythm; reduced
## motion and Reduce flashing never hold the lit frame), the choice of
## painting from balance.ui.title.backgrounds, and the rain's tint in front
## of the cellar's light.

const STEP: float = 1.0 / 30.0
const SCREEN := Rect2(0, 0, 640, 360)
const ALPHAS: PackedFloat32Array = [0.0, 0.0, 0.2, 0.4, 0.6, 0.8]
const BLINK_EVERY_S: float = 4.0
const BLINK_S: float = 0.1
const BLINK_STAGGER_S: float = 0.9
const CFG: Dictionary = {
	"first_s": 2.0, "calm_s": [3.0, 5.0],
	"painted": {"light_alpha": [0.0, 0.0, 0.2, 0.4, 0.6, 0.8], "roots_lift_at": 0.25, "halo_alpha": 0.2,
		"eyes": {"blink_every_s": BLINK_EVERY_S, "blink_s": BLINK_S, "blink_stagger_s": BLINK_STAGGER_S}},
}
const LONG_CALM: Dictionary = {"first_s": 60.0, "calm_s": [60.0, 60.0], "first_big_by_s": 0.0}
const BACKGROUNDS: Dictionary = {
	"background": "threat",
	"backgrounds": {
		"threat": {"art": "res://threat.png", "painted": true},
		"calm": {"art": "res://far.png", "painted": false},
	},
}


func _layer(reduced: bool = false, flashes: bool = true) -> TitleBreachLayer:
	var r := RandomNumberGenerator.new()
	r.seed = 7
	var layer: TitleBreachLayer = auto_free(TitleBreachLayer.new())
	layer.configure(CFG, reduced, flashes, r, null)
	return layer


func test_patches_and_eyes_sit_inside_the_painting() -> void:
	for patch: Rect2 in [
			Rect2(TitleBreachArt.LIGHT_AT, TitleBreachArt.LIGHT_SIZE),
			Rect2(TitleBreachArt.CREATURE_AT, TitleBreachArt.CREATURE_SIZE),
			Rect2(TitleBreachArt.ROOTS_AT, TitleBreachArt.ROOTS_SIZE)]:
		assert_bool(SCREEN.encloses(patch)).is_true()
	assert_bool(SCREEN.encloses(TitleBreachArt.LANTERN)).is_true()
	# Every eye, lunged as far as it may be, stays inside the thing's patch:
	# the lightning frame covers them all.
	var creature := Rect2(TitleBreachArt.CREATURE_AT, TitleBreachArt.CREATURE_SIZE)
	for i: int in TitleBreachArt.EYES.size():
		var at: Vector2 = TitleBreachArt.eye_at(i, Vector2i(0, -TitleBreachArt.LUNGE_MAX))
		assert_bool(creature.encloses(Rect2(at, TitleBreachArt.EYE_SIZE))).is_true()
		assert_bool(creature.encloses(Rect2(TitleBreachArt.EYES[i], TitleBreachArt.EYE_SIZE))).is_true()


func test_eyes_never_overlap_each_other() -> void:
	for a: int in TitleBreachArt.EYES.size():
		for b: int in range(a + 1, TitleBreachArt.EYES.size()):
			var ra := Rect2(TitleBreachArt.EYES[a], TitleBreachArt.EYE_SIZE).grow(1.0)
			assert_bool(ra.intersects(Rect2(TitleBreachArt.EYES[b], TitleBreachArt.EYE_SIZE))).is_false()


func test_eye_maps_share_a_size_and_use_only_cellar_mould() -> void:
	for map: PackedStringArray in [TitleBreachArt.EYE_OPEN, TitleBreachArt.EYE_LEFT, TitleBreachArt.EYE_RIGHT, TitleBreachArt.EYE_HALF]:
		assert_int(map.size()).is_equal(int(TitleBreachArt.EYE_SIZE.y))
		for row: String in map:
			assert_int(row.length()).is_equal(int(TitleBreachArt.EYE_SIZE.x))
			for i: int in row.length():
				assert_bool(row[i] == "." or TitleBreachArt.PALETTE.has(row[i])).is_true()
	assert_bool(TitleBreachArt.EYE_LEFT != TitleBreachArt.EYE_RIGHT).is_true()
	var tex: Texture2D = TitleBreachArt.texture(TitleBreachArt.EYE_OPEN)
	assert_vector(Vector2(tex.get_size())).is_equal(TitleBreachArt.EYE_SIZE)
	assert_bool(TitleBreachArt.eye_map(TitleThreat.Eye.SHUT, 0).is_empty()).is_true()
	assert_bool(TitleBreachArt.eye_map(TitleThreat.Eye.OPEN, -1) == TitleBreachArt.EYE_LEFT).is_true()
	assert_bool(TitleBreachArt.eye_map(TitleThreat.Eye.OPEN, 1) == TitleBreachArt.EYE_RIGHT).is_true()
	assert_bool(TitleBreachArt.eye_map(TitleThreat.Eye.HALF, 1) == TitleBreachArt.EYE_HALF).is_true()


func test_threat_spots_are_the_eyes_that_are_not_always_awake() -> void:
	assert_int(TitleBreachArt.spot_count()).is_equal(TitleBreachArt.EYES.size() - TitleBreachArt.EYES_AWAKE)
	assert_int(TitleBreachArt.spot_eye(0)).is_equal(TitleBreachArt.EYES_AWAKE)
	assert_bool(TitleBreachArt.EYES_AWAKE <= TitleBreachArt.EYES_PAINTED).is_true()
	assert_bool(TitleBreachArt.EYES_PAINTED <= TitleBreachArt.EYES.size()).is_true()


func test_awake_eyes_blink_briefly_and_not_in_step() -> void:
	var shut := PackedInt32Array()
	shut.resize(TitleBreachArt.EYES_AWAKE)
	var together: int = 0
	var frames: int = int(60.0 / STEP)
	for f: int in frames:
		var t: float = float(f) * STEP
		var now: int = 0
		for i: int in TitleBreachArt.EYES_AWAKE:
			if TitleBreachArt.blinking(i, t, BLINK_EVERY_S, BLINK_S, BLINK_STAGGER_S):
				shut[i] += 1
				now += 1
		if now == TitleBreachArt.EYES_AWAKE:
			together += 1
	for i: int in TitleBreachArt.EYES_AWAKE:
		# Each blinks, and is open nearly all of the time.
		assert_int(shut[i]).is_greater(0)
		assert_float(float(shut[i]) / float(frames)).is_less(0.05)
	# Not in step: all of them shut at once far less often than any one blinks.
	assert_int(together * 4).is_less(shut[0])
	assert_bool(TitleBreachArt.blinking(0, 3.0, 0.0, BLINK_S, BLINK_STAGGER_S)).is_false()


func test_light_alpha_steps_with_the_level_and_the_flash_overrides() -> void:
	assert_float(TitleBreachArt.light_alpha(1, ALPHAS, 0.0)).is_equal(0.0)
	assert_float(TitleBreachArt.light_alpha(3, ALPHAS, 0.0)).is_equal_approx(0.4, 0.0001)
	assert_float(TitleBreachArt.light_alpha(9, ALPHAS, 0.0)).is_equal_approx(0.8, 0.0001)
	assert_float(TitleBreachArt.light_alpha(-2, ALPHAS, 0.0)).is_equal(0.0)
	assert_float(TitleBreachArt.light_alpha(2, ALPHAS, 1.0)).is_equal(1.0)
	assert_float(TitleBreachArt.light_alpha(2, PackedFloat32Array(), 0.5)).is_equal(0.5)
	for level: int in range(1, ALPHAS.size()):
		assert_float(TitleBreachArt.light_alpha(level, ALPHAS, 0.0)).is_greater_equal(TitleBreachArt.light_alpha(level - 1, ALPHAS, 0.0))


func test_layer_gives_the_threat_its_eye_spots_and_reads_its_values() -> void:
	var layer: TitleBreachLayer = _layer()
	assert_int(layer.threat.eye_spots).is_equal(TitleBreachArt.spot_count())
	assert_int(layer.threat.eye_source.size()).is_equal(TitleBreachArt.spot_count())
	assert_float(layer.blink_every_s).is_equal(BLINK_EVERY_S)
	assert_float(layer.halo_alpha).is_equal_approx(0.2, 0.0001)
	assert_int(layer.light_alphas.size()).is_equal(ALPHAS.size())


func test_calm_is_the_painting_and_the_build_swells_the_light() -> void:
	var layer: TitleBreachLayer = _layer()
	# The calm as it begins (its held key pose has the feeler out).
	layer.threat.force(&"calm")
	var calm: float = layer.light_now()
	assert_bool(layer.roots_lifted()).is_false()
	layer.threat.force(&"build", true)
	assert_float(layer.light_now()).is_greater(calm)
	assert_float(layer.light_now()).is_less(1.0)


func test_the_big_beat_shows_the_whole_lightning_frame_then_drops_back() -> void:
	var layer: TitleBreachLayer = _layer()
	layer.threat.force(&"peek", true)
	assert_float(layer.light_now()).is_equal(1.0)
	assert_float(layer.threat.peek_alpha()).is_equal(1.0)
	assert_bool(layer.roots_lifted()).is_true()
	# Played, not held: a few frames, then the calm again.
	layer.threat.configure(LONG_CALM, false, true)
	layer.threat.force(&"peek", false)
	var lit: int = 0
	for i: int in int(4.0 / STEP):
		layer.threat.step(STEP)
		if layer.threat.peek_alpha() >= 1.0:
			lit += 1
	assert_int(lit).is_greater(0)
	assert_float(float(lit) * STEP).is_less(1.0)
	assert_float(layer.threat.peek_alpha()).is_equal(0.0)
	assert_float(layer.light_now()).is_less(1.0)


func test_reduce_flashing_and_reduced_motion_never_hold_the_lit_frame() -> void:
	for flags: Vector2i in [Vector2i(0, 0), Vector2i(1, 1), Vector2i(1, 0)]:
		var layer: TitleBreachLayer = _layer(flags.x == 1, flags.y == 1)
		# A long calm: nothing else begins while the beat plays out.
		layer.threat.configure(LONG_CALM, flags.x == 1, flags.y == 1)
		if flags == Vector2i(1, 1):
			# Reduced motion alone: lightning may still flash.
			layer.threat.force(&"big", true)
		else:
			layer.threat.force(&"peek", true)
		var jumps: int = 0
		var last: float = layer.light_now()
		for i: int in int(12.0 / STEP):
			layer.threat.step(STEP)
			for e: StringName in layer.threat.events.duplicate():
				if e == TitleThreat.EV_STRIKE:
					layer.threat.on_lightning()
			var now: float = layer.light_now()
			if flags.y == 0 and absf(now - last) > 0.5:
				jumps += 1
			last = now
			# Reduced motion: the thing never lunges.
			if flags.x == 1:
				assert_vector(Vector2(layer.threat.leaf_offsets())).is_equal(Vector2.ZERO)
		# It always sinks back, and without flashes it never jumps.
		assert_float(layer.threat.peek_alpha()).is_equal(0.0)
		assert_float(layer.light_now()).is_less(1.0)
		assert_int(jumps).is_equal(0)


func test_roots_lift_with_the_tendrils_and_not_under_reduced_motion() -> void:
	var layer: TitleBreachLayer = _layer()
	layer.threat.force(&"tendrils", true)
	assert_bool(layer.roots_lifted()).is_true()
	var still: TitleBreachLayer = _layer(true, true)
	still.threat.force(&"tendrils", true)
	assert_bool(still.roots_lifted()).is_false()


func test_eyes_hint_opens_more_than_the_awake_eyes() -> void:
	var layer: TitleBreachLayer = _layer()
	layer.threat.force(&"eyes", true)
	var open: int = 0
	for i: int in TitleBreachArt.EYES.size():
		if layer.eye_state_of(i) != TitleThreat.Eye.SHUT:
			open += 1
	assert_int(open).is_greater(TitleBreachArt.EYES_AWAKE)


func test_background_is_chosen_by_name_with_a_debug_override() -> void:
	assert_bool(bool(TitleScreenBackground.pick(BACKGROUNDS).get("painted", false))).is_true()
	assert_str(str(TitleScreenBackground.pick(BACKGROUNDS, "calm").get("art", ""))).is_equal("res://far.png")
	# An unknown override keeps the configured painting; no config, none.
	assert_str(str(TitleScreenBackground.pick(BACKGROUNDS, "nope").get("art", ""))).is_equal("res://threat.png")
	assert_bool(TitleScreenBackground.pick({}).is_empty()).is_true()
	var rects: Array[Rect2] = TitleScreenBackground.rects([[1, 2, 3, 4], "x", [5, 6]])
	assert_int(rects.size()).is_equal(1)
	assert_bool(rects[0] == Rect2(1, 2, 3, 4)).is_true()


func test_rain_takes_the_cellars_light_but_windows_keep_their_warmth() -> void:
	var mask: PackedByteArray = RainModel.warm_mask()
	var lantern: Rect2 = RainModel.WARM[RainModel.WARM.size() - 1]
	var area: Array[Rect2] = [lantern.grow(24.0)]
	RainModel.mark(mask, area, RainModel.TINT_MOULD)
	assert_int(RainModel.tint_at(mask, lantern.get_center())).is_equal(RainModel.TINT_WARM)
	assert_bool(RainModel.is_warm(mask, lantern.get_center())).is_true()
	assert_int(RainModel.tint_at(mask, lantern.position - Vector2(16, 16))).is_equal(RainModel.TINT_MOULD)
	assert_int(RainModel.tint_at(mask, Vector2(4, 4))).is_equal(RainModel.TINT_NONE)
	assert_int(RainModel.tint_at(mask, Vector2(-1, 900))).is_equal(RainModel.TINT_NONE)


func test_rats_flee_leftwards_along_the_painted_path_on_whole_pixels() -> void:
	var path: Array[Vector2] = TitleBreachArt.RAT_PATH
	assert_vector(TitleBreachArt.rat_at(0.0, 0)).is_equal(path[0])
	assert_vector(TitleBreachArt.rat_at(1.0, 0)).is_equal(path[path.size() - 1])
	assert_vector(TitleBreachArt.rat_at(7.0, 1)).is_equal(path[path.size() - 1] + Vector2(0, 1))
	var last: float = path[0].x + 1.0
	for i: int in 21:
		var at: Vector2 = TitleBreachArt.rat_at(float(i) / 20.0, i % 2)
		assert_bool(SCREEN.has_point(at)).is_true()
		assert_vector(at).is_equal(at.floor())
		assert_float(at.x).is_less(last)
		last = at.x
	# The way ends out of sight, past where the sprite is cut off.
	assert_float(path[path.size() - 1].x + float(TitleCellarArt.RAT_A[0].length())).is_less_equal(TitleBreachArt.RAT_HIDE_X)


func test_layer_puts_the_threats_rats_on_the_path_and_none_under_reduced_motion() -> void:
	var layer: TitleBreachLayer = _layer()
	layer.threat.force(&"rats", true)
	var rats: Array[Vector3i] = layer.rats_now()
	assert_int(rats.size()).is_equal(layer.threat.rats().size())
	assert_int(rats.size()).is_greater(0)
	for r: Vector3i in rats:
		assert_bool(Rect2(TitleBreachArt.RAT_PATH[TitleBreachArt.RAT_PATH.size() - 1].x, 280, 120, 40).has_point(Vector2(r.x, r.y))).is_true()
	# Rats alone do not lift the roots.
	assert_bool(layer.roots_lifted()).is_false()
	var still: TitleBreachLayer = _layer(true, true)
	still.threat.force(&"rats", false)
	for i: int in int(3.0 / STEP):
		still.threat.step(STEP)
		assert_int(still.rats_now().size()).is_equal(0)


func test_hands_sit_in_the_lit_patch_and_shift_only_with_motion() -> void:
	var patch := Rect2(TitleBreachArt.LIGHT_AT, TitleBreachArt.LIGHT_SIZE)
	for hand: Rect2 in TitleBreachArt.HANDS:
		assert_bool(patch.encloses(hand.grow(1.0))).is_true()
		for i: int in TitleBreachArt.EYES.size():
			assert_bool(hand.grow(1.0).intersects(Rect2(TitleBreachArt.EYES[i], TitleBreachArt.EYE_SIZE))).is_false()
	assert_bool(patch.encloses(TitleBreachArt.LANTERN.grow(2.0))).is_true()
	var layer: TitleBreachLayer = _layer()
	layer.threat.force(&"calm")
	assert_int(layer.hand_lift(TitleBreachArt.HAND_LEFT)).is_equal(0)
	assert_int(layer.hand_lift(TitleBreachArt.HAND_RIGHT)).is_equal(0)
	layer.threat.force(&"jolt", true)
	assert_int(layer.hand_lift(TitleBreachArt.HAND_RIGHT)).is_equal(-1)
	layer.threat.force(&"tendrils", true)
	assert_int(layer.hand_lift(TitleBreachArt.HAND_LEFT)).is_equal(-1)
	# The lightning frame has its own hands.
	layer.threat.force(&"peek", true)
	assert_int(layer.hand_lift(TitleBreachArt.HAND_RIGHT)).is_equal(0)
	var still: TitleBreachLayer = _layer(true, true)
	for beat: StringName in [&"jolt", &"tendrils", &"big"]:
		still.threat.force(beat, true)
		assert_int(still.hand_lift(TitleBreachArt.HAND_LEFT)).is_equal(0)
		assert_int(still.hand_lift(TitleBreachArt.HAND_RIGHT)).is_equal(0)


func test_roots_never_lift_under_reduced_motion_even_in_the_flash() -> void:
	var still: TitleBreachLayer = _layer(true, true)
	still.threat.force(&"peek", false)
	assert_float(still.threat.peek_alpha()).is_greater(0.0)
	assert_bool(still.roots_lifted()).is_false()


func test_awake_eyes_glance_now_and_then_and_look_ahead_otherwise() -> void:
	const EVERY_S: float = 9.0
	const LOOK_S: float = 0.45
	var aside: int = 0
	var frames: int = int(EVERY_S * 2.0 / STEP)
	for f: int in frames:
		var look: int = TitleBreachArt.glance(float(f) * STEP, EVERY_S, LOOK_S)
		assert_bool(look >= -1 and look <= 1).is_true()
		if look != 0:
			aside += 1
	assert_int(aside).is_greater(0)
	assert_float(float(aside) / float(frames)).is_less(0.35)
	assert_int(TitleBreachArt.glance(0.5, EVERY_S, LOOK_S)).is_equal(0)
	assert_int(TitleBreachArt.glance(3.0, 0.0, LOOK_S)).is_equal(0)


func test_eyes_hint_puts_every_eye_out_for_a_moment_then_they_return() -> void:
	var layer: TitleBreachLayer = _layer()
	layer.note_beat(TitleThreat.Beat.CALM)
	assert_bool(layer.eyes_dark()).is_false()
	layer.note_beat(TitleThreat.Beat.EYES)
	assert_bool(layer.eyes_dark()).is_true()
	for i: int in TitleBreachArt.EYES.size():
		assert_int(int(layer.eye_state_of(i))).is_equal(int(TitleThreat.Eye.SHUT))
	# They return, and the same beat does not put them out again.
	layer.threat.force(&"eyes")
	layer._process(layer.eyes_dark_s + STEP)
	assert_bool(layer.eyes_dark()).is_false()
	layer.note_beat(TitleThreat.Beat.EYES)
	assert_bool(layer.eyes_dark()).is_false()
	var open: int = 0
	for i: int in TitleBreachArt.EYES.size():
		if layer.eye_state_of(i) != TitleThreat.Eye.SHUT:
			open += 1
	assert_int(open).is_greater(0)


func test_repainted_reflections_name_real_downstairs_windows() -> void:
	@warning_ignore("integer_division")
	var panes: int = TitleUnderglowArt.PANES_AT.size() / 2
	for i: int in TitleBreachArt.REPAINTED_REFLECTIONS:
		assert_bool(i >= 0 and i < panes).is_true()
		# Its reflection would land inside the repainted light.
		assert_bool(Rect2(TitleBreachArt.LIGHT_AT, TitleBreachArt.LIGHT_SIZE).has_point(TitleUnderglowArt.PANES_AT[panes + i])).is_true()


func test_two_great_eyes_lead_and_the_rest_are_pinpricks() -> void:
	# Revision 2: a face, not a spider's cluster. The great pair use every
	# px of their 3 x 2 bar one and carry Mould 6; a lesser eye is one px.
	assert_int(TitleBreachArt.EYES_MAIN).is_equal(2)
	for i: int in TitleBreachArt.EYES.size():
		var map: PackedStringArray = TitleBreachArt.eye_map(TitleThreat.Eye.OPEN, 0, i)
		assert_int(map.size()).is_equal(int(TitleBreachArt.EYE_SIZE.y))
		var lit: int = 0
		var brightest: bool = false
		for row: String in map:
			assert_int(row.length()).is_equal(int(TitleBreachArt.EYE_SIZE.x))
			for k: int in row.length():
				if row[k] != ".":
					assert_bool(TitleBreachArt.PALETTE.has(row[k])).is_true()
					lit += 1
					brightest = brightest or row[k] == "6"
		if i < TitleBreachArt.EYES_MAIN:
			assert_int(lit).is_equal(5)
			assert_bool(brightest).is_true()
		else:
			assert_int(lit).is_equal(1)
			assert_bool(brightest).is_false()
	# The pair is level and mirrored, and each glance moves its pupil.
	assert_float(TitleBreachArt.EYES[0].y).is_equal(TitleBreachArt.EYES[1].y)
	assert_bool(TitleBreachArt.GREAT_OPEN_L != TitleBreachArt.GREAT_OPEN_R).is_true()
	for i: int in TitleBreachArt.EYES_MAIN:
		assert_bool(TitleBreachArt.eye_map(TitleThreat.Eye.OPEN, -1, i) != TitleBreachArt.eye_map(TitleThreat.Eye.OPEN, 1, i)).is_true()
		assert_bool(TitleBreachArt.eye_map(TitleThreat.Eye.SHUT, 0, i).is_empty()).is_true()
		assert_bool(TitleBreachArt.eye_map(TitleThreat.Eye.HALF, 0, i) == TitleBreachArt.GREAT_HALF).is_true()


func test_windows_stay_warm_through_the_painted_big_beat() -> void:
	var layer: TitleBreachLayer = _layer()
	assert_bool(layer.threat.big_green_windows).is_false()
	layer.threat.window_count = 2
	layer.threat.force(&"big", false)
	for i: int in int(4.0 / STEP):
		layer.threat.step(STEP)
		layer.threat.on_lightning()
		assert_float(layer.threat.window_green(0)).is_equal(0.0)
		assert_float(layer.threat.window_green(1)).is_equal(0.0)


func test_the_risen_pose_is_held_at_least_the_minimum() -> void:
	var r := RandomNumberGenerator.new()
	r.seed = 3
	var t := TitleThreat.new(r)
	t.configure({"peek": {"flash_s": 0.1, "flash_min_s": 0.3}}, false, true)
	assert_float(t.peek_flash_s).is_equal_approx(0.3, 0.0001)
	t.force(&"peek", false)
	t.step(0.29)
	assert_float(t.peek_alpha()).is_equal(1.0)
	t.step(0.02)
	assert_float(t.peek_alpha()).is_equal(0.0)
	# The shipped values hold it longer still.
	var shipped: Dictionary = JSON.parse_string(FileAccess.get_file_as_string("res://data/balance/ui.json"))["ui"]["title"]["threat"]["peek"]
	assert_float(float(shipped["flash_s"])).is_greater_equal(0.3)
	assert_float(float(shipped["flash_min_s"])).is_greater_equal(0.3)
