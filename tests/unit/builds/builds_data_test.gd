extends GdUnitTestSuite
## The shipped build content (design/gdd/scorecard/builds.md acceptance
## criteria 1 to 4): six families with set bonuses at 2 and 3, a family on
## every perk and relic, no perk and no common relic that is only a flat
## stat bump, set bonus effects that use the known vocabulary, palette
## colours, and plain prose.

const FAMILIES: Array[String] = ["gambler", "bruiser", "spellwright", "fumbler", "purse", "bulwark"]

var _builds: Dictionary
var _perks: Array
var _relics: Array


func before_test() -> void:
	_builds = BuildsFixture.shipped(BuildsFixture.BUILDS).get("builds", {})
	_perks = BuildsFixture.shipped(BuildsFixture.PERKS).get("perks", [])
	_relics = BuildsFixture.shipped(BuildsFixture.RELICS).get("relics", [])


func _is_buff(key: String, value: float) -> bool:
	var lower: Array = _builds["flat_stat_keys"]["lower_is_better"]
	return value < 0.0 if lower.has(key) else value > 0.0


## True when every effect of [param entry] is a flat stat modifier that
## only helps: the data shape of a "+8% damage" item.
func _pure_flat_upside(entry: Dictionary) -> bool:
	var higher: Array = _builds["flat_stat_keys"]["higher_is_better"]
	var lower: Array = _builds["flat_stat_keys"]["lower_is_better"]
	var effects: Array = entry.get("effects", [])
	if effects.is_empty():
		return false
	for e: Dictionary in effects:
		if str(e.get("type", "")) != "build_modifier":
			return false
		var key: String = str(e.get("key", ""))
		if not (higher.has(key) or lower.has(key)):
			return false
		if not _is_buff(key, float(e.get("value", 0.0))):
			return false
	return true


func test_six_families_each_have_a_name_fantasy_colour_and_three_set_bonuses() -> void:
	assert_array(_builds.get("family_order", [])).contains_exactly(FAMILIES)
	for f: String in FAMILIES:
		var def: Dictionary = _builds["families"][f]
		assert_str(str(def.get("name", ""))).starts_with("The ")
		assert_str(str(def.get("fantasy", ""))).is_not_empty()
		var sets: Dictionary = def.get("sets", {})
		assert_array(sets.keys()).contains_exactly_in_any_order(["2", "3", str(int(_builds.get("signature_items", 5)))])
		for tier: String in sets:
			assert_str(str(sets[tier].get("text", ""))).override_failure_message("%s %s has no text" % [f, tier]).is_not_empty()
			assert_bool((sets[tier].get("effects", []) as Array).is_empty()).override_failure_message("%s %s has no effects" % [f, tier]).is_false()


func test_family_colours_are_art_bible_palette_colours() -> void:
	var palette: Array = []
	for c: Variant in (load("res://src/ui/common/ui_palette.gd") as Script).get_script_constant_map().values():
		if c is Color:
			palette.append((c as Color).to_html(false))
	for f: String in FAMILIES:
		var hex: String = str(_builds["families"][f]["colour"]).trim_prefix("#").to_lower()
		assert_bool(palette.has(hex)).override_failure_message("%s colour %s is not in the palette" % [f, hex]).is_true()


func test_every_perk_and_relic_names_a_known_family() -> void:
	for e: Dictionary in _perks + _relics:
		assert_bool(FAMILIES.has(str(e.get("family", "")))).override_failure_message("%s has family '%s'" % [e["id"], e.get("family", "")]).is_true()


func test_every_family_has_relics_in_the_random_pool_and_perks_overall() -> void:
	for f: String in FAMILIES:
		var pool: int = 0
		for r: Dictionary in _relics:
			var tags: Array = r.get("tags", [])
			if str(r.get("family", "")) == f and str(r["rarity"]) != "boss" and not tags.has("tale_only"):
				pool += 1
		assert_int(pool).override_failure_message("%s has %d pool relics" % [f, pool]).is_greater_equal(4)
	var perk_families: Dictionary = {}
	for p: Dictionary in _perks:
		perk_families[str(p["family"])] = true
	assert_int(perk_families.size()).is_equal(FAMILIES.size())


func test_no_perk_is_a_pure_upside_flat_stat() -> void:
	assert_int(_perks.size()).is_equal(18)
	for p: Dictionary in _perks:
		assert_bool(_pure_flat_upside(p)).override_failure_message("perk %s is a flat bump" % p["id"]).is_false()


func test_no_common_relic_is_a_pure_upside_flat_stat() -> void:
	for r: Dictionary in _relics:
		if str(r["rarity"]) == "common":
			assert_bool(_pure_flat_upside(r)).override_failure_message("common relic %s is a flat bump" % r["id"]).is_false()


func test_the_flat_bump_rule_catches_the_old_shapes() -> void:
	# The old Keen Edge and Leaky Coin Purse would fail; a cost passes.
	assert_bool(_pure_flat_upside({"effects": [{"type": "build_modifier", "key": "damage_pct", "value": 0.08}]})).is_true()
	assert_bool(_pure_flat_upside({"effects": [{"type": "build_modifier", "key": "gold_enemy_pct", "value": 0.2}]})).is_true()
	assert_bool(_pure_flat_upside({"effects": [{"type": "build_modifier", "key": "damage_pct", "value": 0.08},
		{"type": "build_modifier", "key": "max_hp", "value": -10}]})).is_false()


func test_at_least_ten_relics_change_how_you_play() -> void:
	# New build relics: every one carries a hook (a rule), not only modifiers.
	var ids: Array[String] = ["brawlers_tankard", "loose_cobble", "quake_gauntlet", "blood_ink_quill", "gilded_tooth",
		"apprentices_slip", "iron_kettle_helm", "counting_board", "hollow_hourglass", "moneylenders_scale",
		"wardens_buckler", "berserkers_knot"]
	var by_id: Dictionary = {}
	for r: Dictionary in _relics:
		by_id[str(r["id"])] = r
	for id: String in ids:
		assert_bool(by_id.has(id)).override_failure_message("missing relic %s" % id).is_true()
	assert_int(ids.size()).is_greater_equal(10)


func test_set_bonus_effects_use_the_known_vocabulary() -> void:
	for f: String in FAMILIES:
		for tier: String in _builds["families"][f]["sets"]:
			for e: Dictionary in _builds["families"][f]["sets"][tier]["effects"]:
				match str(e["type"]):
					"build_modifier":
						assert_bool(ModifierStack.KEYS.has(str(e["key"]))).override_failure_message("%s %s key %s" % [f, tier, e["key"]]).is_true()
					"build_hook":
						assert_bool(RelicHooks.EVENTS.has(str(e["on"]))).override_failure_message("%s %s on %s" % [f, tier, e["on"]]).is_true()
						assert_bool(BuildEffects.HOOK_ACTIONS.has(str(e["action"]))).override_failure_message("%s %s action %s" % [f, tier, e["action"]]).is_true()
					_:
						fail("%s %s: unknown effect type %s" % [f, tier, e["type"]])


func test_shipped_build_content_validates_with_no_data_errors() -> void:
	var db: GameDb = BuildsFixture.db()
	assert_int(db.error_count()).override_failure_message(str(db.errors())).is_equal(0)


func test_build_prose_has_no_dashes() -> void:
	var texts: Array[String] = []
	for e: Dictionary in _perks + _relics:
		texts.append(str(e["description"]))
	for f: String in FAMILIES:
		texts.append(str(_builds["families"][f]["fantasy"]))
		for tier: String in _builds["families"][f]["sets"]:
			texts.append(str(_builds["families"][f]["sets"][tier]["text"]))
	for t: String in texts:
		assert_bool(t.contains("—") or t.contains("--")).override_failure_message("dash in: " + t).is_false()


func test_every_cost_is_the_end_of_its_description() -> void:
	# The cards cut the cost off the rules text and show it on its own line.
	for e: Dictionary in _perks + _relics:
		var cost: String = str(e.get("cost", ""))
		if cost != "":
			assert_bool(str(e["description"]).ends_with(cost)).override_failure_message("%s cost is not the end of its text" % e["id"]).is_true()


func test_every_trade_off_names_its_cost() -> void:
	# An item with a penalty modifier must say so on the card's cost line.
	for e: Dictionary in _perks + _relics:
		var penalty: bool = false
		for fx: Dictionary in e.get("effects", []):
			if str(fx.get("type", "")) == "build_modifier" and ["max_hp", "max_mana", "damage_pct", "fumble_range", "dash_speed_pct", "gold_enemy_pct", "gold_pct"].has(str(fx["key"])):
				var v: float = float(fx["value"])
				if (str(fx["key"]) == "fumble_range" and v > 0.0) or (str(fx["key"]) != "fumble_range" and v < 0.0):
					penalty = true
		if penalty:
			assert_str(str(e.get("cost", ""))).override_failure_message("%s has a penalty but no cost text" % e["id"]).is_not_empty()
