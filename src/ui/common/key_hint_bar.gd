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
##
## The look (art bible 7, critic r2): kit keycaps ([KeyCap]) with a clear
## gap before each word, in the theme's own face, on a faint Ink backing
## band so the strip reads over bright scene art. When the hints do not fit
## one row (big Text sizes), the strip first tightens the gaps between
## hints, then wraps onto a second row, and only then drops hints from the
## end ([method plan]).
##
## In combat the full list teaches the first night (and stays while tip
## cards are on); after that the scene's "short_context" shows only the
## essentials, and Cast and Item only while a spell or a belt item is held.

const LAYER: int = 96
## Group the dialogue box joins so the strip can tell a conversation is open.
const DIALOGUE_GROUP: StringName = &"dialogue_view"

## The decisions (context, hints, fit).
## Set while a staged moment owns the screen edges (letterbox bars): the strip hides.
static var cinematic: bool = false

var model: KeyHintModel = KeyHintModel.new()

var _root: Control
## The rows of hints (one, or more when they do not fit one row).
var _row: VBoxContainer
## The faint backing band behind [member _row].
var _band: Control
var _context: String = "\u0000"
var _scene: StringName = &""
var _seen_key: bool = false
var _touch_device: bool = false
var _poll: float = 0.0
var _text_pct: int = 100
var _look: String = ""
var _onboarding: OnboardingModel
## Debug stand-in for the runs_started flag (-1: read the profile).
var _debug_nights: int = -1


func _ready() -> void:
	layer = LAYER
	process_mode = Node.PROCESS_MODE_ALWAYS
	var ui: Dictionary = GameData.db.balance("ui") if GameData.db != null else {}
	var cfg: Variant = ui.get("key_hints", {})
	model = KeyHintModel.new(cfg as Dictionary if cfg is Dictionary else {})
	_touch_device = DisplayServer.is_touchscreen_available() or OS.get_cmdline_user_args().has("--touch")
	if OS.is_debug_build():
		for arg: String in OS.get_cmdline_user_args():
			if arg.begins_with("--hint-nights="):
				_debug_nights = arg.trim_prefix("--hint-nights=").to_int()
	_root = Control.new()
	_root.name = "Root"
	_root.set_anchors_preset(Control.PRESET_FULL_RECT)
	_root.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_root.theme = load(UiShell.THEME_PATH) as Theme
	add_child(_root)
	_band = Control.new()
	_band.name = "Band"
	_band.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_band.draw.connect(_draw_band)
	_root.add_child(_band)
	_row = VBoxContainer.new()
	_row.name = "Row"
	_row.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_row.add_theme_constant_override(&"separation", int(model.cfg.get("row_gap_px", 2)))
	_row.item_rect_changed.connect(_fit_band)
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
	if cinematic:
		return false
	return model.visible_for(_scheme(), _touch_device, _seen_key)


## Re-reads the situation and redraws when it changed (always when [param force]).
func refresh(force: bool) -> void:
	if _row == null:
		return
	if not wants_visible():
		_row.visible = false
		_band.visible = false
		_context = "\u0000"
		return
	var sid: StringName = SceneRouter.current_id() if SceneRouter != null else &""
	var ctx: String = model.context_for(sid, get_tree().paused, _dialogue_open(), _menu_focus(),
		model.wants_full(_nights(), _tips_on()))
	# A focused control inside a node with a "key_hint_context" meta (the
	# Tale book: Turn page, Tell this tale) names its own keys.
	var own: String = _focus_context()
	# [lane:screens] also while paused: a modal card over a paused scene
	# (Gentle Nights offer, reveal cards) names its own keys too; the pause
	# menu sets no meta, so it keeps the paused context.
	if not own.is_empty() and not _dialogue_open():
		ctx = own
	# A scene part in the "key_hint_context" group (the teaching room, whose
	# keys are chalked on its wall) names the strip's keys while nothing is
	# focused.
	if own.is_empty() and not get_tree().paused and not _dialogue_open():
		for n: Node in get_tree().get_nodes_in_group(&"key_hint_context"):
			if n.has_method(&"key_hint_context"):
				ctx = str(n.call(&"key_hint_context"))
				break
	var pct: int = UiThemeBuilder.live_text_pct()
	var held: Dictionary = _held()
	var look: String = "%s/%s/%s/%s" % [_scheme(), _family(), held["spell"], held["item"]]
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
	for item: Node in _items():
		for c: Node in _descendants(item):
			if c.has_meta(&"pad_glyph"):
				out.append(str(c.get_meta(&"pad_glyph")))
	return out


## The hint texts on screen now, in order (for tests and evidence).
func shown_texts() -> PackedStringArray:
	var out := PackedStringArray()
	for item: Node in _items():
		for c: Node in _descendants(item):
			if c is Label:
				out.append((c as Label).text)
	return out


## How many rows the strip uses now (0 when hidden).
func shown_rows() -> int:
	if _row == null or not _row.visible:
		return 0
	var n: int = 0
	for line: Node in _row.get_children():
		if not line.is_queued_for_deletion():
			n += 1
	return n


## How [param widths] (one per hint, px) fit [param max_w]: the gap to use
## and how many hints go on each row. Tries one row at [param gap], then at
## [param tight_gap], then two rows (and so on up to [param max_rows]) at
## each gap, splitting so the rows are as even as possible; when nothing
## fits, fills [param max_rows] rows at the tight gap and drops the rest
## from the end. Returns {"gap": float, "rows": PackedInt32Array}.
static func plan(widths: PackedFloat32Array, gap: float, tight_gap: float, max_w: float, max_rows: int = 2) -> Dictionary:
	var n: int = widths.size()
	for rows: int in range(1, maxi(max_rows, 1) + 1):
		for g: float in [gap, minf(tight_gap, gap)]:
			var split: PackedInt32Array = _even_split(widths, g, max_w, rows)
			if not split.is_empty():
				return {"gap": g, "rows": split}
	# Nothing fits: fill the rows greedily at the tight gap, drop the rest.
	var g2: float = minf(tight_gap, gap)
	var out := PackedInt32Array()
	var i: int = 0
	while i < n and out.size() < maxi(max_rows, 1):
		var rest := widths.slice(i)
		var k: int = KeyHintModel.fit_count(rest, g2, max_w)
		if k == 0:
			break
		out.append(k)
		i += k
	return {"gap": g2, "rows": out}


## Width of hints [param from] to [param to] (exclusive) set [param gap] apart.
static func row_width(widths: PackedFloat32Array, from: int, to: int, gap: float) -> float:
	var w: float = 0.0
	for i: int in range(from, to):
		w += widths[i] + (gap if i > from else 0.0)
	return w


# The most even split of every hint into [param rows] rows that each fit
# [param max_w] (fewest px in the widest row), or empty when none fits.
static func _even_split(widths: PackedFloat32Array, gap: float, max_w: float, rows: int) -> PackedInt32Array:
	var n: int = widths.size()
	if n == 0:
		return PackedInt32Array([0]) if rows == 1 else PackedInt32Array()
	if rows == 1:
		return PackedInt32Array([n]) if row_width(widths, 0, n, gap) <= max_w else PackedInt32Array()
	if rows > n:
		return PackedInt32Array()
	var best := PackedInt32Array()
	var best_w: float = INF
	for k: int in range(1, n - rows + 2):
		var first: float = row_width(widths, 0, k, gap)
		if first > max_w:
			break
		var rest: PackedInt32Array = _even_split(widths.slice(k), gap, max_w, rows - 1)
		if rest.is_empty():
			continue
		var widest: float = first
		var at: int = k
		for c: int in rest:
			widest = maxf(widest, row_width(widths, at, at + c, gap))
			at += c
		if widest < best_w:
			best_w = widest
			best = PackedInt32Array([k])
			best.append_array(rest)
	return best


func _items() -> Array[Node]:
	var out: Array[Node] = []
	if _row == null or not _row.visible:
		return out
	for line: Node in _row.get_children():
		if line.is_queued_for_deletion():
			continue
		for item: Node in line.get_children():
			if not item.is_queued_for_deletion():
				out.append(item)
	return out


static func _descendants(node: Node) -> Array[Node]:
	var out: Array[Node] = []
	for c: Node in node.get_children():
		out.append(c)
		out.append_array(_descendants(c))
	return out


func _build(ctx: String, sid: StringName) -> void:
	for c: Node in _row.get_children():
		_row.remove_child(c)
		c.queue_free()
	var pad: bool = _scheme() == InputService.SCHEME_GAMEPAD
	var held: Dictionary = _held()
	var hints: Array[Dictionary] = model.pad_hints_for(ctx, KeyHintModel.pad_for_action, held) if pad \
		else model.hints_for(ctx, KeyHintModel.key_for_action, held)
	if hints.is_empty():
		_row.visible = false
		_band.visible = false
		return
	var style: StringName = UiFonts.live_style()
	var word_px: int = UiThemeBuilder.role_size(&"micro", _text_pct)
	# The strip is set in the theme's own face (Jersey), like the rest of the
	# UI. The combat strip stays one row by listing fewer hints once the
	# player knows the basics (KeyHintModel.wants_full), not by a narrower face.
	var font: Font = _root.get_theme_font(&"font", &"Label")
	if font == null:
		font = ThemeDB.fallback_font
	# Key names one step under the words; a pixel font snaps to its own size.
	var cap_px: int = UiFonts.crisp_size(font, maxi(UiThemeBuilder.MIN_FONT_SIZE, word_px - 1))
	var cap_gap: int = int(model.cfg.get("cap_gap_px", 3))
	var pixel: bool = UiFonts.is_pixel(&"micro", style)
	var place: Dictionary = model.placement(sid)
	var vp: Vector2 = _root.get_viewport_rect().size
	var max_w: float = vp.x - float(place["side_px"]) * 2.0
	var widths := PackedFloat32Array()
	var items: Array[HBoxContainer] = []
	for h: Dictionary in hints:
		var item := HBoxContainer.new()
		item.mouse_filter = Control.MOUSE_FILTER_IGNORE
		item.add_theme_constant_override(&"separation", cap_gap)
		var keys := HBoxContainer.new()
		keys.mouse_filter = Control.MOUSE_FILTER_IGNORE
		keys.add_theme_constant_override(&"separation", 1)
		keys.size_flags_vertical = Control.SIZE_SHRINK_CENTER
		item.add_child(keys)
		var w: float = 0.0
		if pad:
			w += _add_pad_caps(keys, h["pad"], cap_px, font)
		else:
			for k: String in h["keys"]:
				keys.add_child(KeyCap.make(k, cap_px, UiPalette.BONE))
				w += KeyCap.cap_size(k, cap_px, font).x + 1.0
		w = maxf(w - 1.0, 0.0) + float(cap_gap)
		var label := Label.new()
		label.text = tr(str(h["text"]))
		label.mouse_filter = Control.MOUSE_FILTER_IGNORE
		label.add_theme_font_size_override(&"font_size", word_px)
		label.add_theme_color_override(&"font_color", Color.from_string(str(place.get("label_colour", model.cfg.get("label_colour", ""))), UiPalette.BONE))  # [lane:combat] art round 6: Candle words on the dark plate (art bible 7)
		# The smooth font keeps its thin Ink outline; a pixel font sits on the
		# band without one (an engine outline on a pixel font is drawn off-grid).
		label.add_theme_color_override(&"font_outline_color", UiPalette.INK)
		label.add_theme_constant_override(&"outline_size", 0 if pixel else 2)
		label.size_flags_vertical = Control.SIZE_SHRINK_CENTER
		item.add_child(label)
		w += ceilf(font.get_string_size(label.text, HORIZONTAL_ALIGNMENT_LEFT, -1, word_px).x)
		widths.append(w)
		items.append(item)
	var tight: float = float(model.cfg.get("tight_gap_px", 4))
	var max_rows: int = int(place.get("max_rows", model.cfg.get("max_rows", 2)))  # [lane:combat] fights keep one row in the bottom band
	var fit: Dictionary = plan(widths, float(model.gap_px()), tight, max_w, max_rows)
	# Art round 3 ([lane:combat]): a strip that cannot show every hint drops
	# the scene's least used ones first (drop_first), not whatever is last.
	var keep: PackedInt32Array = KeyHintBar.keep_by_priority(widths, _hint_texts(hints), _drop_first(sid), float(model.gap_px()), tight, max_w, max_rows)
	if keep.size() < items.size():
		var kept_items: Array[HBoxContainer] = []
		var kept_w := PackedFloat32Array()
		for i: int in items.size():
			if keep.has(i):
				kept_items.append(items[i])
				kept_w.append(widths[i])
			else:
				items[i].free()
		items = kept_items
		widths = kept_w
		fit = plan(widths, float(model.gap_px()), tight, max_w, max_rows)
	var rows: PackedInt32Array = fit["rows"]
	var at: int = 0
	for count: int in rows:
		var line := HBoxContainer.new()
		line.mouse_filter = Control.MOUSE_FILTER_IGNORE
		line.add_theme_constant_override(&"separation", int(fit["gap"]))
		_row.add_child(line)
		for i: int in range(at, at + count):
			line.add_child(items[i])
		at += count
	for i: int in range(at, items.size()):
		items[i].free()
	_row.visible = at > 0
	_band.visible = _row.visible
	_row.modulate = Color(1, 1, 1, clampf(float(place.get("alpha", model.alpha())), 0.0, 1.0))  # [lane:combat] art round 6: a scene may show the strip at full strength
	_place(place)


## Art round 3 ([lane:combat]): which hints to keep (indices, in order)
## when [param widths] do not all fit [param max_rows] rows of
## [param max_w]: hints whose text is in [param drop_first] go first, in
## that order, until the rest fit; if they still do not, [method plan]
## drops from the end as before. Every hint is kept when all fit.
static func keep_by_priority(widths: PackedFloat32Array, texts: PackedStringArray, drop_first: PackedStringArray, gap: float, tight_gap: float, max_w: float, max_rows: int) -> PackedInt32Array:
	var keep := PackedInt32Array()
	for i: int in widths.size():
		keep.append(i)
	for name: String in drop_first:
		if _fits_all(widths, keep, gap, tight_gap, max_w, max_rows):
			break
		var at: int = texts.find(name)
		if at >= 0 and keep.has(at):
			keep.remove_at(keep.find(at))
	return keep


static func _fits_all(widths: PackedFloat32Array, keep: PackedInt32Array, gap: float, tight_gap: float, max_w: float, max_rows: int) -> bool:
	var w := PackedFloat32Array()
	for i: int in keep:
		w.append(widths[i])
	var fit: Dictionary = plan(w, gap, tight_gap, max_w, max_rows)
	var n: int = 0
	for c: int in (fit["rows"] as PackedInt32Array):
		n += c
	return n == w.size()


func _hint_texts(hints: Array[Dictionary]) -> PackedStringArray:
	var out := PackedStringArray()
	for h: Dictionary in hints:
		out.append(str(h.get("text", "")))
	return out


func _drop_first(sid: StringName) -> PackedStringArray:
	var scenes: Variant = model.cfg.get("scenes", {})
	var sc: Variant = (scenes as Dictionary).get(String(sid), {}) if scenes is Dictionary else {}
	var list: Variant = (sc as Dictionary).get("drop_first", []) if sc is Dictionary else []
	var out := PackedStringArray()
	if list is Array:
		for v: Variant in list:
			out.append(str(v))
	return out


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
			w += KeyCap.cap_size(str(cap["label"]), cap_px, font).x + 1.0
			continue
		# Art round 3 ([lane:combat]): pad glyphs grow with the Text size.
		var gk: int = DiceTrayHud.icon_scale(_text_pct)
		var icon := TextureRect.new()
		icon.texture = tex
		icon.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		icon.stretch_mode = TextureRect.STRETCH_SCALE
		icon.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
		icon.custom_minimum_size = Vector2(tex.get_width(), tex.get_height()) * gk
		icon.size_flags_vertical = Control.SIZE_SHRINK_CENTER
		icon.mouse_filter = Control.MOUSE_FILTER_IGNORE
		icon.set_meta(&"pad_glyph", str(cap["glyph"]))
		item.add_child(icon)
		w += float(tex.get_width() * gk) + 1.0
	return w


func _place(place: Dictionary) -> void:
	var bottom: float = -float(place["bottom_px"])
	var side: float = float(place["side_px"])
	var align: BoxContainer.AlignmentMode = BoxContainer.ALIGNMENT_CENTER
	match str(place["align"]):
		"left":
			_row.set_anchors_preset(Control.PRESET_BOTTOM_LEFT)
			_row.grow_horizontal = Control.GROW_DIRECTION_END
			align = BoxContainer.ALIGNMENT_BEGIN
			_row.offset_left = side
			_row.offset_right = side
		"right":
			_row.set_anchors_preset(Control.PRESET_BOTTOM_RIGHT)
			_row.grow_horizontal = Control.GROW_DIRECTION_BEGIN
			align = BoxContainer.ALIGNMENT_END
			_row.offset_left = -side
			_row.offset_right = -side
		_:
			_row.set_anchors_preset(Control.PRESET_CENTER_BOTTOM)
			_row.grow_horizontal = Control.GROW_DIRECTION_BOTH
			_row.offset_left = 0.0
			_row.offset_right = 0.0
	for line: Node in _row.get_children():
		(line as HBoxContainer).alignment = align
	var h: float = maxf(_row.get_combined_minimum_size().y, float(PadGlyphs.GLYPH_PX))
	_row.grow_vertical = Control.GROW_DIRECTION_BEGIN
	_row.offset_bottom = bottom
	_row.offset_top = bottom - h
	_row.reset_size()
	# A scene may want a more solid plate (the map: busy room art and lane
	# marks behind the strip; screens round 3).  # [lane:screens]
	_band_alpha = float(place.get("band_alpha", model.cfg.get("band_alpha", 0.45)))
	_fit_band()


## The band's opacity for the scene on screen (balance.ui.key_hints
## band_alpha, or the scene's own).  # [lane:screens]
var _band_alpha: float = 0.7


# Keeps the backing band round the rows, on whole pixels.
func _fit_band() -> void:
	if _band == null or _row == null:
		return
	var pad: Variant = model.cfg.get("band_pad_px", [4, 2])
	var px := Vector2(4, 2)
	if pad is Array and (pad as Array).size() >= 2:
		px = Vector2(float(pad[0]), float(pad[1]))
	var r := Rect2(_row.position - px, _row.size + px * 2.0)
	_band.position = r.position.round()
	_band.size = r.size.round()
	_band.queue_redraw()


# The band: Ink at ui.key_hints.band_alpha, its corners cut by a pixel like
# every kit rectangle.
func _draw_band() -> void:
	var a: float = clampf(_band_alpha, 0.0, 1.0)  # [lane:screens] per scene (placement)
	var c := Color(Color.from_string(str(model.cfg.get("band_colour", "#0E0A12")), UiPalette.INK), a)  # [lane:combat] a Soot plate (art round 3)
	var s: Vector2 = _band.size
	if s.x < 3.0 or s.y < 3.0:
		return
	_band.draw_rect(Rect2(1, 0, s.x - 2, 1), c)
	_band.draw_rect(Rect2(0, 1, s.x, s.y - 2), c)
	_band.draw_rect(Rect2(1, s.y - 1, s.x - 2, 1), c)


func _scheme() -> StringName:
	var svc: InputService = SceneRouter.input_service if SceneRouter != null else null
	return svc.scheme if svc != null else InputService.SCHEME_KEYBOARD_MOUSE


func _family() -> StringName:
	var svc: InputService = SceneRouter.input_service if SceneRouter != null else null
	return svc.prompt_family() if svc != null else PadGlyphs.XBOX


# What the hero holds now, for hints with a "when": a spell in the slot, a
# consumable on the belt. Outside a run nothing is held.
func _held() -> Dictionary:
	var run: RunData = RunState.data if RunState != null and RunState.has_run() else null
	var item: bool = false
	if run != null:
		# Belt slots are a fixed length: an empty slot is null.
		for slot: Variant in run.consumables:
			if slot != null and str(slot) != "":
				item = true
				break
	return {"spell": run != null and not run.spell_id.is_empty(), "item": item}


# Nights begun (the runs_started flag). Evidence: -- --hint-nights=<n> stands
# in for it on debug-route screenshots.
func _nights() -> int:
	if _debug_nights >= 0:
		return _debug_nights
	return int(Profile.data.get_flag("runs_started", 0))


# True while first-night tip cards may show (the Tips setting and the
# onboarding window), which keeps the full hint list. Evidence: -- --no-tips
# switches tips off on debug-route screenshots, as it does for TipOverlay.
func _tips_on() -> bool:
	if OS.is_debug_build() and OS.get_cmdline_user_args().has("--no-tips"):
		return false
	if _onboarding == null:
		var db: GameDb = GameData.db
		var cfg: Dictionary = db.balance("onboarding") if db != null and db.balance_sections().has("onboarding") else {}
		_onboarding = OnboardingModel.new(cfg, Profile.data.onboarding)
	_onboarding.record = Profile.data.onboarding
	return _onboarding.active(bool(Profile.data.effective_settings().get("tips", true)), _nights())


func _dialogue_open() -> bool:
	for n: Node in get_tree().get_nodes_in_group(DIALOGUE_GROUP):
		if n.has_method(&"is_open") and bool(n.call(&"is_open")):
			return true
	return false


## The "key_hint_context" meta of the focused control or its nearest
## ancestor that has one ("" when none), for screens whose keys differ from
## the scene's focus_context.
func _focus_context() -> String:
	var n: Node = get_viewport().gui_get_focus_owner()
	while n != null:
		if n.has_meta(&"key_hint_context"):
			return str(n.get_meta(&"key_hint_context"))
		n = n.get_parent()
	return ""


func _menu_focus() -> bool:
	var f: Control = get_viewport().gui_get_focus_owner()
	return f != null and f.is_visible_in_tree()
