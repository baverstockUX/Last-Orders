extends GdUnitTestSuite
## OnboardingModel: which first-night tip is due, once each, only in the
## first nights or after the player switched tips back on, and the spell
## reminder (hud-and-menus.md rule 16). The last test checks the shipped
## tips in data/balance/onboarding.json.

const ONBOARDING_PATH: String = "res://data/balance/onboarding.json"
const HOW_TO_PLAY_PATH: String = "res://data/balance/how_to_play.json"
const CONTROLS_PATH: String = "res://data/controls.json"
## Most paused cards a new player can meet, and the longest line on one.
const MAX_TIPS: int = 8
const MAX_LINE_CHARS: int = 60
## Every trigger the game fires (TipOverlay, tavern panels, level-up, rooms).
const TRIGGERS: Array[String] = [
	"scene:tavern", "scene:run_map", "scene:event", "scene:merchant", "scene:hearth", "scene:treasure",
	"node:fight", "node:elite", "node:boss", "panel:background", "panel:tales", "panel:fortune",
	"panel:forge", "panel:pip", "choice:perk", "choice:training", "choice:boss_relic",
	"tavern:after_death", "spell:learned",
	"tray:extreme",  # [lane:dice-tray] DiceTrayHud.TIP_TRIGGER
]


static func _cfg() -> Dictionary:
	return {
		"max_runs": 2,
		"default_delay_s": 0.5,
		"tips": [
			{"id": "map", "trigger": "scene:run_map", "title": "Map", "text": "Go down.", "delay_s": 3.0},
			{"id": "fight", "trigger": "node:fight", "title": "Fight", "text": "Hit."},
			{"id": "spell", "trigger": "spell:learned", "title": "New spell: {spell}", "text": "{spell_what}"},
			{"trigger": "node:fight", "title": "No id"},
		],
		"spell_what": {"firebolt": "Fire."},
		"spell_reminder": {"enabled": true, "text": "Press {cast} to cast {spell}"},
	}


func test_a_tip_is_due_until_seen() -> void:
	var m := OnboardingModel.new(_cfg(), {})
	var due: Array[Dictionary] = m.due("node:fight")
	assert_int(due.size()).is_equal(1)
	m.mark_seen(str(due[0]["key"]))
	assert_array(m.due("node:fight")).is_empty()


func test_entries_without_an_id_are_skipped() -> void:
	var m := OnboardingModel.new(_cfg(), {})
	assert_str(str(m.due("node:fight")[0]["id"])).is_equal("fight")


func test_delay_comes_from_the_tip_or_the_default() -> void:
	var m := OnboardingModel.new(_cfg(), {})
	assert_float(float(m.due("scene:run_map")[0]["delay_s"])).is_equal(3.0)
	assert_float(float(m.due("node:fight")[0]["delay_s"])).is_equal(0.5)


func test_tips_only_run_in_the_first_nights() -> void:
	var m := OnboardingModel.new(_cfg(), {})
	assert_bool(m.active(true, 0)).is_true()
	assert_bool(m.active(true, 2)).is_true()
	assert_bool(m.active(true, 3)).is_false()


func test_the_setting_turns_tips_off() -> void:
	var m := OnboardingModel.new(_cfg(), {})
	assert_bool(m.active(false, 0)).is_false()


func test_replay_clears_seen_and_lifts_the_night_limit() -> void:
	var record: Dictionary = {}
	var m := OnboardingModel.new(_cfg(), record)
	m.mark_seen("fight")
	m.replay()
	assert_bool(m.active(true, 9)).is_true()
	assert_int(m.due("node:fight").size()).is_equal(1)
	# The profile's own dictionary is the one edited.
	assert_bool(bool(record["replay"])).is_true()


func test_a_suffix_makes_a_tip_once_per_thing() -> void:
	var m := OnboardingModel.new(_cfg(), {})
	var fire: Array[Dictionary] = m.due("spell:learned", "firebolt")
	m.mark_seen(str(fire[0]["key"]))
	assert_array(m.due("spell:learned", "firebolt")).is_empty()
	assert_int(m.due("spell:learned", "ward").size()).is_equal(1)


func test_spell_reminder_until_the_first_cast() -> void:
	var m := OnboardingModel.new(_cfg(), {})
	assert_bool(m.wants_spell_reminder("")).is_false()
	assert_bool(m.wants_spell_reminder("firebolt")).is_true()
	m.mark_cast("firebolt")
	assert_bool(m.wants_spell_reminder("firebolt")).is_false()
	assert_bool(m.wants_spell_reminder("ward")).is_true()


func test_spell_vars_name_the_spell() -> void:
	var m := OnboardingModel.new(_cfg(), {})
	var v: Dictionary = m.spell_vars({"id": "firebolt", "name": "Firebolt", "mana_cost": 25})
	assert_str(OnboardingModel.fill("{spell}: {spell_what} {spell_cost} mana", v)).is_equal("Firebolt: Fire. 25 mana")


func test_fill_leaves_input_tokens_alone() -> void:
	assert_str(OnboardingModel.fill("Press {cast} for {spell}", {"spell": "Ward"})).is_equal("Press {cast} for Ward")


func test_shipped_tips_use_real_triggers_and_inputs() -> void:
	var cfg: Dictionary = _shipped(ONBOARDING_PATH).get("onboarding", {})
	var words := HowToPlayModel.new(_shipped(HOW_TO_PLAY_PATH).get("how_to_play", {}))
	var actions: Array = []
	for a: Variant in _shipped(CONTROLS_PATH).get("actions", []):
		actions.append(str((a as Dictionary).get("id", "")))
	var named: Array = ["spell", "spell_what", "spell_cost"]
	var re := RegEx.create_from_string("\\{([a-z_]+)\\}")
	var ids: Array = []
	for t: Variant in cfg.get("tips", []):
		var tip: Dictionary = t
		var id: String = str(tip.get("id", ""))
		assert_bool(ids.has(id)).override_failure_message("duplicate tip %s" % id).is_false()
		ids.append(id)
		assert_bool(TRIGGERS.has(str(tip.get("trigger", "")))).override_failure_message("unknown trigger in %s" % id).is_true()
		for field: String in ["title", "text"]:
			for hit: RegExMatch in re.search_all(str(tip.get(field, ""))):
				var tok: String = hit.get_string(1)
				var ok: bool = named.has(tok) or actions.has(tok) or str(words.row_for_action(tok).get("id", "")) == tok
				assert_bool(ok).override_failure_message("unknown token {%s} in %s" % [tok, id]).is_true()
	for spell: Variant in _shipped("res://data/spells.json").get("spells", []):
		var sid: String = str((spell as Dictionary).get("id", ""))
		assert_bool((cfg.get("spell_what", {}) as Dictionary).has(sid)).override_failure_message("no spell_what for %s" % sid).is_true()


## Polish B item 7.1: moving, jumping, attacking, dashing and casting are
## taught in play by the teaching room, so no paused card repeats them, and
## what is left (the d20 and checks, Luck, Embers) is two short lines.
func test_shipped_tips_are_two_short_lines_and_leave_the_moves_to_the_room() -> void:
	var cfg: Dictionary = _shipped(ONBOARDING_PATH).get("onboarding", {})
	var tips: Array = cfg.get("tips", [])
	assert_int(tips.size()).is_less_equal(MAX_TIPS)
	var all_text: String = ""
	for t: Variant in tips:
		var tip: Dictionary = t
		var lines: PackedStringArray = str(tip.get("text", "")).split("\n")
		assert_int(lines.size()).override_failure_message("%s has more than two lines" % str(tip["id"])).is_less_equal(2)
		for line: String in lines:
			assert_int(line.length()).override_failure_message("%s: line too long: %s" % [str(tip["id"]), line]).is_less_equal(MAX_LINE_CHARS)
		assert_bool(str(tip["text"]).contains("\u2014") or str(tip["text"]).contains("--")).is_false()
		all_text += " " + str(tip.get("title", "")) + " " + str(tip["text"])
	for token: String in ["{move}", "{jump}", "{attack}", "{heavy}", "{dash}", "{cast}"]:
		assert_bool(all_text.contains(token)).override_failure_message("a paused tip still teaches %s" % token).is_false()
	for idea: String in ["d20", "Luck", "Embers", "check"]:
		assert_bool(all_text.contains(idea)).override_failure_message("no tip explains %s" % idea).is_true()


static func _shipped(path: String) -> Dictionary:
	var parsed: Variant = JSON.parse_string(FileAccess.get_file_as_string(path))
	return parsed if parsed is Dictionary else {}
