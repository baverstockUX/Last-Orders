extends GdUnitTestSuite
## Art round 3 (lane combat): the pure rules behind the combat visuals
## (design/gdd/scorecard/combat-art-round3.md): rim colours, the shared
## glyph box, drop ring ticks, the hazard plate, camera framing, the hero
## pool fade, the tray's pixel size, crack and Luck ring, key hint drops.

const VIEW: Vector2 = Vector2(640, 360)


# --- Rims -----------------------------------------------------------------

func test_elites_rim_gold_and_others_take_the_act_colour() -> void:
	var P = preload("res://src/gameplay/enemies/visuals/enemy_palette.gd")
	assert_that(EnemyVisual.rim_colour_for(1, true)).is_equal(P.GOLD)
	assert_that(EnemyVisual.rim_colour_for(1, false)).is_equal(P.BONE)
	assert_that(EnemyVisual.rim_colour_for(2, false)).is_equal(P.TEAL[5])
	assert_that(EnemyVisual.rim_colour_for(3, false)).is_equal(P.VELVET[5])
	assert_int(EnemyVisual.rim_px_for(true)).is_equal(2)
	assert_int(EnemyVisual.rim_px_for(false)).is_equal(1)


func test_elite_rim_pulses_at_one_hertz_and_never_fades_out() -> void:
	assert_float(EnemyVisual.elite_pulse(0.25)).is_equal_approx(1.0, 0.0001)
	assert_float(EnemyVisual.elite_pulse(0.75)).is_equal_approx(EnemyVisual.ELITE_RIM_LOW, 0.0001)
	assert_float(EnemyVisual.elite_pulse(1.25)).is_equal_approx(1.0, 0.0001)
	for i: int in 20:
		assert_float(EnemyVisual.elite_pulse(float(i) * 0.05)).is_greater_equal(EnemyVisual.ELITE_RIM_LOW - 0.0001)


# --- Glyphs ---------------------------------------------------------------

func test_every_class_glyph_fits_one_box() -> void:
	for kind: StringName in [TellStyle.GLYPH_BANG, TellStyle.GLYPH_RETICLE, TellStyle.GLYPH_DROP, TellStyle.GLYPH_CHARGE]:
		var lo := Vector2i(99, 99)
		var hi := Vector2i(-99, -99)
		for p: Vector2i in Telegraph.glyph_pixels(kind, 1):
			lo = Vector2i(mini(lo.x, p.x), mini(lo.y, p.y))
			hi = Vector2i(maxi(hi.x, p.x), maxi(hi.y, p.y))
		# Lit pixels plus the 1 px Ink outline fill the 12 px box exactly in height.
		assert_int(hi.y - lo.y + 1 + 2).is_equal(Telegraph.GLYPH_BOX_PX)
		assert_int(hi.x - lo.x + 1 + 2).is_less_equal(Telegraph.GLYPH_BOX_PX)


func test_charge_glyph_points_the_way_it_runs() -> void:
	var right: Array[Vector2i] = Telegraph.glyph_pixels(TellStyle.GLYPH_CHARGE, 1)
	var left: Array[Vector2i] = Telegraph.glyph_pixels(TellStyle.GLYPH_CHARGE, -1)
	assert_int(right.size()).is_equal(left.size())
	for p: Vector2i in right:
		assert_bool(left.has(Vector2i(9 - p.x, p.y))).is_true()


# --- Drop ring and hazard plate ------------------------------------------

func test_drop_ticks_point_inward_only_and_stay_on_the_far_half() -> void:
	var g := Vector2(100, 200)
	for pair: Array in TellMarks.drop_ticks(g, 24.0, 3.0, 8.0):
		var a: Vector2 = pair[0]
		var b: Vector2 = pair[1]
		assert_float(b.distance_to(g)).is_less_equal(a.distance_to(g))
		assert_float(a.distance_to(g)).is_less_equal(24.0)
		assert_float(a.y).is_less_equal(g.y)


func test_hazard_plate_teeth_are_whole_pixels_inside_the_plate() -> void:
	var teeth: Array[float] = TellMarks.plate_teeth(48.0)
	assert_int(teeth.size()).is_greater(5)
	for x: float in teeth:
		assert_float(x).is_equal(roundf(x))
		assert_float(x).is_greater_equal(1.0)
		assert_float(x + 3.0).is_less_equal(47.0)


# --- Camera ---------------------------------------------------------------

func test_focus_meets_hero_and_nearest_threat_at_their_midpoint() -> void:
	var f := CameraFraming.new({"zoom": 1.5, "frame_bias": 0.35, "nearest_bias": 0.5})
	var hero := Vector2(100, 300)
	var threat := Vector2(300, 300)
	var box := Rect2(hero, Vector2.ZERO).expand(threat)
	var focus: Vector2 = f.nearest_focus(hero, box, threat, 0.0)
	assert_float(focus.x).is_equal_approx(200.0, 0.01)
	# No threat: the old lean towards the box.
	assert_vector(f.nearest_focus(hero, box, Vector2.INF)).is_equal(f.framed_focus(hero, box))


func test_hero_and_nearest_threat_both_in_frame_at_rest_zoom() -> void:
	var f := CameraFraming.new({"zoom": 1.5, "zoom_min": 1.0, "fit_margin_px": 40, "frame_bias": 0.35, "nearest_bias": 0.5})
	var hero := Vector2(200, 300)
	var threat := Vector2(420, 300)
	var box := Rect2(hero + Vector2(-16, -56), Vector2(32, 56)).merge(f.threat_box(threat, Vector2(24, 32), false))
	var focus: Vector2 = f.nearest_focus(hero + Vector2(0, -24), box, threat, 16.0)
	var z: float = f.fit_zoom(focus, box, VIEW)
	var seen: Rect2 = CameraFraming.view_rect(focus, z, VIEW, Rect2(0, 0, 1280, 352))
	assert_bool(seen.encloses(box)).is_true()


func test_a_framed_boss_keeps_its_margin_from_the_screen_edge() -> void:
	var f := CameraFraming.new({"boss_margin_px": 32})
	var r: Rect2 = f.threat_box(Vector2(400, 300), Vector2(80, 96), true)
	assert_float(r.position.x).is_equal(400.0 - 40.0 - 32.0)
	assert_float(r.end.x).is_equal(400.0 + 40.0 + 32.0)
	assert_float(r.position.y).is_equal(300.0 - 96.0 - 32.0)
	var plain: Rect2 = f.threat_box(Vector2(400, 300), Vector2(80, 96), false)
	assert_float(plain.size.x).is_equal(80.0)


func test_shipped_camera_keeps_the_hero_48_px_from_spawn_markers() -> void:
	var parsed: Variant = JSON.parse_string(FileAccess.get_file_as_string("res://data/balance/rooms.json"))
	var cam: Dictionary = (parsed as Dictionary)["rooms"]["camera"]
	var f := CameraFraming.new(cam)
	assert_float(f.entry_clear_px).is_greater_equal(48.0)
	assert_float(f.boss_margin_px).is_equal(32.0)
	# Calm camera (2026-12-11): a lighter lean towards the nearest threat.
	assert_float(f.nearest_bias).is_between(0.1, 0.5)


# --- Lighting -------------------------------------------------------------

func test_hero_pool_fades_out_where_it_meets_a_candle_pool() -> void:
	var c := PackedVector2Array([Vector2(0, 0)])
	assert_float(RoomLighting.hero_pool_fade(Vector2(500, 0), c, 64.0, 72.0)).is_equal(1.0)
	assert_float(RoomLighting.hero_pool_fade(Vector2(64.0 + 36.0, 0), c, 64.0, 72.0)).is_equal(0.0)
	var mid: float = RoomLighting.hero_pool_fade(Vector2(64.0 + 54.0, 0), c, 64.0, 72.0)
	assert_float(mid).is_equal_approx(0.5, 0.001)
	assert_float(RoomLighting.hero_pool_fade(Vector2(10, 0), PackedVector2Array(), 64.0, 72.0)).is_equal(1.0)


func test_shipped_lighting_caps_act_two_and_three_floor_edges() -> void:
	var parsed: Variant = JSON.parse_string(FileAccess.get_file_as_string("res://data/balance/rooms.json"))
	var cfg := RoomLightingConfig.new((parsed as Dictionary)["rooms"]["lighting"])
	assert_bool(cfg.backdrop_unlit).is_true()
	var raw: Dictionary = cfg.edges
	# Act 2's brightest edge row is T5 (no Ice), Act 3's V5 (no V6).
	assert_str(str(raw["2"][0]).to_upper()).is_equal("#4FA9A0")
	assert_str(str(raw["3"][0]).to_upper()).is_equal("#C04F8A")


# --- Dice tray ------------------------------------------------------------

func test_the_die_keeps_its_1x_pixel_size_at_any_hud_scale() -> void:
	# 1280 x 720: 2 screen px per view px. HUD 150 %: global scale 3.
	assert_float(DiceTrayHud.die_local_px(3.0, 1.5) * 3.0).is_equal_approx(2.0, 0.0001)
	assert_float(DiceTrayHud.die_local_px(2.0, 1.0) * 2.0).is_equal_approx(2.0, 0.0001)
	assert_float(DiceTrayHud.die_local_px(2.5, 1.25) * 2.5).is_equal_approx(2.0, 0.0001)
	assert_float(DiceTrayHud.die_local_px(0.0, 1.0)).is_equal(1.0)


func test_natural_one_crack_crosses_the_stem_once() -> void:
	# The 2x "1" stem on the 32 px die: columns 15 to 18, rows 8 to 21.
	var crossings: int = 0
	var inside: bool = false
	var left_of_stem: bool = false
	for q: Vector2i in DiceTrayHud.crack_pixels(32, 1):
		var on: bool = q.x >= 15 and q.x <= 18 and q.y >= 8 and q.y <= 21
		if on and not inside:
			crossings += 1
		inside = on
		if q.x <= 13 and q.y >= 13 and q.y <= 17:
			left_of_stem = true
	assert_int(crossings).is_equal(1)
	assert_bool(left_of_stem).is_true()


func test_a_loaded_two_keeps_its_numeral_clear_of_the_crack() -> void:
	for q: Vector2i in DiceTrayHud.crack_pixels(32, 2):
		assert_int(q.x).is_less(10)


func test_turned_tones_move_the_light_round_the_die() -> void:
	var cols: Array = [Color.WHITE, Color.GRAY, Color.BLACK, Color.WHITE, Color.RED]
	var t1: Array = DiceTrayHud.turned_tones(cols, 1)
	assert_that(t1[0]).is_equal(Color.GRAY)
	# Art round 7: the light never lands on the underside slot; it takes the mid tone.
	assert_that(t1[2]).is_equal(Color.GRAY)
	assert_that(DiceTrayHud.turned_tones(cols, 2)[1]).is_equal(Color.WHITE)
	assert_that(t1[4]).is_equal(Color.RED)
	assert_that(DiceTrayHud.turned_tones(cols, 3)[0]).is_equal(Color.WHITE)


func test_only_the_landing_tumble_frame_shows_a_numeral() -> void:
	for i: int in DiceTrayHud.TUMBLE_FRAMES.size():
		assert_bool(bool(DiceTrayHud.TUMBLE_FRAMES[i][2])).is_equal(i == DiceTrayHud.TUMBLE_FRAMES.size() - 1)


func test_luck_ring_fits_inside_the_plate() -> void:
	var parsed: Variant = JSON.parse_string(FileAccess.get_file_as_string("res://data/balance/d20.json"))
	var view: Dictionary = (parsed as Dictionary)["d20"]["tray"]["view"] if (parsed as Dictionary).has("d20") else (parsed as Dictionary)["tray"]["view"]
	var r: float = float(view["ring_px"])
	var inset: float = float(view["inset_px"])
	var die: float = float(view["die_px"])
	# Ring plus its Ink and pips stay off the oak border (7 px).
	assert_float(inset + die * 0.5 - (r + 2.0) - 2.0).is_greater_equal(7.0 - 1.0)
	assert_float(r).is_greater(die * 0.5)


func test_glyphs_beside_words_grow_with_the_text() -> void:
	assert_int(DiceTrayHud.icon_scale(100)).is_equal(1)
	assert_int(DiceTrayHud.icon_scale(125)).is_equal(1)
	assert_int(DiceTrayHud.icon_scale(150)).is_equal(2)


func test_wave_counter_keeps_top_centre_when_the_second_row_is_clear() -> void:
	assert_bool(DiceTrayHud.wave_on_second_row(426.0, 36.0, 165.0, 400.0)).is_true()
	assert_bool(DiceTrayHud.wave_on_second_row(426.0, 36.0, 190.0, 400.0)).is_false()
	assert_bool(DiceTrayHud.wave_on_second_row(426.0, 36.0, 165.0, 240.0)).is_false()


# --- Key hints ------------------------------------------------------------

func test_hints_that_do_not_fit_drop_least_used_first() -> void:
	var widths := PackedFloat32Array([40, 50, 40, 60, 50, 40, 80, 40, 40])
	var texts := PackedStringArray(["Move", "Jump", "Drop", "Attack", "Heavy", "Dash", "Reroll die", "Use", "Map"])
	var keep: PackedInt32Array = KeyHintBar.keep_by_priority(widths, texts, PackedStringArray(["Pause", "Map", "Use", "Drop", "Heavy"]), 9.0, 4.0, 360.0, 1)
	var kept := PackedStringArray()
	for i: int in keep:
		kept.append(texts[i])
	assert_bool(kept.has("Reroll die")).is_true()
	assert_bool(kept.has("Dash")).is_true()
	assert_bool(kept.has("Map")).is_false()
	# Everything fits: nothing dropped.
	assert_int(KeyHintBar.keep_by_priority(widths, texts, PackedStringArray(["Map"]), 9.0, 4.0, 2000.0, 1).size()).is_equal(9)


func test_wave_counter_nudges_off_centre_only_as_far_as_it_must() -> void:
	# Clear centre: dead centre.
	assert_float(DiceTrayHud.wave_centre_x(426.0, 36.0, 165.0, 400.0)).is_equal(213.0)
	# The mana row reaches past the centre's left edge: nudged right to clear it.
	assert_float(DiceTrayHud.wave_centre_x(426.0, 36.0, 190.0, 400.0)).is_equal(226.0)
	# Too narrow a gap: no place on the second row.
	assert_float(DiceTrayHud.wave_centre_x(426.0, 36.0, 190.0, 250.0)).is_equal(-1.0)


func test_an_elite_shows_its_bar_under_the_crest_even_at_full_health() -> void:
	assert_bool(EnemyOverlay.bar_shown(true, true, 40, 40)).is_true()
	assert_bool(EnemyOverlay.bar_shown(true, false, 40, 40)).is_false()
	assert_bool(EnemyOverlay.bar_shown(true, false, 39, 40)).is_true()
	assert_bool(EnemyOverlay.bar_shown(true, true, 0, 40)).is_false()
	assert_bool(EnemyOverlay.bar_shown(false, true, 20, 40)).is_false()
