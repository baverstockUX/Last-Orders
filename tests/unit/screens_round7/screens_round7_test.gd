extends GdUnitTestSuite
## Screens art round 7 (production/qa/evidence/scorecard/critics/screens-round6.md):
## focused labels are never Spark, hostile recap text is Ember red lifted
## to Flame by the readable ramp, "Last hits" trims to fit, and a talk
## lowers the tavern camera so the hearth clears the dialogue box.

const THEME_PATH: String = "res://assets/ui/theme.tres"


# --- Focus: Spark is never a focus colour (art bible 7) -----------------------

func test_button_text_has_no_spark_in_hover_or_focus() -> void:
	for style: StringName in UiThemeBuilder.BUTTON_TEXT:
		var c: Array = UiThemeBuilder.BUTTON_TEXT[style]
		assert_bool(c[1] == UiPalette.SPARK).override_failure_message("%s hover is Spark" % style).is_false()
		assert_bool(c[3] == UiPalette.SPARK).override_failure_message("%s focus is Spark" % style).is_false()


func test_baked_theme_has_no_spark_focus_label() -> void:
	var theme: Theme = load(THEME_PATH) as Theme
	for type_name: StringName in [&"Button", &"ButtonSmall", &"ButtonDanger", &"OptionButton", &"CheckButton", &"CheckBox"]:
		for slot: StringName in [&"font_focus_color", &"font_hover_color"]:
			if theme.has_color(slot, type_name):
				assert_bool(theme.get_color(slot, type_name).is_equal_approx(UiPalette.SPARK)).override_failure_message("%s %s is Spark" % [type_name, slot]).is_false()


func test_focused_plank_label_is_candle_and_passes_aa_on_the_hover_face() -> void:
	var focus: Color = UiThemeBuilder.BUTTON_TEXT[&"btn"][3]
	assert_object(focus).is_equal(UiPalette.CANDLE)
	assert_float(UiPalette.contrast_ratio(focus, UiPalette.OAK)).is_greater_equal(UiPalette.AA_BODY)


func test_fallback_node_theme_focus_is_not_spark() -> void:
	var t: Theme = NodeUiKit.fallback_theme()
	assert_bool(t.get_color(&"font_focus_color", &"Button") == UiPalette.SPARK).is_false()
	assert_bool(t.get_color(&"font_hover_color", &"Button") == UiPalette.SPARK).is_false()


# --- Hostile text on a dark panel (art bible 4.3 amendment) -------------------

func test_hostile_text_on_soot_is_ember_lifted_to_flame() -> void:
	var c: Color = UiPalette.semantic_text(&"hostile", UiKit.surface(&"oak"))
	assert_object(c).is_equal(UiPalette.FLAME)
	assert_float(UiPalette.contrast_ratio(c, UiPalette.SOOT)).is_greater_equal(UiPalette.AA_BODY)
	# Ember red itself is too dim for words there.
	assert_float(UiPalette.contrast_ratio(UiPalette.EMBER_RED, UiPalette.SOOT)).is_less(UiPalette.AA_BODY)


# --- "Last hits" trims its oldest hits to fit ----------------------------------

func _strip(hits: int, num_w: float) -> HBoxContainer:
	var strip := HBoxContainer.new()
	strip.add_theme_constant_override(&"separation", 0)
	var cap := Control.new()
	cap.custom_minimum_size = Vector2(40, 8)
	strip.add_child(cap)
	for i: int in hits:
		if i > 0:
			var dot := Control.new()
			dot.custom_minimum_size = Vector2(4, 8)
			dot.set_meta(&"dot", true)
			strip.add_child(dot)
		var n := Control.new()
		n.custom_minimum_size = Vector2(num_w, 8)
		n.name = "hit%d" % i
		strip.add_child(n)
	add_child(strip)  # in the tree, as on the card, so sizes refresh
	return auto_free(strip)


func test_timeline_drops_the_oldest_hit_to_fit() -> void:
	# 40 + 5 x 10 + 4 x 4 = 106 px; 95 fits after one hit and its dot go.
	var s: HBoxContainer = _strip(5, 10.0)
	assert_int(ResultsRecapCard.trim_timeline(s, 95.0, 4)).is_equal(1)
	assert_bool((s.get_node("hit0") as Control).visible).is_false()
	assert_bool((s.get_node("hit4") as Control).visible).is_true()
	assert_float(s.get_combined_minimum_size().x).is_less_equal(95.0)


func test_timeline_keeps_its_minimum_and_the_killing_hit() -> void:
	var s: HBoxContainer = _strip(5, 10.0)
	assert_int(ResultsRecapCard.trim_timeline(s, 10.0, 4)).is_equal(1)
	assert_bool((s.get_node("hit4") as Control).visible).is_true()


func test_timeline_that_fits_is_left_alone() -> void:
	var s: HBoxContainer = _strip(5, 10.0)
	assert_int(ResultsRecapCard.trim_timeline(s, 200.0, 4)).is_equal(0)


# --- Talk camera ---------------------------------------------------------------

func test_talk_camera_eases_down_and_back_in_whole_pixels() -> void:
	var y: float = 0.0
	for i: int in 60:
		y = TalkCamera.step(y, true, 1.0 / 60.0)
	assert_float(y).is_equal(TalkCamera.DROP_PX)
	for i: int in 60:
		y = TalkCamera.step(y, false, 1.0 / 60.0)
	assert_float(y).is_equal(0.0)


func test_talk_camera_drop_stays_under_the_letterbox_bar() -> void:
	# The rows that come in at the top sit under the top bar, so no edge of
	# the room ever shows.
	assert_float(TalkCamera.DROP_PX).is_less_equal(DialogueView.BAR_PX)
	assert_float(TalkCamera.DROP_PX).is_greater(0.0)


func test_speaker_with_only_a_hood_tip_over_the_box_is_covered() -> void:
	var box: Array[Rect2] = [Rect2(16, 234, 608, 106)]
	var origin := Vector2(640, 16)
	# Anchor 8 rows above the box's top (room 242 is screen 226): a hood tip.
	assert_bool(TavernBubbles.speaker_covered(Vector2(1025, 242), box, origin)).is_true()
	# A whole head clear of the box still shows its bubble.
	assert_bool(TavernBubbles.speaker_covered(Vector2(1025, 193), box, origin)).is_false()
