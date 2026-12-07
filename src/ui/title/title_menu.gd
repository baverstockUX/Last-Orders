class_name TitleMenu
extends Control
## The title's menu as a ladder of hanging signs: a wrought-iron arm from
## the right edge of the screen, and under it one oak board per item, each
## chained to the one above, over the dark road to the right of the tavern
## (clear of the tavern, the cellar doors and the logo). The focused board
## is lit (Oak with a Honey edge, Spark lettering), sits [member focus_shift]
## px to the left and has a small lit lantern beside it; a hovered board is
## edged in Candle; a pressed one drops a pixel. The Continue board carries a
## parchment tag with who is down there, where, and their health.
##
## The buttons are ordinary [Button]s (children of this node, in order), so
## keyboard, gamepad, mouse and touch, the Text size setting and the screen
## reader all work as anywhere else; this node only places and paints them.
## Boards drop in one after another when the menu opens (a 1 px overshoot,
## stepped; all at once under reduced motion).
## [codeblock]
## menu.configure(cfg.get("menu", {}), reduced_motion)
## menu.set_card(TitleMenuModel.continue_card("The Newcomer", 1, 3, 18, 24))
## menu.arrange()
## menu.open()
## [/codeblock]

## Board size, the chain between boards, and the list's margins from the
## right and bottom of the screen (px; balance.ui.title.menu).
var board_w: int = 132
var board_h: int = 20
var gap_px: int = 5
var right_px: int = 14
var bottom_px: int = 18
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
var _empty := StyleBoxEmpty.new()


## Applies balance.ui.title.menu [param cfg] and reduced motion.
func configure(cfg: Dictionary, p_reduced: bool) -> void:
	board_w = maxi(80, int(cfg.get("board_w", board_w)))
	board_h = maxi(14, int(cfg.get("board_h", board_h)))
	gap_px = clampi(int(cfg.get("gap_px", gap_px)), 2, 16)
	right_px = maxi(0, int(cfg.get("right_px", right_px)))
	bottom_px = maxi(0, int(cfg.get("bottom_px", bottom_px)))
	focus_shift = clampi(int(cfg.get("focus_shift_px", focus_shift)), 0, 4)
	flame_fps = maxf(1.0, float(cfg.get("flame_fps", flame_fps)))
	stagger_s = maxf(0.0, float(cfg.get("stagger_s", stagger_s)))
	drop_s = maxf(0.02, float(cfg.get("drop_s", drop_s)))
	reduced = p_reduced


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
	var lit: Color = UiPalette.readable_on(UiPalette.SPARK, UiPalette.OAK)
	b.add_theme_color_override(&"font_color", plain)
	b.add_theme_color_override(&"font_hover_color", UiPalette.CANDLE)
	b.add_theme_color_override(&"font_focus_color", lit)
	b.add_theme_color_override(&"font_pressed_color", lit)
	b.add_theme_color_override(&"font_hover_pressed_color", lit)
	b.clip_text = true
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


## Height of one board now: the configured height, the touch minimum, or
## the lettering's own height at a large Text size, whichever is greatest.
func row_height() -> int:
	var h: int = maxi(board_h, min_row_h)
	for b: Button in buttons():
		h = maxi(h, int(ceilf(b.get_minimum_size().y)) + 4)
	return h


## Places every visible board, bottom up from the corner, and repaints.
func arrange() -> void:
	if not is_inside_tree():
		return
	var list: Array[Button] = buttons()
	var h: int = row_height()
	var card_h: int = card_height()
	var total: int = list.size() * h + maxi(list.size() - 1, 0) * gap_px
	var has_card: bool = _card_box != null and _card_box.visible and not list.is_empty() and list[0].name == &"Continue"
	if has_card:
		total += card_h + 2
	var x: float = size.x - float(right_px + board_w)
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
		var shift: float = float(-focus_shift) if b.has_focus() else 0.0
		var drop: float = _drop(i)
		b.custom_minimum_size = Vector2(board_w, h)
		b.size = Vector2(board_w, h)
		b.position = Vector2(x + shift, y + drop + (1.0 if b.button_pressed else 0.0))
		b.modulate.a = 0.0 if drop <= -100.0 else 1.0
		_rects[b] = Rect2(Vector2(x + shift, y + maxf(drop, -99.0)), Vector2(board_w, h))
		y += float(h)
		if i == 0 and has_card:
			_card_box.position = Vector2(x + 3.0 + shift, y + 2.0 + maxf(drop, -99.0))
			_card_box.size = Vector2(board_w - 6, card_h)
			_card_box.modulate.a = b.modulate.a
			_place_card()
			y += float(card_h + 2)
		y += float(gap)
	queue_redraw()


## Height of the Continue card.
func card_height() -> int:
	if _who == null:
		return 24
	return int(ceilf(_who.get_minimum_size().y)) * 2 + 10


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
	l.clip_text = align == HORIZONTAL_ALIGNMENT_LEFT
	_card_box.add_child(l)
	return l


func _place_card() -> void:
	# Who on the first line; where they stopped and their health on the
	# second; the health bar along the foot.
	var w: float = _card_box.size.x
	var lh: float = ceilf(_who.get_minimum_size().y)
	var hp_w: float = ceilf(_hp.get_minimum_size().x) if not _hp.text.is_empty() else 0.0
	_who.position = Vector2(5, 1)
	_who.size = Vector2(w - 10.0, lh)
	_where.position = Vector2(5, 1 + lh)
	_where.size = Vector2(w - 12.0 - hp_w, lh)
	_hp.position = Vector2(w - 5.0 - hp_w, 1 + lh)
	_hp.size = Vector2(hp_w, lh)


func _draw() -> void:
	var list: Array[Button] = buttons()
	if list.is_empty() or not _rects.has(list[0]) or list[0].modulate.a <= 0.0:
		return
	var first: Rect2 = _rects[list[0]]
	var base_x: float = size.x - float(right_px + board_w)
	_draw_arm(Vector2(base_x, first.position.y - float(gap_px) - 4.0))
	var prev_bottom: float = first.position.y - float(gap_px)
	for i: int in list.size():
		var b: Button = list[i]
		if b.modulate.a <= 0.0:
			break
		var r: Rect2 = _rects[b]
		# Chains from whatever hangs above (the arm, a board or the card).
		for cx: float in [base_x + 12.0, base_x + float(board_w) - 14.0]:
			_draw_chain(cx, prev_bottom, r.position.y)
		_draw_board(r.grow_individual(0, 0, 0, 0), b, i)
		prev_bottom = r.end.y
		if i == 0 and _card_box != null and _card_box.visible and b.name == &"Continue":
			_draw_card(Rect2(_card_box.position, _card_box.size), r.end.y)
			prev_bottom = _card_box.position.y + _card_box.size.y
		if b.has_focus():
			_draw_lantern(Vector2(r.position.x - 12.0, r.position.y + floorf((r.size.y - 13.0) * 0.5)))


# The wrought-iron arm the signs hang from: a bar in from the right edge of
# the screen with a curled end.
func _draw_arm(at: Vector2) -> void:
	var x0: float = at.x - 6.0
	var w: float = size.x - x0
	draw_rect(Rect2(x0, at.y, w, 4), UiPalette.INK)
	draw_rect(Rect2(x0 + 1, at.y + 1, w - 1, 1), UiPalette.ASH)
	draw_rect(Rect2(x0 + 1, at.y + 2, w - 1, 1), UiPalette.DUSK)
	# The curl.
	draw_rect(Rect2(x0 - 3, at.y - 3, 5, 7), UiPalette.INK)
	draw_rect(Rect2(x0 - 2, at.y - 2, 3, 5), UiPalette.DUSK)
	draw_rect(Rect2(x0 - 1, at.y - 1, 1, 3), UiPalette.INK)
	draw_rect(Rect2(x0 - 2, at.y - 2, 3, 1), UiPalette.ASH)
	# A brace up to the edge.
	for i: int in 6:
		draw_rect(Rect2(size.x - 4.0 - float(i) * 3.0, at.y - 2.0 - float(5 - i) * 2.0, 4, 2), UiPalette.INK)
		draw_rect(Rect2(size.x - 4.0 - float(i) * 3.0, at.y - 2.0 - float(5 - i) * 2.0, 3, 1), UiPalette.DUSK)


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
	# A soft Ink plate keeps the board off the painting's bright reflections.
	draw_rect(Rect2(r.position + Vector2(1, 2), r.size), Color(UiPalette.INK, 0.45))
	draw_rect(r, UiPalette.INK)
	draw_rect(r.grow(-1), fill)
	draw_rect(Rect2(r.position.x + 1, r.position.y + 1, r.size.x - 2, 1), top)
	draw_rect(Rect2(r.position.x + 1, r.end.y - 3, r.size.x - 2, 2), shade)
	# Grain: a few short strokes, different on every board.
	var seed_i: int = index * 7 + 3
	for g: int in 5:
		var gx: float = r.position.x + 18.0 + float((seed_i * (g + 3) * 13) % int(r.size.x - 44.0))
		var gy: float = r.position.y + 4.0 + float((seed_i + g * 5) % int(maxf(r.size.y - 9.0, 1.0)))
		draw_rect(Rect2(gx, gy, 5 + (g % 3) * 2, 1), shade)
	# Brass studs where the chains bite.
	for sx: float in [r.position.x + 3.0, r.end.x - 6.0]:
		for sy: float in [r.position.y + 3.0, r.end.y - 7.0]:
			draw_rect(Rect2(sx, sy, 3, 3), UiPalette.INK)
			draw_rect(Rect2(sx, sy, 2, 2), UiPalette.GOLD)
			draw_rect(Rect2(sx, sy, 1, 1), UiPalette.SPARK)
	if lit:
		_outline(r.grow(-2), UiPalette.HONEY)
	elif b.is_hovered():
		_outline(r.grow(-2), UiPalette.CANDLE)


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
