extends GdUnitTestSuite
## DeathRecap: "What got you" on the night-ends page, and above all the ONE
## advice line chosen by the rules in balance.recap.advice
## (design/gdd/scorecard/recap-restart.md).

const Fx = preload("res://tests/unit/results/recap_fixture.gd")

var _db: GameDb
var _cfg: Dictionary


func before() -> void:
	_db = Fx.db()
	_cfg = Fx.cfg()


func _build(hits: Array, extra_snap: Dictionary = {}) -> Dictionary:
	return DeathRecap.build(Fx.death(hits, extra_snap), _db, _cfg)


func _rule(hits: Array, extra_snap: Dictionary = {}) -> String:
	return str((_build(hits, extra_snap)["advice"] as Dictionary).get("rule", ""))


# A plain hit that matches no particular rule on its own.
func _filler(src: String = "cellar_grunt", dmg: int = 5) -> Dictionary:
	return {"src": src, "dmg": dmg, "hp": 100, "t": 30.0}


# --- the recap -----------------------------------------------------------

func test_nothing_to_tell_after_a_win_or_without_a_log() -> void:
	assert_bool(DeathRecap.build({"outcome": "victory", "recap": {"hits": [{"src": "x", "dmg": 1}]}}, _db, _cfg)["has"]).is_false()
	assert_bool(DeathRecap.build({"outcome": "death"}, _db, _cfg)["has"]).is_false()
	assert_bool(DeathRecap.build({"outcome": "death", "recap": {"hits": []}}, _db, _cfg)["has"]).is_false()


func test_the_killing_hit_is_named_from_the_data() -> void:
	var recap: Dictionary = _build([_filler(), {"src": "drowned_thrall", "atk": "swipe", "dmg": 19, "hp": 14, "t": 20.0}])
	var k: Dictionary = recap["killing"]
	assert_str(k["name"]).is_equal("Drowned Thrall")
	assert_str(k["attack"]).is_equal("Swipe")
	assert_int(k["damage"]).is_equal(19)
	assert_int(k["hp"]).is_equal(14)
	assert_bool(k["lethal"]).is_true()
	assert_str(k["group"]).is_equal("melee")
	# No played tell logged: the authored wind-up from enemies.json.
	assert_float(k["tell"]).is_equal_approx(0.55, 0.001)


func test_an_attack_with_no_id_is_found_when_the_enemy_has_one() -> void:
	var k: Dictionary = _build([{"src": "cellar_archer", "dmg": 10, "hp": 4}])["killing"]
	assert_str(k["attack"]).is_equal("Arrow")
	assert_str(k["akind"]).is_equal("projectile")


func test_an_unnamed_attack_takes_its_id_in_title_case() -> void:
	assert_str(DeathRecap.attack_name({}, "x", "big_bonk")).is_equal("Big Bonk")
	assert_str(DeathRecap.attack_name(_cfg, "cellar_grunt", "club_lunge")).is_equal("Club Lunge")


func test_a_hazard_is_named_and_takes_its_warning_as_the_tell() -> void:
	var k: Dictionary = _build([{"src": "spikes", "kind": "hazard", "dmg": 12, "hp": 6}])["killing"]
	assert_str(k["name"]).is_equal("The spikes")
	assert_str(k["attack"]).is_equal("Spike trap")
	assert_float(k["tell"]).is_equal_approx(0.5, 0.001)


func test_an_unknown_enemy_id_reads_as_something_in_the_dark() -> void:
	var k: Dictionary = _build([{"src": "no_such_enemy", "dmg": 12, "hp": 6}])["killing"]
	assert_str(k["kind"]).is_equal(DamageLog.KIND_UNKNOWN)
	assert_str(k["name"]).is_equal("Something in the dark")


func test_the_timeline_shows_the_last_five_hits_oldest_first() -> void:
	var hits: Array = []
	for i: int in 8:
		hits.append(_filler("cellar_grunt", i + 1))
	var timeline: Array = _build(hits)["timeline"]
	assert_int(timeline.size()).is_equal(5)
	assert_int(int(timeline[0]["damage"])).is_equal(4)
	assert_int(int(timeline[4]["damage"])).is_equal(8)


func test_the_top_source_and_its_share() -> void:
	var recap: Dictionary = _build([_filler("cellar_archer", 10), _filler("cellar_grunt", 30), _filler("cellar_archer", 20), _filler("cellar_grunt", 40)])
	var top: Dictionary = recap["top"]
	assert_str(top["id"]).is_equal("cellar_grunt")
	assert_int(top["damage"]).is_equal(70)
	assert_int(top["pct"]).is_equal(70)
	assert_int(top["hits"]).is_equal(2)


func test_top_source_ties_go_to_the_first_id_alphabetically() -> void:
	var top: Dictionary = DeathRecap.top_source({"totals": {"rat_swarm": 10, "cellar_grunt": 10}}, _db, _cfg)
	assert_str(top["id"]).is_equal("cellar_grunt")


func test_states_are_worded_and_off_screen_is_added() -> void:
	var k: Dictionary = _build([{"src": "cellar_archer", "dmg": 10, "hp": 4, "st": ["air"], "on": false}])["killing"]
	assert_array(k["state_words"]).contains_exactly(["In the air", "Off screen"])


# --- the advice rules, in order ------------------------------------------

func test_hazard_death_gets_the_hazard_tip_with_its_warning() -> void:
	var advice: Dictionary = _build([_filler(), {"src": "spikes", "kind": "hazard", "dmg": 12, "hp": 6}])["advice"]
	assert_str(advice["rule"]).is_equal("hazard")
	assert_str(advice["text"]).contains("0.5\u00a0s warning")


func test_an_unused_potion_beats_the_attack_lessons() -> void:
	var hits: Array = [{"src": "drowned_thrall", "atk": "swipe", "dmg": 19, "hp": 14, "st": ["swing"], "t": 30.0}]
	var advice: Dictionary = _build(hits, {"belt": ["firepot", "healing_draught"]})["advice"]
	assert_str(advice["rule"]).is_equal("potion_unused")
	assert_str(advice["text"]).contains("a Healing Draught")


func test_a_belt_with_no_healing_item_is_not_a_potion_lesson() -> void:
	var hits: Array = [{"src": "drowned_thrall", "atk": "swipe", "dmg": 19, "hp": 14, "st": ["swing"], "t": 30.0}]
	assert_str(_rule(hits, {"belt": ["firepot"]})).is_equal("swing_into_tell")


func test_killed_mid_swing_by_a_telegraphed_attack() -> void:
	var advice: Dictionary = _build([{"src": "drowned_thrall", "atk": "swipe", "dmg": 19, "hp": 14, "st": ["swing"], "t": 30.0}])["advice"]
	assert_str(advice["rule"]).is_equal("swing_into_tell")
	assert_str(advice["text"]).is_equal("Drowned Thrall's Swipe winds up for 0.55\u00a0s. Cut your swing short and roll through it.")


func test_mid_swing_into_a_short_tell_is_not_the_wind_up_lesson() -> void:
	# Keg Hound's Bite winds up 0.4 s, under the rule's 0.5 s.
	assert_str(_rule([{"src": "keg_hound", "atk": "bite", "dmg": 11, "hp": 5, "st": ["swing"], "t": 30.0}])).is_not_equal("swing_into_tell")


func test_shot_from_off_screen() -> void:
	var advice: Dictionary = _build([{"src": "cellar_archer", "atk": "arrow", "dmg": 10, "hp": 4, "on": false, "t": 30.0}])["advice"]
	assert_str(advice["rule"]).is_equal("off_screen_ranged")
	assert_str(advice["text"]).contains("a Cellar Archer")


func test_an_archer_on_screen_is_not_the_edge_lesson() -> void:
	assert_str(_rule([{"src": "cellar_archer", "atk": "arrow", "dmg": 10, "hp": 4, "on": true, "t": 30.0}])).is_not_equal("off_screen_ranged")


func test_died_moments_into_the_room() -> void:
	var advice: Dictionary = _build([{"src": "cellar_grunt", "atk": "club_lunge", "dmg": 15, "hp": 10, "t": 3.2}])["advice"]
	assert_str(advice["rule"]).is_equal("rushed")
	assert_str(advice["text"]).contains("3.2\u00a0s into the room")


func test_an_unknown_room_time_never_counts_as_rushed() -> void:
	assert_str(_rule([{"src": "cellar_grunt", "atk": "club_lunge", "dmg": 15, "hp": 10, "t": -1.0}])).is_not_equal("rushed")


func test_caught_in_the_air_by_melee() -> void:
	assert_str(_rule([{"src": "keg_hound", "atk": "bite", "dmg": 11, "hp": 5, "st": ["air"], "t": 30.0}])).is_equal("caught_in_air")


func test_hit_again_while_reeling() -> void:
	assert_str(_rule([{"src": "keg_hound", "atk": "bite", "dmg": 11, "hp": 5, "st": ["stagger"], "t": 30.0}])).is_equal("still_reeling")


func test_one_enemy_did_most_of_the_damage() -> void:
	var hits: Array = [_filler("keg_hound", 11), _filler("keg_hound", 11), _filler("cellar_grunt", 5),
		{"src": "keg_hound", "atk": "bite", "dmg": 11, "hp": 5, "t": 30.0}]
	var advice: Dictionary = _build(hits)["advice"]
	assert_str(advice["rule"]).is_equal("one_source")
	assert_str(advice["text"]).starts_with("Keg Hound did 87% of tonight's damage.")


func test_one_source_needs_three_hits() -> void:
	var hits: Array = [_filler("cellar_grunt", 2), {"src": "keg_hound", "atk": "bite", "dmg": 11, "hp": 5, "t": 30.0}, _filler("keg_hound", 11)]
	assert_str(_rule(hits)).is_not_equal("one_source")


func test_a_big_telegraphed_hit() -> void:
	var hits: Array = [_filler("cellar_grunt", 5), _filler("keg_hound", 5), {"src": "cellar_warden", "atk": "key_sweep", "dmg": 34, "hp": 20, "t": 30.0}]
	var advice: Dictionary = _build(hits)["advice"]
	assert_str(advice["rule"]).is_equal("big_hit")
	assert_str(advice["text"]).is_equal("Key Sweep hits for 34 and winds up for 0.6\u00a0s. That is one you always roll.")


func test_an_enemy_with_its_own_tip() -> void:
	var hits: Array = [_filler("cellar_grunt", 5), _filler("keg_hound", 5), {"src": "cellar_archer", "atk": "arrow", "dmg": 10, "hp": 4, "t": 30.0}]
	assert_str(_rule(hits)).is_equal("enemy_tip")


func test_the_attack_tip_is_derived_from_the_attack_data() -> void:
	var hits: Array = [_filler("cellar_archer", 5), _filler("keg_hound", 5), {"src": "cellar_grunt", "atk": "club_lunge", "dmg": 15, "hp": 10, "t": 30.0}]
	var advice: Dictionary = _build(hits)["advice"]
	assert_str(advice["rule"]).is_equal("attack_tip")
	assert_str(advice["text"]).is_equal("Cellar Grunt's Club Lunge winds up for 0.45\u00a0s: roll through it the moment it glints.")


func test_something_in_the_dark_gets_the_fallback() -> void:
	assert_str(_rule([{"dmg": 9, "hp": 3}])).is_equal("fallback")


# --- the matcher -----------------------------------------------------------

func test_an_unknown_test_never_matches() -> void:
	assert_bool(DeathRecap.matches({"outcome": "death", "colour": "red"}, {"outcome": "death"})).is_false()


func test_an_empty_when_always_matches() -> void:
	assert_bool(DeathRecap.matches({}, {})).is_true()


func test_state_none() -> void:
	assert_bool(DeathRecap.matches({"state_none": ["roll"]}, {"states": ["swing"]})).is_true()
	assert_bool(DeathRecap.matches({"state_none": ["roll"]}, {"states": ["roll"]})).is_false()


func test_a_rule_with_an_unfilled_placeholder_is_skipped() -> void:
	var advice: Dictionary = {"order": ["bad", "good"], "rules": {
		"bad": {"when": {}, "lines": ["{nothing_here}"]}, "good": {"when": {}, "lines": ["Fine."]}}}
	assert_str(DeathRecap.pick_advice(advice, {}, {}, "s")["rule"]).is_equal("good")


func test_the_line_choice_is_stable_for_a_seed() -> void:
	var advice: Dictionary = {"order": ["r"], "rules": {"r": {"when": {}, "lines": ["One.", "Two.", "Three."]}}}
	var first: String = DeathRecap.pick_advice(advice, {}, {}, "AB|3")["text"]
	for i: int in 5:
		assert_str(DeathRecap.pick_advice(advice, {}, {}, "AB|3")["text"]).is_equal(first)


func test_every_shipped_rule_is_in_the_order_and_has_lines() -> void:
	var advice: Dictionary = _cfg["advice"]
	for id: String in (advice["rules"] as Dictionary):
		assert_bool((advice["order"] as Array).has(id)).override_failure_message("%s not in order" % id).is_true()
		assert_bool(((advice["rules"][id] as Dictionary)["lines"] as Array).is_empty()).is_false()


func test_seconds_and_possessive() -> void:
	assert_str(DeathRecap.seconds(0.6)).is_equal("0.6")
	assert_str(DeathRecap.seconds(1.0)).is_equal("1.0")
	assert_str(DeathRecap.seconds(0.449)).is_equal("0.45")
	assert_str(DeathRecap.possessive("Keg Hound")).is_equal("Keg Hound's")
	assert_str(DeathRecap.possessive("The spikes")).is_equal("The spikes'")
