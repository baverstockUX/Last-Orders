extends GdUnitTestSuite
## ResultsVerdict: the situation tags of a night, the order of preference,
## the seeded pick, and the shipped table in balance/ui.json.

const UI_JSON: String = "res://data/balance/ui.json"

const CFG: Dictionary = {
	"first_room_nodes": 1, "killer_lines_pct": 100,
	"order": ["victory_best", "victory", "abandon", "death_first_room", "killer", "death_boss", "death_best", "death"],
	"lines": {
		"victory_best": ["vb"], "victory": ["v0", "v1", "v2"], "abandon": ["a"], "death_first_room": ["first"],
		"killer:rat_swarm": ["rats"], "death_boss": ["boss {killer}"], "death_best": ["best"], "death": ["d0", "d1", "d2", "d3"],
	},
}


func _night(over: Dictionary = {}) -> Dictionary:
	var n: Dictionary = {"outcome": "death", "nodes": 12, "kills": 20, "act": 1, "killer_id": "cellar_grunt", "killer_kind": "normal",
		"new_best": false, "tale_completed": false}
	n.merge(over, true)
	return n


func test_tags_for_a_plain_death() -> void:
	assert_array(ResultsVerdict.tags(_night())).is_equal(["killer:cellar_grunt", "death"])


func test_tags_for_special_deaths() -> void:
	assert_array(ResultsVerdict.tags(_night({"nodes": 1}))).contains(["death_first_room"])
	assert_array(ResultsVerdict.tags(_night({"kills": 0}))).contains(["death_no_kills"])
	assert_array(ResultsVerdict.tags(_night({"killer_kind": "boss", "killer_id": "rat_king"}))).contains(["killer:rat_king", "death_boss"])
	assert_array(ResultsVerdict.tags(_night({"killer_kind": "hazard", "killer_id": "spikes"}))).is_equal(["death_hazard", "death"])
	assert_array(ResultsVerdict.tags(_night({"killer_kind": "unknown", "killer_id": ""}))).is_equal(["death_unknown", "death"])
	assert_array(ResultsVerdict.tags(_night({"act": 3, "new_best": true}))).contains(["death_best", "death_act3"])
	assert_array(ResultsVerdict.tags(_night({"act": 2}))).contains(["death_act2"])


func test_tags_for_a_win_and_a_walk_out() -> void:
	assert_array(ResultsVerdict.tags(_night({"outcome": "victory", "new_best": true, "tale_completed": true}))).is_equal(["victory_best", "victory_tale", "victory"])
	assert_array(ResultsVerdict.tags(_night({"outcome": "abandon"}))).is_equal(["abandon"])


func test_the_most_particular_tag_wins() -> void:
	assert_str(str(ResultsVerdict.pick(CFG, _night({"nodes": 1, "killer_id": "rat_swarm"}), "S")["text"])).is_equal("first")
	assert_str(str(ResultsVerdict.pick(CFG, _night({"killer_id": "rat_swarm"}), "S")["text"])).is_equal("rats")
	assert_str(str(ResultsVerdict.pick(CFG, _night({"killer_kind": "boss", "killer_id": "rat_king"}), "S")["tag"])).is_equal("death_boss")
	assert_str(str(ResultsVerdict.pick(CFG, _night({"new_best": true}), "S")["text"])).is_equal("best")
	assert_str(str(ResultsVerdict.pick(CFG, _night({"outcome": "victory", "new_best": true}), "S")["text"])).is_equal("vb")


func test_a_tag_with_no_lines_falls_through() -> void:
	assert_str(str(ResultsVerdict.pick(CFG, _night({"killer_kind": "elite", "killer_id": "siren_matron"}), "S")["tag"])).is_equal("death")


func test_killer_lines_can_be_switched_off() -> void:
	var cfg: Dictionary = CFG.duplicate(true)
	cfg["killer_lines_pct"] = 0
	assert_str(str(ResultsVerdict.pick(cfg, _night({"killer_id": "rat_swarm"}), "S")["tag"])).is_equal("death")


func test_the_same_seed_always_gets_the_same_line() -> void:
	var a: Dictionary = ResultsVerdict.pick(CFG, _night(), "4F2A9C1E|7")
	var b: Dictionary = ResultsVerdict.pick(CFG, _night(), "4F2A9C1E|7")
	assert_dict(a).is_equal(b)


func test_different_seeds_reach_every_line() -> void:
	var seen: Dictionary = {}
	for i: int in 64:
		seen[str(ResultsVerdict.pick(CFG, _night(), "seed%d" % i)["text"])] = true
	assert_int(seen.size()).is_equal(4)


func test_nothing_fits_an_empty_table() -> void:
	assert_str(str(ResultsVerdict.pick({}, _night(), "S")["text"])).is_equal("")


func test_stable_hash_is_fnv1a() -> void:
	assert_int(ResultsVerdict.stable_hash("")).is_equal(2166136261)
	assert_int(ResultsVerdict.stable_hash("a")).is_equal(0xE40C292C)


func test_fill() -> void:
	assert_str(ResultsVerdict.fill("{killer} wins", {"killer": "The Rat King"})).is_equal("The Rat King wins")


# --- The shipped table (data/balance/ui.json) -----------------------------------

func _shipped() -> Dictionary:
	var parsed: Variant = JSON.parse_string(FileAccess.get_file_as_string(UI_JSON))
	return ((parsed as Dictionary)["ui"] as Dictionary)["results"]


func test_shipped_table_has_thirty_lines_or_more() -> void:
	var lines: Dictionary = _shipped()["verdict"]["lines"]
	var total: int = 0
	for tag: String in lines:
		total += (lines[tag] as Array).size()
	assert_int(total).is_greater_equal(30)


func test_shipped_lines_are_clean_player_text() -> void:
	var lines: Dictionary = _shipped()["verdict"]["lines"]
	var allowed: Array[String] = ["killer", "killer_a", "act", "kills", "gold", "embers"]
	var re := RegEx.new()
	re.compile("\\{([a-z_]*)\\}")
	for tag: String in lines:
		for l: Variant in lines[tag]:
			var text: String = str(l)
			assert_bool(text.contains("\u2014") or text.contains("--")).override_failure_message("dash in: " + text).is_false()
			assert_bool(text.ends_with(".") or text.ends_with("?") or text.ends_with("!")).override_failure_message("no full stop: " + text).is_true()
			for m: RegExMatch in re.search_all(text):
				assert_bool(allowed.has(m.get_string(1))).override_failure_message("unknown placeholder in: " + text).is_true()


func test_shipped_order_reaches_every_tag_and_every_night_gets_a_line() -> void:
	var cfg: Dictionary = _shipped()["verdict"]
	var order: Array = cfg["order"]
	for tag: String in cfg["lines"]:
		var key: String = "killer" if tag.begins_with("killer:") else tag
		assert_bool(order.has(key)).override_failure_message("tag not in order: " + tag).is_true()
	for night: Dictionary in [_night(), _night({"outcome": "victory"}), _night({"outcome": "abandon"}), _night({"nodes": 0, "kills": 0}),
			_night({"killer_kind": "boss", "killer_id": "croupier", "act": 3}), _night({"killer_kind": "elite", "killer_id": "siren_matron", "act": 2}),
			_night({"killer_kind": "hazard", "killer_id": "spikes"}), _night({"killer_kind": "unknown", "killer_id": ""})]:
		for i: int in 8:
			assert_str(str(ResultsVerdict.pick(cfg, night, "seed%d" % i)["text"])).is_not_empty()


func test_shipped_killer_lines_name_real_tags_only() -> void:
	var cfg: Dictionary = _shipped()["verdict"]
	for tag: String in cfg["lines"]:
		if tag.begins_with("killer:"):
			assert_str(tag.trim_prefix("killer:")).is_not_empty()
