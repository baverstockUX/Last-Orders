class_name TabKeyGlyph
extends HBoxContainer
## The key or pad button that changes tab, drawn at the end of a tab bar
## (the way pads put LB and RB either side of a game's tabs) instead of a
## bracketed "[Q] [E] change tab" line: a key cap ([KeyCap]) on keyboard, the
## pad's own glyph on a gamepad, nothing on touch (the tabs are tapped).
## Follows the device in the player's hands through
## [code]Bus.input_scheme_changed[/code] and the live InputMap, so a rebind
## shows.
## [codeblock]
## tab_row.add_child(TabKeyGlyph.make(&"ui_tab_prev"))
## tab_row.add_child(tabs)
## tab_row.add_child(TabKeyGlyph.make(&"ui_tab_next"))
## [/codeblock]

## The action whose key or button is shown.
var action: StringName = &""
## Font size of a key cap's name.
var font_size: int = 11
## Colour of a key cap's rim and name.
var colour: Color = UiPalette.BONE


## A glyph for [param p_action].
static func make(p_action: StringName, p_font_size: int = 11, p_colour: Color = UiPalette.BONE) -> TabKeyGlyph:
	var g := TabKeyGlyph.new()
	g.action = p_action
	g.font_size = p_font_size
	g.colour = p_colour
	return g


## What to show for [param prompt] (an [method InputPrompts.for_action]
## result) on [param scheme]: &"glyph" (a pad texture), &"cap" (a key cap
## reading the prompt's text) or &"none".
static func kind_for(prompt: Dictionary, scheme: StringName) -> StringName:
	if scheme == InputService.SCHEME_TOUCH:
		return &"none"
	if not str(prompt.get("glyph", "")).is_empty():
		return &"glyph"
	if not str(prompt.get("text", "")).is_empty():
		return &"cap"
	return &"none"


func _ready() -> void:
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	size_flags_vertical = Control.SIZE_SHRINK_CENTER
	Bus.input_scheme_changed.connect(func(_s: StringName) -> void: rebuild())
	rebuild()


## Redraws for the device in use now.
func rebuild() -> void:
	for c: Node in get_children():
		remove_child(c)
		c.queue_free()
	var svc: InputService = SceneRouter.input_service if SceneRouter != null else null
	var scheme: StringName = svc.scheme if svc != null else InputService.SCHEME_KEYBOARD_MOUSE
	var p: Dictionary = InputPrompts.for_action(action, scheme)
	match kind_for(p, scheme):
		&"glyph":
			var tex: Texture2D = InputPrompts.texture(str(p["glyph"]))
			if tex == null:
				add_child(KeyCap.make(str(p["text"]), font_size, colour))
			else:
				var icon := TextureRect.new()
				icon.texture = tex
				icon.stretch_mode = TextureRect.STRETCH_KEEP_CENTERED
				icon.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
				icon.custom_minimum_size = Vector2(tex.get_width(), tex.get_height())
				icon.size_flags_vertical = Control.SIZE_SHRINK_CENTER
				icon.mouse_filter = Control.MOUSE_FILTER_IGNORE
				add_child(icon)
		&"cap":
			add_child(KeyCap.make(str(p["text"]), font_size, colour))
	visible = get_child_count() > 0
	tooltip_text = str(p.get("text", ""))
