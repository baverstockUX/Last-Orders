class_name IconLibrary
extends RefCounted
## Pixel-art item icons (art bible 7 and 8.4): maps an item kind and id to
## its PNG under res://assets/art/icons/<kind>s/, at 24 x 24 for cards,
## tiles and tooltips or 16 x 16 for the HUD relic strip. Rarity is never
## baked in: the frame around the icon shows it.
##
## When a file is missing, [method texture] gives null so the caller keeps
## its own code-drawn shape, and [method texture_or_fallback] gives the
## PixelIcon glyph for the kind, so new content never shows a blank.
## [codeblock]
## var tex: Texture2D = IconLibrary.texture(&"relic", "weighted_die")
## if not IconLibrary.draw(self, &"perk", perk_id, Vector2(62, 26)):
##     MapIcons.draw_glyph(self, glyph, Vector2(62, 26), 1.4)
## [/codeblock]

const ROOT: String = "res://assets/art/icons/"
## The kinds with icon art, one per content file (relics.json, perks.json,
## consumables.json, spells.json, weapons.json).
const KINDS: Array[StringName] = [&"relic", &"perk", &"consumable", &"spell", &"weapon"]
## Icon size on cards, shop tiles, offers and tooltips.
const SIZE_CARD: int = 24
## Icon size in the HUD relic strip (art bible 7: 16 x 16 icons on 20 x 20 slots).
const SIZE_HUD: int = 16
## Other names screens use for the same kinds (merchant stock kinds,
## treasure offers, content file names).
const ALIASES: Dictionary[StringName, StringName] = {
	&"relics": &"relic", &"boss_relic": &"relic",
	&"perks": &"perk",
	&"consumables": &"consumable", &"potion": &"consumable",
	&"spells": &"spell", &"spell_scroll": &"spell", &"scroll": &"spell",
	&"weapons": &"weapon",
}
## PixelIcon glyph drawn when a kind's icon file is missing.
const FALLBACK_GLYPHS: Dictionary[StringName, StringName] = {
	&"relic": &"crown", &"perk": &"star", &"consumable": &"droplet", &"spell": &"ember", &"weapon": &"cross",
}
## Shop and offer entries that are not content items borrow the icon of the
## item that says the same thing: a luck token is the horseshoe (art bible
## 4.3), whetting a blade is the whetstone. Values are [kind, id].
const STAND_INS: Dictionary[StringName, Array] = {
	&"luck_token": [&"perk", "lucky_charm"],
	&"whet": [&"relic", "chipped_whetstone"],
}
## Entry kinds whose id is a relic id (the merchant's debt is settled with a relic).
const RELIC_ENTRY_KINDS: Array[StringName] = [&"debt"]

## Every icon loaded so far, by path. The resource cache holds only weak
## references, so a texture loaded inside a _draw call and dropped when the
## call returns is freed while its draw command still points at it, and draws
## as a white square. Holding it here keeps [method draw] safe in any _draw.
static var _held: Dictionary[String, Texture2D] = {}


## [param kind] as one of [constant KINDS] (aliases resolved), or &"" when
## it has no icon art (luck tokens, whetstone services, debts).
static func kind_of(kind: StringName) -> StringName:
	if KINDS.has(kind):
		return kind
	return StringName(ALIASES.get(kind, &""))


## The file name for [param id] of [param kind] at [param size] (art bible
## 8.4 naming: icon_<kind>-<id with hyphens>_<size>x<size>.png).
static func file_name(kind: StringName, id: String, size: int = SIZE_CARD) -> String:
	return "icon_%s-%s_%dx%d.png" % [kind, id.to_lower().replace("_", "-"), size, size]


## The res:// path of the icon, or "" when the kind has no art or the id is empty.
static func path_for(kind: StringName, id: String, size: int = SIZE_CARD) -> String:
	var k: StringName = kind_of(kind)
	if k == &"" or id.is_empty():
		return ""
	return ROOT + String(k) + "s/" + file_name(k, id, size)


## True when the icon file exists (imported) for [param kind] and [param id].
static func has_icon(kind: StringName, id: String, size: int = SIZE_CARD) -> bool:
	var path: String = path_for(kind, id, size)
	return not path.is_empty() and ResourceLoader.exists(path)


## The icon texture, or null when there is no file (the caller draws its own
## fallback). Each icon is loaded once and then held, so repeat calls return
## the same texture.
static func texture(kind: StringName, id: String, size: int = SIZE_CARD) -> Texture2D:
	var path: String = path_for(kind, id, size)
	if path.is_empty():
		return null
	var held: Texture2D = _held.get(path) as Texture2D
	if held != null:
		return held
	if not ResourceLoader.exists(path):
		return null
	var tex: Texture2D = load(path) as Texture2D
	if tex != null:
		_held[path] = tex
	return tex


## The icon texture, or the kind's PixelIcon glyph when the file is missing
## (null only for kinds with no art at all).
static func texture_or_fallback(kind: StringName, id: String, size: int = SIZE_CARD) -> Texture2D:
	var tex: Texture2D = texture(kind, id, size)
	if tex != null:
		return tex
	var k: StringName = kind_of(kind)
	if k == &"":
		return null
	return PixelIcon.make_texture(FALLBACK_GLYPHS[k])


## The icon for a shop or offer entry, whose kind may be any merchant stock
## or treasure kind: item kinds and their aliases resolve as in
## [method texture], a debt shows its relic, and a luck token or a whet
## borrows its [constant STAND_INS] icon. Null when nothing fits.
static func entry_texture(kind: StringName, id: String, size: int = SIZE_CARD) -> Texture2D:
	if RELIC_ENTRY_KINDS.has(kind):
		return texture(&"relic", id, size)
	if STAND_INS.has(kind):
		var pair: Array = STAND_INS[kind]
		return texture(StringName(pair[0]), String(pair[1]), size)
	return texture(kind, id, size)


## Draws the icon centred on [param centre] in [param ci] at a whole-number
## [param scale], snapped to the pixel grid. Returns false (and draws
## nothing) when there is no file, so the caller can draw its old shape.
static func draw(ci: CanvasItem, kind: StringName, id: String, centre: Vector2, scale: int = 1, size: int = SIZE_CARD) -> bool:
	var tex: Texture2D = texture(kind, id, size)
	if tex == null:
		return false
	var s: Vector2 = Vector2(tex.get_size()) * float(maxi(scale, 1))
	ci.draw_texture_rect(tex, Rect2((centre - s * 0.5).round(), s), false)
	return true


## Splits an item key such as "relic:weighted_die" into [kind, id]; returns
## an empty array when [param key] is not an item key.
static func parse_key(key: String) -> Array:
	var i: int = key.find(":")
	if i <= 0 or i >= key.length() - 1:
		return []
	var k: StringName = kind_of(StringName(key.left(i)))
	if k == &"":
		return []
	return [k, key.substr(i + 1)]
