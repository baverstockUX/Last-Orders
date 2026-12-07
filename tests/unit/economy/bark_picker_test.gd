extends GdUnitTestSuite
## The keeper's barks (polish A p3): picked with an injected RNG, never the
## same line of a pool twice running; the pools in data are the right size
## and in the house style.

const OCCASIONS: PackedStringArray = ["enter", "buy", "haggle_win", "haggle_fail", "reroll", "leave_empty", "cant_afford"]
const PICKS: int = 300
const SEED: int = 20261207


func _rng(seed_value: int = SEED) -> RandomNumberGenerator:
	var r := RandomNumberGenerator.new()
	r.seed = seed_value
	return r


func _data_pools() -> Dictionary:
	var doc: Dictionary = JSON.parse_string(FileAccess.get_file_as_string("res://data/balance/economy.json"))
	return doc["economy"]["merchant"]["barks"]


func test_never_the_same_line_twice_running() -> void:
	var picker := BarkPicker.new({"buy": ["a", "b", "c", "d"]}, _rng())
	var last: String = ""
	var seen: Dictionary = {}
	for i: int in PICKS:
		var line: String = picker.pick("buy")
		assert_str(line).is_not_equal(last)
		seen[line] = true
		last = line
	assert_int(seen.size()).is_equal(4)


func test_two_lines_alternate() -> void:
	var picker := BarkPicker.new({"x": ["a", "b"]}, _rng())
	var first: String = picker.pick("x")
	for i: int in 6:
		var want: String = first if i % 2 == 1 else ("b" if first == "a" else "a")
		assert_str(picker.pick("x")).is_equal(want)


func test_one_line_and_no_lines() -> void:
	var picker := BarkPicker.new({"x": ["only"], "empty": []}, _rng())
	assert_str(picker.pick("x")).is_equal("only")
	assert_str(picker.pick("x")).is_equal("only")
	assert_str(picker.pick("empty")).is_equal("")
	assert_str(picker.pick("no_such_occasion")).is_equal("")


func test_broken_data_says_nothing() -> void:
	assert_str(BarkPicker.new(null, _rng()).pick("enter")).is_equal("")
	assert_str(BarkPicker.new({"enter": "not a list"}, _rng()).pick("enter")).is_equal("")
	assert_array(Array(BarkPicker.new({"enter": ["ok", 3, "", "  "]}, _rng()).lines("enter"))).is_equal(["ok"])


func test_same_seed_same_barks() -> void:
	var a := BarkPicker.new({"x": ["a", "b", "c", "d", "e"]}, _rng(7))
	var b := BarkPicker.new({"x": ["a", "b", "c", "d", "e"]}, _rng(7))
	for i: int in 20:
		assert_str(a.pick("x")).is_equal(b.pick("x"))


func test_pools_keep_their_own_memory() -> void:
	var picker := BarkPicker.new({"x": ["a", "b"], "y": ["a", "b"]}, _rng())
	var x1: String = picker.pick("x")
	picker.pick("y")
	assert_str(picker.pick("x")).is_not_equal(x1)


func test_next_index_stays_in_range_and_moves_on() -> void:
	var rng: RandomNumberGenerator = _rng()
	for count: int in range(2, 7):
		for last: int in count:
			for i: int in 20:
				var n: int = BarkPicker.next_index(count, last, rng)
				assert_int(n).is_between(0, count - 1)
				assert_int(n).is_not_equal(last)
	assert_int(BarkPicker.next_index(1, 0, rng)).is_equal(0)
	assert_int(BarkPicker.next_index(3, 2, null)).is_equal(0)


func test_data_has_four_to_six_lines_for_every_occasion() -> void:
	var pools: Dictionary = _data_pools()
	var picker := BarkPicker.new(pools, _rng())
	for occasion: String in OCCASIONS:
		assert_int(picker.lines(occasion).size()).override_failure_message("barks.%s" % occasion).is_between(4, 6)


func test_data_lines_are_one_short_line_without_dashes() -> void:
	var pools: Dictionary = _data_pools()
	for occasion: String in pools:
		var lines: Array = pools[occasion]
		var unique: Dictionary = {}
		for l: String in lines:
			unique[l] = true
			assert_bool(l.contains("—") or l.contains("--") or l.contains("\n")).override_failure_message(l).is_false()
			assert_int(l.length()).override_failure_message(l).is_less_equal(60)
		assert_int(unique.size()).is_equal(lines.size())
