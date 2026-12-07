extends GdUnitTestSuite
## BubbleBarks: the tavern regulars' ambient barks (7.2). Conditions,
## weighting, no quick repeats, token filling, speaker choice and the
## schedule's seeded determinism. Fixtures are built inline (no file I/O).

const IDLE_A: Dictionary = {"text": "Idle one."}
const IDLE_B: Dictionary = {"text": "Idle two."}
const IDLE_C: Dictionary = {"text": "Idle three."}
const ON_DEATH: Dictionary = {"text": "Up you get.", "when": {"last_result": "death"}}
const KILLER: Dictionary = {"text": "The {killer_name}, was it?", "when": {"last_result": "death"}}
const RICH: Dictionary = {"text": "{embers} Embers!", "when": {"embers": {"min": 100}}}


func _rng(seed_value: int = 11) -> RandomNumberGenerator:
	var r := RandomNumberGenerator.new()
	r.seed = seed_value
	return r


func _barks(lines: Dictionary, schedule: Dictionary = {}) -> BubbleBarks:
	return BubbleBarks.new({"lines": lines, "schedule": schedule})


func _state(result: String = "", embers: int = 0, killer_name: String = "") -> Dictionary:
	return TavernBubbles.facts(result, "", killer_name, embers, 0, false, 1, 0, 0)


func test_matches_plain_values_lists_and_ranges() -> void:
	var s: Dictionary = {"last_result": "death", "embers": 120, "veteran": true}
	assert_bool(BubbleBarks.matches({}, s)).is_true()
	assert_bool(BubbleBarks.matches(null, s)).is_true()
	assert_bool(BubbleBarks.matches({"last_result": "death"}, s)).is_true()
	assert_bool(BubbleBarks.matches({"last_result": "victory"}, s)).is_false()
	assert_bool(BubbleBarks.matches({"last_result": ["victory", "death"]}, s)).is_true()
	assert_bool(BubbleBarks.matches({"embers": {"min": 100}}, s)).is_true()
	assert_bool(BubbleBarks.matches({"embers": {"max": 100}}, s)).is_false()
	assert_bool(BubbleBarks.matches({"veteran": true}, s)).is_true()
	assert_bool(BubbleBarks.matches({"veteran": false}, s)).is_false()
	# A fact the state lacks never passes a condition on it.
	assert_bool(BubbleBarks.matches({"runs": 0}, s)).is_false()


func test_reactions_only_open_when_their_state_holds() -> void:
	var lines: Array = [IDLE_A, ON_DEATH]
	assert_array(Array(BubbleBarks.eligible(lines, _state("")))).contains_exactly([0])
	assert_array(Array(BubbleBarks.eligible(lines, _state("death")))).contains_exactly([0, 1])


func test_a_line_whose_token_has_no_value_is_left_out() -> void:
	var lines: Array = [KILLER]
	assert_int(BubbleBarks.eligible(lines, _state("death", 0, "")).size()).is_equal(0)
	assert_int(BubbleBarks.eligible(lines, _state("death", 0, "Rat King")).size()).is_equal(1)


func test_fill_prints_whole_numbers_without_a_point() -> void:
	assert_str(BubbleBarks.fill("{embers} Embers!", {"embers": 150.0})).is_equal("150 Embers!")
	assert_str(BubbleBarks.fill("The {killer_name}.", {"killer_name": "Rat King"})).is_equal("The Rat King.")
	assert_str(BubbleBarks.fill("The {killer_name}.", {"killer_name": ""})).is_equal("The {killer_name}.")


func test_a_reaction_weighs_more_than_an_idle_line() -> void:
	assert_float(BubbleBarks.weight(IDLE_A, 3.0)).is_equal(1.0)
	assert_float(BubbleBarks.weight(ON_DEATH, 3.0)).is_equal(3.0)
	assert_float(BubbleBarks.weight({"text": "x", "when": {}}, 3.0)).is_equal(1.0)
	# Over many draws the one reaction beside one idle line wins about 3 to 1.
	var picker: BubbleBarks = _barks({"mara": [IDLE_A, ON_DEATH]}, {"recent_lines": 0})
	var rng := _rng(5)
	var reactions: int = 0
	for i: int in 400:
		if picker.pick_index("mara", _state("death"), rng) == 1:
			reactions += 1
	assert_int(reactions).is_between(250, 350)


func test_nobody_repeats_a_recent_line_while_another_is_open() -> void:
	var picker: BubbleBarks = _barks({"pip": [IDLE_A, IDLE_B, IDLE_C]}, {"recent_lines": 2})
	var rng := _rng(3)
	var said: Array[int] = []
	for i: int in 30:
		said.append(picker.pick_index("pip", {}, rng))
	for i: int in range(2, said.size()):
		assert_bool(said[i] == said[i - 1] or said[i] == said[i - 2]).is_false()


func test_a_single_line_pool_still_speaks() -> void:
	var picker: BubbleBarks = _barks({"brenna": [{"text": "Hm."}]})
	var rng := _rng()
	assert_str(picker.pick("brenna", {}, rng)).is_equal("Hm.")
	assert_str(picker.pick("brenna", {}, rng)).is_equal("Hm.")
	assert_str(picker.pick("nobody", {}, rng)).is_equal("")


func test_the_speaker_changes_while_someone_else_can_speak() -> void:
	var picker: BubbleBarks = _barks({"mara": [IDLE_A], "pip": [IDLE_B], "hal": []})
	var rng := _rng(9)
	var last: String = ""
	for i: int in 20:
		var who: String = picker.choose_speaker(["mara", "pip", "hal"], rng)
		assert_str(who).is_not_equal("hal")
		assert_str(who).is_not_equal(last)
		last = who
	assert_str(picker.choose_speaker(["hal"], rng)).is_equal("")


func test_the_same_seed_replays_the_same_evening() -> void:
	var lines: Dictionary = {"mara": [IDLE_A, IDLE_B, ON_DEATH], "pip": [IDLE_C, RICH]}
	var out: Array = []
	for run: int in 2:
		var picker: BubbleBarks = _barks(lines)
		var rng := _rng(42)
		var log: Array = [picker.first_delay(rng)]
		for i: int in 10:
			var who: String = picker.choose_speaker(["mara", "pip"], rng)
			log.append(who)
			log.append(picker.pick(who, _state("death", 150), rng))
			log.append(picker.next_delay(rng))
		out.append(log)
	assert_array(out[0]).is_equal(out[1])


func test_delays_stay_inside_their_knobs() -> void:
	var picker: BubbleBarks = _barks({}, {"first_delay_min_s": 1, "first_delay_max_s": 2, "delay_min_s": 5, "delay_max_s": 7})
	var rng := _rng()
	for i: int in 50:
		assert_float(picker.first_delay(rng)).is_between(1.0, 2.0)
		assert_float(picker.next_delay(rng)).is_between(5.0, 7.0)
	# Bad or missing knobs fall back to the defaults.
	assert_float(BubbleBarks.new({"schedule": {"hear_px": "far"}}).knob("hear_px")).is_equal(300.0)


func test_bare_name_drops_a_leading_article_once() -> void:
	var the: PackedStringArray = PackedStringArray(["The "])
	assert_str(TavernBubbles.bare_name("The Rat King", the)).is_equal("Rat King")
	assert_str(TavernBubbles.bare_name("Cellar Grunt", the)).is_equal("Cellar Grunt")
	assert_str(TavernBubbles.bare_name("The ", the)).is_equal("The ")
	assert_str(TavernBubbles.bare_name("The Rat King", PackedStringArray())).is_equal("The Rat King")


func test_anchor_prefers_the_candle_then_the_name_then_the_head() -> void:
	assert_float(TavernBubbles.anchor_y(100.0, 90.0, 80.0, true, true)).is_equal(80.0)
	assert_float(TavernBubbles.anchor_y(100.0, 90.0, 80.0, true, false)).is_equal(90.0)
	assert_float(TavernBubbles.anchor_y(100.0, 90.0, 80.0, false, false)).is_equal(100.0)
	assert_float(TavernBubbles.anchor_y(100.0, INF, INF, true, true)).is_equal(100.0)
