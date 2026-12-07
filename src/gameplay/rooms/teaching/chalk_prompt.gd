class_name ChalkPrompt
extends Node2D
## One chalked prompt on the teaching room's wall (hud-and-menus.md rule
## 16a): a chalk tick box, the key or pad glyph the player really has bound,
## and a word. Everything is drawn as chalk on stone: Bone (N7) strokes,
## broken by a fixed grain so they read as rubbed on rather than printed,
## no underlines, no UI plates. A key is its name inside a chalk-drawn
## frame; the d-pad is a large chalk cross with the pressed arm filled; the
## other pad buttons keep their glyph. When the player does the thing,
## [method set_done] ticks the box in Lichen with a small flourish and the
## chalk dims. The origin is the centre of the mark.
##
## A step is a key hint entry from balance.onboarding.teaching.steps:
## {"id", "actions", "pad", "prefer", "text"}. Text follows the Text size
## setting; the flourish is dropped under Reduce motion.
## [codeblock]
## var mark := ChalkPrompt.new()
## mark.setup(step, cfg.get("chalk", {}))
## wall.add_child(mark)
## mark.set_done(true)
## [/codeblock]

## Box side in px.
const BOX: int = 9
const GAP: int = 4
## Space between two glyphs.
const GLYPH_GAP: int = 2
## Side of the chalk d-pad in px when the config does not say (chalk.dpad_px).
const DPAD_PX: int = 19
## Share of chalk pixels the grain rubs thin when the config does not say (chalk.grain).
const GRAIN: float = 0.2

## The grain: a fixed per-pixel hash in the mark's own space thins a share
## of the drawn pixels, so every stroke breaks the same way each frame.
const GRAIN_SHADER: String = """
shader_type canvas_item;
uniform float grain = 0.2;
uniform float rub = 0.35;
varying vec2 local_px;
void vertex() { local_px = VERTEX; }
float h(vec2 p) { return fract(sin(dot(floor(p), vec2(12.9898, 78.233))) * 43758.5453); }
void fragment() {
	float k = h(local_px);
	if (k < grain) { COLOR.a *= rub; }
	else if (k < grain * 1.8) { COLOR.rgb *= 0.86; }
}
"""

## The step id this prompt teaches.
var step_id: String = ""
## True once ticked.
var done: bool = false

var _step: Dictionary = {}
var _cfg: Dictionary = {}
## Drawn glyphs in order: {"kind": "key"|"dpad"|"icon", "x", "w", "h", and
## "text" (key), "dir" (d-pad: "up", "down", "left", "right" or ""), "node" (icon)}.
var _glyphs: Array[Dictionary] = []
var _icons: Array[TextureRect] = []
var _width: float = 0.0
var _height: float = 0.0
var _caps_w: float = 0.0
var _text_w: float = 0.0
var _tick_k: float = 0.0
var _pop: float = 0.0
var _hold: float = 0.0
var _font: Font
var _px: int = 10
var _cap_px: int = 8

static var _grain_material: ShaderMaterial


## Builds the prompt for [param step] with the look in [param chalk_cfg]
## ("alpha", "done_alpha", "tick_s", "pop_s", "pop_px", "grain", "dpad_px").
func setup(step: Dictionary, chalk_cfg: Dictionary = {}) -> void:
	_step = step
	_cfg = chalk_cfg
	step_id = str(step.get("id", ""))
	if is_inside_tree():
		rebuild()


func _ready() -> void:
	texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	material = grain_material(float(_cfg.get("grain", GRAIN)))
	Bus.input_scheme_changed.connect(_on_scheme_changed)
	Bus.settings_changed.connect(_on_settings_changed)
	rebuild()


## The shared grain material (one per grain amount is enough: the lesson uses one).
static func grain_material(grain: float) -> ShaderMaterial:
	if _grain_material == null:
		var sh := Shader.new()
		sh.code = GRAIN_SHADER
		_grain_material = ShaderMaterial.new()
		_grain_material.shader = sh
	_grain_material.set_shader_parameter(&"grain", clampf(grain, 0.0, 0.45))
	return _grain_material


## Redraws the glyphs for the device in the player's hands now.
func rebuild() -> void:
	for c: TextureRect in _icons:
		c.queue_free()
	_icons.clear()
	_glyphs.clear()
	_font = UiFonts.font_for(&"hud")
	_px = UiFonts.crisp_size(_font, UiThemeBuilder.live_role_size(&"hud"))
	_cap_px = UiFonts.crisp_size(_font, UiThemeBuilder.live_role_size(&"micro"))
	var svc: InputService = SceneRouter.input_service if SceneRouter != null else null
	var scheme: StringName = svc.scheme if svc != null else InputService.SCHEME_KEYBOARD_MOUSE
	var family: StringName = svc.prompt_family() if svc != null else PadGlyphs.XBOX
	var model := KeyHintModel.new({"contexts": {"wall": [_step]}})
	var x: float = 0.0
	if scheme == InputService.SCHEME_GAMEPAD:
		for hint: Dictionary in model.pad_hints_for("wall", KeyHintModel.pad_for_action):
			for pos: Variant in hint["pad"]:
				x = _add_pad(str(pos), family, x)
	elif scheme != InputService.SCHEME_TOUCH:
		for hint: Dictionary in model.hints_for("wall", KeyHintModel.key_for_action):
			for k: Variant in hint["keys"]:
				x = _add_key(str(k), x)
	_caps_w = maxf(x - float(GLYPH_GAP), 0.0)
	_text_w = ceilf(_font.get_string_size(text(), HORIZONTAL_ALIGNMENT_LEFT, -1, _px).x)
	_width = _box_w() + (_caps_w + GAP if _caps_w > 0.0 else 0.0) + _text_w
	_height = maxf(float(BOX), roundf(UiFonts.font_cap(_font, _px)) + 2.0)
	for g: Dictionary in _glyphs:
		_height = maxf(_height, float(g["h"]))
	var left: float = -floorf(_width * 0.5) + _box_w()
	for g: Dictionary in _glyphs:
		if g["kind"] == "icon":
			var icon: TextureRect = g["node"]
			icon.position = Vector2(left + float(g["x"]), -floorf(icon.size.y * 0.5))
	_tint()
	queue_redraw()


# The tick box and its gap; a step with "box": false (the skip mark) has none.
func _box_w() -> float:
	return float(BOX + GAP) if bool(_step.get("box", true)) else 0.0


func _add_key(key: String, x: float) -> float:
	var s: Vector2 = KeyCap.cap_size(key, _cap_px, _font)
	_glyphs.append({"kind": "key", "text": key, "x": x, "w": s.x, "h": s.y})
	return x + s.x + float(GLYPH_GAP)


func _add_pad(pos: String, family: StringName, x: float) -> float:
	var cap: Dictionary = KeyHintModel.pad_cap(pos, family)
	var path: String = str(cap["glyph"])
	if pos.begins_with("dpad"):
		# The d-pad glyph is a small dark cross; on the wall it is chalked big.
		var side: float = float(int(_cfg.get("dpad_px", DPAD_PX)))
		_glyphs.append({"kind": "dpad", "dir": pos.trim_prefix("dpad").trim_prefix("_"), "x": x, "w": side, "h": side, "path": path})
		return x + side + float(GLYPH_GAP)
	var tex: Texture2D = InputPrompts.texture(path)
	if tex == null:
		return _add_key(str(cap["label"]), x)
	var icon := TextureRect.new()
	icon.texture = tex
	icon.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	icon.mouse_filter = Control.MOUSE_FILTER_IGNORE
	icon.size = tex.get_size()
	add_child(icon)
	_icons.append(icon)
	_glyphs.append({"kind": "icon", "node": icon, "x": x, "w": icon.size.x, "h": icon.size.y})
	return x + icon.size.x + float(GLYPH_GAP)


## The word on the wall.
func text() -> String:
	return tr(str(_step.get("text", "")))


## The mark's size in px (for placing and for tests).
func mark_size() -> Vector2:
	return Vector2(_width, _height + 4.0)


## The key names or pad glyph paths drawn now, in order.
func shown_glyphs() -> PackedStringArray:
	var out := PackedStringArray()
	for g: Dictionary in _glyphs:
		match str(g["kind"]):
			"key":
				out.append(str(g["text"]))
			"dpad":
				out.append(str(g["path"]))
			_:
				out.append((g["node"] as TextureRect).texture.resource_path)
	return out


## The drawn size of glyph [param i] (tests: the d-pad is chalked larger than its icon).
func glyph_size(i: int) -> Vector2:
	if i < 0 or i >= _glyphs.size():
		return Vector2.ZERO
	return Vector2(float(_glyphs[i]["w"]), float(_glyphs[i]["h"]))


## Ticks the prompt. [param animated] draws the tick stroke by stroke with a
## small pop and chalk dust; false (and Reduce motion) lands it at once.
func set_done(animated: bool = true) -> void:
	if done:
		return
	done = true
	var calm: bool = not animated or AccessibilityApplier.motion_reduced(UiThemeBuilder.live_settings())
	_tick_k = 1.0 if calm else 0.0
	_pop = 0.0 if calm else 1.0
	_hold = 0.0 if calm else float(_cfg.get("done_hold_s", 0.5))
	_tint()
	queue_redraw()


func _process(delta: float) -> void:
	if not done or (_tick_k >= 1.0 and _pop <= 0.0 and _hold <= 0.0):
		return
	_tick_k = minf(1.0, _tick_k + delta / maxf(float(_cfg.get("tick_s", 0.18)), 0.01))
	_pop = maxf(0.0, _pop - delta / maxf(float(_cfg.get("pop_s", 0.3)), 0.01))
	if _tick_k >= 1.0 and _pop <= 0.0:
		_hold = maxf(0.0, _hold - delta)
		_tint()
	queue_redraw()


# Chalk at full strength until ticked (and while the flourish plays), then dimmed.
func _alpha() -> float:
	if done and _pop <= 0.0 and _hold <= 0.0:
		return float(_cfg.get("done_alpha", 0.5))
	return float(_cfg.get("alpha", 0.92))


func _tint() -> void:
	for c: TextureRect in _icons:
		c.modulate = Color(1, 1, 1, 1.0 if _alpha() > 0.8 else 0.6)


func _draw() -> void:
	var a: float = _alpha()
	var chalk := Color(UiPalette.BONE, a)
	var left: float = -floorf(_width * 0.5)
	# The box: four chalk strokes that overshoot their corners a little.
	var b := Vector2(left, -floorf(BOX * 0.5))
	if _box_w() > 0.0:
		draw_rect(Rect2(b + Vector2(0, 0), Vector2(BOX, 1)), chalk)
		draw_rect(Rect2(b + Vector2(-1, BOX - 1), Vector2(BOX + 1, 1)), chalk)
		draw_rect(Rect2(b + Vector2(0, 0), Vector2(1, BOX)), chalk)
		draw_rect(Rect2(b + Vector2(BOX - 1, -1), Vector2(1, BOX + 1)), chalk)
	var gx: float = left + _box_w()
	for g: Dictionary in _glyphs:
		var at := Vector2(gx + float(g["x"]), -floorf(float(g["h"]) * 0.5))
		match str(g["kind"]):
			"key":
				_draw_key(str(g["text"]), Rect2(at, Vector2(float(g["w"]), float(g["h"]))), chalk)
			"dpad":
				_draw_dpad(at, int(g["w"]), str(g["dir"]), chalk)
	# The word, rubbed on: a faint dark ghost under it keeps it legible where
	# a candle lights the wall, then the chalk. No underline.
	var tx: float = left + _box_w() + (_caps_w + GAP if _caps_w > 0.0 else 0.0)
	var cap_h: float = roundf(UiFonts.font_cap(_font, _px))
	var base := Vector2(tx, floorf(cap_h * 0.5))
	draw_string(_font, base + Vector2(1, 1), text(), HORIZONTAL_ALIGNMENT_LEFT, -1, _px, Color(UiPalette.INK, a * 0.45))
	draw_string(_font, base, text(), HORIZONTAL_ALIGNMENT_LEFT, -1, _px, chalk)
	if not done:
		return
	# The tick: a short down stroke, then the long up stroke out of the box.
	var tick := Color(UiPalette.LICHEN, 1.0)
	var pts: Array[Vector2i] = tick_pixels(_tick_k)
	var pop_px: float = roundf(float(_cfg.get("pop_px", 2.0)) * _pop)
	for p: Vector2i in pts:
		draw_rect(Rect2(b + Vector2(p) + Vector2(0, -pop_px), Vector2(2, 2)), Color(UiPalette.INK, 0.8))
	for p: Vector2i in pts:
		draw_rect(Rect2(b + Vector2(p) + Vector2(0, -pop_px - 1.0), Vector2(2, 2)), tick)
	if _pop > 0.0:
		# Chalk dust: four specks flying out of the box.
		var d: float = (1.0 - _pop) * 7.0
		var centre: Vector2 = b + Vector2(BOX, BOX) * 0.5
		for dir: Vector2 in [Vector2(-1, -1), Vector2(1, -1), Vector2(-1.4, 0.2), Vector2(1.4, 0.2)]:
			draw_rect(Rect2((centre + dir * (3.0 + d)).round(), Vector2(1, 1)), Color(UiPalette.CANDLE, _pop))


# A key: a chalk frame (its corners left open, as chalk is drawn in four
# strokes) round the key's name, or its arrow.
func _draw_key(key: String, r: Rect2, chalk: Color) -> void:
	var x0: float = r.position.x
	var y0: float = r.position.y
	var w: float = r.size.x
	var h: float = r.size.y
	draw_rect(Rect2(x0 + 1, y0, w - 2, 1), chalk)
	draw_rect(Rect2(x0 + 1, y0 + h - 1, w - 1, 1), chalk)
	draw_rect(Rect2(x0, y0 + 1, 1, h - 2), chalk)
	draw_rect(Rect2(x0 + w - 1, y0 + 1, 1, h - 1), chalk)
	var cap: int = roundi(UiFonts.font_cap(_font, _cap_px))
	if KeyHintModel.is_arrow(key):
		var k: int = KeyCap.arrow_scale(cap)
		var rows: PackedStringArray = KeyCap.ARROW_LEFT if key in ["Left", "Right"] else KeyCap.ARROW_UP
		var bw: float = float(rows[0].length() * k)
		var bh: float = float(rows.size() * k)
		var o := Vector2(x0 + floorf((w - bw) * 0.5), y0 + floorf((h - bh) * 0.5))
		for yy: int in rows.size():
			var row: String = rows[rows.size() - 1 - yy] if key == "Down" else rows[yy]
			for xx: int in row.length():
				var ch: String = row[row.length() - 1 - xx] if key == "Right" else row[xx]
				if ch == "#":
					draw_rect(Rect2(o + Vector2(xx * k, yy * k), Vector2(k, k)), chalk)
		return
	var shown: String = KeyCap.legend(key)
	var tw: float = ceilf(_font.get_string_size(shown, HORIZONTAL_ALIGNMENT_LEFT, -1, _cap_px).x)
	draw_string(_font, Vector2(x0 + floorf((w - tw) * 0.5), y0 + KeyCap.PAD_TOP + cap), shown, HORIZONTAL_ALIGNMENT_LEFT, -1, _cap_px, chalk)


# The d-pad, chalked: the outline of a cross [param side] px square with
# the pressed arm ([param dir]) rubbed in solid.
func _draw_dpad(at: Vector2, side: int, dir: String, chalk: Color) -> void:
	for p: Vector2i in dpad_pixels(side, dir):
		draw_rect(Rect2(at + Vector2(p), Vector2(1, 1)), chalk)


## The chalk pixels of a d-pad [param side] px square: the cross's outline
## and, solid, the arm named by [param dir] ("up", "down", "left", "right";
## anything else fills none). Top left origin.
static func dpad_pixels(side: int, dir: String) -> Array[Vector2i]:
	var arm: int = maxi(3, int(side / 3.0))
	if (side - arm) % 2 != 0:
		arm += 1
	var lo: int = int((side - arm) / 2.0)
	var hi: int = lo + arm
	var inside := func(x: int, y: int) -> bool:
		if x < 0 or y < 0 or x >= side or y >= side:
			return false
		return (x >= lo and x < hi) or (y >= lo and y < hi)
	var out: Array[Vector2i] = []
	for y: int in side:
		for x: int in side:
			if not inside.call(x, y):
				continue
			var edge: bool = not (inside.call(x - 1, y) and inside.call(x + 1, y) and inside.call(x, y - 1) and inside.call(x, y + 1))
			var filled: bool = false
			match dir:
				"up":
					filled = y < lo - 1 and x > lo and x < hi - 1
				"down":
					filled = y > hi and x > lo and x < hi - 1
				"left":
					filled = x < lo - 1 and y > lo and y < hi - 1
				"right":
					filled = x > hi and y > lo and y < hi - 1
			if edge or filled:
				out.append(Vector2i(x, y))
	return out


## The pixels of the tick drawn so far: [param k] 0 to 1 walks the short
## down stroke and then the long up stroke. Box coordinates, top left origin.
static func tick_pixels(k: float) -> Array[Vector2i]:
	var path: Array[Vector2i] = [
		Vector2i(1, 3), Vector2i(2, 4), Vector2i(3, 5), Vector2i(4, 4), Vector2i(5, 3),
		Vector2i(6, 2), Vector2i(7, 1), Vector2i(8, 0), Vector2i(9, -1),
	]
	var n: int = clampi(ceili(clampf(k, 0.0, 1.0) * path.size()), 0, path.size())
	return path.slice(0, n)


func _on_scheme_changed(_scheme: StringName) -> void:
	rebuild()


func _on_settings_changed(_key: StringName) -> void:
	rebuild()
