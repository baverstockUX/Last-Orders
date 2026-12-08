class_name StakesPanel
extends TavernPanel
## Mara's House Stakes board (design/gdd/scorecard/house-stakes.md, UI): the
## ten wagers down the left, each with its glyph, its rank pips and its
## points; the chosen wager's rules on the right; the stake total, the Ember
## multiplier and the two-hands promise always in the strip on top; the
## prize track along the bottom. The rules live in [StakesBoard]; this panel
## presents them and writes nothing else.
##
## Controls: a row's press (Enter, gamepad A, click or tap) raises its rank
## and wraps from the top rank to off; left and right (D-pad, arrows) lower
## and raise it without wrapping; a right click lowers it. Up and down move
## between rows. "Clear the board" wipes every wager.
##
## Usage:
## [codeblock]
## var panel := StakesPanel.new(db, Profile.data)
## panel.changed.connect(_refresh)
## overlay.add_child(panel); panel.popup()
## [/codeblock]

## A wager's rank changed (or the board was cleared).
signal changed

const ROW_W: int = 272
const ROW_H: int = 18
const DETAIL_W: int = 236

var db: GameDb
var profile: ProfileData
## The class whose best night the panel shows ("" reads the selected class).
var class_id: String = ""

var _board: StakesBoard
var _rows: Dictionary = {}
var _list: VBoxContainer
var _stake_value: Label
var _mult_value: Label
var _promise: Label
var _promise_icon: TextureRect
var _detail_icon: TextureRect
var _detail_name: Label
var _detail_rank: Label
var _detail_now: Label
var _detail_next: Label
var _detail_fair: Label
var _track: _PrizeTrack
var _prize_line: Label
var _best_line: Label
var _selected: String = ""


func _init(p_db: GameDb, p_profile: ProfileData) -> void:
	db = p_db
	profile = p_profile
	_board = StakesBoard.new(db, profile)
	title = Stakes.word(db, "title")
	frame_size = Vector2(600, 322)
	footer = "Confirm: raise the stake    Cancel: step back from the board"
	# Art bible 7.x close rule: every modal the player may leave keeps the
	# corner X, even beside "Done" (screens round 3).  # [lane:screens]


func _build() -> void:
	if class_id == "":
		class_id = PlayerClasses.new(db, profile).selected() if profile != null else ""
	body.add_child(_summary_strip())
	var row := HBoxContainer.new()
	row.add_theme_constant_override("separation", 8)
	row.size_flags_vertical = Control.SIZE_EXPAND_FILL
	body.add_child(row)
	var list_well := PanelContainer.new()
	list_well.theme_type_variation = &"PanelInset"
	list_well.size_flags_vertical = Control.SIZE_EXPAND_FILL
	row.add_child(list_well)
	var scroll := ScrollContainer.new()
	# Room round the rows for the focus ring (FOCUS_EXPAND px out, riding
	# 1 px up with the lifted face), so the scroll's clip never cuts it
	# (screens round 5: the top row's ring had no top or outer left edge).  # [lane:screens]
	var ring: int = UiKit.FOCUS_EXPAND
	scroll.custom_minimum_size = Vector2(ROW_W + 2 * ring + 2, 0)
	scroll.size_flags_vertical = Control.SIZE_EXPAND_FILL
	scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	scroll.follow_focus = true
	list_well.add_child(scroll)
	_list = VBoxContainer.new()
	_list.add_theme_constant_override("separation", 1)
	var ring_pad := MarginContainer.new()  # [lane:screens]
	ring_pad.add_theme_constant_override("margin_left", ring + 1)
	ring_pad.add_theme_constant_override("margin_right", ring + 1)
	ring_pad.add_theme_constant_override("margin_top", ring + 1)
	ring_pad.add_theme_constant_override("margin_bottom", ring)
	ring_pad.mouse_filter = Control.MOUSE_FILTER_IGNORE
	scroll.add_child(ring_pad)
	ring_pad.add_child(_list)
	for w: Dictionary in Stakes.wagers(db):
		_list.add_child(_make_row(w))
	row.add_child(_detail_pane())
	body.add_child(_track_row())
	_refresh()
	var ids: Array[String] = Stakes.ids(db)
	if not ids.is_empty():
		_select(ids[0])


# --- Building ------------------------------------------------------------------------

func _summary_strip() -> Control:
	var strip := HBoxContainer.new()
	strip.add_theme_constant_override("separation", 6)
	_stake_value = label("", 16, P.F6)
	strip.add_child(_plaque(Stakes.word(db, "stake"), _stake_value, StakesIcons.rect(&"champion")))
	_mult_value = label("", 16, UiPalette.embers_text(UiKit.surface(&"inset")))  # [lane:screens] Embers x N in the one Embers colour
	var ember := PixelIcon.new()
	ember.icon = &"ember"
	ember.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	strip.add_child(_plaque("", _mult_value, ember))
	var promise := PanelContainer.new()
	promise.theme_type_variation = &"PanelInset"
	promise.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	var ph := HBoxContainer.new()
	ph.add_theme_constant_override("separation", 4)
	promise.add_child(ph)
	_promise_icon = StakesIcons.rect(&"star")
	ph.add_child(_promise_icon)
	_promise = para("", 176, 11, P.N7)
	_promise.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_promise.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	ph.add_child(_promise)
	strip.add_child(promise)
	# The info box stops short of the close X (screens round 4: the X sat
	# on its top-right corner).  # [lane:screens]
	var clear_x := Control.new()
	clear_x.mouse_filter = Control.MOUSE_FILTER_IGNORE
	clear_x.custom_minimum_size = Vector2(maxf(0.0, close_clearance() - 6.0), 0)
	strip.add_child(clear_x)
	return strip


func _plaque(caption: String, value: Label, icon: Control) -> Control:
	var p := PanelContainer.new()
	p.theme_type_variation = &"PanelInset"
	var h := HBoxContainer.new()
	h.add_theme_constant_override("separation", 4)
	p.add_child(h)
	h.add_child(icon)
	if caption != "":
		var c := label(caption, 11, P.N6)
		c.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
		h.add_child(c)
	value.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	h.add_child(value)
	return p


func _make_row(w: Dictionary) -> Button:
	var id: String = str(w["id"])
	var b := Button.new()
	b.custom_minimum_size = Vector2(ROW_W, ROW_H)
	b.tooltip_text = str(w.get("name", id))
	b.focus_neighbor_left = NodePath(".")
	b.focus_neighbor_right = NodePath(".")
	b.set_meta(&"wager", id)
	var h := HBoxContainer.new()
	h.set_anchors_preset(Control.PRESET_FULL_RECT)
	h.offset_left = 5
	h.offset_right = -10
	h.add_theme_constant_override("separation", 5)
	h.mouse_filter = Control.MOUSE_FILTER_IGNORE
	b.add_child(h)
	h.add_child(StakesIcons.rect(StringName(str(w.get("icon", "star")))))
	var name_l := label(str(w.get("name", id)), 12, P.N8)
	name_l.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	name_l.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	name_l.mouse_filter = Control.MOUSE_FILTER_IGNORE
	h.add_child(name_l)
	if bool(w.get("veteran", false)):
		# Honey words and the horned elite pip (art bible 4.3), so it reads
		# without colour; Frost carried no meaning here (screens round 2).
		h.add_child(_HornPip.new())
		var tag := label(Stakes.word(db, "veteran_tag"), 10, UiPalette.HONEY)
		tag.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
		tag.mouse_filter = Control.MOUSE_FILTER_IGNORE
		h.add_child(tag)
	var pips := _Pips.new()
	pips.ranks = Stakes.max_rank(db, id)
	# One column for every row's pips, right-aligned to it.
	pips.column = _max_ranks()
	pips.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	h.add_child(pips)
	var pts := label("", 11, P.N6)
	pts.custom_minimum_size = Vector2(40, 0)
	pts.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
	pts.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	pts.mouse_filter = Control.MOUSE_FILTER_IGNORE
	h.add_child(pts)
	_rows[id] = {"button": b, "name": name_l, "pips": pips, "points": pts}
	b.focus_entered.connect(_select.bind(id))
	b.mouse_entered.connect(_select.bind(id))
	b.pressed.connect(_press.bind(id))
	b.gui_input.connect(_row_input.bind(id))
	return b


func _detail_pane() -> Control:
	var well := PanelContainer.new()
	well.theme_type_variation = &"PanelInset"
	well.size_flags_vertical = Control.SIZE_EXPAND_FILL
	well.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	var v := VBoxContainer.new()
	v.add_theme_constant_override("separation", 3)
	well.add_child(v)
	var head := HBoxContainer.new()
	head.add_theme_constant_override("separation", 5)
	v.add_child(head)
	_detail_icon = StakesIcons.rect(&"champion", 2)
	head.add_child(_detail_icon)
	var hv := VBoxContainer.new()
	hv.add_theme_constant_override("separation", 0)
	head.add_child(hv)
	# Candle body, Pewter for what is secondary, Gold only for the prize
	# (screens round 2: five text colours in one pane).
	_detail_name = label("", 16, P.N8)
	hv.add_child(_detail_name)
	_detail_rank = label("", 11, P.N6)
	hv.add_child(_detail_rank)
	_detail_now = para("", DETAIL_W, 12, P.N8)
	v.add_child(_detail_now)
	_detail_next = para("", DETAIL_W, 11, P.N6)
	v.add_child(_detail_next)
	var spacer := Control.new()
	spacer.size_flags_vertical = Control.SIZE_EXPAND_FILL
	v.add_child(spacer)
	_detail_fair = para(Stakes.word(db, "fair"), DETAIL_W, 11, P.N6)
	v.add_child(_detail_fair)
	# Straw, not Gold: Gold is coin and crit (art bible 4.3), and Flame on
	# this dark pane now reads as hostile text (4.3 amendment).  # [lane:screens]
	_prize_line = para("", DETAIL_W, 11, P.W6)  # [lane:screens]
	v.add_child(_prize_line)
	_best_line = label("", 11, P.N6)
	v.add_child(_best_line)
	# Air under the last line, so it never sits on the well's edge
	# (screens round 4).  # [lane:screens]
	var foot := Control.new()
	foot.custom_minimum_size = Vector2(0, 3)
	foot.mouse_filter = Control.MOUSE_FILTER_IGNORE
	v.add_child(foot)
	return well


func _track_row() -> Control:
	var h := HBoxContainer.new()
	h.add_theme_constant_override("separation", 8)
	_track = _PrizeTrack.new()
	_track.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_track.custom_minimum_size = Vector2(0, 33)
	h.add_child(_track)
	var clear := button(Stakes.word(db, "clear"), 11)
	clear.pressed.connect(_clear)
	h.add_child(clear)
	var done := button(Stakes.word(db, "done"), 11)
	done.theme_type_variation = &"ButtonPrimary"
	done.pressed.connect(dismiss)
	h.add_child(done)
	return h


# --- Input ----------------------------------------------------------------------------

func _row_input(event: InputEvent, id: String) -> void:
	if event.is_action_pressed(&"ui_right"):
		_set_rank(id, mini(_board.rank(id) + 1, Stakes.max_rank(db, id)))
		accept_event()
	elif event.is_action_pressed(&"ui_left"):
		_set_rank(id, maxi(_board.rank(id) - 1, 0))
		accept_event()
	elif event is InputEventMouseButton and (event as InputEventMouseButton).pressed \
			and (event as InputEventMouseButton).button_index == MOUSE_BUTTON_RIGHT:
		_set_rank(id, maxi(_board.rank(id) - 1, 0))
		accept_event()


func _press(id: String) -> void:
	_set_rank(id, _board.next_rank(id))


func _set_rank(id: String, r: int) -> void:
	var before: int = _board.rank(id)
	if r == before or not _board.set_rank(id, r):
		_audio(&"ui_denied")
		return
	_audio(&"ui_tick" if r > before else &"ui_back")
	_select(id)
	_refresh()
	_bump(_stake_value)
	_bump(_mult_value)
	changed.emit()


func _clear() -> void:
	if _board.chosen().is_empty():
		_audio(&"ui_denied")
		return
	_board.clear()
	_audio(&"ui_back")
	_refresh()
	if _selected != "":
		_select(_selected)
	changed.emit()


# --- Showing ----------------------------------------------------------------------------

func _refresh() -> void:
	var pts: int = _board.points()
	var need: int = Stakes.double_hand_points(db)
	_stake_value.text = Stakes.pts_text(db, pts)
	_mult_value.text = Stakes.word(db, "mult", {"mult": Stakes.mult_text(_board.ember_mult())})
	var met: bool = need > 0 and pts >= need
	_promise.text = Stakes.word(db, "promise_met") if met else Stakes.word(db, "promise", {"need": need})
	_promise.add_theme_color_override("font_color", P.N8 if met else P.N6)
	_promise_icon.modulate = Color.WHITE if met else Color(1, 1, 1, 0.45)
	for id: Variant in _rows:
		var r: int = _board.rank(str(id))
		var row: Dictionary = _rows[id]
		(row["pips"] as _Pips).rank = r
		(row["pips"] as _Pips).queue_redraw()
		var pts_l: Label = row["points"]
		# One format, "+N pts", on every row; chosen rows in Gold.
		if r > 0:
			pts_l.text = "+" + Stakes.pts_text(db, Stakes.points_at(db, str(id), r))
			pts_l.add_theme_color_override("font_color", UiPalette.GOLD)
			(row["name"] as Label).add_theme_color_override("font_color", P.N8)
		else:
			pts_l.text = "+" + Stakes.pts_text(db, Stakes.points_at(db, str(id), 1))
			# Bone, not Pewter: Pewter on oak read at 2.1:1; Pewter is for a
			# disabled row only (screens round 5).  # [lane:screens]
			pts_l.add_theme_color_override("font_color", P.N7)
			(row["name"] as Label).add_theme_color_override("font_color", P.N7)
	var claimed: Array[int] = _board.claimed()
	var marks: Array = []
	for r: Dictionary in _board.rewards():
		marks.append({"points": int(r.get("points", 0)), "won": claimed.has(int(r.get("points", 0)))})
	_track.font = get_theme_font(&"font", &"LabelMicro")
	_track.font_size = get_theme_font_size(&"font_size", &"LabelMicro")
	_track.configure(marks, pts, maxi(Stakes.max_points(db), 1), need)
	# What tonight's stake would win, else the next prize to aim for
	# (screens round 2: "Next prize at 8 pts" read wrong at 9 staked).
	var claim: Array[Dictionary] = _board.claimable(pts)
	var next: Dictionary = _board.next_reward_above(pts)
	if not claim.is_empty():
		var sum: int = 0
		for c: Dictionary in claim:
			sum += int(c.get("embers", 0))
		if claim.size() == 1:
			_prize_line.text = Stakes.word(db, "claim_reward", {"title": str(claim[0].get("title", "")), "embers": sum})
		else:
			_prize_line.text = Stakes.word(db, "claim_rewards", {"count": claim.size(), "embers": sum})
	elif next.is_empty():
		_prize_line.text = Stakes.word(db, "all_rewards")
	else:
		_prize_line.text = Stakes.word(db, "next_reward", {"points": int(next.get("points", 0)), "title": str(next.get("title", "")), "embers": int(next.get("embers", 0))})
	var best: int = _board.best(class_id)
	_best_line.text = Stakes.word(db, "best", {"points": best}) if best > 0 else Stakes.word(db, "best_none")
	if is_inside_tree():
		get_tree().call_group(StakesBoardProp.GROUP, &"refresh")


func _select(id: String) -> void:
	var w: Dictionary = Stakes.wager(db, id)
	if w.is_empty():
		return
	_selected = id
	var r: int = _board.rank(id)
	var top: int = Stakes.max_rank(db, id)
	var lines: Array = w.get("lines", [])
	_detail_icon.texture = StakesIcons.texture(StringName(str(w.get("icon", "star"))))
	_detail_name.text = str(w.get("name", id))
	if r > 0:
		_detail_rank.text = Stakes.word(db, "rank", {"rank": r, "ranks": top}) + "    " + Stakes.pts_text(db, Stakes.points_at(db, id, r))
		_detail_now.text = str(lines[mini(r, lines.size()) - 1]) if not lines.is_empty() else ""
	else:
		_detail_rank.text = Stakes.word(db, "off") + "    +" + Stakes.pts_text(db, Stakes.points_at(db, id, 1))
		_detail_now.text = str(lines[0]) if not lines.is_empty() else ""
	if r == 0:
		_detail_next.text = Stakes.word(db, "rank_off")
	elif r < top and r < lines.size():
		_detail_next.text = Stakes.word(db, "next_rank", {"pts": Stakes.pts_text(db, Stakes.points_at(db, id, r + 1) - Stakes.points_at(db, id, r)), "line": str(lines[r])})
	else:
		_detail_next.text = Stakes.word(db, "top_rank")


# The most ranks any wager has (the pips column's width).
func _max_ranks() -> int:
	var m: int = 1
	for id: String in Stakes.ids(db):
		m = maxi(m, Stakes.max_rank(db, id))
	return m


func _first_focus() -> Control:
	var ids: Array[String] = Stakes.ids(db)
	return (_rows[ids[0]]["button"] as Control) if not ids.is_empty() and _rows.has(ids[0]) else super._first_focus()


func _bump(l: Label) -> void:
	l.pivot_offset = l.size / 2.0
	var tw := create_tween().set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	l.scale = Vector2(1.25, 1.25)
	tw.tween_property(l, "scale", Vector2.ONE, 0.18)


func _audio(cue: StringName) -> void:
	var ad: Node = get_node_or_null(^"/root/AudioDirector")
	if ad != null and ad.has_method(&"play_sfx"):
		ad.call(&"play_sfx", cue)


# --- Small drawn parts --------------------------------------------------------------------

## A wager's rank pips: filled chalk squares for the chosen ranks.
class _Pips extends Control:
	var ranks: int = 1
	var rank: int = 0
	## Pips the column holds: this row's pips sit at its right edge, so every
	## row's last pip lines up (screens round 2).
	var column: int = 1

	func _init() -> void:
		mouse_filter = Control.MOUSE_FILTER_IGNORE

	func _get_minimum_size() -> Vector2:
		return Vector2(maxi(column, ranks) * 7, 7)

	func _draw() -> void:
		var x0: float = size.x - float(ranks) * 7.0 + 1.0
		for i: int in ranks:
			var r := Rect2(x0 + i * 7, 1, 5, 5)
			draw_rect(r.grow(1), UiPalette.INK)
			draw_rect(r, UiPalette.GOLD if i < rank else UiPalette.UMBRA)
			if i < rank:
				draw_rect(Rect2(r.position, Vector2(5, 1)), UiPalette.SPARK)


## The horned elite pip of art bible 4.3 in Honey: a 7 px badge beside the
## Veteran words, so the tag reads without its colour.
class _HornPip extends Control:
	func _init() -> void:
		mouse_filter = Control.MOUSE_FILTER_IGNORE
		size_flags_vertical = Control.SIZE_SHRINK_CENTER

	func _get_minimum_size() -> Vector2:
		return Vector2(7, 7)

	func _draw() -> void:
		var ink: Color = UiPalette.INK
		var c: Color = UiPalette.HONEY
		draw_rect(Rect2(1, 2, 5, 5), ink)
		draw_rect(Rect2(0, 0, 2, 3), ink)
		draw_rect(Rect2(5, 0, 2, 3), ink)
		draw_rect(Rect2(2, 3, 3, 3), c)
		draw_rect(Rect2(1, 1, 1, 2), c)
		draw_rect(Rect2(5, 1, 1, 2), c)


## The prize track: a chalk rail from 0 to the board's top, a plain tick per
## prize with its threshold under it, the two-hands mark as a dotted Honey
## line, and tonight's stake as the one pointer (screens round 4: a won
## prize drawn as a filled Gold square read as "you are here" at 0 pts).
## A tick is Ash ahead of the stake, Straw when tonight's stake reaches it,
## Lichen with a tick glyph when won on an earlier night (art bible 4.3:
## success is Lichen with a tick).  # [lane:screens]
class _PrizeTrack extends Control:
	## Rail centre line (px from the top); the pointer sits above it.
	const RAIL_Y: float = 14.0
	var marks: Array = []
	var points: int = 0
	var top: int = 1
	var double_at: int = 0
	## The theme's micro font for the threshold numbers under the notches.
	var font: Font
	var font_size: int = 10

	func _init() -> void:
		mouse_filter = Control.MOUSE_FILTER_IGNORE

	func configure(p_marks: Array, p_points: int, p_top: int, p_double: int) -> void:
		marks = p_marks
		points = p_points
		top = p_top
		double_at = p_double
		queue_redraw()

	func _x(p: int) -> float:
		return roundf(6.0 + (size.x - 12.0) * clampf(float(p) / float(top), 0.0, 1.0))

	## Colour of a prize tick at [param at] points, [param won] before.
	static func tick_colour(at: int, won: bool, staked: int) -> Color:
		if won:
			return UiPalette.LICHEN
		return UiPalette.STRAW if staked >= at else UiPalette.ASH

	func _draw() -> void:
		var y: float = RAIL_Y
		draw_rect(Rect2(6, y - 2, size.x - 12, 4), UiPalette.INK)
		draw_rect(Rect2(7, y - 1, size.x - 14, 2), UiPalette.DUSK)
		draw_rect(Rect2(7, y - 1, _x(points) - 7.0, 2), UiPalette.FLAME)
		if double_at > 0:
			# The two-hands mark: a dotted Honey post rising over its tick.
			var dx: float = _x(double_at)
			for dy: float in [y - 13.0, y - 10.0, y - 7.0]:
				draw_rect(Rect2(dx - 1, dy, 2, 2), UiPalette.HONEY)
		for m: Variant in marks:
			var at: int = int((m as Dictionary).get("points", 0))
			var mx: float = _x(at)
			var won: bool = bool((m as Dictionary).get("won", false))
			var c: Color = tick_colour(at, won, points)
			draw_rect(Rect2(mx - 2, y - 5, 4, 10), UiPalette.INK)
			draw_rect(Rect2(mx - 1, y - 4, 2, 8), c)
			if font != null:
				var t: String = str(at)
				var tw: float = font.get_string_size(t, HORIZONTAL_ALIGNMENT_LEFT, -1, font_size).x
				var tx: float = roundf(mx - tw * 0.5)
				var base_y: float = roundf(y + 6.0 + font.get_ascent(font_size))
				draw_string(font, Vector2(tx, base_y), t, HORIZONTAL_ALIGNMENT_LEFT, -1, font_size, c if c != UiPalette.ASH else UiPalette.PEWTER)
				if won:
					_tick_glyph(Vector2(tx + tw + 2.0, base_y - 5.0))
		# Tonight's stake: a Candle arrowhead over the rail, Ink edged, its
		# stem down through the rail (the one "you are here" mark).
		var px: float = _x(points)
		for row: int in 5:
			var half: int = 4 - row
			draw_rect(Rect2(px - half - 1, y - 13 + row, half * 2 + 3, 1), UiPalette.INK)
		draw_rect(Rect2(px - 5, y - 14, 11, 1), UiPalette.INK)
		for row: int in 4:
			var half2: int = 4 - row
			draw_rect(Rect2(px - half2, y - 13 + row, half2 * 2 + 1, 1), UiPalette.CANDLE)
		draw_rect(Rect2(px - 1, y - 9, 3, 15), UiPalette.INK)
		draw_rect(Rect2(px, y - 9, 1, 14), UiPalette.CANDLE)

	func _tick_glyph(at: Vector2) -> void:
		# A 5 x 4 Lichen tick on Ink.
		var pts: Array[Vector2i] = [Vector2i(0, 2), Vector2i(1, 3), Vector2i(2, 2), Vector2i(3, 1), Vector2i(4, 0)]
		for q: Vector2i in pts:
			draw_rect(Rect2(at + Vector2(q) - Vector2(1, 1), Vector2(3, 3)), UiPalette.INK)
		for q: Vector2i in pts:
			draw_rect(Rect2(at + Vector2(q), Vector2(1, 1)), UiPalette.LICHEN)
