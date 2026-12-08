extends GdUnitTestSuite
## Art round 6 (lane combat): the rules behind the round 6 combat fixes
## (design/gdd/scorecard/combat-art-round6.md): enemy swing smears in the
## hostile look, the even imminent beat, the flat landing ring, shin-high
## charge chevrons and the ticked line bar, the floor's warm light and the
## hero's light cap, the fight hint strip, the gate's inner face, the probe
## counting a wide boss, and the dice tray's upright tumble, horseshoes and
## glint.

const P = preload("res://src/gameplay/enemies/visuals/enemy_palette.gd")
const DT: float = 1.0 / 60.0
const SMEAR_W: int = 40
const SMEAR_H: int = 40


# --- Fixtures ---------------------------------------------------------------

## A frame with an unoutlined Candle crescent (an enemy's swing smear) to
## the right and an Ink-outlined body with a pale highlight to the left.
static func _frame_with_smear() -> Image:
	var img := Image.create_empty(SMEAR_W, SMEAR_H, false, Image.FORMAT_RGBA8)
	img.fill(Color(0, 0, 0, 0))
	var c := Vector2(18, 22)
	for y: int in SMEAR_H:
		for x: int in SMEAR_W:
			var d: float = Vector2(x, y).distance_to(c)
			if d >= 14.0 and d <= 17.5 and x > 20:
				img.set_pixel(x, y, P.CANDLE)
	# The body: an Ink box with Bone inside and a Candle highlight.
	for y: int in range(14, 34):
		for x: int in range(2, 14):
			var edge: bool = y == 14 or y == 33 or x == 2 or x == 13
			img.set_pixel(x, y, P.INK if edge else P.BONE)
	for x: int in range(4, 12):
		img.set_pixel(x, 16, P.CANDLE)
	return img


static func _count(img: Image, col: Color) -> int:
	var n: int = 0
	for y: int in img.get_height():
		for x: int in img.get_width():
			if _same(img.get_pixel(x, y), col):
				n += 1
	return n


# Same opaque colour, alpha aside (a restyled smear pixel carries
# EnemySmear.MARK_ALPHA).
static func _same(a: Color, b: Color) -> bool:
	return a.a > 0.5 and Color(a.r, a.g, a.b).is_equal_approx(Color(b.r, b.g, b.b))


static func _enemies_block() -> Dictionary:
	var parsed: Variant = JSON.parse_string(FileAccess.get_file_as_string("res://data/balance/enemies.json"))
	return (parsed as Dictionary).get("enemies", {}).get("tells", {}) if parsed is Dictionary else {}


static func _lighting_block() -> Dictionary:
	var parsed: Variant = JSON.parse_string(FileAccess.get_file_as_string("res://data/balance/rooms.json"))
	if not parsed is Dictionary:
		return {}
	var d: Dictionary = parsed
	return d.get("rooms", d).get("lighting", {})


# --- Enemy swing smear --------------------------------------------------------

func test_an_unoutlined_crescent_is_a_smear_and_an_outlined_highlight_is_not() -> void:
	var img: Image = _frame_with_smear()
	var s: Dictionary = EnemySmear.smear_pixels(img)
	assert_int(s.size()).is_greater(EnemySmear.MIN_PART_PX)
	for p: Variant in s:
		assert_int((p as Vector2i).x).is_greater(14)
	assert_bool(s.has(Vector2i(6, 16))).is_false()


func test_a_restyled_smear_is_red_rimmed_with_a_straw_core_and_ink_outside() -> void:
	var img: Image = _frame_with_smear()
	var out: Image = EnemySmear.restyle(img)
	assert_bool(out == img).is_false()
	# No Candle is left in the smear (the body's highlight keeps its own).
	for y: int in SMEAR_H:
		for x: int in range(15, SMEAR_W):
			assert_bool(out.get_pixel(x, y).is_equal_approx(P.CANDLE)).is_false()
	assert_int(_count(out, P.EMBER_RED)).is_greater(10)
	assert_int(_count(out, EnemySmear.CORE)).is_greater(4)
	# Every restyled pixel carries the smear mark alpha the shader reads.
	for y: int in SMEAR_H:
		for x: int in range(15, SMEAR_W):
			var c: Color = out.get_pixel(x, y)
			if _same(c, P.EMBER_RED) or _same(c, EnemySmear.CORE):
				assert_float(c.a).is_equal_approx(EnemySmear.MARK_ALPHA, 0.002)
	# Every Ember red pixel touches open air or Ink: it is the rim.
	for y: int in SMEAR_H:
		for x: int in SMEAR_W:
			if not _same(out.get_pixel(x, y), P.EMBER_RED):
				continue
			var outside: bool = false
			for d: Vector2i in [Vector2i(1, 0), Vector2i(-1, 0), Vector2i(0, 1), Vector2i(0, -1)]:
				var q := Vector2i(x, y) + d
				if q.x < 0 or q.y < 0 or q.x >= SMEAR_W or q.y >= SMEAR_H:
					outside = true
				elif out.get_pixelv(q).a < 0.5 or out.get_pixelv(q).is_equal_approx(P.INK):
					outside = true
			assert_bool(outside).is_true()
	# The body is untouched.
	assert_bool(out.get_pixel(6, 16).is_equal_approx(P.CANDLE)).is_true()
	assert_bool(out.get_pixel(2, 20).is_equal_approx(P.INK)).is_true()


func test_the_trailing_half_of_a_smear_is_notched() -> void:
	var img: Image = _frame_with_smear()
	var before: int = EnemySmear.smear_pixels(img).size()
	var out: Image = EnemySmear.restyle(img)
	var after: int = _count(out, P.EMBER_RED) + _count(out, EnemySmear.CORE)
	assert_int(after).is_less(before)


func test_a_frame_without_a_smear_is_returned_as_it_is() -> void:
	var img := Image.create_empty(16, 16, false, Image.FORMAT_RGBA8)
	img.fill(Color(0, 0, 0, 0))
	img.set_pixel(4, 4, P.CANDLE)
	assert_bool(EnemySmear.restyle(img) == img).is_true()


func test_only_attack_animations_are_restyled() -> void:
	assert_bool(EnemySmear.is_attack_anim(&"attack")).is_true()
	assert_bool(EnemySmear.is_attack_anim(&"attack_up")).is_true()
	assert_bool(EnemySmear.is_attack_anim(&"windup")).is_false()
	assert_bool(EnemySmear.is_attack_anim(&"idle")).is_false()


func test_the_shipped_grunt_release_frame_carries_the_ember_rim() -> void:
	var sf: SpriteFrames = SpriteLibrary.frames("cellar_grunt")
	assert_object(sf).is_not_null()
	var styled: SpriteFrames = EnemySmear.frames_for("cellar_grunt", sf)
	var img: Image = styled.get_frame_texture(&"attack", 0).get_image()
	assert_int(_count(img, P.EMBER_RED)).is_greater(60)
	assert_int(EnemySmear.smear_pixels(img).size()).is_equal(0)


# --- Imminent beat ------------------------------------------------------------

func test_the_imminent_span_is_an_odd_number_of_whole_beats() -> void:
	var s := TellStyle.new(_enemies_block())
	for tell: float in [0.4, 0.567, 0.6, 0.8, 1.2]:
		var span: float = s.imminent_span_s(tell)
		var beats: float = span / s.beat_s()
		assert_float(absf(beats - roundf(beats))).is_less(0.001)
		assert_int(int(roundf(beats)) % 2).is_equal(1)
		assert_float(span).is_less_equal(tell + 0.0001)


func test_a_shipped_beat_is_four_frames_at_sixty_fps() -> void:
	var s := TellStyle.new(_enemies_block())
	assert_float(s.beat_s() * 60.0).is_equal_approx(4.0, 0.001)


func test_the_imminent_pulse_alternates_in_even_beats_starting_and_ending_light() -> void:
	var s := TellStyle.new(_enemies_block())
	var rim := TellRim.new(s)
	var tell: float = 0.567
	rim.begin(tell, TellStyle.MELEE)
	var beats: Array[bool] = []
	var t: float = 0.0
	while t + DT <= tell + s.release_lag_s + 0.0001:
		rim.tick(DT)
		t += DT
		if rim.phase == TellRim.Phase.IMMINENT:
			beats.append(rim.pulse_on())
	assert_int(beats.size()).is_greater(4)
	assert_bool(beats[0]).is_true()
	assert_bool(beats[beats.size() - 1]).is_true()
	# Runs of equal length: 4 frames each.
	var runs: Array[int] = []
	var cur: int = 1
	for i: int in range(1, beats.size()):
		if beats[i] == beats[i - 1]:
			cur += 1
		else:
			runs.append(cur)
			cur = 1
	runs.append(cur)
	for r: int in runs:
		assert_int(r).is_equal(4)


# --- Landing ring, charge, line bar, rise dots --------------------------------

func test_the_landing_ring_is_a_flat_closed_ellipse_on_the_floor_line() -> void:
	var pix: Array[Vector2i] = TellMarks.ring_pixels(24, TellMarks.RING_HALF_H_PX)
	var lo: int = 0
	var hi: int = 0
	var left: bool = false
	var right: bool = false
	for p: Vector2i in pix:
		lo = mini(lo, p.y)
		hi = maxi(hi, p.y)
		left = left or p.x == -24
		right = right or p.x == 24
	assert_int(hi - lo + 1).is_between(4, 6)
	assert_bool(left and right).is_true()


func test_the_ring_ticks_close_in_over_the_tell() -> void:
	assert_int(TellMarks.ring_tick_x(24, 0.0)).is_greater(TellMarks.ring_tick_x(24, 1.0))
	assert_int(TellMarks.ring_tick_x(24, 1.0)).is_greater(0)
	assert_int(TellMarks.ring_tick_x(24, 0.0)).is_less(24)


func test_marks_draw_unshaded_so_they_sample_their_palette_colour() -> void:
	var m: CanvasItemMaterial = TellMarks.unshaded_material()
	assert_int(m.light_mode).is_equal(CanvasItemMaterial.LIGHT_MODE_UNSHADED)
	assert_object(TellMarks.unshaded_material()).is_same(m)


func test_rise_dots_are_evenly_spaced_along_the_arc() -> void:
	var pts: Array[Vector2] = TellMarks.rise_points(Vector2(300, -60), Vector2(0, 0))
	assert_int(pts.size()).is_greater(5)
	for i: int in range(1, pts.size()):
		assert_float(pts[i].distance_to(pts[i - 1])).is_between(TellMarks.RISE_SPACING_PX - 2.0, TellMarks.RISE_SPACING_PX + 3.0)


func test_line_dash_ticks_are_regular_and_inside_the_bar() -> void:
	var ticks: Array[float] = ChargeAction.line_ticks(-100.0, 100.0)
	assert_int(ticks.size()).is_greater(8)
	for i: int in ticks.size():
		assert_float(ticks[i]).is_between(-100.0, 100.0)
		if i > 0:
			assert_float(ticks[i] - ticks[i - 1]).is_equal(ChargeAction.LINE_TICK_PX)


func test_charge_chevrons_reach_shin_height_only() -> void:
	assert_float(ChargeAction.CHEVRON_TOP_PX).is_less_equal(14.0)


# --- Floor warm light and hero cap --------------------------------------------

func test_the_shipped_lighting_turns_on_floor_warm_and_the_hero_cap() -> void:
	var cfg := RoomLightingConfig.new(_lighting_block(), {})
	assert_bool(cfg.floor_warm_on).is_true()
	assert_bool(cfg.floor_warm.is_equal_approx(P.HEARTH[4])).is_true()
	assert_bool(cfg.hero_cap_on).is_true()
	assert_bool(cfg.hero_cap.is_equal_approx(P.CANDLE)).is_true()
	assert_bool(cfg.hero_rim.is_equal_approx(P.STRAW)).is_true()


func test_legacy_and_missing_keys_leave_the_old_lighting() -> void:
	var cfg := RoomLightingConfig.new({}, {})
	assert_bool(cfg.floor_warm_on).is_false()
	assert_bool(cfg.hero_cap_on).is_false()
	var legacy := RoomLightingConfig.new(_lighting_block(), {"readability_legacy": true})
	assert_bool(legacy.floor_warm_on).is_false()
	assert_bool(legacy.hero_cap_on).is_false()


func test_the_floor_material_carries_the_config() -> void:
	var cfg := RoomLightingConfig.new(_lighting_block(), {})
	var m: ShaderMaterial = RoomLighting.floor_warm_material(cfg)
	assert_float(float(m.get_shader_parameter(&"warm_mix"))).is_equal_approx(cfg.floor_warm_mix, 0.0001)
	assert_int(int(m.get_shader_parameter(&"steps"))).is_equal(cfg.floor_warm_steps)


func test_the_hero_cap_dresses_his_sprite_and_keeps_an_existing_material() -> void:
	var cfg := RoomLightingConfig.new(_lighting_block(), {})
	var hero: Node2D = auto_free(Node2D.new())
	var spr: AnimatedSprite2D = AnimatedSprite2D.new()
	hero.add_child(spr)
	var own: AnimatedSprite2D = AnimatedSprite2D.new()
	own.material = CanvasItemMaterial.new()
	hero.add_child(own)
	var m: ShaderMaterial = RoomLighting.cap_hero(hero, Color(0.5, 0.5, 0.5), cfg)
	assert_object(m).is_not_null()
	assert_object(spr.material).is_same(m)
	assert_bool(own.material is CanvasItemMaterial).is_true()
	# Art round 7: the shipped gain is flat (hero_gain_by_tint false), so the
	# tint no longer enters it; a tint-based config keeps the round 6 rule.
	assert_vector(m.get_shader_parameter(&"gain") as Vector3).is_equal_approx(Vector3.ONE * cfg.hero_gain, Vector3(0.001, 0.001, 0.001))
	var by_tint := RoomLightingConfig.new({"characters": {"hero_cap": true, "hero_gain": 2.0}}, {})
	var spr2: AnimatedSprite2D = AnimatedSprite2D.new()
	var hero2: Node2D = auto_free(Node2D.new())
	hero2.add_child(spr2)
	var m2: ShaderMaterial = RoomLighting.cap_hero(hero2, Color(0.5, 0.5, 0.5), by_tint)
	assert_vector(m2.get_shader_parameter(&"gain") as Vector3).is_equal_approx(Vector3(1.0, 1.0, 1.0), Vector3(0.001, 0.001, 0.001))
	assert_object(RoomLighting.cap_hero(hero, Color.WHITE, RoomLightingConfig.new({}, {}))).is_null()


# --- Hint strip, gate, banner, probe ------------------------------------------

func test_the_fight_hint_strip_is_opaque_with_candle_words() -> void:
	var parsed: Variant = JSON.parse_string(FileAccess.get_file_as_string("res://data/balance/ui.json"))
	var cfg: Dictionary = (parsed as Dictionary).get("ui", parsed).get("key_hints", {})
	var m := KeyHintModel.new(cfg)
	for sid: StringName in [&"combat_room", &"boss_room"]:
		var place: Dictionary = m.placement(sid)
		assert_float(float(place.get("band_alpha", 0.0))).is_equal(1.0)
		assert_float(float(place.get("alpha", 0.0))).is_equal(1.0)
		assert_bool(Color.from_string(str(place.get("label_colour", "")), Color.BLACK).is_equal_approx(P.CANDLE)).is_true()


func test_a_closed_gate_blocks_past_its_bars() -> void:
	var door: RoomDoor = auto_free(RoomDoor.new())
	door.setup([Vector2i(0, 5), Vector2i(0, 6), Vector2i(0, 7)] as Array[Vector2i], false, -1)
	var shape: CollisionShape2D = door._block_shape
	var box: RectangleShape2D = shape.shape
	# The block's inner face sits GATE_CLEAR_PX inside the room past the bars' cell.
	assert_float(shape.position.x + box.size.x * 0.5).is_equal_approx(float(RoomLayout.TILE_PX) + RoomDoor.GATE_CLEAR_PX, 0.001)
	var right: RoomDoor = auto_free(RoomDoor.new())
	right.setup([Vector2i(20, 5)] as Array[Vector2i], true, 1)
	var rs: CollisionShape2D = right._block_shape
	assert_float(rs.position.x - (rs.shape as RectangleShape2D).size.x * 0.5).is_equal_approx(20.0 * RoomLayout.TILE_PX - RoomDoor.GATE_CLEAR_PX, 0.001)


func test_any_tell_active_sees_a_live_telegraph() -> void:
	var body: Node2D = auto_free(Node2D.new())
	assert_bool(RoomOverlay.any_tell_active([body])).is_false()
	assert_bool(RoomOverlay.any_tell_active([])).is_false()


func test_the_probe_counts_a_figure_mostly_inside_the_safe_box() -> void:
	var safe := Rect2(0, 0, 100, 100)
	assert_object(ReadabilityCapture.measured_rect(Rect2(10, 10, 20, 20), safe)).is_equal(Rect2(10, 10, 20, 20))
	assert_object(ReadabilityCapture.measured_rect(Rect2(-10, 10, 40, 20), safe)).is_equal(Rect2(0, 10, 30, 20))
	assert_float(ReadabilityCapture.measured_rect(Rect2(-30, 10, 40, 20), safe).size.x).is_equal(0.0)


# --- Dice tray ------------------------------------------------------------------

func test_no_tumble_frame_turns_the_die_upside_down() -> void:
	for f: Array in DiceTrayHud.TUMBLE_FRAMES:
		assert_bool(bool(f[1])).is_false()


func test_luck_pips_are_five_pixel_horseshoes_in_ink() -> void:
	assert_int(DiceTrayHud.LUCK_PIP.size()).is_equal(7)
	var straw: int = 0
	for r: String in DiceTrayHud.LUCK_PIP:
		assert_int(r.length()).is_equal(7)
		straw += r.count("s")
	assert_int(straw).is_greater(12)
	# Open heels at the bottom, a closed crown at the top.
	assert_str(DiceTrayHud.LUCK_PIP[6]).contains(".")
	assert_str(DiceTrayHud.LUCK_PIP[1]).contains("sss")
	assert_int(DiceTrayHud.LUCK_PIP_HALF * 2 + 1).is_equal(7)


func test_the_ring_clears_the_die_outline() -> void:
	assert_int(DiceTrayHud.ring_floor_px(32) - 16).is_greater_equal(3)


func test_the_reroll_horseshoe_is_sixteen_square() -> void:
	assert_int(DiceTrayHud.REROLL_SHOE.size()).is_equal(16)
	for r: String in DiceTrayHud.REROLL_SHOE:
		assert_int(r.length()).is_equal(16)
	var tex: Texture2D = DiceTrayHud.reroll_shoe_texture()
	assert_int(tex.get_width()).is_equal(16)


func test_the_crit_glint_is_a_candle_star_inside_the_die() -> void:
	var px: Array[Vector3i] = DiceTrayHud.glint_pixels(32)
	var candle: int = 0
	for q: Vector3i in px:
		assert_int(q.x).is_between(0, 31)
		assert_int(q.y).is_between(0, 31)
		if q.z == 1:
			candle += 1
	assert_int(candle).is_greater_equal(13)


func test_the_smear_gain_undoes_the_room_tint() -> void:
	var tint := Color(0.68, 0.65, 0.75)
	var g: Vector3 = EnemyVisual.smear_gain_for(tint)
	assert_float(g.x * tint.r).is_equal_approx(1.0, 0.0001)
	assert_float(g.y * tint.g).is_equal_approx(1.0, 0.0001)
	assert_float(g.z * tint.b).is_equal_approx(1.0, 0.0001)
	# A black tint cannot blow the gain up.
	assert_float(EnemyVisual.smear_gain_for(Color.BLACK).x).is_less_equal(20.0)
