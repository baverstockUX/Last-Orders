extends GdUnitTestSuite
## Art round 5 (lane combat): the rules behind the round 5 combat fixes
## (design/gdd/scorecard/combat-art-round5.md): one tell rim, the Grunt's
## palette shift, the glyph's gap over the art, the moth's drop, the dice
## tray numerals, Luck pips and glance plate, and the boss overscan.

const P = preload("res://src/gameplay/enemies/visuals/enemy_palette.gd")


# --- One tell rim ---------------------------------------------------------

func _visual_with_sprite() -> EnemyVisual:
	var v: EnemyVisual = auto_free(EnemyVisual.new())
	v.material_fx = ShaderMaterial.new()
	v.material_fx.shader = EnemyVisual.FX_SHADER
	v.sprite = auto_free(AnimatedSprite2D.new())
	v.material_fx.set_shader_parameter(&"rim_amount", EnemyVisual.RIM_AMOUNT)
	return v


func test_a_tell_turns_the_act_rim_off_and_drops_the_painted_rim() -> void:
	var v: EnemyVisual = _visual_with_sprite()
	v.set_tell_rim(P.EMBER_RED, 2)
	assert_bool(v.tell_rim_on()).is_true()
	assert_float(float(v.material_fx.get_shader_parameter(&"rim_amount"))).is_equal(0.0)
	assert_float(float(v.material_fx.get_shader_parameter(&"rim_drop"))).is_equal(1.0)


func test_the_act_rim_comes_back_when_the_tell_ends() -> void:
	var v: EnemyVisual = _visual_with_sprite()
	v.set_tell_rim(P.EMBER_RED, 2)
	v.set_tell_rim(Color(0, 0, 0, 0), 0)
	assert_bool(v.tell_rim_on()).is_false()
	assert_float(float(v.material_fx.get_shader_parameter(&"rim_amount"))).is_equal_approx(EnemyVisual.RIM_AMOUNT, 0.001)
	assert_float(float(v.material_fx.get_shader_parameter(&"rim_drop"))).is_equal(0.0)


func test_the_rim_stays_off_through_ticks_of_the_tell() -> void:
	var v: EnemyVisual = _visual_with_sprite()
	v.set_tell_rim(P.EMBER_RED, 1)
	v.tick(1.0 / 60.0)
	assert_float(float(v.material_fx.get_shader_parameter(&"rim_amount"))).is_equal(0.0)


# --- Grunt palette shift --------------------------------------------------

func test_a_ramp_shift_moves_each_step_down_the_same_ramp() -> void:
	var pairs: Array = EnemyVisual.remap_pairs({"ramp": "M", "steps": -1, "from_step": 3})
	assert_int(pairs.size()).is_equal(4)
	for i: int in pairs.size():
		assert_that(pairs[i][0]).is_equal(P.MOULD[i + 2])
		assert_that(pairs[i][1]).is_equal(P.MOULD[i + 1])


func test_malformed_shifts_give_no_pairs() -> void:
	assert_int(EnemyVisual.remap_pairs(null).size()).is_equal(0)
	assert_int(EnemyVisual.remap_pairs({"ramp": "Q", "steps": -1}).size()).is_equal(0)
	assert_int(EnemyVisual.remap_pairs({"ramp": "M", "steps": 0}).size()).is_equal(0)
	assert_int(EnemyVisual.remap_pairs({"ramp": "M", "steps": "x"}).size()).is_equal(0)


func test_the_grunt_body_no_longer_reaches_the_scarf_value() -> void:
	var f: FileAccess = FileAccess.open("res://data/enemies.json", FileAccess.READ)
	var d: Dictionary = JSON.parse_string(f.get_as_text())
	var shift: Variant = null
	for e: Variant in d["enemies"]:
		if e is Dictionary and str((e as Dictionary).get("id", "")) == "cellar_grunt":
			shift = ((e as Dictionary)["params"] as Dictionary).get("palette_shift", null)
	var pairs: Array = EnemyVisual.remap_pairs(shift)
	assert_int(pairs.size()).is_greater(0)
	# The brightest Mould step the body keeps is M5, below the scarf's Straw.
	var brightest: float = 0.0
	for p: Array in pairs:
		brightest = maxf(brightest, ReadabilityProbe.luma(p[1]))
	assert_float(brightest).is_less(ReadabilityProbe.luma(P.MOULD[5]))
	assert_float(brightest).is_less(ReadabilityProbe.luma(P.STRAW))


# --- Glyph gap ------------------------------------------------------------

func test_the_glyph_keeps_a_clear_gap_over_the_art() -> void:
	assert_float(Telegraph.GLYPH_ART_GAP_PX).is_greater_equal(12.0)
	var v: EnemyVisual = auto_free(EnemyVisual.new())
	assert_float(v.art_top_y()).is_equal(-32.0)


# --- Moth drop ------------------------------------------------------------

func test_the_falling_drop_is_jagged_with_a_tail() -> void:
	var at := Vector2(100, 100)
	var pts: PackedVector2Array = TellMarks.drop_outline(at, 5.0)
	var radii: Array[float] = []
	var top: float = at.y
	for p: Vector2 in pts:
		radii.append(p.distance_to(at))
		top = minf(top, p.y)
	assert_float(radii.max() - radii.min()).is_greater(2.0)
	assert_float(at.y - top).is_greater(6.0)
	for p: Vector2 in pts:
		assert_that(p).is_equal(p.round())


# --- Dice tray -------------------------------------------------------------

func test_a_crit_twenty_stays_inside_the_tray_die_face() -> void:
	assert_int(DiceTrayHud.tray_numeral_px(20, DiceTrayHud.LOOK_CRIT, 24, 12, 32)).is_equal(12)
	assert_int(DiceTrayHud.tray_numeral_px(1, DiceTrayHud.LOOK_FUMBLE, 24, 12, 32)).is_equal(24)
	assert_int(DiceTrayHud.tray_numeral_px(20, DiceTrayHud.LOOK_CRIT, 24, 12, 64)).is_equal(24)
	assert_int(DiceTrayHud.tray_numeral_px(13, DiceTrayHud.LOOK_PLAIN, 24, 12, 32)).is_equal(12)


func test_the_numeral_one_has_no_foot_serif() -> void:
	var rows: Array = PixelNumerals.GLYPHS["1"]
	assert_int(String(rows[rows.size() - 1]).count("#")).is_equal(2)


func test_the_luck_ring_never_closes_inside_the_die() -> void:
	# Art round 6 (deliberate rule change): the ring clears the die by RING_CLEAR_PX (3), not 1.
	assert_int(DiceTrayHud.ring_floor_px(32)).is_equal(16 + DiceTrayHud.RING_CLEAR_PX)
	assert_int(DiceTrayHud.ring_floor_px(32)).is_greater(17)


func test_luck_pips_stand_off_the_ring_and_open_downwards() -> void:
	var c := Vector2i(16, 16)
	var at: Vector2i = DiceTrayHud.luck_pip_centre(c, 17, 0.0)
	# Pip's inner edge (centre minus its half) clears the ring and its Ink by a pixel.
	assert_int(c.y - at.y - DiceTrayHud.LUCK_PIP_HALF).is_greater_equal(17 + 2)
	assert_str(DiceTrayHud.LUCK_PIP[DiceTrayHud.LUCK_PIP.size() - 1]).contains(".")
	assert_bool(DiceTrayHud.LUCK_PIP[0].contains("kkk")).is_true()


func test_the_glance_word_plate_pads_its_content() -> void:
	var r: Rect2 = RollPopup.fumble_plate(Vector2(40, 12))
	assert_that(r.position).is_equal(-RollPopup.FUMBLE_PLATE_PAD)
	assert_that(r.size).is_equal(Vector2(40, 12) + RollPopup.FUMBLE_PLATE_PAD * 2.0)


# --- Boss framing ---------------------------------------------------------

func test_boss_art_inside_the_room_needs_no_overscan() -> void:
	var f := CameraFraming.new({"boss_overscan_px": 96, "boss_margin_px": 32})
	assert_that(f.boss_overscan(0.0, 800.0, 100.0, 300.0)).is_equal(Vector2.ZERO)


func test_boss_art_past_the_wall_opens_the_view_capped() -> void:
	var f := CameraFraming.new({"boss_overscan_px": 96, "boss_margin_px": 32})
	assert_that(f.boss_overscan(0.0, 800.0, -40.0, 120.0)).is_equal(Vector2(72, 0))
	assert_that(f.boss_overscan(0.0, 800.0, -400.0, 820.0)).is_equal(Vector2(96, 52))
	assert_that(CameraFraming.new({}).boss_overscan(0.0, 800.0, -40.0, 120.0)).is_equal(Vector2.ZERO)


# --- Figures and room lights ------------------------------------------------

func test_a_foe_can_be_kept_off_the_room_lights() -> void:
	var root: Node2D = auto_free(Node2D.new())
	var child := Sprite2D.new()
	root.add_child(child)
	RoomLighting.mark_character(root, 1 << 9, false)
	assert_int(child.light_mask & 1).is_equal(0)
	assert_int(child.light_mask & (1 << 9)).is_equal(1 << 9)


func test_outer_stone_covers_the_whole_boss_overscan() -> void:
	var f: FileAccess = FileAccess.open("res://data/balance/rooms.json", FileAccess.READ)
	var cam: Dictionary = ((JSON.parse_string(f.get_as_text()) as Dictionary)["rooms"] as Dictionary)["camera"]
	assert_float(float(cam.get("boss_overscan_px", 0.0))).is_less_equal(float(RoomBuilder.EXTERIOR_CELLS * RoomLayout.TILE_PX))
	var l := RoomLayout.new()
	l.width = 4
	l.height = 3
	var cells: Array[Vector2i] = RoomBuilder.exterior_cells(l, 2)
	assert_bool(cells.has(Vector2i(-3, -1))).is_true()
	assert_bool(cells.has(Vector2i(6, 4))).is_true()
	assert_bool(cells.has(Vector2i(-1, 1))).is_true()
	for c: Vector2i in cells:
		assert_bool(l.has_cell(c)).is_false()
