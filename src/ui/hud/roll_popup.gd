class_name RollPopup
extends Control
## One piece of combat text above the player (hud-and-menus.md rule 4; art
## bible 4.3 and 7): a crit ("NAT 20! CRIT" in Spark beside the hand-drawn
## 8-ray crit star), a fumble (a cracked die and "FUMBLE" in Pewter), a plain
## roll number, LEVEL UP (Straw beside the Honey and Straw chevron: Gold,
## Spark and the starburst belong to crits alone) or a save card.
##
## The save card is the HUD's chamfered oak tag with brass studs on its oak
## ends: a 16 px die, what the save was against, then the natural roll, each
## modifier as a small oak tag with its stat icon and signed value, the
## total against the DC, the verdict word and a 2 px tick or cross.
##
## Text takes its size from theme type variations only (round 3 decision 1),
## so the font switch and the Text size setting reach it: crits Number,
## LEVEL UP Body, rolls HUD, save cards Micro (hud-and-menus.md rule 1).
##
## The popup never moves itself sideways and never scales: [Hud] places it
## with [PopupStack] from its fixed [member size] and [method rise_px_now],
## so stacked popups never overlap. It fades in, rises in whole pixels, fades
## out and frees itself. Reduce motion: no rise and no die drop. Roll speed
## scales the entrance (Instant shows it at once).
## [codeblock]
## var p := RollPopup.new()
## layer.add_child(p)
## p.play(&"crit", "NAT 20! CRIT", 0.8)
## p.play_save(RollText.save_parts(result), result.success, 1.2)
## [/codeblock]

## &"crit", &"fumble", &"plain", &"save_ok", &"save_fail", &"level".
var style: StringName = &"plain"
## How far the popup rises over its life, in px.
var rise_px: int = 12
## Entrance time in seconds (before the Roll speed factor).
var pop_s: float = 0.12
## Roll speed factor (balance.ui.roll_speed_factors: 1, 0.5 or 0).
var speed_factor: float = 1.0
## Reduce flashing (kept for callers; the popups have no flash frames).
var reduce_flashing: bool = false
## When true, nothing rises or drops (Reduce motion).
var reduce_motion: bool = false
## Colour-blind safe palette.
var safe_palette: bool = false
## Seconds this popup has been alive.
var age: float = 0.0
## Total life in seconds.
var life_s: float = 0.8

## Size of the die on fumble popups and save cards (art bible 7: 16 x 16
## near the player).
const DIE_SIZE: int = 16
## Size of the crit star and the LEVEL UP chevron.
const GLYPH_PX: int = 16
## Size of the save card's tick and cross.
const MARK_PX: int = 12
## Size of a stat icon in a modifier tag.
const STAT_PX: int = 9
## Padding inside the save card (left, top, right, bottom): the 5 px oak
## ends plus air, the 3 px top and bottom frame plus air.
const CARD_PAD := Vector4i(8, 4, 8, 4)
## Gap between a die or glyph and the text beside it, and between the parts
## of the card's sum line.
const ICON_GAP: int = 3
## Padding inside a modifier tag (left and right of its content).
const TAG_PAD: int = 4
## Theme type variation per popup kind.
## Crits take the Number role (pixel figures at 2x in the pixel style):
## the blackletter Heading face is for names and titles, not for numbers
## (art bible 7.5).
const VARIATIONS: Dictionary[StringName, StringName] = {
	&"crit": &"LabelNumber", &"level": &"LabelBody", &"fumble": &"LabelHud", &"plain": &"LabelHud",
	&"save_ok": &"LabelMicro", &"save_fail": &"LabelMicro",
}
## Stat icon file stems by stat id.
const STAT_ICONS: Dictionary[StringName, String] = {
	&"might": "icon_stat-might_9x9", &"finesse": "icon_stat-finesse_9x9",
	&"wits": "icon_stat-wits_9x9", &"charm": "icon_stat-charm_9x9",
}

var _label: Label
var _die: D20Glyph
var _drop: int = 0
# Modifier tag rects on the save card, drawn as oak tags under their parts.
var _tag_rects: Array[Rect2] = []


func _init() -> void:
	mouse_filter = Control.MOUSE_FILTER_IGNORE


## Builds a popup of [param kind] (not a save card) showing [param text] for
## [param p_life_s] seconds. Sets [member size]; [Hud] positions it.
func play(kind: StringName, text: String, p_life_s: float) -> void:
	_begin(kind, p_life_s)
	_label = _world_label(text, variation_for(kind), _colour())
	var lsize: Vector2 = _label.get_combined_minimum_size().ceil()
	var x: int = 0
	var h: int = int(lsize.y)
	var glyph: Control = null
	if kind == &"crit" or kind == &"level":
		var tr := TextureRect.new()
		tr.texture = HudArt.sprite("icon_crit-star_16x16" if kind == &"crit" else "icon_level-up_16x16")
		tr.stretch_mode = TextureRect.STRETCH_KEEP
		tr.mouse_filter = Control.MOUSE_FILTER_IGNORE
		tr.size = Vector2(GLYPH_PX, GLYPH_PX)
		add_child(tr)
		glyph = tr
		x = GLYPH_PX + ICON_GAP
		h = maxi(h, GLYPH_PX)
	elif kind == &"fumble":
		_die = _make_die(&"fumble", 1)
		glyph = _die
		x = DIE_SIZE + ICON_GAP
		h = maxi(h, DIE_SIZE)
		if not reduce_motion:
			_drop = 2
	size = Vector2(x + int(lsize.x), h)
	_label.position = Vector2(x, (h - int(lsize.y)) / 2)
	if glyph != null:
		glyph.position = Vector2(0, (h - int(glyph.size.y)) / 2)
	custom_minimum_size = size
	_update_visuals()


## Builds the save card from [param parts] ([method RollText.save_parts])
## for a save that [param success]ed or failed, shown [param p_life_s] s.
func play_save(parts: Dictionary, success: bool, p_life_s: float) -> void:
	_begin(&"save_ok" if success else &"save_fail", p_life_s)
	var plain: Color = UiPalette.readable_on(UiPalette.CANDLE, UiPalette.SOOT)
	var header: Label = _card_label(str(parts.get("header", "")), UiPalette.readable_on(UiPalette.BONE, UiPalette.SOOT))
	# The sum line: natural, modifier tags, total and DC, verdict, mark.
	var row: Array[Control] = []
	var gaps: Array[int] = []
	row.append(_card_label(str(parts.get("natural", "")), plain))
	gaps.append(ICON_GAP)
	var tag_parts: Array = parts.get("tags", [])
	var tag_ranges: Array[Vector2i] = []
	for t: Variant in tag_parts:
		var tag: Dictionary = t
		var first: int = row.size()
		var stat: StringName = StringName(tag.get("stat", &""))
		if STAT_ICONS.has(stat):
			var icon := TextureRect.new()
			icon.texture = HudArt.sprite(STAT_ICONS[stat])
			icon.stretch_mode = TextureRect.STRETCH_KEEP
			icon.mouse_filter = Control.MOUSE_FILTER_IGNORE
			icon.size = Vector2(STAT_PX, STAT_PX)
			add_child(icon)
			row.append(icon)
			gaps.append(2)
		row.append(_card_label(str(tag.get("text", "")), plain))
		gaps.append(ICON_GAP)
		tag_ranges.append(Vector2i(first, row.size() - 1))
	row.append(_card_label(str(parts.get("sum", "")), plain))
	gaps.append(ICON_GAP + 1)
	var verdict_col: Color = UiPalette.readable_on(_colour(), UiPalette.SOOT)
	row.append(_card_label(str(parts.get("verdict", "")), verdict_col))
	gaps.append(ICON_GAP)
	var mark := TextureRect.new()
	mark.texture = HudArt.sprite("icon_save-tick_12x12" if success else "icon_save-cross_12x12", _mark_swaps(success))
	mark.stretch_mode = TextureRect.STRETCH_KEEP
	mark.mouse_filter = Control.MOUSE_FILTER_IGNORE
	mark.size = Vector2(MARK_PX, MARK_PX)
	add_child(mark)
	row.append(mark)
	gaps.append(0)
	# Measure: every part's width, the tags' padding, the row height.
	var widths: Array[int] = []
	var row_h: int = MARK_PX
	for c: Control in row:
		var sz: Vector2 = c.get_combined_minimum_size().ceil() if c is Label else c.size
		widths.append(int(sz.x))
		row_h = maxi(row_h, int(sz.y))
	var tag_h: int = maxi(row_h, STAT_PX + 6)
	row_h = tag_h
	var head_h: int = int(header.get_combined_minimum_size().ceil().y)
	var head_w: int = int(header.get_combined_minimum_size().ceil().x)
	var row_w: int = 0
	for i: int in row.size():
		row_w += widths[i] + gaps[i]
		for r: Vector2i in tag_ranges:
			if r.x == i:
				row_w += TAG_PAD
			if r.y == i:
				row_w += TAG_PAD
	var content_w: int = maxi(head_w, row_w)
	var content_h: int = head_h + 1 + row_h
	var inner_h: int = maxi(content_h, DIE_SIZE)
	size = Vector2(CARD_PAD.x + DIE_SIZE + ICON_GAP + 1 + content_w + CARD_PAD.z, CARD_PAD.y + inner_h + CARD_PAD.w)
	custom_minimum_size = size
	_die = _make_die(&"bone", 0)
	_die.position = Vector2(CARD_PAD.x, CARD_PAD.y + (inner_h - DIE_SIZE) / 2)
	var left: int = CARD_PAD.x + DIE_SIZE + ICON_GAP + 1
	var top: int = CARD_PAD.y + (inner_h - content_h) / 2
	header.position = Vector2(left, top)
	var row_top: int = top + head_h + 1
	var x: int = left
	_tag_rects.clear()
	var tag_start: int = 0
	for i: int in row.size():
		for r: Vector2i in tag_ranges:
			if r.x == i:
				tag_start = x
				x += TAG_PAD
		var c: Control = row[i]
		var ch: int = int(c.get_combined_minimum_size().ceil().y) if c is Label else int(c.size.y)
		c.position = Vector2(x, row_top + (row_h - ch) / 2)
		x += widths[i]
		for r: Vector2i in tag_ranges:
			if r.y == i:
				x += TAG_PAD
				_tag_rects.append(Rect2(tag_start, row_top, x - tag_start, row_h))
		x += gaps[i]
	queue_redraw()
	_update_visuals()


## Theme type variation for popup [param kind] (round 3 decision 1).
static func variation_for(kind: StringName) -> StringName:
	return VARIATIONS.get(kind, &"LabelHud")


## True for the save card kinds (drawn on the HUD's oak card).
static func is_card(kind: StringName) -> bool:
	return kind == &"save_ok" or kind == &"save_fail"


## Text role of popup [param kind] (crits Number, LEVEL UP Body, rolls
## HUD, save cards Micro; hud-and-menus.md rule 1).
static func role_for(kind: StringName) -> StringName:
	return UiThemeBuilder.TYPE_ROLES.get(variation_for(kind), &"hud")


## Font size of popup [param kind] at text size [param pct] in font
## [param style] (the live one when empty). Smooth: crits 18, LEVEL UP 13,
## rolls 12, save cards 11. The pixel fonts snap Body, HUD and Micro to the
## same 1x size, so there LEVEL UP stands out by its chevron and colour.
## The theme applies it; this is for checks.
static func font_size_for(kind: StringName, pct: int = 100, style: StringName = &"") -> int:
	return UiThemeBuilder.role_size(role_for(kind), pct, style)


## Seconds the entrance takes at the current Roll speed.
func entrance_s() -> float:
	return pop_s * clampf(speed_factor, 0.0, 1.0)


## How far the popup has risen so far, in whole px (0 with Reduce motion).
func rise_px_now() -> float:
	if reduce_motion or life_s <= 0.0:
		return 0.0
	var t: float = clampf((age - entrance_s()) / maxf(life_s - entrance_s(), 0.05), 0.0, 1.0)
	# Quick start, gentle finish (ease out), in whole pixels.
	return floorf(rise_px * (1.0 - (1.0 - t) * (1.0 - t)))


## Fades the popup out within [param s] seconds (pushed off the stack).
func expire(s: float = 0.12) -> void:
	life_s = minf(life_s, age + maxf(s, 0.0))


## True once the popup has run its life.
func finished() -> bool:
	return age >= life_s


func _process(delta: float) -> void:
	age += delta
	_update_visuals()
	if finished():
		queue_free()


func _begin(kind: StringName, p_life_s: float) -> void:
	style = kind
	life_s = maxf(p_life_s, 0.2)
	age = 0.0
	modulate.a = 0.0 if entrance_s() > 0.0 else 1.0


func _update_visuals() -> void:
	var a: float = 1.0
	var e: float = entrance_s()
	if e > 0.0 and age < e:
		a = age / e
	var fade_from: float = life_s * 0.65
	if age > fade_from:
		a = minf(a, 1.0 - (age - fade_from) / maxf(life_s - fade_from, 0.01))
	modulate.a = clampf(a, 0.0, 1.0)
	if _die != null and _drop > 0:
		var d: int = _drop if age < e * 0.5 else 0
		var base_y: float = floorf((size.y - DIE_SIZE) / 2.0)
		_die.position.y = base_y - d


func _draw() -> void:
	if style == &"fumble":
		# Art round 5 ([lane:combat]): the glancing blow's Pewter word and
		# cracked die sit on a Soot plate with an Ink edge, so they read on
		# bare brick (art bible 7: world text over a busy wall gets a plate).
		var plate: Rect2 = fumble_plate(size)
		draw_rect(plate.grow(1.0), UiPalette.INK)
		draw_rect(plate, UiPalette.SOOT)
		return
	if not is_card(style):
		return
	draw_style_box(HudArt.card_style(), Rect2(Vector2.ZERO, size))
	# Brass studs on the oak ends, at the card's vertical middle.
	var stud: Texture2D = HudArt.card_stud()
	var sy: float = floorf((size.y - 3.0) / 2.0)
	draw_texture(stud, Vector2(1, sy))
	draw_texture(stud, Vector2(size.x - 4.0, sy))
	for r: Rect2 in _tag_rects:
		draw_style_box(UiKit.nine(&"panel-tag_normal"), r)


## Art round 5: padding of the fumble word's Soot plate, px (x, y).
const FUMBLE_PLATE_PAD := Vector2(3, 2)


## Art round 5: the fumble word's Soot plate for a popup of [param content]
## size: the content plus [constant FUMBLE_PLATE_PAD] all round, on whole px.
static func fumble_plate(content: Vector2) -> Rect2:
	return Rect2(-FUMBLE_PLATE_PAD, content + FUMBLE_PLATE_PAD * 2.0).abs()


# Text over the game world: the kind's theme variation (no font or size
# override). A pixel font gets the theme's crisp 1 px Ink drop shadow (an
# engine outline lands one font pixel off on it); the smooth font an Ink
# outline and a soft drop shadow.
func _world_label(text: String, variation: StringName, colour: Color) -> Label:
	var l := Label.new()
	l.mouse_filter = Control.MOUSE_FILTER_IGNORE
	l.theme_type_variation = variation
	l.text = text
	l.add_theme_color_override(&"font_color", UiPalette.readable_on(colour, UiPalette.SOOT))
	var role: StringName = UiThemeBuilder.TYPE_ROLES.get(variation, &"hud")
	if UiFonts.is_pixel(role, UiFonts.live_style()):
		l.add_theme_constant_override(&"outline_size", 0)
		l.add_theme_color_override(&"font_shadow_color", UiPalette.INK)
		l.add_theme_constant_override(&"shadow_offset_x", 1)
		l.add_theme_constant_override(&"shadow_offset_y", 1)
		l.add_theme_constant_override(&"shadow_outline_size", 0)
		add_child(l)
		return l
	l.add_theme_color_override(&"font_outline_color", UiPalette.INK)
	l.add_theme_constant_override(&"outline_size", UiThemeBuilder.WORLD_OUTLINE + 1)
	l.add_theme_color_override(&"font_shadow_color", Color(UiPalette.INK, 0.6))
	l.add_theme_constant_override(&"shadow_offset_x", 0)
	l.add_theme_constant_override(&"shadow_offset_y", 2)
	l.add_theme_constant_override(&"shadow_outline_size", UiThemeBuilder.WORLD_OUTLINE + 1)
	add_child(l)
	return l


# Text on the save card's Soot: Micro, its own colour, no outline.
func _card_label(text: String, colour: Color) -> Label:
	var l := Label.new()
	l.mouse_filter = Control.MOUSE_FILTER_IGNORE
	l.theme_type_variation = &"LabelMicro"
	l.text = text
	l.add_theme_color_override(&"font_color", colour)
	l.add_theme_constant_override(&"outline_size", 0)
	add_child(l)
	return l


func _make_die(look: StringName, face: int) -> D20Glyph:
	var d := D20Glyph.new()
	d.die_size = DIE_SIZE
	d.custom_minimum_size = Vector2(DIE_SIZE, DIE_SIZE)
	d.size = Vector2(DIE_SIZE, DIE_SIZE)
	d.face = face
	d.look = look
	add_child(d)
	return d


# Colour-blind palette: the tick and cross take the safe success and
# failure colours (their shapes already differ).
func _mark_swaps(success: bool) -> Dictionary:
	if not safe_palette:
		return {}
	if success:
		return {UiPalette.LICHEN: UiPalette.semantic(&"success", true)}
	return {UiPalette.EMBER_RED: UiPalette.semantic(&"failure", true)}


func _colour() -> Color:
	match style:
		&"crit":
			return UiPalette.semantic(&"crit_hi", safe_palette)
		&"level":
			return UiPalette.STRAW
		&"fumble":
			return UiPalette.semantic(&"fumble", safe_palette)
		&"save_ok":
			return UiPalette.semantic(&"success", safe_palette)
		&"save_fail":
			return UiPalette.semantic(&"failure", safe_palette)
	return UiPalette.CANDLE
