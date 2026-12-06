class_name RelicIcon
extends Control
## One relic slot in the HUD strip (hud-and-menus.md rule 3; art bible 7
## rarity frames: common plain iron with square corners, uncommon steel with
## notched corners, rare gilded with a gem, boss a crown). With the relic's
## 16 px art from [IconLibrary] the slot grows to 20 x 20 (art bible 7:
## 16 x 16 icons on 20 x 20 slots); without it, a monogram of the relic's
## name in the 16 px slot. The tooltip gives name, rarity and description.

const ICON_DIR: String = "res://assets/art/ui/relics/"
## Slot edge in pixels without art (monogram) and with 16 px art.
const SLOT_PLAIN: int = 16
const SLOT_ART: int = 20

var relic_id: String = ""
var relic_name: String = ""
var rarity: String = "common"
## Colour-blind safe frame colours.
var safe_palette: bool = false
## Seconds left of the "new relic" pulse.
var pulse_s: float = 0.0

var _art: Texture2D


func _init() -> void:
	custom_minimum_size = Vector2(16, 16)
	mouse_filter = Control.MOUSE_FILTER_PASS


## Fills the icon from a relics.json entry.
func setup(id: String, entry: Dictionary, safe: bool) -> void:
	relic_id = id
	relic_name = str(entry.get("name", id.capitalize()))
	rarity = str(entry.get("rarity", "common"))
	safe_palette = safe
	tooltip_text = "%s (%s)\n%s" % [relic_name, rarity.capitalize(), str(entry.get("description", ""))]
	accessibility_name = relic_name
	_art = IconLibrary.texture(&"relic", id, IconLibrary.SIZE_HUD)
	if _art == null:
		var path: String = ICON_DIR + id + ".png"
		_art = load(path) as Texture2D if ResourceLoader.exists(path) else null
	var edge: float = float(SLOT_ART if _art != null else SLOT_PLAIN)
	custom_minimum_size = Vector2(edge, edge)
	queue_redraw()


func _process(delta: float) -> void:
	if pulse_s > 0.0:
		pulse_s = maxf(pulse_s - delta, 0.0)
		queue_redraw()


func _draw() -> void:
	var e: float = float(SLOT_ART if _art != null else SLOT_PLAIN)
	var frame: Color = UiPalette.rarity(rarity, safe_palette)
	draw_rect(Rect2(0, 0, e, e), UiPalette.INK)
	draw_rect(Rect2(1, 1, e - 2, e - 2), frame)
	draw_rect(Rect2(2, 2, e - 4, e - 4), UiPalette.SOOT)
	var mid: float = floorf(e / 2.0) - 1.0
	match rarity:
		"uncommon":
			for c: Vector2 in [Vector2(1, 1), Vector2(e - 2, 1), Vector2(1, e - 2), Vector2(e - 2, e - 2)]:
				draw_rect(Rect2(c, Vector2.ONE), UiPalette.INK)
		"rare":
			draw_rect(Rect2(mid, 0, 2, 2), UiPalette.ICE)
		"boss":
			draw_rect(Rect2(mid - 3, 0, 1, 2), UiPalette.SPARK)
			draw_rect(Rect2(mid, 0, 2, 2), UiPalette.SPARK)
			draw_rect(Rect2(mid + 4, 0, 1, 2), UiPalette.SPARK)
	if _art != null:
		draw_texture_rect(_art, Rect2(2, 2, e - 4, e - 4), false)
	else:
		var font: Font = get_theme_default_font()
		var letter: String = relic_name.left(1).to_upper()
		var fs: int = UiThemeBuilder.role_size(&"micro")
		var w: float = font.get_string_size(letter, HORIZONTAL_ALIGNMENT_LEFT, -1, fs).x
		var base_y: float = e / 2.0 + (font.get_ascent(fs) - font.get_descent(fs)) / 2.0
		draw_string(font, Vector2(e / 2.0 - w / 2.0, base_y), letter, HORIZONTAL_ALIGNMENT_LEFT, -1, fs, UiPalette.readable_on(frame.lightened(0.2), UiPalette.SOOT))
	if pulse_s > 0.0 and fmod(pulse_s, 0.5) > 0.25:
		draw_rect(Rect2(0.5, 0.5, e - 1.0, e - 1.0), UiPalette.CANDLE, false, 1.0)
