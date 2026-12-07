class_name CardLift
extends Control
## The hover and focus lift of one card, for any card button in the game
## (focus counts as hover, so keyboard, gamepad, mouse and touch all lift
## it): the card rises [member CardMotion.lift_px] whole px with a 1 px
## overshoot, a drop shadow grows under it, it nudges 1 px towards the
## pointer's side (the "tilt"), and [code]ui_move[/code] plays when focus
## arrives. Nothing rotates or scales. With Reduce motion the card stays
## put (its lit frame alone tells focus).
##
## Attach it once per card. By default it moves the card itself by the
## change in offset each frame (safe in a plain Control parent, and in a
## container as long as the container does not re-sort mid-hover). A
## screen that places its cards every frame sets [member auto_apply] false
## and adds [method offset] to its own position.
## [codeblock]
## var lift := CardLift.attach(card, CardMotion.live())
## lift.sound = true          # ui_move on focus (off until the deal-in ends)
## card.position = slot + Vector2(lift.offset())   # only with auto_apply = false
## [/codeblock]

## The offset changed (for screens with [member auto_apply] off).
signal moved

## Moves the card by the offset itself.
var auto_apply: bool = true
## Plays [code]ui_move[/code] when the card takes focus.
var sound: bool = true
## Replaces the audio call (tests). Takes the cue id.
var play_cue: Callable = Callable()
## How far the card's drawn frame sits inside its rect, game px (kit card
## frames keep a transparent rim for the focus ring).
var rim_px: int = 0
## How far the kit's focus ring reaches outside the card's rect, game px
## (the warm strip is drawn clear of it).
var ring_px: int = 2
## Draws a warm strip under the raised card as well as the shadow.
var glow: bool = true
## False pins the card down (a pick is under way).
var enabled: bool = true:
	set(v):
		enabled = v
		set_process(true)

var _motion: CardMotion
var _card: Control
var _hover: bool = false
var _up: bool = false
var _t: float = 0.0
var _offset: Vector2i = Vector2i.ZERO
var _applied: Vector2i = Vector2i.ZERO


## Adds the lift to [param card] (a Button or any focusable Control), timed
## by [param motion] (default: [method CardMotion.live]).
static func attach(card: Control, motion: CardMotion = null) -> CardLift:
	var l := CardLift.new()
	l._motion = motion if motion != null else CardMotion.live()
	l._card = card
	card.add_child(l)
	return l


func _init() -> void:
	name = &"CardLift"
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	show_behind_parent = true
	set_anchors_preset(Control.PRESET_FULL_RECT)


func _ready() -> void:
	if _card == null:
		_card = get_parent() as Control
	if _motion == null:
		_motion = CardMotion.live()
	_card.focus_entered.connect(_on_focus)
	_card.mouse_entered.connect(func() -> void:
		_hover = true
		set_process(true))
	set_process(true)


## The card's offset from its slot in whole game px: up by the lift and
## sideways by the tilt.
func offset() -> Vector2i:
	return _offset


## True while the card is raised (focused or hovered, and enabled).
func is_up() -> bool:
	return _up


func _on_focus() -> void:
	if sound and enabled:
		if play_cue.is_valid():
			play_cue.call(&"ui_move")
		else:
			AudioDirector.play_sfx(&"ui_move")
	set_process(true)


func _process(delta: float) -> void:
	var button := _card as BaseButton
	var live: bool = enabled and is_visible_in_tree() and not (button != null and button.disabled)
	# The pointer still counts as over a raised card when it is on the strip
	# the card rose out of, so the card does not flicker at its lower edge.
	if _hover:
		var at: Vector2 = _card.get_local_mouse_position() + Vector2(_offset.x, 0)
		_hover = Rect2(Vector2.ZERO, _card.size + Vector2(0, -_offset.y)).has_point(at)
	var want: bool = live and (_card.has_focus() or _hover)
	if want != _up:
		_up = want
		_t = 0.0
	_t += delta
	var lift: int = _motion.lift_at(_t) if _up else 0
	var tilt: int = 0
	if _up and _hover and _card.size.x > 0.0:
		var x: float = _card.get_local_mouse_position().x + float(_offset.x)
		tilt = _motion.tilt_at(x / _card.size.x * 2.0 - 1.0)
	var next := Vector2i(tilt, -lift)
	if next != _offset:
		_offset = next
		if auto_apply:
			_card.position += Vector2(_offset - _applied)
			_applied = _offset
		moved.emit()
		queue_redraw()
	if not _up and not _hover:
		set_process(false)


func _draw() -> void:
	if _motion == null or _motion.reduced:
		return
	var lift: int = -_offset.y
	if lift <= 0:
		return
	# The shadow stays on the table while the card rises off it.
	var s: float = float(_motion.shadow_at(lift))
	var rim: float = float(rim_px)
	var frame := Rect2(Vector2(rim, rim), size - Vector2(rim, rim) * 2.0)
	draw_rect(Rect2(frame.position + Vector2(s - float(_offset.x), s + float(lift)), frame.size - Vector2(0, float(lift))), Color(UiPalette.INK, 0.6))
	if glow:
		# Candlelight spills from under the raised card (a shadow alone does
		# not show on a dark veil): a warm strip where the card stood.
		# It sits just under the focus ring, where the card stood.
		var w: float = frame.size.x - 8.0
		var y: float = size.y + float(ring_px)
		draw_rect(Rect2(frame.position.x + 10.0, y, w - 12.0, 1.0), Color(UiPalette.GOLD, 0.9))
		draw_rect(Rect2(frame.position.x + 4.0, y + 1.0, w, 1.0), Color(UiPalette.FLAME, 0.7))
		draw_rect(Rect2(frame.position.x + 16.0, y + 2.0, w - 24.0, 1.0), Color(UiPalette.EMBER_RED, 0.5))
