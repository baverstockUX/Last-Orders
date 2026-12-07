extends GdUnitTestSuite
## CardPicker (src/ui/common/cards): the node that plays a pick: its cues,
## one finished signal, skip, and the Reduce motion path.

const CFG: Dictionary = {"pulse_s": 0.1, "burn_s": 0.28, "fly_s": 0.28, "land_s": 0.12, "reduced_fade_s": 0.15}
const HOME := Vector2(270, 11)
const CARD := Vector2(148, 196)


func _row(count: int) -> Array[Control]:
	var out: Array[Control] = []
	for i: int in count:
		var c := Control.new()
		c.size = CARD
		c.position = Vector2(20 + i * 160, 90)
		add_child(c)
		auto_free(c)
		out.append(c)
	return out


func _picker(cues: Array, reduced: bool = false) -> CardPicker:
	var p := CardPicker.new()
	p.motion = CardMotion.from_config(CFG, reduced)
	p.play_cue = func(cue: StringName) -> void: cues.append(cue)
	add_child(p)
	auto_free(p)
	return p


func test_a_pick_plays_its_cues_in_order_and_finishes_once() -> void:
	var cues: Array = []
	var p := _picker(cues)
	var done: Array = []
	p.finished.connect(func(i: int) -> void: done.append(i))
	assert_bool(p.play(_row(3), 1, HOME)).is_true()
	assert_bool(p.is_busy()).is_true()
	assert_array(cues).contains_exactly([&"card_pick"])
	p._process(0.1)
	p._process(0.28)
	assert_array(done).is_empty()
	p._process(0.28)
	p._process(0.12)
	assert_array(cues).contains_exactly([&"card_pick", &"card_burn", &"pickup"])
	assert_array(done).contains_exactly([1])
	assert_bool(p.is_busy()).is_false()
	p._process(1.0)
	assert_array(done).contains_exactly([1])


func test_a_second_pick_is_refused_while_one_plays() -> void:
	var cues: Array = []
	var p := _picker(cues)
	var row := _row(3)
	assert_bool(p.play(row, 0, HOME)).is_true()
	assert_bool(p.play(row, 2, HOME)).is_false()
	assert_int(p.pick_state().chosen()).is_equal(0)


func test_skip_finishes_at_once_and_hides_every_card() -> void:
	var cues: Array = []
	var p := _picker(cues)
	var done: Array = []
	p.finished.connect(func(i: int) -> void: done.append(i))
	var row := _row(3)
	p.play(row, 2, HOME)
	p._process(0.05)
	assert_bool(p.skip()).is_true()
	assert_array(done).contains_exactly([2])
	assert_bool(p.pick_state().was_skipped()).is_true()
	for c: Control in row:
		assert_float(c.modulate.a).is_equal(0.0)
	assert_bool(p.skip()).is_false()


func test_the_other_cards_are_hidden_once_the_char_covers_them() -> void:
	var cues: Array = []
	var p := _picker(cues)
	var row := _row(3)
	p.play(row, 1, HOME)
	p._process(0.1)
	p._process(0.28 * 0.3)
	assert_float(row[0].modulate.a).is_equal(1.0)
	p._process(0.28 * 0.4)
	assert_float(row[0].modulate.a).is_equal(0.0)
	assert_float(row[1].modulate.a).is_equal(1.0)


func test_reduce_motion_fades_with_no_burn_or_flight() -> void:
	var cues: Array = []
	var p := _picker(cues, true)
	var done: Array = []
	p.finished.connect(func(i: int) -> void: done.append(i))
	var row := _row(3)
	p.play(row, 1, HOME)
	assert_int(p.pick_state().phase()).is_equal(CardPick.Phase.FADE)
	p._process(0.075)
	assert_float(row[0].modulate.a).is_equal_approx(0.0, 0.01)
	assert_float(row[1].modulate.a).is_equal_approx(1.0, 0.01)
	p._process(0.08)
	assert_array(done).contains_exactly([1])
	assert_array(cues).contains_exactly([&"card_pick"])


func test_a_card_with_no_home_stays_until_the_others_have_burned() -> void:
	var cues: Array = []
	var p := _picker(cues)
	var done: Array = []
	p.finished.connect(func(i: int) -> void: done.append(i))
	var row := _row(2)
	p.play(row, 0)
	p._process(0.1)
	p._process(0.2)
	assert_float(row[0].modulate.a).is_equal(1.0)
	p._process(0.1)
	assert_array(done).contains_exactly([0])
