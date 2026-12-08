extends GdUnitTestSuite
## The painted fire wall of boss floor eruptions (FlameWallFx): frame and
## tiling maths (pure), and that the shipped strip matches its sidecar and
## keeps to the effect rules (master fire colours, alpha 0 or 255).

const CELL := Vector2i(64, 96)
const BAND_PX: float = 128.0
const ODD_PX: float = 150.0
const FIRE: Array[String] = ["4a1420", "7a1f2b", "b3322f", "e0602f", "f7a13b", "ffe27a"]
const BED: Array[String] = ["4a1420", "7a1f2b", "b3322f"]
const FULL_H: int = 80
const CAP: int = 20


func test_frames_loop() -> void:
	assert_int(FlameWallFx.frame_at(0.0, 0.07, 6)).is_equal(0)
	assert_int(FlameWallFx.frame_at(0.075, 0.07, 6)).is_equal(1)
	assert_int(FlameWallFx.frame_at(0.43, 0.07, 6)).is_equal(0)
	assert_int(FlameWallFx.frame_at(-1.0, 0.07, 6)).is_equal(0)
	assert_int(FlameWallFx.frame_at(1.0, 0.07, 0)).is_equal(0)


func test_pieces_cover_a_band_exactly_once() -> void:
	for width: float in [BAND_PX, ODD_PX, 20.0]:
		var covered: int = 0
		var next_x: int = 0
		for p: Variant in FlameWallFx.pieces(width, CELL):
			assert_int(int(p[0])).is_equal(next_x)
			assert_int(int(p[2]) + int(p[1])).is_less_equal(CELL.x)
			assert_int(int(p[2])).is_greater_equal(0)
			next_x += int(p[1])
			covered += int(p[1])
		assert_int(covered).is_equal(roundi(width))


func test_pieces_are_centred() -> void:
	var ps: Array = FlameWallFx.pieces(ODD_PX, CELL)
	var first: Array = ps[0]
	var last: Array = ps[ps.size() - 1]
	assert_int(int(first[2])).is_equal(CELL.x - int(last[1]))
	assert_array(FlameWallFx.pieces(0.0, CELL)).is_empty()


func test_columns_taper_at_both_ends() -> void:
	var w: int = int(BAND_PX)
	@warning_ignore("integer_division")
	assert_int(FlameWallFx.column_height(w / 2, w, FULL_H, CAP)).is_equal(FULL_H)
	assert_int(FlameWallFx.column_height(CAP, w, FULL_H, CAP)).is_equal(FULL_H)
	var last: int = 0
	for x: int in range(0, CAP, 2):
		var h: int = FlameWallFx.column_height(x, w, FULL_H, CAP)
		assert_int(h).is_greater_equal(last)
		assert_int(h).is_less(FULL_H)
		# both ends are cut the same
		assert_int(FlameWallFx.column_height(w - 2 - x, w, FULL_H, CAP)).is_equal(h)
		last = h
	assert_int(FlameWallFx.column_height(0, w, FULL_H, 0)).is_equal(FULL_H)


func test_floors_fall_back_to_the_band_bottom_without_a_world() -> void:
	var r := Rect2(10.0, 200.0, BAND_PX, 72.0)
	var ys: PackedFloat32Array = FlameWallFx.floors(null, r)
	assert_int(ys.size()).is_equal(int(BAND_PX) / FlameWallFx.FLOOR_STEP)
	for y: float in ys:
		assert_float(y).is_equal(r.end.y)


func test_shipped_strip_matches_its_sidecar_and_the_fire_colours() -> void:
	var s: Dictionary = FlameWallFx.spec()
	assert_bool(s.is_empty()).is_false()
	var tex: Texture2D = load(FlameWallFx.DIR + str(s["file"])) as Texture2D
	assert_object(tex).is_not_null()
	var img: Image = tex.get_image()
	img.convert(Image.FORMAT_RGBA8)
	assert_int(img.get_width()).is_equal(int(s["frames"]) * int(s["cell"][0]))
	assert_int(img.get_height()).is_equal(int(s["cell"][1]))
	var bad: int = 0
	var bottom_filled: int = 0
	var pale_bed: int = 0
	var bed_top: int = img.get_height() - int(s["bed"])
	for y: int in img.get_height():
		for x: int in img.get_width():
			var c: Color = img.get_pixel(x, y)
			if c.a8 == 0:
				continue
			if c.a8 != 255 or not FIRE.has(c.to_html(false)):
				bad += 1
			elif y == img.get_height() - 1:
				bottom_filled += 1
			# the ember bed is dark red below its glowing crust (its top two rows)
			if y >= bed_top + 2 and not BED.has(c.to_html(false)):
				pale_bed += 1
	assert_int(bad).is_equal(0)
	assert_int(pale_bed).is_equal(0)
	# the wall stands on the floor: its bottom row has no holes
	assert_int(bottom_filled).is_equal(img.get_width())
