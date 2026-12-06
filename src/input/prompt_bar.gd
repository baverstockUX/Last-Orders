class_name PromptBar
extends HBoxContainer
## A row of button prompts ("(A) tell this tale   (B) close the book") that
## follows the device in the player's hands: gamepad glyphs from
## [InputPrompts], "[Enter]" style key names on keyboard, and on touch only
## the items that mean something to a finger. Redraws on
## [code]Bus.input_scheme_changed[/code], so a pad picked up mid-screen swaps
## every prompt on the same frame.
## [codeblock]
## var bar := PromptBar.make([[&"ui_accept", "tell this tale"], [&"ui_cancel", "close the book"]], 10, colour)
## footer_box.add_child(bar)
## [/codeblock]

## The prompts: [[action: StringName, text: String], ...].
var items: Array = []
## Font size of the words (the glyphs keep their 14 px grid).
var font_size: int = 10
## Colour of the words.
var colour: Color = UiPalette.CANDLE
## Hide the whole bar on these schemes (for example the title, where a
## mouse or a finger needs no "Choose" hint).
var hidden_on: Array[StringName] = []
## Space between one prompt and the next.
var gap: int = 10


## A bar with [param p_items] at [param size] px in [param p_colour].
static func make(p_items: Array, size: int = 10, p_colour: Color = UiPalette.CANDLE) -> PromptBar:
	var bar := PromptBar.new()
	bar.items = p_items
	bar.font_size = size
	bar.colour = p_colour
	return bar


func _ready() -> void:
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_theme_constant_override(&"separation", gap)
	Bus.input_scheme_changed.connect(_on_scheme_changed)
	rebuild()


## Replaces the prompts and redraws.
func set_items(p_items: Array) -> void:
	items = p_items
	if is_inside_tree():
		rebuild()


## Redraws for the device in use now.
func rebuild() -> void:
	for c: Node in get_children():
		remove_child(c)
		c.queue_free()
	var svc: InputService = SceneRouter.input_service if SceneRouter != null else null
	var scheme: StringName = svc.scheme if svc != null else InputService.SCHEME_KEYBOARD_MOUSE
	if hidden_on.has(scheme):
		visible = false
		return
	var shown: int = 0
	for item: Variant in items:
		if not (item is Array) or (item as Array).size() < 2:
			continue
		var p: Dictionary = InputPrompts.for_action(StringName(str(item[0])), scheme)
		if str(p["inline"]).is_empty():
			continue
		add_child(_item(p, str(item[1])))
		shown += 1
	visible = shown > 0


func _item(p: Dictionary, words: String) -> HBoxContainer:
	var row := HBoxContainer.new()
	row.mouse_filter = Control.MOUSE_FILTER_IGNORE
	row.add_theme_constant_override(&"separation", 3)
	var tex: Texture2D = InputPrompts.texture(str(p["glyph"]))
	if tex != null:
		var icon := TextureRect.new()
		icon.texture = tex
		icon.stretch_mode = TextureRect.STRETCH_KEEP_CENTERED
		icon.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
		icon.custom_minimum_size = Vector2(tex.get_width(), tex.get_height())
		icon.size_flags_vertical = Control.SIZE_SHRINK_CENTER
		icon.mouse_filter = Control.MOUSE_FILTER_IGNORE
		icon.tooltip_text = str(p["text"])
		row.add_child(icon)
		row.add_child(_label(tr(words)))
	else:
		row.add_child(_label("%s %s" % [p["inline"], tr(words)]))
	row.set_meta(&"prompt", p)
	return row


func _label(text: String) -> Label:
	var l := Label.new()
	l.text = text
	l.mouse_filter = Control.MOUSE_FILTER_IGNORE
	l.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	l.add_theme_font_size_override(&"font_size", font_size)
	l.add_theme_color_override(&"font_color", colour)
	return l


func _on_scheme_changed(_scheme: StringName) -> void:
	rebuild()
