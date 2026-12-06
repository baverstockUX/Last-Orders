class_name PadGlyphs
extends RefCounted
## Which button prompts a gamepad gets, from what the platform says about it
## (input-and-controls.md rule 8: "Glyph set comes from the pad name").
## Pure: no engine state is read, so every rule is unit-tested.
##
## Godot reports a pad two ways, and both are read:
## - Desktop (SDL3 driver, 4.5+): [code]Input.get_joy_name[/code] gives SDL's
##   name ("Xbox Series X Controller", "PS5 Controller", "Nintendo Switch Pro
##   Controller") and [code]Input.get_joy_info[/code] may carry
##   [code]vendor_id[/code].
## - Web (Gamepad API): the engine names a pad after the layout mapping it
##   matched ("Standard Gamepad Mapping"), so [method InputService.joy_name]
##   reads the browser's raw [code]gamepad.id[/code] instead.
##   Chromium: "DualSense Wireless Controller (STANDARD GAMEPAD Vendor: 054c
##   Product: 0ce6)". Firefox: "054c-0ce6-DualSense Wireless Controller".
##   Safari: "54c-ce6-..." (leading zeroes dropped) for HID pads, and
##   "<vendor name> Extended Gamepad" ("DualSense Wireless Controller Extended
##   Gamepad", "Pro Controller Extended Gamepad") for pads that go through
##   Apple's Game Controller framework, which never carry ids.
##   [code]Input.get_joy_guid[/code] is "standard" when the browser maps the
##   pad to the W3C standard layout, else the OS name plus vendor and product
##   ("Linux054c0ce6"), or "<OS>Unknown".
##
## Buttons are named by position, the way the InputMap binds them ("south"
## is the bottom face button: A on Xbox, Cross on PlayStation, B on a Switch
## pad). Unknown pads get the Xbox set (the most common layout, and the one
## most generic pads copy).
## [codeblock]
## var family: StringName = PadGlyphs.family_for(InputService.joy_name(0), Input.get_joy_guid(0))
## PadGlyphs.label(family, "south")   # "A", "Cross" or "B"
## [/codeblock]

const XBOX: StringName = &"xbox"
const PLAYSTATION: StringName = &"playstation"
const NINTENDO: StringName = &"nintendo"

## USB vendor ids that settle the family on their own.
const VENDORS: Dictionary = {0x045e: XBOX, 0x054c: PLAYSTATION, 0x057e: NINTENDO}

## Name fragments, checked in order, lower case.
const KEYWORDS: Array = [
	[PLAYSTATION, ["playstation", "dualshock", "dualsense", "ps5", "ps4", "ps3", "sony", "dual shock"]],
	[NINTENDO, ["nintendo", "switch", "pro controller", "joy-con", "joycon", "joy con"]],
	[XBOX, ["xbox", "x-box", "xinput", "microsoft"]],
]

## Every position a prompt can name. "stick_left" and "stick_right" are the
## sticks as directions (move); "left_stick" and "right_stick" are clicks.
const POSITIONS: PackedStringArray = [
	"south", "east", "west", "north",
	"left_shoulder", "right_shoulder", "left_trigger", "right_trigger",
	"back", "start", "guide", "left_stick", "right_stick",
	"dpad_up", "dpad_down", "dpad_left", "dpad_right", "dpad",
	"stick_left", "stick_right",
]

## Short labels, per family, for each position (text prompts and the glyph
## file's subject).
const LABELS: Dictionary = {
	XBOX: {
		"south": "A", "east": "B", "west": "X", "north": "Y",
		"left_shoulder": "LB", "right_shoulder": "RB", "left_trigger": "LT", "right_trigger": "RT",
		"back": "View", "start": "Menu", "guide": "Guide", "left_stick": "LS", "right_stick": "RS",
	},
	PLAYSTATION: {
		"south": "Cross", "east": "Circle", "west": "Square", "north": "Triangle",
		"left_shoulder": "L1", "right_shoulder": "R1", "left_trigger": "L2", "right_trigger": "R2",
		"back": "Create", "start": "Options", "guide": "PS", "left_stick": "L3", "right_stick": "R3",
	},
	NINTENDO: {
		"south": "B", "east": "A", "west": "Y", "north": "X",
		"left_shoulder": "L", "right_shoulder": "R", "left_trigger": "ZL", "right_trigger": "ZR",
		"back": "Minus", "start": "Plus", "guide": "Home", "left_stick": "LS", "right_stick": "RS",
	},
}

## Labels every family shares.
const SHARED_LABELS: Dictionary = {
	"dpad_up": "Up", "dpad_down": "Down", "dpad_left": "Left", "dpad_right": "Right", "dpad": "D-pad",
	"stick_left": "Left stick", "stick_right": "Right stick",
}

## Positions drawn once for every family (the d-pad and the sticks look the
## same on every pad).
const SHARED_GLYPHS: PackedStringArray = [
	"dpad_up", "dpad_down", "dpad_left", "dpad_right", "dpad", "stick_left", "stick_right", "left_stick", "right_stick",
]

## Folder of the glyph PNGs.
const GLYPH_DIR: String = "res://assets/art/input/"
## Glyph canvas size in px (art bible 8.4 size field).
const GLYPH_PX: int = 14


## The family for a pad called [param pad_name] with GUID [param guid] and
## [param info] (from [code]Input.get_joy_info[/code]). Vendor ids win over
## names; an unknown pad is [constant XBOX].
static func family_for(pad_name: String, guid: String = "", info: Dictionary = {}) -> StringName:
	var vendor: int = vendor_id(pad_name, guid, info)
	if VENDORS.has(vendor):
		return VENDORS[vendor]
	var low: String = (pad_name + " " + guid).to_lower()
	for entry: Array in KEYWORDS:
		for word: String in entry[1]:
			if low.contains(word):
				return entry[0]
	return XBOX


## The USB vendor id the platform reports for a pad, or 0 when none can be
## read. Looks at [param info] ("vendor_id"), the Chromium id ("Vendor: 054c"),
## the Firefox and Safari id ("54c-ce6-Name") and a web GUID ("Linux054c0ce6").
static func vendor_id(pad_name: String, guid: String = "", info: Dictionary = {}) -> int:
	var v: Variant = info.get("vendor_id", null)
	if v is int and int(v) > 0:
		return int(v)
	if v is String and (v as String).is_valid_hex_number():
		return (v as String).hex_to_int()
	var low: String = pad_name.to_lower()
	var at: int = low.find("vendor:")
	if at >= 0:
		var hex: String = low.substr(at + 7).strip_edges().left(4)
		if hex.is_valid_hex_number():
			return hex.hex_to_int()
	var parts: PackedStringArray = low.split("-", false, 2)
	if parts.size() == 3 and parts[0].length() <= 4 and parts[1].length() <= 4 \
			and parts[0].is_valid_hex_number() and parts[1].is_valid_hex_number():
		return parts[0].hex_to_int()
	# Desktop SDL GUID: 32 hex digits, vendor little-endian in bytes 4 and 5.
	if guid.length() == 32 and guid.is_valid_hex_number():
		return (guid.substr(10, 2) + guid.substr(8, 2)).hex_to_int()
	# Web GUID for a pad the browser did not map: "<OS><vendor><product>".
	if guid.length() > 8 and guid != "standard" and not guid.is_valid_hex_number():
		var tail: String = guid.right(8)
		if tail.is_valid_hex_number():
			return tail.left(4).hex_to_int()
	return 0


## The short label for [param position] on a [param family] pad ("A",
## "Cross", "ZR", "Up"), or the position itself when unknown.
static func label(family: StringName, position: String) -> String:
	if SHARED_LABELS.has(position):
		return SHARED_LABELS[position]
	var table: Dictionary = LABELS.get(family, LABELS[XBOX])
	return str(table.get(position, position))


## The glyph PNG for [param position] on a [param family] pad, following the
## art bible naming ([code]icon_pad-<position>_<family>_14x14.png[/code];
## shared shapes use the variant "any"). Empty for an unknown position.
static func glyph_path(family: StringName, position: String) -> String:
	if not POSITIONS.has(position):
		return ""
	var variant: String = "any" if SHARED_GLYPHS.has(position) else String(family if LABELS.has(family) else XBOX)
	return "%sicon_pad-%s_%s_%dx%d.png" % [GLYPH_DIR, position.replace("_", "-"), variant, GLYPH_PX, GLYPH_PX]
