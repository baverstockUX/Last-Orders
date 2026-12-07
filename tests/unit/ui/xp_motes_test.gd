extends GdUnitTestSuite
## XpMotes: how many motes a kill sends, the caps that keep the web build
## light (per kill, per frame, in flight), and that every mote lands on the
## level badge. Also checks the shipped config in data/balance/ui.json.

const UI_JSON: String = "res://data/balance/ui.json"
const TARGET := Vector2(16, 43)


func _cfg() -> Dictionary:
	return {"xp_per_mote": 4, "min_per_kill": 1, "max_per_kill": 5, "max_live": 8, "spawn_per_frame": 2,
		"burst_px": 20, "burst_s": 0.2, "spread_deg": 30, "fly_s": 0.4, "stagger_s": 0.05}


func test_count_is_one_mote_per_share_of_xp_within_the_caps() -> void:
	var cfg: Dictionary = _cfg()
	assert_int(XpMotes.count_for(0, cfg)).is_equal(0)
	assert_int(XpMotes.count_for(-3, cfg)).is_equal(0)
	assert_int(XpMotes.count_for(1, cfg)).is_equal(1)
	assert_int(XpMotes.count_for(4, cfg)).is_equal(1)
	assert_int(XpMotes.count_for(5, cfg)).is_equal(2)
	assert_int(XpMotes.count_for(12, cfg)).is_equal(3)
	# a boss's XP still sends only max_per_kill
	assert_int(XpMotes.count_for(400, cfg)).is_equal(5)


func test_a_kill_queues_its_motes_and_only_a_few_start_per_frame() -> void:
	var m := XpMotes.new(_cfg())
	assert_int(m.add_kill(Vector2(300, 200), 20)).is_equal(5)
	assert_int(m.pending()).is_equal(5)
	assert_int(m.live_count()).is_equal(0)
	m.tick(0.016, TARGET)
	assert_int(m.live_count()).is_equal(2)
	m.tick(0.016, TARGET)
	assert_int(m.live_count()).is_equal(4)
	m.tick(0.016, TARGET)
	assert_int(m.live_count()).is_equal(5)
	assert_int(m.pending()).is_equal(5)


func test_a_crowd_of_kills_never_exceeds_the_live_cap() -> void:
	var m := XpMotes.new(_cfg())
	var taken: int = 0
	for i: int in 6:
		taken += m.add_kill(Vector2(100 + i * 20, 200), 20)
	assert_int(taken).is_equal(8)
	assert_int(m.pending()).is_equal(8)
	# the cap frees up as motes land
	var landed: int = 0
	for i: int in 200:
		landed += m.tick(0.016, TARGET)
	assert_int(landed).is_equal(8)
	assert_int(m.pending()).is_equal(0)
	assert_int(m.add_kill(Vector2(100, 200), 20)).is_equal(5)


func test_every_mote_lands_once_and_ends_on_the_badge() -> void:
	var m := XpMotes.new(_cfg())
	m.add_kill(Vector2(300, 200), 12)
	var landed: int = 0
	var last := PackedVector2Array()
	for i: int in 120:
		var now: int = m.tick(0.016, TARGET)
		if now == 0 and m.live_count() > 0:
			last = m.positions(TARGET)
		landed += now
	assert_int(landed).is_equal(3)
	assert_int(m.pending()).is_equal(0)
	assert_bool(last.is_empty()).is_false()


func test_motes_fan_out_then_close_on_the_target_in_whole_pixels() -> void:
	var from := Vector2(300, 200)
	var burst := Vector2(0, -20)
	assert_vector(XpMotes.position_of(from, burst, 0.0, 0.0, TARGET, 0.2, 0.4)).is_equal(from)
	assert_vector(XpMotes.position_of(from, burst, 0.2, 0.0, TARGET, 0.2, 0.4)).is_equal(from + burst)
	# a staggered mote waits at the end of its burst
	assert_vector(XpMotes.position_of(from, burst, 0.25, 0.1, TARGET, 0.2, 0.4)).is_equal(from + burst)
	assert_vector(XpMotes.position_of(from, burst, 0.6, 0.0, TARGET, 0.2, 0.4)).is_equal(TARGET)
	var mid: Vector2 = XpMotes.position_of(from, burst, 0.45, 0.0, TARGET, 0.2, 0.4)
	assert_vector(mid).is_equal(mid.round())
	assert_float(mid.distance_to(TARGET)).is_less((from + burst).distance_to(TARGET))


func test_the_fan_is_the_same_every_time() -> void:
	var a := XpMotes.new(_cfg())
	var b := XpMotes.new(_cfg())
	a.add_kill(Vector2(300, 200), 20)
	b.add_kill(Vector2(300, 200), 20)
	for i: int in 12:
		a.tick(0.016, TARGET)
		b.tick(0.016, TARGET)
	assert_array(Array(a.positions(TARGET))).is_equal(Array(b.positions(TARGET)))


func test_clear_drops_everything() -> void:
	var m := XpMotes.new(_cfg())
	m.add_kill(Vector2(300, 200), 20)
	m.tick(0.016, TARGET)
	m.clear()
	assert_int(m.pending()).is_equal(0)
	assert_int(m.positions(TARGET).size()).is_equal(0)


func test_shipped_config_keeps_the_counts_low_for_the_web_build() -> void:
	var data: Dictionary = JSON.parse_string(FileAccess.get_file_as_string(UI_JSON)) as Dictionary
	var cfg: Dictionary = ((data["ui"] as Dictionary)["hud"] as Dictionary)["xp_motes"] as Dictionary
	assert_int(int(cfg["max_per_kill"])).is_less_equal(6)
	assert_int(int(cfg["spawn_per_frame"])).is_less_equal(3)
	assert_int(int(cfg["max_live"])).is_less_equal(24)
	assert_int(XpMotes.count_for(1, cfg)).is_greater_equal(1)
	assert_int(XpMotes.count_for(10000, cfg)).is_equal(int(cfg["max_per_kill"]))
