extends GdUnitTestSuite
## Content gate for the shipped patron script (lane patron-writer;
## design/narrative/patron-voices.md, design/gdd/scorecard/patron-writer.md):
## the real data/dialogue files load cleanly, every line fits the dialogue
## box, keeps the house style, uses only known condition keys and guaranteed
## variables, and each patron covers every category (death reactions, bond
## scenes, banter, thread, wins, new systems). Simulated nights check that
## losing keeps paying: every patron has something new to say after each of
## the first twenty deaths, and each small thread advances one step per visit.
## Reads res://data on purpose, like tests/integration/data/game_data_valid_test.gd.

const PATRONS: Array[String] = ["mara", "brenna", "tobin", "ysolde", "pip"]
const ALL_SPEAKERS: Array[String] = ["mara", "brenna", "tobin", "ysolde", "pip", "hal"]
## The project's dialogue box rule (.claude/rules/narrative.md).
const MAX_CHARS: int = 120
## DialogueView: BOX_RECT end x 624 - TEXT_X 124 - 18 px margin, 72 px tall.
const BOX_TEXT_SIZE := Vector2(482, 72)
const LINE_SEPARATION: int = 2
const KEEPSAKES: Dictionary = {
	"mara": "maras_bar_towel", "brenna": "brennas_whetstone", "tobin": "tobins_tuning_fork",
	"ysolde": "ysoldes_bone_die", "pip": "pips_lockpick", "hal": "hals_cinder_mitt",
}
## Minimum lines per category for the five patrons (Hal joins late; see _HAL_MIN).
const MIN_COUNTS: Dictionary = {
	"death": 20, "bond": 4, "thread": 5, "about": 4, "win": 4, "sys": 4, "round": 3, "idle": 4,
}
const HAL_MIN: Dictionary = {"death": 4, "bond": 4, "about": 4, "sys": 3, "round": 2, "idle": 2}
## Killers a patron could plausibly name; every one needs at least this many patrons reacting.
const MIN_PATRONS_PER_KILLER: int = 3
const ROTATION: Array[String] = [
	"cellar_grunt", "rat_swarm", "cellar_archer", "mould_caster", "keg_hound", "tallow_moth",
	"barrel_brute", "cellar_warden", "drowned_thrall", "eel_lurker", "choir_wisp", "bilge_crab",
	"bell_ringer", "siren_matron", "drowned_choirmaster", "card_knight", "dice_imp", "chip_golem",
	"loan_shark", "croupiers_champion",
]

static var _shared_db: GameDb = null

var _db: GameDb
var _profile: ProfileData
var _flags: FlagStore
var _sel: LineSelector
var _runner: DialogueRunner


static func _load_db() -> GameDb:
	if _shared_db == null:
		var registry := EffectRegistry.new()
		Composition.register_effects(registry)
		_shared_db = GameDb.new(SchemaTable.new(), registry)
		_shared_db.load_from_dir("res://data")
	return _shared_db


func before_test() -> void:
	_db = _load_db()
	_profile = ProfileData.new()
	_flags = FlagStore.new(_profile, _db)
	var derived := DerivedFlags.new(_profile, _db)
	for head: String in DerivedFlags.HEADS:
		derived.set_provider(head, func(_k: String) -> Variant: return null)
	_flags.set_derived(derived)
	var rng := RandomNumberGenerator.new()
	rng.seed = 4242
	_sel = LineSelector.new(_db, _flags, _profile.dialogue_history, rng)
	var registry := EffectRegistry.new()
	Composition.register_effects(registry)
	_runner = DialogueRunner.new(_db, _flags, _sel, registry)


# ------------------------------------------------------------------ helpers

func _lines(speaker: String) -> Array:
	return _db.speaker(speaker).get("lines", [])


func _category(line_id: String) -> String:
	for cat: String in ["death", "bond", "thread", "about", "win", "sys", "round", "idle"]:
		if line_id.contains("_%s_" % cat) or line_id.ends_with("_" + cat):
			return cat
	if line_id.ends_with("_victory"):
		return "win"
	return ""


func _flags_in(conditions: Array, out: Array[Dictionary]) -> void:
	for c: Variant in conditions:
		if not (c is Dictionary):
			continue
		var d: Dictionary = c
		if d.has("any"):
			_flags_in(d["any"], out)
		elif d.has("all"):
			_flags_in(d["all"], out)
		elif d.has("not"):
			_flags_in([d["not"]], out)
		else:
			out.append(d)


func _talk(speaker: String) -> Array[String]:
	var ids: Array[String] = []
	var shown: Dictionary = _runner.start(speaker)
	while not shown.is_empty():
		ids.append(str(shown["line_id"]))
		shown = _runner.advance()
	return ids


func _end_run(n: int, outcome: String, killer: String, act: int) -> void:
	var run := RunData.new()
	run.run_id = n
	run.act = act
	run.tale_id = "missing_brewer"
	run.weapon_id = "shortsword"
	var rec := StoryRecorder.new(_db, _flags, _profile, null)
	_flags.add("runs_started", 1)
	rec.record_run_end(run, outcome, killer)


func _longest_name(type: StringName) -> String:
	var best: String = ""
	for e: Dictionary in _db.entries(type):
		var n: String = str(e.get("name", ""))
		if n.length() > best.length():
			best = n
	return best


# -------------------------------------------------------------------- tests

func test_shipped_dialogue_and_flags_load_without_errors_or_warnings() -> void:
	# Other lanes' files are checked by tests/integration/data; this gate is the script's own.
	var mine: Array[String] = []
	for e: DataError in _db.errors():
		if e.file.begins_with("dialogue/") or e.file == "flags.json" or e.is_error():
			mine.append(e.format())
	assert_array(mine).is_empty()
	for s: String in ALL_SPEAKERS:
		assert_bool(_lines(s).is_empty()).override_failure_message("%s has no lines" % s).is_false()


func test_every_line_keeps_the_house_style() -> void:
	for s: String in ALL_SPEAKERS + ["tobin_tales"]:
		var openers: Dictionary = {}
		for line: Dictionary in _lines(s):
			var id: String = str(line["id"])
			var text: String = str(line["text"])
			assert_bool(text.length() <= MAX_CHARS).override_failure_message(
				"%s/%s is %d characters" % [s, id, text.length()]).is_true()
			for bad: String in ["—", "–", "--"]:
				assert_bool(text.contains(bad)).override_failure_message("%s/%s has a dash" % [s, id]).is_false()
			assert_bool(text.strip_edges() == text and not text.contains("  ")).override_failure_message(
				"%s/%s has stray spaces" % [s, id]).is_true()
			if s == "tobin_tales":
				continue
			var plain: String = RegEx.create_from_string("^\\([^)]*\\)\\s*").sub(text, "")
			var words: PackedStringArray = plain.to_lower().split(" ", false)
			var key: String = " ".join(words.slice(0, 3))
			assert_bool(openers.has(key)).override_failure_message(
				"%s: %s and %s open with \"%s\"" % [s, openers.get(key, ""), id, key]).is_false()
			openers[key] = id


func test_every_line_fits_the_dialogue_box_in_every_font_style() -> void:
	var vars: Dictionary = {
		"killer_name": _longest_name(&"enemies"), "killer_a": "an " + _longest_name(&"enemies"),
		"act_name": "the Croupier's Vault", "gold_lost": "9999", "tale_name": _longest_name(&"tales"),
		"weapon_name": _longest_name(&"weapons").to_lower(), "background_name": "lapsed acolyte", "hands_won": "3",
	}
	for style: StringName in UiFonts.STYLES:
		var font: Font = UiFonts.font_for(&"body", style, 100)
		var size: int = UiFonts.size_for(&"body", style, 100)
		var line_h: float = font.get_height(size)
		for s: String in ALL_SPEAKERS:
			for line: Dictionary in _lines(s):
				var text: String = str(line["text"]).format(vars)
				var h: float = font.get_multiline_string_size(text, HORIZONTAL_ALIGNMENT_LEFT, BOX_TEXT_SIZE.x, size).y
				var rows: int = maxi(1, roundi(h / line_h))
				var need: float = rows * line_h + (rows - 1) * LINE_SEPARATION
				assert_bool(need <= BOX_TEXT_SIZE.y).override_failure_message(
					"%s/%s needs %d rows (%.0f px) in %s" % [s, line["id"], rows, need, style]).is_true()


func test_every_condition_flag_is_registered() -> void:
	for s: String in ALL_SPEAKERS + ["tobin_tales"]:
		for line: Dictionary in _lines(s):
			var conds: Array[Dictionary] = []
			_flags_in(line.get("conditions", []), conds)
			for c: Variant in line.get("choices", []):
				_flags_in((c as Dictionary).get("conditions", []), conds)
			for c: Dictionary in conds:
				assert_bool(_flags.is_registered(str(c["flag"]))).override_failure_message(
					"%s/%s reads unknown flag %s" % [s, line["id"], c["flag"]]).is_true()


func test_killer_and_gold_variables_are_guaranteed_by_a_condition() -> void:
	for s: String in ALL_SPEAKERS + ["tobin_tales"]:
		for line: Dictionary in _lines(s):
			var text: String = str(line["text"])
			var conds: Array[Dictionary] = []
			_flags_in(line.get("conditions", []), conds)
			var died: bool = false
			var gold: bool = false
			for c: Dictionary in conds:
				died = died or (c["flag"] == "last_run.result" and c["value"] == "death") or (c["flag"] == "last_run.killer")
				gold = gold or c["flag"] == "last_run.gold_lost"
			if text.contains("{killer_name}") or text.contains("{killer_a}"):
				assert_bool(died).override_failure_message("%s/%s names a killer without a death condition" % [s, line["id"]]).is_true()
			if text.contains("{gold_lost}"):
				assert_bool(gold).override_failure_message("%s/%s shows gold without a gold condition" % [s, line["id"]]).is_true()


func test_every_patron_covers_every_category() -> void:
	for s: String in ALL_SPEAKERS:
		var counts: Dictionary = {}
		for line: Dictionary in _lines(s):
			var cat: String = _category(str(line["id"]))
			if cat == "bond" and bool(line.get("chain", false)):
				continue
			counts[cat] = int(counts.get(cat, 0)) + 1
		var mins: Dictionary = HAL_MIN if s == "hal" else MIN_COUNTS
		for cat: String in mins:
			assert_int(int(counts.get(cat, 0))).override_failure_message(
				"%s has %d %s lines, wants %d" % [s, counts.get(cat, 0), cat, mins[cat]]).is_greater_equal(int(mins[cat]))


func test_every_killer_is_answered_by_several_patrons() -> void:
	var answered: Dictionary = {}
	for s: String in ALL_SPEAKERS:
		for line: Dictionary in _lines(s):
			var conds: Array[Dictionary] = []
			_flags_in(line.get("conditions", []), conds)
			for c: Dictionary in conds:
				if c["flag"] == "last_run.killer" and c["op"] == "==":
					if not answered.has(c["value"]):
						answered[c["value"]] = {}
					answered[c["value"]][s] = true
	for id: String in _db.ids(&"enemies"):
		var n: int = (answered.get(id, {}) as Dictionary).size()
		assert_int(n).override_failure_message("only %d patrons react to dying to %s" % [n, id]).is_greater_equal(MIN_PATRONS_PER_KILLER)


func test_bond_scenes_follow_the_contract() -> void:
	for s: String in ALL_SPEAKERS:
		for step: int in range(1, 5):
			var opener: Dictionary = _sel.find(s, "%s_bond_%d" % [s, step])
			assert_bool(opener.is_empty()).override_failure_message("%s lacks bond step %d" % [s, step]).is_false()
			assert_int(int(opener["priority"])).is_equal(5)
			var first: Dictionary = opener["conditions"][0]
			assert_str(str(first["flag"])).is_equal("bond." + s)
			assert_int(int(first["value"])).is_equal(step)
			var order: Dictionary = opener["conditions"][1]
			assert_str(str(order["flag"])).is_equal("bond_heard." + s)
			assert_int(int(order["value"])).is_equal(step - 1)
			var line: Dictionary = opener
			var gave: String = ""
			while line.get("next") is String:
				line = _sel.find(s, str(line["next"]))
				assert_bool(bool(line.get("chain", false))).is_true()
				assert_array(line["conditions"]).is_empty()
			for e: Dictionary in line.get("effects", []):
				if str(e["type"]) == "give_keepsake":
					gave = str(e["keepsake"])
			if step == 2:
				assert_str(gave).override_failure_message("%s step 2 hands over nothing" % s).is_equal(KEEPSAKES[s])
				assert_bool(_db.has_entry(&"keepsakes", gave)).is_true()
			else:
				assert_str(gave).is_empty()


func test_a_bond_step_plays_its_scene_before_anything_else() -> void:
	_flags.derived().set_provider("bond", func(k: String) -> Variant: return 2 if k == "ysolde" else 0)
	_flags.set_value("runs_started", 3)
	_flags.set_value("deaths_total", 3)
	assert_array(_talk("ysolde")).contains_exactly(["ysolde_bond_1", "ysolde_bond_1_b"])
	_flags.add("runs_started")
	assert_array(_talk("ysolde")).contains_exactly(["ysolde_bond_2", "ysolde_bond_2_b"])
	assert_int(_flags.get_int("bond_heard.ysolde")).is_equal(2)
	assert_bool(BondBook.new(_db, _profile).owns("ysoldes_bone_die")).is_true()


func test_pips_fourth_bond_step_counts_him_in_and_quiets_the_old_beat() -> void:
	_flags.derived().set_provider("bond", func(k: String) -> Variant: return 4 if k == "pip" else 0)
	_flags.set_value("hands_won", 1)
	_flags.set_value("pip_talks", 8)
	for step: int in range(1, 5):
		_talk("pip")
		_flags.add("runs_started")
	assert_bool(_flags.get_bool("pip_ally")).is_true()
	var ids: Array = []
	for l: Dictionary in _sel.eligible("pip"):
		ids.append(l["id"])
	assert_array(ids).not_contains(["pip_ally"])


func test_each_small_thread_advances_one_step_per_visit_in_order() -> void:
	_flags.set_value("hands_won", 2)
	_flags.set_value("brenna_brother_found", true)
	for p: String in PATRONS:
		before_test()
		_flags.set_value("hands_won", 2)
		_flags.set_value("brenna_brother_found", true)
		var heard: Array[String] = []
		for visit: int in 40:
			_flags.set_value("runs_started", visit)
			for id: String in _talk(p):
				if id.begins_with(p + "_thread_"):
					heard.append(id)
		var expected: Array[String] = []
		for n: int in range(1, heard.size() + 1):
			expected.append("%s_thread_%d" % [p, n])
		assert_int(heard.size()).override_failure_message("%s thread stalled at %s" % [p, heard]).is_greater_equal(5)
		assert_array(heard).is_equal(expected)
		assert_int(_flags.get_int("patron_thread." + p)).is_equal(heard.size())


func test_an_old_save_without_thread_flags_starts_each_thread_at_step_one() -> void:
	var old := ProfileData.new()
	old.from_dict({"flags": {"runs_started": 5, "deaths_total": 5}})
	var flags := FlagStore.new(old, _db)
	assert_int(flags.get_int("patron_thread.mara")).is_equal(0)
	var rng := RandomNumberGenerator.new()
	var sel := LineSelector.new(_db, flags, old.dialogue_history, rng)
	var ids: Array = []
	for l: Dictionary in sel.eligible("mara"):
		ids.append(l["id"])
	assert_array(ids).contains(["mara_thread_1"])
	assert_array(ids).not_contains(["mara_thread_2"])


func test_losing_keeps_paying_for_twenty_deaths() -> void:
	for p: String in PATRONS:
		_talk(p)
	for n: int in ROTATION.size():
		var killer: String = ROTATION[n]
		var act: int = int(_db.enemy(killer).get("act", 1))
		_end_run(n + 1, "death", killer, clampi(act, 1, 3))
		for p: String in PATRONS:
			var opener: String = _talk(p)[0]
			var line: Dictionary = _sel.find(p, opener)
			assert_bool(_sel.is_idle(line)).override_failure_message(
				"%s had nothing to say after death %d to %s" % [p, n + 1, killer]).is_false()


func test_every_patron_answers_the_specific_killer_at_least_once() -> void:
	_end_run(1, "death", "cellar_archer", 1)
	for p: String in PATRONS:
		var found: bool = false
		for l: Dictionary in _sel.eligible(p):
			var conds: Array[Dictionary] = []
			_flags_in(l.get("conditions", []), conds)
			for c: Dictionary in conds:
				found = found or (c["flag"] == "last_run.killer" and c["value"] == "cellar_archer")
		assert_bool(found).override_failure_message("%s ignores the archer" % p).is_true()


func test_turning_back_and_gentle_nights_get_a_kind_word_from_everyone() -> void:
	var r := RunData.new()
	r.run_id = 1
	r.act = 1
	_flags.add("runs_started")
	StoryRecorder.new(_db, _flags, _profile, null).record_run_end(r, "abandon")
	for p: String in PATRONS:
		var ids: Array = []
		for l: Dictionary in _sel.eligible(p):
			ids.append(l["id"])
		assert_array(ids).contains([p + "_abandon"])
	_flags.derived().set_provider("assist_on", func(_k: String) -> Variant: return true)
	for p: String in PATRONS:
		var ids: Array = []
		for l: Dictionary in _sel.eligible(p):
			ids.append(l["id"])
		assert_array(ids).contains([p + "_sys_gentle"])
