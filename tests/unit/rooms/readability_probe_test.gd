extends GdUnitTestSuite
## ReadabilityProbe: the luma, contrast and region helpers behind the room
## readability evidence (scorecard lane room-readability).

const DARK: Color = Color(0.1, 0.1, 0.1)
const LIGHT: Color = Color(0.8, 0.8, 0.8)


static func _image(size: Vector2i, fill: Color) -> Image:
	var img := Image.create_empty(size.x, size.y, false, Image.FORMAT_RGBA8)
	img.fill(fill)
	return img


func test_luma_is_rec601_and_clamped() -> void:
	assert_float(ReadabilityProbe.luma(Color.WHITE)).is_equal_approx(1.0, 0.0001)
	assert_float(ReadabilityProbe.luma(Color.BLACK)).is_equal(0.0)
	assert_float(ReadabilityProbe.luma(Color(1, 0, 0))).is_equal_approx(0.299, 0.0001)
	assert_float(ReadabilityProbe.luma(Color(2, 2, 2))).is_equal(1.0)
	assert_float(ReadabilityProbe.luma(Color("#B3322F"))).is_equal_approx(RoomPalette.luminance(Color("#B3322F")), 0.0001)


func test_contrast_ratio_bounds_and_symmetry() -> void:
	assert_float(ReadabilityProbe.contrast_ratio(0.0, 1.0)).is_equal_approx(21.0, 0.0001)
	assert_float(ReadabilityProbe.contrast_ratio(0.4, 0.4)).is_equal(1.0)
	assert_float(ReadabilityProbe.contrast_ratio(0.1, 0.5)).is_equal(ReadabilityProbe.contrast_ratio(0.5, 0.1))


func test_mean_luma_respects_exclusions_and_clipping() -> void:
	var img := _image(Vector2i(20, 10), DARK)
	img.fill_rect(Rect2i(10, 0, 10, 10), LIGHT)
	var whole: float = ReadabilityProbe.mean_luma(img, [Rect2i(0, 0, 20, 10)], [], 1)
	assert_float(whole).is_equal_approx((0.1 + 0.8) * 0.5, 0.01)
	var dark_only: float = ReadabilityProbe.mean_luma(img, [Rect2i(-5, -5, 40, 40)], [Rect2i(10, 0, 10, 10)], 1)
	assert_float(dark_only).is_equal_approx(0.1, 0.01)
	assert_float(ReadabilityProbe.mean_luma(img, [Rect2i(100, 100, 4, 4)], [], 1)).is_equal(-1.0)


func test_sampling_step_counts_fewer_pixels_same_mean() -> void:
	var img := _image(Vector2i(16, 16), LIGHT)
	var full: Vector2 = ReadabilityProbe.luma_sum(img, [Rect2i(0, 0, 16, 16)], [], 1)
	var stepped: Vector2 = ReadabilityProbe.luma_sum(img, [Rect2i(0, 0, 16, 16)], [], 2)
	assert_float(full.y).is_equal(256.0)
	assert_float(stepped.y).is_equal(64.0)
	assert_float(stepped.x / stepped.y).is_equal_approx(full.x / full.y, 0.0001)


func test_quantile_picks_the_bright_end() -> void:
	var img := _image(Vector2i(10, 10), DARK)
	img.fill_rect(Rect2i(0, 0, 10, 2), LIGHT)
	assert_float(ReadabilityProbe.quantile_luma(img, Rect2i(0, 0, 10, 10), 0.9, 1)).is_equal_approx(0.8, 0.01)
	assert_float(ReadabilityProbe.quantile_luma(img, Rect2i(0, 0, 10, 10), 0.5, 1)).is_equal_approx(0.1, 0.01)
	assert_float(ReadabilityProbe.quantile_luma(img, Rect2i(50, 50, 2, 2), 0.5, 1)).is_equal(-1.0)


func test_ring_surrounds_without_overlapping() -> void:
	var r := Rect2i(10, 10, 6, 8)
	var ring: Array[Rect2i] = ReadabilityProbe.ring_rects(r, 3)
	var area: int = 0
	for band: Rect2i in ring:
		assert_bool(band.intersects(r)).is_false()
		area += band.get_area()
	assert_int(area).is_equal(r.grow(3).get_area() - r.get_area())


func test_figure_reads_a_light_figure_on_dark_ground() -> void:
	var img := _image(Vector2i(40, 40), DARK)
	img.fill_rect(Rect2i(15, 10, 10, 20), LIGHT)
	var f: Dictionary = ReadabilityProbe.figure(img, Rect2i(15, 10, 10, 20), 5, 1)
	assert_float(float(f["bright"])).is_equal_approx(0.8, 0.01)
	assert_float(float(f["ring"])).is_equal_approx(0.1, 0.01)
	assert_float(float(f["ratio"])).is_equal_approx(0.85 / 0.15, 0.2)
	assert_float(float(f["gap"])).is_equal_approx(0.7, 0.01)


func test_figure_off_image_reports_no_ratio() -> void:
	var img := _image(Vector2i(8, 8), DARK)
	var f: Dictionary = ReadabilityProbe.figure(img, Rect2i(100, 100, 4, 4), 2, 1)
	assert_float(float(f["ratio"])).is_equal(0.0)


func test_world_rect_maps_through_scale_and_offset() -> void:
	var xf := Transform2D.IDENTITY.scaled(Vector2(2, 2)) * Transform2D(0.0, Vector2(-100, -20))
	var r: Rect2i = ReadabilityProbe.to_image_rect(Rect2(110, 30, 16, 16), xf)
	assert_vector(Vector2(r.position)).is_equal(Vector2(20, 20))
	assert_vector(Vector2(r.size)).is_equal(Vector2(32, 32))
