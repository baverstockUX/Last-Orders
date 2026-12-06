extends GdUnitTestSuite
## StatIcons: the Training card icons are 16 px pixel art on the master
## palette (art bible 4.3: no blended pixels, at most 8 colours each).

const STATS: Array[StringName] = [&"might", &"finesse", &"wits", &"charm"]


func _palette() -> Array[Color]:
	var out: Array[Color] = []
	for c: Color in StatIcons.COLOURS.values():
		out.append(c)
	return out


func test_every_stat_has_a_16_px_icon() -> void:
	for stat: StringName in STATS:
		var img: Image = StatIcons.image(stat)
		assert_object(img).is_not_null()
		assert_int(img.get_width()).is_equal(StatIcons.SIZE)
		assert_int(img.get_height()).is_equal(StatIcons.SIZE)


func test_rows_are_all_icon_width() -> void:
	for stat: StringName in STATS:
		var rows: Array = StatIcons.ROWS[stat]
		assert_int(rows.size()).is_equal(StatIcons.SIZE)
		for row: Variant in rows:
			assert_int(str(row).length()).is_equal(StatIcons.SIZE)


func test_pixels_are_opaque_or_clear_and_on_palette() -> void:
	var palette: Array[Color] = _palette()
	for stat: StringName in STATS:
		var img: Image = StatIcons.image(stat)
		for y: int in img.get_height():
			for x: int in img.get_width():
				var px: Color = img.get_pixel(x, y)
				if px.a == 0.0:
					continue
				assert_float(px.a).is_equal(1.0)
				var found: bool = false
				for c: Color in palette:
					if px.is_equal_approx(c):
						found = true
						break
				assert_bool(found).override_failure_message("%s pixel %d,%d off palette" % [stat, x, y]).is_true()


func test_each_icon_uses_at_most_eight_colours() -> void:
	for stat: StringName in STATS:
		var img: Image = StatIcons.image(stat)
		var seen: Dictionary = {}
		for y: int in img.get_height():
			for x: int in img.get_width():
				var px: Color = img.get_pixel(x, y)
				if px.a > 0.0:
					seen[px.to_html()] = true
		assert_int(seen.size()).is_less_equal(8)


func test_texture_is_cached() -> void:
	assert_object(StatIcons.texture(&"wits")).is_same(StatIcons.texture(&"wits"))
