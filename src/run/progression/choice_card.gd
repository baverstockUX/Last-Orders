class_name ChoiceCard
extends Button
## One card of the level-up, Training and Spoils panels, built from the UI
## kit (art bible 7): the kit card frame of its rarity (square iron,
## notched steel, gilded with a gem, horned, leafy, thorned), or the neutral
## oak card ([OakCard]) for a choice with no rarity (Training stats, Skip),
## lit while it is focused or hovered, with the shared focus ring around it;
## a dark inset slot of one size for every card holding the 1x pixel icon;
## the name in dark ink (a long name wraps and pushes the rules text down);
## a brass divider; the rules text and a footer (stacks "1 of 3", or the
## rarity). Above the footer, a [StatChip] names the stat the item buffs
## (hud-and-menus.md rule 16; none for a neutral item): the stat colour sits
## on the chip, never on the frame, so the frame keeps meaning rarity.
## Disabled cards use the greyed kit frame. Text sizes come from the
## theme variations only (LabelInk, LabelInkMicro), so the font switch
## reaches them. A Button, so keyboard, gamepad, mouse and touch all select and
## press it. Nothing scales: focus is told by the lit frame and the ring.
## [codeblock]
## var c := ChoiceCard.new()
## row.add_child(c)
## c.setup("Keen Edge", "+8% damage.", Vector2(132, 184))
## c.rarity = "rare"
## c.icon_texture = IconLibrary.texture_or_fallback(&"perk", "keen_edge")
## c.set_stats(StatTags.of(GameData.db).for_entry(GameData.db.perk("keen_edge")))
## [/codeblock]

## Content margins inside the kit card frame (the frame's corner trims sit
## in its 16 px slices), game px.
const PAD := Vector4(12, 12, 12, 10)
## Height of the row that holds the icon slot, so names line up across cards
## whatever the icon size.
const SLOT_ROW: int = 32
## The inset slot is the icon plus this many px on every side (the kit inset
## frame is 3 px deep), and never smaller than [constant SLOT_MIN], so a
## 12 px glyph, a 16 px stat icon and a 24 px item icon share one slot size
## in a row.
const SLOT_PAD: int = 4
const SLOT_MIN: int = 32

## Card rarity, one of [constant UiKit.RARITIES], or [constant OakCard.RARITY]
## for a neutral choice; picks the frame.
var rarity: String = "common":
	set(v):
		rarity = v
		_apply_frame()
## The pixel icon shown in the slot (24 px item icon, 16 px stat icon or a
## 12 px glyph), drawn at 1x.
var icon_texture: Texture2D:
	set(v):
		icon_texture = v
		_apply_icon()
## The stat a Training card raises ("" for other cards); kept for callers.
var stat_name: String = ""
## Footer text; see [method set_footer].
var footer: String = ""
## Shows a small bone d20 in the top corner (relics that touch the dice).
var dice_badge: bool = false:
	set(v):
		dice_badge = v
		if _badge != null:
			_badge.visible = v

var _col: VBoxContainer
var _slot: PanelContainer
var _icon: TextureRect
var _name_label: Label
var _body_label: Label
var _foot_label: Label
var _badge: D20Glyph
var _chip_row: CenterContainer
var _chip: StatChip
var _lit: bool = false
var _cost_label: Label
var _family_row: HBoxContainer
var _family_pip: Panel
var _family_label: Label
var _family_arrow: Control
var _family_after: Label
var _family_raw: String = ""


## Fills the card with [param title] and [param body]. [param card_size] in
## game px.
func setup(title: String, body: String, card_size: Vector2) -> void:
	custom_minimum_size = card_size
	size = card_size
	focus_mode = Control.FOCUS_ALL
	accessibility_name = title
	text = ""
	_col = VBoxContainer.new()
	_col.set_anchors_preset(Control.PRESET_FULL_RECT)
	_col.offset_left = PAD.x
	_col.offset_top = PAD.y
	_col.offset_right = -PAD.z
	_col.offset_bottom = -PAD.w
	_col.add_theme_constant_override(&"separation", 2)
	_col.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(_col)
	var slot_row := CenterContainer.new()
	slot_row.custom_minimum_size = Vector2(0, SLOT_ROW)
	slot_row.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_col.add_child(slot_row)
	_slot = PanelContainer.new()
	_slot.theme_type_variation = &"PanelInset"
	_slot.mouse_filter = Control.MOUSE_FILTER_IGNORE
	# The icon sits exactly in the slot: no panel content margins.
	var inset: StyleBox = UiKit.nine(&"panel-inset_normal")
	_slot.add_theme_stylebox_override(&"panel", inset)
	slot_row.add_child(_slot)
	_icon = TextureRect.new()
	_icon.stretch_mode = TextureRect.STRETCH_KEEP_CENTERED
	_icon.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	_icon.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_slot.add_child(_icon)
	_name_label = _label(title, &"LabelInk", UiPalette.CHAR)
	_col.add_child(_name_label)
	var rule := HSeparator.new()
	rule.mouse_filter = Control.MOUSE_FILTER_IGNORE
	rule.add_theme_constant_override(&"separation", 5)
	_col.add_child(rule)
	_body_label = _label(body, &"LabelInkMicro", UiPalette.SOOT)
	_col.add_child(_body_label)
	# The cost side of a trade-off, in Blood ink under the gain
	# (design/gdd/scorecard/builds.md: the cost reads as clearly as the gain).
	_cost_label = _label("", &"LabelInkMicro", UiPalette.BLOOD)
	_cost_label.visible = false
	_col.add_child(_cost_label)
	# The spare height goes under the cost, so the rules text and the cost
	# read from the top and the family, mark and footer sit on the bottom.
	var spare := Control.new()
	spare.size_flags_vertical = Control.SIZE_EXPAND_FILL
	spare.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_col.add_child(spare)
	# The build family tag: a pip in the family colour and its set progress.
	_family_row = HBoxContainer.new()
	_family_row.alignment = BoxContainer.ALIGNMENT_CENTER
	_family_row.add_theme_constant_override(&"separation", 3)
	_family_row.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_family_row.visible = false
	_col.add_child(_family_row)
	_family_pip = Panel.new()
	_family_pip.custom_minimum_size = Vector2(7, 7)
	_family_pip.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	_family_pip.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_family_row.add_child(_family_pip)
	_family_label = _label("", &"LabelInkMicro", UiPalette.DARK_OAK)
	_family_label.autowrap_mode = TextServer.AUTOWRAP_OFF
	_family_row.add_child(_family_label)
	# "3 > 4" reads as a drawn arrow between two labels (the pixel font has
	# no arrow glyph): label, arrow, label.
	_family_arrow = Control.new()
	_family_arrow.custom_minimum_size = Vector2(8, 7) * _arrow_unit()
	_family_arrow.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	_family_arrow.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_family_arrow.visible = false
	_family_arrow.draw.connect(_draw_family_arrow)
	_family_row.add_child(_family_arrow)
	_family_after = _label("", &"LabelInkMicro", UiPalette.DARK_OAK)
	_family_after.autowrap_mode = TextServer.AUTOWRAP_OFF
	_family_after.visible = false
	_family_row.add_child(_family_after)
	_chip_row = CenterContainer.new()
	_chip_row.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_chip_row.visible = false
	_col.add_child(_chip_row)
	_chip = StatChip.new()
	_chip_row.add_child(_chip)
	_foot_label = _label(footer, &"LabelInkMicro", UiPalette.DARK_OAK)
	# One short line ("UNCOMMON  1 of 1"): never wrapped, so a long
	# description at a large Text size cannot push half of it off the card.
	_foot_label.autowrap_mode = TextServer.AUTOWRAP_OFF
	# It stays at the Text size 100% size: at 150% the full-size line
	# would fill the card from frame to frame.
	var foot_style: StringName = UiFonts.live_style()
	if UiFonts.is_pixel(&"micro", foot_style, 100):
		_foot_label.add_theme_font_override(&"font", UiFonts.font_for(&"micro", foot_style, 100))
		_foot_label.add_theme_font_size_override(&"font_size", UiThemeBuilder.role_size(&"micro", 100, foot_style))
	_col.add_child(_foot_label)
	_badge = D20Glyph.new()
	_badge.die_size = 16
	_badge.face = 0
	_badge.position = Vector2(card_size.x - PAD.z - 18, PAD.y + 2)
	_badge.visible = dice_badge
	add_child(_badge)
	focus_entered.connect(_refresh_lit)
	focus_exited.connect(_refresh_lit)
	mouse_entered.connect(func() -> void:
		if not disabled:
			grab_focus()
		_refresh_lit())
	mouse_exited.connect(_refresh_lit)
	_apply_frame()
	_apply_icon()


# A wrapped, centred ink label: [param variation] sets its size (the font
# switch reaches it), [param ink] its colour on the card face.
func _label(text_value: String, variation: StringName, ink: Color) -> Label:
	var l := Label.new()
	l.theme_type_variation = variation
	l.text = text_value
	l.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	l.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	l.set_meta(&"ink", ink)
	l.add_theme_color_override(&"font_color", ink)
	l.mouse_filter = Control.MOUSE_FILTER_IGNORE
	return l


## The height, in game px, the card needs to show all of its text at
## [param width] (its frame padding included), measured from the fonts so it
## is right before the next layout pass. Larger Text sizes need more.
func content_height(width: float) -> float:
	var inner: float = width - PAD.x - PAD.z
	var sep: float = float(_col.get_theme_constant(&"separation"))
	var h: float = PAD.y + PAD.w
	var shown: int = 0
	for child: Node in _col.get_children():
		var c := child as Control
		if c == null or not c.visible:
			continue
		shown += 1
		var l := c as Label
		if l != null and l.autowrap_mode != TextServer.AUTOWRAP_OFF:
			h += _wrapped_height(l, inner)
		else:
			h += c.get_combined_minimum_size().y
	return h + sep * maxf(shown - 1, 0)


## The narrowest the card can be, in game px, and still hold its widest
## part that cannot wrap (the stat mark, the footer line), frame padding
## included. Larger Text sizes need more.
func content_width() -> float:
	return _col.get_combined_minimum_size().x + PAD.x + PAD.z


# Height of wrapped label [param l] at [param width]: its lines at the
# font's height plus the theme's spacing between them.
static func _wrapped_height(l: Label, width: float) -> float:
	if l.text.is_empty():
		return 0.0
	var f: Font = l.get_theme_font(&"font")
	var fs: int = l.get_theme_font_size(&"font_size")
	var line_h: float = f.get_height(fs)
	var block: float = f.get_multiline_string_size(l.text, HORIZONTAL_ALIGNMENT_CENTER, width, fs).y
	var lines: int = maxi(1, roundi(block / line_h))
	return line_h * lines + float(l.get_theme_constant(&"line_spacing")) * (lines - 1)


## Changes the card's size after [method setup] (a narrower row).
func resize_card(card_size: Vector2) -> void:
	custom_minimum_size = card_size
	size = card_size
	if _badge != null:
		_badge.position = Vector2(card_size.x - PAD.z - 18, PAD.y + 2)


## Shows the stat mark for [param stat_ids] above the footer (one or two
## stats; an empty list shows none). [param text] replaces the stat's name
## ("+1 Might" on a Training card). The stats join the accessibility name.
func set_stats(stat_ids: Array[StringName], text: String = "") -> void:
	if _chip == null:
		return
	_chip.setup(stat_ids, text)
	_chip_row.visible = not stat_ids.is_empty()
	var base: String = title_text()
	accessibility_name = base if stat_ids.is_empty() else "%s, %s" % [base, _chip.text_shown()]
	_tint_text()


## The stats the card's mark shows (empty for a neutral card).
func stats_shown() -> Array[StringName]:
	var none: Array[StringName] = []
	return _chip.stats if _chip != null and _chip_row.visible else none


## The stat mark (for bots, tests and evidence).
func stat_chip() -> StatChip:
	return _chip


## Shows the build side of the card (design/gdd/scorecard/builds.md):
## [param cost] in Blood ink under the rules text ("" hides it; the body
## should then not repeat it), and the family tag [param family_text]
## ("GAMBLER 1>2 SET") with a pip of [param family_colour] ("" hides it).
func set_build(cost: String, family_text: String, family_colour: Color) -> void:
	if _cost_label == null:
		return
	# One sentence after "Cost:": its first word in lower case (not a
	# number or a name in capitals).
	var shown: String = cost
	if shown.length() > 1 and shown[1] == shown[1].to_lower() and shown[0] != shown[0].to_lower():
		shown = shown[0].to_lower() + shown.substr(1)
	_cost_label.text = "Cost: " + shown if cost != "" else ""
	_cost_label.visible = cost != ""
	_family_row.visible = family_text != ""
	_family_raw = family_text
	var m: RegExMatch = RegEx.create_from_string("^(.*?)(\\d+)>(\\d+)(.*)$").search(family_text)
	if m != null:
		_family_label.text = m.get_string(1) + m.get_string(2)
		_family_after.text = m.get_string(3) + m.get_string(4)
	else:
		_family_label.text = family_text
		_family_after.text = ""
	_family_arrow.visible = m != null
	_family_after.visible = m != null
	var pip := StyleBoxFlat.new()
	# A pale family colour vanishes on parchment: those swatches take Gold.
	pip.bg_color = family_colour if family_colour.get_luminance() < 0.72 else UiPalette.GOLD
	pip.border_color = UiPalette.INK
	pip.set_border_width_all(1)
	_family_pip.add_theme_stylebox_override(&"panel", pip)
	var parts: PackedStringArray = [title_text()]
	if family_text != "":
		parts.append(family_text.to_lower())
	if cost != "":
		parts.append("cost " + cost)
	accessibility_name = ", ".join(parts)


## The cost line as shown ("" when none), for bots and tests.
func cost_text() -> String:
	return _cost_label.text if _cost_label != null else ""


## The family tag as shown ("" when none), for bots and tests.
func family_text() -> String:
	return _family_raw if _family_label != null and _family_row.visible else ""


# A 6 x 5 (font px) arrow in the family ink: shaft and head, whole pixels.
func _draw_family_arrow() -> void:
	var c: Color = _family_label.get_theme_color(&"font_color") if _family_label != null else UiPalette.DARK_OAK
	# One arrow pixel is one pixel of the pixel font (Jersey 10: an em of
	# 10 font pixels), so it matches the strokes beside it at any Text size.
	var u: float = _arrow_unit()
	var y: float = floorf(_family_arrow.size.y * 0.5 / u) * u
	_family_arrow.draw_rect(Rect2(u, y, 5.0 * u, u), c)
	_family_arrow.draw_rect(Rect2(4.0 * u, y - 2.0 * u, u, 5.0 * u), c)
	_family_arrow.draw_rect(Rect2(5.0 * u, y - u, u, 3.0 * u), c)
	_family_arrow.draw_rect(Rect2(6.0 * u, y, u, u), c)


func _arrow_unit() -> float:
	var fs: int = _family_label.get_theme_font_size(&"font_size") if _family_label != null else 10
	return maxf(1.0, roundf(float(fs) / 10.0))


## Height of the rules text at the card's current width, px.
func body_height() -> float:
	return _body_label.get_minimum_size().y if _body_label != null else 0.0


## Holds the rules text at least [param h] px tall, so cards in a row start
## their cost lines on one baseline. On a card with a cost the rules text
## sits at the foot of that height, straight above its cost, so gain and
## cost read as one block on every card (screens round 3).
func hold_body_height(h: float) -> void:
	if _body_label != null:
		_body_label.custom_minimum_size.y = h
		_body_label.vertical_alignment = VERTICAL_ALIGNMENT_BOTTOM if _cost_label.visible else VERTICAL_ALIGNMENT_TOP


## Height of the stat mark row, px (0 when the card shows none).
func chip_height() -> float:
	return _chip_row.get_combined_minimum_size().y if _chip_row != null and _chip_row.visible else 0.0


## Keeps [param h] px for the stat mark row even on a card with no mark, so
## the family tags and footers of a row line up (screens round 3).
func reserve_chip_height(h: float) -> void:
	if _chip_row == null or _chip_row.visible or h <= 0.0:
		return
	_chip_row.custom_minimum_size.y = h
	_chip_row.visible = true
	_chip.visible = false


## Updates the footer line ("" hides it, so a card with no footer keeps
## no empty line at its foot).
func set_footer(text_value: String) -> void:
	footer = text_value
	if _foot_label != null:
		_foot_label.text = text_value
		_foot_label.visible = text_value != ""


## The card's name as shown (for bots and accessibility checks).
func title_text() -> String:
	return _name_label.text if _name_label != null else ""


## Re-reads [member BaseButton.disabled] (greyed frame and ink); call it
## after changing [member BaseButton.disabled].
func refresh_look() -> void:
	_refresh_lit()


## True while the card shows its lit frame (focused or hovered and enabled).
func is_lit() -> bool:
	return _lit


func _apply_frame() -> void:
	# The oak card keeps CardCommon's focus ring, ink and disabled frame.
	theme_type_variation = UiKit.card_type(rarity)
	if OakCard.is_oak(rarity):
		OakCard.dress(self)
	else:
		for state: StringName in [&"hover", &"pressed", &"hover_pressed"]:
			remove_theme_stylebox_override(state)
	_refresh_lit()


func _apply_icon() -> void:
	if _icon == null:
		return
	_icon.texture = icon_texture
	var edge: int = 0 if icon_texture == null else maxi(int(icon_texture.get_width()), int(icon_texture.get_height()))
	var side: int = maxi(edge + SLOT_PAD * 2, SLOT_MIN)
	_slot.custom_minimum_size = Vector2(side, side)
	_icon.custom_minimum_size = Vector2(edge, edge)
	_slot.visible = icon_texture != null


func _refresh_lit() -> void:
	var lit: bool = not disabled and (has_focus() or is_hovered())
	_lit = lit
	if lit:
		add_theme_stylebox_override(&"normal", OakCard.frame(rarity, true))
	elif OakCard.is_oak(rarity):
		add_theme_stylebox_override(&"normal", OakCard.style(false))
	else:
		remove_theme_stylebox_override(&"normal")
	_tint_text()


func _tint_text() -> void:
	if _name_label == null:
		return
	var dim: bool = disabled
	if _chip != null:
		_chip.dimmed = dim
	for l: Label in [_name_label, _body_label, _foot_label, _cost_label, _family_label, _family_after]:
		if dim:
			l.add_theme_color_override(&"font_color", UiPalette.readable_on(UiPalette.DUSK, UiKit.surface(&"card_disabled")))
		else:
			l.add_theme_color_override(&"font_color", l.get_meta(&"ink", UiPalette.SOOT) as Color)
