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
## rarity). Disabled cards use the greyed kit frame. Text sizes come from the
## theme variations only (LabelInk, LabelInkMicro), so the font switch
## reaches them. A Button, so keyboard, gamepad, mouse and touch all select and
## press it. Nothing scales: focus is told by the lit frame and the ring.
## [codeblock]
## var c := ChoiceCard.new()
## row.add_child(c)
## c.setup("Keen Edge", "+8% damage.", Vector2(132, 184))
## c.rarity = "rare"
## c.icon_texture = IconLibrary.texture_or_fallback(&"perk", "keen_edge")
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
var _lit: bool = false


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
	_body_label.size_flags_vertical = Control.SIZE_EXPAND_FILL
	_col.add_child(_body_label)
	_foot_label = _label(footer, &"LabelInkMicro", UiPalette.DARK_OAK)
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


## Changes the card's size after [method setup] (a narrower row).
func resize_card(card_size: Vector2) -> void:
	custom_minimum_size = card_size
	size = card_size
	if _badge != null:
		_badge.position = Vector2(card_size.x - PAD.z - 18, PAD.y + 2)


## Updates the footer line.
func set_footer(text_value: String) -> void:
	footer = text_value
	if _foot_label != null:
		_foot_label.text = text_value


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
	for l: Label in [_name_label, _body_label, _foot_label]:
		if dim:
			l.add_theme_color_override(&"font_color", UiPalette.readable_on(UiPalette.DUSK, UiKit.surface(&"card_disabled")))
		else:
			l.add_theme_color_override(&"font_color", l.get_meta(&"ink", UiPalette.SOOT) as Color)
