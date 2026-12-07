extends GdUnitTestSuite
## D20Glyph.spin: a rolling die is turned in game pixels, not by the
## renderer, so the throw reads as a roll and stays on the pixel grid
## (art bible 8.1). Regression for Ysolde's die only bouncing (2026-12-07).


func test_roll_spin_starts_turned_and_ends_upright() -> void:
	assert_float(D20Glyph.roll_spin(0.0, 3.0)).is_equal_approx(TAU * 3.0, 0.0001)
	assert_float(D20Glyph.roll_spin(1.0, 3.0)).is_equal(0.0)


func test_roll_spin_slows_as_it_lands() -> void:
	var early: float = D20Glyph.roll_spin(0.0, 2.0) - D20Glyph.roll_spin(0.1, 2.0)
	var late: float = D20Glyph.roll_spin(0.8, 2.0) - D20Glyph.roll_spin(0.9, 2.0)
	assert_float(early).is_greater(late)
	assert_float(late).is_greater(0.0)


func test_spin_step_wraps_whole_turns_to_upright() -> void:
	assert_int(D20Glyph.spin_step(0.0)).is_equal(0)
	assert_int(D20Glyph.spin_step(TAU * 2.0)).is_equal(0)
	assert_int(D20Glyph.spin_step(TAU / float(D20Glyph.SPIN_STEPS))).is_equal(1)
	assert_int(D20Glyph.spin_step(-TAU / float(D20Glyph.SPIN_STEPS))).is_equal(D20Glyph.SPIN_STEPS - 1)


func test_turned_die_differs_from_upright_and_keeps_its_pixels_whole() -> void:
	var upright: Image = D20Glyph.spun_image(64, &"velvet", 17, 2, 0)
	var turned: Image = D20Glyph.spun_image(64, &"velvet", 17, 2, 5)
	assert_that(turned.get_size()).is_equal(Vector2i(64, 64))
	assert_bool(upright.get_data() == turned.get_data()).is_false()
	var opaque: int = 0
	for y: int in 64:
		for x: int in 64:
			var a: float = turned.get_pixel(x, y).a
			assert_bool(a == 0.0 or a == 1.0).is_true()
			if a == 1.0:
				opaque += 1
	assert_int(opaque).is_greater(1000)


func test_scale2x_doubles_and_only_copies_colours() -> void:
	var img := Image.create_empty(2, 2, false, Image.FORMAT_RGBA8)
	img.set_pixel(0, 0, Color.RED)
	img.set_pixel(1, 0, Color.BLUE)
	img.set_pixel(0, 1, Color.BLUE)
	img.set_pixel(1, 1, Color.RED)
	var out: Image = D20Glyph.scale2x(img)
	assert_that(out.get_size()).is_equal(Vector2i(4, 4))
	for y: int in 4:
		for x: int in 4:
			var c: Color = out.get_pixel(x, y)
			assert_bool(c == Color.RED or c == Color.BLUE).is_true()
