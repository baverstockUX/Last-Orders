extends GdUnitTestSuite
## PixelNumerals: the bible's 5 x 7 bitmap numerals with Ink outline
## (art-bible.md section 7). Checks sizes, glyph coverage, the outline rule
## and that baked textures obey the pixel rules (alpha 0 or 255, two colours,
## integer scale).

const ALL_CHARS: String = "0123456789+-x/% "


func test_every_glyph_is_five_by_seven() -> void:
	for ch: String in PixelNumerals.GLYPHS:
		var rows: Array = PixelNumerals.GLYPHS[ch]
		assert_int(rows.size()).override_failure_message("rows of '%s'" % ch).is_equal(PixelNumerals.GLYPH_H)
		for row: String in rows:
			assert_int(row.length()).override_failure_message("width of '%s'" % ch).is_equal(PixelNumerals.GLYPH_W)


func test_covers_the_agreed_character_set() -> void:
	assert_bool(PixelNumerals.supports(ALL_CHARS)).is_true()
	assert_bool(PixelNumerals.supports("X*")).is_true()
	assert_bool(PixelNumerals.supports("a")).is_false()


func test_digits_are_all_distinct() -> void:
	var seen: Dictionary = {}
	for ch: String in "0123456789+-x/%":
		var key: String = "|".join(PixelNumerals.GLYPHS[ch])
		assert_bool(seen.has(key)).override_failure_message("'%s' repeats another glyph" % ch).is_false()
		seen[key] = true


func test_text_size_includes_gap_and_outline() -> void:
	# One glyph: 5 + 2 outline by 7 + 2 outline.
	assert_that(PixelNumerals.text_size("7")).is_equal(Vector2i(7, 9))
	# n glyphs: 6n + 1 wide.
	assert_that(PixelNumerals.text_size("-12")).is_equal(Vector2i(19, 9))
	assert_that(PixelNumerals.text_size("20", 2)).is_equal(Vector2i(26, 18))
	assert_that(PixelNumerals.text_size("")).is_equal(Vector2i.ZERO)
	# Scale is clamped to whole numbers of at least 1.
	assert_that(PixelNumerals.text_size("1", 0)).is_equal(Vector2i(7, 9))


func test_outline_surrounds_every_fill_pixel() -> void:
	var text: String = "0123456789+-x/%"
	var size: Vector2i = PixelNumerals.text_size(text)
	var m: PackedByteArray = PixelNumerals.mask(text)
	assert_int(m.size()).is_equal(size.x * size.y)
	for y: int in size.y:
		for x: int in size.x:
			if m[y * size.x + x] != PixelNumerals.FILL:
				continue
			# Fill never touches the texture edge: the outline is inside the size.
			assert_bool(x > 0 and y > 0 and x < size.x - 1 and y < size.y - 1).is_true()
			for d: Vector2i in [Vector2i(1, 0), Vector2i(-1, 0), Vector2i(0, 1), Vector2i(0, -1)]:
				var v: int = m[(y + d.y) * size.x + x + d.x]
				assert_bool(v != PixelNumerals.EMPTY).override_failure_message("fill at %d,%d meets empty" % [x, y]).is_true()


func test_space_and_unknown_characters_draw_nothing() -> void:
	var m: PackedByteArray = PixelNumerals.mask(" ")
	for v: int in m:
		assert_int(v).is_equal(PixelNumerals.EMPTY)
	assert_str(PixelNumerals.glyph_for("q")).is_equal(" ")
	assert_str(PixelNumerals.glyph_for("X")).is_equal("x")


func test_texture_is_two_opaque_colours_at_integer_scale() -> void:
	var fill: Color = UiPalette.CANDLE
	var ink: Color = UiPalette.INK
	for scale: int in [1, 2, 3]:
		var tex: ImageTexture = PixelNumerals.make_texture("+20%", fill, scale, ink)
		var img: Image = tex.get_image()
		var size: Vector2i = PixelNumerals.text_size("+20%", scale)
		assert_int(img.get_width()).is_equal(size.x)
		assert_int(img.get_height()).is_equal(size.y)
		var fills: int = 0
		for y: int in img.get_height():
			for x: int in img.get_width():
				var c: Color = img.get_pixel(x, y)
				var a: int = roundi(c.a * 255.0)
				assert_bool(a == 0 or a == 255).is_true()
				if a == 0:
					continue
				var hex: String = c.to_html(false)
				assert_bool(hex == fill.to_html(false) or hex == ink.to_html(false)).is_true()
				if hex == fill.to_html(false):
					fills += 1
		# Every fill pixel is a whole scale x scale block.
		assert_int(fills % (scale * scale)).is_equal(0)


func test_scaled_texture_matches_the_mask_block_for_block() -> void:
	var tex: ImageTexture = PixelNumerals.make_texture("8", UiPalette.SOOT, 2, UiPalette.INK)
	var img: Image = tex.get_image()
	var m: PackedByteArray = PixelNumerals.mask("8")
	var size: Vector2i = PixelNumerals.text_size("8")
	for y: int in size.y:
		for x: int in size.x:
			var expected: bool = m[y * size.x + x] != PixelNumerals.EMPTY
			for sy: int in 2:
				for sx: int in 2:
					var a: float = img.get_pixel(x * 2 + sx, y * 2 + sy).a
					assert_bool(a > 0.5).is_equal(expected)


func test_draw_runs_inside_a_canvas_item() -> void:
	var node: Control = auto_free(Control.new())
	add_child(node)
	# Outside _draw Godot rejects draw calls with an error; the call itself
	# must not crash on empty text or a null canvas item.
	PixelNumerals.draw(null, Vector2.ZERO, "12", UiPalette.CANDLE)
	PixelNumerals.draw(node, Vector2.ZERO, "", UiPalette.CANDLE)
	assert_bool(is_instance_valid(node)).is_true()
