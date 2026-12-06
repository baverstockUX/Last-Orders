extends GdUnitTestSuite
## PopupStack: combat text above the player stacks and never overlaps
## (hud-and-menus.md rule 4 and Edge Cases "Two pop-ups at once").

const SCREEN := Rect2(4, 4, 632, 352)
const HEAD := Vector2(320, 246)


func _sizes(list: Array) -> Array[Vector2]:
	var out: Array[Vector2] = []
	for v: Variant in list:
		out.append(v as Vector2)
	return out


func test_crit_and_save_in_the_same_moment_do_not_overlap() -> void:
	# The old HUD drew "NAT 20! CRIT" (big, popping) over "SAVE FAILED".
	var crit := Vector2(124, 31)
	var save := Vector2(196, 22)
	var sizes: Array[Vector2] = _sizes([save, crit])
	var at: PackedVector2Array = PopupStack.place(HEAD, sizes, PackedFloat32Array([0.0, 0.0]), 2.0, SCREEN)
	assert_bool(PopupStack.any_overlap(at, sizes)).is_false()
	# The newest (the crit) sits on the anchor; the save card is pushed above it.
	assert_float(at[1].y + crit.y).is_less_equal(HEAD.y)
	assert_float(at[0].y + save.y).is_less_equal(at[1].y - 2.0)


func test_risen_popups_never_fall_onto_newer_ones() -> void:
	var sizes: Array[Vector2] = _sizes([Vector2(80, 20), Vector2(120, 30), Vector2(90, 18)])
	for r0: float in [0.0, 4.0, 12.0]:
		for r1: float in [0.0, 6.0, 12.0]:
			for r2: float in [0.0, 3.0, 12.0]:
				var at: PackedVector2Array = PopupStack.place(HEAD, sizes, PackedFloat32Array([r0, r1, r2]), 2.0, SCREEN)
				assert_bool(PopupStack.any_overlap(at, sizes)).is_false()


func test_a_popup_rises_freely_when_nothing_is_below() -> void:
	var sizes: Array[Vector2] = _sizes([Vector2(100, 20)])
	var at: PackedVector2Array = PopupStack.place(HEAD, sizes, PackedFloat32Array([7.0]), 2.0, SCREEN)
	assert_float(at[0].y).is_equal(HEAD.y - 7.0 - 20.0)
	assert_float(at[0].x).is_equal(HEAD.x - 50.0)


func test_positions_are_whole_pixels() -> void:
	var sizes: Array[Vector2] = _sizes([Vector2(101, 21), Vector2(57, 13)])
	var at: PackedVector2Array = PopupStack.place(Vector2(200.5, 180.25), sizes, PackedFloat32Array([2.5, 0.75]), 2.0, SCREEN)
	for p: Vector2 in at:
		assert_float(p.x).is_equal(roundf(p.x))
		assert_float(p.y).is_equal(roundf(p.y))
	assert_bool(PopupStack.any_overlap(at, sizes)).is_false()


func test_column_stays_on_screen_at_the_edges() -> void:
	var sizes: Array[Vector2] = _sizes([Vector2(200, 22), Vector2(124, 31)])
	# Player at the far left and near the top of the screen.
	var at: PackedVector2Array = PopupStack.place(Vector2(10, 30), sizes, PackedFloat32Array([0.0, 0.0]), 2.0, SCREEN)
	for i: int in at.size():
		assert_float(at[i].x).is_greater_equal(SCREEN.position.x)
		assert_float(at[i].y).is_greater_equal(SCREEN.position.y)
		assert_float(at[i].x + sizes[i].x).is_less_equal(SCREEN.end.x)
	assert_bool(PopupStack.any_overlap(at, sizes)).is_false()


func test_overflow_drops_the_oldest_beyond_the_cap() -> void:
	assert_int(PopupStack.overflow(3, 4)).is_equal(0)
	assert_int(PopupStack.overflow(6, 4)).is_equal(2)
	assert_int(PopupStack.overflow(2, 0)).is_equal(1)


func test_empty_stack_places_nothing() -> void:
	var at: PackedVector2Array = PopupStack.place(HEAD, _sizes([]), PackedFloat32Array(), 2.0, SCREEN)
	assert_int(at.size()).is_equal(0)


func test_a_banner_under_the_stack_is_reported_so_it_can_make_way() -> void:
	var sizes: Array[Vector2] = _sizes([Vector2(124, 22), Vector2(150, 24)])
	var at: PackedVector2Array = PopupStack.place(HEAD, sizes, PackedFloat32Array([0.0, 0.0]), 2.0, SCREEN)
	var over := Rect2(Vector2(at[1].x + 10.0, at[1].y + 4.0), Vector2(160, 30))
	var clear := Rect2(Vector2(at[0].x, at[0].y - 80.0), Vector2(160, 30))
	assert_bool(PopupStack.hits(at, sizes, over)).is_true()
	assert_bool(PopupStack.hits(at, sizes, clear)).is_false()
	assert_bool(PopupStack.hits(at, sizes, Rect2())).is_false()


func test_the_column_steps_aside_from_the_wave_banner() -> void:
	# The save card at 150% text is wide enough to reach the banner band.
	var sizes: Array[Vector2] = _sizes([Vector2(220, 40), Vector2(124, 31)])
	var banner := Rect2(240, 150, 160, 30)
	var head := Vector2(320, 220)
	var at: PackedVector2Array = PopupStack.place(head, sizes, PackedFloat32Array([0.0, 0.0]), 2.0, SCREEN, banner)
	assert_bool(PopupStack.any_overlap(at, sizes)).is_false()
	for i: int in at.size():
		assert_bool(Rect2(at[i], sizes[i]).intersects(banner)).is_false()
		assert_float(at[i].x).is_greater_equal(SCREEN.position.x)
		assert_float(at[i].x + sizes[i].x).is_less_equal(SCREEN.end.x)
