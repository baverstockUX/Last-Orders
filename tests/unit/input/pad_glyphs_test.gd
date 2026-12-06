extends GdUnitTestSuite
## PadGlyphs: the glyph family comes from what desktop (SDL) and each browser
## report for a pad, and every glyph path names a file that exists.

# Names as the platforms report them (input-and-controls.md rule 8).
const CHROME_DUALSENSE: String = "DualSense Wireless Controller (STANDARD GAMEPAD Vendor: 054c Product: 0ce6)"
const CHROME_DS4_PLAIN: String = "Wireless Controller (STANDARD GAMEPAD Vendor: 054c Product: 09cc)"
const CHROME_XBOX: String = "Xbox Wireless Controller (STANDARD GAMEPAD Vendor: 045e Product: 0b13)"
const CHROME_SWITCH: String = "Pro Controller (STANDARD GAMEPAD Vendor: 057e Product: 2009)"
const FIREFOX_DS4: String = "054c-09cc-Wireless Controller"
const SAFARI_HID_SWITCH: String = "57e-2009-Pro Controller"
const SAFARI_GC_DUALSENSE: String = "DualSense Wireless Controller Extended Gamepad"
const SAFARI_GC_XBOX: String = "Xbox Wireless Controller Extended Gamepad"
const SAFARI_GC_JOYCON: String = "Joy-Con (L/R) Extended Gamepad"
const SDL_PS5: String = "PS5 Controller"
const SDL_SWITCH: String = "Nintendo Switch Pro Controller"
const SDL_XBOX: String = "Xbox Series X Controller"
const UNKNOWN: String = "8BitDo Ultimate (STANDARD GAMEPAD Vendor: 2dc8 Product: 3106)"


func test_chromium_names_pick_by_vendor() -> void:
	assert_str(String(PadGlyphs.family_for(CHROME_DUALSENSE, "standard"))).is_equal("playstation")
	assert_str(String(PadGlyphs.family_for(CHROME_DS4_PLAIN, "standard"))).is_equal("playstation")
	assert_str(String(PadGlyphs.family_for(CHROME_XBOX, "standard"))).is_equal("xbox")
	assert_str(String(PadGlyphs.family_for(CHROME_SWITCH, "standard"))).is_equal("nintendo")


func test_firefox_and_safari_hid_ids_read_the_vendor_prefix() -> void:
	# "Wireless Controller" alone names nothing; the 054c prefix does.
	assert_str(String(PadGlyphs.family_for(FIREFOX_DS4, "Linux054c09cc"))).is_equal("playstation")
	# Safari drops leading zeroes: "57e" is Nintendo's 057e.
	assert_int(PadGlyphs.vendor_id(SAFARI_HID_SWITCH)).is_equal(0x057e)
	assert_str(String(PadGlyphs.family_for(SAFARI_HID_SWITCH, "MacOSX057e2009"))).is_equal("nintendo")


func test_safari_game_controller_names_pick_by_keyword() -> void:
	assert_str(String(PadGlyphs.family_for(SAFARI_GC_DUALSENSE, "standard"))).is_equal("playstation")
	assert_str(String(PadGlyphs.family_for(SAFARI_GC_XBOX, "standard"))).is_equal("xbox")
	assert_str(String(PadGlyphs.family_for(SAFARI_GC_JOYCON, "standard"))).is_equal("nintendo")


func test_desktop_sdl_names_and_info() -> void:
	assert_str(String(PadGlyphs.family_for(SDL_PS5))).is_equal("playstation")
	assert_str(String(PadGlyphs.family_for(SDL_SWITCH))).is_equal("nintendo")
	assert_str(String(PadGlyphs.family_for(SDL_XBOX))).is_equal("xbox")
	# A vendor id in get_joy_info wins over a name that says nothing.
	assert_str(String(PadGlyphs.family_for("Gamepad", "", {"vendor_id": 0x054c}))).is_equal("playstation")


func test_sdl_guid_carries_the_vendor_little_endian() -> void:
	# 03000000 4c05 0000 e60c 0000 ... : bus, crc, vendor 054c, product 0ce6.
	assert_int(PadGlyphs.vendor_id("Gamepad", "030000004c050000e60c000000016800")).is_equal(0x054c)


func test_unknown_pads_and_empty_names_default_to_xbox() -> void:
	assert_str(String(PadGlyphs.family_for(UNKNOWN, "standard"))).is_equal("xbox")
	assert_str(String(PadGlyphs.family_for("", ""))).is_equal("xbox")
	assert_str(String(PadGlyphs.family_for("Generic USB Joystick", "LinuxUnknown"))).is_equal("xbox")


func test_labels_follow_button_position() -> void:
	assert_str(PadGlyphs.label(PadGlyphs.XBOX, "south")).is_equal("A")
	assert_str(PadGlyphs.label(PadGlyphs.PLAYSTATION, "south")).is_equal("Cross")
	# Nintendo's bottom button is B and its right button is A.
	assert_str(PadGlyphs.label(PadGlyphs.NINTENDO, "south")).is_equal("B")
	assert_str(PadGlyphs.label(PadGlyphs.NINTENDO, "east")).is_equal("A")
	assert_str(PadGlyphs.label(PadGlyphs.PLAYSTATION, "start")).is_equal("Options")
	assert_str(PadGlyphs.label(PadGlyphs.NINTENDO, "right_trigger")).is_equal("ZR")
	assert_str(PadGlyphs.label(PadGlyphs.XBOX, "dpad_up")).is_equal("Up")


func test_every_glyph_path_exists_for_every_family() -> void:
	for family: StringName in [PadGlyphs.XBOX, PadGlyphs.PLAYSTATION, PadGlyphs.NINTENDO]:
		for pos: String in PadGlyphs.POSITIONS:
			var path: String = PadGlyphs.glyph_path(family, pos)
			assert_bool(ResourceLoader.exists(path)).override_failure_message("missing glyph " + path).is_true()


func test_glyph_paths_follow_the_naming_rule() -> void:
	assert_str(PadGlyphs.glyph_path(PadGlyphs.PLAYSTATION, "right_trigger")).is_equal(
		"res://assets/art/input/icon_pad-right-trigger_playstation_14x14.png")
	assert_str(PadGlyphs.glyph_path(PadGlyphs.NINTENDO, "dpad_up")).is_equal(
		"res://assets/art/input/icon_pad-dpad-up_any_14x14.png")
	assert_str(PadGlyphs.glyph_path(PadGlyphs.XBOX, "not_a_button")).is_empty()
