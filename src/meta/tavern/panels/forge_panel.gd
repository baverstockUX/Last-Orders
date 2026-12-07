class_name ForgePanel
extends TavernPanel
## Brenna's forge, or Ysolde's Blessing when [member vendor] is "ysolde"
## (meta-progression.md UI Requirements): every item with its price,
## condition and kind tag. Pressing an affordable item buys it; the detail
## pane follows focus. Prices hang on small Soot tags in Flame with the
## ember icon, as the header and the HUD show Embers; locked rows take the
## kit's disabled plank with Pewter text (at least 4.5:1) and stay
## focusable, so the detail pane can say what unlocks them.

## A purchase went through.
signal purchased(item_id: String)

var forge: Forge
var profile: ProfileData
var vendor: String = "brenna"
var _list: VBoxContainer
var _detail_name: Label
var _detail_kind: Label
var _detail_text: Label
var _detail_state: Label
var _detail_price: HBoxContainer
var _embers: Label
var _flash: ColorRect
var _selected: String = ""

## How far the price sits in from the plank's right edge: clear of the
## brass nails in its corners (viewport px).
const PRICE_INSET: int = 8


func _init(p_forge: Forge, p_profile: ProfileData, p_vendor: String = "brenna") -> void:
	forge = p_forge
	profile = p_profile
	vendor = p_vendor
	title = "Brenna's Forge" if vendor == "brenna" else "Ysolde's Blessing"
	frame_size = Vector2(560, 290)
	footer = "Confirm: forge    Cancel: step back from the anvil"


func _build() -> void:
	var purse := HBoxContainer.new()
	purse.alignment = BoxContainer.ALIGNMENT_END
	purse.add_theme_constant_override("separation", 3)
	body.add_child(purse)
	purse.add_child(_ember_icon())
	_embers = label("", 12, P.F4)
	purse.add_child(_embers)
	var row := HBoxContainer.new()
	row.add_theme_constant_override("separation", 10)
	row.size_flags_vertical = Control.SIZE_EXPAND_FILL
	body.add_child(row)
	# The list sits in a recessed kit well: a row cut by the scroll edge
	# slides under the well's rim instead of ending on the panel's floor.
	var list_well := PanelContainer.new()
	list_well.theme_type_variation = &"PanelInset"
	list_well.size_flags_vertical = Control.SIZE_EXPAND_FILL
	row.add_child(list_well)
	var scroll := ScrollContainer.new()
	scroll.custom_minimum_size = Vector2(262, 0)
	scroll.size_flags_vertical = Control.SIZE_EXPAND_FILL
	scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	scroll.follow_focus = true
	list_well.add_child(scroll)
	_list = VBoxContainer.new()
	_list.add_theme_constant_override("separation", 1)
	_list.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	scroll.add_child(_list)
	# The chosen piece's details sit on the kit's inset panel.
	var well := PanelContainer.new()
	well.theme_type_variation = &"PanelInset"
	well.size_flags_vertical = Control.SIZE_EXPAND_FILL
	row.add_child(well)
	var detail := VBoxContainer.new()
	detail.custom_minimum_size = Vector2(230, 0)
	detail.add_theme_constant_override("separation", 4)
	well.add_child(detail)
	_detail_name = label("", 16, P.H5)
	_detail_kind = label("", 10, P.F5)
	_detail_text = para("", 230, 12, P.N7)
	_detail_state = para("", 230, 12, P.N8)
	# The cost as the rows and the header show it: the ember icon and the
	# number in Flame on a Soot tag (Flame fails on the inset's Umbra).
	_detail_price = HBoxContainer.new()
	_detail_price.mouse_filter = Control.MOUSE_FILTER_IGNORE
	for n: Control in [_detail_name, _detail_kind, _detail_text, _detail_price, _detail_state]:
		detail.add_child(n)
	_flash = ColorRect.new()
	_flash.color = Color(P.F6, 0.0)
	_flash.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_flash.set_anchors_preset(Control.PRESET_FULL_RECT)
	add_child(_flash)
	_refresh()


func _refresh() -> void:
	_embers.text = embers_text(profile.embers)
	# Out of the list now, not at the end of the frame, so the deferred
	# _focus_item finds the new button and not the one being freed.
	for c: Node in _list.get_children():
		_list.remove_child(c)
		c.queue_free()
	var last_cat: String = ""
	for e: Dictionary in forge.items(vendor):
		var id: String = str(e["id"])
		var st: StringName = forge.state(id)
		if st == Forge.HIDDEN:
			continue
		var cat: String = str(e.get("category", ""))
		if cat != last_cat and vendor == "brenna":
			last_cat = cat
			var head := label({"forge": "Upgrades", "prize": "House prizes", "weapon": "Weapons", "renovation": "Renovations"}.get(cat, cat), 10, P.N6)
			_list.add_child(head)
		var b := Button.new()
		b.custom_minimum_size = Vector2(250, 17)
		b.alignment = HORIZONTAL_ALIGNMENT_LEFT
		var parts: PackedStringArray = _row_parts(e, st)
		b.text = parts[0]
		b.tooltip_text = str(e.get("name", id))
		b.add_child(_price_tag(parts[1], st, st == Forge.AVAILABLE and forge.can_buy(id)))
		match st:
			Forge.LOCKED:
				_lock_look(b)
			Forge.PURCHASED:
				_text_colour(b, UiPalette.readable_on(P.L3, UiKit.surface(&"button")))
			_:
				if not forge.can_buy(id):
					_text_colour(b, UiPalette.readable_on(P.N7, UiKit.surface(&"button")))
		b.focus_entered.connect(_select.bind(id))
		b.mouse_entered.connect(_select.bind(id))
		b.pressed.connect(_buy.bind(id))
		_list.add_child(b)
	if _selected.is_empty():
		var first: Control = _find_focusable(_list)
		if first != null:
			_select(str((first as Button).tooltip_text))


# The ember glyph at 1x (the HUD's Embers icon).
func _ember_icon() -> PixelIcon:
	var icon := PixelIcon.new()
	icon.icon = &"ember"
	icon.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	icon.mouse_filter = Control.MOUSE_FILTER_IGNORE
	return icon


# The row's price, right-aligned clear of the plank's nails: Embers on a
# small Soot tag with the ember icon (Flame when affordable, Pewter when
# not), "locked" in Pewter, "owned" in Lichen.
func _price_tag(text: String, st: StringName, affordable: bool) -> Control:
	var right := HBoxContainer.new()
	right.set_anchors_preset(Control.PRESET_FULL_RECT)
	right.alignment = BoxContainer.ALIGNMENT_END
	right.offset_right = -PRICE_INSET
	right.mouse_filter = Control.MOUSE_FILTER_IGNORE
	if st != Forge.AVAILABLE:
		var word := label(text, 12, UiPalette.readable_on(P.L3 if st == Forge.PURCHASED else P.N6,
			UiKit.surface(&"button") if st == Forge.PURCHASED else UiPalette.UMBRA))
		word.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
		right.add_child(word)
		return right
	right.add_child(_ember_tag(text.trim_suffix(" Embers"), affordable))
	return right


# Embers on a small Soot tag: the ember icon and [param amount] in Flame
# when [param affordable], Pewter when not.
func _ember_tag(amount: String, affordable: bool) -> PanelContainer:
	var tag := PanelContainer.new()
	tag.add_theme_stylebox_override(&"panel", UiKit.nine(&"panel-tag_normal", Vector4(3, 0, 4, 0)))
	tag.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	tag.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var inner := HBoxContainer.new()
	inner.add_theme_constant_override("separation", 2)
	inner.mouse_filter = Control.MOUSE_FILTER_IGNORE
	tag.add_child(inner)
	inner.add_child(_ember_icon())
	var on_tag: Color = UiKit.surface(&"tag")
	inner.add_child(label(amount, 11, UiPalette.readable_on(P.F4 if affordable else P.N6, on_tag)))
	return tag


# A locked row: the kit's disabled plank with Pewter text in every state,
# still focusable so the detail pane can name what unlocks it.
func _lock_look(b: Button) -> void:
	var t: Theme = UiKit.shared_theme()
	var off: StyleBox = t.get_stylebox(&"disabled", &"Button") if t != null else UiKit.nine(&"btn_disabled")
	for state: StringName in [&"normal", &"hover", &"pressed", &"hover_pressed"]:
		b.add_theme_stylebox_override(state, off)
	_text_colour(b, UiPalette.readable_on(P.N6, UiPalette.UMBRA))


# Sets [param b]'s text colour in every state.
static func _text_colour(b: Button, c: Color) -> void:
	for key: StringName in [&"font_color", &"font_hover_color", &"font_focus_color", &"font_pressed_color", &"font_hover_pressed_color"]:
		b.add_theme_color_override(key, c)


func _row_parts(e: Dictionary, st: StringName) -> PackedStringArray:
	var id: String = str(e["id"])
	var name: String = str(e.get("name", id))
	var max_level: int = int(e.get("max_level", 1))
	if max_level > 1:
		name += " %s" % ["I", "II", "III", "IV"][mini(forge.level(id), 3)] if st != Forge.PURCHASED else ""
	var right: String
	match st:
		Forge.PURCHASED: right = _rack_name() if id == WeaponRack.RACK_ID else "owned"
		Forge.LOCKED: right = "locked"
		_: right = "%d Embers" % forge.next_cost(id)
	return PackedStringArray([name, right])


func _select(id_or_name: String) -> void:
	var id: String = id_or_name
	if forge.item(id).is_empty():
		for e: Dictionary in forge.items(vendor):
			if str(e.get("name", "")) == id_or_name:
				id = str(e["id"])
	var e: Dictionary = forge.item(id)
	if e.is_empty():
		return
	_selected = id
	var st: StringName = forge.state(id)
	_detail_name.text = str(e.get("name", id))
	var max_level: int = int(e.get("max_level", 1))
	var rank: String = " | rank %d of %d" % [forge.level(id), max_level] if max_level > 1 else ""
	_detail_kind.text = str(e.get("kind", "")).to_upper() + rank
	_detail_text.text = str(e.get("desc", ""))
	for c: Node in _detail_price.get_children():
		c.queue_free()
	_detail_price.visible = st == Forge.AVAILABLE
	match st:
		Forge.PURCHASED:
			if id == WeaponRack.RACK_ID:
				_detail_state.text = "On the rack: %s. Press to hang another." % _rack_name()
				_detail_state.add_theme_color_override("font_color", P.F5)
			else:
				_detail_state.text = "Forged. Brenna nods at it, once."
				_detail_state.add_theme_color_override("font_color", P.L3)
		Forge.LOCKED:
			_detail_state.text = forge.locked_reason(id)
			_detail_state.add_theme_color_override("font_color", P.N6)
		_:
			var cost: int = forge.next_cost(id)
			var short: int = cost - profile.embers
			_detail_price.add_child(_ember_tag(str(cost), short <= 0))
			_detail_state.text = "Press to forge" if short <= 0 else "%d more Embers needed" % short
			_detail_state.add_theme_color_override("font_color", P.F5 if short <= 0 else P.N6)


func _buy(id: String) -> void:
	_select(id)
	# The owned Weapon Rack: pressing it hangs the next forged weapon.
	if id == WeaponRack.RACK_ID and forge.state(id) == Forge.PURCHASED:
		_rack().cycle(_class_id())
		AudioDirector.play_sfx(&"ui_confirm")
		_refresh()
		_select(id)
		_focus_item.call_deferred(id)
		return
	if not forge.buy(id):
		var tw := create_tween()
		tw.tween_property(_detail_state, "position:x", _detail_state.position.x + 3, 0.04)
		tw.tween_property(_detail_state, "position:x", _detail_state.position.x - 3, 0.04)
		tw.tween_property(_detail_state, "position:x", _detail_state.position.x, 0.04)
		return
	_flash.color.a = 0.45
	create_tween().tween_property(_flash, "color:a", 0.0, 0.3)
	purchased.emit(id)
	_refresh()
	_select(id)
	_focus_item.call_deferred(id)


func _focus_item(id: String) -> void:
	var name: String = str(forge.item(id).get("name", id))
	for c: Node in _list.get_children():
		if c is Button and (c as Button).tooltip_text == name:
			(c as Button).grab_focus()
			return


func _rack() -> WeaponRack:
	return WeaponRack.new(forge.game_db(), profile)


func _class_id() -> String:
	return PlayerClasses.new(forge.game_db(), profile).selected()


# The weapon hanging on the rack, as the rack row and detail show it.
func _rack_name() -> String:
	var r: WeaponRack = _rack()
	return r.weapon_name(r.chosen(_class_id()))
