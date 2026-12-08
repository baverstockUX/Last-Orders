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
## Air between tankards, viewport px: a mug's handle never touches the next.
const PIP_GAP_PX: int = 4
## One width for every "Buy a round" button, so the column lines up.
const BUY_W: float = 134.0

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
## The patron whose disabled round button has focus ("" for none).
var _why_for: String = ""


func _init(p_db: GameDb, p_profile: ProfileData, p_flags: FlagStore, p_visit: int, p_focus: String = "") -> void:
	db = p_db
	profile = p_profile
	flags = p_flags
	visit = p_visit
	focus_patron = p_focus
	book = BondBook.new(db, profile)
	title = book.text("bond_page_title")
	frame_size = Vector2(620, 290)
	fit_height = true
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
	_answer.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	foot.add_child(_answer)
	# The purse wears the same ember icon as the tavern HUD chip.
	var purse := HBoxContainer.new()
	purse.add_theme_constant_override("separation", 3)
	purse.size_flags_vertical = Control.SIZE_SHRINK_BEGIN
	foot.add_child(purse)
	var ember := PixelIcon.new()
	ember.icon = &"ember"
	ember.custom_minimum_size = Vector2(12, 12)
	purse.add_child(ember)
	_embers = label("", 11, UiPalette.embers_text(P.N2, false))  # [lane:screens] Embers are Flame (5.0:1 on Soot)
	purse.add_child(_embers)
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
	var pip_w: int = BondGlyphs.PIP_PX * PIP_SCALE
	pips.custom_minimum_size = Vector2(4 * pip_w + 3 * PIP_GAP_PX, ROW_H)
	pips.draw.connect(func() -> void:
		var y0: float = roundf((pips.size.y - float(pip_w)) * 0.5)
		for i: int in 4:
			pips.draw_texture_rect(BondGlyphs.pip_texture(i < book.step(patron)),
				Rect2(Vector2(i * (pip_w + PIP_GAP_PX), y0), Vector2(pip_w, pip_w)), false))
	row.add_child(pips)
	var meta := VBoxContainer.new()
	meta.add_theme_constant_override("separation", 0)
	meta.custom_minimum_size = Vector2(104, 0)
	meta.alignment = BoxContainer.ALIGNMENT_CENTER
	var step_l := label("", 11, P.N8)
	meta.add_child(step_l)
	var bar := Control.new()
	bar.custom_minimum_size = Vector2(100, 4)
	# Progress inside the step: a Dusk track with a Pewter rim, filled in
	# Candle (a full bar at Kin).
	bar.draw.connect(func() -> void:
		var full: float = 1.0 if book.step(patron) >= BondRules.MAX_STEP else book.progress(patron)
		bar.draw_rect(Rect2(Vector2.ZERO, bar.size), P.N4)
		bar.draw_rect(Rect2(Vector2.ZERO, bar.size), P.N5, false, 1.0)
		if full > 0.0:
			bar.draw_rect(Rect2(Vector2.ZERO, Vector2(maxf(2.0, roundf(bar.size.x * full)), bar.size.y)), P.H4))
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
	keep_box.custom_minimum_size = Vector2(150, 0)
	keep_box.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	keep_box.alignment = BoxContainer.ALIGNMENT_CENTER
	var keep_l := label("", 11, P.W5)
	keep_l.text_overrun_behavior = TextServer.OVERRUN_TRIM_ELLIPSIS
	keep_box.add_child(keep_l)
	var keep_sub := label("", 11, P.N6)
	keep_box.add_child(keep_sub)
	row.add_child(keep_box)
	var buy := button("", 11)
	buy.size_flags_horizontal = Control.SIZE_SHRINK_END
	buy.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	buy.custom_minimum_size = Vector2(BUY_W, 0)
	buy.icon = PixelIcon.make_texture(&"ember")
	buy.icon_alignment = HORIZONTAL_ALIGNMENT_RIGHT
	buy.alignment = HORIZONTAL_ALIGNMENT_CENTER
	buy.focus_mode = Control.FOCUS_ALL
	buy.pressed.connect(_buy.bind(patron))
	buy.focus_entered.connect(_show_why.bind(patron))
	buy.focus_exited.connect(_show_why.bind(""))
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
		buy.text = book.text("round_button", {"cost": book.round_cost()})
		buy.tooltip_text = book.text("round_label", {"name": book.patron_name(p), "cost": book.round_cost()})
		buy.accessibility_name = buy.tooltip_text
		buy.disabled = not book.can_buy_round(p, visit)
	if _embers != null:
		_embers.text = embers_text(profile.embers)


## Why [param patron]'s round cannot be bought now ("" when it can).
func why_not(patron: String) -> String:
	if book.can_buy_round(patron, visit):
		return ""
	var name_s: String = book.patron_name(patron)
	if book.step(patron) >= BondRules.MAX_STEP:
		return book.text("round_kin", {"name": name_s, "step": book.step_name(BondRules.MAX_STEP)})
	if not book.round_open(visit):
		return book.text("round_done")
	return book.text("round_poor", {"cost": book.round_cost()})


# A disabled round button explains itself at the foot while it has focus;
# the patron's answer to a bought round is left alone.
func _show_why(patron: String) -> void:
	if _answer == null:
		return
	var why: String = why_not(patron) if not patron.is_empty() else ""
	if why.is_empty() and _why_for.is_empty():
		return
	_why_for = patron if not why.is_empty() else ""
	_answer.add_theme_color_override("font_color", P.N7 if not why.is_empty() else P.W6)
	_answer.text = why


func _buy(patron: String) -> void:
	if not book.buy_round(patron, visit):
		return
	AudioDirector.play_sfx(&"coins")
	_why_for = ""
	_answer.add_theme_color_override("font_color", P.W6)
	_answer.text = "%s: \"%s\"" % [book.patron_name(patron), BondTavern.round_line(db, flags, profile, patron)]
	round_bought.emit(patron)
	_refresh()
	_focus_first.call_deferred()
