class_name KeyHintBar
extends CanvasLayer
## A quiet strip of control hints along the bottom of the screen
## ("[A][D] Move  [Space] Jump  [J] Attack ..."). On a keyboard it shows
## keycaps; on a gamepad the same hints show the pad's own button glyphs
## (Xbox, PlayStation or Nintendo, from [InputService.prompt_family]), so a
## player who picks up a pad keeps the strip. It follows what is on screen:
## the scene's own controls, menu keys while a menu has focus or the game is
## paused, and Next/Close in a conversation. Hidden on touch (and on a
## touchscreen device until a key or a pad is pressed). Keys and buttons
## come from the live InputMap, so a rebind shows at once.
##
## A persistent overlay: [UiShell] adds it to the SceneRouter shell. Layer 96:
## above menus (20) and toasts (95), below the scene fader (100, 101), so it
## fades with the scene. Tuning and the hint lists are balance.ui.key_hints;
## the decisions are [KeyHintModel]'s.

const LAYER: int = 96
## Group the dialogue box joins so the strip can tell a conversation is open.
const DIALOGUE_GROUP: StringName = &"dialogue_view"

## The decisions (context, hints, fit).
var model: KeyHintModel = KeyHintModel.new()

var _root: Control
var _row: HBoxContainer
var _context: String = "\u0000"
var _scene: StringName = &""
var _seen_key: bool = false
var _touch_device: bool = false
var _poll: float = 0.0
var _text_pct: int = 100
var _look: String = ""


func _ready() -> void:
	layer = LAYER
	process_mode = Node.PROCESS_MODE_ALWAYS
	var ui: Dictionary = GameData.db.balance("ui") if GameData.db != null else {}
	var cfg: Variant = ui.get("key_hints", {})
	model = KeyHintModel.new(cfg as Dictionary if cfg is Dictionary else {})
	_touch_device = DisplayServer.is_touchscreen_available() or OS.get_cmdline_user_args().has("--touch")
	_root = Control.new()
	_root.name = "Root"
	_root.set_anchors_preset(Control.PRESET_FULL_RECT)
	_root.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_root.theme = load(UiShell.THEME_PATH) as Theme
	add_child(_root)
	_row = HBoxContainer.new()
	_row.name = "Row"
	_row.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_row.add_theme_constant_override(&"separation", model.gap_px())
	_root.add_child(_row)
	Bus.input_scheme_changed.connect(func(_s: StringName) -> void: refresh(true))
	Bus.settings_changed.connect(func(_k: StringName) -> void: refresh(true))
	refresh(true)


func _input(event: InputEvent) -> void:
	if not _seen_key and event is InputEventKey:
		_seen_key = true
		refresh(true)


func _process(delta: float) -> void:
	_poll -= delta
	if _poll > 0.0:
		return
	_poll = model.poll_s()
	refresh(false)


## True when the strip should be on screen for the device in use.
func wants_visible() -> bool:
	return model.visible_for(_scheme(), _touch_device, _seen_key)


## Re-reads the situation and redraws when it changed (always when [param force]).
func refresh(force: bool) -> void:
	if _row == null:
		return
	if not wants_visible():
		_row.visible = false
		_context = "\u0000"
		return
	var sid: StringName = SceneRouter.current_id() if SceneRouter != null else &""
	var ctx: String = model.context_for(sid, get_tree().paused, _dialogue_open(), _menu_focus())
	var pct: int = UiThemeBuilder.live_text_pct()
	var look: String = "%s/%s" % [_scheme(), _family()]
	if not force and ctx == _context and sid == _scene and pct == _text_pct and look == _look:
		return
	_context = ctx
	_scene = sid
	_text_pct = pct
	_look = look
	_build(ctx, sid)


## The pad glyph paths on screen now, in order ("" for a position drawn as
## a text cap because its glyph is missing). Empty on a keyboard.
func shown_glyphs() -> PackedStringArray:
	var out := PackedStringArray()
	if _row == null or not _row.visible:
		return out
	for item: Node in _row.get_children():
		if item.is_queued_for_deletion():
			continue
		for c: Node in item.get_children():
			if c.has_meta(&"pad_glyph"):
				out.append(str(c.get_meta(&"pad_glyph")))
	return out


## The hint texts on screen now, in order (for tests and evidence).
func shown_texts() -> PackedStringArray:
	var out := PackedStringArray()
	if _row == null or not _row.visible:
		return out
	for item: Node in _row.get_children():
		if item.is_queued_for_deletion():
			continue
		for c: Node in item.get_children():
			if c is Label:
				out.append((c as Label).text)
	return out


func _build(ctx: String, sid: StringName) -> void:
	for c: Node in _row.get_children():
		_row.remove_child(c)
		c.queue_free()
	var pad: bool = _scheme() == InputService.SCHEME_GAMEPAD
	var hints: Array[Dictionary] = model.pad_hints_for(ctx, KeyHintModel.pad_for_action) if pad \
		else model.hints_for(ctx, KeyHintModel.key_for_action)
	if hints.is_empty():
		_row.visible = false
		return
	var word_px: int = UiThemeBuilder.role_size(&"micro", _text_pct)
	var cap_px: int = maxi(UiThemeBuilder.MIN_FONT_SIZE, word_px - 1)
	var font: Font = _root.get_theme_font(&"font", &"Label")
	if font == null:
		font = ThemeDB.fallback_font
	var place: Dictionary = model.placement(sid)
	var vp: Vector2 = _root.get_viewport_rect().size
	var max_w: float = vp.x - float(place["side_px"]) * 2.0
	var widths := PackedFloat32Array()
	var items: Array[HBoxContainer] = []
	for h: Dictionary in hints:
		var item := HBoxContainer.new()
		item.mouse_filter = Control.MOUSE_FILTER_IGNORE
		item.add_theme_constant_override(&"separation", 2)
		var w: float = 0.0
		if pad:
			w += _add_pad_caps(item, h["pad"], cap_px, font)
		else:
			for k: String in h["keys"]:
				item.add_child(KeyCap.make(k, cap_px, UiPalette.BONE))
				w += KeyCap.cap_size(k, cap_px, font).x + 2.0
		var label := Label.new()
		label.text = tr(str(h["text"]))
		label.mouse_filter = Control.MOUSE_FILTER_IGNORE
		label.add_theme_font_size_override(&"font_size", word_px)
		label.add_theme_color_override(&"font_color", UiPalette.BONE)
		label.add_theme_color_override(&"font_outline_color", UiPalette.INK)
		label.add_theme_constant_override(&"outline_size", 2)
		label.size_flags_vertical = Control.SIZE_SHRINK_CENTER
		item.add_child(label)
		w += font.get_string_size(label.text, HORIZONTAL_ALIGNMENT_LEFT, -1, word_px).x + 2.0
		widths.append(w)
		items.append(item)
	var n: int = KeyHintModel.fit_count(widths, float(model.gap_px()), max_w)
	for i: int in items.size():
		if i < n:
			_row.add_child(items[i])
		else:
			items[i].free()
	_row.visible = n > 0
	_row.modulate = Color(1, 1, 1, model.alpha())
	_place(place, word_px)


# Adds one glyph per pad position to [param item] (a text cap when the
# glyph file is missing) and returns the width they take.
func _add_pad_caps(item: HBoxContainer, positions: Array, cap_px: int, font: Font) -> float:
	var w: float = 0.0
	var family: StringName = _family()
	for pos: Variant in positions:
		var cap: Dictionary = KeyHintModel.pad_cap(str(pos), family)
		var tex: Texture2D = InputPrompts.texture(str(cap["glyph"]))
		if tex == null:
			var text_cap: KeyCap = KeyCap.make(str(cap["label"]), cap_px, UiPalette.BONE)
			text_cap.set_meta(&"pad_glyph", "")
			item.add_child(text_cap)
			w += KeyCap.cap_size(str(cap["label"]), cap_px, font).x + 2.0
			continue
		var icon := TextureRect.new()
		icon.texture = tex
		icon.stretch_mode = TextureRect.STRETCH_KEEP_CENTERED
		icon.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
		icon.custom_minimum_size = Vector2(tex.get_width(), tex.get_height())
		icon.size_flags_vertical = Control.SIZE_SHRINK_CENTER
		icon.mouse_filter = Control.MOUSE_FILTER_IGNORE
		icon.set_meta(&"pad_glyph", str(cap["glyph"]))
		item.add_child(icon)
		w += float(tex.get_width()) + 2.0
	return w


func _place(place: Dictionary, word_px: int) -> void:
	var h: float = maxf(float(word_px) + 6.0, float(PadGlyphs.GLYPH_PX))
	var bottom: float = -float(place["bottom_px"])
	var side: float = float(place["side_px"])
	match str(place["align"]):
		"left":
			_row.set_anchors_preset(Control.PRESET_BOTTOM_LEFT)
			_row.grow_horizontal = Control.GROW_DIRECTION_END
			_row.alignment = BoxContainer.ALIGNMENT_BEGIN
			_row.offset_left = side
			_row.offset_right = side
		"right":
			_row.set_anchors_preset(Control.PRESET_BOTTOM_RIGHT)
			_row.grow_horizontal = Control.GROW_DIRECTION_BEGIN
			_row.alignment = BoxContainer.ALIGNMENT_END
			_row.offset_left = -side
			_row.offset_right = -side
		_:
			_row.set_anchors_preset(Control.PRESET_CENTER_BOTTOM)
			_row.grow_horizontal = Control.GROW_DIRECTION_BOTH
			_row.alignment = BoxContainer.ALIGNMENT_CENTER
			_row.offset_left = 0.0
			_row.offset_right = 0.0
	_row.grow_vertical = Control.GROW_DIRECTION_BEGIN
	_row.offset_bottom = bottom
	_row.offset_top = bottom - h
	_row.reset_size()


func _scheme() -> StringName:
	var svc: InputService = SceneRouter.input_service if SceneRouter != null else null
	return svc.scheme if svc != null else InputService.SCHEME_KEYBOARD_MOUSE


func _family() -> StringName:
	var svc: InputService = SceneRouter.input_service if SceneRouter != null else null
	return svc.prompt_family() if svc != null else PadGlyphs.XBOX


func _dialogue_open() -> bool:
	for n: Node in get_tree().get_nodes_in_group(DIALOGUE_GROUP):
		if n.has_method(&"is_open") and bool(n.call(&"is_open")):
			return true
	return false


func _menu_focus() -> bool:
	var f: Control = get_viewport().gui_get_focus_owner()
	return f != null and f.is_visible_in_tree()
