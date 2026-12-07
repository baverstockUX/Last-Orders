class_name MomentCards
extends Control
## The screen-space parts of the staged moments, on their own CanvasLayer
## above the HUD: the letterbox bars, the boss name card and its illustrated
## splash card ([MomentSplash]; boss entrance),
## and the "The night ends" title card (player death). [RoomMoments] drives
## the weights each frame; this class only lays out and draws. Text uses the
## title font role at the player's Text size, with the Ink outline. The
## boss card sits in a column at one side of the screen, opposite the boss,
## so the name never covers it; a long name wraps onto a second line.

## Side margin kept clear around card text, in px.
const MARGIN_PX: float = 24.0
## Share of the view width the boss card's column takes.
const COLUMN_SHARE: float = 0.56
## Gap between the boss name, its rule and the caption, in px.
const RULE_GAP_PX: float = 5.0
## Line spacing of a boss name on a splash card, in px: the title font's
## lines are pulled together so two of them sit inside the card.
const SPLASH_LINE_SPACING_PX: int = -8
## Where the death title sits, as a fraction of the view height.
const DEATH_TITLE_Y: float = 0.36

var _top: ColorRect
var _bottom: ColorRect
var _boss_name: Label
var _boss_rule: ColorRect
var _boss_caption: Label
var _death_title: Label
var _death_rule: ColorRect
## The splash card's two layers (MomentSplash), under the lettering.
var _splash_back: TextureRect
var _splash_figure: TextureRect
## Where the splash layers rest, and how far off screen they start.
var _splash_layout: Dictionary = {}


func _ready() -> void:
	set_anchors_preset(Control.PRESET_FULL_RECT)
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	_top = _bar()
	_bottom = _bar()
	_splash_back = _layer()
	_splash_figure = _layer()
	_boss_name = _label(&"title", RoomPalette.CANDLE)
	_boss_name.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_boss_rule = _rule(RoomPalette.EMBER_RED)
	_boss_caption = _label(&"body", RoomPalette.STRAW)
	_boss_caption.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_boss_caption.vertical_alignment = VERTICAL_ALIGNMENT_TOP
	_death_title = _label(&"title", RoomPalette.CANDLE)
	_death_rule = _rule(RoomPalette.HONEY)
	set_bars(0.0, 0.0)
	set_boss_card(0.0, 1.0)
	set_boss_splash(0.0, 1.0, 1.0)
	set_death_title(0.0)


## The two bar rectangles (top, bottom) for a view of [param view] px, bars
## [param bar_px] tall and slid in by [param k] (0 off screen, 1 fully in).
## Whole pixels, so the edges never shimmer.
static func bar_rects(view: Vector2, bar_px: float, k: float) -> Array[Rect2]:
	var h: float = roundf(bar_px * clampf(k, 0.0, 1.0))
	var out: Array[Rect2] = [Rect2(0.0, 0.0, view.x, h), Rect2(0.0, view.y - h, view.x, h)]
	return out


## Slides the letterbox bars to weight [param k].
func set_bars(k: float, bar_px: float) -> void:
	KeyHintBar.cinematic = k > 0.0
	var rects: Array[Rect2] = bar_rects(_view(), bar_px, k)
	_top.position = rects[0].position
	_top.size = rects[0].size
	_bottom.position = rects[1].position
	_bottom.size = rects[1].size
	_top.visible = rects[0].size.y > 0.0
	_bottom.visible = _top.visible


## The column the boss card sits in: [param side] -1 is the left of the
## view, 1 the right (the room puts the boss on the other side).
static func card_column(view: Vector2, side: int) -> Rect2:
	var w: float = roundf(view.x * COLUMN_SHARE) - MARGIN_PX
	var x: float = MARGIN_PX if side < 0 else view.x - MARGIN_PX - w
	return Rect2(x, 0.0, w, view.y)


## Sets the boss name and the Tale caption (may be empty) and lays them out
## in the column on [param side] (-1 left, 1 right), aligned to the screen
## edge. A long name wraps onto a second line rather than shrinking.
## [param splash] is a card from [method MomentSplash.load_card] and
## [param splash_cfg] its config block: with one, the illustrated card takes
## the column, the name sits on the card beside the figure (dropping to the
## heading role when a word would not fit) and the caption goes under it.
func show_boss_card(title: String, caption: String, side: int = -1, splash: Dictionary = {},
		splash_cfg: Dictionary = {}) -> void:
	var view: Vector2 = _view()
	var col: Rect2 = card_column(view, side)
	var align: HorizontalAlignment = HORIZONTAL_ALIGNMENT_LEFT if side < 0 else HORIZONTAL_ALIGNMENT_RIGHT
	var has_splash: bool = splash.get("backdrop") is Texture2D and splash.get("figure") is Texture2D
	_splash_layout = MomentSplash.layout(view, side, splash_cfg) if has_splash else {}
	_splash_back.texture = splash.get("backdrop") if has_splash else null
	_splash_figure.texture = splash.get("figure") if has_splash else null
	var name_col: Rect2 = col
	var caption_col: Rect2 = col
	if has_splash:
		var card: Rect2 = _splash_layout["card"]
		for layer: TextureRect in [_splash_back, _splash_figure]:
			layer.flip_h = side > 0
		_splash_back.size = card.size
		_splash_figure.size = (_splash_layout["figure"] as Rect2).size
		name_col = _splash_layout["text"]
		caption_col = Rect2(card.position.x, 0.0, card.size.x, view.y)
	_boss_name.horizontal_alignment = align
	_boss_name.text = title
	var name_h: float = 0.0
	# On a splash card the name must fit beside the figure: the title role
	# first, then the heading role when a word is too wide or the lines
	# would run off the card.
	for role: StringName in [&"title", &"heading"]:
		UiThemeBuilder.style_world_label(_boss_name, role, RoomPalette.CANDLE)
		_boss_name.add_theme_constant_override(&"line_spacing", SPLASH_LINE_SPACING_PX if has_splash else 0)
		_boss_name.size = Vector2(name_col.size.x, 0.0)
		name_h = float(_boss_name.get_line_count() * _boss_name.get_line_height()
			+ (_boss_name.get_line_count() - 1) * (SPLASH_LINE_SPACING_PX if has_splash else 0))
		if not has_splash or name_fits(widest_word_px(_boss_name, title), name_h + RULE_GAP_PX + 2.0, name_col.size):
			break
	_boss_caption.horizontal_alignment = align
	_boss_caption.text = "\"%s\"" % caption if caption != "" else ""
	_boss_caption.size = Vector2(caption_col.size.x, 0.0)
	var caption_h: float = float(_boss_caption.get_line_count() * _boss_caption.get_line_height()) if caption != "" else 0.0
	var rule_w: float = roundf(name_col.size.x * 0.5)
	var y: float = roundf((view.y - (name_h + RULE_GAP_PX * 2.0 + caption_h)) * 0.5)
	var caption_y: float = y + name_h + RULE_GAP_PX * 2.0
	if has_splash:
		# The name and its rule are centred on the card; the caption hangs under it.
		y = roundf(name_col.position.y + (name_col.size.y - (name_h + RULE_GAP_PX + 2.0)) * 0.5)
		caption_y = float(_splash_layout["caption_y"])
		rule_w = roundf(name_col.size.x * 0.6)
	_boss_name.position = Vector2(name_col.position.x, y)
	_boss_name.size = Vector2(name_col.size.x, name_h)
	_boss_name.pivot_offset = _boss_name.size * 0.5
	_boss_rule.size = Vector2(rule_w, 2.0)
	_boss_rule.position = Vector2(name_col.position.x if side < 0 else name_col.end.x - rule_w, y + name_h + RULE_GAP_PX - 1.0)
	_boss_caption.position = Vector2(caption_col.position.x, caption_y)
	_boss_caption.size = Vector2(caption_col.size.x, caption_h)
	set_boss_splash(0.0, 1.0, 1.0)


## True when a name whose widest word is [param word_px] wide and whose
## lines and rule are [param block_h] tall fits a column of [param col] px.
static func name_fits(word_px: float, block_h: float, col: Vector2) -> bool:
	return word_px <= col.x and block_h <= col.y


## Width in px of the widest single word of [param text] in [param label]'s
## current font and size (a word cannot wrap, so it must fit its column).
static func widest_word_px(label: Label, text: String) -> float:
	var font: Font = label.get_theme_font(&"font")
	var size_px: int = label.get_theme_font_size(&"font_size")
	var widest: float = 0.0
	if font == null:
		return widest
	# A line may also break after a hyphen ("The Lantern-" / "Keeper").
	for word: String in text.replace("-", "- ").split(" ", false):
		widest = maxf(widest, font.get_string_size(word, HORIZONTAL_ALIGNMENT_LEFT, -1, size_px).x)
	return widest


## The splash card's opacity (0 hides it) and how far its two layers have
## slid in from the screen edge (0 off screen, 1 at rest; the figure starts
## [param reach] times further out, so it arrives a beat behind its card).
## Does nothing when the boss has no card.
func set_boss_splash(alpha: float, card_k: float, figure_k: float, reach: float = 1.0) -> void:
	var a: float = clampf(alpha, 0.0, 1.0)
	var on: bool = a > 0.0 and not _splash_layout.is_empty() and _splash_back.texture != null
	_splash_back.visible = on
	_splash_figure.visible = on
	if not on:
		return
	var shift: float = float(_splash_layout["rest_shift"])
	_splash_back.modulate.a = a
	_splash_figure.modulate.a = a
	_splash_back.position = (_splash_layout["card"] as Rect2).position + Vector2(MomentSplash.slide_offset(card_k, shift), 0.0)
	_splash_figure.position = (_splash_layout["figure"] as Rect2).position + Vector2(MomentSplash.slide_offset(figure_k, shift, reach), 0.0)


## The boss card's opacity (0 hides it) and the name's slam scale.
func set_boss_card(alpha: float, name_scale: float) -> void:
	var a: float = clampf(alpha, 0.0, 1.0)
	_boss_name.visible = a > 0.0
	_boss_rule.visible = a > 0.0
	_boss_caption.visible = a > 0.0 and _boss_caption.text != ""
	_boss_name.modulate.a = a
	_boss_name.scale = Vector2(name_scale, name_scale)
	# The rule and caption arrive once the name has landed.
	var settled: float = a if name_scale <= 1.01 else 0.0
	_boss_rule.modulate.a = settled
	_boss_caption.modulate.a = settled


## Sets the death title text and lays it out.
func show_death_title(title: String) -> void:
	var view: Vector2 = _view()
	_death_title.text = title
	_fit(_death_title, view.x - MARGIN_PX * 2.0)
	var size_px: Vector2 = _death_title.get_minimum_size()
	var y: float = roundf(view.y * DEATH_TITLE_Y)
	_place(_death_title, Vector2(view.x * 0.5, y + size_px.y * 0.5), Vector2(view.x - MARGIN_PX * 2.0, size_px.y))
	var rule_w: float = clampf(size_px.x * 0.5, 48.0, view.x - MARGIN_PX * 2.0)
	_death_rule.size = Vector2(roundf(rule_w), 2.0)
	_death_rule.position = Vector2(roundf((view.x - rule_w) * 0.5), y + size_px.y + 3.0)


## The death title's opacity (0 hides it).
func set_death_title(alpha: float) -> void:
	var a: float = clampf(alpha, 0.0, 1.0)
	_death_title.visible = a > 0.0
	_death_rule.visible = a > 0.0
	_death_title.modulate.a = a
	_death_rule.modulate.a = a


func _view() -> Vector2:
	return get_viewport_rect().size if is_inside_tree() else Vector2(640, 360)


# A name wider than the space left drops from the title to the heading role.
func _fit(label: Label, max_w: float) -> void:
	UiThemeBuilder.style_world_label(label, &"title", label.get_theme_color(&"font_color"))
	if label.get_minimum_size().x > max_w:
		UiThemeBuilder.style_world_label(label, &"heading", label.get_theme_color(&"font_color"))


func _place(label: Label, centre: Vector2, size_px: Vector2) -> void:
	label.size = size_px
	label.position = (centre - size_px * 0.5).round()


func _bar() -> ColorRect:
	var r := ColorRect.new()
	r.color = RoomPalette.INK
	r.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(r)
	return r


func _layer() -> TextureRect:
	var t := TextureRect.new()
	t.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	t.stretch_mode = TextureRect.STRETCH_KEEP
	t.mouse_filter = Control.MOUSE_FILTER_IGNORE
	t.visible = false
	add_child(t)
	return t


func _rule(colour: Color) -> ColorRect:
	var r := ColorRect.new()
	r.color = colour
	r.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(r)
	return r


func _label(role: StringName, colour: Color) -> Label:
	var l := Label.new()
	l.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	l.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	UiThemeBuilder.style_world_label(l, role, colour)
	l.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(l)
	return l


func _exit_tree() -> void:
	KeyHintBar.cinematic = false
