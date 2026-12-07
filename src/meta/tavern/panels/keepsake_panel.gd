class_name KeepsakePanel
extends TavernPanel
## The Keepsake Shelf by the cellar door (design/gdd/scorecard/bonds-keepsakes.md
## rule 6): every patron's keepsake as a card (owned ones lit, the rest dark
## until that bond grows) plus "Travel light". Focusing or tapping a card
## shows what it gives and what it costs; pressing the chosen card again, or
## Carry, takes it down the cellar. Keyboard, gamepad and touch all move
## focus through the cards and onto Carry.
## [codeblock]
## var shelf := KeepsakePanel.new(db, profile)
## shelf.carried.connect(func(id: String) -> void: descend())
## [/codeblock]

## The player chose [param keepsake_id] ("" travels light) and is going down.
signal carried(keepsake_id: String)

const CARD: Vector2 = Vector2(58, 58)
const ICON_SCALE: int = 3
## A focus that arrived this recently was the same tap as the press, so the
## press only selects.
const FOCUS_TAP_MS: int = 80

var db: GameDb
var profile: ProfileData
var book: BondBook

var _selected: String = ""
var _cards: Dictionary = {}
var _focused_ms: Dictionary = {}
var _name: Label
var _tag: Label
var _gain: Label
var _cost: Label
var _blurb: Label
var _carry: Button


func _init(p_db: GameDb, p_profile: ProfileData) -> void:
	db = p_db
	profile = p_profile
	book = BondBook.new(db, profile)
	title = book.text("shelf_title")
	frame_size = Vector2(540, 280)
	footer = "Confirm: carry    Cancel: step back"
	_selected = book.chosen()


func _build() -> void:
	body.add_child(label(book.text("shelf_hint"), 11, P.N7))
	var row := HBoxContainer.new()
	row.alignment = BoxContainer.ALIGNMENT_CENTER
	row.add_theme_constant_override("separation", 6)
	body.add_child(row)
	row.add_child(_card(""))
	for p: String in book.patrons():
		var k: Dictionary = book.keepsake_of(p)
		if k.is_empty():
			continue
		if not book.owns(str(k["id"])) and not book.is_present(p):
			continue
		row.add_child(_card(str(k["id"])))
	var info := VBoxContainer.new()
	info.add_theme_constant_override("separation", 1)
	info.custom_minimum_size = Vector2(500, 96)
	body.add_child(info)
	var head := HBoxContainer.new()
	head.add_theme_constant_override("separation", 8)
	info.add_child(head)
	_name = label("", 14, P.W6)
	head.add_child(_name)
	_tag = label("", 11, P.N6)
	_tag.size_flags_vertical = Control.SIZE_SHRINK_END
	head.add_child(_tag)
	_gain = para("", 500, 12, P.L3)
	info.add_child(_gain)
	_cost = para("", 500, 12, P.F4)
	info.add_child(_cost)
	_blurb = para("", 500, 11, P.N6)
	info.add_child(_blurb)
	_carry = button(book.text("carry"))
	_carry.theme_type_variation = &"ButtonPrimary"
	_carry.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	_carry.pressed.connect(confirm)
	body.add_child(_carry)
	_show(_selected)
	_label_carry()


func _label_carry() -> void:
	if _carry == null:
		return
	if _selected.is_empty():
		_carry.text = book.text("none_name")
	else:
		_carry.text = "%s: %s" % [book.text("carry"), str(db.entry(&"keepsakes", _selected).get("name", _selected))]


func _first_focus() -> Control:
	return _cards.get(_selected, _carry)


## The keepsake id selected now ("" for travelling light).
func selected() -> String:
	return _selected


## Selects [param keepsake_id] (ignored when it is not owned).
func select(keepsake_id: String) -> void:
	if not keepsake_id.is_empty() and not book.owns(keepsake_id):
		_show(keepsake_id)
		return
	_selected = keepsake_id
	_show(keepsake_id)
	_label_carry()
	for id: String in _cards:
		(_cards[id] as Control).queue_redraw()


## Carries the selected keepsake: records the choice, emits [signal carried]
## and closes.
func confirm() -> void:
	if _closing:
		return
	book.choose(_selected)
	carried.emit(_selected)
	dismiss()


func _card(id: String) -> Button:
	var b := Button.new()
	b.custom_minimum_size = CARD
	b.focus_mode = Control.FOCUS_ALL
	b.flat = true
	var entry: Dictionary = db.entry(&"keepsakes", id) if not id.is_empty() else {}
	b.tooltip_text = str(entry.get("name", book.text("none_name")))
	b.draw.connect(_draw_card.bind(b, id))
	b.focus_entered.connect(func() -> void:
		_focused_ms[id] = Time.get_ticks_msec()
		select(id))
	b.mouse_entered.connect(func() -> void: _show(id))
	b.mouse_exited.connect(func() -> void: _show(_selected))
	b.pressed.connect(_on_card_pressed.bind(id))
	_cards[id] = b
	return b


func _on_card_pressed(id: String) -> void:
	if not id.is_empty() and not book.owns(id):
		return
	var fresh: bool = Time.get_ticks_msec() - int(_focused_ms.get(id, -100000)) < FOCUS_TAP_MS
	if id == _selected and not fresh:
		confirm()
	else:
		select(id)


func _draw_card(b: Button, id: String) -> void:
	var owned: bool = id.is_empty() or book.owns(id)
	var r := Rect2(Vector2.ZERO, b.size)
	var chosen: bool = id == _selected
	b.draw_rect(r, P.N2 if not chosen else P.W1)
	var edge: Color = P.H5 if chosen else (P.W3 if owned else P.N4)
	if b.has_focus():
		edge = P.F6
	b.draw_rect(r.grow(-1), edge, false, 2.0 if (chosen or b.has_focus()) else 1.0)
	var entry: Dictionary = db.entry(&"keepsakes", id) if not id.is_empty() else {}
	var tex: Texture2D = BondGlyphs.keepsake_texture(entry)
	var s: Vector2 = tex.get_size() * float(ICON_SCALE)
	var pos: Vector2 = ((b.size - s) * 0.5 - Vector2(0, 4)).round()
	b.draw_texture_rect(tex, Rect2(pos, s), false, Color.WHITE if owned else Color(P.N3, 1.0))
	if not id.is_empty() and owned:
		var rank: int = book.rank(id)
		for i: int in 3:
			var c: Color = P.H5 if i < rank else P.N4
			b.draw_rect(Rect2(Vector2(b.size.x * 0.5 - 10 + i * 8, b.size.y - 8), Vector2(4, 4)), c)


func _show(id: String) -> void:
	if _name == null:
		return
	if id.is_empty():
		_name.text = book.text("none_name")
		_tag.text = ""
		_gain.text = book.text("none_detail")
		_cost.text = ""
		_blurb.text = ""
		return
	var k: Dictionary = db.entry(&"keepsakes", id)
	var patron: String = str(k.get("patron", ""))
	var fam: String = str(k.get("family", ""))
	var fam_name: String = db.balance_string(BondBook.SECTION, "ui.family_names." + fam, fam.capitalize())
	_name.text = str(k.get("name", id))
	if book.owns(id):
		var rank: int = book.rank(id)
		var r: Dictionary = Keepsakes.rank_def(db, id, rank)
		_tag.text = "%s  %s" % [fam_name, book.text("rank", {"rank": rank})]
		_gain.text = str(r.get("gain", ""))
		_cost.text = str(r.get("cost", ""))
		_blurb.text = str(k.get("blurb", ""))
	else:
		_tag.text = fam_name
		_gain.text = book.text("locked", {"name": book.patron_name(patron)})
		_cost.text = ""
		_blurb.text = ""
