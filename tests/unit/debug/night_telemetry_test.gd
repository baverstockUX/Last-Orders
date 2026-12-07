extends GdUnitTestSuite
## NightTelemetry: the per-night batch record (design/gdd/scorecard/proof-kit.md).

const SEED: int = 42


func _fresh() -> NightTelemetry:
	var t := NightTelemetry.new()
	t.begin(SEED, "average", "mixed", "hedge_witch", 10.0)
	return t


func test_begin_sets_identity_fields() -> void:
	var r: Dictionary = _fresh().record()
	assert_int(int(r["seed"])).is_equal(SEED)
	assert_str(str(r["policy"])).is_equal("average")
	assert_str(str(r["route_policy"])).is_equal("mixed")
	assert_str(str(r["class"])).is_equal("hedge_witch")


func test_damage_in_room_counts_for_room_and_night() -> void:
	var t := _fresh()
	t.enter_room(1, 3, "fight", "a1_test", 20.0, 100)
	t.on_damage("cellar_grunt", "club_lunge", 15)
	t.on_damage("cellar_grunt", "club_lunge", 15)
	t.on_damage("cellar_archer", "shot_arrow", 10)
	t.leave_room(35.5, 60)
	var r: Dictionary = t.record()
	var room: Dictionary = (r["rooms"] as Array)[0]
	assert_int(int(room["hp_lost"])).is_equal(40)
	assert_int(int(room["hits"])).is_equal(3)
	assert_float(float(room["seconds"])).is_equal(15.5)
	assert_int(int((r["dmg_by_attack"] as Dictionary)["cellar_grunt:club_lunge"])).is_equal(30)
	assert_int(int((r["dmg_by_enemy"] as Dictionary)["cellar_archer"])).is_equal(10)
	assert_int(int(r["hp_lost"])).is_equal(40)


func test_unknown_source_is_environment() -> void:
	var t := _fresh()
	t.on_damage("", "", 5)
	assert_int(int((t.record()["dmg_by_attack"] as Dictionary)["environment:?"])).is_equal(5)


func test_zero_damage_is_ignored() -> void:
	var t := _fresh()
	t.on_damage("cellar_grunt", "club_lunge", 0)
	assert_int(int(t.record()["hp_lost"])).is_equal(0)


func test_entering_a_room_closes_the_open_one() -> void:
	var t := _fresh()
	t.enter_room(1, 1, "fight", "a", 0.0, 100)
	t.enter_room(1, 2, "fight", "b", 12.0, 90)
	assert_int((t.record()["rooms"] as Array).size()).is_equal(1)
	assert_bool(t.in_room()).is_true()


func test_elite_cleared_counts_beaten() -> void:
	var t := _fresh()
	t.on_node(1, 4, "elite", "greedy")
	t.enter_room(1, 4, "elite", "a1_elite", 0.0, 100)
	t.leave_room(30.0, 50, true)
	var r: Dictionary = t.record()
	assert_int(int(r["elites_fought"])).is_equal(1)
	assert_int(int(r["elites_beaten"])).is_equal(1)
	assert_int(int((r["route_counts"] as Dictionary)["greedy"])).is_equal(1)


func test_swing_counted_once_per_swing_id() -> void:
	var t := _fresh()
	t.on_swing(7, true, false)
	t.on_swing(7, true, false)
	t.on_swing(8, false, true)
	var r: Dictionary = t.record()
	assert_int(int(r["swings"])).is_equal(2)
	assert_int(int(r["crits"])).is_equal(1)
	assert_int(int(r["fumbles"])).is_equal(1)


func test_gold_earned_and_spent_from_deltas() -> void:
	var t := _fresh()
	t.on_gold(30, 50)
	t.on_gold(50, 20)
	t.on_gold(20, 20)
	assert_int(int(t.record()["gold_earned"])).is_equal(20)
	assert_int(int(t.record()["gold_spent"])).is_equal(30)


func test_only_luck_drops_count_as_spent() -> void:
	var t := _fresh()
	t.on_luck(2, 1)
	t.on_luck(1, 3)
	assert_int(int(t.record()["luck_spent"])).is_equal(1)


func test_finish_death_uses_result_killer_and_last_attack() -> void:
	var t := _fresh()
	t.enter_room(1, 8, "boss", "cellar_warden", 100.0, 70)
	t.on_damage("cellar_warden", "key_sweep", 70)
	var r: Dictionary = t.finish("death", 1, 8, {"killed_by": "cellar_warden", "relic_ids": ["iron_kettle_helm"], "perk_ids": ["brutal_critical"]}, 130.0, 0)
	assert_str(str(r["outcome"])).is_equal("death")
	assert_str(str(r["killer"])).is_equal("cellar_warden")
	assert_str(str(r["killing_attack"])).is_equal("cellar_warden:key_sweep")
	assert_float(float(r["seconds"])).is_equal(120.0)
	assert_bool(((r["rooms"] as Array)[0] as Dictionary)["cleared"]).is_false()
	assert_int(int(((r["relics_by_act"] as Dictionary)["1"] as Dictionary)["count"])).is_equal(1)
	assert_bool(r.has("started_at")).is_false()


func test_finish_death_without_result_falls_back_to_last_hit() -> void:
	var t := _fresh()
	t.on_damage("spikes_trap", "hazard_spikes", 9)
	var r: Dictionary = t.finish("death", 1, 2, {}, 20.0)
	assert_str(str(r["killer"])).is_equal("spikes_trap")


func test_act_end_snapshot_kept() -> void:
	var t := _fresh()
	t.on_act_end(1, ["a", "b"])
	var r: Dictionary = t.finish("victory", 3, 8, {}, 50.0)
	assert_int(int(((r["relics_by_act"] as Dictionary)["1"] as Dictionary)["count"])).is_equal(2)
	assert_bool((r["relics_by_act"] as Dictionary).has("3")).is_true()
	assert_str(str(r["killer"])).is_equal("")


func test_set_extra_merges_dictionaries() -> void:
	var t := _fresh()
	t.set_extra("stakes", {"tier": 1})
	t.set_extra("stakes", {"won": true})
	assert_dict(t.record()["stakes"] as Dictionary).is_equal({"tier": 1, "won": true})


func test_mark_stuck_records_where() -> void:
	var t := _fresh()
	t.mark_stuck("map input stays locked")
	assert_str(str(t.finish("stuck", 1, 3, {}, 99.0)["stuck"])).is_equal("map input stays locked")


func test_record_is_json_round_trippable() -> void:
	var t := _fresh()
	t.enter_room(1, 1, "fight", "a", 0.0, 100)
	t.on_damage("x", "y", 3)
	var r: Dictionary = t.finish("death", 1, 1, {}, 5.0)
	var back: Variant = JSON.parse_string(JSON.stringify(r))
	assert_bool(back is Dictionary).is_true()
	assert_int(int((back as Dictionary)["hp_lost"])).is_equal(3)


func test_damage_tell_class_is_tallied() -> void:
	var t := _fresh()
	t.on_damage("cellar_grunt", "club_lunge", 15, "read")
	t.on_damage("cellar_grunt", "club_lunge", 5, "read")
	t.on_damage("cellar_archer", "shot_arrow", 10, "offscreen")
	t.on_damage("x", "y", 4)
	assert_dict(t.record()["dmg_by_tell"] as Dictionary).is_equal({"read": 20, "offscreen": 10})
	assert_int(int((t.record()["dmg_by_attack_tell"] as Dictionary)["cellar_grunt:club_lunge|read"])).is_equal(20)
