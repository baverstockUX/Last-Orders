extends GdUnitTestSuite
## Screens art round 8 (production/qa/evidence/scorecard/critics/screens-round7.md):
## hostile, failure and price text never walks into the crit colours, the
## keepsake price reads on Soot, Embers totals are Flame, and the tavern
## button's words centre in the space left of its "New" badge.

const RunResultsScript = preload("res://src/run/results/run_results.gd")
const RED_KEYS: Array[StringName] = [&"hostile", &"failure", &"damage_taken"]


# --- Art bible 4.3 amendment: the walk stops at Flame -------------------------

func test_hostile_text_on_umbra_is_never_gold() -> void:
	for key: StringName in RED_KEYS:
		for safe: bool in [false, true]:
			var c: Color = UiPalette.semantic_text(key, UiPalette.UMBRA, safe)
			assert_bool(c == UiPalette.GOLD or c == UiPalette.SPARK).override_failure_message("%s on Umbra is a crit colour" % key).is_false()
			assert_object(c).is_equal(UiPalette.FLAME)
			# Flame on Umbra passes AA for large text only (the bible says so).
			assert_float(UiPalette.contrast_ratio(c, UiPalette.UMBRA)).is_greater_equal(UiPalette.AA_LARGE)


func test_red_text_on_soot_and_ink_is_flame_and_passes_aa_body() -> void:
	for bg: Color in [UiPalette.SOOT, UiPalette.INK]:
		for key: StringName in RED_KEYS:
			var c: Color = UiPalette.semantic_text(key, bg)
			assert_object(c).is_equal(UiPalette.FLAME)
			assert_float(UiPalette.contrast_ratio(c, bg)).is_greater_equal(UiPalette.AA_BODY)


func test_red_text_on_parchment_still_walks_darker() -> void:
	var c: Color = UiPalette.semantic_text(&"failure", UiPalette.STRAW)
	assert_bool(c == UiPalette.FLAME or c == UiPalette.GOLD).is_false()
	assert_float(UiPalette.contrast_ratio(c, UiPalette.STRAW)).is_greater_equal(UiPalette.AA_BODY)


func test_crit_text_is_not_capped() -> void:
	assert_object(UiPalette.semantic_text(&"crit", UiPalette.UMBRA)).is_equal(UiPalette.GOLD)


# --- Keepsake "Cost:" line is Flame on the Soot panel --------------------------

func test_keepsake_cost_colour_is_flame_on_the_panel() -> void:
	var src: String = FileAccess.get_file_as_string("res://src/meta/tavern/panels/keepsake_panel.gd")
	assert_bool(src.contains("para(\"\", col_w, 12, P.F3)")).is_false()
	assert_bool(src.contains("semantic_text(&\"hostile\", P.N2)")).is_true()
	var c: Color = UiPalette.semantic_text(&"hostile", TavernPalette.N2)
	assert_float(UiPalette.contrast_ratio(c, TavernPalette.N2)).is_greater_equal(UiPalette.AA_BODY)


# --- Results: the tavern words centre left of the "New" badge ------------------

func test_news_label_margin_centres_words_between_frame_and_badge() -> void:
	var left: float = 6.0
	var tag_w: float = 40.0
	var tw: float = 200.0
	var x0: float = 100.0
	var text_w: float = 118.0
	var right: float = RunResultsScript.news_label_margin_right(left, tag_w)
	var at: Vector2 = RunResultsScript.news_tag_position(x0, 300.0, tw, 30.0, Vector2(tag_w, 15))
	var words_x: float = x0 + left + (tw - left - right - text_w) * 0.5
	# Same gap from the left frame edge as from the badge.
	assert_float((words_x - x0) - ((at.x) - (words_x + text_w))).is_equal_approx(0.0, 0.01)
