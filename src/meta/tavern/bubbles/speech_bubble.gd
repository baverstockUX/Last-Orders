class_name SpeechBubble
extends Node2D
## One speech bubble over a tavern regular: a small paper box with an Ink
## rim and a tail pointing down at the speaker, its text in the body role's
## font at the player's Text size, typed out a few characters at a time.
## It pops in with a small bounce, stays long enough to read and fades.
## With [member dots] it is the little "..." bubble a patron wears while
## the dialogue box carries what they say.
##
## A thin view: [BubbleLayout] sizes, places and times it, [SpeechBubbles]
## owns it and tells it where to be each frame ([method place]).
## [codeblock]
## var b := SpeechBubble.new()
## b.cfg = BubbleLayout.config(bubble_cfg)
## b.say("Mind the third step, love.")
## add_child(b)
## b.place(rect, tail_tip, delta)
## [/codeblock]

## Emitted as the typed text passes each blip mark
## ([code]blip_every_chars[/code]).
signal blip
## Emitted once, when the bubble has faded out (the owner frees it).
signal finished

## The text role (sizes follow the player's Text size setting).
const ROLE: StringName = &"body"
## Paper, rim and text colours (art bible 7: Candle paper, Ink line).
const PAPER: Color = UiPalette.CANDLE
const RIM: Color = UiPalette.INK
const TEXT: Color = UiPalette.INK
const SHADE: Color = UiPalette.BONE
## Dots in the "..." bubble.
const DOTS: int = 3

## Tuning ([method BubbleLayout.config]).
var cfg: Dictionary = BubbleLayout.config({})
## True for the "..." bubble: no text, stays until [method dismiss].
var dots: bool = false
## True while the dots should hop (the dialogue box is still typing).
var dots_moving: bool = true
## Reduce motion: no bounce, no hopping dots, no gliding.
var reduced: bool = false
## The widest the box may be (the screen's width less its margins).
var cap_width: float = 632.0

var _text: String = ""
var _lines: PackedStringArray = PackedStringArray()
var _size: Vector2 = Vector2.ZERO
var _font: Font
var _px: int = 13
var _ascent: float = 10.0
var _line_h: float = 13.0
var _age: float = 0.0
var _life: Dictionary = {}
var _chars: int = 0
var _shown: int = 0
var _last_blip: int = 0
var _rect: Rect2 = Rect2()
var _tail: Vector2 = Vector2.ZERO
var _placed: bool = false
var _leaving: bool = false
var _leave_age: float = 0.0
var _done: bool = false


## Sets the line this bubble says and measures it. Call before or after it
## enters the tree; calling again starts the new line from its first letter.
func say(text: String) -> void:
	_text = text
	dots = false
	_age = 0.0
	_shown = 0
	_last_blip = 0
	_leaving = false
	_done = false
	restyle()


## Measures the text again (the Text size or font style setting changed).
func restyle() -> void:
	_font = UiFonts.font_for(ROLE)
	_px = UiThemeBuilder.live_role_size(ROLE)
	if _font != null:
		_ascent = roundf(_font.get_ascent(_px))
		_line_h = roundf(_font.get_height(_px))
	if dots:
		_lines = PackedStringArray()
		_chars = 0
		var d: float = dot_px()
		_size = Vector2(ceilf(float(DOTS) * d + float(DOTS - 1) * d + 2.0 * float(cfg["pad_x_px"]) + 2.0),
			ceilf(d + 2.0 * float(cfg["dots_bounce_px"]) + 2.0 * float(cfg["pad_y_px"]) + 2.0))
	else:
		_lines = BubbleLayout.fit_lines(_text, cfg, UiThemeBuilder.live_text_pct(), cap_width, _measure)
		_size = BubbleLayout.box_size(_lines, _line_h, cfg, _measure)
		_chars = 0
		for line: String in _lines:
			_chars += line.length()
	_life = BubbleLayout.life(_chars, cfg)
	queue_redraw()


## The box's size (tail not included).
func box_size() -> Vector2:
	return _size


## The wrapped lines.
func lines() -> PackedStringArray:
	return _lines


## The whole line being said ("" for the dots bubble).
func text() -> String:
	return _text


## The box where it is now, in the parent's coordinates.
func rect() -> Rect2:
	return Rect2(_rect.position, _size)


## The tail's tip now, in the parent's coordinates.
func tail_tip() -> Vector2:
	return _tail


## Characters typed so far.
func shown_chars() -> int:
	return _shown


## True once the bubble has faded out.
func is_done() -> bool:
	return _done


## True while the bubble is fading out.
func is_leaving() -> bool:
	return _leaving or (not dots and _age >= float(_life["type_s"]) + float(_life["hold_s"]))


## Starts the fade out now (the Newcomer began a conversation, or the dots
## bubble's speaker stopped talking).
func dismiss() -> void:
	if _leaving or _done:
		return
	_leaving = true
	_leave_age = 0.0


## Moves the box toward [param target] and the tail's tip to [param tip]
## (both from [method BubbleLayout.arrange]) and advances the bubble by
## [param delta] seconds: typing, blips, the pop and the fade.
func place(target: Rect2, tip: Vector2, delta: float) -> void:
	var at: Vector2 = BubbleLayout.follow(_rect.position, target.position, delta, cfg, reduced or not _placed)
	_placed = true
	_rect = Rect2(at, _size)
	_tail = Vector2(clampf(tip.x, at.x + 2.0, at.x + _size.x - 2.0), tip.y + (at.y - target.position.y))
	_advance(delta)
	var s: float = BubbleLayout.pop_scale(_age, cfg, reduced)
	scale = Vector2(s, s)
	# The pop grows out of the tail's tip, where the speaker is.
	position = (_tail + (at - _tail) * s).round() if is_equal_approx(s, 1.0) else _tail + (at - _tail) * s
	queue_redraw()


func _advance(delta: float) -> void:
	if _done:
		return
	_age += maxf(0.0, delta)
	var a: float = 1.0
	if _leaving:
		_leave_age += maxf(0.0, delta)
		var fade_s: float = float(_life["fade_s"])
		a = 1.0 - clampf(_leave_age / fade_s, 0.0, 1.0) if fade_s > 0.0 else 0.0
		a = minf(a, BubbleLayout.alpha(_age, INF, 0.0, cfg))
	elif dots:
		a = BubbleLayout.alpha(_age, INF, 0.0, cfg)
	else:
		a = BubbleLayout.alpha(_age, float(_life["total_s"]), float(_life["fade_s"]), cfg)
	modulate.a = a
	if not dots:
		var shown: int = BubbleLayout.revealed(_age, _chars, cfg)
		if shown != _shown:
			_shown = shown
			if not _leaving and DialogueBlips.due(_shown, _last_blip, int(cfg["blip_every_chars"])):
				_last_blip = _shown
				blip.emit()
	var over: bool = (_leaving and a <= 0.0) or (not dots and not _leaving and _age >= float(_life["total_s"]))
	if over:
		_done = true
		visible = false
		finished.emit()


## The side of one dot of the "..." bubble, in pixels (grows with the text).
func dot_px() -> float:
	return maxf(2.0, roundf(float(_px) / 6.0))


func _measure(s: String) -> float:
	return UiThemeBuilder.text_width(s, _px, _font) if _font != null else float(s.length()) * 6.0


func _draw() -> void:
	var w: float = _size.x
	var h: float = _size.y
	if w <= 0.0 or h <= 0.0:
		return
	# Rim with one-pixel cut corners, then the paper inside it.
	draw_rect(Rect2(1, 0, w - 2, h), RIM)
	draw_rect(Rect2(0, 1, w, h - 2), RIM)
	draw_rect(Rect2(2, 1, w - 4, h - 2), PAPER)
	draw_rect(Rect2(1, 2, w - 2, h - 4), PAPER)
	# A row of shade along the bottom, like the kit's paper tags.
	draw_rect(Rect2(2, h - 2, w - 4, 1), SHADE)
	# The tail: an Ink wedge with a paper wedge inside, open into the box.
	var tip: Vector2 = (_tail - _rect.position).round()
	var half: float = 4.0
	var base_x: float = clampf(tip.x, half + 2.0, w - half - 2.0)
	draw_colored_polygon(PackedVector2Array([Vector2(base_x - half, h - 1), Vector2(base_x + half, h - 1), tip]), RIM)
	if tip.y - h > 2.0:
		draw_colored_polygon(PackedVector2Array([Vector2(base_x - half + 1.5, h - 2), Vector2(base_x + half - 1.5, h - 2),
			Vector2(tip.x + (base_x - tip.x) * 0.3, tip.y - 2.5)]), PAPER)
	if dots:
		var d: float = dot_px()
		var x: float = roundf((w - (float(DOTS) * d + float(DOTS - 1) * d)) * 0.5)
		var y: float = roundf((h - d) * 0.5)
		for i: int in DOTS:
			var lift: float = BubbleLayout.dot_lift(i, DOTS, _age, cfg, reduced or not dots_moving)
			draw_rect(Rect2(x + float(i) * d * 2.0, y - lift, d, d), TEXT)
		return
	if _font == null:
		return
	var left: int = _shown
	var pad := Vector2(float(cfg["pad_x_px"]), float(cfg["pad_y_px"]))
	for i: int in _lines.size():
		if left <= 0:
			break
		var line: String = _lines[i]
		var part: String = line.substr(0, left)
		left -= line.length()
		var line_w: float = _measure(line)
		var at := Vector2(roundf((w - line_w) * 0.5), pad.y + _ascent + float(i) * (_line_h + float(cfg["line_gap_px"])))
		draw_string(_font, at, part, HORIZONTAL_ALIGNMENT_LEFT, -1, _px, TEXT)
