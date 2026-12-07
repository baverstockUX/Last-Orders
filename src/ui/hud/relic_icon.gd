class_name RelicIcon
extends Control
## One relic slot in the HUD strip (hud-and-menus.md rule 3; art bible 7
## rarity frames: common plain iron with square corners, uncommon steel with
## notched corners, rare gilded with a gem, boss a crown). With the relic's
## 16 px art from [IconLibrary] the slot grows to 20 x 20 (art bible 7:
## 16 x 16 icons on 20 x 20 slots); without it, a monogram of the relic's
## name in the 16 px slot. The tooltip gives name, rarity and description.
## A relic that buffs a stat wears a lip of the stat's colour under its slot
## (two halves for two stats; none for a neutral relic) and its tooltip
## carries the [StatChip] with the stat's icon and name (hud-and-menus.md
## rule 16). The frame keeps meaning rarity. Slots sit at the top of the
## strip, so a neutral relic beside a marked one stays level with it.

const ICON_DIR: String = "res://assets/art/ui/relics/"
## Slot edge in pixels without art (monogram) and with 16 px art.
const SLOT_PLAIN: int = 16
const SLOT_ART: int = 20
## Height of the stat lip under the slot (3 px of colour and its Ink edge;
## it shares the slot's bottom outline), game px.
const LIP_H: int = 4
## Wrap width of the tooltip's rules text, game px.
const TIP_W: int = 168

var relic_id: String = ""
var relic_name: String = ""
var rarity: String = "common"
## Colour-blind safe frame colours.
var safe_palette: bool = false
## Seconds left of the "new relic" pulse.
var pulse_s: float = 0.0
## True while the relic's reveal is still on its way here ([RelicRevealLayer]):
## the slot shows empty until [method land].
var arriving: bool = false:
	set(v):
		arriving = v
		queue_redraw()
## The stats the relic buffs (empty: neutral, no lip).
var stats: Array[StringName] = []

var _art: Texture2D
var _description: String = ""


func _init() -> void:
	custom_minimum_size = Vector2(16, 16)
	mouse_filter = Control.MOUSE_FILTER_PASS


## Fills the icon from a relics.json entry; [param stat_ids] are the stats
## it buffs ([method StatTags.for_entry]), shown as the lip and in the
## tooltip.
func setup(id: String, entry: Dictionary, safe: bool, stat_ids: Array[StringName] = []) -> void:
	relic_id = id
	relic_name = str(entry.get("name", id.capitalize()))
	rarity = str(entry.get("rarity", "common"))
	safe_palette = safe
	stats = stat_ids.duplicate()
	_description = str(entry.get("description", ""))
	var stat_line: String = ""
	if not stats.is_empty():
		var words := PackedStringArray()
		for st: StringName in stats:
			words.append(StatChip.stat_name(st))
		stat_line = "\n" + " and ".join(words)
	tooltip_text = "%s (%s)%s\n%s" % [relic_name, rarity.capitalize(), stat_line, _description]
	accessibility_name = relic_name + (", " + stat_line.strip_edges() if not stat_line.is_empty() else "")
	_art = IconLibrary.texture(&"relic", id, IconLibrary.SIZE_HUD)
	if _art == null:
		var path: String = ICON_DIR + id + ".png"
		_art = load(path) as Texture2D if ResourceLoader.exists(path) else null
	var edge: float = float(SLOT_ART if _art != null else SLOT_PLAIN)
	custom_minimum_size = Vector2(edge, edge + (LIP_H if not stats.is_empty() else 0))
	queue_redraw()


## The relic's reveal reached this slot: the art appears and the slot
## pulses for [param pulse] seconds.
func land(pulse: float) -> void:
	arriving = false
	pulse_s = maxf(pulse, 0.0)
	queue_redraw()


## The tooltip as kit parts: the name, the rarity, the stat chip (when the
## relic buffs a stat) and the rules text, on the theme's parchment tooltip.
func _make_custom_tooltip(_for_text: String) -> Object:
	var col := VBoxContainer.new()
	col.add_theme_constant_override(&"separation", 2)
	var name_l := Label.new()
	name_l.theme_type_variation = &"LabelInk"
	name_l.text = relic_name
	name_l.add_theme_color_override(&"font_color", UiPalette.CHAR)
	col.add_child(name_l)
	var tier := Label.new()
	tier.theme_type_variation = &"LabelInkMicro"
	tier.text = "%s relic" % rarity.capitalize()
	col.add_child(tier)
	if not stats.is_empty():
		var chip := StatChip.new()
		chip.size_flags_horizontal = Control.SIZE_SHRINK_BEGIN
		chip.setup(stats)
		col.add_child(chip)
	var body := Label.new()
	body.theme_type_variation = &"LabelInkMicro"
	body.text = _description
	body.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	body.custom_minimum_size = Vector2(TIP_W, 0)
	body.add_theme_color_override(&"font_color", UiPalette.SOOT)
	col.add_child(body)
	return col


func _process(delta: float) -> void:
	if arriving and not RelicRevealTracker.is_pending(relic_id):
		# The reveal went away without landing (a scene change): just show it.
		arriving = false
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
	if arriving:
		# An empty slot waits for the relic to land.
		_draw_lip(e)
		return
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
	_draw_lip(e)


# The stat lip: an Ink edge sharing the slot's bottom outline around 2 px of
# the stat colour; two stats split it with an Ink seam.
func _draw_lip(e: float) -> void:
	if stats.is_empty():
		return
	draw_rect(Rect2(0, e - 1.0, e, float(LIP_H) + 1.0), UiPalette.INK)
	var inner: float = e - 2.0
	var n: int = mini(stats.size(), 2)
	var w: float = floorf((inner - float(n - 1)) / float(n))
	for i: int in n:
		var x: float = 1.0 + float(i) * (w + 1.0)
		var seg: float = w if i < n - 1 else inner - (x - 1.0)
		draw_rect(Rect2(x, e, seg, float(LIP_H) - 1.0), UiPalette.stat(stats[i]))
