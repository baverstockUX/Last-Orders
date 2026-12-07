extends GdUnitTestSuite
## One stat colour per stat on every screen (hud-and-menus.md rule 17, art
## bible 4.3): the run map, the node screens, the roll panel, enemy save
## telegraphs and the tavern all show the colours of UiPalette.STAT_COLOURS.

const TAVERN_PALETTE: String = "res://src/meta/tavern/tavern_palette.gd"


func _assert_agrees(tables: Dictionary) -> void:
	for owner_name: String in tables:
		var table: Dictionary = tables[owner_name]
		assert_int(table.size()).override_failure_message("%s has %d stat colours" % [owner_name, table.size()]).is_equal(UiPalette.STAT_COLOURS.size())
		for stat: StringName in StatTags.STATS:
			var want: Color = UiPalette.stat(stat)
			var got: Color = table.get(String(stat), Color.TRANSPARENT)
			assert_str(got.to_html(false)).override_failure_message("%s shows %s as #%s, UiPalette says #%s" % [owner_name, stat, got.to_html(false), want.to_html(false)]).is_equal(want.to_html(false))


func test_run_node_and_roll_screens_match_the_ui_palette() -> void:
	_assert_agrees({
		"RunPalette": RunPalette.STAT_COLOURS,
		"NodeUiKit": NodeUiKit.STAT_COLOURS,
		"RollPanel": RollPanel.STAT_TEXT,
	})


func test_string_and_string_name_keys_both_find_the_colour() -> void:
	for stat: StringName in StatTags.STATS:
		assert_object(RunPalette.STAT_COLOURS.get(String(stat))).is_equal(UiPalette.stat(stat))
		assert_object(NodeUiKit.STAT_COLOURS.get(String(stat))).is_equal(UiPalette.stat(stat))
		assert_object(RunPalette.STAT_COLOURS.get(stat)).is_equal(UiPalette.stat(stat))


func test_enemy_save_telegraphs_use_the_same_colours() -> void:
	var enemy_palette: Script = load("res://src/gameplay/enemies/visuals/enemy_palette.gd") as Script
	for stat: StringName in StatTags.STATS:
		var got: Color = enemy_palette.call(&"stat_color", stat)
		assert_object(got).is_equal(UiPalette.stat(stat))


## Kept last and on its own: the tavern's table lives in a file with its own
## owner, so this one names that file when it drifts.
func test_tavern_matches_the_ui_palette() -> void:
	var tavern: Script = load(TAVERN_PALETTE) as Script
	_assert_agrees({"TavernPalette": tavern.get_script_constant_map()["STAT_COLOURS"]})
