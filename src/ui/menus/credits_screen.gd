class_name CreditsScreen
extends Control
## The Credits screen, opened from the title menu: the game's name, who made
## it and what it was made with, scrolling slowly up over the dimmed title
## painting. The words live in data/balance/credits.json ([method entries]
## flattens them); a missing or broken file falls back to the game's name.
##
## Input: hold confirm, down or a touch to scroll faster; Esc, gamepad B,
## the corner close button and the phone's back gesture leave; it also
## closes by itself a moment after the last line. Reduced motion shows the
## credits as a still page that the same keys scroll.
## [codeblock]
## var c := CreditsScreen.new()
## overlay.add_child(c)
## await c.closed
## [/codeblock]

## The player left the screen.
signal closed

const THEME: Theme = preload("res://assets/ui/theme.tres")
const DATA_PATH: String = "res://data/balance/credits.json"
## Entry kinds.
const TITLE: StringName = &"title"
const HEADING: StringName = &"heading"
const LEAD: StringName = &"lead"
const BODY: StringName = &"body"
const SMALL: StringName = &"small"
const GAP: StringName = &"gap"

## Scroll speed in px per second, and its multiple while a key is held.
var scroll_px_s: float = 14.0
var fast_scale: float = 5.0
## How dark the painting goes behind the words.
var dim_alpha: float = 0.8
## Seconds the last line stays before the screen closes itself.
var end_hold_s: float = 2.0

var _list: VBoxContainer
var _clip: Control
var _y: float = 0.0
var _end_t: float = 0.0
var _closing: bool = false
var _reduced: bool = false
var _touch_held: bool = false


## The credits as a flat list of [code]{"kind": StringName, "text": String}[/code]
## from the "credits" section [param cfg] (data/balance/credits.json): each
## section's heading, its lines in its style, and a gap between sections.
## Anything that is not text is skipped.
static func entries(cfg: Dictionary) -> Array[Dictionary]:
	var out: Array[Dictionary] = []
	var sections: Variant = cfg.get("sections", [])
	if not (sections is Array):
		return out
	for s: Variant in (sections as Array):
		if not (s is Dictionary):
			continue
		var sec: Dictionary = s
		var style: StringName = StringName(str(sec.get("style", BODY)))
		if style not in [TITLE, LEAD, BODY, SMALL]:
			style = BODY
		var rows: Array[Dictionary] = []
		var heading: String = str(sec.get("heading", "")).strip_edges()
		if not heading.is_empty():
			rows.append({"kind": HEADING, "text": heading})
		var lines: Variant = sec.get("lines", [])
		if lines is Array:
			for l: Variant in (lines as Array):
				if l is String and not (l as String).strip_edges().is_empty():
					rows.append({"kind": style, "text": (l as String).strip_edges()})
		if rows.is_empty():
			continue
		if not out.is_empty():
			out.append({"kind": GAP, "text": ""})
		out.append_array(rows)
	return out


## The "credits" section of data/balance/credits.json, or a one-line
## fallback when the file is missing or not valid JSON.
static func load_cfg(path: String = DATA_PATH) -> Dictionary:
	var fallback: Dictionary = {"sections": [{"style": "title", "lines": ["Last Orders"]}]}
	if not FileAccess.file_exists(path):
		return fallback
	var parsed: Variant = JSON.parse_string(FileAccess.get_file_as_string(path))
	if parsed is Dictionary and (parsed as Dictionary).get("credits") is Dictionary:
		return (parsed as Dictionary)["credits"]
	return fallback


func _ready() -> void:
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	process_mode = Node.PROCESS_MODE_ALWAYS
	theme = THEME
	mouse_filter = Control.MOUSE_FILTER_STOP
	var title_cfg: Variant = GameData.db.balance_value("ui", "title.credits", {}) if GameData.db != null else {}
	var c: Dictionary = title_cfg if title_cfg is Dictionary else {}
	scroll_px_s = maxf(1.0, float(c.get("scroll_px_s", scroll_px_s)))
	fast_scale = maxf(1.0, float(c.get("fast_scale", fast_scale)))
	dim_alpha = clampf(float(c.get("dim_alpha", dim_alpha)), 0.0, 1.0)
	end_hold_s = maxf(0.0, float(c.get("end_hold_s", end_hold_s)))
	var settings: Dictionary = Profile.data.effective_settings() if Profile.data != null else {}
	_reduced = AccessibilityApplier.motion_reduced(settings)
	_build(entries(load_cfg()))
	ModalCloser.attach(self, _clip, _close)


func _build(rows: Array[Dictionary]) -> void:
	var dim := ColorRect.new()
	dim.color = Color(UiPalette.INK, dim_alpha)
	dim.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	dim.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(dim)
	_clip = Control.new()
	_clip.clip_contents = true
	_clip.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_clip.offset_top = 10.0
	_clip.offset_bottom = -22.0
	_clip.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(_clip)
	_list = VBoxContainer.new()
	_list.add_theme_constant_override(&"separation", 2)
	_list.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_clip.add_child(_list)
	for r: Dictionary in rows:
		_list.add_child(_row(r["kind"], str(r["text"])))
	var hint := Label.new()
	hint.theme_type_variation = &"LabelMicro"
	hint.text = tr("Hold to scroll faster")
	hint.add_theme_color_override(&"font_color", UiPalette.PEWTER)
	hint.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	hint.set_anchors_and_offsets_preset(Control.PRESET_BOTTOM_WIDE)
	hint.offset_top = -18.0
	hint.offset_bottom = -4.0
	hint.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(hint)
	_place.call_deferred()


func _row(kind: StringName, text: String) -> Control:
	if kind == GAP:
		var gap := Control.new()
		gap.custom_minimum_size.y = 14
		return gap
	var l := Label.new()
	l.text = tr(text)
	l.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	l.mouse_filter = Control.MOUSE_FILTER_IGNORE
	match kind:
		TITLE:
			l.theme_type_variation = &"LabelTitle"
			l.add_theme_color_override(&"font_color", UiPalette.HEARTH_5)
		HEADING:
			l.theme_type_variation = &"LabelHeading"
			l.add_theme_color_override(&"font_color", UiPalette.HONEY)
		LEAD:
			l.theme_type_variation = &"LabelHud"
			l.add_theme_color_override(&"font_color", UiPalette.STRAW)
		SMALL:
			l.theme_type_variation = &"LabelMicro"
			l.add_theme_color_override(&"font_color", UiPalette.BONE)
		_:
			l.theme_type_variation = &"LabelHud"
			l.add_theme_color_override(&"font_color", UiPalette.CANDLE)
	return l


# The list spans the screen's width and starts just below the view (or at
# its top as a still page under reduced motion).
func _place() -> void:
	_list.position.x = 40.0
	_list.size = Vector2(_clip.size.x - 80.0, _list.get_combined_minimum_size().y)
	_y = 8.0 if _reduced else _clip.size.y - 40.0
	_list.position.y = floorf(_y)


func _process(delta: float) -> void:
	if _closing or _list == null:
		return
	var held: bool = _touch_held or Input.is_action_pressed(&"ui_accept") or Input.is_action_pressed(&"ui_down")
	var back: bool = Input.is_action_pressed(&"ui_up")
	var speed: float = 0.0 if _reduced else scroll_px_s
	if held:
		speed = scroll_px_s * fast_scale
	elif back:
		speed = -scroll_px_s * fast_scale
	var last_y: float = minf(_clip.size.y * 0.5 - _list.size.y, 8.0)
	_y = clampf(_y - speed * delta, last_y, _clip.size.y)
	# Whole pixels only.
	_list.position.y = floorf(_y)
	if _y <= last_y and not _reduced:
		_end_t += delta
		if _end_t >= end_hold_s:
			_close()
	else:
		_end_t = 0.0


func _gui_input(event: InputEvent) -> void:
	if event is InputEventScreenTouch:
		_touch_held = (event as InputEventScreenTouch).pressed
	elif event is InputEventMouseButton and (event as InputEventMouseButton).button_index == MOUSE_BUTTON_LEFT:
		_touch_held = (event as InputEventMouseButton).pressed


## How far the credits have scrolled, 0 (start) to 1 (the last line is up).
func progress() -> float:
	if _list == null or _clip == null:
		return 0.0
	var first: float = _clip.size.y - 40.0
	var last_y: float = minf(_clip.size.y * 0.5 - _list.size.y, 8.0)
	return clampf((first - _y) / maxf(first - last_y, 1.0), 0.0, 1.0)


## Jumps to [param share] of the scroll (0 to 1); evidence shots.
func seek(share: float) -> void:
	var first: float = _clip.size.y - 40.0
	var last_y: float = minf(_clip.size.y * 0.5 - _list.size.y, 8.0)
	_y = lerpf(first, last_y, clampf(share, 0.0, 1.0))
	_list.position.y = floorf(_y)


func _close() -> void:
	if _closing:
		return
	_closing = true
	AudioDirector.play_sfx(&"ui_back")
	closed.emit()
	queue_free()
