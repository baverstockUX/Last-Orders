class_name TalePanel
extends TavernPanel
## Tobin's Ledger (tales.md UI Requirements): up to three parchment pages
## with the Tale's name, setup, run changes, reward and a "New" seal if never
## completed. Each page is a kit card; the focused page lights its frame.
## Choosing closes the book.

## A Tale was chosen.
signal chosen(tale_id: String)

## One Ledger page (a kit card), game px.
const PAGE_SIZE := Vector2(194, 250)
## Text margins inside the card frame (left, top, right, bottom).
const PAD := Vector4(12, 12, 12, 10)

var db: GameDb
var flags: FlagStore
var offer: Array = []
var current: String = ""


func _init(p_db: GameDb, p_flags: FlagStore, p_offer: Array, p_current: String) -> void:
	db = p_db
	flags = p_flags
	offer = p_offer
	current = p_current
	title = "The Ledger of Tales"
	frame_size = Vector2(624, 320)
	footer = "Confirm: tell this tale    Cancel: close the book"


func _build() -> void:
	if offer.size() == 1:
		body.add_child(para("The Ledger's thin tonight. Just the one.", 560, UiThemeBuilder.live_role_size(&"body"), UiPalette.BONE))
	var pages := HBoxContainer.new()
	pages.alignment = BoxContainer.ALIGNMENT_CENTER
	pages.add_theme_constant_override("separation", 8)
	pages.size_flags_vertical = Control.SIZE_EXPAND_FILL
	body.add_child(pages)
	var i: int = 0
	for id: Variant in offer:
		var tale: Dictionary = db.tale(str(id))
		if tale.is_empty():
			continue
		pages.add_child(_page(tale, i))
		i += 1


func _page(tale: Dictionary, index: int) -> Button:
	var id: String = str(tale["id"])
	# A Ledger page is a kit card (art bible 7): the Common frame, or the
	# gilded Rare frame for a patron's Tale; lit with the focus ring while
	# focused or hovered; dark ink on the card's parchment face.
	var b := Button.new()
	b.custom_minimum_size = PAGE_SIZE
	b.tooltip_text = str(tale.get("name", id))
	b.accessibility_name = str(tale.get("name", id))
	var rarity: String = "rare" if bool(tale.get("pinned", false)) else "common"
	b.theme_type_variation = UiKit.card_type(rarity)
	b.set_meta(&"rarity", rarity)
	b.pressed.connect(_pick.bind(id))
	for sig: Signal in [b.focus_entered, b.focus_exited, b.mouse_entered, b.mouse_exited]:
		sig.connect(_light.bind(b))
	var v := VBoxContainer.new()
	v.mouse_filter = Control.MOUSE_FILTER_IGNORE
	v.set_anchors_preset(Control.PRESET_FULL_RECT)
	v.offset_left = PAD.x
	v.offset_top = PAD.y
	v.offset_right = -PAD.z
	v.offset_bottom = -PAD.w
	v.add_theme_constant_override("separation", 2)
	b.add_child(v)
	var width: float = PAGE_SIZE.x - PAD.x - PAD.z
	var micro: int = UiThemeBuilder.live_role_size(&"micro")
	var face: Color = UiKit.surface(&"card")
	var name := _ink(str(tale.get("name", id)), &"LabelInkHeading", UiThemeBuilder.live_role_size(&"body"), width)
	v.add_child(name)
	var tags := PackedStringArray()
	if flags.get_int("tale_completed." + id) == 0:
		tags.append("NEW")
	if bool(tale.get("pinned", false)):
		tags.append("A PATRON'S TALE")
	if id == current:
		tags.append("CHOSEN")
	if not tags.is_empty():
		var t := _ink("  ".join(tags), &"LabelInkMicro", micro, width)
		t.add_theme_color_override("font_color", UiPalette.readable_on(UiPalette.EMBER_RED, face))
		v.add_child(t)
	v.add_child(_ink(str(tale.get("ledger_text", "")), &"LabelInk", micro, width))
	for c: Variant in tale.get("changes", []):
		v.add_child(_ink("* " + str(c), &"LabelInkMicro", micro, width))
	var reward := _ink("Reward: " + str(tale.get("reward_text", "")), &"LabelInkMicro", micro, width)
	reward.add_theme_color_override("font_color", UiPalette.readable_on(UiPalette.HEARTH_3, face))
	v.add_child(reward)
	b.modulate.a = 0.0
	var tw := create_tween().set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)
	tw.tween_interval(0.06 * index)
	tw.tween_property(b, "modulate:a", 1.0, 0.16)
	return b


# A wrapped ink label of [param width] for a Ledger page.
func _ink(text: String, variation: StringName, font_size: int, width: float) -> Label:
	var l := Label.new()
	l.text = text
	l.theme_type_variation = variation
	l.add_theme_font_size_override("font_size", font_size)
	l.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	l.custom_minimum_size = Vector2(width, 0)
	l.mouse_filter = Control.MOUSE_FILTER_IGNORE
	return l


# The page's lit kit frame while it has focus or the pointer.
func _light(b: Button) -> void:
	if b.has_focus() or b.is_hovered():
		b.add_theme_stylebox_override(&"normal", UiKit.card_style(str(b.get_meta(&"rarity", "common")), true))
	else:
		b.remove_theme_stylebox_override(&"normal")


func _first_focus() -> Control:
	return _find_focusable(body)


func _pick(id: String) -> void:
	chosen.emit(id)
	dismiss()
