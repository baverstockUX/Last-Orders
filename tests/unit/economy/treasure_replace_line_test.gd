extends GdUnitTestSuite
## Treasure scroll and weapon offers say what they replace (owner bug: the
## card read "Replaces ." with an empty name). Covers the line itself and
## TreasureRoll remembering what a taken offer replaced.

const Fx := preload("res://tests/unit/economy/economy_fixtures.gd")


func test_untaken_scroll_names_the_spell_it_replaces() -> void:
	assert_str(TreasureRoll.replace_line(&"scroll", "Firebolt", false, "")).is_equal("Replaces Firebolt.")


func test_untaken_weapon_names_the_weapon_it_replaces() -> void:
	assert_str(TreasureRoll.replace_line(&"weapon", "Shortsword", false, "")).is_equal("Replaces your Shortsword.")


func test_empty_slots_never_print_an_empty_name() -> void:
	for kind: StringName in [&"scroll", &"weapon"]:
		for taken: bool in [false, true]:
			var line: String = TreasureRoll.replace_line(kind, "", taken, "")
			assert_str(line).is_not_empty()
			assert_str(line).not_contains(" .")
			assert_str(line).is_not_equal("Replaces .")


func test_taken_offer_names_what_it_replaced() -> void:
	assert_str(TreasureRoll.replace_line(&"scroll", "Blink", true, "Firebolt")).is_equal("Replaced Firebolt.")
	assert_str(TreasureRoll.replace_line(&"weapon", "Axe", true, "Shortsword")).is_equal("Replaced your Shortsword.")


func _opened_chest(run: RunData) -> TreasureRoll:
	var s := RngStreams.new()
	s.begin_run(3)
	var t := TreasureRoll.new(Fx.db(), s, run, ProfileData.new(), Fx.stats())
	t.generate()
	t.state["opened"] = true
	return t


func test_taking_a_scroll_remembers_the_old_spell() -> void:
	var run := Fx.run(1)
	run.spell_id = "old_spell"
	var t := _opened_chest(run)
	t.state["scroll_id"] = "new_spell"
	assert_str(t.replaced_id(&"scroll")).is_empty()
	assert_bool(t.take(&"scroll")).is_true()
	assert_str(t.replaced_id(&"scroll")).is_equal("old_spell")
	assert_str(run.spell_id).is_equal("new_spell")


func test_taking_a_weapon_into_an_empty_hand_replaces_nothing() -> void:
	var run := Fx.run(1)
	run.weapon_id = ""
	var t := _opened_chest(run)
	t.state["weapon_id"] = "axe"
	assert_bool(t.take(&"weapon")).is_true()
	assert_str(t.replaced_id(&"weapon")).is_empty()
