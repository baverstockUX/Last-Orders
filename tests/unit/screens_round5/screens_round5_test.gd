extends GdUnitTestSuite
## Screens art round 5 (production/qa/evidence/scorecard/critics/screens-round4.md):
## the rules behind the fixes, so they hold without a screenshot.

const RunResultsScript = preload("res://src/run/results/run_results.gd")


# --- Results: the "New" badge never covers the button's words -----------------

func test_news_badge_ends_clear_of_the_centred_words() -> void:
	var text_w: float = 118.0
	var tag := Vector2(40, 15)
	var clear: float = 10.0
	var tw: float = RunResultsScript.news_button_w(text_w, tag.x, clear)
	var x0: float = 100.0
	var at: Vector2 = RunResultsScript.news_tag_position(x0, 300.0, tw, 30.0, tag)
	var words_right: float = x0 + tw * 0.5 + text_w * 0.5
	assert_float(at.x - words_right).is_greater_equal(clear)
	# Inside the button's right end, centred on its rows.
	assert_float(x0 + tw - (at.x + tag.x)).is_equal(RunResultsScript.NEWS_INSET_PX)
	assert_float(at.y).is_greater_equal(300.0)
	assert_float(at.y + tag.y).is_less_equal(330.0)


# --- Results: the key hint strip's band grows with the Text size ---------------

func test_hint_band_grows_with_text_size() -> void:
	var rl: Dictionary = {"hint_band_px": 23, "hint_band_step_px": 3}
	assert_float(RunResultsScript.hint_band(rl, 100)).is_equal(23.0)
	assert_float(RunResultsScript.hint_band(rl, 150)).is_equal(26.0)
	assert_float(RunResultsScript.hint_band(rl, 125)).is_equal(25.0)


# --- Results: what big text gives up, seed first and Gold in hand last ---------

func test_compact_plan_drops_the_seed_before_any_row_and_gold_last() -> void:
	var plan: Array[String] = RunResultsScript.compact_plan(["relics", "rooms", "level", "bosses", "gold"], 1)
	assert_str(plan[0]).is_equal("tight")
	assert_str(plan[1]).is_equal("seed")
	assert_int(plan.find("seed")).is_less(plan.find("row:relics"))
	assert_int(plan.find("parts")).is_less(plan.find("row:relics"))
	assert_int(plan.find("sub")).is_greater(plan.find("row:relics"))
	assert_str(plan[plan.size() - 1]).is_equal("row:gold")


func test_shipped_compact_drop_keeps_gold_last() -> void:
	var layout: Dictionary = GameData.db.balance_value("ui", "results.layout", {}) if GameData.db.balance_value("ui", "results.layout", {}) is Dictionary else {}
	var drop: Array = layout.get("compact_drop", [])
	if drop.is_empty():
		return
	assert_str(str(drop[drop.size() - 1])).is_equal("gold")


func test_trim_top_drops_the_empty_rows_over_a_portrait() -> void:
	var img := Image.create_empty(8, 10, false, Image.FORMAT_RGBA8)
	img.fill(Color(0, 0, 0, 0))
	img.fill_rect(Rect2i(1, 3, 6, 7), Color.WHITE)
	var tex: Texture2D = ImageTexture.create_from_image(img)
	var out: Texture2D = RunResultsScript.trim_top(tex)
	assert_float(out.get_size().y).is_equal(7.0)
	assert_float(out.get_size().x).is_equal(8.0)
	# A texture painted to its top row comes back as it is.
	img.fill(Color.WHITE)
	var full: Texture2D = ImageTexture.create_from_image(img)
	assert_object(RunResultsScript.trim_top(full)).is_same(full)
	assert_object(RunResultsScript.trim_top(null)).is_null()


# --- Recap: a boss taller than every scale step still fits whole ---------------

func test_fit_scale_shrinks_a_boss_below_the_last_step() -> void:
	var room := Vector2(78, 70)
	var k: float = ResultsRecapCard.fit_scale(Vector2(112, 192), room, [2, 1, 0.75, 0.5])
	assert_float(112.0 * k).is_less_equal(room.x)
	assert_float(192.0 * k).is_less_equal(room.y)
	assert_float(k).is_greater(0.0)
	# Whole eighths only.
	assert_float(fmod(k * 8.0, 1.0)).is_equal(0.0)


func test_fit_scale_keeps_the_largest_step_that_fits() -> void:
	assert_float(ResultsRecapCard.fit_scale(Vector2(30, 30), Vector2(78, 70), [2, 1, 0.5])).is_equal(2.0)
	assert_float(ResultsRecapCard.fit_scale(Vector2(60, 60), Vector2(78, 70), [2, 1, 0.5])).is_equal(1.0)


# --- Tavern: no plate under a flame -------------------------------------------

func test_candle_stands_beside_the_plate_clear_of_it() -> void:
	var plate := Rect2(200, 100, 60, 14)
	var gap: float = 4.0
	var c: Vector2 = NameTagLayout.candle_beside(plate, gap, PatronView.CANDLE_GLOW_R)
	# The glow ends gap px left of the plate; the flame is never over it.
	assert_float(plate.position.x - (c.x + PatronView.CANDLE_GLOW_R)).is_greater_equal(gap)
	assert_float(c.y).is_between(plate.position.y, plate.end.y)
	assert_float(NameTagLayout.candle_slot(gap, PatronView.CANDLE_GLOW_R)).is_greater_equal(plate.position.x - (c.x - PatronView.CANDLE_GLOW_R))


func test_plate_slides_off_a_flame_above_it() -> void:
	var flame := Rect2(477, 212, 18, 16)
	var plate := Rect2(485, 231, 96, 14)
	var dx: float = NameTagLayout.light_shift(plate, [flame], 6.0, 40.0)
	assert_bool(Rect2(plate.position + Vector2(dx, 0), plate.size).grow(6.0).intersects(flame)).is_false()
	assert_float(absf(dx)).is_less_equal(40.0)


func test_plate_stays_when_the_slide_would_be_too_long() -> void:
	var flame := Rect2(357, 216, 26, 29)
	var plate := Rect2(300, 246, 120, 14)
	assert_float(NameTagLayout.light_shift(plate, [flame], 6.0, 20.0)).is_equal(0.0)


func test_plate_far_from_flames_does_not_move() -> void:
	assert_float(NameTagLayout.light_shift(Rect2(0, 200, 50, 14), [Rect2(300, 100, 20, 20)], 6.0, 40.0)).is_equal(0.0)


func test_tavern_flame_boxes_stand_on_their_fires() -> void:
	var boxes: Array[Rect2] = TavernView.flame_boxes()
	assert_int(boxes.size()).is_equal(TavernView.FIRES.size())
	for i: int in boxes.size():
		var base: Vector2 = TavernView.FIRES[i]["pos"]
		assert_bool(boxes[i].grow(0.5).has_point(base)).is_true()


# --- Bond scenes: the "..." bubble hides with its speaker -------------------------

func test_speaker_behind_the_dialogue_box_is_covered() -> void:
	var box: Array[Rect2] = [Rect2(16, 236, 608, 104)]
	var origin := Vector2(700, 0)
	# Head behind the box (room x 1026 is screen x 326).
	assert_bool(TavernBubbles.speaker_covered(Vector2(1026, 250), box, origin)).is_true()
	# Head above the box's top edge, in the open room.
	assert_bool(TavernBubbles.speaker_covered(Vector2(1026, 180), box, origin)).is_false()
	# Beside the box.
	assert_bool(TavernBubbles.speaker_covered(Vector2(690, 250), box, origin)).is_false()
	# No box, nothing covered.
	var none: Array[Rect2] = []
	assert_bool(TavernBubbles.speaker_covered(Vector2(1026, 250), none, origin)).is_false()


# --- One display name per character ------------------------------------------------

func test_dialogue_box_names_match_the_name_plates() -> void:
	var ysolde: String = _speaker_name("ysolde")
	var tobin: String = _speaker_name("tobin")
	assert_bool(ysolde == "Ysolde").override_failure_message("ysolde name %s (%s)" % [ysolde, ysolde.to_utf8_buffer()]).is_true()
	assert_bool(tobin == "Tobin").override_failure_message("tobin name %s (%s)" % [tobin, tobin.to_utf8_buffer()]).is_true()
	for st: Dictionary in TavernView.STATIONS:
		if st.has("name"):
			assert_str(str(st["name"])).not_contains("Old ")
			assert_str(str(st["name"])).not_contains("Sister ")


# The dialogue box's name for [param id], from its shipped dialogue file.
func _speaker_name(id: String) -> String:
	var data: Variant = JSON.parse_string(FileAccess.get_file_as_string("res://data/dialogue/%s.json" % id))
	if not (data is Dictionary):
		return ""
	for d: Variant in (data as Dictionary).get("dialogue", []):
		if d is Dictionary and str((d as Dictionary).get("speaker_id", "")) == id:
			return str((d as Dictionary).get("name", ""))
	return ""
