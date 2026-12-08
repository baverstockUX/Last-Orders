extends GdUnitTestSuite
## RollText: how a RollResult is worded (d20 R10, hud-and-menus.md AC 5).

const TIERS: Array = [{"max": 8, "name": "Easy"}, {"max": 12, "name": "Medium"}, {"max": 16, "name": "Hard"}, {"max": 99, "name": "Heroic"}]


func _check(natural: int, parts: Array[Dictionary], dc: int) -> RollResult:
	var r := RollResult.new()
	r.kind = &"check"
	r.natural = natural
	r.dice = [natural]
	r.modifier_parts = parts
	var m: int = 0
	for p: Dictionary in parts:
		m += int(p["value"])
	r.modifier = m
	r.dc = dc
	r.success = natural == 20 or (natural != 1 and r.total() >= dc)
	return r


func test_acceptance_5_equation_dc_and_verdict() -> void:
	var r: RollResult = _check(14, [{"label": "Charm", "value": 2}, {"label": "Lucky Coin", "value": 1}], 16)
	assert_str(RollText.equation(r)).is_equal("14 + Charm 2 + Lucky Coin 1 = 17")
	assert_str(RollText.target(r, TIERS)).is_equal("DC 16 (Hard)")
	assert_str(RollText.verdict(r)).is_equal("SUCCESS")


func test_negative_modifier_reads_minus() -> void:
	var r: RollResult = _check(9, [{"label": "Wits", "value": -1}], 12)
	assert_str(RollText.equation(r)).is_equal("9 - Wits 1 = 8")
	assert_str(RollText.verdict(r)).is_equal("FAILURE")


func test_zero_parts_are_dropped_and_no_mods_is_bare_natural() -> void:
	var r: RollResult = _check(11, [{"label": "Might", "value": 0}], 8)
	assert_int(RollText.lines(r).size()).is_equal(0)
	assert_str(RollText.equation(r)).is_equal("11")


func test_unlisted_remainder_is_listed_so_lines_sum_to_total() -> void:
	var r: RollResult = _check(10, [{"label": "Charm", "value": 2}], 12)
	r.modifier = 5
	var ls: Array[Dictionary] = RollText.lines(r)
	var sum: int = r.natural
	for l: Dictionary in ls:
		sum += int(l["value"])
	assert_int(sum).is_equal(r.total())
	assert_str(ls[1]["label"]).is_equal("Other")


func test_natural_tags() -> void:
	assert_str(RollText.natural_tag(_check(20, [], 30))).is_equal("NATURAL 20")
	assert_str(RollText.natural_tag(_check(1, [], 2))).is_equal("NATURAL 1")
	assert_str(RollText.natural_tag(_check(7, [], 2))).is_equal("")


func test_attack_popups() -> void:
	var r := RollResult.new()
	r.kind = &"attack"
	r.natural = 20
	r.is_crit = true
	assert_str(RollText.attack_popup(r)).is_equal("NAT 20! CRIT")
	r.natural = 18
	assert_str(RollText.attack_popup(r)).is_equal("CRIT (18)")
	r.is_crit = false
	r.natural = 1
	r.is_fumble = true
	assert_str(RollText.attack_popup(r)).is_equal("FUMBLE")
	r.is_fumble = false
	r.natural = 12
	assert_str(RollText.attack_popup(r)).is_equal("")
	assert_str(RollText.attack_popup(r, true)).is_equal("12")


func test_attack_popup_says_glance_when_fumbles_glance() -> void:
	# Arrange: a natural 1 under each fumble mode.
	var r := RollResult.new()
	r.kind = &"attack"
	r.natural = 1
	r.is_fumble = true
	# Act and assert
	assert_str(RollText.attack_popup(r, false, {"fumble_mode": "glance"})).is_equal("GLANCE")
	assert_str(RollText.attack_popup(r, false, {"fumble_mode": "stagger"})).is_equal("FUMBLE")
	assert_str(RollText.attack_popup(r, false, {})).is_equal("FUMBLE")
	# A crit never reads as a glance.
	r.is_fumble = false
	r.is_crit = true
	r.natural = 20
	assert_str(RollText.attack_popup(r, false, {"fumble_mode": "glance"})).is_equal("NAT 20! CRIT")


func test_save_card() -> void:
	var r: RollResult = _check(13, [{"label": "Wits", "value": 2}], 12)
	r.kind = &"save"
	assert_str(RollText.save_card(r)).is_equal("SAVE 13 + Wits 2 = 15 vs 12: SAVED")


func test_fortune_target_is_row() -> void:
	var r := RollResult.new()
	r.kind = &"fortune"
	r.natural = 18
	r.modifier = 1
	r.modifier_parts = [{"label": "Pity", "value": 5}]
	assert_str(RollText.target(r, TIERS)).is_equal("Row 19")
	assert_str(RollText.lines(r)[1]["label"]).is_equal("Row limit")


func test_tag_and_luck_offer() -> void:
	assert_str(RollText.tag({"label": "Charm", "value": 2})).is_equal("+2 Charm")
	assert_str(RollText.luck_offer(2)).is_equal("Spend Luck (2 left)")


func test_save_parts_name_the_stat_and_tag_each_modifier() -> void:
	var r: RollResult = _check(6, [{"label": "Wits", "value": 2}], 12)
	r.kind = &"save"
	r.stat = &"wits"
	var parts: Dictionary = RollText.save_parts(r)
	assert_str(str(parts["header"])).is_equal("Wits save")
	assert_str(str(parts["natural"])).is_equal("6")
	var tags: Array = parts["tags"]
	assert_int(tags.size()).is_equal(1)
	assert_str(str(tags[0]["text"])).is_equal("+2")
	assert_str(String(tags[0]["stat"])).is_equal("wits")
	assert_str(str(parts["sum"])).is_equal("= 8 vs DC 12")
	assert_str(str(parts["verdict"])).is_equal("FAILED")


func test_save_parts_say_what_the_save_was_against() -> void:
	var r: RollResult = _check(15, [{"label": "Finesse", "value": 1}, {"label": "Old Hand", "value": 1}], 12)
	r.kind = &"save"
	r.stat = &"finesse"
	r.set_meta(&"against", "Spikes")
	var parts: Dictionary = RollText.save_parts(r)
	assert_str(str(parts["header"])).is_equal("Save vs Spikes")
	var tags: Array = parts["tags"]
	# A non-stat source carries its name in the tag.
	assert_str(str(tags[1]["text"])).is_equal("+1 Old Hand")
	assert_str(String(tags[1]["stat"])).is_equal("")
	assert_str(str(parts["verdict"])).is_equal("SAVED")


func test_save_parts_without_modifiers_skip_the_sum() -> void:
	var r: RollResult = _check(3, [], 14)
	r.kind = &"save"
	r.stat = &"finesse"
	var parts: Dictionary = RollText.save_parts(r)
	assert_int((parts["tags"] as Array).size()).is_equal(0)
	assert_str(str(parts["sum"])).is_equal("vs DC 14")
