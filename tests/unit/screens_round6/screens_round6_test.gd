extends GdUnitTestSuite
## Screens art round 6 (production/qa/evidence/scorecard/critics/screens-round5.md):
## plates stay on their patrons, map focus is Candle outside H4, and the
## Assist promise survives a large Text size.


func _cfg() -> Dictionary:
	return NameTagLayout.config({"light_clear_px": 6, "light_lift_max_px": 8, "light_near_shift_px": 12, "light_min_px": 2, "light_shift_max_px": 56, "light_lift_far_px": 40})


# --- Tavern: a plate near a flame rises first, then slides at most 12 px ------

func test_plate_rises_before_it_slides() -> void:
	# A flame beside the plate's lower rows: a 5 px lift clears it.
	var flame := Rect2(100, 230, 16, 14)
	var plate := Rect2(60, 210, 40, 15)
	var off: Vector2 = NameTagLayout.light_offset(plate, [flame], _cfg())
	assert_float(off.x).is_equal(0.0)
	assert_float(off.y).is_less(0.0)
	assert_float(-off.y).is_less_equal(8.0)
	assert_bool(Rect2(plate.position + off, plate.size).grow(6.0).intersects(flame)).is_false()


func test_plate_slides_no_more_than_twelve_when_that_clears() -> void:
	var flame := Rect2(100, 200, 16, 40)
	var plate := Rect2(112, 210, 40, 15)
	var off: Vector2 = NameTagLayout.light_offset(plate, [flame], _cfg())
	assert_float(off.y).is_equal(0.0)
	assert_float(off.x).is_greater(0.0)
	assert_float(off.x).is_less_equal(12.0)


func test_plate_under_a_fire_stays_centred_on_its_patron() -> void:
	# Brenna under the forge (round 5 slid her plate 51 px onto bare wall):
	# the fire is above the plate, 2 rows clear of its bed, so it stays.
	var forge := Rect2(478, 212, 16, 16)
	var plate := Rect2(448, 231, 113, 15)
	assert_vector(NameTagLayout.light_offset(plate, [forge], _cfg())).is_equal(Vector2.ZERO)


func test_plate_beside_a_fire_still_takes_the_long_slide() -> void:
	# A hearth level with the plate's rows (Ysolde): no lift or short slide
	# clears it, and it is not above or below, so the round 5 slide holds.
	var hearth := Rect2(997, 216, 26, 29)
	var plate := Rect2(987, 226, 62, 15)
	var off: Vector2 = NameTagLayout.light_offset(plate, [hearth], _cfg())
	assert_float(off.x).is_greater(12.0)
	assert_float(off.x).is_less_equal(56.0)
	assert_bool(Rect2(plate.position + off, plate.size).grow(6.0).intersects(hearth)).is_false()


func test_plate_too_wide_to_slide_rises_over_the_flame() -> void:
	# Ysolde's plate with all four tankards, level with the hearth.
	var hearth := Rect2(997, 216, 26, 29)
	var plate := Rect2(965, 225, 110, 17)
	var off: Vector2 = NameTagLayout.light_offset(plate, [hearth], _cfg())
	assert_float(off.x).is_equal(0.0)
	assert_float(-off.y).is_less_equal(40.0)
	assert_bool(Rect2(plate.position + off, plate.size).grow(6.0).intersects(hearth)).is_false()


func test_plate_clear_of_flames_does_not_move() -> void:
	assert_vector(NameTagLayout.light_offset(Rect2(0, 200, 50, 14), [Rect2(300, 100, 20, 20)], _cfg())).is_equal(Vector2.ZERO)


func test_tavern_names_show_at_one_strength_across_the_room() -> void:
	# Every plate identical (critic round 5: dimmer names read as lit by the room).
	var ui: Dictionary = JSON.parse_string(FileAccess.get_file_as_string("res://data/balance/ui.json"))
	var cfg: Dictionary = NameTagLayout.config(ui["ui"]["tavern"]["names"])
	assert_float(NameTagLayout.distance_alpha(400.0, cfg)).is_equal(1.0)
	assert_float(NameTagLayout.distance_alpha(0.0, cfg)).is_equal(1.0)


# --- Map: focus is Candle outside a Hearthlight ring, never Gold ---------------

func test_map_focus_marks_are_candle_and_the_ring_hearthlight() -> void:
	assert_that(MapFocusMarks.RING).is_equal(UiPalette.HEARTH_4)
	assert_that(MapFocusMarks.BODY).is_equal(UiPalette.CANDLE)
	for rows: PackedStringArray in [MapFocusMarks.CORNER, MapFocusMarks.ARROW]:
		for row: String in rows:
			for i: int in row.length():
				var c: Color = MapFocusMarks.cell_colour(row[i])
				assert_bool(c.is_equal_approx(RunPalette.F5) or c.is_equal_approx(RunPalette.F6)).is_false()


func test_map_focus_marks_keep_the_old_cell_sizes() -> void:
	assert_int(MapFocusMarks.CORNER.size()).is_equal(5)
	assert_int(MapFocusMarks.CORNER[0].length()).is_equal(5)
	assert_int(MapFocusMarks.ARROW.size()).is_equal(6)
	assert_int(MapFocusMarks.ARROW[0].length()).is_equal(9)


# --- Assist: the promise is never the line dropped -----------------------------

func _text() -> Dictionary:
	return {
		"tab_note": "Every win still counts in full, for Embers and the Ledger too.",
		"tab_note_short": "Every win still counts in full.",
		"help": {
			"assist_gentle": "Turns every option below on together. Every win still counts in full.",
			"assist_damage_pct": "How hard enemy hits land on you. Lower is gentler.",
			"assist_steadying": "Steadying: every fall softens later nights by {per}%, up to {cap}% in all.",
		},
		"help_short": {"assist_damage_pct": "How hard enemy hits land on you.", "assist_steadying": "Each fall softens later nights by {per}%."},
	}


func test_large_text_keeps_the_promise_under_the_short_help() -> void:
	var l: Dictionary = AssistHelpLines.lines(_text(), "assist_damage_pct", false, 2, 20)
	assert_str(l["help"]).is_equal("How hard enemy hits land on you.")
	assert_str(l["note"]).is_equal("Every win still counts in full.")
	assert_int(l["help_rows"]).is_equal(1)


func test_roomy_well_keeps_both_lines_in_full() -> void:
	var l: Dictionary = AssistHelpLines.lines(_text(), "assist_damage_pct", true, 2, 20)
	assert_str(l["help"]).is_equal("How hard enemy hits land on you. Lower is gentler.")
	assert_str(l["note"]).is_equal("Every win still counts in full, for Embers and the Ledger too.")
	assert_int(l["help_rows"]).is_equal(2)


func test_gentle_help_already_promising_shows_no_second_promise() -> void:
	var l: Dictionary = AssistHelpLines.lines(_text(), "assist_gentle", false, 2, 20)
	assert_str(l["note"]).is_empty()
	assert_int(l["help_rows"]).is_equal(2)


func test_no_focus_shows_the_promise_as_the_help() -> void:
	var l: Dictionary = AssistHelpLines.lines(_text(), "", false, 2, 20)
	assert_str(l["help"]).is_equal("Every win still counts in full, for Embers and the Ledger too.")
	assert_str(l["note"]).is_empty()


func test_short_help_fills_its_placeholders() -> void:
	var l: Dictionary = AssistHelpLines.lines(_text(), "assist_steadying", false, 3, 20)
	assert_str(l["help"]).is_equal("Each fall softens later nights by 3%.")


func test_shipped_short_lines_fit_one_line_at_150_percent() -> void:
	# Every short help and the short promise are short enough for one line
	# of the Assist well at 150% Text (about 60 characters there).
	var a: Dictionary = JSON.parse_string(FileAccess.get_file_as_string("res://data/balance/assist.json"))
	var text: Dictionary = a["gentle_nights"]["text"] if a.has("gentle_nights") else {}
	for k: String in a.keys():
		if a[k] is Dictionary and (a[k] as Dictionary).has("text") and (a[k]["text"] as Dictionary).has("tab_note_short"):
			text = a[k]["text"]
	assert_bool(text.has("tab_note_short")).is_true()
	assert_int(str(text["tab_note_short"]).length()).is_less_equal(40)
	for k: String in (text["help_short"] as Dictionary).keys():
		if not k.begins_with("_"):
			assert_int(str(text["help_short"][k]).length()).is_less_equal(44)
