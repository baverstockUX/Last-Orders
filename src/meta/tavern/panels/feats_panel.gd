class_name FeatsPanel
extends TavernPanel
## Mara's tab (design/gdd/feats.md): the slate behind the bar. Every feat
## is a chalked line under its tier; a done line pays its Embers once, when
## the player claims it here. Claiming strikes the line, stamps it and
## sends Embers flying to the counter in the header, which counts up as
## they land. The detail pane follows focus and says what a line takes.
## Under Reduce motion the line is simply struck and the counter rolls.
##
## Usage:
## [codeblock]
## var panel := FeatsPanel.new(FeatBook.from_db(db, profile), profile)
## panel.claimed.connect(func(id: String, embers: int) -> void: _refresh())
## overlay.add_child(panel)
## panel.popup()
## [/codeblock]

## A feat was claimed and paid [param embers].
signal claimed(feat_id: String, embers: int)

const SLATE: Color = FeatsRow.SLATE

var book: FeatBook
var profile: ProfileData
## Reduce motion (set by the opener before the panel enters the tree).
var reduced_motion: bool = false
var _list: VBoxContainer
var _rows: Dictionary = {}
var _tally: Label
var _embers: Label
var _purse_icon: PixelIcon
var _note: Label
var _detail_name: Label
var _detail_tier: Label
var _detail_hint: Label
var _detail_progress: Label
var _detail_price: HBoxContainer
var _detail_state: Label
var _motes: FeatsMotes
var _selected: String = ""
var _shown: float = 0.0
var _count_tween: Tween
var _db: GameDb


## [param p_db] (optional) supplies the Gentle Nights words; without it no
## feat is marked.
func _init(p_book: FeatBook, p_profile: ProfileData, p_db: GameDb = null) -> void:
	book = p_book
	profile = p_profile
	_db = p_db
	title = book.text("panel_title", "Mara's Tab")
	frame_size = Vector2(568, 292)
	footer = book.text("footer", "Confirm: claim    Cancel: leave")


## The talk menu's line for the tab, with how many are waiting when any are.
static func feats_service_label(p_book: FeatBook) -> String:
	var n: int = p_book.claimable().size()
	if n > 0:
		return p_book.text("service_claimable", "Mara's tab ({n})", {"n": n})
	return p_book.text("service", "Mara's tab")


## The note under the slate for the book's state.
static func feats_note(p_book: FeatBook) -> String:
	var n: int = p_book.claimable().size()
	if n > 0:
		return p_book.text("claimable_note", "", {"n": n})
	if p_book.done_count() == 0:
		return p_book.text("empty_note", "")
	if p_book.claimed_count() >= p_book.total():
		return p_book.text("all_done_note", "")
	return p_book.text("open_note", "")


func _build() -> void:
	_shown = float(profile.embers)
	var head := HBoxContainer.new()
	head.add_theme_constant_override("separation", 3)
	body.add_child(head)
	_tally = label("", 12, P.N7)
	_tally.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	head.add_child(_tally)
	_purse_icon = PixelIcon.new()
	_purse_icon.icon = &"ember"
	_purse_icon.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	_purse_icon.mouse_filter = Control.MOUSE_FILTER_IGNORE
	head.add_child(_purse_icon)
	_embers = label("", 12, P.F4)
	head.add_child(_embers)
	var row := HBoxContainer.new()
	row.add_theme_constant_override("separation", 10)
	row.size_flags_vertical = Control.SIZE_EXPAND_FILL
	body.add_child(row)
	# The slate: Soot in an oak frame, the lines chalked on it.
	var slate := PanelContainer.new()
	var board := StyleBoxFlat.new()
	board.bg_color = SLATE
	board.border_color = P.W3
	board.set_border_width_all(2)
	board.set_content_margin_all(5)
	slate.add_theme_stylebox_override(&"panel", board)
	slate.size_flags_vertical = Control.SIZE_EXPAND_FILL
	slate.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	row.add_child(slate)
	var scroll := ScrollContainer.new()
	scroll.custom_minimum_size = Vector2(270, 0)
	scroll.size_flags_vertical = Control.SIZE_EXPAND_FILL
	scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	scroll.follow_focus = true
	slate.add_child(scroll)
	_list = VBoxContainer.new()
	_list.add_theme_constant_override("separation", 1)
	_list.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_list.set_meta(&"key_hint_context", "feats")
	scroll.add_child(_list)
	var well := PanelContainer.new()
	well.theme_type_variation = &"PanelInset"
	well.size_flags_vertical = Control.SIZE_EXPAND_FILL
	row.add_child(well)
	var detail := VBoxContainer.new()
	detail.custom_minimum_size = Vector2(214, 0)
	detail.add_theme_constant_override("separation", 4)
	well.add_child(detail)
	_detail_name = para("", 214, 16, P.H5)
	_detail_tier = label("", 10, P.F5)
	_detail_hint = para("", 214, 12, P.N7)
	_detail_progress = label("", 12, P.N8)
	_detail_price = HBoxContainer.new()
	_detail_price.add_theme_constant_override("separation", 2)
	_detail_price.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_detail_state = para("", 214, 12, P.N8)
	for n: Control in [_detail_name, _detail_tier, _detail_hint, _detail_progress, _detail_price, _detail_state]:
		detail.add_child(n)
	_note = para("", frame_size.x - 40.0, 12, P.N7)
	body.add_child(_note)
	_motes = FeatsMotes.new()
	_motes.gap_s = book.ui_num("mote_gap_s", 0.05)
	_motes.fly_s = book.ui_num("mote_fly_s", 0.42)
	_motes.arc_px = book.ui_num("mote_arc_px", 26.0)
	add_child(_motes)
	_fill()
	_refresh_head()


## Shows the panel; the lines chalk in one after another.
func popup() -> void:
	super.popup()
	if reduced_motion:
		return
	var gap: float = book.ui_num("row_stagger_s", 0.03)
	var i: int = 0
	for c: Node in _list.get_children():
		var item := c as Control
		item.modulate.a = 0.0
		var tw := item.create_tween()
		tw.tween_interval(gap * float(i))
		tw.tween_property(item, "modulate:a", 1.0, 0.1)
		i += 1


## The line of [param id], or null.
func row(id: String) -> FeatsRow:
	return _rows.get(id)


## Ids in the order the slate lists them.
func row_ids() -> Array[String]:
	return book.ordered()


## Claims [param id] as a press on its line does. Returns the Embers paid
## (0 when the line is not claimable).
func claim(id: String) -> int:
	_select(id)
	var paid: int = FeatPayout.claim(book, profile, id)
	var line: FeatsRow = row(id)
	if line == null:
		return 0
	if paid <= 0:
		_deny()
		return 0
	_play(book.ui_str("sfx_stamp", "event_stamp_pass"))
	line.still = reduced_motion
	line.play_claim(book.ui_num("strike_s", 0.22), book.ui_num("stamp_s", 0.16), book.ui_num("stamp_scale", 1.8), book.ui_num("stamp_turn_deg", -8.0))
	var n: int = FeatsMotes.count_for(paid, int(book.ui_num("motes_per_embers", 5.0)), int(book.ui_num("motes_min", 3.0)), int(book.ui_num("motes_max", 12.0)))
	if reduced_motion or n <= 0:
		_roll_counter()
	else:
		var from: Vector2 = line.tag_centre() - _motes.global_position
		var to: Vector2 = _purse_icon.get_global_rect().get_center() - _motes.global_position
		var share: float = float(paid) / float(n)
		_shown = float(profile.embers - paid)
		_motes.launch(from, to, n, func(i: int, count: int) -> void: _on_mote_landed(i, count, share))
	_refresh_head(false)
	_select(id)
	claimed.emit(id, paid)
	return paid


## Debug captures: holds [param id]'s claim motion at [param u] (0 to 1)
## with the Embers part way to the counter.
func feats_hold_claim(id: String, u: float) -> void:
	var paid: int = FeatPayout.claim(book, profile, id)
	var line: FeatsRow = row(id)
	if line == null or paid <= 0:
		return
	line.hold_claim(u, book.ui_num("stamp_scale", 1.8), book.ui_num("stamp_turn_deg", -8.0))
	var n: int = FeatsMotes.count_for(paid, int(book.ui_num("motes_per_embers", 5.0)), int(book.ui_num("motes_min", 3.0)), int(book.ui_num("motes_max", 12.0)))
	_shown = float(profile.embers - paid)
	_motes.launch(line.tag_centre() - _motes.global_position, _purse_icon.get_global_rect().get_center() - _motes.global_position, n,
		func(i: int, count: int) -> void: _on_mote_landed(i, count, float(paid) / float(n)))
	_motes.advance(_motes.fly_s * u)
	_motes.set_process(false)
	_refresh_head(false)
	_select(id)


func _first_focus() -> Control:
	var pick: String = ""
	for id: String in book.ordered():
		if book.is_claimable(id):
			pick = id
			break
	if pick.is_empty() and not book.ordered().is_empty():
		pick = book.ordered()[0]
	return row(pick)


## "Earned on a Gentle Night" for feat [param id] when it was, else "".
func gentle_mark(id: String) -> String:
	return GentleNights.feat_mark(profile, _db, id)


func _fill() -> void:
	var last_tier: int = -1
	for id: String in book.ordered():
		var tier: int = int(book.def(id).get("tier", 1))
		if tier != last_tier:
			last_tier = tier
			var head := label(book.tier_name(tier), 10, UiPalette.readable_on(P.W5, SLATE))
			_list.add_child(head)
		var line := FeatsRow.new(book, id)
		line.still = reduced_motion
		var gentle: String = gentle_mark(id)
		if not gentle.is_empty():
			line.mark_gentle(gentle)
		line.focus_entered.connect(_select.bind(id))
		line.mouse_entered.connect(_select.bind(id))
		line.pressed.connect(claim.bind(id))
		_list.add_child(line)
		_rows[id] = line
	var first: Control = _first_focus()
	if first != null:
		_select((first as FeatsRow).feat_id)


func _refresh_head(snap: bool = true) -> void:
	_tally.text = book.text("tally", "{done} of {total}", {"done": book.done_count(), "total": book.total()})
	_note.text = feats_note(book)
	if snap:
		_shown = float(profile.embers)
	_embers.text = embers_text(int(round(_shown)))


func _select(id: String) -> void:
	if book.def(id).is_empty():
		return
	_selected = id
	_detail_name.text = book.title(id)
	_detail_tier.text = book.tier_name(int(book.def(id).get("tier", 1))).to_upper()
	_detail_hint.text = book.hint(id)
	var need: int = book.target(id)
	_detail_progress.visible = need > 1 and not book.is_secret(id) and not book.is_done(id)
	_detail_progress.text = book.text("progress", "{have} of {need}", {"have": book.progress(id), "need": need})
	for c: Node in _detail_price.get_children():
		_detail_price.remove_child(c)
		c.queue_free()
	var icon := PixelIcon.new()
	icon.icon = &"ember"
	icon.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	_detail_price.add_child(icon)
	_detail_price.add_child(label(embers_text(book.reward(id)), 12, UiPalette.EMBERS_TEXT if not book.is_claimed(id) else P.N6))  # [lane:screens]
	var gentle: String = gentle_mark(id) if book.is_done(id) else ""
	if book.is_claimed(id):
		_detail_state.text = book.text("state_claimed", "Paid")
		_detail_state.add_theme_color_override("font_color", P.L3)
	elif book.is_claimable(id):
		_detail_state.text = book.text("state_claimable", "Press to claim")
		_detail_state.add_theme_color_override("font_color", P.F5)
	else:
		_detail_state.text = book.text("state_open", "Not done yet")
		_detail_state.add_theme_color_override("font_color", P.N6)
	if not gentle.is_empty():
		_detail_state.text += "\n" + gentle


func _on_mote_landed(index: int, count: int, share: float) -> void:
	_shown = float(profile.embers) if index >= count - 1 and _motes.live_count() <= 1 else minf(_shown + share, float(profile.embers))
	_embers.text = embers_text(int(round(_shown)))
	_play(book.ui_str("sfx_done", "coins") if index >= count - 1 else book.ui_str("sfx_mote", "xp_mote"))
	_purse_icon.pivot_offset = _purse_icon.size / 2.0
	_purse_icon.scale = Vector2(1.5, 1.5)
	_purse_icon.create_tween().tween_property(_purse_icon, "scale", Vector2.ONE, 0.12)


# Reduce motion: the counter rolls up to the new total, no motes.
func _roll_counter() -> void:
	if _count_tween != null:
		_count_tween.kill()
	_count_tween = create_tween()
	_count_tween.tween_method(func(v: float) -> void:
		_shown = v
		_embers.text = embers_text(int(round(v))), _shown, float(profile.embers), book.ui_num("count_s", 0.3))
	_play(book.ui_str("sfx_done", "coins"))


# A press on a line with nothing to pay: the state line shakes its head.
func _deny() -> void:
	if book.is_claimed(_selected):
		return
	_play(book.ui_str("sfx_denied", "ui_denied"))
	if reduced_motion:
		return
	var x: float = _detail_state.position.x
	var tw := create_tween()
	tw.tween_property(_detail_state, "position:x", x + 3, 0.04)
	tw.tween_property(_detail_state, "position:x", x - 3, 0.04)
	tw.tween_property(_detail_state, "position:x", x, 0.04)


func _play(cue: String) -> void:
	if not cue.is_empty() and is_inside_tree():
		AudioDirector.play_sfx(StringName(cue))
