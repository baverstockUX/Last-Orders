extends GdUnitTestSuite
## InputPrompts: the glyph or text a prompt shows for an action, per scheme
## and pad family, from the action's live bindings.

const INTERACT: Dictionary = {"id": "interact", "keys": ["W", "E", "Up"], "pad_buttons": ["dpad_up"],
	"pad_axes": [{"axis": "left_y", "dir": -1}]}
const ACCEPT: Dictionary = {"id": "ui_accept", "keys": ["Enter", "Space"], "pad_buttons": ["south"]}
const CANCEL: Dictionary = {"id": "ui_cancel", "keys": ["Escape", "Backspace"], "pad_buttons": ["east"]}
const CAST: Dictionary = {"id": "cast", "keys": ["I", "V"], "pad_axes": [{"axis": "trigger_right", "dir": 1}]}
const PAUSE: Dictionary = {"id": "pause", "keys": ["Escape", "P"], "pad_buttons": ["start"]}


func _describe(b: Dictionary, scheme: StringName, family: StringName = PadGlyphs.XBOX) -> Dictionary:
	return InputPrompts.describe(str(b["id"]), InputService.events_for_binding(b), scheme, family)


func test_keyboard_shows_the_preferred_key_in_brackets() -> void:
	var p: Dictionary = _describe(INTERACT, InputService.SCHEME_KEYBOARD_MOUSE)
	# W is bound first, but the prompt keeps the familiar E.
	assert_str(str(p["text"])).is_equal("E")
	assert_str(str(p["inline"])).is_equal("[E]")
	assert_str(str(p["glyph"])).is_empty()
	assert_str(str(_describe(CANCEL, InputService.SCHEME_KEYBOARD_MOUSE)["inline"])).is_equal("[Esc]")
	assert_str(str(_describe(ACCEPT, InputService.SCHEME_KEYBOARD_MOUSE)["text"])).is_equal("Enter")


func test_a_rebind_that_drops_the_preferred_key_shows_the_first_key() -> void:
	var rebound: Dictionary = {"id": "interact", "keys": ["F"]}
	assert_str(str(_describe(rebound, InputService.SCHEME_KEYBOARD_MOUSE)["text"])).is_equal("F")


func test_gamepad_shows_the_family_glyph_by_position() -> void:
	var x: Dictionary = _describe(ACCEPT, InputService.SCHEME_GAMEPAD, PadGlyphs.XBOX)
	assert_str(str(x["text"])).is_equal("A")
	assert_str(str(x["glyph"])).ends_with("icon_pad-south_xbox_14x14.png")
	var ps: Dictionary = _describe(ACCEPT, InputService.SCHEME_GAMEPAD, PadGlyphs.PLAYSTATION)
	assert_str(str(ps["text"])).is_equal("Cross")
	assert_str(str(ps["glyph"])).ends_with("icon_pad-south_playstation_14x14.png")
	# Cancel on a Switch pad is the right button, labelled A.
	var ns: Dictionary = _describe(CANCEL, InputService.SCHEME_GAMEPAD, PadGlyphs.NINTENDO)
	assert_str(str(ns["text"])).is_equal("A")
	assert_str(str(ns["position"])).is_equal("east")


func test_gamepad_prefers_a_button_to_a_stick_and_reads_triggers() -> void:
	var p: Dictionary = _describe(INTERACT, InputService.SCHEME_GAMEPAD)
	assert_str(str(p["position"])).is_equal("dpad_up")
	assert_str(str(p["glyph"])).ends_with("icon_pad-dpad-up_any_14x14.png")
	var cast: Dictionary = _describe(CAST, InputService.SCHEME_GAMEPAD, PadGlyphs.PLAYSTATION)
	assert_str(str(cast["text"])).is_equal("R2")
	assert_str(str(_describe(PAUSE, InputService.SCHEME_GAMEPAD, PadGlyphs.NINTENDO)["text"])).is_equal("Plus")


func test_touch_shows_a_verb_or_nothing() -> void:
	assert_str(str(_describe(INTERACT, InputService.SCHEME_TOUCH)["inline"])).is_equal("[Tap]")
	var cancel: Dictionary = _describe(CANCEL, InputService.SCHEME_TOUCH)
	assert_str(str(cancel["text"])).is_empty()
	assert_str(str(cancel["inline"])).is_empty()


func test_an_action_with_no_pad_binding_shows_nothing_on_gamepad() -> void:
	var drop: Dictionary = {"id": "drop", "keys": ["G"]}
	var p: Dictionary = _describe(drop, InputService.SCHEME_GAMEPAD)
	assert_str(str(p["inline"])).is_empty()
	assert_str(str(p["glyph"])).is_empty()


func test_bbcode_uses_the_glyph_or_escaped_brackets() -> void:
	var pad: Dictionary = _describe(ACCEPT, InputService.SCHEME_GAMEPAD)
	assert_str(InputPrompts.bbcode(pad)).is_equal("[img]%s[/img]" % pad["glyph"])
	var key: Dictionary = _describe(ACCEPT, InputService.SCHEME_KEYBOARD_MOUSE)
	assert_str(InputPrompts.bbcode(key)).is_equal("[lb]Enter[rb]")
	assert_str(InputPrompts.bbcode(_describe(CANCEL, InputService.SCHEME_TOUCH))).is_empty()


func test_prompt_family_follows_the_setting_over_the_pad() -> void:
	var svc := InputService.new()
	svc.pad_family = PadGlyphs.PLAYSTATION
	assert_str(String(svc.prompt_family())).is_equal("playstation")
	svc.set_prompt_style("nintendo")
	assert_str(String(svc.prompt_family())).is_equal("nintendo")
	svc.set_prompt_style("nonsense")
	assert_str(String(svc.prompt_family())).is_equal("playstation")
