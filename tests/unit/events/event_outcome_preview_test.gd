extends GdUnitTestSuite
## EventOutcomePreview: the plain summary of what an event option does
## (playtest 2026-12-06: "can't see ... whether a certain option makes any
## difference"). The last test runs every shipped event option through the
## shipped phrase table.

const PHRASES: Dictionary = {
	"gold": "+{amount} gold", "gold_scaled": "gold", "heal_pct": "heal {pct}%", "luck": "{signed} Luck",
	"max_hp": "{signed} max HP", "spell_scroll": "a spell", "stat_run": "+{amount} to a stat",
	"great": "better on a high roll", "damage_pct": "lose {pct}% HP",
}


static func _preview() -> EventOutcomePreview:
	return EventOutcomePreview.new({"phrases": PHRASES})


func test_a_certain_option_lists_what_you_get() -> void:
	var o: Dictionary = {"check": null, "success": [{"type": "narrate", "text": "x"}, {"type": "heal_pct", "pct": 30}, {"type": "luck", "amount": 1}]}
	assert_str(_preview().summary(o)).is_equal("You get: heal 30%, +1 Luck.")


func test_negative_amounts_keep_their_sign() -> void:
	var o: Dictionary = {"success": [{"type": "max_hp", "amount": -20}, {"type": "stat_run", "stat": "choice", "amount": 1}]}
	assert_str(_preview().summary(o)).is_equal("You get: -20 max HP, +1 to a stat.")


func test_a_check_names_pass_and_fail() -> void:
	var o: Dictionary = {"check": {"stat": "wits", "dc": 12},
		"success": [{"type": "spell_scroll", "mode": "random"}, {"type": "great", "effects": []}],
		"failure": [{"type": "damage_pct", "pct": 10}]}
	assert_str(_preview().summary(o)).is_equal("Pass: a spell, better on a high roll. Fail: lose 10% HP.")


func test_a_check_with_no_failure_says_nothing_happens() -> void:
	var o: Dictionary = {"check": {"stat": "wits", "dc": 12}, "success": [{"type": "gold", "amount": 20}]}
	assert_str(_preview().summary(o)).is_equal("Pass: +20 gold. Fail: nothing.")


func test_act_scaled_gold_has_no_number() -> void:
	assert_str(_preview().phrase({"type": "gold", "amount": 20, "act_scaled": true})).is_equal("gold")


func test_an_option_that_only_narrates_is_silent() -> void:
	var o: Dictionary = {"success": [{"type": "narrate", "text": "You leave."}, {"type": "nothing"}]}
	assert_str(_preview().summary(o)).is_empty()


func test_switched_off_in_data_it_is_silent() -> void:
	var p := EventOutcomePreview.new({"enabled": false, "phrases": PHRASES})
	assert_str(p.summary({"success": [{"type": "gold", "amount": 5}]})).is_empty()


func test_every_shipped_option_reads_cleanly() -> void:
	var cfg: Dictionary = (_shipped("res://data/balance/onboarding.json").get("onboarding", {}) as Dictionary).get("event_outcomes", {})
	var p := EventOutcomePreview.new(cfg)
	for e: Variant in _shipped("res://data/events.json").get("events", []):
		for o: Variant in (e as Dictionary).get("options", []):
			var s: String = p.summary(o as Dictionary)
			assert_bool(s.contains("{")).override_failure_message("raw token in %s: %s" % [(e as Dictionary)["id"], s]).is_false()


static func _shipped(path: String) -> Dictionary:
	var parsed: Variant = JSON.parse_string(FileAccess.get_file_as_string(path))
	return parsed if parsed is Dictionary else {}
