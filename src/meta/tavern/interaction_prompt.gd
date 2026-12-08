class_name InteractionPrompt
extends Node2D
## The floating "[E] Talk to Mara" prompt above a tavern station
## (tavern-hub.md, Interaction). Shows the device's prompt for the interact
## action ([InputPrompts]: "[E]" on a keyboard, the d-pad glyph on a
## gamepad, "Tap" on a touchscreen) and fades in over the station
## the Newcomer can use. On touch it also shows over the nearest station that
## is still a walk away, a little dimmer, so a player can read what a tap will
## do before making it.
##
## The prompt takes no input itself: [TavernView] hit-tests taps against the
## station's body and this prompt's [method rect] together, so one finger
## path serves the figure and its label alike.
##
## The label is drawn on its own camera-following [CanvasLayer], so the
## room's night CanvasModulate and firelight never dim it to grey: it reads at
## full Candle like the rest of the UI while still sitting over its station.

## Opacity of a prompt over a station that is a walk away (touch only): dim
## enough to read as "not here yet", bright enough to stay legible.
const FAR_ALPHA: float = 0.85

var _panel: PanelContainer
var _row: HBoxContainer
var _icon: TextureRect
var _label: Label
## The keyboard key as the kit keycap (art bible 7: never typed "[E]").
var _cap: KeyCap
## The key's bracketed text ("[E]") while the cap shows, for [method text].
var _inline: String = ""
var _glyph: String = "E"
var _verb: String = ""
var _shown: bool = false
var _alpha: float = 1.0
var _tween: Tween
var _pulse: Tween
## Canvas layer (follows the camera) that holds the visible label.
var _layer: CanvasLayer
## Mirrors this node's position, scale and opacity on [member _layer].
var _anchor: Node2D
## The small pointer under the plate, its tip on this node's position, so a
## prompt reads as its station's own label (screens round 4: a wide prompt
## over a narrow prop read as the shelf's).  # [lane:screens]
var _tail: Control
## Horizontal room the plate may use in the parent's coordinates (see
## [method keep_within]); the tail stays over the station.
var _room: Vector2 = Vector2(-INF, INF)

## Rows the tail adds under the plate (its tip is this node's position).
const TAIL_H: int = 5
## The tail's width at the plate, px (odd: a centred tip).
const TAIL_W: int = 9
## Least distance from the tail to the plate's ends, px.
const TAIL_INSET: int = 6


func _ready() -> void:
	# The kit tag (art bible 7): a small dark plate with a brass rim. The
	# panel hangs off a Node2D, so it takes the shared theme itself.
	_panel = PanelContainer.new()
	_panel.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_panel.theme = UiKit.shared_theme()
	_panel.theme_type_variation = &"PanelTag"
	_layer = CanvasLayer.new()
	_layer.layer = 1
	_layer.follow_viewport_enabled = true
	add_child(_layer)
	_anchor = Node2D.new()
	_layer.add_child(_anchor)
	_anchor.add_child(_panel)
	_tail = Control.new()
	_tail.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_tail.size = Vector2(TAIL_W + 2, TAIL_H + 1)
	_tail.position = Vector2(-floorf((TAIL_W + 2) / 2.0), -TAIL_H)
	_tail.draw.connect(_draw_tail)
	_anchor.add_child(_tail)
	_row = HBoxContainer.new()
	_row.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_row.add_theme_constant_override(&"separation", 3)
	_panel.add_child(_row)
	# The gamepad glyph, at its own 14 px grid (hidden on keyboard and touch).
	_icon = TextureRect.new()
	_icon.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_icon.stretch_mode = TextureRect.STRETCH_KEEP_CENTERED
	_icon.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	_icon.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	_icon.visible = false
	_row.add_child(_icon)
	_cap = KeyCap.make("", UiThemeBuilder.live_role_size(&"micro"), UiPalette.BONE)
	_cap.visible = false
	_row.add_child(_cap)
	_label = Label.new()
	_label.mouse_filter = Control.MOUSE_FILTER_IGNORE
	# HUD role size at the player's Text size, Candle with the world-text
	# outline: the prompt floats over lamplit tables and bright windows.
	UiThemeBuilder.style_world_label(_label, &"hud", UiPalette.readable_on(UiPalette.CANDLE, UiKit.surface(&"tag")))
	_row.add_child(_label)
	modulate.a = 0.0
	visible = false
	# Keeps syncing while a modal pauses the tree, so it can hide under it.
	process_mode = Node.PROCESS_MODE_ALWAYS
	_sync()


func _process(_delta: float) -> void:
	_sync()


## Copies this node's world placement, scale and fade to the label's layer
## (a CanvasLayer does not inherit them from its parent).
func _sync() -> void:
	if _layer == null:
		return
	# World prompts never draw over a modal (screens round 2: "[E] Try the
	# front d..." showed cut by the Gentle Nights card's edge).
	_layer.visible = is_visible_in_tree() and ModalCloser.top() == null
	_anchor.global_position = global_position
	_anchor.scale = scale
	_anchor.modulate = modulate


## Sets the text ("Talk to Mara") and the device glyph as text ("E",
## "Click", "Tap").
func set_text(verb: String, glyph: String) -> void:
	set_prompt(verb, {"text": glyph, "inline": "[%s]" % glyph if not glyph.is_empty() else "", "glyph": ""})


## Sets the text and the device prompt from [method InputPrompts.for_action]:
## a gamepad glyph picture when there is one, else "[E] Talk to Mara".
func set_prompt(verb: String, prompt: Dictionary) -> void:
	var glyph_path: String = str(prompt.get("glyph", ""))
	var key: String = glyph_path if not glyph_path.is_empty() else str(prompt.get("inline", ""))
	if verb == _verb and key == _glyph:
		return
	_verb = verb
	_glyph = key
	var tex: Texture2D = InputPrompts.texture(glyph_path)
	_icon.texture = tex
	_icon.visible = tex != null
	var key_name: String = str(prompt.get("text", ""))
	_inline = ""
	_cap.visible = false
	if tex != null:
		_label.text = verb
	elif is_key_name(key_name):
		# A keyboard key: the kit keycap, as in the key hint strip.
		_inline = str(prompt.get("inline", "[%s]" % key_name))
		_cap.key_text = key_name
		_cap.font_size = UiThemeBuilder.live_role_size(&"micro")
		_cap.update_minimum_size()
		_cap.queue_redraw()
		_cap.visible = true
		_label.text = verb
	else:
		var inline: String = str(prompt.get("inline", ""))
		_label.text = "%s %s" % [inline, verb] if not inline.is_empty() else verb
	_row.reset_size()
	_panel.reset_size()
	_panel.size = _panel.get_combined_minimum_size()
	_place_panel()


## Keeps the plate between [param min_x] and [param max_x] (the parent's
## coordinates, the room's walls less a margin) while its tail stays on
## the station: the plate slides along, the pointer does not.  # [lane:screens]
func keep_within(min_x: float, max_x: float) -> void:
	_room = Vector2(min_x, max_x)
	_place_panel()


## Where the plate sits over the tail tip for a plate [param w] wide, the
## tip at [param x] in a room from [param room].x to [param room].y: centred,
## slid inside the room, never so far the tail leaves the plate's
## [constant TAIL_INSET] px ends. Returns the plate's left edge relative to
## the tip.
static func panel_left(w: float, x: float, room: Vector2) -> float:
	var left: float = -roundf(w / 2.0)
	if x + left < room.x:
		left = room.x - x
	if x + left + w > room.y:
		left = room.y - x - w
	var half_tail: float = floorf(TAIL_W / 2.0)
	left = clampf(left, -w + TAIL_INSET + half_tail + 1.0, -TAIL_INSET - half_tail)
	return roundf(left)


func _place_panel() -> void:
	if _panel == null:
		return
	var w: float = _panel.size.x
	_panel.position = Vector2(panel_left(w, position.x, _room), -_panel.size.y - TAIL_H)


# An Oak pointer, the plate rim's wood a step lighter, Ink edged, hung under the
# plate with its tip on the station.
func _draw_tail() -> void:
	var ink: Color = UiPalette.INK
	var fill: Color = UiPalette.OAK
	var cx: int = (TAIL_W + 2) / 2
	for row: int in TAIL_H:
		var half: int = maxi(0, (TAIL_W - 1) / 2 - row)
		_tail.draw_rect(Rect2(cx - half - 1, row, half * 2 + 3, 1), ink)
		if half > 0:
			_tail.draw_rect(Rect2(cx - half, row, half * 2 + 1, 1), fill)


## The prompt's text, for tests and accessibility ("[E] Talk to Mara"
## while the keycap shows).
func text() -> String:
	return "%s %s" % [_inline, _label.text] if _cap != null and _cap.visible else _label.text


## True when [param key] names a keyboard key to draw as a keycap, not a
## word such as "Tap" or "Click" (touch and mouse prompts stay words).
static func is_key_name(key: String) -> bool:
	return not key.is_empty() and not (key in ["Tap", "Click"])


## True while a gamepad glyph picture shows beside the text.
func has_glyph() -> bool:
	return _icon != null and _icon.visible


## True while the prompt is shown (or fading in).
func is_shown() -> bool:
	return _shown


## The prompt's box in the parent's coordinates (where it is, or would be).
func rect() -> Rect2:
	return Rect2(position + _panel.position, _panel.size + Vector2(0, TAIL_H))


## Fades the prompt in or out. [param near] false shows it a little dimmer
## (a station a walk away, on touch).
func show_prompt(on: bool, near: bool = true) -> void:
	var alpha: float = 1.0 if near else FAR_ALPHA
	if on == _shown and (not on or is_equal_approx(alpha, _alpha)):
		return
	_shown = on
	_alpha = alpha
	if _tween != null:
		_tween.kill()
	visible = true
	_tween = create_tween()
	_tween.tween_property(self, "modulate:a", alpha if on else 0.0, 0.12)
	if not on:
		_tween.tween_callback(func() -> void: visible = false)


## A quick scale pulse: the press feedback when the station is tapped.
func pulse(peak: float = 1.12, seconds: float = 0.18) -> void:
	if _pulse != null:
		_pulse.kill()
	scale = Vector2.ONE
	_pulse = create_tween().set_trans(Tween.TRANS_QUAD)
	_pulse.tween_property(self, "scale", Vector2(peak, peak), seconds * 0.4).set_ease(Tween.EASE_OUT)
	_pulse.tween_property(self, "scale", Vector2.ONE, seconds * 0.6).set_ease(Tween.EASE_IN)
