extends GdUnitTestSuite
## Screens art round 3 (production/qa/evidence/scorecard/critics/screens-round2.md):
## the rules behind the fixes, so they hold without a screenshot.


# A fixed-width measure: every character is 5 px (deterministic, no font).
func _measure(t: String) -> float:
	return float(t.length()) * 5.0


# --- Results: the Embers breakdown breaks between items only ---------------

func test_parts_fit_on_one_line_stay_whole() -> void:
	var raw: String = "Rooms 40 · Gold 7 · Tip 5"
	assert_str(ResultsLedger.wrap_parts(raw, " · ", 400.0, _measure)).is_equal(raw)


func test_parts_never_leave_a_separator_at_a_line_end() -> void:
	var raw: String = "Rooms 193 · Gold 18 · Tip 5 · Bonus 25 · Stakes 75 · Prize 100"
	# 40 characters a line.
	var out: String = ResultsLedger.wrap_parts(raw, " · ", 200.0, _measure)
	var lines: PackedStringArray = out.split("\n")
	assert_int(lines.size()).is_greater(1)
	for line: String in lines:
		assert_bool(line.begins_with("·") or line.ends_with("·") or line.begins_with(" ") or line.ends_with(" ")).is_false()
		assert_float(_measure(line)).is_less_equal(200.0)
	# Nothing lost, nothing added.
	assert_str(" · ".join(out.split("\n"))).is_equal(raw)


func test_an_item_wider_than_the_line_keeps_a_line_of_its_own() -> void:
	var out: String = ResultsLedger.wrap_parts("A · Prize 1000000 · B", " · ", 30.0, _measure)
	assert_array(Array(out.split("\n"))).is_equal(["A", "Prize 1000000", "B"])


func test_shipped_breakdown_words_use_one_separator_and_no_signs() -> void:
	var words: Dictionary = {"embers_parts": "Rooms {rooms} · Gold {gold} · Tip {tip}", "embers_bonus": " · Bonus {bonus}",
		"embers_stakes": " · Stakes {stakes}", "embers_prize": " · Prize {prize}"}
	var result: Dictionary = {"embers": 316, "embers_rooms": 193, "embers_gold": 18, "embers_tip": 5, "stakes": {"bonus_embers": 75}}
	var s: String = ResultsLedger.embers_parts(result, words)
	assert_str(s).is_equal("Rooms 193 · Gold 18 · Tip 5 · Bonus 25 · Stakes 75")
	assert_bool(s.contains("+")).is_false()


# --- Map: lane tags clear the focus bracket and the pennant ------------------

func _chamber(top: float) -> CutawayLayout.Chamber:
	var c := CutawayLayout.Chamber.new()
	c.rect = Rect2(100, top, 90, 44)
	return c


func test_a_small_tag_is_centred_on_its_pennant() -> void:
	var c: CutawayLayout.Chamber = _chamber(200.0)
	var at: Vector2 = LaneMarks.pennant_origin(c)
	var h: float = 20.0
	var top: float = LaneMarks.tag_top(at, h, c.rect.position.y)
	assert_float(top + h * 0.5).is_equal_approx(at.y + float(LaneMarks.PENNANT.y) * 0.5, 0.5)
	# Its foot stays 3 px clear of the bracket, drawn 3 px outside the chamber.
	assert_float(top + h).is_less_equal(c.rect.position.y - 3.0 - LaneMarks.BRACKET_CLEAR)


func test_a_tall_tag_at_large_text_lifts_clear_of_the_bracket() -> void:
	var c: CutawayLayout.Chamber = _chamber(200.0)
	var at: Vector2 = LaneMarks.pennant_origin(c)
	for h: float in [26.0, 30.0, 40.0]:
		var top: float = LaneMarks.tag_top(at, h, c.rect.position.y)
		assert_float(top + h).is_equal(c.rect.position.y - 3.0 - LaneMarks.BRACKET_CLEAR)


func test_tags_keep_three_px_of_rock_beside_the_pennant() -> void:
	var at := Vector2(100, 50)
	var w: float = 40.0
	# Left lane: the pennant's Ink edge ends at at.x + PENNANT.x + 1 (exclusive);
	# the tag's Ink edge starts 1 px left of its box.
	var left_gap: float = (LaneMarks.tag_x(at, w, false) - 1.0) - (at.x + float(LaneMarks.PENNANT.x) + 1.0)
	assert_float(left_gap).is_equal(3.0)
	# Right lane: the tag's Ink edge ends 1 px past its box; the pennant's starts at at.x - 1.
	var right_gap: float = (at.x - 1.0) - (LaneMarks.tag_x(at, w, true) + w + 1.0)
	assert_float(right_gap).is_equal(3.0)


# --- Key hint strip: a scene may ask for a more solid plate ------------------

func test_a_scene_band_alpha_overrides_the_default() -> void:
	var m := KeyHintModel.new({"band_alpha": 0.7, "scenes": {"run_map": {"band_alpha": 0.92}, "tavern": {}}})
	assert_float(float(m.placement(&"run_map").get("band_alpha", -1.0))).is_equal(0.92)
	assert_bool(m.placement(&"tavern").has("band_alpha")).is_false()


func test_shipped_card_pick_hints_choose_and_take() -> void:
	var ui: Dictionary = (JSON.parse_string(FileAccess.get_file_as_string("res://data/balance/ui.json")) as Dictionary)
	var kh: Dictionary = ui["balance"]["key_hints"] if ui.has("balance") else _find(ui, "key_hints")
	var texts: Array = []
	for h: Dictionary in kh["contexts"]["card_pick"]:
		texts.append(h["text"])
	assert_array(texts).is_equal(["Choose", "Take"])
	assert_float(float(kh["scenes"]["run_map"]["band_alpha"])).is_greater(float(kh["band_alpha"]))


func _find(d: Dictionary, key: String) -> Dictionary:
	for k: Variant in d:
		if str(k) == key and d[k] is Dictionary:
			return d[k]
		if d[k] is Dictionary:
			var r: Dictionary = _find(d[k], key)
			if not r.is_empty():
				return r
	return {}


# --- Tavern: world prompts show keys as keycaps ------------------------------

func test_keyboard_keys_are_keycaps_and_words_stay_words() -> void:
	for k: String in ["E", "Enter", "Space"]:
		assert_bool(InteractionPrompt.is_key_name(k)).is_true()
	for k: String in ["", "Tap", "Click"]:
		assert_bool(InteractionPrompt.is_key_name(k)).is_false()


# --- Cards: Eagle Eye's cost and the gain without it -------------------------

func test_eagle_eye_reads_glancing_blow_and_never_fumble() -> void:
	var entry: Dictionary = {"description": "Crits on 1 more face (up to 17 to 20). A natural 1 or 2 is a glancing blow.",
		"cost": "A natural 1 or 2 is a glancing blow."}
	assert_str(LevelUpPanel.gain_text(entry)).is_equal("Crits on 1 more face (up to 17 to 20).")
	var card: ChoiceCard = auto_free(ChoiceCard.new())
	card.setup("Eagle Eye", LevelUpPanel.gain_text(entry), Vector2(148, 196))
	card.set_build(str(entry["cost"]), "", Color.WHITE)
	assert_str(card.cost_text()).is_equal("Cost: a natural 1 or 2 is a glancing blow.")


func test_a_card_without_a_stat_mark_keeps_its_room() -> void:
	var card: ChoiceCard = auto_free(ChoiceCard.new())
	card.setup("Counting Board", "Every 4th attack is a guaranteed crit.", Vector2(148, 196))
	var none: Array[StringName] = []
	card.set_stats(none)
	assert_float(card.chip_height()).is_equal(0.0)
	card.reserve_chip_height(17.0)
	assert_float(card.chip_height()).is_equal(17.0)
	# Still no stat shown or spoken.
	assert_array(card.stats_shown()).is_empty()


func test_an_empty_footer_takes_no_line() -> void:
	var card: ChoiceCard = auto_free(ChoiceCard.new())
	card.setup("Skip", "Take 25 gold instead.", Vector2(88, 196))
	var with_foot: float = card.content_height(88.0)
	card.set_footer("")
	assert_float(card.content_height(88.0)).is_less(with_foot)


# --- Results: the note parchment without its mug ring ------------------------

func test_plain_parchment_mirrors_the_clean_corner() -> void:
	var sb: StyleBoxTexture = UiKit.plain_parchment(Vector4(9, 8, 9, 8))
	var img: Image = sb.texture.get_image()
	if img.is_compressed():
		img.decompress()
	var c: int = UiKit.margins(&"panel-parchment_normal").x
	var w: int = img.get_width()
	for y: int in c:
		for x: int in c:
			assert_that(img.get_pixel(w - 1 - x, y)).is_equal(img.get_pixel(x, y))
	assert_float(sb.content_margin_left).is_equal(9.0)
