class_name TalePanel
extends TavernPanel
## Tobin's Ledger (tales.md UI Requirements): a parchment page (art bible 7:
## the Ledger is drawn in ink on parchment) holding up to three Tales, each
## on the neutral oak card with its name, setup, run changes, reward and a
## Gold "NEW" tag if never completed; the focused card lights its frame.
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
	parchment = true
	footer = "Confirm: tell this tale    Cancel: close the book"


func _build() -> void:
	if offer.size() == 1:
		body.add_child(para("The Ledger's thin tonight. Just the one.", 560, 12, UiPalette.DARK_OAK))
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
	# A Tale is a choice with no rarity: the neutral oak card (decision 7)
	# laid on the Ledger's parchment page; lit with the focus ring while
	# focused or hovered; dark ink on the card's face.
	var b := Button.new()
	b.custom_minimum_size = PAGE_SIZE
	b.tooltip_text = str(tale.get("name", id))
	b.accessibility_name = str(tale.get("name", id))
	b.theme_type_variation = UiKit.card_type("common")
	OakCard.dress(b)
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
	var face: Color = UiKit.surface(&"card")
	v.add_child(_ink(str(tale.get("name", id)), &"LabelInk", UiPalette.CHAR, width))
	var tags := PackedStringArray()
	if bool(tale.get("pinned", false)):
		tags.append("A PATRON'S TALE")
	if id == current:
		tags.append("CHOSEN")
	var tag_row := HBoxContainer.new()
	tag_row.mouse_filter = Control.MOUSE_FILTER_IGNORE
	tag_row.add_theme_constant_override("separation", 4)
	if flags.get_int("tale_completed." + id) == 0:
		tag_row.add_child(_new_tag())
	if not tags.is_empty():
		tag_row.add_child(_ink("  ".join(tags), &"LabelInkMicro", UiPalette.DARK_OAK, 0.0))
	if tag_row.get_child_count() > 0:
		v.add_child(tag_row)
	v.add_child(_ink(str(tale.get("ledger_text", "")), &"LabelInkMicro", UiPalette.SOOT, width))
	for c: Variant in tale.get("changes", []):
		v.add_child(_ink("* " + str(c), &"LabelInkMicro", UiPalette.DARK_OAK, width))
	var reward := _ink("Reward: " + str(tale.get("reward_text", "")), &"LabelInkMicro", UiPalette.readable_on(UiPalette.HEARTH_3, face), width)
	v.add_child(reward)
	b.modulate.a = 0.0
	var tw := create_tween().set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)
	tw.tween_interval(0.06 * index)
	tw.tween_property(b, "modulate:a", 1.0, 0.16)
	return b


# "NEW" as a small Gold-on-oak tag (a new Tale is good news, not a warning).
func _new_tag() -> PanelContainer:
	var tag := PanelContainer.new()
	tag.theme_type_variation = &"PanelTag"
	tag.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var l := Label.new()
	l.theme_type_variation = &"LabelMicro"
	l.text = "NEW"
	l.add_theme_color_override("font_color", UiPalette.readable_on(UiPalette.GOLD, UiKit.surface(&"tag")))
	l.mouse_filter = Control.MOUSE_FILTER_IGNORE
	tag.add_child(l)
	return tag


# A wrapped ink label of [param width] (0: unwrapped) for a Ledger page; its
# size comes from [param variation] only.
func _ink(text: String, variation: StringName, colour: Color, width: float) -> Label:
	var l := Label.new()
	l.text = text
	l.theme_type_variation = variation
	l.add_theme_color_override("font_color", colour)
	if width > 0.0:
		l.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		l.custom_minimum_size = Vector2(width, 0)
	l.mouse_filter = Control.MOUSE_FILTER_IGNORE
	return l


# The page's lit oak frame while it has focus or the pointer.
func _light(b: Button) -> void:
	OakCard.dress(b, b.has_focus() or b.is_hovered())


func _first_focus() -> Control:
	return _find_focusable(body)


func _pick(id: String) -> void:
	chosen.emit(id)
	dismiss()
