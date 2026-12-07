extends GdUnitTestSuite
## Tavern panels pick a theme variation by nominal size (decision 1: no
## font size overrides), so the font switch reaches every line.


func test_sizes_map_to_variations() -> void:
	assert_str(String(TavernPanel.label_variation(10))).is_equal("LabelMicro")
	assert_str(String(TavernPanel.label_variation(11))).is_equal("LabelMicro")
	assert_str(String(TavernPanel.label_variation(12))).is_equal("LabelBody")
	assert_str(String(TavernPanel.label_variation(16))).is_equal("LabelHeading")
	assert_str(String(TavernPanel.label_variation(28))).is_equal("LabelTitle")


func test_label_sets_no_font_size_override() -> void:
	var l: Label = auto_free(TavernPanel.label("Brenna's Forge", 16, UiPalette.CANDLE))
	assert_bool(l.has_theme_font_size_override(&"font_size")).is_false()
	assert_str(String(l.theme_type_variation)).is_equal("LabelHeading")


func test_node_labels_use_role_variations() -> void:
	assert_str(String(NodeUiKit.role_variation(&"micro"))).is_equal("LabelMicro")
	assert_str(String(NodeUiKit.role_variation(&"heading"))).is_equal("LabelHeading")
	assert_str(String(NodeUiKit.role_variation(&"unknown"))).is_equal("LabelBody")
	var l: Label = auto_free(NodeUiKit.label("Treasure", NodeUiKit.STRAW, &"heading"))
	assert_bool(l.has_theme_font_size_override(&"font_size")).is_false()
