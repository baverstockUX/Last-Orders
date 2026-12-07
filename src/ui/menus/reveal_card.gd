class_name RevealCard
extends Control
## A one-time story card on an oak panel (veterans-and-classes.md rules 2 and
## 8): a heading, an optional portrait (a hero sprite's first idle frame) and
## a short text in the game's voice, closed by its one button, cancel, the
## corner close button, a tap outside or the back gesture ([ModalCloser]).
## Plays its audio cue the moment it shows. The panel swings in like the
## pause menu's (balance.ui.panel_swing_s, hinged at its top edge) while the
## dim fades up, and swings shut on the way out; with Reduce motion both
## are plain fades. [signal closed] is emitted at the press, before the
## exit plays, so the caller's flow never waits on an animation.
##
## Usage:
## [codeblock]
## var card := RevealCard.make("Word travels below", text, "Let them come", &"unlock_veteran")
## overlay.add_child(card)
## await card.closed
## [/codeblock]

## The card was closed; it frees itself afterwards.
signal closed

## Panel width, viewport px (the 640x360 base).
const WIDTH_PX: int = 360
## Margin each side of the text, viewport px: clear of the corner close button.
const SIDE_PX: int = 12

var heading: String = ""
var text: String = ""
var button_text: String = ""
## Audio cue played when the card shows (&"" for none).
var cue: StringName = &""
## Optional portrait drawn above the text.
var portrait: Texture2D = null
## Replaces the audio call (tests). Takes the cue id.
var play_cue: Callable = Callable()

## The UI kit theme.
const THEME_PATH: String = "res://assets/ui/theme.tres"

var _button: Button
var _done: bool = false
var _dim: ColorRect
var _panel: PanelContainer
var _swing_s: float = 0.14
var _reduced: bool = false
var _entered: bool = false
var _closer: ModalCloser


## A card with every field set.
static func make(p_heading: String, p_text: String, p_button: String, p_cue: StringName = &"", p_portrait: Texture2D = null) -> RevealCard:
	var c := RevealCard.new()
	c.heading = p_heading
	c.text = p_text
	c.button_text = p_button
	c.cue = p_cue
	c.portrait = p_portrait
	return c


## The first idle frame of the hero sheet [param entity_id], or null.
static func hero_portrait(entity_id: String) -> Texture2D:
	var sf: SpriteFrames = SpriteLibrary.frames(entity_id)
	if sf == null or not sf.has_animation(&"idle") or sf.get_frame_count(&"idle") == 0:
		return null
	return sf.get_frame_texture(&"idle", 0)


func _init() -> void:
	set_anchors_preset(Control.PRESET_FULL_RECT)
	process_mode = Node.PROCESS_MODE_ALWAYS
	mouse_filter = Control.MOUSE_FILTER_STOP


func _ready() -> void:
	# One button: the hint strip offers Select and Back, never Choose
	# (screens round 2).
	set_meta(&"key_hint_context", "card")
	# The kit theme, so the dialog wears it on any layer (a CanvasLayer
	# overlay does not inherit a scene's theme).
	if theme == null and ResourceLoader.exists(THEME_PATH):
		theme = load(THEME_PATH) as Theme
	var dim := ColorRect.new()
	dim.color = Color(UiPalette.INK, 0.6)
	dim.set_anchors_preset(Control.PRESET_FULL_RECT)
	add_child(dim)
	_dim = dim
	var centre := CenterContainer.new()
	centre.set_anchors_preset(Control.PRESET_FULL_RECT)
	add_child(centre)
	var panel := PanelContainer.new()
	panel.theme_type_variation = &"PanelOak"
	panel.custom_minimum_size = Vector2(WIDTH_PX, 0)
	centre.add_child(panel)
	_panel = panel
	UiFit.keep_on_screen(panel)
	var pad := MarginContainer.new()
	pad.add_theme_constant_override(&"margin_left", SIDE_PX)
	pad.add_theme_constant_override(&"margin_right", SIDE_PX)
	pad.add_theme_constant_override(&"margin_bottom", 4)
	panel.add_child(pad)
	var box := VBoxContainer.new()
	box.add_theme_constant_override(&"separation", 6)
	pad.add_child(box)
	var head := Label.new()
	head.theme_type_variation = &"LabelHeading"
	head.add_theme_color_override(&"font_color", UiPalette.STRAW)
	head.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	head.text = heading
	box.add_child(head)
	if portrait != null:
		var pic := TextureRect.new()
		pic.texture = portrait
		pic.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
		pic.stretch_mode = TextureRect.STRETCH_KEEP_CENTERED
		pic.custom_minimum_size = Vector2(0, portrait.get_height())
		pic.mouse_filter = Control.MOUSE_FILTER_IGNORE
		box.add_child(pic)
	var body := Label.new()
	body.theme_type_variation = &"LabelBody"
	body.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	# Left-aligned: centred paragraphs are hard to scan; only the heading is
	# centred (screens round 2).
	body.horizontal_alignment = HORIZONTAL_ALIGNMENT_LEFT
	body.custom_minimum_size = Vector2(WIDTH_PX - SIDE_PX * 2 - 16, 0)
	body.text = text
	box.add_child(body)
	var row := HBoxContainer.new()
	row.alignment = BoxContainer.ALIGNMENT_CENTER
	box.add_child(row)
	_button = Button.new()
	_button.text = button_text
	_button.accessibility_name = button_text
	_button.custom_minimum_size = Vector2(140, 20)
	_button.pressed.connect(close)
	row.add_child(_button)
	_closer = ModalCloser.attach(self, panel, close)
	if play_cue.is_valid():
		play_cue.call(cue)
	elif cue != &"":
		AudioDirector.play_sfx(cue)
	_button.grab_focus.call_deferred()
	_swing_s = GameData.db.balance_float("ui", "panel_swing_s", _swing_s) if GameData.db != null else _swing_s
	_reduced = AccessibilityApplier.motion_reduced(UiThemeBuilder.live_settings())
	# The entrance starts once the container has sized the panel (a
	# container resets a child's scale when it sorts).
	_dim.modulate.a = 0.0
	_panel.modulate.a = 0.0
	centre.sort_children.connect(_enter, CONNECT_ONE_SHOT)


# The entrance: the panel swings down from its top edge as the dim fades up.
func _enter() -> void:
	if _done or _entered:
		return
	_entered = true
	var t: Tween = create_tween()
	t.tween_property(_dim, "modulate:a", 1.0, _swing_s)
	if _reduced:
		t.parallel().tween_property(_panel, "modulate:a", 1.0, _swing_s)
		return
	_panel.modulate.a = 1.0
	_panel.pivot_offset = Vector2(roundf(_panel.size.x / 2.0), 0)
	_panel.scale = Vector2(1, 0)
	t.parallel().tween_property(_panel, "scale:y", 1.0, _swing_s).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	if OS.is_debug_build():
		# Debug (evidence shots): --reveal-card-hold=<0..1> freezes the swing there.
		for a: String in OS.get_cmdline_user_args():
			if a.begins_with("--reveal-card-hold="):
				t.kill()
				var at: float = a.trim_prefix("--reveal-card-hold=").to_float()
				_dim.modulate.a = at
				# Held by a looping tween: a container sort resets the scale.
				var held: Tween = create_tween().set_loops()
				held.tween_property(_panel, "scale:y", at, 0.05).from(at)


## True once the card is closing or closed (its exit may still be playing).
func is_closing() -> bool:
	return _done


## The card's button (bots and tests).
func button() -> Button:
	return _button


## Closes the card once and emits [signal closed].
func close() -> void:
	if _done:
		return
	_done = true
	# Nothing on the way out can be pressed or blocks what is under it.
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	for c: Node in get_children():
		if c is Control:
			(c as Control).mouse_filter = Control.MOUSE_FILTER_IGNORE
	if _closer != null and is_instance_valid(_closer):
		_closer.queue_free()
	if _button != null:
		_button.disabled = true
		_button.release_focus()
	closed.emit()
	if not is_inside_tree() or _panel == null:
		queue_free()
		return
	var t: Tween = create_tween()
	t.tween_property(_dim, "modulate:a", 0.0, _swing_s)
	if _reduced or not _entered:
		t.parallel().tween_property(_panel, "modulate:a", 0.0, _swing_s)
	else:
		_panel.pivot_offset = Vector2(roundf(_panel.size.x / 2.0), 0)
		t.parallel().tween_property(_panel, "scale:y", 0.0, _swing_s).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_IN)
	t.tween_callback(queue_free)
