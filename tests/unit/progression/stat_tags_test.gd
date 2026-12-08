extends GdUnitTestSuite
## StatTags: every item resolves to one or two stats or to neutral, the same
## way every time (hud-and-menus.md rule 16, balance ui.json stat_marks).

const TYPES: Array[StringName] = [&"perks", &"relics", &"spells", &"consumables", &"weapons"]


# The rules under test: the shape of balance ui.json stat_marks, kept small.
func _rules() -> Dictionary:
	return {
		"max_marks": 2,
		"weapon_scaling_min": 0.4,
		"stat_aliases": {"trap": "wits"},
		"modifier_keys": {"damage_pct": "might", "max_hp": "might", "crit_range": "finesse",
			"max_mana": "wits", "price_pct": "charm", "gold_pct": "charm", "dash_cooldown_s": "finesse"},
		"lower_is_better": ["price_pct", "dash_cooldown_s"],
		"never_buffs": ["save_disadvantage", "fumble_range"],
		"effect_types": {"spell_projectile": "wits", "mana": "wits"},
		"buff_ids": {"mana_regen": "wits"},
	}


func _tags() -> StatTags:
	return StatTags.new(_rules())


func _mod(key: String, value: float, stat: String = "") -> Dictionary:
	var e: Dictionary = {"type": "build_modifier", "key": key, "value": value}
	if not stat.is_empty():
		e["stat"] = stat
	return e


func test_a_modifier_key_names_its_stat() -> void:
	assert_array(_tags().for_effects([_mod("damage_pct", 0.08)])).is_equal([&"might"])
	assert_array(_tags().for_effects([_mod("crit_range", 1)])).is_equal([&"finesse"])
	assert_array(_tags().for_effects([_mod("max_mana", 20)])).is_equal([&"wits"])


func test_an_effects_own_stat_field_wins_over_its_key() -> void:
	assert_array(_tags().for_effects([_mod("check_bonus", 2, "charm")])).is_equal([&"charm"])
	assert_array(_tags().for_effects([_mod("save_bonus", 2, "trap")])).is_equal([&"wits"])


func test_all_stats_is_neutral() -> void:
	assert_array(_tags().for_effects([_mod("check_bonus", 1, "all")])).is_empty()


func test_effects_with_no_stat_are_neutral() -> void:
	var heal: Dictionary = {"type": "build_hook", "on": "on_room_cleared", "action": "heal_pct", "amount": 0.08}
	assert_array(_tags().for_effects([heal])).is_empty()
	assert_array(_tags().for_effects([])).is_empty()
	assert_array(_tags().for_entry({})).is_empty()


func test_penalties_never_count() -> void:
	# A price rise, a cooldown that grows, a lower max HP, disadvantage.
	assert_array(_tags().for_effects([_mod("price_pct", 0.25)])).is_empty()
	assert_array(_tags().for_effects([_mod("dash_cooldown_s", 0.05)])).is_empty()
	assert_array(_tags().for_effects([_mod("max_hp", -10)])).is_empty()
	assert_array(_tags().for_effects([_mod("save_disadvantage", 1, "might")])).is_empty()
	# Lower is better: a discount and a shorter cooldown are buffs.
	assert_array(_tags().for_effects([_mod("price_pct", -0.1)])).is_equal([&"charm"])
	assert_array(_tags().for_effects([_mod("dash_cooldown_s", -0.05)])).is_equal([&"finesse"])


func test_a_penalty_beside_a_buff_leaves_the_buff() -> void:
	var loaded_die: Array = [_mod("crit_range", 2), _mod("fumble_range", 1)]
	assert_array(_tags().for_effects(loaded_die)).is_equal([&"finesse"])


func test_spell_types_and_buff_ids_map_through_their_tables() -> void:
	assert_array(_tags().for_effects([{"type": "spell_projectile", "cast_s": 0.2}])).is_equal([&"wits"])
	assert_array(_tags().for_effects([{"type": "mana", "amount": 100}, {"type": "buff", "id": "mana_regen", "value": 50}])).is_equal([&"wits"])
	assert_array(_tags().for_effects([{"type": "buff", "id": "tipsy", "value": -10}])).is_empty()


func test_two_stats_order_by_count_then_fixed_order() -> void:
	var a: Array = [_mod("gold_pct", 0.1), _mod("max_hp", 5), _mod("price_pct", -0.1)]
	assert_array(_tags().for_effects(a)).is_equal([&"charm", &"might"])
	var tie: Array = [_mod("max_mana", 5), _mod("damage_pct", 0.1)]
	assert_array(_tags().for_effects(tie)).is_equal([&"might", &"wits"])


func test_more_than_two_stats_is_neutral() -> void:
	var three: Array = [_mod("damage_pct", 0.1), _mod("crit_range", 1), _mod("max_mana", 5)]
	assert_array(_tags().for_effects(three)).is_empty()


func test_the_answer_does_not_depend_on_effect_order() -> void:
	var a: Array = [_mod("gold_pct", 0.1), _mod("max_hp", 5), _mod("price_pct", -0.1), {"type": "build_hook", "action": "luck", "amount": 1}]
	var b: Array = a.duplicate()
	b.reverse()
	assert_array(_tags().for_effects(b)).is_equal(_tags().for_effects(a))
	for i: int in 5:
		assert_array(_tags().for_effects(a)).is_equal([&"charm", &"might"])


func test_weapons_take_every_stat_their_scaling_reaches() -> void:
	assert_array(_tags().for_entry({"scaling": {"might": 1.0, "finesse": 0.0, "wits": 0.0}})).is_equal([&"might"])
	assert_array(_tags().for_entry({"scaling": {"might": 0.4, "finesse": 0.6, "wits": 0.0}})).is_equal([&"finesse", &"might"])
	assert_array(_tags().for_entry({"scaling": {"might": 0.5, "finesse": 0.5, "wits": 0.0}})).is_equal([&"might", &"finesse"])
	assert_array(_tags().for_entry({"scaling": {"might": 0.2, "finesse": 0.3, "wits": 0.0}})).is_empty()
	assert_array(_tags().for_entry({"scaling": {"might": 0.5, "finesse": 0.5, "wits": 0.5}})).is_empty()


func test_an_explicit_stat_tag_overrides_the_effects() -> void:
	var effects: Array = [_mod("damage_pct", 0.1)]
	assert_array(_tags().for_entry({"stat_tag": "charm", "effects": effects})).is_equal([&"charm"])
	assert_array(_tags().for_entry({"stat_tag": ["wits", "might"], "effects": effects})).is_equal([&"might", &"wits"])
	assert_array(_tags().for_entry({"stat_tag": "none", "effects": effects})).is_empty()
	assert_array(_tags().for_entry({"stat_tag": "luck", "effects": effects})).is_empty()


func test_missing_rules_leave_everything_neutral_but_stat_fields() -> void:
	var bare := StatTags.new()
	assert_array(bare.for_effects([_mod("damage_pct", 0.1)])).is_empty()
	assert_array(bare.for_effects([_mod("check_bonus", 2, "wits")])).is_equal([&"wits"])


# ------------------------------------------------------------ shipped data

var _db: GameDb


# The shipped data (res://data), loaded once for this suite: these tests
# cover what players see, as the icon coverage tests do.
func _shipped() -> GameDb:
	if _db == null:
		_db = GameDb.new()
		_db.load_from_dir()
	return _db


func test_every_shipped_item_resolves_to_a_stat_or_neutral() -> void:
	var db: GameDb = _shipped()
	var tags: StatTags = StatTags.of(db)
	var total: int = 0
	for type: StringName in TYPES:
		for e: Dictionary in db.entries(type):
			var got: Array[StringName] = tags.for_entry(e)
			total += 1
			assert_int(got.size()).override_failure_message("%s %s: %s" % [type, e.get("id"), got]).is_less_equal(2)
			var seen: Dictionary = {}
			for s: StringName in got:
				assert_bool(StatTags.is_stat(s)).override_failure_message("%s %s: %s" % [type, e.get("id"), s]).is_true()
				assert_bool(seen.has(s)).is_false()
				seen[s] = true
			# Deterministic: the same entry gives the same answer.
			assert_array(tags.for_entry(e.duplicate(true))).is_equal(got)
	assert_int(total).is_greater(50)


func test_no_shipped_item_needs_an_explicit_stat_tag() -> void:
	var db: GameDb = _shipped()
	for type: StringName in TYPES:
		for e: Dictionary in db.entries(type):
			assert_bool(e.has(StatTags.FIELD)).override_failure_message("%s %s has stat_tag: add it to its schema first" % [type, e.get("id")]).is_false()


func test_every_shipped_modifier_key_is_mapped_or_known_neutral() -> void:
	# Keys that buff no stat on purpose (dice rules, Hearth, Luck). A new key
	# must be added to stat_marks.modifier_keys or here, so nothing new turns
	# neutral by accident.
	var neutral: Array[String] = ["fumble_full_damage", "natural_19_success", "hearth_rest_pct",
		"hearth_rest_luck", "act_transition_heal_pct"]
	var db: GameDb = _shipped()
	var rules: Dictionary = db.balance_value(StatTags.SECTION, StatTags.RULES_PATH, {})
	var mapped: Dictionary = rules.get("modifier_keys", {})
	var never: Array = rules.get("never_buffs", [])
	for type: StringName in TYPES:
		for e: Dictionary in db.entries(type):
			for fx: Variant in e.get("effects", []):
				var d: Dictionary = fx
				if str(d.get("type", "")) != "build_modifier" or d.has("stat"):
					continue
				var key: String = str(d.get("key", ""))
				assert_bool(mapped.has(key) or never.has(key) or neutral.has(key)).override_failure_message("%s %s: key %s" % [type, e.get("id"), key]).is_true()


func test_shipped_items_wear_the_designed_stat() -> void:
	# The design table (hud-and-menus.md rule 16): one line per kind of call.
	# Old Hand became "a fumble heals 6 HP and refunds 10 mana" (builds lane):
	# a mana refund is a Wits buff (balance builds.hook_stats).
	var expect: Dictionary = {
		&"perks": {"keen_edge": [&"might"], "iron_constitution": [&"might"], "eagle_eye": [&"finesse"],
			"light_feet": [&"finesse"], "deep_reserves": [&"wits"], "quick_study": [&"wits"],
			"silver_tongue": [&"charm"], "light_fingers": [&"charm"], "old_hand": [&"wits"], "lucky_charm": [],
			"hearty_meal": [], "fates_favour": []},
		&"relics": {"chipped_whetstone": [&"might"], "the_loaded_die": [&"finesse"], "cellar_lantern": [&"wits"],
			"merchants_ledger_page": [&"charm"], "debtors_golden_chain": [], "twin_faced_coin": [],
			"choir_tuning_fork": [], "weighted_die": []},
		&"spells": {"firebolt": [&"wits"], "blink": [&"wits"]},
		&"consumables": {"mana_tonic": [&"wits"], "healing_draught": [], "flagon_ale": [], "firepot": []},
		&"weapons": {"warhammer": [&"might"], "twin_daggers": [&"finesse"], "oak_staff": [&"wits"],
			"shortsword": [&"might", &"finesse"], "spear": [&"finesse", &"might"]},
	}
	var db: GameDb = _shipped()
	var tags: StatTags = StatTags.of(db)
	for type: StringName in expect:
		for id: String in (expect[type] as Dictionary):
			var want: Array = expect[type][id]
			assert_array(tags.for_id(db, type, id)).override_failure_message("%s %s" % [type, id]).is_equal(want)
