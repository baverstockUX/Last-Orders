extends GdUnitTestSuite
## EventPlateMotes: the plate's dust, drips, gilt and embers are seeded,
## stay inside the plate and move the way their kind says.

const BOUNDS := Vector2i(256, 192)
const SEED: int = 4242
const KINDS: Array[StringName] = [&"dust", &"drip", &"gilt", &"ember"]


func _run(m: EventPlateMotes, steps: int, delta: float) -> void:
	for i: int in steps:
		m.step(delta)


func test_same_seed_gives_the_same_motes() -> void:
	for kind: StringName in KINDS:
		var a := EventPlateMotes.new(kind, 12, BOUNDS, SEED, 4.0)
		var b := EventPlateMotes.new(kind, 12, BOUNDS, SEED, 4.0)
		_run(a, 90, 1.0 / 30.0)
		_run(b, 90, 1.0 / 30.0)
		assert_array(a.points()).is_equal(b.points())


func test_different_seeds_give_different_motes() -> void:
	var a := EventPlateMotes.new(&"dust", 12, BOUNDS, SEED, 4.0)
	var b := EventPlateMotes.new(&"dust", 12, BOUNDS, SEED + 1, 4.0)
	assert_array(a.points()).is_not_equal(b.points())


func test_count_is_what_was_asked_and_never_negative() -> void:
	assert_int(EventPlateMotes.new(&"dust", 10, BOUNDS, SEED).count()).is_equal(10)
	assert_int(EventPlateMotes.new(&"dust", 0, BOUNDS, SEED).count()).is_equal(0)
	assert_int(EventPlateMotes.new(&"dust", -3, BOUNDS, SEED).count()).is_equal(0)
	assert_int(EventPlateMotes.new(&"drip", 0, BOUNDS, SEED).points().size()).is_equal(0)


func test_motes_stay_inside_the_plate_for_a_long_time() -> void:
	for kind: StringName in KINDS:
		var m := EventPlateMotes.new(kind, 16, BOUNDS, SEED, 6.0)
		for i: int in 600:
			m.step(1.0 / 20.0)
			for p: Vector2i in m.points():
				assert_bool(p.x >= 0 and p.y >= 0 and p.x < BOUNDS.x and p.y < BOUNDS.y) \
					.override_failure_message("%s mote left the plate at %s" % [kind, p]).is_true()


func test_dust_and_embers_rise_and_drips_fall() -> void:
	var dirs: Dictionary = {&"dust": -1, &"ember": -1, &"drip": 1}
	for kind: StringName in dirs:
		var m := EventPlateMotes.new(kind, 20, BOUNDS, SEED, 4.0)
		var before: Array[Vector2i] = m.points()
		m.step(1.0)
		var after: Array[Vector2i] = m.points()
		var right_way: int = 0
		for i: int in before.size():
			if signi(after[i].y - before[i].y) == int(dirs[kind]):
				right_way += 1
		# a mote that wraps round the plate edge in this step moves the other way
		assert_int(right_way).override_failure_message("%s: %d of 20 moved the right way" % [kind, right_way]) \
			.is_greater_equal(16)


func test_gilt_twinkles_so_some_motes_hide() -> void:
	var m := EventPlateMotes.new(&"gilt", 12, BOUNDS, SEED, 2.5)
	var fewest: int = 12
	for i: int in 120:
		m.step(1.0 / 20.0)
		fewest = mini(fewest, m.points().size())
	assert_int(fewest).is_less(12)


func test_drips_are_two_pixels_tall_and_the_rest_one() -> void:
	assert_int(EventPlateMotes.new(&"drip", 1, BOUNDS, SEED).mote_height()).is_equal(2)
	for kind: StringName in [&"dust", &"gilt", &"ember"]:
		assert_int(EventPlateMotes.new(kind, 1, BOUNDS, SEED).mote_height()).is_equal(1)


func test_a_zero_or_negative_step_changes_nothing() -> void:
	var m := EventPlateMotes.new(&"ember", 8, BOUNDS, SEED, 5.0)
	var before: Array[Vector2i] = m.points()
	m.step(0.0)
	m.step(-1.0)
	assert_array(m.points()).is_equal(before)
