extends GdUnitTestSuite
## SwingTrail: trail geometry against the weapons.json hitbox shapes, the
## sweep window, stepped fade and per-weapon look.

const SWORD_SIZE := Vector2(64, 44)
const SWORD_OFFSET := Vector2(32, -28)
const SPEAR_SIZE := Vector2(96, 28)
const SPEAR_OFFSET := Vector2(52, -28)
const POGO_SIZE := Vector2(40, 32)
const POGO_OFFSET := Vector2(0, 16)
const ACTIVE_S: float = 0.08
const FADE_S: float = 0.12
const GRID: float = 2.0
const CFG: Dictionary = {
	"heavy_thickness_mult": 1.5, "crit_colour": "SPARK", "default": {"colour": "CANDLE", "thickness_px": 4},
	"weapons": {"warhammer": {"colour": "HONEY", "thickness_px": 8}},
}


func test_shape_follows_the_hitbox() -> void:
	assert_int(SwingTrail.shape_for(SWORD_SIZE, SWORD_OFFSET)).is_equal(SwingTrail.Shape.ARC)
	assert_int(SwingTrail.shape_for(SPEAR_SIZE, SPEAR_OFFSET)).is_equal(SwingTrail.Shape.THRUST)
	assert_int(SwingTrail.shape_for(POGO_SIZE, POGO_OFFSET)).is_equal(SwingTrail.Shape.DOWN)


func test_arc_tip_is_the_far_edge_of_the_hitbox_and_stays_inside_its_height() -> void:
	var tip: Vector2 = SwingTrail.point_at(SWORD_SIZE, SWORD_OFFSET, 0.5)
	assert_float(tip.x).is_equal_approx(SWORD_OFFSET.x + SWORD_SIZE.x * 0.5, 0.001)
	assert_float(tip.y).is_equal_approx(SWORD_OFFSET.y, 0.001)
	for p: Vector2 in SwingTrail.points(SWORD_SIZE, SWORD_OFFSET, 0.0, 1.0, 3.0, GRID):
		assert_float(p.x).is_less_equal(SWORD_OFFSET.x + SWORD_SIZE.x * 0.5 + GRID)
		assert_float(absf(p.y - SWORD_OFFSET.y)).is_less_equal(SWORD_SIZE.y * 0.5 + GRID)


func test_arc_swings_top_to_bottom_and_reverses_on_request() -> void:
	assert_float(SwingTrail.point_at(SWORD_SIZE, SWORD_OFFSET, 0.0).y).is_less(SWORD_OFFSET.y)
	assert_float(SwingTrail.point_at(SWORD_SIZE, SWORD_OFFSET, 1.0).y).is_greater(SWORD_OFFSET.y)
	assert_float(SwingTrail.point_at(SWORD_SIZE, SWORD_OFFSET, 0.0, true).y).is_greater(SWORD_OFFSET.y)


func test_thrust_runs_straight_from_the_near_edge_to_the_far_edge() -> void:
	var a: Vector2 = SwingTrail.point_at(SPEAR_SIZE, SPEAR_OFFSET, 0.0)
	var b: Vector2 = SwingTrail.point_at(SPEAR_SIZE, SPEAR_OFFSET, 1.0)
	assert_vector(a).is_equal(Vector2(SPEAR_OFFSET.x - SPEAR_SIZE.x * 0.5, SPEAR_OFFSET.y))
	assert_vector(b).is_equal(Vector2(SPEAR_OFFSET.x + SPEAR_SIZE.x * 0.5, SPEAR_OFFSET.y))


func test_pogo_trail_hangs_below_the_feet() -> void:
	var low: Vector2 = SwingTrail.point_at(POGO_SIZE, POGO_OFFSET, 0.5)
	assert_float(low.x).is_equal_approx(0.0, 0.001)
	assert_float(low.y).is_equal_approx(POGO_OFFSET.y + POGO_SIZE.y * 0.5, 0.001)


func test_points_sit_on_the_pixel_grid_with_no_repeats() -> void:
	var pts: PackedVector2Array = SwingTrail.points(SWORD_SIZE, SWORD_OFFSET, 0.0, 1.0, 3.0, GRID)
	assert_int(pts.size()).is_greater(8)
	for i: int in pts.size():
		assert_float(fmod(absf(pts[i].x), GRID)).is_equal(0.0)
		assert_float(fmod(absf(pts[i].y), GRID)).is_equal(0.0)
		if i > 0:
			assert_bool(pts[i] == pts[i - 1]).is_false()
	assert_int(SwingTrail.points(SWORD_SIZE, SWORD_OFFSET, 0.6, 0.6, 3.0, GRID).size()).is_equal(0)


func test_window_sweeps_out_over_the_active_frames_then_the_tail_follows() -> void:
	assert_vector(SwingTrail.window(0.0, ACTIVE_S, FADE_S)).is_equal(Vector2(0.0, 0.0))
	var mid: Vector2 = SwingTrail.window(ACTIVE_S * 0.5, ACTIVE_S, FADE_S)
	assert_float(mid.x).is_equal(0.0)
	assert_float(mid.y).is_between(0.5, 1.0)
	assert_vector(SwingTrail.window(ACTIVE_S, ACTIVE_S, FADE_S)).is_equal(Vector2(0.0, 1.0))
	assert_float(SwingTrail.window(ACTIVE_S + FADE_S * 0.5, ACTIVE_S, FADE_S).x).is_equal_approx(0.5, 0.0001)
	assert_float(SwingTrail.life(ACTIVE_S, FADE_S)).is_equal_approx(ACTIVE_S + FADE_S, 0.0001)


func test_fade_is_stepped_not_smooth() -> void:
	assert_float(SwingTrail.alpha_at(ACTIVE_S * 0.5, ACTIVE_S, FADE_S, 4)).is_equal(1.0)
	assert_float(SwingTrail.alpha_at(ACTIVE_S + FADE_S * 0.3, ACTIVE_S, FADE_S, 4)).is_equal(0.75)
	assert_float(SwingTrail.alpha_at(ACTIVE_S + FADE_S * 0.9, ACTIVE_S, FADE_S, 4)).is_equal(0.25)
	assert_float(SwingTrail.alpha_at(ACTIVE_S + FADE_S, ACTIVE_S, FADE_S, 4)).is_equal(0.0)


func test_blocks_taper_from_one_pixel_at_the_tail_to_full_at_the_head() -> void:
	assert_float(SwingTrail.block_size(0, 10, 8.0, GRID)).is_equal(GRID)
	assert_float(SwingTrail.block_size(9, 10, 8.0, GRID)).is_equal(8.0)
	assert_float(fmod(SwingTrail.block_size(4, 10, 8.0, GRID), GRID)).is_equal(0.0)


func test_heavier_weapons_and_heavies_are_thicker() -> void:
	assert_float(SwingTrail.thickness(CFG, "warhammer", false)).is_greater(SwingTrail.thickness(CFG, "shortsword", false))
	assert_float(SwingTrail.thickness(CFG, "warhammer", true)).is_equal_approx(12.0, 0.0001)


func test_colour_is_the_weapons_and_spark_on_a_crit() -> void:
	assert_bool(SwingTrail.colour(CFG, "warhammer", false) == CombatPalette.HONEY).is_true()
	assert_bool(SwingTrail.colour(CFG, "unknown_weapon", false) == CombatPalette.CANDLE).is_true()
	assert_bool(SwingTrail.colour(CFG, "warhammer", true) == CombatPalette.SPARK).is_true()


func test_every_fixture_weapon_move_has_a_trail_matching_its_reach() -> void:
	for w: Dictionary in [CombatTestData.shortsword(), CombatTestData.twin_daggers(), CombatTestData.spear()]:
		for move_id: String in (w["attacks"] as Dictionary):
			var m: AttackMove = AttackMove.from_dict(StringName(move_id), w["attacks"][move_id])
			var pts: PackedVector2Array = SwingTrail.points(m.size, m.offset, 0.0, 1.0, 3.0, GRID)
			assert_int(pts.size()).is_greater(3)
			var far: float = 0.0
			for p: Vector2 in pts:
				far = maxf(far, p.x)
			if SwingTrail.shape_for(m.size, m.offset) != SwingTrail.Shape.DOWN:
				assert_float(far).is_equal_approx(m.offset.x + m.size.x * 0.5, GRID)


func test_a_first_frame_hit_stop_still_shows_part_of_the_arc() -> void:
	var w: Vector2 = SwingTrail.window(0.0, ACTIVE_S, FADE_S, 0.05, 0.45)
	assert_float(w.y).is_equal_approx(0.45, 0.0001)
	assert_float(SwingTrail.window(0.05, ACTIVE_S, FADE_S, 0.05, 0.45).y).is_equal(1.0)
