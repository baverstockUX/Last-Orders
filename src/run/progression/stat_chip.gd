class_name StatChip
extends PanelContainer
## The stat mark (hud-and-menus.md rule 16): a small Soot plate in an Ink
## outline that says which stat an item buffs. Each stat on it is a band of
## the stat's colour down the left edge, the 16 px stat icon (fist, feather,
## eye, tankard) and, in full mode, the stat's name (or "+1 Might") in the
## stat colour. One stat gives one segment, two stats two segments side by
## side; a neutral item has no chip at all ([method setup] hides it).
##
## The chip is the same on every surface (parchment cards, oak panels, the
## Soot HUD, tooltips), so the stat colour always sits on Soot and never
## touches a rarity frame: rarity stays the frame, the oak card stays a
## neutral choice, the chip alone says the stat. Text uses the LabelMicro
## theme variation (the font switch and Text size reach it); only its colour
## is overridden.
## [codeblock]
## var chip := StatChip.new()
## card_row.add_child(chip)
## chip.setup([&"finesse"])                 # band, feather, "Finesse"
## chip.setup([&"might"], "+1 Might")       # Training: the gain in words
## chip.setup([&"might", &"finesse"], "", true)  # compact: bands and icons
## chip.setup([&"might"], "", true, true)   # slim: the band alone
## [/codeblock]

## Width of a stat's colour band, game px.
const BAND_W: int = 3
## Space between the band and the icon, and the icon and the name, game px.
const GAP: int = 2
const TEXT_GAP: int = 3
## Space between two stat segments, game px.
const SEGMENT_GAP: int = 3
## The plate's inner margin on the right and above and below the icon
## (the 1 px Ink outline included), game px.
const PAD_RIGHT: int = 4
const PAD_V: int = 2
## The label variation of the stat names.
const LABEL_VARIATION: StringName = &"LabelMicro"

## The stats shown, in order (empty: the chip is hidden).
var stats: Array[StringName] = []
## Icons only, no names (tight spots: merchant tiles, two-stat weapons).
var compact: bool = false
## The colour bands alone, no icons or names: a merchant tile whose price
## row also carries a note ("short", "haggled") and has no room for icons.
## The tile's info plate shows the full chip.
var slim: bool = false
## Greyed out with its card (a capped Training stat, a sold tile).
var dimmed: bool = false:
	set(v):
		dimmed = v
		modulate = Color(1, 1, 1, 0.5) if v else Color.WHITE

var _row: HBoxContainer
var _bands: Array[Control] = []
var _labels: Array[Label] = []


func _init() -> void:
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	size_flags_vertical = Control.SIZE_SHRINK_CENTER
	var plate := StyleBoxEmpty.new()
	plate.content_margin_left = 1
	plate.content_margin_right = PAD_RIGHT
	plate.content_margin_top = PAD_V
	plate.content_margin_bottom = PAD_V
	add_theme_stylebox_override(&"panel", plate)
	_row = HBoxContainer.new()
	_row.add_theme_constant_override(&"separation", 0)
	_row.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(_row)


## Shows [param stat_ids] (one or two stats; an empty list hides the chip).
## [param text] replaces the stat name when one stat is shown ("+1 Might");
## [param compact_mode] shows the bands and icons only; [param slim_mode]
## the bands alone.
func setup(stat_ids: Array[StringName], text: String = "", compact_mode: bool = false,
		slim_mode: bool = false) -> void:
	stats = stat_ids.duplicate()
	slim = slim_mode
	compact = compact_mode or slim_mode
	for c: Node in _row.get_children():
		_row.remove_child(c)
		c.queue_free()
	_bands.clear()
	_labels.clear()
	visible = not stats.is_empty()
	for i: int in stats.size():
		var stat: StringName = stats[i]
		if i > 0:
			# Slim bands sit side by side with only the 1 px Ink seam.
			_row.add_child(_spacer(1 if slim else SEGMENT_GAP))
		var band: Control = _spacer(BAND_W)
		_bands.append(band)
		_row.add_child(band)
		if slim:
			continue
		_row.add_child(_spacer(GAP))
		var icon := TextureRect.new()
		icon.texture = StatIcons.texture(stat)
		icon.custom_minimum_size = Vector2(StatIcons.SIZE, StatIcons.SIZE)
		icon.stretch_mode = TextureRect.STRETCH_KEEP_CENTERED
		icon.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
		icon.size_flags_vertical = Control.SIZE_SHRINK_CENTER
		icon.mouse_filter = Control.MOUSE_FILTER_IGNORE
		_row.add_child(icon)
		if compact:
			continue
		_row.add_child(_spacer(TEXT_GAP))
		var l := Label.new()
		l.theme_type_variation = LABEL_VARIATION
		l.text = text if (not text.is_empty() and stats.size() == 1) else stat_name(stat)
		l.add_theme_color_override(&"font_color", UiPalette.stat(stat))
		l.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
		l.size_flags_vertical = Control.SIZE_SHRINK_CENTER
		l.mouse_filter = Control.MOUSE_FILTER_IGNORE
		_labels.append(l)
		_row.add_child(l)
	if slim:
		# A 1 px Ink edge on the right and a band's height of an icon.
		add_theme_stylebox_override(&"panel", _plate(1))
		for band: Control in _bands:
			band.custom_minimum_size.y = StatIcons.SIZE
	elif compact and not stats.is_empty():
		# The last icon keeps 2 px of plate on its right, not the full pad.
		add_theme_stylebox_override(&"panel", _plate(GAP))
	else:
		add_theme_stylebox_override(&"panel", _plate(PAD_RIGHT))
	queue_redraw()


## The words the chip shows, for bots and accessibility ("Might",
## "+1 Might", "Might and Finesse"); empty when hidden.
func text_shown() -> String:
	var words: PackedStringArray = []
	if compact or _labels.is_empty():
		for s: StringName in stats:
			words.append(stat_name(s))
	else:
		for l: Label in _labels:
			words.append(l.text)
	return " and ".join(words)


## The width of a compact chip with [param count] stats, game px (for
## laying text out beside it before it is in the tree).
static func compact_width(count: int) -> int:
	if count <= 0:
		return 0
	return 1 + count * (BAND_W + GAP + StatIcons.SIZE) + (count - 1) * SEGMENT_GAP + GAP


## The width of a slim chip (bands alone) with [param count] stats, game px.
static func slim_width(count: int) -> int:
	if count <= 0:
		return 0
	return 1 + count * BAND_W + (count - 1) + 1


## The height of a chip at the base text size, game px.
static func base_height() -> int:
	return StatIcons.SIZE + PAD_V * 2


## A stat's display name ("Might").
static func stat_name(stat: StringName) -> String:
	return String(stat).capitalize()


func _draw() -> void:
	if stats.is_empty():
		return
	var r := Rect2(Vector2.ZERO, size)
	draw_rect(r, UiPalette.INK)
	draw_rect(r.grow(-1.0), UiPalette.STAT_GROUND)
	for i: int in mini(_bands.size(), stats.size()):
		var band: Control = _bands[i]
		var x: float = _row.position.x + band.position.x
		draw_rect(Rect2(x, 1.0, float(BAND_W), size.y - 2.0), UiPalette.stat(stats[i]))
		# A 1 px Ink seam closes a second band off from the first segment.
		if i > 0:
			draw_rect(Rect2(x - 1.0, 1.0, 1.0, size.y - 2.0), UiPalette.INK)


func _notification(what: int) -> void:
	if what == NOTIFICATION_RESIZED or what == NOTIFICATION_SORT_CHILDREN:
		queue_redraw()


func _spacer(w: int) -> Control:
	var c := Control.new()
	c.custom_minimum_size = Vector2(w, 0)
	c.mouse_filter = Control.MOUSE_FILTER_IGNORE
	return c


static func _plate(right: int) -> StyleBoxEmpty:
	var plate := StyleBoxEmpty.new()
	plate.content_margin_left = 1
	plate.content_margin_right = right
	plate.content_margin_top = PAD_V
	plate.content_margin_bottom = PAD_V
	return plate
