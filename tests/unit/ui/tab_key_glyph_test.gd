extends GdUnitTestSuite
## TabKeyGlyph: the tab keys drawn at the ends of the settings tab bar
## (polish round 3) instead of a bracketed "[Q] [E] change tab" line.


func test_pad_shows_its_glyph() -> void:
	var p: Dictionary = {"text": "LB", "glyph": "res://x.png"}
	assert_str(String(TabKeyGlyph.kind_for(p, InputService.SCHEME_GAMEPAD))).is_equal("glyph")


func test_keyboard_shows_a_key_cap() -> void:
	var p: Dictionary = {"text": "Q", "glyph": ""}
	assert_str(String(TabKeyGlyph.kind_for(p, InputService.SCHEME_KEYBOARD_MOUSE))).is_equal("cap")


func test_touch_and_unbound_show_nothing() -> void:
	assert_str(String(TabKeyGlyph.kind_for({"text": "Q", "glyph": ""}, InputService.SCHEME_TOUCH))).is_equal("none")
	assert_str(String(TabKeyGlyph.kind_for({"text": "", "glyph": ""}, InputService.SCHEME_KEYBOARD_MOUSE))).is_equal("none")
