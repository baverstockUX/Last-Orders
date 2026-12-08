class_name TavernHud
extends CanvasLayer
## The tavern's light HUD (tavern-hub.md, UI): the Ember purse, the three
## things the cellar door waits for (background, Tale, Fortune), Tobin's
## caption of the last run, a bark line for doors and asides, and a walking
## hint on the first visit. Layer 10, under dialogue and panels.
##
## Built from the UI kit (art bible 7): the purse and the checklist sit on
## the inset panel with the kit check boxes, Tobin's caption on the small
## parchment note in ink, the bark line on the dark tag.


## Width of Tobin's caption text (viewport px) when the top row has room.
const CAPTION_W: float = 328.0
## Gap kept between the caption note and the checklist or purse.
const CAPTION_CLEAR: float = 4.0

var _embers: Label
var _purse: PanelContainer
var _list: PanelContainer
var _ember_icon: Control
var _checks: Array[Label] = []
var _caption_panel: PanelContainer
var _caption: Label
var _bark_panel: PanelContainer
var _bark: Label
var _hint: Label
var _bark_tween: Tween
var _caption_tween: Tween
var _shown_embers: float = -1.0
var _target_embers: int = 0
var _t: float = 0.0


func _ready() -> void:
	layer = 10
	var root := Control.new()
	root.set_anchors_preset(Control.PRESET_FULL_RECT)
	root.mouse_filter = Control.MOUSE_FILTER_IGNORE
	# A CanvasLayer does not pass the theme down: the root takes it.
	root.theme = UiKit.shared_theme()
	add_child(root)
	var micro: StringName = &"LabelMicro"
	var on_inset: Color = UiKit.surface(&"inset")
	# Ember purse, top right, on the kit inset panel.
	var purse := _panel(&"PanelInset")
	_purse = purse
	purse.position = Vector2(540, 6)
	purse.custom_minimum_size = Vector2(94, 0)
	root.add_child(purse)
	var row := HBoxContainer.new()
	row.add_theme_constant_override("separation", 4)
	purse.add_child(row)
	var ember := PixelIcon.new()
	ember.icon = &"ember"
	ember.custom_minimum_size = Vector2(12, 12)
	_ember_icon = ember
	row.add_child(ember)
	_embers = _label("0", &"LabelNumber", UiPalette.embers_text(on_inset))  # [lane:screens] Embers are Flame, large (Jersey 15) on Umbra
	row.add_child(_embers)
	# Tonight's checklist, top left, on the kit inset panel with kit boxes.
	var list := _panel(&"PanelInset")
	list.position = Vector2(6, 6)
	_list = list
	root.add_child(list)
	var col := VBoxContainer.new()
	col.add_theme_constant_override("separation", 0)
	list.add_child(col)
	col.add_child(_label("Before the cellar", micro, UiPalette.readable_on(UiPalette.HONEY, on_inset)))
	for t: String in ["Background (Mara)", "Tonight's Tale (Tobin)", "Fortune Roll (Ysolde)"]:
		var line := HBoxContainer.new()
		line.add_theme_constant_override("separation", 3)
		col.add_child(line)
		var box := TextureRect.new()
		box.texture = UiKit.texture(&"check_off")
		box.stretch_mode = TextureRect.STRETCH_KEEP_CENTERED
		box.custom_minimum_size = Vector2(14, 14)
		box.mouse_filter = Control.MOUSE_FILTER_IGNORE
		line.add_child(box)
		var l := _label(t, micro, UiPalette.readable_on(UiPalette.BONE, on_inset))
		l.set_meta(&"box", box)
		line.add_child(l)
		_checks.append(l)
	# Tobin's caption, top centre, on the kit's small parchment note.
	_caption_panel = _panel(&"PanelNote")
	_caption_panel.position = Vector2(150, 8)
	_caption_panel.modulate.a = 0.0
	UiKit.use_ink(_caption_panel)
	root.add_child(_caption_panel)
	# Ink colour comes from the note's ink theme.
	_caption = Label.new()
	_caption.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_caption.theme_type_variation = micro
	_caption.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_caption.custom_minimum_size = Vector2(CAPTION_W, 0)
	_caption.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_caption_panel.add_child(_caption)
	# Bark line, bottom centre, on the kit tag.
	_bark_panel = _panel(&"PanelTag")
	_bark_panel.modulate.a = 0.0
	root.add_child(_bark_panel)
	_bark = _label("", micro, UiPalette.readable_on(UiPalette.CANDLE, UiKit.surface(&"tag")))
	_bark.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_bark.custom_minimum_size = Vector2(380, 0)
	_bark.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_bark_panel.add_child(_bark)
	_hint = Label.new()
	_hint.mouse_filter = Control.MOUSE_FILTER_IGNORE
	UiThemeBuilder.style_world_label(_hint, &"micro", UiPalette.BONE)
	_hint.position = Vector2(8, 340)
	_hint.modulate.a = 0.0
	root.add_child(_hint)


func _process(delta: float) -> void:
	_t += delta
	if _shown_embers < 0.0:
		return
	if absf(_shown_embers - float(_target_embers)) > 0.5:
		_shown_embers = move_toward(_shown_embers, float(_target_embers), maxf(20.0, absf(float(_target_embers) - _shown_embers) * 4.0) * delta)
		_embers.text = TavernPanel._thousands(roundi(_shown_embers))


## Sets the Ember total; changes count up or down.
func set_embers(total: int) -> void:
	_target_embers = total
	if _shown_embers < 0.0:
		_shown_embers = float(total)
		_embers.text = TavernPanel._thousands(total)


## Ticks the checklist: background, Tale and Fortune done.
func set_checks(done: Array[bool]) -> void:
	for i: int in mini(done.size(), _checks.size()):
		var l: Label = _checks[i]
		var box: TextureRect = l.get_meta(&"box")
		box.texture = UiKit.texture(&"check_on" if done[i] else &"check_off")
		var on_inset: Color = UiKit.surface(&"inset")
		l.add_theme_color_override("font_color", UiPalette.readable_on(UiPalette.LICHEN if done[i] else UiPalette.BONE, on_inset))


## Shows Tobin's caption for [param seconds].
func show_caption(text: String, seconds: float) -> void:
	_caption.text = text
	# Centred, but never over the checklist (left) or the purse (right): a
	# bigger font style widens the checklist, so the note narrows to the gap.
	var left: float = _list.position.x + maxf(_list.size.x, _list.get_combined_minimum_size().x) + CAPTION_CLEAR if _list != null else 0.0
	var right: float = _purse.position.x - CAPTION_CLEAR if _purse != null else 640.0
	var frame: float = _caption_panel.get_combined_minimum_size().x - _caption.get_combined_minimum_size().x
	_caption.custom_minimum_size.x = minf(CAPTION_W, right - left - frame)
	_caption_panel.reset_size()
	_caption_panel.position.x = maxf(left, roundf((640.0 - _caption_panel.size.x) / 2.0))
	if _caption_tween != null:
		_caption_tween.kill()
	_caption_tween = create_tween()
	_caption_tween.tween_property(_caption_panel, "modulate:a", 1.0, 0.6)
	_caption_tween.tween_interval(seconds)
	_caption_tween.tween_property(_caption_panel, "modulate:a", 0.0, 0.8)


## Shows a short aside at the bottom for [param seconds].
func bark(text: String, seconds: float = 3.5) -> void:
	_bark.text = text
	_bark_panel.reset_size()
	_bark_panel.position = Vector2(roundf((640.0 - _bark_panel.size.x) / 2.0), 300.0 - _bark_panel.size.y)
	if _bark_tween != null:
		_bark_tween.kill()
	_bark_tween = create_tween()
	_bark_tween.tween_property(_bark_panel, "modulate:a", 1.0, 0.15)
	_bark_tween.tween_interval(seconds)
	_bark_tween.tween_property(_bark_panel, "modulate:a", 0.0, 0.4)


## Shows the walking hint for [param seconds].
func hint(text: String, seconds: float) -> void:
	_hint.text = text
	var tw := create_tween()
	tw.tween_property(_hint, "modulate:a", 1.0, 0.5)
	tw.tween_interval(seconds)
	tw.tween_property(_hint, "modulate:a", 0.0, 0.8)


## The HUD boxes on screen now (viewport px): the checklist, the purse and
## Tobin's caption while they show. The speech bubbles (7.2) stay off them.
func blocking_rects() -> Array[Rect2]:
	var out: Array[Rect2] = []
	for n: Control in [_list, _purse, _caption_panel]:
		if n != null and n.is_visible_in_tree() and n.modulate.a > 0.0:
			out.append(n.get_global_rect())
	return out


## Where the purse's Ember icon sits on screen (viewport px): a tavern
## upgrade's Embers fly from it (design/gdd/tavern-upgrades.md).
func ember_anchor() -> Vector2:
	return _ember_icon.get_global_rect().get_center() if _ember_icon != null else Vector2(552, 14)


## Hides everything but the purse (dialogue, the ending of a visit).
func set_quiet(quiet: bool) -> void:
	for n: CanvasItem in [_list, _hint, _caption_panel, _purse]:
		n.visible = not quiet


# A label in theme variation [param variation] (size and font from the
# theme, decision 1) and [param colour].
static func _label(text: String, variation: StringName, colour: Color) -> Label:
	var l := Label.new()
	l.text = text
	l.theme_type_variation = variation
	l.add_theme_color_override("font_color", colour)
	l.mouse_filter = Control.MOUSE_FILTER_IGNORE
	return l


static func _panel(variation: StringName) -> PanelContainer:
	var p := PanelContainer.new()
	p.theme_type_variation = variation
	p.mouse_filter = Control.MOUSE_FILTER_IGNORE
	return p
