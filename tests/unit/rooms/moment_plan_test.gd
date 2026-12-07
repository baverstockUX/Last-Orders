extends GdUnitTestSuite
## MomentPlan: balance.rooms.moments parsed into plans, and the settings
## gates (Reduce motion, hit-stop mode, Reduce flashing) on each moment.

const CFG_PATH: String = "res://data/balance/rooms.json"
const FULL: Dictionary = {"reduce_motion": false, "reduce_flashing": false, "stop_mult": 1.0}
const CALM: Dictionary = {"reduce_motion": true, "reduce_flashing": false, "stop_mult": 1.0}
const NO_STOP: Dictionary = {"reduce_motion": false, "reduce_flashing": false, "stop_mult": 0.0}
const HALF_STOP: Dictionary = {"reduce_motion": false, "reduce_flashing": false, "stop_mult": 0.5}
const NO_FLASH: Dictionary = {"reduce_motion": false, "reduce_flashing": true, "stop_mult": 1.0}
## The brief's ceiling on time added to a death, in seconds.
const DEATH_ADDED_MAX_S: float = 2.5
## PlayerBody's death delay plus the room's old linger (what a death took).
const DEATH_BEFORE_S: float = 2.7
const BOSS_ENTRANCE_MAX_S: float = 2.5


func _cfg() -> Dictionary:
	var parsed: Variant = JSON.parse_string(FileAccess.get_file_as_string(CFG_PATH))
	return parsed["rooms"]["moments"]


func _run(plan: MomentPlan, step: float = 1.0 / 60.0) -> Array[StringName]:
	var seen: Array[StringName] = []
	for i: int in 600:
		seen.append_array(plan.timeline.advance(step))
		if plan.timeline.is_done():
			break
	return seen


func test_shipped_config_has_every_moment_block() -> void:
	var cfg: Dictionary = _cfg()
	for key: String in ["last_kill", "boss_kill", "death", "level_up", "boss_entrance", "skip_actions"]:
		assert_bool(cfg.has(key)).override_failure_message("moments.%s missing" % key).is_true()
	assert_array(MomentPlan.skip_actions(cfg)).contains([&"ui_accept"])


func test_access_reads_settings() -> void:
	var a: Dictionary = MomentPlan.access({"reduce_motion": true, "reduce_flashing": true}, 0.5, 0)
	assert_bool(a["reduce_motion"]).is_true()
	assert_bool(a["reduce_flashing"]).is_true()
	assert_float(a["stop_mult"]).is_equal(0.5)
	var b: Dictionary = MomentPlan.access({}, 4.0, 0)
	assert_bool(b["reduce_motion"]).is_false()
	assert_float(b["stop_mult"]).is_equal(1.0)
	# The system's reduce-animation preference counts as Reduce motion.
	assert_bool(MomentPlan.access({}, 1.0, 1)["reduce_motion"]).is_true()


func test_last_kill_freezes_slows_and_pushes() -> void:
	var cfg: Dictionary = _cfg()
	var c: Dictionary = cfg["last_kill"]
	var plan: MomentPlan = MomentPlan.last_kill(cfg, false, FULL)
	assert_str(String(plan.id)).is_equal("last_kill")
	assert_str(String(plan.cue)).is_equal("moment_last_kill")
	assert_float(plan.timeline.length_s).is_equal_approx(float(c["freeze_s"]) + float(c["slow_s"]), 0.00001)
	assert_bool(plan.pushes).is_true()
	assert_float(plan.f("zoom")).is_equal(float(c["zoom"]))
	plan.timeline.advance(0.0)
	assert_float(plan.timeline.time_scale()).is_equal(0.0)
	plan.timeline.advance(float(c["freeze_s"]) + 0.01)
	assert_float(plan.timeline.time_scale()).is_equal(float(c["slow_scale"]))
	assert_array(_run(MomentPlan.last_kill(cfg, false, FULL))).contains_exactly([&"start", &"end"])


func test_last_kill_under_reduce_motion_is_a_plain_freeze() -> void:
	var cfg: Dictionary = _cfg()
	var plan: MomentPlan = MomentPlan.last_kill(cfg, false, CALM)
	assert_bool(plan.pushes).is_false()
	assert_float(plan.f("zoom")).is_equal(1.0)
	assert_float(plan.timeline.length_s).is_equal_approx(float(cfg["last_kill"]["reduced_freeze_s"]), 0.00001)
	plan.timeline.advance(0.01)
	assert_float(plan.timeline.time_scale()).is_equal(0.0)


func test_last_kill_with_hit_stop_off_keeps_slow_motion_but_no_freeze() -> void:
	var cfg: Dictionary = _cfg()
	var plan: MomentPlan = MomentPlan.last_kill(cfg, false, NO_STOP)
	assert_float(plan.timeline.length_s).is_equal_approx(float(cfg["last_kill"]["slow_s"]), 0.00001)
	plan.timeline.advance(0.0)
	assert_float(plan.timeline.time_scale()).is_equal(float(cfg["last_kill"]["slow_scale"]))


func test_reduce_motion_with_hit_stop_off_ends_at_once() -> void:
	var cfg: Dictionary = _cfg()
	var plan: MomentPlan = MomentPlan.last_kill(cfg, false, {"reduce_motion": true, "stop_mult": 0.0})
	assert_array(plan.timeline.advance(0.0)).contains_exactly([&"start", &"end"])
	assert_bool(plan.timeline.is_done()).is_true()
	assert_float(plan.timeline.time_scale()).is_equal(1.0)


func test_boss_kill_is_longer_and_stronger() -> void:
	var cfg: Dictionary = _cfg()
	var normal: MomentPlan = MomentPlan.last_kill(cfg, false, FULL)
	var boss: MomentPlan = MomentPlan.last_kill(cfg, true, FULL)
	assert_str(String(boss.id)).is_equal("boss_kill")
	assert_float(boss.timeline.length_s).is_greater(normal.timeline.length_s)
	assert_float(boss.f("zoom")).is_greater(normal.f("zoom"))
	assert_float(boss.f("shake_px")).is_greater(0.0)


func test_death_runs_freeze_slow_card_end_within_the_time_budget() -> void:
	var cfg: Dictionary = _cfg()
	var c: Dictionary = cfg["death"]
	var plan: MomentPlan = MomentPlan.death(cfg, FULL)
	assert_str(String(plan.cue)).is_equal("moment_death")
	assert_str(plan.text("title")).is_equal("The night ends")
	assert_float(plan.timeline.length_s - DEATH_BEFORE_S).is_less(DEATH_ADDED_MAX_S)
	assert_float(float(c["card_at_s"]) + float(c["card_fade_s"])).is_less(plan.timeline.length_s)
	plan.timeline.advance(0.0)
	assert_float(plan.timeline.time_scale()).is_equal(0.0)
	plan.timeline.advance(float(c["freeze_s"]) + 0.01)
	assert_float(plan.timeline.time_scale()).is_equal(float(c["slow_scale"]))
	assert_float(plan.card_alpha()).is_equal(0.0)
	plan.timeline.advance(float(c["card_at_s"]) + float(c["card_fade_s"]))
	assert_float(plan.card_alpha()).is_equal(1.0)
	assert_float(plan.drain()).is_equal_approx(float(c["drain_amount"]), 0.00001)
	assert_array(_run(MomentPlan.death(cfg, FULL))).contains_exactly([&"start", &"card", &"end"])


func test_death_skip_waits_then_jumps_to_the_end() -> void:
	var cfg: Dictionary = _cfg()
	var plan: MomentPlan = MomentPlan.death(cfg, FULL)
	plan.timeline.advance(0.0)
	assert_bool(plan.timeline.can_skip()).is_false()
	plan.timeline.advance(float(cfg["death"]["skip_after_s"]))
	assert_array(plan.timeline.skip()).contains_exactly([&"card", &"end"])
	assert_bool(plan.timeline.is_done()).is_true()
	assert_float(plan.timeline.time_scale()).is_equal(1.0)


func test_death_under_reduce_motion_keeps_the_drain_and_card_only() -> void:
	var cfg: Dictionary = _cfg()
	var plan: MomentPlan = MomentPlan.death(cfg, CALM)
	assert_bool(plan.pushes).is_false()
	plan.timeline.advance(float(cfg["death"]["freeze_s"]) + 0.01)
	assert_float(plan.timeline.time_scale()).is_equal(1.0)
	assert_float(plan.f("drain_amount")).is_greater(0.0)
	assert_float(plan.timeline.length_s).is_equal(float(cfg["death"]["length_s"]))


func test_level_up_freeze_follows_the_hit_stop_setting() -> void:
	var cfg: Dictionary = _cfg()
	var c: Dictionary = cfg["level_up"]
	var full: MomentPlan = MomentPlan.level_up(cfg, FULL)
	assert_str(String(full.cue)).is_equal("moment_levelup")
	assert_float(full.f("freeze_s")).is_equal(float(c["freeze_s"]))
	assert_float(MomentPlan.level_up(cfg, HALF_STOP).f("freeze_s")).is_equal_approx(float(c["freeze_s"]) * 0.5, 0.00001)
	var off: MomentPlan = MomentPlan.level_up(cfg, NO_STOP)
	off.timeline.advance(0.0)
	assert_float(off.timeline.time_scale()).is_equal(1.0)
	assert_float(off.timeline.length_s).is_equal(float(c["ring_s"]))


func test_level_up_ring_dims_under_reduce_flashing() -> void:
	var cfg: Dictionary = _cfg()
	assert_float(MomentPlan.level_up(cfg, FULL).f("ring_alpha")).is_equal(1.0)
	assert_float(MomentPlan.level_up(cfg, NO_FLASH).f("ring_alpha")).is_equal(float(cfg["level_up"]["reduced_alpha"]))
	var plan: MomentPlan = MomentPlan.level_up(cfg, FULL)
	plan.timeline.advance(float(cfg["level_up"]["ring_s"]) * 0.5)
	assert_float(plan.ring_progress()).is_equal_approx(0.5, 0.00001)


func test_boss_entrance_beats_and_length() -> void:
	var cfg: Dictionary = _cfg()
	var plan: MomentPlan = MomentPlan.boss_entrance(cfg, FULL)
	assert_float(plan.timeline.length_s).is_less(BOSS_ENTRANCE_MAX_S)
	assert_bool(plan.pushes).is_true()
	assert_float(plan.timeline.time_scale()).is_equal(1.0)
	assert_array(_run(MomentPlan.boss_entrance(cfg, FULL))).contains_exactly([&"start", &"card", &"bars_out", &"end"])


func test_boss_entrance_bars_slide_in_stay_and_leave() -> void:
	var cfg: Dictionary = _cfg()
	var c: Dictionary = cfg["boss_entrance"]
	var plan: MomentPlan = MomentPlan.boss_entrance(cfg, FULL)
	plan.timeline.advance(0.0)
	assert_float(plan.bars_weight()).is_equal(0.0)
	plan.timeline.advance(float(c["bar_slide_s"]))
	assert_float(plan.bars_weight()).is_equal(1.0)
	plan.timeline.advance(float(c["bars_out_at_s"]) - float(c["bar_slide_s"]) + float(c["bar_slide_s"]) * 0.5)
	assert_float(plan.bars_weight()).is_between(0.2, 0.8)
	plan.timeline.advance(float(c["bar_slide_s"]))
	assert_float(plan.bars_weight()).is_equal(0.0)


func test_boss_card_slams_from_large_to_rest() -> void:
	var cfg: Dictionary = _cfg()
	var c: Dictionary = cfg["boss_entrance"]
	var plan: MomentPlan = MomentPlan.boss_entrance(cfg, FULL)
	plan.timeline.advance(float(c["card_at_s"]))
	assert_float(plan.card_scale()).is_equal(float(c["slam_scale"]))
	plan.timeline.advance(float(c["slam_s"]) + float(c["card_fade_s"]))
	assert_float(plan.card_scale()).is_equal(1.0)
	assert_float(plan.card_alpha()).is_equal(1.0)


func test_boss_entrance_skip_jumps_to_the_bars_leaving() -> void:
	var cfg: Dictionary = _cfg()
	var c: Dictionary = cfg["boss_entrance"]
	var plan: MomentPlan = MomentPlan.boss_entrance(cfg, FULL)
	plan.timeline.advance(float(c["skip_after_s"]))
	assert_array(plan.timeline.skip()).contains_exactly([&"card", &"bars_out"])
	assert_bool(plan.timeline.is_done()).is_false()
	assert_array(_run(plan)).contains_exactly([&"end"])


func test_boss_entrance_under_reduce_motion_has_no_slide_slam_or_push() -> void:
	var cfg: Dictionary = _cfg()
	var plan: MomentPlan = MomentPlan.boss_entrance(cfg, CALM)
	assert_bool(plan.pushes).is_false()
	assert_float(plan.f("slam_scale")).is_equal(1.0)
	plan.timeline.advance(0.0)
	assert_float(plan.bars_weight()).is_equal(1.0)
	assert_float(plan.card_scale()).is_equal(1.0)


func test_missing_config_gives_instant_harmless_plans() -> void:
	for plan: MomentPlan in [MomentPlan.last_kill({}, false, FULL), MomentPlan.death({}, FULL),
			MomentPlan.level_up({}, FULL), MomentPlan.boss_entrance({}, FULL)]:
		plan.timeline.advance(0.0)
		assert_bool(plan.timeline.is_done()).is_true()
		assert_float(plan.timeline.time_scale()).is_equal(1.0)
		assert_bool(plan.pushes).is_false()
