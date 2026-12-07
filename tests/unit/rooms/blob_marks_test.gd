extends GdUnitTestSuite
## BlobTerrain.variant_at (polish B, lane 6A revision): the rationed "mark"
## variants of a blob47.json. Decorated fills (a drain, a carving, an inlay)
## show at most once per window of a row and never twice in a short run;
## without a "marks" block every variant is as likely as before. Fixtures are
## built in code; the two shipped tables are read once to guard the wiring.

const WINDOW: int = 10
const SPAN: int = 3
const ROW_STEP: int = 4
## The shortest run that may never hold two marks (critic R1).
const RUN: int = 8
const SWEEP_W: int = 240
const SWEEP_H: int = 24
const MARKS: Array[int] = [3, 6]


static func _marked() -> BlobTerrain:
	return BlobTerrain.new({"mask_to_cell": {"0": [0, 4]},
		"marks": {"variants": MARKS, "window": WINDOW, "span": SPAN, "row_step": ROW_STEP}})


static func _variant(blob: BlobTerrain, x: int, y: int) -> int:
	return blob.variant_at(Vector2i(x, y), RoomPalette.hash3(x, y, 1))


func test_without_marks_the_variant_is_the_wrapped_hash() -> void:
	var blob := BlobTerrain.new({"mask_to_cell": {"0": [0, 4]}})
	assert_bool(blob.mark_variants.is_empty()).is_true()
	for h: int in [0, 5, 8, 11, 1234567]:
		assert_int(blob.variant_at(Vector2i(h, 2), h)).is_equal(h % BlobTerrain.VARIANTS)
	assert_int(blob.variant_at(Vector2i(0, 0), -1)).is_equal(BlobTerrain.VARIANTS - 1)


func test_marks_never_show_twice_in_a_short_run() -> void:
	var blob: BlobTerrain = _marked()
	var total: int = 0
	for y: int in SWEEP_H:
		var last: int = -SWEEP_W - RUN
		for x: int in range(-SWEEP_W, SWEEP_W):
			var v: int = _variant(blob, x, y)
			assert_bool(v >= 0 and v < BlobTerrain.VARIANTS).is_true()
			if MARKS.has(v):
				total += 1
				assert_int(x - last).override_failure_message("marks %d cells apart at (%d, %d)" % [x - last, x, y]).is_greater_equal(RUN)
				last = x
	# Rare, but not gone: some marks are laid, and far fewer than one cell in eight.
	assert_int(total).is_greater(0)
	assert_int(total).is_less(SWEEP_W * 2 * SWEEP_H / RUN / 2)


func test_marks_do_not_stack_down_a_wall() -> void:
	var blob: BlobTerrain = _marked()
	for x: int in range(-40, 40):
		var last: int = -SWEEP_H - ROW_STEP
		for y: int in range(-SWEEP_H, SWEEP_H):
			if MARKS.has(_variant(blob, x, y)):
				assert_int(y - last).is_greater_equal(ROW_STEP)
				last = y


func test_every_plain_variant_is_still_used() -> void:
	var blob: BlobTerrain = _marked()
	var seen: Dictionary = {}
	for y: int in SWEEP_H:
		for x: int in SWEEP_W:
			seen[_variant(blob, x, y)] = true
	assert_int(seen.size()).is_equal(BlobTerrain.VARIANTS)


func test_variant_at_is_stable_for_a_cell() -> void:
	var blob: BlobTerrain = _marked()
	for cell: Vector2i in [Vector2i(0, 0), Vector2i(13, 7), Vector2i(-5, 21)]:
		assert_int(_variant(blob, cell.x, cell.y)).is_equal(_variant(blob, cell.x, cell.y))


func test_a_malformed_marks_block_is_ignored() -> void:
	for bad: Variant in [[], {"variants": [3]}, {"variants": "x", "window": 10}, {"variants": [0, 1, 2, 3, 4, 5, 6, 7], "window": 10}, {"variants": [42], "window": 10}]:
		var blob := BlobTerrain.new({"mask_to_cell": {"0": [0, 4]}, "marks": bad})
		assert_bool(blob.mark_variants.is_empty()).is_true()
		assert_int(blob.variant_at(Vector2i(4, 4), 13)).is_equal(13 % BlobTerrain.VARIANTS)


func test_shipped_act_tables_ration_their_marks_and_act_one_does_not() -> void:
	for biome: String in ["act2", "act3"]:
		var blob: BlobTerrain = BlobTerrain.load_biome(biome)
		assert_object(blob).is_not_null()
		assert_int(blob.mark_variants.size()).is_greater(0)
		assert_int(blob.mark_window - blob.mark_span + 1).is_greater_equal(RUN)
	assert_bool(BlobTerrain.load_biome("act1").mark_variants.is_empty()).is_true()
