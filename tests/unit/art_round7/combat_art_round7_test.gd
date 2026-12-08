extends GdUnitTestSuite
## Art round 7 (lane combat): the rules behind the round 7 combat fixes
## (design/gdd/scorecard/combat-art-round7.md): the hero drawn at his own
## hues, the enemy light cap, pixel charge chevrons, the capped floor light,
## the Luck ring's room in the tray, the shaded tumble underside and the
## enemy health bar that never crosses the hero.

const P = preload("res://src/gameplay/enemies/visuals/enemy_palette.gd")
const BONE := Color("#CBBFB8")
const SPARK := Color("#FFE27A")
const MOULD_5 := Color("#B8B254")
## Act 1 Gloom tint as shipped (ambience modulate lifted by gloom_lift 0.3).
const ACT1_TINT := Color(0.679, 0.649, 0.756)
const CHARACTER_LIGHT := Color(0.67, 0.65, 0.617)


static func _lighting_block() -> Dictionary:
	var parsed: Variant = JSON.parse_string(FileAccess.get_file_as_string("res://data/balance/rooms.json"))
	if not parsed is Dictionary:
		return {}
	var d: Dictionary = parsed
	return d.get("rooms", d).get("lighting", {})


static func _luma(c: Color) -> float:
	return c.r * 0.299 + c.g * 0.587 + c.b * 0.114


# --- Hero ----------------------------------------------------------------------

func test_the_shipped_hero_gain_is_flat_so_his_hues_hold() -> void:
	var cfg := RoomLightingConfig.new(_lighting_block(), {})
	assert_bool(cfg.hero_gain_by_tint).is_false()
	assert_float(cfg.hero_gain).is_between(1.0, 1.25)
	assert_float(cfg.hero_keep_luma).is_less(_luma(P.STRAW))


func test_a_flat_hero_gain_ignores_the_room_tint() -> void:
	var cfg := RoomLightingConfig.new(_lighting_block(), {})
	var hero: Node2D = auto_free(Node2D.new())
	var spr: AnimatedSprite2D = AnimatedSprite2D.new()
	hero.add_child(spr)
	var m: ShaderMaterial = RoomLighting.cap_hero(hero, ACT1_TINT, cfg)
	var g: Vector3 = m.get_shader_parameter(&"gain")
	assert_float(g.x).is_equal_approx(g.y, 0.0001)
	assert_float(g.y).is_equal_approx(g.z, 0.0001)
	assert_float(float(m.get_shader_parameter(&"keep_luma"))).is_equal_approx(cfg.hero_keep_luma, 0.0001)


func test_the_hero_halo_sits_over_the_candle_pools() -> void:
	var cfg := RoomLightingConfig.new(_lighting_block(), {})
	assert_bool(cfg.halo_hero_over_pools).is_true()
	assert_bool(RoomLightingConfig.new({}, {}).halo_hero_over_pools).is_false()


# --- Enemy light cap ---------------------------------------------------------------

func test_a_lit_mould_top_never_nears_spark() -> void:
	var lit: Color = EnemyVisual.capped_lit(MOULD_5, ACT1_TINT, CHARACTER_LIGHT, _luma(BONE), 1.2)
	assert_float(_luma(lit)).is_less_equal(_luma(BONE) + 0.001)
	assert_float(lit.r).is_less_equal(MOULD_5.r * 1.2 + 0.001)
	# Round 6 showed #F8E773 here, a step from Spark.
	assert_float(Vector3(lit.r, lit.g, lit.b).distance_to(Vector3(SPARK.r, SPARK.g, SPARK.b))).is_greater(0.2)


func test_a_lit_bone_rim_stays_bone_at_gain_one() -> void:
	var lit: Color = EnemyVisual.capped_lit(BONE, ACT1_TINT, CHARACTER_LIGHT, _luma(BONE), 1.0)
	assert_bool(lit.is_equal_approx(BONE)).is_true()


func test_a_dark_pixel_still_takes_the_light() -> void:
	var dark := Color("#463B4F")
	var lit: Color = EnemyVisual.capped_lit(dark, ACT1_TINT, CHARACTER_LIGHT, _luma(BONE), 1.2)
	assert_float(_luma(lit)).is_greater(_luma(Color(dark.r * ACT1_TINT.r, dark.g * ACT1_TINT.g, dark.b * ACT1_TINT.b)))


func test_the_shipped_lighting_turns_the_enemy_cap_on() -> void:
	var ch: Dictionary = _lighting_block().get("characters", {})
	assert_bool(bool(ch.get("enemy_light_cap", false))).is_true()
	assert_float(float(ch.get("enemy_light_cap_gain", 0.0))).is_between(1.0, 1.25)


# --- Charge chevrons ---------------------------------------------------------------

func test_chevrons_are_ember_red_or_flame_only() -> void:
	assert_bool(ChargeAction.chevron_colour(P.TELL).is_equal_approx(P.TELL)).is_true()
	assert_bool(ChargeAction.chevron_colour(P.FLAME).is_equal_approx(P.FLAME)).is_true()
	assert_bool(ChargeAction.chevron_colour(Color(P.TELL, 0.5)).is_equal_approx(P.TELL)).is_true()


func test_chevron_pixels_rest_on_the_floor_at_shin_height() -> void:
	var pix: Array[Vector2i] = ChargeAction.chevron_pixels(2)
	var lo: int = 0
	var hi: int = -100
	var nose: int = -100
	for p: Vector2i in pix:
		lo = mini(lo, p.y)
		hi = maxi(hi, p.y)
		nose = maxi(nose, p.x)
	assert_int(hi).is_equal(-1)
	assert_int(-lo).is_less_equal(int(ChargeAction.CHEVRON_TOP_PX) + 1)
	assert_int(nose).is_equal(8)
	assert_int(ChargeAction.chevron_pixels(3).size()).is_greater(pix.size())


# --- Floor light -------------------------------------------------------------------

func test_act_two_keeps_its_cold_floor() -> void:
	var cfg := RoomLightingConfig.new(_lighting_block(), {})
	assert_float(cfg.floor_warm_mix_for(2)).is_equal(0.0)
	assert_float(cfg.floor_warm_mix_for(1)).is_equal_approx(cfg.floor_warm_mix, 0.0001)
	assert_float(cfg.floor_warm_lit_max).is_less(_luma(Color("#DCD98E")))


func test_the_floor_material_carries_the_act_mix_and_cap() -> void:
	var cfg := RoomLightingConfig.new(_lighting_block(), {})
	var m: ShaderMaterial = RoomLighting.floor_warm_material(cfg, 2)
	assert_float(float(m.get_shader_parameter(&"warm_mix"))).is_equal(0.0)
	assert_float(float(m.get_shader_parameter(&"lit_max_luma"))).is_equal_approx(cfg.floor_warm_lit_max, 0.0001)


# --- Dice tray -----------------------------------------------------------------------

func test_the_words_clear_the_luck_ring() -> void:
	var s: int = 32
	var ring_outer: int = DiceTrayHud.ring_floor_px(s) + 1
	assert_int(DiceTrayHud.words_gap_px(s)).is_greater_equal(ring_outer - (s >> 1) + 2)


func test_the_luck_pips_clear_the_top_rail() -> void:
	# The pip's top must stay inside the plate below a 4 px oak rail.
	var s: int = 32
	var inset: int = 14
	var centre_y: int = inset + DiceTrayHud.LUCK_ROOM_TOP_PX + (s >> 1)
	var pip: Vector2i = DiceTrayHud.luck_pip_centre(Vector2i(0, centre_y), DiceTrayHud.ring_floor_px(s), 0.0)
	assert_int(pip.y - DiceTrayHud.LUCK_PIP_HALF).is_greater_equal(4)


func test_no_tumble_turn_lights_the_underside() -> void:
	var cols: Array = [Color.WHITE, Color.GRAY, Color.BLACK, Color.WHITE, Color.RED]
	for t: int in 3:
		assert_that(DiceTrayHud.turned_tones(cols, t)[2]).is_not_equal(Color.WHITE)


# --- Enemy health bar -------------------------------------------------------------------

func test_the_bar_drops_under_the_feet_when_it_would_cross_the_hero() -> void:
	assert_float(EnemyOverlay.bar_y(20.0, -16.0, 32.0, Vector2(0, -20), true)).is_equal(3.0)


func test_the_bar_stays_over_the_head_clear_of_the_hero() -> void:
	assert_float(EnemyOverlay.bar_y(20.0, -16.0, 32.0, Vector2(200, 0), true)).is_equal(-30.0)
	assert_float(EnemyOverlay.bar_y(20.0, -16.0, 32.0, Vector2.ZERO, false)).is_equal(-30.0)
