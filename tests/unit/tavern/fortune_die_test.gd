extends GdUnitTestSuite
## FortuneDie: Ysolde's die on the pixel grid (polish round 3). Its path is
## whole pixels from the throw to rest, it rests centred on the cloth, and
## it shows the crit and fumble dice on a natural 20 and 1.


func test_offset_starts_at_the_throw_and_ends_at_rest() -> void:
	assert_that(FortuneDie.offset_at(0.0, -60, 50, 3)).is_equal(Vector2i(-60, -50))
	assert_that(FortuneDie.offset_at(1.0, -60, 50, 3)).is_equal(Vector2i.ZERO)


func test_offset_never_goes_below_the_cloth_or_past_rest() -> void:
	for i: int in 101:
		var o: Vector2i = FortuneDie.offset_at(float(i) / 100.0, -60, 50, 3)
		assert_int(o.y).is_less_equal(0)
		assert_int(o.x).is_less_equal(0)
		assert_int(o.x).is_greater_equal(-60)


func test_each_hop_is_lower_than_the_one_before() -> void:
	var tops: Array[int] = [0, 0, 0, 0]
	for i: int in 1001:
		var k: float = float(i) / 1000.0
		var seg: int = FortuneDie.segment_at(k, 3)
		if seg > 0:
			tops[seg] = mini(tops[seg], FortuneDie.offset_at(k, -60, 50, 3).y)
	assert_int(tops[1]).is_less(tops[2])
	assert_int(tops[2]).is_less(tops[3])


func test_segment_counts_the_fall_and_each_bounce() -> void:
	assert_int(FortuneDie.segment_at(0.0, 3)).is_equal(0)
	assert_int(FortuneDie.segment_at(0.3, 3)).is_equal(1)
	assert_int(FortuneDie.segment_at(1.0, 3)).is_equal(3)


func test_rest_corner_centres_the_die_on_whole_pixels() -> void:
	assert_that(FortuneDie.rest_corner(Vector2(200, 170))).is_equal(Vector2i(68, 53))
	assert_that(FortuneDie.rest_corner(Vector2(201, 171))).is_equal(Vector2i(68, 53))


func test_squash_is_whole_pixels_within_its_limit() -> void:
	assert_int(FortuneDie.squash_px_for(0.0)).is_equal(0)
	assert_int(FortuneDie.squash_px_for(1.0)).is_equal(FortuneDie.SQUASH_PX)
	assert_int(FortuneDie.squash_px_for(2.0)).is_equal(FortuneDie.SQUASH_PX)


func test_natural_twenty_and_one_take_the_crit_and_fumble_dice() -> void:
	assert_str(String(FortuneDie.look_for(20))).is_equal("crit")
	assert_str(String(FortuneDie.look_for(1))).is_equal("fumble")
	assert_str(String(FortuneDie.look_for(11))).is_equal("velvet")


func test_die_is_the_kit_glyph_at_64_px_and_never_transformed() -> void:
	var die: FortuneDie = auto_free(FortuneDie.new())
	add_child(die)
	die.size = Vector2(200, 170)
	die.show_face(17)
	var glyph: D20Glyph = null
	for c: Node in die.get_children():
		if c is D20Glyph:
			glyph = c
	assert_object(glyph).is_not_null()
	assert_int(glyph.die_size).is_equal(FortuneDie.DIE_PX)
	assert_that(glyph.scale).is_equal(Vector2.ONE)
	assert_float(glyph.rotation).is_equal(0.0)
	assert_that(glyph.position).is_equal(Vector2(68, 53))
	assert_int(glyph.face).is_equal(17)


# Regression (2026-12-07): round 3 kept the die upright, so Ysolde's throw
# only bounced. It rolls again, turned in game pixels, and lands upright.
func test_die_rolls_while_thrown_and_rests_upright() -> void:
	var die: FortuneDie = auto_free(FortuneDie.new())
	add_child(die)
	die.size = Vector2(200, 170)
	var rng := RandomNumberGenerator.new()
	rng.seed = 7
	die.throw(12, rng)
	var glyph: D20Glyph = null
	for c: Node in die.get_children():
		if c is D20Glyph:
			glyph = c
	var steps: Dictionary = {}
	for i: int in 20:
		die._process(die.tumble_s / 20.0)
		if die.is_rolling():
			steps[D20Glyph.spin_step(glyph.spin)] = true
	assert_int(steps.size()).is_greater(4)
	assert_bool(die.is_rolling()).is_false()
	assert_float(glyph.spin).is_equal(0.0)
	assert_float(glyph.rotation).is_equal(0.0)
