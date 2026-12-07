extends Control
## Composition root of the Merchant node (scene id "merchant", run-economy.md).
## A shopkeeper's counter with the stock laid out as cards. Focus or hover
## shows the description and the price breakdown; buying asks to confirm.
## One haggle per visit (Charm check through the roll panel), paid stock
## rerolls, and Leave. Saves after every purchase, haggle and reroll.
##
## Debug: [code]-- --route=merchant --act=N --gold=N --shot=<png>[/code];
## [code]--auto=<slot>[/code] presses that card after a second;
## [code]--focus=<slot>[/code] opens with that card focused (evidence shots).

const SEC: String = "economy"
const COLUMNS: int = 5
## One stock tile (a kit card: rarity or oak frame, dark icon slot, full
## name, price), game px.
const TILE := Vector2(118, 72)
## The icon slot's edge and its top-left inside a tile (clear of the frame's
## corner ornaments), game px.
const TILE_SLOT: int = 32
const TILE_PAD := Vector2(9, 9)
## The counter scene and the row the tiles start on.
const COUNTER_RECT := Rect2(15, 32, 610, 96)
const GRID_Y: float = 140.0
## Rows of tiles sit this far apart; the info plate starts 2 px under them.
const GRID_GAP_V: int = 2
## The info plate's height: the name line and two lines of description
## (the longest stock text wraps to two), ending clear of the status strip.
const INFO_H: float = 44.0
## The stat mark's inset from a tile's bottom-right corner (clear of the
## frame's corner ornaments), game px.
const TILE_CHIP_INSET := Vector2(9, 8)
## Space between the price, the note and the stat chip on a tile, game px.
const TILE_NOTE_GAP: float = 3.0

var _db: GameDb
var _run: RunData
var _demo: bool = false
var _shop: MerchantStock
var _counter: ShopCounterView
var _grid: GridContainer
var _info_title: Label
var _info_chip: StatChip
var _info_body: Label
var _info_price: Label
var _status: Label
var _haggle_btn: Button
var _reroll_btn: Button
var _leave_btn: Button
var _toast: Label
var _haggle_mode: bool = false
var _busy: bool = false
var _focused_slot: int = 0


func _ready() -> void:
	_db = GameData.db
	_demo = NodeUiKit.ensure_demo_run(_db)
	_run = RunState.data
	NodeUiKit.apply_theme(self)
	set_anchors_preset(Control.PRESET_FULL_RECT)
	_shop = MerchantStock.new(_db, Rng.streams, _run, Profile.data, NodeUiKit.stat_provider(_run, _demo))
	_shop.open(_run.node_state.get("merchant", {}))
	_run.node_state["merchant"] = _shop.state
	var focus_arg: String = str(NodeUiKit.user_args().get("focus", ""))
	if OS.is_debug_build() and focus_arg.is_valid_int():
		_focused_slot = int(focus_arg)
	_build()
	_refresh()
	AudioDirector.play_sfx(&"shop_bell")
	PauseMenu.attach(self)
	NodeUiKit.schedule_shot(self)
	var auto: String = str(NodeUiKit.user_args().get("auto", ""))
	if OS.is_debug_build() and auto.is_valid_int():
		get_tree().create_timer(1.0).timeout.connect(_on_card.bind(int(auto)))


func _build() -> void:
	var backdrop := NodeBackdrop.new()
	backdrop.act = _run.act
	backdrop.set_anchors_preset(Control.PRESET_FULL_RECT)
	add_child(backdrop)
	_counter = ShopCounterView.new()
	_counter.act = _run.act
	_counter.position = COUNTER_RECT.position
	_counter.size = COUNTER_RECT.size
	# A tap on the shopkeeper (owner playtest 2026-12-06): a nod and a word.
	_counter.tapped.connect(func() -> void: _flash("Take your time. Pick anything off the counter.", NodeUiKit.CANDLE))
	# The scene is drawn inside its frame only.
	_counter.clip_contents = true
	add_child(_counter)
	var frame: PanelContainer = NodeUiKit.kit_frame(COUNTER_RECT)
	add_child(frame)
	# The one title style: the kit's ribbon pinned on the frame's top rail.
	ScreenTitle.pin(self, ScreenTitle.ribbon("The Merchant"), Rect2(frame.position, frame.size))

	var actions := HBoxContainer.new()
	# Ends short of the corner close button's hit area.
	actions.position = Vector2(260, 4)
	actions.size = Vector2(324, 22)
	actions.alignment = BoxContainer.ALIGNMENT_END
	actions.add_theme_constant_override(&"separation", 4)
	add_child(actions)
	_haggle_btn = _small_button("Haggle", _on_haggle_pressed)
	_reroll_btn = _small_button("Reroll", _on_reroll)
	_leave_btn = _small_button("Leave", _on_leave)
	for b: Button in [_haggle_btn, _reroll_btn, _leave_btn]:
		actions.add_child(b)

	_grid = GridContainer.new()
	_grid.columns = COLUMNS
	_grid.position = Vector2(15, GRID_Y)
	_grid.add_theme_constant_override(&"h_separation", 5)
	_grid.add_theme_constant_override(&"v_separation", GRID_GAP_V)
	add_child(_grid)

	# The focused item's full description and price, on the kit inset plate.
	var info := PanelContainer.new()
	info.theme_type_variation = &"PanelInset"
	info.add_theme_stylebox_override(&"panel", UiKit.nine(&"panel-inset_normal", Vector4(8, 3, 8, 3)))
	info.position = Vector2(15, GRID_Y + TILE.y * 2 + GRID_GAP_V + 2)
	info.size = Vector2(610, INFO_H)
	add_child(info)
	var col := VBoxContainer.new()
	col.add_theme_constant_override(&"separation", 0)
	info.add_child(col)
	var top := HBoxContainer.new()
	col.add_child(top)
	top.add_theme_constant_override(&"separation", 6)
	_info_title = NodeUiKit.label("", NodeUiKit.STRAW, &"body")
	top.add_child(_info_title)
	# The focused item's stat mark, with its name (hud-and-menus.md rule 16).
	_info_chip = StatChip.new()
	_info_chip.visible = false
	top.add_child(_info_chip)
	var fill := Control.new()
	fill.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	fill.mouse_filter = Control.MOUSE_FILTER_IGNORE
	top.add_child(fill)
	_info_price = NodeUiKit.label("", NodeUiKit.GOLD, &"micro")
	top.add_child(_info_price)
	_info_body = NodeUiKit.label("", NodeUiKit.BONE, &"micro")
	_info_body.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_info_body.custom_minimum_size = Vector2(596, 0)
	col.add_child(_info_body)

	var strip: PanelContainer = NodeUiKit.kit_strip()
	strip.position = Vector2(15, 336)
	strip.size = Vector2(200, 20)
	add_child(strip)
	_status = NodeUiKit.label("", NodeUiKit.CANDLE, &"micro", false, UiKit.surface(&"inset"))
	strip.add_child(_status)
	# Flash messages sit above the info plate's right end, clear of the key
	# hint strip along the bottom.
	_toast = NodeUiKit.label("", NodeUiKit.SPARK, &"body", true)
	_toast.position = Vector2(220, 336)
	_toast.size = Vector2(160, 16)
	_toast.horizontal_alignment = HORIZONTAL_ALIGNMENT_LEFT
	add_child(_toast)
	# Corner close button: Leave, finger-sized on a phone. Esc stays the
	# pause key here, as before.
	var closer: ModalCloser = ModalCloser.attach(self, self, _on_leave, CloseRules.new(true, CloseRules.Outside.PASS))
	closer.handle_cancel = false


func _small_button(text: String, cb: Callable) -> Button:
	var b := Button.new()
	b.text = text
	b.custom_minimum_size = Vector2(78, 22)
	b.theme_type_variation = &"ButtonSmall"
	b.pressed.connect(cb)
	return b


func _refresh() -> void:
	# Out of the grid now, not at the end of the frame: the focus wiring and
	# the card that takes focus below must only see the new cards.
	for c: Node in _grid.get_children():
		_grid.remove_child(c)
		c.queue_free()
	var items: Array = _shop.items()
	for i: int in items.size():
		_grid.add_child(_make_card(i))
	_haggle_btn.disabled = not _shop.can_haggle()
	_haggle_btn.text = "Haggle" if _shop.can_haggle() else "Haggled"
	_haggle_btn.tooltip_text = "One Charm check per visit: %d%% to take 15%% off one item." % roundi(_shop.haggle_chance() * 100.0)
	var cost: int = _shop.reroll_cost()
	_reroll_btn.text = "Reroll %d" % cost
	_reroll_btn.disabled = cost > _run.gold
	_reroll_btn.tooltip_text = "Replace the relics, scroll and potions. The haggle stays used."
	_status.text = NodeUiKit.status_text(_run, EconomyRules.luck_cap(_db))
	_wire_focus()
	var cards: Array[Node] = _grid.get_children()
	if not cards.is_empty():
		var idx: int = clampi(_focused_slot, 0, cards.size() - 1)
		(cards[idx] as Button).grab_focus.call_deferred()
		_show_info(idx)


func _make_card(slot: int) -> Button:
	var it: Dictionary = _shop.item(slot)
	var reason: String = _shop.unavailable_reason(slot)
	var sold: bool = bool(it.get("sold", false))
	var kind: String = str(it.get("kind", ""))
	var rarity: String = tile_rarity(kind, str(_db.relic(str(it.get("id", ""))).get("rarity", "")) if kind == "relic" else "")
	# A kit card (art bible 7): a relic in its rarity frame, told by shape as
	# well as colour; stock with no rarity on the neutral oak card. The icon
	# sits in a dark slot at the top left, the full name in ink beside it and
	# the price along the bottom.
	var b := Button.new()
	b.custom_minimum_size = TILE
	b.text = ""
	b.theme_type_variation = UiKit.card_type(rarity)
	if OakCard.is_oak(rarity):
		OakCard.dress(b)
	b.set_meta(&"rarity", rarity)
	var face: Color = UiKit.surface(&"card_disabled" if sold else &"card")
	var slot_box: PanelContainer = NodeUiKit.icon_slot(NodeUiKit.entry_icon(kind, str(it.get("id", ""))), 4, TILE_SLOT)
	slot_box.position = TILE_PAD
	b.add_child(slot_box)
	if sold:
		slot_box.modulate = NodeUiKit.ASH
	var name_l := _tile_label(_shop.display_name(slot), &"LabelInkMicro", UiPalette.CHAR, face)
	name_l.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	name_l.max_lines_visible = 3
	# Tight leading so a three-line name stays beside the slot.
	name_l.add_theme_constant_override(&"line_spacing", 0)
	name_l.position = Vector2(TILE_PAD.x + TILE_SLOT + 2, TILE_PAD.y - 1)
	name_l.size = Vector2(TILE.x - name_l.position.x - 8, TILE_SLOT + 2)
	b.add_child(name_l)
	var price_l := _tile_label("", &"LabelInk", UiPalette.DARK_OAK, face)
	price_l.position = Vector2(TILE_PAD.x + 1, TILE.y - TILE_PAD.y - 16)
	price_l.size = Vector2(TILE.x - TILE_PAD.x * 2 - 2, 16)
	b.add_child(price_l)
	var note_l := _tile_label("", &"LabelInkMicro", UiPalette.DARK_OAK, face)
	note_l.position = price_l.position + Vector2(0, 1)
	note_l.size = price_l.size
	note_l.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
	b.add_child(note_l)
	# The stat mark, bands and icons only, in the bottom-right corner; the
	# note ("short", "haggled") steps left of it. The info plate names it.
	var stats: Array[StringName] = tile_stats(_db, _run, it)
	var chip: StatChip = null
	if not stats.is_empty():
		chip = StatChip.new()
		chip.setup(stats, "", true)
		chip.dimmed = sold
		# Pinned to the corner, growing up and to the left at its own size.
		chip.set_anchors_preset(Control.PRESET_BOTTOM_RIGHT)
		chip.grow_horizontal = Control.GROW_DIRECTION_BEGIN
		chip.grow_vertical = Control.GROW_DIRECTION_BEGIN
		chip.offset_right = -TILE_CHIP_INSET.x
		chip.offset_bottom = -TILE_CHIP_INSET.y
		chip.offset_left = chip.offset_right
		chip.offset_top = chip.offset_bottom
		b.add_child(chip)
		var chip_x: float = TILE.x - TILE_CHIP_INSET.x - StatChip.compact_width(stats.size())
		note_l.size.x = maxf(0.0, chip_x - note_l.position.x - TILE_NOTE_GAP)
		b.set_meta(&"stats", stats)
	var price_text: String = ""
	if sold:
		price_text = "Sold"
	else:
		var p: int = _shop.price_of(slot)
		price_text = "%d gold" % p
		if p > _run.gold:
			# Too dear: said in words as well as in red.
			price_l.add_theme_color_override(&"font_color", UiPalette.readable_on(UiPalette.EMBER_RED, face))
			note_l.text = "short"
		elif not str(it.get("haggle", "")).is_empty():
			note_l.text = "haggled" if str(it["haggle"]) != "fumble" else "marked up"
	price_l.text = price_text
	if chip != null and not note_l.text.is_empty():
		# Measured once the theme reaches the tile (and again when the text
		# size changes): the chip slims to its bands if the row is too full.
		b.theme_changed.connect(func() -> void: _fit_tile_row.call_deferred(price_l, note_l, chip))
	b.disabled = sold
	if sold:
		for l: Label in [name_l, price_l, note_l]:
			l.add_theme_color_override(&"font_color", UiPalette.readable_on(UiPalette.DUSK, face))
	b.tooltip_text = _shop.description(slot) + ("" if reason.is_empty() else "\n" + reason)
	b.accessibility_name = "%s, %s" % [_shop.display_name(slot), price_text]
	if not stats.is_empty():
		var words := PackedStringArray()
		for st: StringName in stats:
			words.append(StatChip.stat_name(st))
		b.accessibility_name += ", " + " and ".join(words)
	b.pressed.connect(_on_card.bind(slot))
	b.focus_entered.connect(_show_info.bind(slot))
	b.mouse_entered.connect(_show_info.bind(slot))
	for sig: Signal in [b.focus_entered, b.focus_exited, b.mouse_entered, b.mouse_exited]:
		sig.connect(_light_tile.bind(b))
	_light_tile(b)
	return b


# Fits a tile's bottom row: the price on the left, the stat chip in the
# corner and the note between. When the price, the note and the chip with
# its icons do not all fit, the chip slims to its colour bands; the info
# plate still shows it in full.
func _fit_tile_row(price_l: Label, note_l: Label, chip: StatChip) -> void:
	if not is_instance_valid(chip) or not chip.is_inside_tree():
		return
	var n: int = chip.stats.size()
	var room: float = TILE.x - TILE_CHIP_INSET.x - StatChip.compact_width(n) - price_l.position.x
	var need: float = _text_width(price_l) + TILE_NOTE_GAP + _text_width(note_l) + TILE_NOTE_GAP
	var want_slim: bool = need > room
	if want_slim != chip.slim:
		chip.setup(chip.stats, "", true, want_slim)
		# Re-pin to the corner so the chip takes its new size.
		chip.offset_left = chip.offset_right
		chip.offset_top = chip.offset_bottom
	var chip_w: int = StatChip.slim_width(n) if want_slim else StatChip.compact_width(n)
	note_l.size.x = maxf(0.0, TILE.x - TILE_CHIP_INSET.x - chip_w - note_l.position.x - TILE_NOTE_GAP)


# The width of [param l]'s text in its theme font, game px.
static func _text_width(l: Label) -> float:
	var font: Font = l.get_theme_font(&"font")
	if font == null or l.text.is_empty():
		return 0.0
	return font.get_string_size(l.text, HORIZONTAL_ALIGNMENT_LEFT, -1.0, l.get_theme_font_size(&"font_size")).x


## The stats a stock item buffs, for its stat mark (hud-and-menus.md rule
## 16): a relic, scroll, potion or weapon by its own data; a whetstone by
## the weapon it sharpens (the one carried); Luck none.
static func tile_stats(db: GameDb, run: RunData, it: Dictionary) -> Array[StringName]:
	var tags: StatTags = StatTags.of(db)
	var id: String = str(it.get("id", ""))
	match str(it.get("kind", "")):
		MerchantStock.KIND_RELIC, MerchantStock.KIND_DEBT:
			return tags.for_id(db, &"relics", id)
		MerchantStock.KIND_SCROLL:
			return tags.for_id(db, &"spells", id)
		MerchantStock.KIND_CONSUMABLE:
			return tags.for_id(db, &"consumables", id)
		MerchantStock.KIND_WEAPON:
			return tags.for_id(db, &"weapons", id)
		MerchantStock.KIND_WHET:
			return tags.for_id(db, &"weapons", run.weapon_id if run != null else "")
	var none: Array[StringName] = []
	return none


## The card frame of a stock tile of [param kind]: a relic takes its
## [param relic_rarity] frame (Common when unknown); stock without a rarity
## (scrolls, potions, Luck, weapons, whetting, the debt) the neutral oak card.
static func tile_rarity(kind: String, relic_rarity: String) -> String:
	if kind != "relic":
		return OakCard.RARITY
	return relic_rarity if UiKit.RARITIES.has(StringName(relic_rarity)) else "common"


# A label on a stock card in [param variation] (its size comes from the
# theme), coloured [param ink] made readable on the card [param face].
func _tile_label(text: String, variation: StringName, ink: Color, face: Color) -> Label:
	var l := Label.new()
	l.text = text
	l.theme_type_variation = variation
	l.add_theme_color_override(&"font_color", UiPalette.readable_on(ink, face))
	l.vertical_alignment = VERTICAL_ALIGNMENT_TOP
	l.mouse_filter = Control.MOUSE_FILTER_IGNORE
	return l


# The tile's lit frame while it has focus or the pointer.
func _light_tile(b: Button) -> void:
	var rarity: String = str(b.get_meta(&"rarity", "common"))
	if not b.disabled and (b.has_focus() or b.is_hovered()):
		b.add_theme_stylebox_override(&"normal", OakCard.frame(rarity, true))
	elif OakCard.is_oak(rarity):
		b.add_theme_stylebox_override(&"normal", OakCard.style(false))
	else:
		b.remove_theme_stylebox_override(&"normal")


func _show_info(slot: int) -> void:
	_focused_slot = slot
	var it: Dictionary = _shop.item(slot)
	if it.is_empty():
		return
	_info_title.text = _shop.display_name(slot)
	var stats: Array[StringName] = tile_stats(_db, _run, it)
	_info_chip.setup(stats)
	var reason: String = _shop.unavailable_reason(slot)
	_info_body.text = _shop.description(slot) + ("" if reason.is_empty() or reason == "Sold" else "  (%s)" % reason)
	if str(it["kind"]) == "debt":
		_info_price.text = "Flat %d gold. Not changed by Charm or relics." % _shop.debt_price()
		return
	var b: Dictionary = _shop.price_breakdown(slot)
	var parts: PackedStringArray = ["Base %d" % int(it["base"])]
	if _run.act > 1:
		parts.append("Act %d x%.2f" % [_run.act, EconomyRules.price_mult(_db, _run.act)])
	for key: String in ["charm", "relic", "haggle"]:
		if absf(float(b[key])) > 0.001:
			parts.append("%s %+d%%" % [key.capitalize(), -roundi(float(b[key]) * 100.0)])
	if float(b["surcharge"]) > 0.001:
		parts.append("Surcharge +%d%%" % roundi(float(b["surcharge"]) * 100.0))
	if bool(b["capped"]):
		parts.append("capped at -%d%%" % roundi(float(b["d_total"]) * 100.0))
	_info_price.text = "%s  =  %d gold" % ["  ".join(parts), _shop.price_of(slot)]


func _on_card(slot: int) -> void:
	if _busy:
		return
	_show_info(slot)
	if _haggle_mode:
		_haggle(slot)
		return
	var reason: String = _shop.unavailable_reason(slot)
	if not reason.is_empty():
		_flash(reason, NodeUiKit.EMBER_RED)
		AudioDirector.play_sfx(&"ui_denied")
		return
	_confirm(slot)


func _confirm(slot: int) -> void:
	_busy = true
	var layer := CanvasLayer.new()
	layer.layer = 20
	add_child(layer)
	var dim := ColorRect.new()
	dim.color = Color(NodeUiKit.INK, 0.6)
	dim.set_anchors_preset(Control.PRESET_FULL_RECT)
	layer.add_child(dim)
	var center := CenterContainer.new()
	center.set_anchors_preset(Control.PRESET_FULL_RECT)
	# A CanvasLayer stops theme inheritance: give the dialog the kit theme.
	NodeUiKit.apply_theme(center)
	layer.add_child(center)
	var box := PanelContainer.new()
	center.add_child(box)
	var col := VBoxContainer.new()
	col.add_theme_constant_override(&"separation", 6)
	box.add_child(col)
	var q: Label = NodeUiKit.label("Buy %s for %d gold?" % [_shop.display_name(slot), _shop.price_of(slot)], NodeUiKit.CANDLE, &"body")
	q.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	col.add_child(q)
	var left: Label = NodeUiKit.label("You will have %d gold left." % (_run.gold - _shop.price_of(slot)), NodeUiKit.PEWTER, &"micro")
	left.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	col.add_child(left)
	var row := HBoxContainer.new()
	row.alignment = BoxContainer.ALIGNMENT_CENTER
	row.add_theme_constant_override(&"separation", 8)
	col.add_child(row)
	var yes := Button.new()
	yes.theme_type_variation = &"ButtonPrimary"
	yes.text = "Buy"
	yes.custom_minimum_size = Vector2(80, 22)
	var no := Button.new()
	no.text = "Cancel"
	no.custom_minimum_size = Vector2(80, 22)
	row.add_child(yes)
	row.add_child(no)
	# The d-pad stays inside the dialog: left and right swap, up and down stay.
	for pair: Array in [[yes, no], [no, yes]]:
		var b: Button = pair[0]
		var other: Button = pair[1]
		b.focus_neighbor_left = b.get_path_to(other)
		b.focus_neighbor_right = b.get_path_to(other)
		b.focus_neighbor_top = b.get_path_to(b)
		b.focus_neighbor_bottom = b.get_path_to(b)
		b.focus_next = b.get_path_to(other)
		b.focus_previous = b.get_path_to(other)
	var cancel := func() -> void:
		if not is_instance_valid(layer) or layer.is_queued_for_deletion():
			return
		layer.queue_free()
		_busy = false
		_refresh()
	yes.pressed.connect(func() -> void:
		layer.queue_free()
		_buy(slot))
	no.pressed.connect(cancel)
	# Cancel (gamepad B, Esc) and the phone's back gesture (Esc) press
	# Cancel; focus then goes back to the card (_refresh).
	var back := InputEventAction.new()
	back.action = &"ui_cancel"
	back.pressed = true
	no.shortcut = Shortcut.new()
	no.shortcut.events = [back]
	no.shortcut_in_tooltip = false
	yes.grab_focus.call_deferred()


func _buy(slot: int) -> void:
	var r: Dictionary = _shop.buy(slot)
	_busy = false
	if not bool(r["ok"]):
		_flash(str(r["reason"]), NodeUiKit.EMBER_RED)
		return
	_counter.nod = 1.0
	AudioDirector.play_sfx(&"coins")
	_flash("  ".join(PackedStringArray(r["lines"])), NodeUiKit.LICHEN)
	_save()
	_refresh()


func _on_haggle_pressed() -> void:
	if not _shop.can_haggle() or _busy:
		return
	_haggle_mode = not _haggle_mode
	_flash("Choose an item to haggle over." if _haggle_mode else "", NodeUiKit.STRAW)


func _haggle(slot: int) -> void:
	_haggle_mode = false
	_busy = true
	var roll: RollResult = _shop.haggle(slot, D20.new(Rng.streams))
	if roll == null:
		_busy = false
		_flash("You cannot haggle over that.", NodeUiKit.EMBER_RED)
		return
	await NodeUiKit.present_roll(self, roll, _run.luck, func() -> RollResult: return _shop.reroll_haggle())
	var tier: StringName = _shop.finish_haggle()
	var messages: Dictionary = {&"great": "A natural 20! Thirty off.", &"success": "Fifteen off. The merchant sighs.",
		&"failure": "The merchant will not budge.", &"fumble": "Insulted, the merchant marks it up."}
	_flash(str(messages.get(tier, "")), NodeUiKit.LICHEN if tier in [&"great", &"success"] else NodeUiKit.EMBER_RED)
	_busy = false
	_save()
	_refresh()


func _on_reroll() -> void:
	if _busy:
		return
	if _shop.reroll():
		AudioDirector.play_sfx(&"coins")
		_flash("Fresh stock on the counter.", NodeUiKit.STRAW)
		_save()
		_refresh()


func _on_leave() -> void:
	if _busy:
		return
	_busy = true
	_run.node_state["merchant"] = _shop.state
	RunState.flow.complete_node({"left_shop": true})
	if _demo:
		SceneRouter.go(&"title")


func _save() -> void:
	_run.node_state["merchant"] = _shop.state
	if not _demo:
		SaveService.request_save(&"node_choice")


func _flash(text: String, colour: Color) -> void:
	_toast.text = text
	_toast.add_theme_color_override(&"font_color", NodeUiKit.text_colour(colour))
	_toast.modulate.a = 1.0
	var t := create_tween()
	t.tween_interval(2.4)
	t.tween_property(_toast, "modulate:a", 0.0, 0.4)


func _wire_focus() -> void:
	var cards: Array[Node] = _grid.get_children()
	var n: int = cards.size()
	for i: int in n:
		var b: Button = cards[i]
		var left: int = i - 1 if i % COLUMNS != 0 else mini(i + COLUMNS - 1, n - 1)
		var right: int = i + 1 if (i % COLUMNS != COLUMNS - 1 and i + 1 < n) else i - (i % COLUMNS)
		var up: int = i - COLUMNS if i >= COLUMNS else -1
		var down: int = i + COLUMNS if i + COLUMNS < n else -1
		b.focus_neighbor_left = b.get_path_to(cards[left])
		b.focus_neighbor_right = b.get_path_to(cards[right])
		b.focus_neighbor_top = b.get_path_to(cards[up]) if up >= 0 else b.get_path_to(_leave_btn)
		b.focus_neighbor_bottom = b.get_path_to(cards[down]) if down >= 0 else b.get_path_to(b)
	if n > 0:
		for btn: Button in [_haggle_btn, _reroll_btn, _leave_btn]:
			btn.focus_neighbor_bottom = btn.get_path_to(cards[0])
