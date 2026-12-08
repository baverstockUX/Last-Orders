class_name TitleMenu
extends Control
## The title's menu as a ladder of hanging signs: an oak post on a stone
## footing in the verge at the right of the picture (its foot inside the
## frame), a wrought-iron arm out from it
## with a stay rod above, and under the arm one oak board per item, each
## chained to the one above, over the dark road to the right of the tavern
## (clear of the tavern, the cellar doors and the logo). The boards are
## only as wide as their lettering plus [member pad_px] either side and
## have chamfered corners (art bible 7). The focused board is lit (Oak with
## a Honey edge, Spark lettering), sits [member focus_shift] px to the left
## and has a small lit lantern beside it; a hovered board is edged in
## Candle; a pressed one drops a pixel. The Continue board carries a
## parchment tag with who is down there, where, and their health.
##
## The buttons are ordinary [Button]s (children of this node, in order), so
## keyboard, gamepad, mouse and touch, the Text size setting and the screen
## reader all work as anywhere else; this node only places and paints them.
## No board is ever wider than [member board_w] (it keeps the column clear
## of the cellar arch at any Text size): lettering too long for it wraps on
## to a second line and that board grows taller, and the Continue card puts
## the class, where it stopped and its health on as many lines as they need.
## Boards drop in one after another when the menu opens (a 1 px overshoot,
## stepped; all at once under reduced motion).
## [codeblock]
## menu.configure(cfg.get("menu", {}), reduced_motion)
## menu.set_card(TitleMenuModel.continue_card("The Newcomer", 1, 3, 18, 24))
## menu.arrange()
## menu.open()
## [/codeblock]

## Parchment left clear either side of the Continue card's lettering (px).
const CARD_PAD: float = 3.0
## Oak left clear either side of a board's lettering when it must wrap (px).
const WRAP_PAD: float = 2.0

## The widest a board may be, its height, the chain between boards, and the
## list's margins from the right and bottom of the screen (px;
## balance.ui.title.menu).
var board_w: int = 124
var board_h: int = 17
var gap_px: int = 4
var right_px: int = 15
var bottom_px: int = 18
## The narrowest a board may be, and the clear oak either side of the
## longest lettering.
var min_board_w: int = 56
var pad_px: int = 5
## The post the arm hangs from: its width, how far it stands above the arm,
## and how far above the bottom of the screen its stone footing stands.
var post_w: int = 6
var post_rise_px: int = 14
var post_foot_px: int = 9
## How far the focused board moves left.
var focus_shift: int = 2
## Minimum board height (the title raises it for touch).
var min_row_h: int = 0
## The marker lantern's flame: frames per second.
var flame_fps: float = 10.0
## Drop-in: seconds between boards, and each board's two steps.
var stagger_s: float = 0.04
var drop_s: float = 0.14
## No drop-in, steady flame.
var reduced: bool = false

var _card: Dictionary = {}
var _card_box: Control
var _who: Label
var _where: Label
var _hp: Label
var _t: float = 0.0
var _open_t: float = -1.0
var _rects: Dictionary = {}
var _w: int = 132
var _empty := StyleBoxEmpty.new()


## Applies balance.ui.title.menu [param cfg] and reduced motion.
func configure(cfg: Dictionary, p_reduced: bool) -> void:
	board_w = maxi(80, int(cfg.get("board_w", board_w)))
	board_h = maxi(14, int(cfg.get("board_h", board_h)))
	gap_px = clampi(int(cfg.get("gap_px", gap_px)), 2, 16)
	right_px = maxi(0, int(cfg.get("right_px", right_px)))
	bottom_px = maxi(0, int(cfg.get("bottom_px", bottom_px)))
	min_board_w = clampi(int(cfg.get("min_board_w", min_board_w)), 40, board_w)
	pad_px = clampi(int(cfg.get("pad_px", pad_px)), 4, 24)
	post_w = clampi(int(cfg.get("post_w", post_w)), 4, 10)
	post_rise_px = clampi(int(cfg.get("post_rise_px", post_rise_px)), 6, 40)
	post_foot_px = maxi(0, int(cfg.get("post_foot_px", post_foot_px)))
	focus_shift = clampi(int(cfg.get("focus_shift_px", focus_shift)), 0, 4)
	flame_fps = maxf(1.0, float(cfg.get("flame_fps", flame_fps)))
	stagger_s = maxf(0.0, float(cfg.get("stagger_s", stagger_s)))
	drop_s = maxf(0.02, float(cfg.get("drop_s", drop_s)))
	reduced = p_reduced
	# Lettering that has to wrap keeps WRAP_PAD px of oak either side.
	_empty.content_margin_left = WRAP_PAD
	_empty.content_margin_right = WRAP_PAD


func _ready() -> void:
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	for b: Button in buttons(true):
		dress(b)
	get_viewport().size_changed.connect(arrange)
	resized.connect(arrange)


## The menu's buttons top to bottom (visible ones, or all with
## [param hidden_too]).
func buttons(hidden_too: bool = false) -> Array[Button]:
	var out: Array[Button] = []
	for c: Node in get_children():
		if c is Button and (hidden_too or (c as Button).visible):
			out.append(c)
	return out


## Makes [param b] a board: no box of its own (this node paints it), board
## lettering colours, and a redraw whenever its state changes.
func dress(b: Button) -> void:
	for s: StringName in [&"normal", &"hover", &"pressed", &"focus", &"disabled", &"hover_pressed"]:
		b.add_theme_stylebox_override(s, _empty)
	var plain: Color = UiPalette.readable_on(UiPalette.CANDLE, UiPalette.DARK_OAK)
	var lit: Color = UiPalette.readable_on(UiPalette.CANDLE, UiPalette.OAK)  # [lane:screens] Spark is never focus (art bible 7)
	b.add_theme_color_override(&"font_color", plain)
	b.add_theme_color_override(&"font_hover_color", UiPalette.CANDLE)
	b.add_theme_color_override(&"font_focus_color", lit)
	b.add_theme_color_override(&"font_pressed_color", lit)
	b.add_theme_color_override(&"font_hover_pressed_color", lit)
	# Never clipped: lettering wider than the board wraps (arrange() makes
	# the board as tall as its lines).
	b.clip_text = false
	b.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	b.focus_mode = Control.FOCUS_ALL
	for sig: Signal in [b.focus_entered, b.focus_exited, b.mouse_entered, b.mouse_exited, b.button_down, b.button_up, b.visibility_changed]:
		if not sig.is_connected(arrange):
			sig.connect(arrange)


## Adds [param b] to the list straight after [param after].
func add_after(b: Button, after: Button) -> void:
	add_child(b)
	move_child(b, after.get_index() + 1)
	dress(b)
	arrange()


## The Continue card ([method TitleMenuModel.continue_card]); empty: none.
func set_card(card: Dictionary) -> void:
	_card = card
	if _card_box == null:
		_card_box = Control.new()
		_card_box.name = "ContinueCard"
		_card_box.mouse_filter = Control.MOUSE_FILTER_IGNORE
		add_child(_card_box)
		_who = _card_label(HORIZONTAL_ALIGNMENT_LEFT)
		_where = _card_label(HORIZONTAL_ALIGNMENT_LEFT)
		_hp = _card_label(HORIZONTAL_ALIGNMENT_RIGHT)
	_who.text = str(card.get("who", ""))
	_where.text = str(card.get("where", ""))
	_hp.text = str(card.get("hp", ""))
	_card_box.visible = not card.is_empty()
	arrange()


## What the Continue card shows (tests and screen readers).
func card_text() -> String:
	if _card.is_empty():
		return ""
	var parts: PackedStringArray = []
	for k: String in ["who", "where", "hp"]:
		if not str(_card.get(k, "")).is_empty():
			parts.append(str(_card[k]))
	return ", ".join(parts)


## Plays the boards' drop-in from the top.
func open() -> void:
	_open_t = INF if reduced else 0.0
	arrange()


## The rect the boards fill (this node's px), for things placed beside it.
func list_rect() -> Rect2:
	var r := Rect2()
	for b: Button in buttons():
		var br := Rect2(b.position, b.size)
		r = br if r.size == Vector2.ZERO else r.merge(br)
	return r


## Height of a board with one line of lettering now: the configured
## height, the touch minimum, or the lettering's own height at a large Text
## size, whichever is greatest.
func row_height() -> int:
	var h: int = maxi(board_h, min_row_h)
	for b: Button in buttons():
		h = maxi(h, int(ceilf(b.get_theme_font(&"font").get_height(b.get_theme_font_size(&"font_size")))) + 4)
	return h


## Height of [param b]'s board when boards are [param w] px wide: a row,
## or as many lines as its lettering wraps to inside the board's padding.
func board_height(b: Button, w: int) -> int:
	var font: Font = b.get_theme_font(&"font")
	var fs: int = b.get_theme_font_size(&"font_size")
	return maxi(row_height(), lines_height(b.text, font, fs, float(w) - WRAP_PAD * 2.0) + 4)


## Height in px of [param text] wrapped to [param width] in [param font] at
## [param font_size] (whole lines).
static func lines_height(text: String, font: Font, font_size: int, width: float) -> int:
	if font == null or text.is_empty():
		return 0
	return int(ceilf(font.get_multiline_string_size(text, HORIZONTAL_ALIGNMENT_LEFT, maxf(width, 1.0), font_size).y))


## Width of every board now: the longest lettering plus [member pad_px]
## either side, an even number of px between [member min_board_w] and
## [member board_w] (the Continue card needs the full width).
func board_width() -> int:
	var widest: float = 0.0
	for b: Button in buttons():
		var font: Font = b.get_theme_font(&"font")
		widest = maxf(widest, font.get_string_size(b.text, HORIZONTAL_ALIGNMENT_LEFT, -1, b.get_theme_font_size(&"font_size")).x)
		if b.name == &"Continue" and _card_box != null and _card_box.visible:
			return board_w
	var w: int = int(ceilf(widest)) + pad_px * 2
	return clampi(w + (w % 2), min_board_w, board_w)


## Places every visible board, bottom up from the corner, and repaints.
func arrange() -> void:
	if not is_inside_tree():
		return
	var list: Array[Button] = buttons()
	_w = board_width()
	var heights: PackedInt32Array = []
	var total: int = maxi(list.size() - 1, 0) * gap_px
	for b: Button in list:
		heights.append(board_height(b, _w))
		total += heights[heights.size() - 1]
	var card_h: int = card_height()
	var has_card: bool = _card_box != null and _card_box.visible and not list.is_empty() and list[0].name == &"Continue"
	if has_card:
		total += card_h + 2
	var x: float = size.x - float(right_px + _w)
	# Never above the screen: a tall list (touch, large text) closes its chains.
	var gap: int = gap_px
	var top: float = size.y - float(bottom_px + total)
	if top < 8.0 and list.size() > 1:
		gap = 2
		total -= (list.size() - 1) * (gap_px - gap)
		top = maxf(size.y - float(bottom_px + total), 2.0)
	var y: float = top
	_rects.clear()
	for i: int in list.size():
		var b: Button = list[i]
		var h: int = heights[i]
		var shift: float = float(-focus_shift) if b.has_focus() else 0.0
		var drop: float = _drop(i)
		b.custom_minimum_size = Vector2(_w, h)
		b.size = Vector2(_w, h)
		b.position = Vector2(x + shift, y + drop + (1.0 if b.button_pressed else 0.0))
		b.modulate.a = 0.0 if drop <= -100.0 else 1.0
		_rects[b] = Rect2(Vector2(x + shift, y + maxf(drop, -99.0)), Vector2(_w, h))
		y += float(h)
		if i == 0 and has_card:
			_card_box.position = Vector2(x + 1.0 + shift, y + 2.0 + maxf(drop, -99.0))
			_card_box.size = Vector2(_w - 2, card_h)
			_card_box.modulate.a = b.modulate.a
			_place_card()
			y += float(card_h + 2)
		y += float(gap)
	queue_redraw()


## Height of the Continue card at the boards' width now: the class on as
## many lines as it needs, then where the run stopped and its health (on
## one line when they fit side by side, else one each), over the health bar.
func card_height() -> int:
	if _who == null:
		return 24
	var rows: Vector3i = _card_rows(float(_w - 2))
	return rows.x + rows.y * (2 if rows.z == 1 else 1) + 10


# The card's lines at card width [param w]: x the height of the class's
# lines, y the height of one line, z 1 when where and health each take a
# line of their own.
func _card_rows(w: float) -> Vector3i:
	var font: Font = _who.get_theme_font(&"font")
	var fs: int = _who.get_theme_font_size(&"font_size")
	var lh: int = int(ceilf(font.get_height(fs)))
	var room: float = w - CARD_PAD * 2.0
	var who_h: int = maxi(lh, lines_height(_who.text, font, fs, room))
	var where_w: float = font.get_string_size(_where.text, HORIZONTAL_ALIGNMENT_LEFT, -1, fs).x
	var hp_w: float = font.get_string_size(_hp.text, HORIZONTAL_ALIGNMENT_LEFT, -1, fs).x if not _hp.text.is_empty() else 0.0
	var split: bool = hp_w > 0.0 and where_w + 2.0 + hp_w > room
	return Vector3i(who_h, lh, 1 if split else 0)


func _process(delta: float) -> void:
	_t += delta
	if _open_t >= 0.0 and _open_t != INF:
		_open_t += delta
		arrange()
		if _open_t > stagger_s * float(buttons().size()) + drop_s:
			_open_t = INF
			arrange()
	elif not reduced:
		# The marker's flame.
		var f: int = int(_t * flame_fps)
		if f != int((_t - delta) * flame_fps):
			queue_redraw()


# A board's offset while it drops in: hidden (-100), high, a pixel low, home.
func _drop(i: int) -> float:
	if _open_t < 0.0 or _open_t == INF:
		return 0.0
	var t: float = _open_t - float(i) * stagger_s
	if t < 0.0:
		return -100.0
	if t < drop_s * 0.5:
		return -5.0
	if t < drop_s:
		return 1.0
	return 0.0


func _card_label(align: HorizontalAlignment) -> Label:
	var l := Label.new()
	l.theme_type_variation = &"LabelInkMicro"
	l.horizontal_alignment = align
	l.mouse_filter = Control.MOUSE_FILTER_IGNORE
	# Never clipped: the class wraps, the card grows (card_height()).
	l.clip_text = false
	_card_box.add_child(l)
	return l


func _place_card() -> void:
	# Who on the first line or lines; where they stopped and their health
	# on the next (side by side when they fit, else a line each); the
	# health bar along the foot. CARD_PAD px of parchment either side: the
	# boards are kept narrow enough to clear the cellar arch on the threat
	# painting, so the lettering wraps rather than clips.
	var w: float = _card_box.size.x
	var rows: Vector3i = _card_rows(w)
	var lh: float = float(rows.y)
	var room: float = w - CARD_PAD * 2.0
	_who.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_who.position = Vector2(CARD_PAD, 1)
	_who.size = Vector2(room, rows.x)
	var y: float = 1.0 + float(rows.x)
	if rows.z == 1:
		_where.position = Vector2(CARD_PAD, y)
		_where.size = Vector2(room, lh)
		_hp.horizontal_alignment = HORIZONTAL_ALIGNMENT_LEFT
		_hp.position = Vector2(CARD_PAD, y + lh)
		_hp.size = Vector2(room, lh)
	else:
		var hp_w: float = ceilf(_hp.get_minimum_size().x) if not _hp.text.is_empty() else 0.0
		_where.position = Vector2(CARD_PAD, y)
		_where.size = Vector2(room - 2.0 - hp_w, lh)
		_hp.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
		_hp.position = Vector2(w - CARD_PAD - hp_w, y)
		_hp.size = Vector2(hp_w, lh)


func _draw() -> void:
	var list: Array[Button] = buttons()
	if list.is_empty() or not _rects.has(list[0]) or list[0].modulate.a <= 0.0:
		return
	var first: Rect2 = _rects[list[0]]
	var base_x: float = size.x - float(right_px + _w)
	_draw_post(Vector2(base_x, first.position.y - float(gap_px) - 4.0))
	var prev_bottom: float = first.position.y - float(gap_px)
	for i: int in list.size():
		var b: Button = list[i]
		if b.modulate.a <= 0.0:
			break
		var r: Rect2 = _rects[b]
		# Chains from whatever hangs above (the arm, a board or the card).
		for cx: float in [base_x + 12.0, base_x + float(_w) - 14.0]:
			_draw_chain(cx, prev_bottom, r.position.y)
		_draw_board(r.grow_individual(0, 0, 0, 0), b, i)
		prev_bottom = r.end.y
		if i == 0 and _card_box != null and _card_box.visible and b.name == &"Continue":
			_draw_card(Rect2(_card_box.position, _card_box.size), r.end.y)
			prev_bottom = _card_box.position.y + _card_box.size.y
		if b.has_focus():
			_draw_lantern(Vector2(r.position.x - 12.0, r.position.y + floorf((r.size.y - 13.0) * 0.5)))


# What the signs hang from: an oak post on a stone footing in the verge to
# the right of the boards, a wrought-iron arm out from it over them (curled
# at its free end) and a stay rod from the post's head down to the arm.
# [param at]: the arm's top left over the first board.
func _draw_post(at: Vector2) -> void:
	var px: float = at.x + float(_w) + 3.0
	var top: float = at.y - float(post_rise_px)
	var foot: float = maxf(size.y - float(post_foot_px), at.y + 12.0)
	# The post: Ink edge, Dark oak with an Oak lit side and a Char shade side.
	draw_rect(Rect2(px, top + 1.0, post_w, foot - top - 1.0), UiPalette.INK)
	draw_rect(Rect2(px + 1.0, top + 2.0, post_w - 2, foot - top - 2.0), UiPalette.DARK_OAK)
	draw_rect(Rect2(px + 1.0, top + 2.0, 1, foot - top - 2.0), UiPalette.OAK)
	draw_rect(Rect2(px + float(post_w) - 2.0, top + 2.0, 1, foot - top - 2.0), UiPalette.CHAR)
	# Its cap, a px proud either side, lit on top.
	draw_rect(Rect2(px - 1.0, top, post_w + 2, 3), UiPalette.INK)
	draw_rect(Rect2(px, top + 1.0, post_w, 1), UiPalette.TAN)
	# Its foot: an iron shoe round the post, then a stone footing three px
	# proud either side (Ink edge, Dusk with an Ash lit top and one joint)
	# with a tuft of moss against each end.
	draw_rect(Rect2(px - 1.0, foot - 3.0, post_w + 2, 3), UiPalette.INK)
	draw_rect(Rect2(px, foot - 2.0, post_w, 1), UiPalette.ASH)
	draw_rect(Rect2(px - 4.0, foot, post_w + 8, 6), UiPalette.INK)
	draw_rect(Rect2(px - 3.0, foot + 1.0, post_w + 6, 4), UiPalette.DUSK)
	draw_rect(Rect2(px - 3.0, foot + 1.0, post_w + 6, 1), UiPalette.ASH)
	draw_rect(Rect2(px + 2.0, foot + 2.0, 1, 3), UiPalette.INK)
	draw_rect(Rect2(px - 6.0, foot + 4.0, 2, 2), UiPalette.MOSS)
	draw_rect(Rect2(px - 5.0, foot + 3.0, 1, 1), UiPalette.MOSS)
	draw_rect(Rect2(px + float(post_w) + 4.0, foot + 4.0, 2, 2), UiPalette.MOSS_DARK)
	# The arm, from the post out over the boards.
	var x0: float = at.x - 4.0
	var w: float = px - x0
	draw_rect(Rect2(x0, at.y, w, 4), UiPalette.INK)
	draw_rect(Rect2(x0 + 1.0, at.y + 1.0, w - 1.0, 1), UiPalette.ASH)
	draw_rect(Rect2(x0 + 1.0, at.y + 2.0, w - 1.0, 1), UiPalette.DUSK)
	# The curl at its free end.
	draw_rect(Rect2(x0 - 3.0, at.y - 3.0, 5, 7), UiPalette.INK)
	draw_rect(Rect2(x0 - 2.0, at.y - 2.0, 3, 5), UiPalette.DUSK)
	draw_rect(Rect2(x0 - 1.0, at.y - 1.0, 1, 3), UiPalette.INK)
	draw_rect(Rect2(x0 - 2.0, at.y - 2.0, 3, 1), UiPalette.ASH)
	# An iron band where the arm meets the post.
	draw_rect(Rect2(px - 1.0, at.y - 1.0, post_w + 2, 6), UiPalette.INK)
	draw_rect(Rect2(px, at.y, post_w, 1), UiPalette.ASH)
	draw_rect(Rect2(px, at.y + 1.0, post_w, 3), UiPalette.DUSK)
	# The stay rod: from under the cap down to the arm, a px lower each run.
	var drop: int = post_rise_px - 5
	var span: float = minf(w - 10.0, float(drop) * 5.0)
	var run: float = floorf(span / float(maxi(drop, 1)))
	for i: int in drop:
		var rx: float = px - float(i + 1) * run
		draw_rect(Rect2(rx, top + 4.0 + float(i), run + 1.0, 2), UiPalette.INK)
		draw_rect(Rect2(rx, top + 4.0 + float(i), run, 1), UiPalette.DUSK)


func _draw_chain(x: float, from_y: float, to_y: float) -> void:
	var y: float = from_y
	var k: int = 0
	while y < to_y:
		if k % 2 == 0:
			draw_rect(Rect2(x - 1, y, 4, 1), UiPalette.INK)
			draw_rect(Rect2(x, y, 2, 1), UiPalette.ASH)
		else:
			draw_rect(Rect2(x, y, 2, 1), UiPalette.INK)
			draw_rect(Rect2(x, y, 1, 1), UiPalette.DUSK)
		y += 1.0
		k += 1


func _draw_board(r: Rect2, b: Button, index: int) -> void:
	var lit: bool = b.has_focus()
	var fill: Color = UiPalette.OAK if lit else UiPalette.DARK_OAK
	var top: Color = UiPalette.TAN if lit else UiPalette.OAK
	var shade: Color = UiPalette.DARK_OAK if lit else UiPalette.CHAR
	draw_plank(self, r, fill, top, shade)
	# Grain: a few short strokes, different on every board.
	var seed_i: int = index * 7 + 3
	for g: int in 5:
		var gx: float = r.position.x + 12.0 + float((seed_i * (g + 3) * 13) % int(maxf(r.size.x - 32.0, 1.0)))
		var gy: float = r.position.y + 4.0 + float((seed_i + g * 5) % int(maxf(r.size.y - 9.0, 1.0)))
		draw_rect(Rect2(gx, gy, 5 + (g % 3) * 2, 1), shade)
	# A brass nail head under each chain, on the board's top edge and clear
	# of the lettering.
	for sx: float in [r.position.x + 11.0, r.end.x - 15.0]:
		draw_rect(Rect2(sx, r.position.y + 1.0, 4, 2), UiPalette.INK)
		draw_rect(Rect2(sx, r.position.y + 1.0, 3, 1), UiPalette.GOLD)
		draw_rect(Rect2(sx, r.position.y + 1.0, 1, 1), UiPalette.SPARK)
	if lit:
		_outline(r.grow(-2), UiPalette.HONEY)
	elif b.is_hovered():
		_outline(r.grow(-2), UiPalette.CANDLE)


## An oak plank with chamfered corners (art bible 7) on [param ci]: a 1 px
## Ink edge with each corner cut by two px, [param fill] inside, a 1 px
## [param top] highlight along the top and a 2 px [param shade] foot, over a
## soft Ink plate that keeps it off the painting's bright reflections.
static func draw_plank(ci: CanvasItem, r: Rect2, fill: Color, top: Color, shade: Color) -> void:
	ci.draw_rect(Rect2(r.position + Vector2(2, 2), r.size - Vector2(2, 0)), Color(UiPalette.INK, 0.45))
	_chamfered(ci, r, UiPalette.INK)
	_chamfered(ci, r.grow(-1), fill)
	ci.draw_rect(Rect2(r.position.x + 3.0, r.position.y + 1.0, r.size.x - 6.0, 1), top)
	ci.draw_rect(Rect2(r.position.x + 2.0, r.position.y + 2.0, 1, 1), top)
	ci.draw_rect(Rect2(r.position.x + 3.0, r.end.y - 2.0, r.size.x - 6.0, 1), shade)
	ci.draw_rect(Rect2(r.position.x + 2.0, r.end.y - 3.0, r.size.x - 4.0, 1), shade)


# [param r] filled with [param c], each corner cut back in a 2, 1 step.
static func _chamfered(ci: CanvasItem, r: Rect2, c: Color) -> void:
	ci.draw_rect(Rect2(r.position.x + 2.0, r.position.y, r.size.x - 4.0, r.size.y), c)
	ci.draw_rect(Rect2(r.position.x + 1.0, r.position.y + 1.0, r.size.x - 2.0, r.size.y - 2.0), c)
	ci.draw_rect(Rect2(r.position.x, r.position.y + 2.0, r.size.x, r.size.y - 4.0), c)


func _outline(r: Rect2, c: Color) -> void:
	draw_rect(Rect2(r.position.x + 5, r.position.y, r.size.x - 10, 1), c)
	draw_rect(Rect2(r.position.x + 5, r.end.y - 2, r.size.x - 10, 1), c)


# The parchment tag under the Continue board, on two strings.
func _draw_card(r: Rect2, from_y: float) -> void:
	for sx: float in [r.position.x + 9.0, r.end.x - 11.0]:
		draw_rect(Rect2(sx, from_y, 1, r.position.y - from_y + 1.0), UiPalette.HONEY)
	draw_rect(Rect2(r.position + Vector2(1, 2), r.size), Color(UiPalette.INK, 0.45))
	draw_rect(r, UiPalette.INK)
	draw_rect(r.grow(-1), UiPalette.STRAW)
	draw_rect(Rect2(r.position.x + 1, r.end.y - 2, r.size.x - 2, 1), UiPalette.HONEY)
	draw_rect(Rect2(r.end.x - 2, r.position.y + 1, 1, r.size.y - 2), UiPalette.HONEY)
	# Torn corners.
	draw_rect(Rect2(r.position, Vector2(2, 1)), UiPalette.INK)
	draw_rect(Rect2(r.end - Vector2(2, 1), Vector2(2, 1)), UiPalette.INK)
	if bool(_card.get("has_hp", false)) and _who != null:
		# Health: Blood over Wine in an Ink frame along the card's foot.
		var bar := Rect2(r.position.x + 4.0, r.end.y - 8.0, r.size.x - 8.0, 5)
		draw_rect(bar, UiPalette.INK)
		draw_rect(bar.grow(-1), UiPalette.WINE)
		var fill_w: float = float(UiFormat.bar_fill(int(bar.size.x) - 2, float(_card.get("hp_share", 0.0)), 1.0))
		draw_rect(Rect2(bar.position + Vector2.ONE, Vector2(fill_w, 3)), UiPalette.BLOOD)
		if fill_w > 1.0:
			draw_rect(Rect2(bar.position + Vector2.ONE, Vector2(fill_w, 1)), UiPalette.EMBER_RED)


# The marker: a small lit lantern beside the focused board.
func _draw_lantern(at: Vector2) -> void:
	var f: int = 0 if reduced else int(_t * flame_fps) % 4
	draw_rect(Rect2(at.x + 3, at.y, 3, 1), UiPalette.ASH)
	draw_rect(Rect2(at.x + 2, at.y + 1, 1, 1), UiPalette.ASH)
	draw_rect(Rect2(at.x + 6, at.y + 1, 1, 1), UiPalette.ASH)
	draw_rect(Rect2(at.x + 1, at.y + 2, 7, 2), UiPalette.INK)
	draw_rect(Rect2(at.x + 2, at.y + 2, 5, 1), UiPalette.DUSK)
	draw_rect(Rect2(at.x, at.y + 4, 9, 7), UiPalette.INK)
	draw_rect(Rect2(at.x + 1, at.y + 4, 7, 6), UiPalette.HEARTH_3)
	draw_rect(Rect2(at.x + 2, at.y + 5, 5, 5), UiPalette.HEARTH_4)
	# The flame leans and stretches in four stepped frames.
	var lean: int = [0, 1, 0, -1][f]
	var tall: int = [3, 4, 3, 2][f]
	draw_rect(Rect2(at.x + 3 + lean, at.y + 10 - tall - 1, 3, tall + 1), UiPalette.HEARTH_5)
	draw_rect(Rect2(at.x + 4 + lean, at.y + 10 - tall, 1, tall), UiPalette.HEARTH_6)
	draw_rect(Rect2(at.x + 1, at.y + 11, 7, 2), UiPalette.INK)
	draw_rect(Rect2(at.x + 2, at.y + 11, 5, 1), UiPalette.DUSK)
