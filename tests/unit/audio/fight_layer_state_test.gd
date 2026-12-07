extends GdUnitTestSuite
## FightLayerState: when the fight layer sounds and how loud (enemies alive,
## the hold between waves, the cleared room, low health, the last enemy).

const STEP: float = 1.0 / 60.0
const CFG: Dictionary = {
	"fade_in_s": 0.5, "hold_s": 2.0, "fade_out_bars": 1.0, "fade_out_s": 3.0,
	"low_hp_fraction": 0.3, "low_hp_boost_db": 2.0, "last_enemy_boost_db": 1.0, "boost_fade_s": 0.0,
	"tracks": {
		"music_act1": {"layer": "music_act1_fight", "bar_s": 2.5},
		"music_act2": {"layer": "", "bar_s": 1.8, "reason": "tempo not trusted"},
	},
}
const BAR_S: float = 2.0


func _state() -> FightLayerState:
	var fl := FightLayerState.new(CFG)
	fl.set_bar_s(BAR_S)
	return fl


func _run(fl: FightLayerState, seconds: float) -> void:
	for i: int in roundi(seconds / STEP):
		fl.step(STEP)


func test_silent_before_any_fight() -> void:
	var fl := _state()
	_run(fl, 1.0)
	assert_float(fl.gain()).is_equal(0.0)
	assert_float(fl.target_gain()).is_equal(0.0)
	assert_bool(fl.is_fighting()).is_false()


func test_enemies_alive_fade_the_layer_in_over_fade_in_s() -> void:
	var fl := _state()
	fl.report(3, 1.0)
	assert_float(fl.target_gain()).is_equal(1.0)
	_run(fl, 0.25)
	assert_float(fl.level()).is_equal_approx(0.5, 0.02)
	assert_float(fl.gain()).is_between(0.6, 0.8)
	_run(fl, 0.3)
	assert_float(fl.gain()).is_equal_approx(1.0, 0.0001)


func test_gain_rises_without_a_dip() -> void:
	var fl := _state()
	fl.report(2, 1.0)
	var last: float = 0.0
	for i: int in 40:
		var g: float = fl.step(STEP)
		assert_float(g).is_greater_equal(last)
		last = g


func test_the_pause_between_waves_is_held() -> void:
	var fl := _state()
	fl.report(2, 1.0)
	_run(fl, 1.0)
	fl.report(0, 1.0)
	_run(fl, 1.9)
	assert_float(fl.gain()).is_equal_approx(1.0, 0.0001)
	fl.report(2, 1.0)
	_run(fl, 1.0)
	assert_float(fl.gain()).is_equal_approx(1.0, 0.0001)


func test_no_enemy_past_the_hold_fades_out() -> void:
	var fl := _state()
	fl.report(2, 1.0)
	_run(fl, 1.0)
	fl.report(0, 1.0)
	_run(fl, 2.0 + BAR_S + 0.1)
	assert_float(fl.gain()).is_equal(0.0)


func test_room_clear_fades_out_within_a_bar_without_the_hold() -> void:
	var fl := _state()
	fl.report(1, 1.0)
	_run(fl, 1.0)
	fl.clear()
	assert_float(fl.target_gain()).is_equal(0.0)
	assert_float(fl.fade_out_seconds()).is_equal(BAR_S)
	_run(fl, BAR_S * 0.5)
	assert_float(fl.gain()).is_between(0.5, 0.9)
	_run(fl, BAR_S * 0.5 + 0.05)
	assert_float(fl.gain()).is_equal(0.0)


func test_reports_of_no_enemy_after_a_clear_do_not_bring_it_back() -> void:
	var fl := _state()
	fl.report(1, 1.0)
	_run(fl, 1.0)
	fl.clear()
	for i: int in 30:
		fl.report(0, 1.0)
		fl.step(STEP)
	assert_bool(fl.is_fighting()).is_false()


func test_unknown_bar_length_uses_fade_out_s() -> void:
	var fl := FightLayerState.new(CFG)
	assert_float(fl.fade_out_seconds()).is_equal(3.0)


func test_low_health_lifts_the_layer() -> void:
	var fl := _state()
	fl.report(3, 0.25)
	_run(fl, 1.0)
	assert_float(fl.gain()).is_equal_approx(db_to_linear(2.0), 0.001)
	fl.report(3, 0.8)
	_run(fl, 0.1)
	assert_float(fl.gain()).is_equal_approx(1.0, 0.001)


func test_last_enemy_of_several_lifts_the_layer() -> void:
	var fl := _state()
	fl.report(3, 1.0)
	_run(fl, 1.0)
	fl.report(1, 1.0)
	_run(fl, 0.1)
	assert_float(fl.gain()).is_equal_approx(db_to_linear(1.0), 0.001)


func test_a_lone_enemy_gets_no_lift() -> void:
	var fl := _state()
	fl.report(1, 1.0)
	_run(fl, 1.0)
	assert_float(fl.gain()).is_equal_approx(1.0, 0.001)


func test_lifts_add_up_and_ease() -> void:
	var cfg: Dictionary = CFG.duplicate()
	cfg["boost_fade_s"] = 0.5
	var fl := FightLayerState.new(cfg)
	fl.report(2, 1.0)
	_run(fl, 1.0)
	fl.report(1, 0.1)
	assert_float(fl.target_boost_db()).is_equal(3.0)
	fl.step(STEP)
	assert_float(fl.gain()).is_less(db_to_linear(1.0))
	_run(fl, 4.0)
	assert_float(fl.gain()).is_equal_approx(db_to_linear(3.0), 0.01)


func test_a_dead_player_fades_the_layer_out() -> void:
	var fl := _state()
	fl.report(3, 1.0)
	_run(fl, 1.0)
	fl.report(3, 0.0)
	assert_float(fl.target_gain()).is_equal(0.0)
	_run(fl, BAR_S + 0.1)
	assert_float(fl.gain()).is_equal(0.0)


func test_reset_is_silent_at_once() -> void:
	var fl := _state()
	fl.report(3, 0.1)
	_run(fl, 1.0)
	fl.reset()
	assert_float(fl.gain()).is_equal(0.0)


func test_gain_db_is_silent_at_zero() -> void:
	assert_float(FightLayerState.gain_db(0.0)).is_equal(FightLayerState.SILENT_DB)
	assert_float(FightLayerState.gain_db(1.0)).is_equal_approx(0.0, 0.0001)


func test_track_lookup() -> void:
	assert_dict(FightLayerState.track(CFG, &"music_act1")).is_equal({"layer": "music_act1_fight", "bar_s": 2.5})
	assert_dict(FightLayerState.track(CFG, &"music_act2")).is_empty()
	assert_dict(FightLayerState.track(CFG, &"music_elite_act1")).is_empty()
	assert_dict(FightLayerState.track({}, &"music_act1")).is_empty()
