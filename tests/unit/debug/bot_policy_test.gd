extends GdUnitTestSuite
## BotPolicy: batch bot decisions (design/gdd/scorecard/proof-kit.md).

const CFG: Dictionary = {}


func _p(skill: String, route: String = "") -> BotPolicy:
	return BotPolicy.from_config(skill, route, CFG)


func _nodes(types: Array) -> Array:
	var out: Array = []
	for t: Variant in types:
		out.append({"type": str(t)})
	return out


func test_unknown_policy_falls_back_to_average() -> void:
	assert_str(_p("wizard").name).is_equal("average")


func test_default_routes_follow_skill() -> void:
	assert_str(_p("novice").route).is_equal("safe")
	assert_str(_p("average").route).is_equal("mixed")
	assert_str(_p("skilled").route).is_equal("greedy")


func test_route_override_wins() -> void:
	assert_str(_p("novice", "greedy").route).is_equal("greedy")


func test_config_overrides_defaults() -> void:
	var p := BotPolicy.from_config("novice", "", {"novice": {"read_chance": 0.5}, "routes": {"mixed_greedy_hp_frac": 0.9}})
	assert_float(p.read_chance).is_equal(0.5)
	assert_float(p.reaction_s).is_equal(0.35)
	assert_float(p.mixed_greedy_hp_frac).is_equal(0.9)


func test_mixed_route_turns_safe_when_hurt() -> void:
	var p := _p("average", "mixed")
	assert_str(p.route_mode(0.8)).is_equal("greedy")
	assert_str(p.route_mode(0.4)).is_equal("safe")


func test_greedy_picks_elite_when_healthy() -> void:
	assert_int(_p("skilled", "greedy").pick_node(_nodes(["fight", "hearth", "elite"]), 0.9)).is_equal(2)


func test_greedy_heals_when_nearly_dead() -> void:
	assert_int(_p("skilled", "greedy").pick_node(_nodes(["elite", "hearth"]), 0.2)).is_equal(1)


func test_safe_never_prefers_elite_over_fight() -> void:
	assert_int(_p("novice", "safe").pick_node(_nodes(["elite", "fight"]), 1.0)).is_equal(1)


func test_safe_rests_when_half_hurt() -> void:
	assert_int(_p("novice", "safe").pick_node(_nodes(["treasure", "hearth"]), 0.4)).is_equal(1)


func test_lane_tag_breaks_ties_by_mode() -> void:
	var nodes: Array = [{"type": "fight", "lane": "safe"}, {"type": "fight", "lane": "risky"}]
	assert_int(_p("skilled", "greedy").pick_node(nodes, 1.0)).is_equal(1)
	assert_int(_p("novice", "safe").pick_node(nodes, 1.0)).is_equal(0)


func test_empty_nodes_return_minus_one() -> void:
	assert_int(_p("average").pick_node([], 1.0)).is_equal(-1)


func test_route_tag_marks_elites_greedy_and_hearths_safe() -> void:
	var p := _p("average", "mixed")
	assert_str(p.route_tag({"type": "elite"}, 0.1)).is_equal("greedy")
	assert_str(p.route_tag({"type": "hearth"}, 1.0)).is_equal("safe")
	assert_str(p.route_tag({"type": "fight"}, 1.0)).is_equal("greedy")


func test_tell_reads_follow_read_chance() -> void:
	var p := _p("novice")
	assert_bool(p.reads_tell(0.29)).is_true()
	assert_bool(p.reads_tell(0.31)).is_false()


func test_reaction_time_gates_reaction() -> void:
	var p := _p("novice")
	assert_bool(p.can_react(0.2)).is_false()
	assert_bool(p.can_react(0.35)).is_true()
	assert_bool(_p("skilled").can_react(0.1)).is_true()


func test_evade_kind_splits_by_roll_share() -> void:
	var p := _p("average")
	assert_str(String(p.evade_kind(0.5, false))).is_equal("roll")
	assert_str(String(p.evade_kind(0.7, false))).is_equal("step_out")
	assert_str(String(p.evade_kind(0.99, true))).is_equal("roll")


func test_novice_only_light_attacks() -> void:
	var p := _p("novice")
	for r: float in [0.0, 0.1, 0.5, 0.99]:
		assert_str(String(p.swing_kind(r, true))).is_equal("attack")


func test_average_mixes_cast_heavy_light() -> void:
	var p := _p("average")
	assert_str(String(p.swing_kind(0.05, true))).is_equal("cast")
	assert_str(String(p.swing_kind(0.05, false))).is_equal("heavy")
	assert_str(String(p.swing_kind(0.2, true))).is_equal("heavy")
	assert_str(String(p.swing_kind(0.5, true))).is_equal("attack")


func test_skilled_targets_ranged_before_nearer_melee() -> void:
	var foes: Array = [{"dist": 60.0}, {"dist": 250.0, "ranged": true}]
	assert_int(_p("skilled").pick_target(foes)).is_equal(1)
	assert_int(_p("average").pick_target(foes)).is_equal(0)


func test_skilled_targets_flying_over_equal_melee() -> void:
	var foes: Array = [{"dist": 100.0}, {"dist": 180.0, "flying": true}]
	assert_int(_p("skilled").pick_target(foes)).is_equal(1)


func test_pick_target_empty() -> void:
	assert_int(_p("skilled").pick_target([])).is_equal(-1)


func test_luck_reroll_only_on_failure_with_luck() -> void:
	assert_bool(_p("average").wants_luck_reroll(false, 1)).is_true()
	assert_bool(_p("average").wants_luck_reroll(true, 1)).is_false()
	assert_bool(_p("average").wants_luck_reroll(false, 0)).is_false()
	assert_bool(_p("novice").wants_luck_reroll(false, 3)).is_false()


func test_item_use_threshold() -> void:
	assert_bool(_p("skilled").wants_item(0.39)).is_true()
	assert_bool(_p("novice").wants_item(0.39)).is_false()


func test_generic_choice_greedy_takes_the_stake() -> void:
	var labels: Array = ["Walk away", "Raise the stake"]
	assert_int(_p("skilled", "greedy").pick_choice(labels, 1.0)).is_equal(1)
	assert_int(_p("novice", "safe").pick_choice(labels, 1.0)).is_equal(0)


func test_generic_choice_without_match_takes_first() -> void:
	assert_int(_p("average").pick_choice(["Onwards", "Back"], 1.0)).is_equal(0)
	assert_int(_p("average").pick_choice([], 1.0)).is_equal(-1)


func test_roll_timing_tightens_with_skill() -> void:
	assert_float(_p("novice").roll_lead_s).is_greater(_p("average").roll_lead_s)
	assert_float(_p("average").roll_lead_s).is_greater(_p("skilled").roll_lead_s)
	assert_float(BotPolicy.from_config("skilled", "", {"skilled": {"roll_lead_s": 0.3}}).roll_lead_s).is_equal(0.3)


func test_oracle_reads_every_tell_at_once() -> void:
	var p := _p("oracle")
	assert_str(p.name).is_equal("oracle")
	assert_bool(p.reads_tell(0.999)).is_true()
	assert_bool(p.can_react(0.0)).is_true()
	assert_str(String(p.evade_kind(0.999, false))).is_equal("roll")
