extends Control
## Composition root of the Merchant node (scene id "merchant", run-economy.md).
## A shopkeeper's counter with the stock laid out as cards. Focus or hover
## shows the description and the price breakdown; buying asks to confirm.
## One haggle per visit (Charm check through the roll panel), paid stock
## rerolls, and Leave. Saves after every purchase, haggle and reroll.
##
## Debug: [code]-- --route=merchant --act=N --gold=N --shot=<png>[/code];
## [code]--auto=<slot>[/code] presses that card after a second;
## [code]--focus=<slot>[/code] opens with that card focused (evidence shots);
## [code]--auto-buy=<slot>[/code] buys that card after a second without the
## confirm dialog, [code]--fx-slow=N[/code] stretches the purchase feedback N
## times (to catch the icon mid-flight), [code]--text=125|150[/code] and
## [code]--reduce-motion[/code] set those options for the shot.
##
## Feel (balance.economy.merchant.feel): the focused card lifts; a purchase
## lifts the icon off its card and flies it along an arc to the status strip
## (the Pack count, or Luck for a Luck token), the gold counter ticks down
## and the card is stamped SOLD and dims; a price the purse cannot meet
## shakes. The keeper speaks one-line barks in a speech tag ([BarkPicker],
## balance.economy.merchant.barks). Reduce motion: no lift, flight or shake,
## the same changes with a short fade.
## Cues fired: shop_bell, coins, merchant_buy, pickup, ui_move, ui_denied.

const SEC: String = "economy"
const COLUMNS: int = 5
## One stock tile (a kit card: rarity or oak frame, dark icon slot, full
## name, price), game px.
const TILE := Vector2(118, 72)
## The icon slot's edge and its top-left inside a tile (clear of the frame's
## corner ornaments), game px.
const TILE_SLOT: int = 30
const TILE_PAD := Vector2(9, 9)
## A stock icon's edge (IconLibrary art), game px.
const ICON_PX: int = 24
## The name box beside the icon slot: the gap after the slot, the inset
## from the card's right edge (clear of the frame), and its top.
const NAME_GAP: float = 2.0
const NAME_RIGHT_INSET: float = 9.0
const NAME_TOP: float = 8.0
## The price row is at least this tall (one line of the price face at 100%).
const PRICE_ROW_MIN: float = 16.0
## Where the keeper's speech tag hangs (its top-left) and its widest text.
const SPEECH_AT := Vector2(378, 42)
const SPEECH_MAX_W: float = 196.0
## The purchase result line, on the counter's oak top.
const TOAST_RECT := Rect2(15, 111, 610, 16)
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
var _info: PanelContainer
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
var _feel: Dictionary = {}
var _barks: BarkPicker
var _speech: Control
var _speech_panel: PanelContainer
var _speech_label: Label
var _speech_tween: Tween
var _toast_tween: Tween
var _toast_panel: PanelContainer
var _fx: Control
var _pack: Label
## The gold the strip shows while it ticks down (-1: the run's own gold).
var _gold_shown: int = -1
## The Pack count the strip shows until a flying icon lands (-1: the real one).
var _pack_shown: int = -1
## The slot bought just now: its SOLD stamp lands on the next refresh.
var _fresh_sold: int = -1
## Focus moved by the screen itself (a refresh), not the player: no sound.
var _quiet_focus: bool = true
var _bought: bool = false
var _fx_slow: float = 1.0


func _ready() -> void:
	_db = GameData.db
	_demo = NodeUiKit.ensure_demo_run(_db)
	_run = RunState.data
	NodeUiKit.apply_debug_settings()
	NodeUiKit.apply_theme(self)
	set_anchors_preset(Control.PRESET_FULL_RECT)
	_shop = MerchantStock.new(_db, Rng.streams, _run, Profile.data, NodeUiKit.stat_provider(_run, _demo))
	_shop.open(_run.node_state.get("merchant", {}))
	var feel: Variant = _db.balance_value(SEC, "merchant.feel", {})
	_feel = feel if feel is Dictionary else {}
	_barks = BarkPicker.new(_db.balance_value(SEC, "merchant.barks", {}), Rng.streams.cosmetic())
	_run.node_state["merchant"] = _shop.state
	var focus_arg: String = str(NodeUiKit.user_args().get("focus", ""))
	if OS.is_debug_build() and focus_arg.is_valid_int():
		_focused_slot = int(focus_arg)
	_build()
	_refresh()
	AudioDirector.play_sfx(&"shop_bell")
	PauseMenu.attach(self)
	NodeUiKit.schedule_shot(self)
	_say(_barks.pick("enter"))
	if Bus.has_signal(&"settings_changed"):
		Bus.settings_changed.connect(_on_settings_changed)
	var auto: String = str(NodeUiKit.user_args().get("auto", ""))
	if OS.is_debug_build() and auto.is_valid_int():
		get_tree().create_timer(1.0).timeout.connect(_on_card.bind(int(auto)))
	var auto_buy: String = str(NodeUiKit.user_args().get("auto-buy", ""))
	if OS.is_debug_build():
		_fx_slow = maxf(1.0, float(NodeUiKit.user_args().get("fx-slow", "1")))
		if auto_buy.is_valid_int():
			get_tree().create_timer(1.0).timeout.connect(_buy.bind(int(auto_buy)))


# A feel value in seconds or px (balance.economy.merchant.feel).
func _f(key: String, fallback: float) -> float:
	return float(_feel.get(key, fallback))


# The Text size changed in the pause menu: the cards refit their names.
func _on_settings_changed(key: StringName) -> void:
	if key == &"text_scale_pct" and not _busy:
		_refresh.call_deferred()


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
	_counter.tapped.connect(func() -> void: _say("Take your time. Pick anything off the counter."))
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
	_info = info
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
	_info_body.text_overrun_behavior = TextServer.OVERRUN_TRIM_ELLIPSIS
	_info_body.custom_minimum_size = Vector2(596, 0)
	col.add_child(_info_body)

	var strip: PanelContainer = NodeUiKit.kit_strip()
	strip.position = Vector2(15, 336)
	strip.size = Vector2(200, 20)
	add_child(strip)
	var strip_row := HBoxContainer.new()
	strip_row.add_theme_constant_override(&"separation", 14)
	strip.add_child(strip_row)
	_status = NodeUiKit.label("", NodeUiKit.CANDLE, &"micro", false, UiKit.surface(&"inset"))
	strip_row.add_child(_status)
	# What the player carries (relics and belt): where a bought icon lands.
	_pack = NodeUiKit.label("", NodeUiKit.CANDLE, &"micro", false, UiKit.surface(&"inset"))
	strip_row.add_child(_pack)
	# The result of a purchase or a haggle, on the counter's oak top (clear
	# of the status strip and the key hints along the bottom).
	# It sits on a dark kit tag, so gains and losses keep their colours.
	_toast_panel = PanelContainer.new()
	_toast_panel.theme_type_variation = &"PanelTag"
	_toast_panel.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_toast_panel.modulate.a = 0.0
	add_child(_toast_panel)
	_toast = NodeUiKit.label("", NodeUiKit.SPARK, &"micro", false, UiKit.surface(&"tag"))
	_toast.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_toast_panel.add_child(_toast)
	_build_speech()
	# Flying icons, above the cards and below the confirm dialog.
	_fx = Control.new()
	_fx.set_anchors_preset(Control.PRESET_FULL_RECT)
	_fx.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(_fx)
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
	_quiet_focus = true
	for c: Node in _grid.get_children():
		_grid.remove_child(c)
		c.queue_free()
	var items: Array = _shop.items()
	for i: int in items.size():
		# A fixed seat in the grid; the card inside it may lift.
		var seat := Control.new()
		seat.custom_minimum_size = TILE
		seat.mouse_filter = Control.MOUSE_FILTER_IGNORE
		seat.add_child(_make_card(i))
		_grid.add_child(seat)
	_fresh_sold = -1
	_haggle_btn.disabled = not _shop.can_haggle()
	_haggle_btn.text = "Haggle" if _shop.can_haggle() else "Haggled"
	_haggle_btn.tooltip_text = "One Charm check per visit: %d%% to take 15%% off one item." % roundi(_shop.haggle_chance() * 100.0)
	var cost: int = _shop.reroll_cost()
	_reroll_btn.text = "Reroll %d" % cost
	_reroll_btn.disabled = cost > _run.gold
	_reroll_btn.tooltip_text = "Replace the relics, scroll and potions. The haggle stays used."
	_refresh_strip()
	_fit_info()
	_wire_focus()
	var cards: Array[Button] = _cards()
	if not cards.is_empty():
		var idx: int = clampi(_focused_slot, 0, cards.size() - 1)
		cards[idx].grab_focus.call_deferred()
		_show_info(idx)
	(func() -> void: _quiet_focus = false).call_deferred()


# The stock cards, in slot order (each sits in its seat in the grid).
func _cards() -> Array[Button]:
	var out: Array[Button] = []
	for seat: Node in _grid.get_children():
		if seat.get_child_count() > 0 and seat.get_child(0) is Button:
			out.append(seat.get_child(0) as Button)
	return out


# The status strip: HP, gold (the ticking value while it drains) and Luck,
# then what the player carries.
func _refresh_strip() -> void:
	var gold: int = _gold_shown if _gold_shown >= 0 else _run.gold
	_status.text = "HP %d/%d     Gold %s     Luck %d of %d" % [_run.hp, _run.max_hp, NodeUiKit.gold_text(gold), _run.luck, EconomyRules.luck_cap(_db)]
	_pack.text = "Pack %d" % (_pack_shown if _pack_shown >= 0 else pack_count(_run))
	var strip: Control = _status.get_parent().get_parent() as Control
	# One line of Micro text at any Text size, its bottom edge where it was.
	var h: float = maxf(20.0, ceilf(_status.get_theme_font(&"font").get_height(_status.get_theme_font_size(&"font_size"))))
	strip.size = Vector2(200, h)
	strip.position = Vector2(15, 356.0 - h)


## How many things [param run] carries that a shop can add to: relics and
## filled belt slots.
static func pack_count(run: RunData) -> int:
	var n: int = run.relics.size()
	for c: Variant in run.consumables:
		if c is String and not (c as String).is_empty():
			n += 1
	return n


# The info plate keeps to its height at any Text size: the description
# shows the lines that fit (the tooltip has it whole).
func _fit_info() -> void:
	var title_h: float = _info_title.get_theme_font(&"font").get_height(_info_title.get_theme_font_size(&"font_size"))
	var line_h: float = _info_body.get_theme_font(&"font").get_height(_info_body.get_theme_font_size(&"font_size"))
	var row_h: float = maxf(title_h, _info_chip.get_combined_minimum_size().y)
	var plan: Dictionary = info_plan(title_h, row_h, line_h, float(UiThemeBuilder.LINE_SPACING), (_status.get_parent().get_parent() as Control).position.y)
	_info.add_theme_stylebox_override(&"panel", UiKit.nine(&"panel-inset_normal", Vector4(8, plan["margin"], 8, plan["margin"])))
	_info.position.y = float(plan["y"])
	_info.size = Vector2(610, float(plan["h"]))
	_info_body.max_lines_visible = int(plan["lines"])


## Where the info plate sits and how many description lines it shows, for a
## title [param title_h] px tall (its row, with the stat mark,
## [param row_h]) and description lines of [param line_h] px
## ([param spacing] px apart), above a status strip whose top is at
## [param strip_top]: {"y", "h", "margin", "lines"}. At 100% Text size it is
## the plate as designed (two lines); a larger face slims the plate's
## margins and closes the gap under the cards so one whole line still fits.
static func info_plan(title_h: float, row_h: float, line_h: float, spacing: float, strip_top: float) -> Dictionary:
	var y: float = GRID_Y + TILE.y * 2.0 + float(GRID_GAP_V) + 2.0
	# The designed plate holds a title and a line with room to spare (the
	# second line grows the plate into the gap above the strip).
	if title_h + line_h + 6.0 <= INFO_H - 6.0:
		return {"y": y, "h": INFO_H, "margin": 3.0, "lines": 2}
	y -= 1.0
	var h: float = maxf(strip_top - y, row_h + line_h + 2.0)
	return {"y": y, "h": h, "margin": 1.0, "lines": maxi(1, int(floorf((h - 2.0 - row_h + spacing) / (line_h + spacing))))}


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
	var slot_box: PanelContainer = NodeUiKit.icon_slot(NodeUiKit.entry_icon(kind, str(it.get("id", ""))), (TILE_SLOT - ICON_PX) / 2, TILE_SLOT)
	slot_box.position = TILE_PAD
	b.add_child(slot_box)
	if sold:
		slot_box.modulate = NodeUiKit.ASH
	# The price row is one line of the price face at the player's Text
	# size; the name takes two lines at most in the box above it
	# ([MerchantTileText]: smaller steps, then an ellipsis), so it never
	# runs onto the price.
	var pct: int = UiThemeBuilder.live_text_pct()
	var price_y: float = price_row_y(pct)
	var box: Rect2 = name_box(pct)
	var fit: Dictionary = MerchantTileText.fit(_shop.display_name(slot), MerchantTileText.steps(pct), box.size.x, box.size.y)
	var name_l := _tile_label(str(fit["text"]), &"LabelInkMicro", UiPalette.CHAR, face)
	name_l.add_theme_font_override(&"font", fit["font"])
	name_l.add_theme_font_size_override(&"font_size", int(fit["size"]))
	name_l.add_theme_constant_override(&"line_spacing", 0)
	name_l.clip_text = true
	name_l.position = box.position
	name_l.size = box.size
	b.add_child(name_l)
	var price_l := _tile_label("", &"LabelInk", UiPalette.DARK_OAK, face)
	price_l.position = Vector2(TILE_PAD.x + 1, price_y)
	price_l.size = Vector2(TILE.x - TILE_PAD.x * 2 - 2, TILE.y - TILE_PAD.y - price_y)
	b.add_child(price_l)
	b.set_meta(&"price_label", price_l)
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
		# The stamp says it (the screen reader still hears "Sold").
		price_text = "Sold"
		var stamp := _SoldStamp.new()
		stamp.ink = UiPalette.readable_on(UiPalette.EMBER_RED, face)
		stamp.position = Vector2(TILE_PAD.x, price_y - 1.0)
		stamp.size = Vector2(46, TILE.y - TILE_PAD.y - price_y + 2.0)
		b.add_child(stamp)
		if slot == _fresh_sold:
			_land_stamp(stamp)
	else:
		var p: int = _shop.price_of(slot)
		price_text = "%d gold" % p
		if p > _run.gold:
			# Too dear: said in words as well as in red.
			price_l.add_theme_color_override(&"font_color", UiPalette.readable_on(UiPalette.EMBER_RED, face))
			note_l.text = "short"
		elif not str(it.get("haggle", "")).is_empty():
			note_l.text = "haggled" if str(it["haggle"]) != "fumble" else "marked up"
	price_l.text = "" if sold else price_text
	if chip != null:
		# Measured once the theme reaches the tile (and again when the text
		# size changes): the chip slims to its bands if the row is too full
		# (a note beside the price, or the price alone at a large Text size).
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
	b.focus_entered.connect(_on_card_lit.bind(slot))
	b.mouse_entered.connect(_on_card_lit.bind(slot))
	for sig: Signal in [b.focus_entered, b.focus_exited, b.mouse_entered, b.mouse_exited]:
		sig.connect(_light_tile.bind(b))
	_light_tile(b)
	return b


## The top of a card's price row at Text size [param pct] (one line of the
## price face, never less than [constant PRICE_ROW_MIN]), game px.
static func price_row_y(pct: int) -> float:
	var font: Font = UiFonts.font_for(&"body", &"", pct)
	var h: float = ceilf(font.get_height(UiThemeBuilder.role_size(&"body", pct)))
	return TILE.y - TILE_PAD.y - maxf(PRICE_ROW_MIN, h)


## The box a card's name is fitted into at Text size [param pct]: beside
## the icon slot, from the card's top to its price row.
static func name_box(pct: int) -> Rect2:
	var x: float = TILE_PAD.x + float(TILE_SLOT) + NAME_GAP
	return Rect2(x, NAME_TOP, TILE.x - x - NAME_RIGHT_INSET, price_row_y(pct) - NAME_TOP)


# A card took focus or the pointer: the info plate follows, and when the
# player moved there the move is heard.
func _on_card_lit(slot: int) -> void:
	if slot != _focused_slot and not _quiet_focus:
		AudioDirector.play_sfx(&"ui_move")
	_show_info(slot)


# Fits a tile's bottom row: the price on the left, the stat chip in the
# corner and the note between. When the price, the note and the chip with
# its icons do not all fit, the chip slims to its colour bands; the info
# plate still shows it in full.
func _fit_tile_row(price_v: Variant, note_v: Variant, chip_v: Variant) -> void:
	# Untyped on purpose: a refresh may have freed the card before this
	# deferred call lands.
	if not is_instance_valid(chip_v) or not is_instance_valid(price_v) or not is_instance_valid(note_v):
		return
	var price_l: Label = price_v
	var note_l: Label = note_v
	var chip: StatChip = chip_v
	if not chip.is_inside_tree():
		return
	var n: int = chip.stats.size()
	var room: float = TILE.x - TILE_CHIP_INSET.x - StatChip.compact_width(n) - price_l.position.x
	var need: float = _text_width(price_l) + TILE_NOTE_GAP + (_text_width(note_l) + TILE_NOTE_GAP if not note_l.text.is_empty() else 0.0)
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
	var lit: bool = b.has_focus() or b.is_hovered()
	# The lit card rises a little off the counter (not under Reduce motion).
	b.position.y = -roundf(_f("focus_lift_px", 2.0)) if lit and not NodeUiKit.motion_reduced() else 0.0
	if not b.disabled and lit:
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
	parts.append_array(Stakes.price_note(_run, _db))  # [lane:house-stakes]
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
		if reason == "Not enough gold":
			_shake_price(slot)
			_say(_barks.pick("cant_afford"))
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
	var gold_before: int = _run.gold
	var pack_before: int = pack_count(_run)
	var it: Dictionary = _shop.item(slot)
	var kind: String = str(it.get("kind", ""))
	var icon: Texture2D = NodeUiKit.entry_icon(kind, str(it.get("id", "")))
	var cards: Array[Button] = _cards()
	var from: Vector2 = Vector2.ZERO
	if slot >= 0 and slot < cards.size():
		from = cards[slot].global_position + TILE_PAD + Vector2.ONE * float(TILE_SLOT - ICON_PX) * 0.5
	var r: Dictionary = _shop.buy(slot)
	_busy = false
	if not bool(r["ok"]):
		_flash(str(r["reason"]), NodeUiKit.EMBER_RED)
		return
	_bought = true
	_counter.nod = 1.0
	AudioDirector.play_sfx(&"coins")
	AudioDirector.play_sfx(&"merchant_buy")
	_flash("  ".join(PackedStringArray(r["lines"])), NodeUiKit.LICHEN)
	_say(_barks.pick("buy"))
	_save()
	_fresh_sold = slot
	_drain_gold(gold_before)
	_pack_shown = pack_before
	_refresh()
	_fly_icon(icon, from, kind == MerchantStock.KIND_LUCK)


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
	_say(_barks.pick("haggle_win" if tier in [&"great", &"success"] else "haggle_fail"))
	_busy = false
	_save()
	_refresh()


func _on_reroll() -> void:
	if _busy:
		return
	var gold_before: int = _run.gold
	if _shop.reroll():
		AudioDirector.play_sfx(&"coins")
		_flash("Fresh stock on the counter.", NodeUiKit.STRAW)
		_say(_barks.pick("reroll"))
		_save()
		_drain_gold(gold_before)
		_refresh()


func _on_leave() -> void:
	if _busy:
		return
	_busy = true
	_run.node_state["merchant"] = _shop.state
	if not _bought:
		# A parting word for the window-shopper, then out.
		var line: String = _barks.pick("leave_empty")
		var hold: float = _f("leave_hold_s", 0.7)
		if not line.is_empty() and hold > 0.0:
			_say(line)
			await get_tree().create_timer(hold).timeout
	RunState.flow.complete_node({"left_shop": true})
	if _demo:
		SceneRouter.go(&"title")


func _save() -> void:
	_run.node_state["merchant"] = _shop.state
	if not _demo:
		SaveService.request_save(&"node_choice")


func _flash(text: String, colour: Color) -> void:
	if _toast_tween != null:
		_toast_tween.kill()
	if text.is_empty():
		_toast_panel.modulate.a = 0.0
		return
	_toast.text = text
	_toast.add_theme_color_override(&"font_color", NodeUiKit.text_colour(colour, UiKit.surface(&"tag")))
	_toast_panel.reset_size()
	# Centred on the counter's oak top, its bottom edge on the frame's.
	_toast_panel.position = Vector2(roundf(TOAST_RECT.get_center().x - _toast_panel.size.x * 0.5), roundf(TOAST_RECT.end.y - _toast_panel.size.y))
	_toast_panel.modulate.a = 1.0
	_toast_tween = create_tween()
	_toast_tween.tween_interval(_f("toast_s", 2.4))
	_toast_tween.tween_property(_toast_panel, "modulate:a", 0.0, 0.4)


# --- The keeper's speech tag -------------------------------------------------

func _build_speech() -> void:
	# A holder, so the tag and its tail move and fade as one.
	_speech = Control.new()
	_speech.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_speech.position = SPEECH_AT
	_speech.modulate.a = 0.0
	add_child(_speech)
	_speech_panel = PanelContainer.new()
	_speech_panel.theme_type_variation = &"PanelTag"
	_speech_panel.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_speech.add_child(_speech_panel)
	_speech_label = NodeUiKit.label("", NodeUiKit.CANDLE, &"micro", false, UiKit.surface(&"tag"))
	_speech_label.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_speech_panel.add_child(_speech_label)
	# The tag's tail points at the keeper's hood.
	var tail := _SpeechTail.new()
	tail.colour = UiKit.surface(&"tag")
	tail.position = Vector2(-5, 6)
	tail.size = Vector2(5, 7)
	_speech.add_child(tail)


# The keeper says [param line] in the speech tag for bark_s seconds ("" says
# nothing). The tag steps in from the keeper's side; Reduce motion fades it.
func _say(line: String) -> void:
	if line.is_empty() or _speech == null:
		return
	# Wrapped here (two or three short lines at most), so the tag is exactly
	# as big as its words.
	var font: Font = _speech_label.get_theme_font(&"font")
	var fs: int = _speech_label.get_theme_font_size(&"font_size")
	_speech_label.text = "\n".join(MerchantTileText.wrap_name(line, font, fs, SPEECH_MAX_W))
	_speech_panel.reset_size()
	if _speech_tween != null:
		_speech_tween.kill()
	_speech_tween = create_tween()
	_speech.modulate.a = 1.0
	if NodeUiKit.motion_reduced():
		_speech.position = SPEECH_AT
		_speech.modulate.a = 0.0
		_speech_tween.tween_property(_speech, "modulate:a", 1.0, _f("reduced_fade_s", 0.15))
	else:
		# Two whole-pixel steps out from the keeper.
		_speech.position = SPEECH_AT + Vector2(-4, 0)
		_speech_tween.tween_interval(0.05)
		_speech_tween.tween_callback(func() -> void: _speech.position = SPEECH_AT + Vector2(-2, 0))
		_speech_tween.tween_interval(0.05)
		_speech_tween.tween_callback(func() -> void: _speech.position = SPEECH_AT)
	_speech_tween.tween_interval(_f("bark_s", 3.0))
	_speech_tween.tween_property(_speech, "modulate:a", 0.0, 0.2)


## The tail of the keeper's speech tag: a small stepped wedge pointing left.
class _SpeechTail:
	extends Control

	var colour: Color = Color.WHITE

	func _init() -> void:
		mouse_filter = Control.MOUSE_FILTER_IGNORE

	func _draw() -> void:
		# Columns 1 px wide, shorter towards the point.
		for x: int in int(size.x):
			var h: float = float(x) + 1.0
			draw_rect(Rect2(float(x), roundf((size.y - h) * 0.5), 1.0, h), colour)


# --- Purchase feedback ---------------------------------------------------------

## The SOLD mark on a bought card: a boxed stamp in ink where the price was.
class _SoldStamp:
	extends Control

	var ink: Color = Color.RED
	## Whole-pixel offset while the stamp lands.
	var drop: float = 0.0:
		set(v):
			drop = v
			queue_redraw()

	func _init() -> void:
		mouse_filter = Control.MOUSE_FILTER_IGNORE

	func _draw() -> void:
		var font: Font = get_theme_font(&"font", &"LabelInkMicro")
		var fs: int = get_theme_font_size(&"font_size", &"LabelInkMicro")
		var text: String = "SOLD"
		var tw: float = ceilf(font.get_string_size(text, HORIZONTAL_ALIGNMENT_LEFT, -1.0, fs).x)
		var r := Rect2(0.0, roundf(drop), tw + 8.0, size.y)
		# A double rule, like a rubber stamp's border.
		draw_rect(r, ink, false, 1.0)
		draw_rect(r.grow(-2.0), Color(ink, 0.55), false, 1.0)
		var base: float = roundf(r.position.y + (r.size.y - font.get_height(fs)) * 0.5 + font.get_ascent(fs))
		draw_string(font, Vector2(r.position.x + 4.0, base), text, HORIZONTAL_ALIGNMENT_LEFT, -1.0, fs, ink)


# The stamp comes down on a card bought just now: three whole-pixel steps
# and a 1 px press (a fade under Reduce motion).
func _land_stamp(stamp: _SoldStamp) -> void:
	var s: float = _f("stamp_s", 0.16) * _fx_slow
	var t := stamp.create_tween()
	if NodeUiKit.motion_reduced():
		stamp.modulate.a = 0.0
		t.tween_property(stamp, "modulate:a", 1.0, _f("reduced_fade_s", 0.15))
		return
	stamp.drop = -6.0
	stamp.modulate.a = 0.0
	t.tween_interval(_f("buy_lift_s", 0.12) * _fx_slow)
	t.tween_callback(func() -> void: stamp.modulate.a = 1.0)
	for d: float in [-3.0, 1.0, 0.0]:
		t.tween_interval(s / 3.0)
		t.tween_callback(func() -> void: stamp.drop = d)


# The price of [param slot] shakes: the purse is short (not under Reduce motion).
func _shake_price(slot: int) -> void:
	var cards: Array[Button] = _cards()
	if slot < 0 or slot >= cards.size() or NodeUiKit.motion_reduced():
		return
	var price_l: Label = cards[slot].get_meta(&"price_label", null) as Label
	if price_l == null:
		return
	var home: float = TILE_PAD.x + 1.0
	var px: float = roundf(_f("price_shake_px", 2.0))
	var t := price_l.create_tween()
	var offsets: Array[float] = [px, -px, px, -px, 0.0]
	for o: float in offsets:
		t.tween_callback(func() -> void: price_l.position.x = home + o)
		t.tween_interval(_f("price_shake_s", 0.24) / float(offsets.size()))


# The strip's gold ticks down from [param from] to the run's gold in whole
# steps (at once under Reduce motion).
func _drain_gold(from: int) -> void:
	var to: int = _run.gold
	if from == to or NodeUiKit.motion_reduced():
		_gold_shown = -1
		return
	_gold_shown = from
	var steps: int = maxi(1, int(_f("gold_tick_steps", 10.0)))
	var t := create_tween()
	for i: int in range(1, steps + 1):
		t.tween_interval(_f("gold_tick_s", 0.5) * _fx_slow / float(steps))
		t.tween_callback(func() -> void:
			_gold_shown = roundi(lerpf(float(from), float(to), float(i) / float(steps)))
			_refresh_strip())
	t.tween_callback(func() -> void:
		_gold_shown = -1
		_refresh_strip())


# The bought [param icon] lifts off its card at [param from] and flies along
# an arc to where it goes: the strip's Pack count, or Luck for a Luck token.
# Reduce motion: it fades out over the card and the count changes.
func _fly_icon(icon: Texture2D, from: Vector2, to_luck: bool) -> void:
	var land := func() -> void:
		_pack_shown = -1
		_refresh_strip()
		AudioDirector.play_sfx(&"pickup")
		var lit: Label = _status if to_luck else _pack
		lit.modulate = NodeUiKit.SPARK
		lit.create_tween().tween_property(lit, "modulate", Color.WHITE, 0.3)
	if icon == null or from == Vector2.ZERO:
		land.call()
		return
	var fly := TextureRect.new()
	fly.texture = icon
	fly.stretch_mode = TextureRect.STRETCH_KEEP
	fly.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	fly.mouse_filter = Control.MOUSE_FILTER_IGNORE
	fly.position = from - global_position
	_fx.add_child(fly)
	var t := fly.create_tween()
	if NodeUiKit.motion_reduced():
		t.tween_property(fly, "modulate:a", 0.0, _f("reduced_fade_s", 0.15))
		t.tween_callback(land)
		t.tween_callback(fly.queue_free)
		return
	var start: Vector2 = fly.position
	var lift: float = roundf(_f("buy_lift_px", 6.0))
	var target: Control = _status if to_luck else _pack
	# Laid out by now or not, the strip's row is where it was last frame.
	var to: Vector2 = target.global_position - global_position + Vector2(target.size.x - (8.0 if to_luck else float(ICON_PX) * 0.5), -float(ICON_PX) * 0.5 + target.size.y * 0.5)
	if to_luck:
		to.x -= float(ICON_PX) * 0.5
	var top: Vector2 = start + Vector2(0.0, -lift)
	var steps: int = int(_f("fly_steps", 12.0))
	var arc: float = _f("fly_arc_px", 28.0)
	t.tween_method(func(k: float) -> void: fly.position = start.lerp(top, k).round(), 0.0, 1.0, _f("buy_lift_s", 0.12) * _fx_slow)
	t.tween_method(func(k: float) -> void: fly.position = NodeUiKit.arc_point(top, to, arc, steps, k), 0.0, 1.0, _f("fly_s", 0.42) * _fx_slow)
	t.tween_callback(land)
	t.tween_callback(fly.queue_free)


func _wire_focus() -> void:
	var cards: Array[Button] = _cards()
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
