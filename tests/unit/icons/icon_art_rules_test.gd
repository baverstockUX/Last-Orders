extends GdUnitTestSuite
## Art bible rules the icon set keeps (polish rounds 2 and 3): HUD icons at
## most 8 colours and card icons at most 10 (section 7), a closed Ink outline
## that the canvas edge never cuts (8.2), Gold, Spark and Candle together only
## on crit items (Principle 2 and 4.3), no Ember red on spells and weapons
## (4.3: red belongs to the enemy), a plain steel Shortsword (5.2), and a
## Loaded Die with a Gold face that the Weighted Die does not share, so the
## two dice tell apart in the HUD strip. Like the coverage test, it reads the
## content files under res://data for the ids and the effects that make an
## item a crit item.

const FILES: Dictionary[StringName, String] = {
	&"relic": "res://data/relics.json",
	&"perk": "res://data/perks.json",
	&"consumable": "res://data/consumables.json",
	&"spell": "res://data/spells.json",
	&"weapon": "res://data/weapons.json",
}
## Section 7: a 16 x 16 HUD icon uses at most this many colours.
const HUD_MAX_COLOURS: int = 8
## Polish round 3: a 24 x 24 card icon uses at most this many colours, Ink
## included.
const CARD_MAX_COLOURS: int = 10
## Effect keys and hooks that make an item a crit item (may use the gilded trio).
const CRIT_KEYS: PackedStringArray = ["crit_range", "crit_damage_bonus", "crit_range_vs_burning"]
const CRIT_HOOKS: PackedStringArray = ["on_crit"]

var _ink: String = UiPalette.INK.to_html(false)
var _gold: String = UiPalette.GOLD.to_html(false)
var _spark: String = UiPalette.SPARK.to_html(false)
var _candle: String = UiPalette.CANDLE.to_html(false)
var _ember: String = UiPalette.EMBER_RED.to_html(false)


func _entries(kind: StringName) -> Array:
	var parsed: Variant = JSON.parse_string(FileAccess.get_file_as_string(FILES[kind]))
	if not (parsed is Dictionary):
		return []
	var list: Variant = (parsed as Dictionary).get(String(kind) + "s", [])
	return list if list is Array else []


func _ids(kind: StringName) -> PackedStringArray:
	var out := PackedStringArray()
	for e: Variant in _entries(kind):
		if e is Dictionary and (e as Dictionary).has("id"):
			out.append(str((e as Dictionary)["id"]))
	return out


## Colour counts of an icon's opaque pixels, keyed by lower-case hex.
func _colours(kind: StringName, id: String, size: int) -> Dictionary:
	var out: Dictionary = {}
	var tex: Texture2D = IconLibrary.texture(kind, id, size)
	if tex == null:
		return out
	var img: Image = tex.get_image()
	for y: int in img.get_height():
		for x: int in img.get_width():
			var c: Color = img.get_pixel(x, y)
			if c.a > 0.5:
				var key: String = c.to_html(false)
				out[key] = int(out.get(key, 0)) + 1
	return out


func _is_crit_item(entry: Dictionary) -> bool:
	for e: Variant in entry.get("effects", []):
		if e is Dictionary:
			var fx: Dictionary = e
			if CRIT_KEYS.has(str(fx.get("key", ""))) or CRIT_HOOKS.has(str(fx.get("on", ""))):
				return true
	return false


func test_hud_icons_have_at_most_eight_colours() -> void:
	for id: String in _ids(&"relic"):
		var n: int = _colours(&"relic", id, IconLibrary.SIZE_HUD).size()
		assert_int(n).override_failure_message("%s 16 px uses %d colours (cap %d)" % [id, n, HUD_MAX_COLOURS]).is_less_equal(HUD_MAX_COLOURS)


func test_card_icons_have_at_most_ten_colours() -> void:
	for kind: StringName in FILES:
		for id: String in _ids(kind):
			var n: int = _colours(kind, id, IconLibrary.SIZE_CARD).size()
			assert_int(n).override_failure_message("%s %s 24 px uses %d colours (cap %d)" % [kind, id, n, CARD_MAX_COLOURS]).is_less_equal(CARD_MAX_COLOURS)


func test_canvas_edge_never_cuts_an_outline() -> void:
	for kind: StringName in FILES:
		for id: String in _ids(kind):
			for size: int in ([IconLibrary.SIZE_CARD, IconLibrary.SIZE_HUD] if kind == &"relic" else [IconLibrary.SIZE_CARD]):
				var tex: Texture2D = IconLibrary.texture(kind, id, size)
				if tex == null:
					continue
				var img: Image = tex.get_image()
				var cut: int = 0
				var last: int = size - 1
				for i: int in size:
					for p: Vector2i in [Vector2i(i, 0), Vector2i(i, last), Vector2i(0, i), Vector2i(last, i)]:
						var c: Color = img.get_pixelv(p)
						if c.a > 0.5 and c.to_html(false) != _ink:
							cut += 1
				assert_int(cut).override_failure_message("%s %s %d px: %d non-Ink pixels on the canvas edge" % [kind, id, size, cut]).is_equal(0)


func test_gilded_trio_only_on_crit_items() -> void:
	for kind: StringName in FILES:
		for e: Variant in _entries(kind):
			if not (e is Dictionary):
				continue
			var entry: Dictionary = e
			var id: String = str(entry.get("id", ""))
			for size: int in ([IconLibrary.SIZE_CARD, IconLibrary.SIZE_HUD] if kind == &"relic" else [IconLibrary.SIZE_CARD]):
				var cols: Dictionary = _colours(kind, id, size)
				var trio: bool = cols.has(_gold) and cols.has(_spark) and cols.has(_candle)
				if trio:
					assert_bool(_is_crit_item(entry)).override_failure_message("%s %s %d px uses Gold, Spark and Candle together but is not a crit item" % [kind, id, size]).is_true()


func test_spells_and_weapons_carry_no_ember_red() -> void:
	for kind: StringName in [&"spell", &"weapon"]:
		for id: String in _ids(kind):
			var n: int = int(_colours(kind, id, IconLibrary.SIZE_CARD).get(_ember, 0))
			assert_int(n).override_failure_message("%s %s has %d Ember red pixels" % [kind, id, n]).is_equal(0)


func test_shortsword_is_plain_steel() -> void:
	var cols: Dictionary = _colours(&"weapon", "shortsword", IconLibrary.SIZE_CARD)
	assert_bool(cols.is_empty()).is_false()
	assert_bool(cols.has(_gold) or cols.has(_spark)).override_failure_message("the Shortsword has gold fittings").is_false()


func test_loaded_die_is_gold_and_weighted_die_is_not() -> void:
	for size: int in [IconLibrary.SIZE_CARD, IconLibrary.SIZE_HUD]:
		var loaded: Dictionary = _colours(&"relic", "the_loaded_die", size)
		var weighted: Dictionary = _colours(&"relic", "weighted_die", size)
		assert_bool(loaded.is_empty() or weighted.is_empty()).is_false()
		var face: int = int(loaded.get(_gold, 0))
		assert_int(face).override_failure_message("the Loaded Die at %d px has no Gold face" % size).is_greater(0)
		var gold: int = int(weighted.get(_gold, 0)) + int(weighted.get(_spark, 0))
		assert_int(gold).override_failure_message("the Weighted Die at %d px has %d Gold or Spark pixels" % [size, gold]).is_equal(0)
