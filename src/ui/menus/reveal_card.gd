class_name RevealCard
extends Control
## A one-time story card on an oak panel (veterans-and-classes.md rules 2 and
## 8): a heading, an optional portrait (a hero sprite's first idle frame) and
## a short text in the game's voice, closed by its one button, cancel, the
## corner close button, a tap outside or the back gesture ([ModalCloser]).
## Plays its audio cue the moment it shows.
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
	# The kit theme, so the dialog wears it on any layer (a CanvasLayer
	# overlay does not inherit a scene's theme).
	if theme == null and ResourceLoader.exists(THEME_PATH):
		theme = load(THEME_PATH) as Theme
	var dim := ColorRect.new()
	dim.color = Color(UiPalette.INK, 0.6)
	dim.set_anchors_preset(Control.PRESET_FULL_RECT)
	add_child(dim)
	var centre := CenterContainer.new()
	centre.set_anchors_preset(Control.PRESET_FULL_RECT)
	add_child(centre)
	var panel := PanelContainer.new()
	panel.theme_type_variation = &"PanelOak"
	panel.custom_minimum_size = Vector2(WIDTH_PX, 0)
	centre.add_child(panel)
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
	body.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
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
	ModalCloser.attach(self, panel, close)
	if play_cue.is_valid():
		play_cue.call(cue)
	elif cue != &"":
		AudioDirector.play_sfx(cue)
	_button.grab_focus.call_deferred()


## The card's button (bots and tests).
func button() -> Button:
	return _button


## Closes the card once and emits [signal closed].
func close() -> void:
	if _done:
		return
	_done = true
	closed.emit()
	queue_free()
