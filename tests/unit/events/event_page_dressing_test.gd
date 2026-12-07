extends GdUnitTestSuite
## EventPageDressing: the four brass tacks sit inside the leaf at its corners
## (covering the parchment's corner marks), the sprites use only their
## palette characters, and setup keeps the stains it is given.

const LEAF := Rect2(8, 4, 624, 328)


func _dressing(stains: Array = []) -> EventPageDressing:
	var d: EventPageDressing = auto_free(EventPageDressing.new())
	d.setup(LEAF, 300.0, stains)
	return d


func test_four_tacks_one_per_corner_inside_the_leaf() -> void:
	var c: Array[Vector2i] = _dressing().tack_centres()
	assert_int(c.size()).is_equal(4)
	var half: int = EventPageDressing.PATCH_HALF
	for p: Vector2i in c:
		var patch := Rect2i(p - Vector2i(half, half), Vector2i(half * 2 + 1, half * 2 + 1))
		assert_bool(Rect2i(LEAF).encloses(patch)).override_failure_message("tack patch %s leaves the leaf" % patch).is_true()
	assert_int(c[0].x).is_less(c[1].x)
	assert_int(c[0].y).is_less(c[3].y)


func test_tacks_cover_the_parchment_corner_marks() -> void:
	# Round 1 critic: a ring at about (620 to 628, 9 to 16) and a star at
	# about (13 to 17, 324 to 327), viewport px.
	var c: Array[Vector2i] = _dressing().tack_centres()
	var half: int = EventPageDressing.PATCH_HALF
	var top_right := Rect2i(c[1] - Vector2i(half, half), Vector2i(half * 2 + 1, half * 2 + 1))
	var bottom_left := Rect2i(c[3] - Vector2i(half, half), Vector2i(half * 2 + 1, half * 2 + 1))
	assert_bool(top_right.encloses(Rect2i(620, 9, 9, 8))).is_true()
	assert_bool(bottom_left.encloses(Rect2i(13, 324, 5, 4))).is_true()


func test_sprites_use_only_palette_characters() -> void:
	for rows: Array[String] in [EventPageDressing.TACK, EventPageDressing.STAIN]:
		for row: String in rows:
			for ch: String in row:
				assert_bool(ch == "." or EventPageDressing.COLOURS.has(ch)).override_failure_message("stray %s" % ch).is_true()


func test_tack_is_square_and_odd_so_it_centres_on_a_pixel() -> void:
	assert_int(EventPageDressing.TACK.size()).is_equal(EventPageDressing.TACK[0].length())
	assert_int(EventPageDressing.TACK.size() % 2).is_equal(1)


func test_setup_sizes_the_control_to_the_leaf() -> void:
	var d: EventPageDressing = _dressing([Vector2(586, 296)])
	assert_vector(d.size).is_equal(LEAF.end)


func test_stain_is_a_ring_with_the_page_left_in_its_centre() -> void:
	var rows: Array[String] = EventPageDressing.STAIN
	var mid: String = rows[rows.size() / 2]
	assert_str(mid[mid.length() / 2]).is_equal(".")
	var inked: int = 0
	var total: int = 0
	for row: String in rows:
		for ch: String in row:
			total += 1
			if ch != ".":
				inked += 1
	# A tide line, not a filled blot: well under half the box is inked.
	assert_float(float(inked) / float(total)).is_less(0.3)


func test_stain_ring_is_open_at_its_upper_right() -> void:
	var rows: Array[String] = EventPageDressing.STAIN
	var right_col: int = rows[0].length() - 1
	var top_right_ink: int = 0
	for y: int in 4:
		for x: int in range(right_col - 5, right_col + 1):
			if rows[y][x] != ".":
				top_right_ink += 1
	assert_int(top_right_ink).is_equal(0)
