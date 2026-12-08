extends GdUnitTestSuite
## Screens art round 9 (production/qa/evidence/scorecard/critics/screens-round8.md):
## one Embers text colour, Flame, on every Embers amount (tavern HUD, House
## Stakes header, Bonds purse, results total, map and room HUD), never Gold or
## Candle; and the "New" badge clears the tavern button's inner rim.

const RunResultsScript = preload("res://src/run/results/run_results.gd")


func test_embers_token_is_flame() -> void:
	assert_object(UiPalette.EMBERS_TEXT).is_equal(UiPalette.FLAME)


func test_embers_large_on_umbra_is_flame_and_passes_aa_large() -> void:
	var c: Color = UiPalette.embers_text(UiPalette.UMBRA)
	assert_object(c).is_equal(UiPalette.FLAME)
	assert_float(UiPalette.contrast_ratio(c, UiPalette.UMBRA)).is_greater_equal(UiPalette.AA_LARGE)


func test_embers_body_on_soot_is_flame_and_passes_aa_body() -> void:
	var c: Color = UiPalette.embers_text(UiPalette.SOOT, false)
	assert_object(c).is_equal(UiPalette.FLAME)
	assert_float(UiPalette.contrast_ratio(c, UiPalette.SOOT)).is_greater_equal(UiPalette.AA_BODY)


func test_embers_never_walk_into_crit_colours() -> void:
	for bg: Color in [UiPalette.INK, UiPalette.SOOT, UiPalette.UMBRA, UiPalette.DUSK, UiPalette.OAK]:
		for large: bool in [true, false]:
			var c: Color = UiPalette.embers_text(bg, large)
			assert_bool(c == UiPalette.GOLD or c == UiPalette.SPARK).override_failure_message("Embers on %s is a crit colour" % bg.to_html(false)).is_false()


func test_embers_sites_use_the_token() -> void:
	var sites: Dictionary = {
		"res://src/meta/tavern/tavern_hud.gd": "UiPalette.embers_text(on_inset)",
		"res://src/meta/tavern/panels/stakes_panel.gd": "_mult_value = label(\"\", 16, UiPalette.embers_text(",
		"res://src/meta/tavern/panels/bond_panel.gd": "_embers = label(\"\", 11, UiPalette.embers_text(P.N2, false))",
		"res://src/run/results/run_results.gd": "UiPalette.embers_text(UiKit.surface(&\"inset\"))",
		"res://src/run/map/run_map.gd": "UiPalette.EMBERS_TEXT",
		"res://src/ui/hud/hud.gd": "UiPalette.EMBERS_TEXT",
	}
	for path: String in sites:
		var src: String = FileAccess.get_file_as_string(path)
		assert_bool(src.contains(sites[path])).override_failure_message("%s does not use the Embers token" % path).is_true()


func test_tavern_hud_embers_are_large_text() -> void:
	var src: String = FileAccess.get_file_as_string("res://src/meta/tavern/tavern_hud.gd")
	assert_bool(src.contains("_embers = _label(\"0\", &\"LabelNumber\"")).is_true()


func test_news_badge_clears_the_rim() -> void:
	# The kit button's rim is 2 px; the badge keeps at least 2 px of fill past it.
	assert_float(RunResultsScript.NEWS_INSET_PX).is_greater_equal(4.0 + 3.0)
