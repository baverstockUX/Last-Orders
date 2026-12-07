class_name BondPanel
extends TavernPanel
## The Bonds page (design/gdd/scorecard/bonds-keepsakes.md): one row per
## patron in the tavern with their tankard pips, the step's name, progress to
## the next step, their keepsake (lit and ranked once given, dark before) and a
## "Buy a round" button (once a visit, Embers). A bought round shows the
## patron's answer at the foot of the page.
## [codeblock]
## var page := BondPanel.new(db, profile, flags, visit, "pip")
## page.round_bought.connect(func(p: String) -> void: refresh_hud())
## [/codeblock]

## A round was bought for [param patron].
signal round_bought(patron: String)

const ROW_H: float = 26.0
const PIP_SCALE: int = 2

var db: GameDb
var profile: ProfileData
var flags: FlagStore
var book: BondBook
var visit: int = 0
## The patron whose row takes focus first ("" for the first row).
var focus_patron: String = ""

var _rows: Dictionary = {}
var _buttons: Dictionary = {}
var _answer: Label
var _embers: Label


func _init(p_db: GameDb, p_profile: ProfileData, p_flags: FlagStore, p_visit: int, p_focus: String = "") -> void:
	db = p_db
	profile = p_profile
	flags = p_flags
	visit = p_visit
	focus_patron = p_focus
	book = BondBook.new(db, profile)
	title = book.text("bond_page_title")
	frame_size = Vector2(560, 290)
	parchment = false
	footer = "Confirm: buy a round    Cancel: close"


func _build() -> void:
	body.add_child(label(book.text("bond_page_hint"), 11, P.N7))
	var list := VBoxContainer.new()
	list.add_theme_constant_override("separation", 2)
	body.add_child(list)
	for p: String in book.patrons():
		if not book.is_present(p, flags):
			continue
		list.add_child(_row(p))
	var foot := HBoxContainer.new()
	foot.add_theme_constant_override("separation", 10)
	body.add_child(foot)
	_answer = para("", 400, 12, P.W6)
	foot.add_child(_answer)
	_embers = label("", 11, P.N6)
	_embers.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_embers.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
	foot.add_child(_embers)
	_refresh()


func _first_focus() -> Control:
	var b: Variant = _buttons.get(focus_patron)
	if b is Button and not (b as Button).disabled:
		return b
	return super._first_focus()


func _row(patron: String) -> Control:
	var row := HBoxContainer.new()
	row.custom_minimum_size = Vector2(0, ROW_H)
	row.add_theme_constant_override("separation", 8)
	var name_l := label(book.patron_name(patron), 12, P.W6)
	name_l.custom_minimum_size = Vector2(58, 0)
	row.add_child(name_l)
	var pips := Control.new()
	pips.custom_minimum_size = Vector2(4 * 8 * PIP_SCALE + 3 * PIP_SCALE, ROW_H)
	pips.draw.connect(func() -> void:
		BondGlyphs.draw_pips(pips, pips.size * 0.5, book.step(patron), PIP_SCALE))
	row.add_child(pips)
	var meta := VBoxContainer.new()
	meta.add_theme_constant_override("separation", 0)
	meta.custom_minimum_size = Vector2(92, 0)
	var step_l := label("", 11, P.N8)
	meta.add_child(step_l)
	var bar := Control.new()
	bar.custom_minimum_size = Vector2(88, 4)
	bar.draw.connect(func() -> void:
		bar.draw_rect(Rect2(Vector2.ZERO, bar.size), P.N3)
		bar.draw_rect(Rect2(Vector2.ZERO, Vector2(roundf(bar.size.x * book.progress(patron)), bar.size.y)), P.H4))
	meta.add_child(bar)
	row.add_child(meta)
	var keep := Control.new()
	keep.custom_minimum_size = Vector2(24, ROW_H)
	var k: Dictionary = book.keepsake_of(patron)
	keep.draw.connect(func() -> void:
		var tex: Texture2D = BondGlyphs.keepsake_texture(k)
		var owned: bool = book.owns(str(k.get("id", "")))
		keep.draw_texture_rect(tex, Rect2(((keep.size - Vector2(24, 24)) * 0.5).round(), Vector2(24, 24)), false,
			Color.WHITE if owned else P.N3))
	row.add_child(keep)
	var keep_box := VBoxContainer.new()
	keep_box.add_theme_constant_override("separation", -2)
	keep_box.custom_minimum_size = Vector2(170, 0)
	keep_box.alignment = BoxContainer.ALIGNMENT_CENTER
	var keep_l := label("", 11, P.W5)
	keep_l.clip_text = true
	keep_box.add_child(keep_l)
	var keep_sub := label("", 11, P.N6)
	keep_box.add_child(keep_sub)
	row.add_child(keep_box)
	var buy := button("", 11)
	buy.size_flags_horizontal = Control.SIZE_SHRINK_END
	buy.pressed.connect(_buy.bind(patron))
	row.add_child(buy)
	_rows[patron] = {"step": step_l, "keep": keep_l, "keep_sub": keep_sub, "pips": pips, "bar": bar, "icon": keep}
	_buttons[patron] = buy
	return row


func _refresh() -> void:
	for p: String in _rows:
		var r: Dictionary = _rows[p]
		var step: int = book.step(p)
		(r["step"] as Label).text = book.step_name(step)
		var k: Dictionary = book.keepsake_of(p)
		var kid: String = str(k.get("id", ""))
		var keep_l: Label = r["keep"]
		var keep_sub: Label = r["keep_sub"]
		keep_l.text = str(k.get("name", kid))
		if book.owns(kid):
			keep_l.add_theme_color_override("font_color", P.W5)
			keep_sub.text = book.text("rank", {"rank": book.rank(kid)}) + " of 3"
		else:
			keep_l.add_theme_color_override("font_color", P.N5)
			keep_sub.text = book.text("given_at", {"step": book.step_name(db.balance_int(BondBook.SECTION, "keepsake_step", 2))})
		for key: String in ["pips", "bar", "icon"]:
			(r[key] as Control).queue_redraw()
		var buy: Button = _buttons[p]
		buy.text = "Round, %d" % book.round_cost()
		buy.tooltip_text = book.text("round_label", {"name": book.patron_name(p), "cost": book.round_cost()})
		buy.disabled = not book.can_buy_round(p, visit)
	if _embers != null:
		_embers.text = embers_text(profile.embers) if book.round_open(visit) else book.text("round_done")


func _buy(patron: String) -> void:
	if not book.buy_round(patron, visit):
		return
	AudioDirector.play_sfx(&"coins")
	_answer.text = "%s: \"%s\"" % [book.patron_name(patron), BondTavern.round_line(db, flags, profile, patron)]
	round_bought.emit(patron)
	_refresh()
	_focus_first.call_deferred()
