extends GdUnitTestSuite
## The opening story (design/gdd/opening-story.md): PrologueGate (when it
## plays, what it writes, where it hands over), PrologueScript (content
## rules and the caption hold formula) and PrologueWalk (walking, the
## auto-walk, caption triggers, the rain cut).

static var _shared_db: GameDb = null

var _db: GameDb
var _profile: ProfileData
var _flags: FlagStore


static func _load_db() -> GameDb:
	if _shared_db == null:
		var registry := EffectRegistry.new()
		Composition.register_effects(registry)
		_shared_db = GameDb.new(SchemaTable.new(), registry)
		_shared_db.load_from_dir("res://data")
	return _shared_db


func before_test() -> void:
	_db = _load_db()
	_profile = ProfileData.new()
	_flags = FlagStore.new(_profile, _db)
	PrologueGate.replay = false


func after_test() -> void:
	PrologueGate.replay = false


# ---------------------------------------------------------------- gate

func test_plays_on_a_fresh_profile() -> void:
	assert_bool(PrologueGate.should_play(_flags)).is_true()
	assert_that(PrologueGate.first_night_scene(_profile, _db)).is_equal(PrologueGate.SCENE)


func test_not_once_a_night_has_begun() -> void:
	_flags.set_value("runs_started", 1)
	assert_bool(PrologueGate.should_play(_flags)).is_false()
	assert_that(PrologueGate.first_night_scene(_profile, _db)).is_equal(&"tavern")


func test_not_once_seen() -> void:
	_flags.set_value(PrologueGate.FLAG, true)
	assert_bool(PrologueGate.should_play(_flags)).is_false()


func test_no_flags_never_plays() -> void:
	assert_bool(PrologueGate.should_play(null)).is_false()


func test_new_night_clears_a_stale_replay() -> void:
	PrologueGate.replay = true
	PrologueGate.first_night_scene(_profile, _db)
	assert_bool(PrologueGate.replay).is_false()


func test_finish_or_skip_marks_seen() -> void:
	assert_bool(PrologueGate.mark_seen(_flags, false)).is_true()
	assert_bool(_flags.get_bool(PrologueGate.FLAG)).is_true()
	assert_bool(PrologueGate.should_play(_flags)).is_false()


func test_replay_writes_nothing_and_returns_to_the_title() -> void:
	var before: Dictionary = _profile.to_dict()
	assert_bool(PrologueGate.mark_seen(_flags, true)).is_false()
	assert_that(_profile.to_dict()).is_equal(before)
	assert_that(PrologueGate.exit_scene(true)).is_equal(&"title")
	assert_that(PrologueGate.exit_scene(false)).is_equal(&"tavern")


func test_quitting_midway_leaves_it_unseen() -> void:
	# Nothing is written until the end or a skip.
	assert_bool(_flags.get_bool(PrologueGate.FLAG)).is_false()


func test_flag_is_registered() -> void:
	assert_bool(_flags.is_registered(PrologueGate.FLAG)).is_true()
	assert_bool(SceneCatalogue.new().is_built(PrologueGate.SCENE)).is_true()


# ---------------------------------------------------------------- script

func _script() -> PrologueScript:
	return PrologueScript.new(_db.balance("prologue"))


func test_scenes_in_story_order() -> void:
	var ids: Array = _script().scenes().map(func(s: Dictionary) -> String: return str(s.get("id")))
	assert_array(ids).is_equal(["page0", "inn", "coin", "road", "arrival", "door", "page6"])


func test_every_caption_keeps_the_content_rules() -> void:
	# Under 140 characters, one to three sentences, no em or double dashes.
	assert_array(Array(_script().problems())).is_empty()


func test_content_rules_catch_breaks() -> void:
	var bad := PrologueScript.new({"scenes": [{"id": "x", "captions": [
		{"text": "One. Two. Three. Four."}, {"text": "A dash — here."}, {"text": "x".repeat(140)}]}]})
	assert_int(bad.problems().size()).is_equal(3)


func test_hold_formula_worked_example() -> void:
	# opening-story.md Formulas: 71 characters hold max(2.0, 71 / 16) = 4.44 s and type in 1.78 s.
	var s := PrologueScript.new({"read_cps": 16.0, "min_hold_s": 2.0, "type_cps": 40.0})
	var text: String = "You came to Gallowmere with an empty purse and a name nobody asked for."
	assert_int(text.length()).is_equal(71)
	assert_float(s.hold_s(text)).is_equal_approx(71.0 / 16.0, 0.001)
	assert_float(s.type_s(text)).is_equal_approx(71.0 / 40.0, 0.001)
	assert_float(s.hold_s("Short.")).is_equal(2.0)
	assert_float(s.hold_s("Short.", {"hold_s": 5.0})).is_equal(5.0)


func test_the_clock_never_ticks_and_the_wager_is_not_told() -> void:
	# Review rules: the clock's first tick is the second won hand's payoff;
	# the wager is Mara's M4 to tell.
	for s: Dictionary in _script().scenes():
		for c: Dictionary in PrologueScript.captions(s):
			var t: String = str(c.get("text", "")).to_lower()
			assert_bool(t.contains("wager")).is_false()
			assert_bool(t.contains("ticked") and not t.contains("not ticked")).is_false()
			assert_str(str(c.get("cue", ""))).not_contains("tick")


# ---------------------------------------------------------------- walk

func test_walks_forward_and_never_back_past_the_start() -> void:
	var w := PrologueWalk.new(100.0, 50.0, 0.0)
	w.step(1.0, -1.0)
	assert_float(w.x).is_equal(0.0)
	w.step(1.0, 1.0)
	assert_float(w.x).is_equal(50.0)
	w.step(0.5, -1.0)
	assert_float(w.x).is_equal(25.0)
	assert_int(w.facing).is_equal(-1)
	w.step(1.0, 0.0)
	assert_float(w.x).is_equal(25.0)


func test_auto_walk_reaches_the_end_with_no_input() -> void:
	var w := PrologueWalk.new(1500.0, 64.0, 6.0, [0.0, 280.0, 640.0, 1150.0, 1290.0], 1150.0, 1260.0)
	var fired: Array[int] = []
	var t: float = 0.0
	while not w.done() and t < 120.0:
		fired.append_array(w.step(0.1, 0.0))
		t += 0.1
	assert_bool(w.done()).is_true()
	assert_bool(w.auto).is_true()
	assert_array(fired).is_equal([0, 1, 2, 3, 4])
	# Six idle seconds, then the road at the walk speed.
	assert_float(t).is_between(6.0 + 1500.0 / 64.0 - 0.2, 6.0 + 1500.0 / 64.0 + 0.3)


func test_input_cancels_the_auto_walk() -> void:
	var w := PrologueWalk.new(1000.0, 50.0, 1.0)
	w.step(1.5, 0.0)
	assert_bool(w.auto).is_true()
	w.step(0.1, -1.0)
	assert_bool(w.auto).is_false()


func test_captions_fire_once_in_order() -> void:
	var w := PrologueWalk.new(1000.0, 100.0, 0.0, [0.0, 150.0, 150.0])
	assert_array(w.step(0.0, 0.0)).is_equal([0])
	assert_array(w.step(1.0, 1.0)).is_empty()
	assert_array(w.step(1.0, 1.0)).is_equal([1, 2])
	w.step(2.0, -1.0)
	assert_array(w.step(2.0, 1.0)).is_empty()


func test_rain_cuts_in_on_one_step_at_the_line() -> void:
	var w := PrologueWalk.new(1500.0, 64.0, 0.0, [], 1150.0, 1260.0)
	w.x = 1149.0
	w.step(0.0, 0.0)
	assert_bool(w.raining).is_false()
	w.step(1.0 / 60.0, 1.0)
	assert_bool(w.raining).is_true()
	# It never stops, even walking back.
	w.step(5.0, -1.0)
	assert_bool(w.raining).is_true()


func test_far_light_rises_over_the_last_stretch() -> void:
	var w := PrologueWalk.new(1500.0, 64.0, 0.0, [], 1150.0, 1260.0)
	w.x = 1260.0
	assert_float(w.light()).is_equal(0.0)
	w.x = 1380.0
	assert_float(w.light()).is_equal_approx(0.5, 0.001)
	w.x = 1500.0
	assert_float(w.light()).is_equal(1.0)
