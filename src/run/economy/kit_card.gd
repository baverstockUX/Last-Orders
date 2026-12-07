class_name KitCard
extends Button
## A compact choice card for the node screens (Hearth comforts, Treasure
## offers), built from the UI kit (art bible 7): the kit card frame of its
## tier, lit while focused or hovered, with the shared focus ring; a dark
## inset slot with the 1x pixel icon at the top left and the name and a tag
## beside it in dark ink; the rules text below; and an optional note line
## (a reason it cannot be chosen, or "Taken"). Text wraps inside the card
## and pushes the lines below it down; nothing is cut off with an ellipsis.
## Disabled cards take the greyed kit frame. A choice with no rarity (a
## Hearth comfort) takes the neutral oak card ([constant OakCard.RARITY]).
## Every icon slot is [constant SLOT] px, so a row of cards lines up whatever
## the icon size; text sizes come from theme variations only. A [StatChip]
## at the top right names the stat the item buffs (hud-and-menus.md rule 16;
## none for a neutral item), so the frame keeps meaning rarity alone.
## [codeblock]
## var c := KitCard.new()
## c.setup(Vector2(148, 104), "common", icon, "Rest", "", "Heal 30 HP")
## c.set_note("Luck full", UiPalette.EMBER_RED)
## c.set_stats([&"wits"])
## [/codeblock]

## Content margins inside the card frame (its corner trims sit in 16 px
## slices), game px.
const PAD := Vector4(12, 11, 12, 9)
## Edge of the icon slot (a 24 px icon plus 4 px of dark field), game px.
const SLOT: int = 32

var _rarity: String = "common"
var _name_label: Label
var _tag_label: Label
var _body_label: Label
var _note_label: Label
var _chip: StatChip


## Builds the card at [param card_size] with the frame of [param rarity]
## (one of [constant UiKit.RARITIES], or [constant OakCard.RARITY]),
## [param icon] in the slot (null for
## none), [param title], an optional [param tag] line and [param body].
func setup(card_size: Vector2, rarity: String, icon: Texture2D, title: String, tag: String, body: String) -> void:
	_rarity = rarity
	theme_type_variation = UiKit.card_type(rarity)
	if OakCard.is_oak(rarity):
		OakCard.dress(self)
	custom_minimum_size = card_size
	focus_mode = Control.FOCUS_ALL
	text = ""
	accessibility_name = title
	var col := VBoxContainer.new()
	col.set_anchors_preset(Control.PRESET_FULL_RECT)
	col.offset_left = PAD.x
	col.offset_top = PAD.y
	col.offset_right = -PAD.z
	col.offset_bottom = -PAD.w
	col.add_theme_constant_override(&"separation", 1)
	col.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(col)
	var top := HBoxContainer.new()
	top.add_theme_constant_override(&"separation", 5)
	top.mouse_filter = Control.MOUSE_FILTER_IGNORE
	col.add_child(top)
	if icon != null:
		var slot: PanelContainer = NodeUiKit.icon_slot(icon, 4, SLOT)
		slot.size_flags_vertical = Control.SIZE_SHRINK_BEGIN
		top.add_child(slot)
	var head := VBoxContainer.new()
	head.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	head.alignment = BoxContainer.ALIGNMENT_CENTER
	head.add_theme_constant_override(&"separation", 0)
	head.mouse_filter = Control.MOUSE_FILTER_IGNORE
	top.add_child(head)
	_name_label = _label(title, &"LabelInk", UiPalette.CHAR)
	head.add_child(_name_label)
	_tag_label = _label(tag, &"LabelInkMicro", UiPalette.DARK_OAK)
	_tag_label.visible = not tag.is_empty()
	head.add_child(_tag_label)
	_body_label = _label(body, &"LabelInkMicro", UiPalette.SOOT)
	_body_label.visible = not body.is_empty()
	col.add_child(_body_label)
	_note_label = _label("", &"LabelInkMicro", UiPalette.DARK_OAK)
	_note_label.visible = false
	col.add_child(_note_label)
	_chip = StatChip.new()
	_chip.size_flags_vertical = Control.SIZE_SHRINK_BEGIN
	_chip.visible = false
	top.add_child(_chip)
	focus_entered.connect(_refresh)
	focus_exited.connect(_refresh)
	mouse_entered.connect(_refresh)
	mouse_exited.connect(_refresh)
	_refresh()


## Shows [param note] under the body in [param colour] (made readable on
## the card face); an empty note hides the line.
func set_note(note: String, colour: Color = UiPalette.DARK_OAK) -> void:
	_note_label.text = note
	_note_label.visible = not note.is_empty()
	var face: Color = UiKit.surface(&"card_disabled" if disabled else &"card")
	_note_label.add_theme_color_override(&"font_color", UiPalette.readable_on(colour, face))


## Shows the stat mark for [param stat_ids] at the top right (one stat with
## its name, two as bands and icons only; an empty list shows none). The
## stats join the accessibility name.
func set_stats(stat_ids: Array[StringName]) -> void:
	_chip.setup(stat_ids, "", stat_ids.size() > 1)
	if not stat_ids.is_empty() and not accessibility_name.ends_with(_chip.text_shown()):
		accessibility_name = "%s, %s" % [accessibility_name, _chip.text_shown()]
	_refresh()


## The stats the card's mark shows (empty for a neutral card).
func stats_shown() -> Array[StringName]:
	var none: Array[StringName] = []
	return _chip.stats if _chip != null and _chip.visible else none


## Re-reads [member BaseButton.disabled]; call after changing it.
func refresh_look() -> void:
	_refresh()


## The card's name (for bots and tests).
func title_text() -> String:
	return _name_label.text


# A wrapped ink label: [param variation] sets its size (the font switch
# reaches it), [param ink] its colour on the card face.
func _label(value: String, variation: StringName, ink: Color) -> Label:
	var l := Label.new()
	l.theme_type_variation = variation
	l.text = value
	l.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	l.set_meta(&"ink", ink)
	l.add_theme_color_override(&"font_color", ink)
	l.mouse_filter = Control.MOUSE_FILTER_IGNORE
	return l


func _refresh() -> void:
	if not disabled and (has_focus() or is_hovered()):
		add_theme_stylebox_override(&"normal", OakCard.frame(_rarity, true))
	elif OakCard.is_oak(_rarity):
		add_theme_stylebox_override(&"normal", OakCard.style(false))
	else:
		remove_theme_stylebox_override(&"normal")
	var dim: Color = UiPalette.readable_on(UiPalette.DUSK, UiKit.surface(&"card_disabled"))
	if _chip != null:
		_chip.dimmed = disabled
	for l: Label in [_name_label, _tag_label, _body_label]:
		if disabled:
			l.add_theme_color_override(&"font_color", dim)
		else:
			l.add_theme_color_override(&"font_color", l.get_meta(&"ink", UiPalette.SOOT) as Color)
