extends GdUnitTestSuite
## RoomMoments (the node that runs the plans), MomentEnemyClock, the ring
## maths and the letterbox layout.

const CFG_PATH: String = "res://data/balance/rooms.json"
const FULL: Dictionary = {"reduce_motion": false, "reduce_flashing": false, "stop_mult": 1.0}
const VIEW: Vector2 = Vector2(640, 360)
const BAR_PX: float = 30.0
const STEP: float = 0.05

var _scales: Array[float] = []
var _cues: Array[StringName] = []
var _log: Array[String] = []


func before_test() -> void:
	_scales.clear()
	_cues.clear()
	_log.clear()


func _cfg() -> Dictionary:
	var parsed: Variant = JSON.parse_string(FileAccess.get_file_as_string(CFG_PATH))
	return parsed["rooms"]["moments"]


func _moments(a11y: Dictionary = FULL) -> RoomMoments:
	var world: Node2D = auto_free(Node2D.new())
	add_child(world)
	var m: RoomMoments = auto_free(RoomMoments.new())
	add_child(m)
	m.set_process(false)
	m.setup(_cfg(), a11y, null, world, null,
		func(s: float) -> void: _scales.append(s),
		func(cue: StringName) -> void: _cues.append(cue))
	return m


func _play(m: RoomMoments, seconds: float) -> void:
	for i: int in int(ceil(seconds / STEP)):
		m._process(STEP)


func test_last_kill_freezes_slows_restores_speed_then_hands_over() -> void:
	var m: RoomMoments = _moments()
	m.play_last_kill(Vector2(100, 100), false, func() -> void: _log.append("then"))
	assert_array(_cues).contains_exactly([&"moment_last_kill"])
	assert_array(_scales).contains_exactly([0.0])
	assert_array(_log).is_empty()
	_play(m, 1.0)
	var slow: float = float(_cfg()["last_kill"]["slow_scale"])
	assert_array(_scales).contains_exactly([0.0, slow, 1.0])
	assert_array(_log).contains_exactly(["then"])
	assert_bool(m.is_playing(&"last_kill")).is_false()


func test_death_plays_once_fires_its_cue_and_routes_at_the_end() -> void:
	var m: RoomMoments = _moments()
	var hero: Node2D = auto_free(Node2D.new())
	add_child(hero)
	m.play_death(hero, func() -> void: _log.append("results"))
	m.play_death(hero, func() -> void: _log.append("again"))
	assert_array(_cues).contains_exactly([&"moment_death"])
	_play(m, float(_cfg()["death"]["length_s"]) - 0.2)
	assert_array(_log).is_empty()
	_play(m, 0.4)
	assert_array(_log).contains_exactly(["results"])
	assert_float(_scales[_scales.size() - 1]).is_equal(1.0)


func test_death_cuts_a_boss_entrance_short_and_still_runs_its_follow_ups() -> void:
	var m: RoomMoments = _moments()
	var boss: Node2D = auto_free(Node2D.new())
	add_child(boss)
	m.play_boss_entrance(boss, "The Rat King", "Kneel.",
		func() -> void: _log.append("card"),
		func() -> void: _log.append("release"),
		func() -> void: _log.append("then"))
	_play(m, 0.1)
	m.play_death(boss)
	assert_array(_log).contains_exactly(["card", "release", "then"])
	assert_bool(m.is_playing(&"boss_entrance")).is_false()
	assert_bool(m.is_playing(&"death")).is_true()


func test_boss_entrance_runs_card_release_then_in_order() -> void:
	var m: RoomMoments = _moments()
	var boss: Node2D = auto_free(Node2D.new())
	add_child(boss)
	m.play_boss_entrance(boss, "The Rat King", "",
		func() -> void: _log.append("card"),
		func() -> void: _log.append("release"),
		func() -> void: _log.append("then"))
	assert_array(_log).is_empty()
	_play(m, float(_cfg()["boss_entrance"]["card_at_s"]) + STEP)
	assert_array(_log).contains_exactly(["card"])
	assert_array(_cues).contains_exactly([&"moment_boss_card"])
	_play(m, 3.0)
	assert_array(_log).contains_exactly(["card", "release", "then"])
	# The entrance never changes world speed.
	assert_array(_scales).is_empty()


func test_level_up_spawns_a_ring_and_frees_it() -> void:
	var m: RoomMoments = _moments()
	var hero: Node2D = auto_free(Node2D.new())
	add_child(hero)
	hero.global_position = Vector2(50, 80)
	m.play_level_up(hero)
	assert_array(_cues).contains_exactly([&"moment_levelup"])
	assert_array(_scales).contains_exactly([0.0])
	assert_bool(m.is_playing(&"level_up")).is_true()
	_play(m, 1.0)
	assert_bool(m.is_playing(&"level_up")).is_false()
	assert_float(_scales[_scales.size() - 1]).is_equal(1.0)


func test_overlapping_moments_use_the_slowest_speed() -> void:
	var m: RoomMoments = _moments({"reduce_motion": false, "reduce_flashing": false, "stop_mult": 0.0})
	var hero: Node2D = auto_free(Node2D.new())
	add_child(hero)
	m.play_level_up(hero)
	m.play_last_kill(Vector2.ZERO, false)
	assert_array(_scales).contains_exactly([float(_cfg()["last_kill"]["slow_scale"])])


func test_enemy_clock_scales_the_delta() -> void:
	var c := MomentEnemyClock.new()
	assert_float(c.scaled(0.1)).is_equal(0.1)
	c.time_scale = 0.25
	assert_float(c.scaled(0.1)).is_equal_approx(0.025, 0.000001)
	c.time_scale = 0.0
	assert_float(c.scaled(0.1)).is_equal(0.0)
	c.time_scale = 5.0
	assert_float(c.scaled(0.1)).is_equal(0.1)


func test_ring_spreads_out_and_fades() -> void:
	assert_float(MomentRing.radius_at(0.0, 60.0)).is_equal(0.0)
	assert_float(MomentRing.radius_at(1.0, 60.0)).is_equal(60.0)
	assert_float(MomentRing.radius_at(0.5, 60.0)).is_greater(30.0)
	assert_float(MomentRing.alpha_at(0.0)).is_equal(1.0)
	assert_float(MomentRing.alpha_at(1.0)).is_equal(0.0)


func test_boss_card_takes_the_side_away_from_the_boss() -> void:
	assert_int(RoomMoments.card_side(600.0, 400.0)).is_equal(-1)
	assert_int(RoomMoments.card_side(100.0, 400.0)).is_equal(1)
	var left: Rect2 = MomentCards.card_column(VIEW, -1)
	var right: Rect2 = MomentCards.card_column(VIEW, 1)
	assert_float(left.position.x).is_equal(MomentCards.MARGIN_PX)
	assert_float(right.end.x).is_equal(VIEW.x - MomentCards.MARGIN_PX)
	assert_float(left.size.x).is_equal(right.size.x)
	assert_float(left.end.x).is_less(VIEW.x * 0.6)


func test_letterbox_bars_slide_in_whole_pixels() -> void:
	var off: Array[Rect2] = MomentCards.bar_rects(VIEW, BAR_PX, 0.0)
	assert_float(off[0].size.y).is_equal(0.0)
	var full: Array[Rect2] = MomentCards.bar_rects(VIEW, BAR_PX, 1.0)
	assert_object(full[0]).is_equal(Rect2(0, 0, VIEW.x, BAR_PX))
	assert_object(full[1]).is_equal(Rect2(0, VIEW.y - BAR_PX, VIEW.x, BAR_PX))
	var part: Array[Rect2] = MomentCards.bar_rects(VIEW, BAR_PX, 0.37)
	assert_float(part[0].size.y).is_equal(roundf(part[0].size.y))
	assert_float(part[1].end.y).is_equal(VIEW.y)
